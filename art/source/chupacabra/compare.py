"""The sculpt beside Brady's sheet, at the same scale. compare.py OUT [all | face | hand | low | three ...]"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec
a = sys.argv[sys.argv.index("--") + 1:]
out, S = a[0], spec.S
kit.fresh()
for n in ("Body", "Eyes", "Mouth"):
    if os.path.exists(out + "/hi_%s.npz" % n):
        kit.recall(n, out + "/hi_%s.npz" % n)
sheet = kit.load(os.path.join(HERE, "../../our-four", spec.PICTURE))[:, :, :3]
SHOTS = {"all": [("front", 0, 3.45, 7.2, 4.4), ("right", -1.2, 3.45, 7.2, 5.9), ("back", 0, 3.45, 7.2, 4.4)], "face": [("front", .12, 5.5, 2.4, 2.4), ("right", -3.05, 5.5, 2.4, 2.4)],
         "hand": [("front", 1.65, 2.3, 2.0, 1.3), ("right", -1.65, 2.3, 2.0, 1.3)], "low": [("front", 1.3, 1.2, 2.6, 1.9), ("right", 0, 1.2, 2.6, 3.0)]}
for what in a[1:] or ["all"]:
    pics = []
    if what in SHOTS:
        for v, mid, z, high, wide in SHOTS[what]:
            H = 900
            k = H / (high * S)
            w = int(wide * S * k)
            at = {"front": (mid, 0, z), "back": (mid, 0, z), "right": (0, mid, z)}[v]
            kit.look(out + "/_c.png", (w, H), at=at, high=high, view=v)
            side = {"front": mid, "back": -mid, "right": -mid}[v]
            yy = np.clip(spec.BASE - (z + high / 2) * S + np.arange(H) / k, 0, sheet.shape[0] - 1).astype(int)
            xx = np.clip(spec.MID[v] + side * S - wide * S / 2 + np.arange(w) / k, 0, sheet.shape[1] - 1).astype(int)
            pics += [np.clip(sheet[yy][:, xx] * 1.3, 0, 1), kit.load(out + "/_c.png")[:, :, :3]]
    else:
        view, at, high = {"three": ("three", (0, -1.2, 3.5), 7.4), "face3": ("three", (0, -3.2, 5.5), 2.6), "rear": ((-.6, 1, .25), (0, -.8, 3.6), 7.4)}[what]
        kit.look(out + "/_c.png", (1000, 900), at=at, high=high, view=view)
        pics = [kit.load(out + "/_c.png")[:, :, :3]]
    kit.side_by_side(out + "/compare_%s.png" % what, pics)
