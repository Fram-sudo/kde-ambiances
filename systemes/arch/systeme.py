"""Arch et dérivées : mises à jour (pacman, AUR) et modes de puissance (power-profiles-daemon)."""
import shutil, subprocess


def run(*cmd, timeout=10):
    try:
        return subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, timeout=timeout).stdout.strip()
    except (FileNotFoundError, subprocess.TimeoutExpired):
        return ""


def _aur():
    return next((h for h in ("paru", "yay") if shutil.which(h)), "")


def updates():
    # checkupdates : code 0 = des mises à jour, 2 = aucune, autre = échec (réseau…) → -1, jamais « à jour » par erreur
    repo = -1
    if shutil.which("checkupdates"):
        try:
            r = subprocess.run(["checkupdates"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, timeout=90)
            repo = len(r.stdout.strip().splitlines()) if r.returncode == 0 and r.stdout.strip() else (0 if r.returncode == 2 else -1)
        except subprocess.TimeoutExpired:
            repo = -1
    helper = _aur()
    return {"repo": repo, "aur": len(run(helper, "-Qua", timeout=60).splitlines()) if helper else 0, "helper": helper}


def upgrade_cmd():
    helper = _aur()
    return f"{helper} -Syu" if helper else "sudo pacman -Syu"


def profile_now():
    return run("powerprofilesctl", "get")


def profile_set(p):
    run("powerprofilesctl", "set", p)
    return True
