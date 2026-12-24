"""The sculpt beside Brady's sheet, at the same scale. compare.py OUT [close]"""
import sys, os
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import kit
a = sys.argv[sys.argv.index("--") + 1:]
out = a[0]
kit.fresh()
for n in ("Head", "Jaw", "Antlers", "Torso", "LeftArm", "LeftLeg"):
    p = out + "/hi_%s.npz" % n
    if not os.path.exists(p):
        continue
    o = kit.recall(n, p)
    if n.startswith("Left"):
        kit.mirror(o, n.replace("Left", "Right"))
sheet = kit.load(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../our-four/wendigo-sheet.png"))[:, :, :3]
S, pics = 88, []
if len(a) < 2:
    for v, mid in (("front", 275), ("left", 800), ("back", 1273)):
        h = 200
        kit.look(out + "/_c.png", (2 * h, 1016), at=(0, 0, 500 / S - 8 / S + .09), high=1016 / S, view=v)
        pics += [sheet[4:1020, mid - h:mid + h], kit.load(out + "/_c.png")]
else:                                                   # name: view, middle, half width, z of the middle, height in studs
    for v, mid, y, z, high, wide in {"head": (("front", 278, 0, 9.6, 3.7, 4.2), ("left", 800, -.75, 9.6, 3.7, 3.6)), "mid": (("front", 275, 0, 7.0, 3.6, 3.4), ("left", 800, 0, 7.0, 3.6, 2.6), ("back", 1273, 0, 7.0, 3.6, 3.4)),
                                     "low": (("front", 272, 0, 2.4, 5.2, 4.2), ("left", 800, -.1, 2.4, 5.2, 3.2))}[a[1]]:
        H = 900
        k = H / (high * S)
        w = int(wide * S * k)
        kit.look(out + "/_c.png", (w, H), at=(0, y, z), high=high, view=v)
        yy = np.clip(1000 - (z + high / 2) * S + np.arange(H) / k, 0, 1023).astype(int)
        xx = np.clip(mid + (y * S if v == "left" else 0) - wide * S / 2 + np.arange(w) / k, 0, 1535).astype(int)
        pics += [sheet[yy][:, xx], kit.load(out + "/_c.png")]
kit.side_by_side(out + "/compare.png", pics)
