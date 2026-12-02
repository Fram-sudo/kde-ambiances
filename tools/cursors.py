#!/usr/bin/env python3
"""Curseurs complets des 9 ambiances (toutes les formes courantes), à partir de build.py."""
import json, math, os, sys
sys.path.insert(0, "/home/claude/ambiances/tools")
import build as B

W = "<svg xmlns='http://www.w3.org/2000/svg' width='32' height='32' viewBox='0 0 32 32'>" + B.SHADOW + "<g filter='url(#s)'>{}</g></svg>"

def glyph(d, f, w=2.4, fill="none"):
    return W.format(f"<path d='{d}' fill='{fill if fill=='none' else 'white'}' stroke='white' stroke-width='{w+2.8}' stroke-linecap='round' stroke-linejoin='round'/>"
                    f"<path d='{d}' fill='{fill if fill=='none' else f}' stroke='{f}' stroke-width='{w}' stroke-linecap='round' stroke-linejoin='round'/>")

def arrow2(x1, y1, x2, y2):
    # double flèche entre deux points
    a = math.atan2(y2 - y1, x2 - x1); h = 4.2
    def head(x, y, s):
        return (f"M{x - s*h*math.cos(a - .6):.1f} {y - s*h*math.sin(a - .6):.1f} L{x:.1f} {y:.1f} "
                f"L{x - s*h*math.cos(a + .6):.1f} {y - s*h*math.sin(a + .6):.1f}")
    return f"M{x1} {y1} L{x2} {y2} " + head(x2, y2, 1) + " " + head(x1, y1, -1)

def badge(f, inner):
    return B.svg_arrow(f, f"<circle cx='23.5' cy='23.5' r='6.4' fill='white'/><circle cx='23.5' cy='23.5' r='5' fill='{f}'/>"
                          f"<path d='{inner}' fill='none' stroke='white' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'/>")

MAG = "M13 13 m-7 0 a7 7 0 1 0 14 0 a7 7 0 1 0 -14 0 M18 18 L26 26"
FIST = ("<rect x='8.5' y='11' width='15' height='15' rx='5.5'/><rect x='10' y='8.5' width='12.5' height='6' rx='3'/>")

