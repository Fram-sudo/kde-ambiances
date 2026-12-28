"""TUXEDO OS : mises à jour (apt) et modes de puissance (centre de contrôle TUXEDO)."""
import json, os, subprocess


def run(*cmd, timeout=10):
    try:
        return subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, timeout=timeout).stdout.strip()
    except (FileNotFoundError, subprocess.TimeoutExpired):
        return ""


def updates():
    # simulation : rien n'est installé. La liste est celle que le système rafraîchit tout seul
    try:
        r = subprocess.run(["apt-get", "-s", "-q", "dist-upgrade"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, timeout=60, env={**os.environ, "LC_ALL": "C"})
        n = sum(l.startswith("Inst ") for l in r.stdout.splitlines()) if r.returncode == 0 else -1
    except (OSError, subprocess.TimeoutExpired):
        n = -1
    return {"repo": n, "aur": 0, "helper": ""}


def upgrade_cmd():
    return "sudo apt update && sudo apt full-upgrade"


# PC TUXEDO : c'est leur centre de contrôle (tccd) qui gère la puissance et les ventilateurs, on passe par lui.
# Selon le modèle, il propose des profils différents : le premier de la liste qui existe est le bon.
TCC = {"power-saver": ["__profile_max_energy_save__", "__profile_mobile__", "__legacy_powersave_extreme__", "__profile_silent__"],
       "balanced": ["__office__", "__profile_quiet_workstation__", "__legacy_cool_and_breezy__"],
       "performance": ["__high_performance__", "__profile_max_performance__", "__legacy_default__"]}


def tcc(method, *args):
    try:
        from gi.repository import Gio, GLib
        b = Gio.bus_get_sync(Gio.BusType.SYSTEM)
        v = GLib.Variant("(s)", args) if args else None
        # NO_AUTO_START : sur les autres PC, il n'y a personne et ça répond tout de suite
        return b.call_sync("com.tuxedocomputers.tccd", "/com/tuxedocomputers/tccd", "com.tuxedocomputers.tccd", method, v, None, Gio.DBusCallFlags.NO_AUTO_START, 3000, None).unpack()[0]
    except Exception:
        return None


def tcc_ids():
    try:
        return [p["id"] for p in json.loads(tcc("GetProfilesJSON") or "[]")]
    except (ValueError, KeyError, TypeError):
        return []


def profile_now():
    """power-saver, balanced, performance ; ou « tcc:… » pour un profil TUXEDO fait à la main."""
    ids = tcc_ids()
    if not ids:
        return run("powerprofilesctl", "get")
    try:
        i = json.loads(tcc("GetActiveProfileJSON") or "{}").get("id", "")
    except ValueError:
        i = ""
    return next((k for k, l in TCC.items() if i in l), "tcc:" + i if i else "")


def profile_set(p):
    ids = tcc_ids()
    if ids:
        i = p[4:] if p.startswith("tcc:") else next((x for x in TCC.get(p, []) if x in ids), "")
        return bool(i in ids and tcc("SetTempProfileById", i))
    run("powerprofilesctl", "set", p)
    return True
