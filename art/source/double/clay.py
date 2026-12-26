"""Clay pictures of the sculpt, all sides beside each other: clay.py OUT"""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, bpy
out = sys.argv[sys.argv.index("--") + 1]
kit.fresh()
for n in spec.PARTS:
    o = kit.recall(n, out + "/hi_%s.npz" % n)
    if n.startswith("Left"):
        kit.mirror(o, n.replace("Left", "Right"))
pics = []
for name, v in (("front", "front"), ("three", "three2"), ("left", "left"), ("rear", (-.6, 1, .15)), ("back", "back")):
    p = out + "/clay_%s.png" % name
    kit.look(p, (520, 860), (0, -.6 if v in ("left",) else 0, 3.9), 8.6, v)
    pics.append(kit.load(p))
kit.side_by_side(out + "/clay.png", pics)
pics = []
for k in ("face", "side", "hand", "nape"):
    v, at, h, size = spec.CLOSE[k]
    p = out + "/clay_c_%s.png" % k
    kit.look(p, (620, 760), at, h, (-.6, 1, .15) if v == "rear" else v)
    pics.append(kit.load(p))
kit.side_by_side(out + "/clay_close.png", pics)