EXTRA = {
    "crosshair": (["cross", "tcross", "cross_reverse", "diamond_cross"], lambda f, i: glyph("M16 4 L16 12 M16 20 L16 28 M4 16 L12 16 M20 16 L28 16", f, 2.2), (16, 16)),
    "cell": (["plus"], lambda f, i: glyph("M16 6 L16 26 M6 16 L26 16", f, 4.2), (16, 16)),
    "move": (["all-scroll", "fleur", "size_all", "dnd-move", "4498f0e0c1937ffe01fd06f973665830", "9081237383d90e509aa00f00170e968f"],
             lambda f, i: glyph(arrow2(16, 4, 16, 28) + " " + arrow2(4, 16, 28, 16), f, 2.2), (16, 16)),
    "ns-resize": (["n-resize", "s-resize", "row-resize", "size_ver", "sb_v_double_arrow", "v_double_arrow", "top_side", "bottom_side", "split_v",
                   "00008160000006810000408080010102", "2870a09082c103050810ffdffffe0204"], lambda f, i: glyph(arrow2(16, 5, 16, 27), f, 2.4), (16, 16)),
    "ew-resize": (["e-resize", "w-resize", "col-resize", "size_hor", "sb_h_double_arrow", "h_double_arrow", "left_side", "right_side", "split_h",
                   "028006030e0e7ebffc7f7070c0600140", "14fef782d02440884392942c11205230"], lambda f, i: glyph(arrow2(5, 16, 27, 16), f, 2.4), (16, 16)),
    "nwse-resize": (["nw-resize", "se-resize", "size_fdiag", "bd_double_arrow", "top_left_corner", "bottom_right_corner", "c7088f0f3e6c8088236ef8e1e3e70000"],
                    lambda f, i: glyph(arrow2(8, 8, 24, 24), f, 2.4), (16, 16)),
    "nesw-resize": (["ne-resize", "sw-resize", "size_bdiag", "fd_double_arrow", "top_right_corner", "bottom_left_corner", "fcf1c3c7cd4491d801f1e1c78f100000"],
                    lambda f, i: glyph(arrow2(24, 8, 8, 24), f, 2.4), (16, 16)),
    "not-allowed": (["forbidden", "no-drop", "dnd-no-drop", "crossed_circle", "circle", "03b6e0fcb3499374a867c041f52298f0"],
                    lambda f, i: glyph("M16 16 m-9 0 a9 9 0 1 0 18 0 a9 9 0 1 0 -18 0 M9.7 9.7 L22.3 22.3", f, 2.8), (16, 16)),
    "help": (["question_arrow", "whats_this", "left_ptr_help", "5c6cd98b3f3ebcb1f9c7f1c204630408", "d9ce0ab605698f320427677b458ad60b"],
             lambda f, i: badge(f, "M21.6 21.8 Q21.6 19.8 23.5 19.8 Q25.4 19.8 25.4 21.5 Q25.4 23 23.5 23.4 L23.5 24.6 M23.5 27 L23.5 27.1"), (6, 3)),
    "copy": (["dnd-copy", "1081e37283d90000800003c07f3ef6bf", "6407b0e94181790501fd1e167b474872", "b66166c04f8c3109214a4fbd64a50fc8"],
             lambda f, i: badge(f, "M23.5 20.5 L23.5 26.5 M20.5 23.5 L26.5 23.5"), (6, 3)),
    "alias": (["link", "dnd-link", "3085a0e285430894940527032f8b26df", "640fb0e74195791501fd1ed57b41487f", "a2a266d0498c3104214a47bd64ab0fc8"],
              lambda f, i: badge(f, "M20.8 26 Q21 21.3 25.6 21.3 M23.6 19.4 L25.8 21.3 L23.6 23.2"), (6, 3)),
    "context-menu": (["08ffe1cb5fe6fc01f906f1c063814ccf"], lambda f, i: badge(f, "M20.8 21.3 L26.2 21.3 M20.8 23.5 L26.2 23.5 M20.8 25.7 L26.2 25.7"), (6, 3)),
    "zoom-in": (["zoom_in", "f41c0e382c94c0958e07017e42b00462"], lambda f, i: glyph(MAG + " M10 13 L16 13 M13 10 L13 16", f, 2.4), (13, 13)),
    "zoom-out": (["zoom_out", "f41c0e382c97c0938e07017e42800402"], lambda f, i: glyph(MAG + " M10 13 L16 13", f, 2.4), (13, 13)),
    "vertical-text": (["048008013003cff3c00c801001200000"], lambda f, i: glyph("M5 11 Q5 16 8 16 Q5 16 5 21 M8 16 L24 16 M27 11 Q27 16 24 16 Q27 16 27 21 M16 13 L16 19", f, 2.2), (16, 16)),
    "grab": (["openhand", "fcf21c00b30f7e3f83fe0dfd12e71cff", "5aca4d189052212118709018842178c0"], lambda f, i: B.svg_hand(f), (16, 12)),
    "grabbing": (["closedhand", "208530c400c041818281048008011002"],
                 lambda f, i: W.format(f"<g fill='white' stroke='white' stroke-width='2.6' stroke-linejoin='round'>{FIST}</g><g fill='{f}'>{FIST}</g>"), (16, 16)),
    "pencil": (["draft", "color-picker"], lambda f, i: glyph("M7 25 L9 18 L21 6 L26 11 L14 23 Z M18 9 L23 14", f, 2.2), (7, 25)),
    "up-arrow": (["sb_up_arrow", "center_ptr"], lambda f, i: glyph("M16 5 L16 27 M9 12 L16 5 L23 12", f, 2.6), (16, 5)),
    "down-arrow": (["sb_down_arrow"], lambda f, i: glyph("M16 5 L16 27 M9 20 L16 27 L23 20", f, 2.6), (16, 27)),
    "left-arrow": (["sb_left_arrow"], lambda f, i: glyph("M5 16 L27 16 M12 9 L5 16 L12 23", f, 2.6), (5, 16)),
    "right-arrow": (["sb_right_arrow"], lambda f, i: glyph("M5 16 L27 16 M20 9 L27 16 L20 23", f, 2.6), (27, 16)),
}
for k, (al, fn, hot) in EXTRA.items():
    B.CURSORS[k] = (al, fn, hot, 1)
B.CURSORS["default"][0].extend(["default-arrow"])

data = json.load(open("/home/claude/ambiances/data/ambiances.json"))["ambiances"]
out = sys.argv[1]
os.makedirs(out, exist_ok=True)
for a in data:
    B.SIZES = [24, 30, 32, 36, 40, 48, 56, 64, 72, 96]
    print(B.build_cursors(a, out), len(os.listdir(os.path.join(out, "Ambiance-" + a["id"].capitalize(), "cursors"))))
