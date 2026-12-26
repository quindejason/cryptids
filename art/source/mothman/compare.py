"""The sculpt beside Brady's sheet, at the same scale. compare.py OUT [front | side | three]"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec
a = sys.argv[sys.argv.index("--") + 1:]
out = a[0]
kit.fresh()
for n in spec.PARTS:
    o = kit.recall(n, out + "/hi_%s.npz" % n)
    if n.startswith("Left"):
        kit.mirror(o, n.replace("Left", "Right"))
sheet = kit.load(os.path.join(HERE, "../../our-four/" + spec.PICTURE))[:, :, :3]
pics = []
H = 1000
for name, view, mid, base, S in (("front", "front", 765, 1001, 52.3), ("side", "right", 770, 470, 48)):
    if len(a) > 1 and a[1] != name:
        continue
    high, wide, z = 10.4, 5.2, 4.9
    k = H / (high * S)
    w = int(wide * S * k)
    kit.look(out + "/_c.png", (w, H), at=(0, 0, z), high=high, view=view)
    yy = np.clip(base - (z + high / 2) * S + np.arange(H) / k, 0, 1023).astype(int)
    xx = np.clip(mid - wide * S / 2 + np.arange(w) / k, 0, 1535).astype(int)
    pics += [np.clip(sheet[yy][:, xx] * 1.5, 0, 1), kit.load(out + "/_c.png")]
kit.look(out + "/_c.png", (560, H), at=(0, 0, 4.9), high=10.4, view="three")
pics.append(kit.load(out + "/_c.png"))
kit.side_by_side(out + "/compare.png", pics)
