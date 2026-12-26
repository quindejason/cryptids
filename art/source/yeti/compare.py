"""The sculpt beside Brady's sheet, at the same scale. compare.py OUT [head | mid | low]"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec
a = sys.argv[sys.argv.index("--") + 1:]
out, S = a[0], spec.S
kit.fresh()
for n in spec.PARTS:
    p = out + "/hi_%s.npz" % n
    if os.path.exists(p):
        o = kit.recall(n, p)
        if n.startswith("Left"):
            kit.mirror(o, n.replace("Left", "Right"))
sheet = kit.load(os.path.join(HERE, "../../our-four", spec.PICTURE))[:, :, :3]
shots = {"all": [(v, 0 if v != "right" else -.6, 4.75, 9.9, 6.3 if v != "right" else 5.0) for v in spec.MID], "face": [("front", 0, 7.9, 2.4, 2.4), ("right", -1.9, 7.9, 2.4, 2.4)],
         "low": [("front", 1.4, .7, 1.8, 2.4), ("right", 0, .7, 1.8, 3.6)], "hand": [("front", 2.3, 2.9, 2.8, 1.9), ("right", -1.0, 2.9, 2.8, 1.9)]}[a[1] if len(a) > 1 else "all"]
pics = []
for v, mid, z, high, wide in shots:
    H = 900
    k = H / (high * S)
    w = int(wide * S * k)
    at = {"front": (mid, 0, z), "back": (mid, 0, z), "right": (0, mid, z)}[v]
    kit.look(out + "/_c_%s.png" % (a[1] if len(a) > 1 else "all"), (w, H), at=at, high=high, view=v)
    side = {"front": mid, "back": -mid, "right": -mid}[v]
    yy = np.clip(spec.BASE - (z + high / 2) * S + np.arange(H) / k, 0, sheet.shape[0] - 1).astype(int)
    xx = np.clip(spec.MID[v] + side * S - wide * S / 2 + np.arange(w) / k, 0, sheet.shape[1] - 1).astype(int)
    pics += [np.clip(sheet[yy][:, xx] * 1.3, 0, 1), kit.load(out + "/_c_%s.png" % (a[1] if len(a) > 1 else "all"))]
kit.side_by_side(out + "/compare_%s.png" % (a[1] if len(a) > 1 else "all"), pics)
