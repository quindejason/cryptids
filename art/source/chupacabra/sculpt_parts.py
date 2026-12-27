"""Sculpts him: sculpt_parts.py OUT [voxel] [head | arm | leg]  -> hi_Body.npz (one skin, both halves), hi_Eyes.npz, hi_Mouth.npz"""
import sys, os, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import body, kit
a = sys.argv[sys.argv.index("--") + 1:]
kit.fresh()
vox = float(a[1]) if len(a) > 1 else .0135
only = a[2] if len(a) > 2 else None
for n, make in (("Eyes", body.eyes), ("Mouth", body.mouth), ("Body", lambda: kit.from_field("Body", body.whole(body.body(vox, only)) if only != "arm" else body.body(vox, only)))):
    t = time.time()
    o = make()
    kit.keep(o, a[0] + "/hi_%s.npz" % n)
    print(n, kit.tris(o), "%.1fs" % (time.time() - t), flush=True)
