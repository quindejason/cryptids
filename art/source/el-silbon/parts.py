"""Sculpts the parts named after the output folder and stores them there. Run one or two at a time."""
import sys, os, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import skin, cloth, kit
a = sys.argv[sys.argv.index("--") + 1:]
kit.fresh()
for n in a[1:]:
    t = time.time()
    o = getattr(skin, n, None) or getattr(cloth, n)
    o = o()
    kit.keep(o, a[0] + "/hi_%s.npz" % o.name)
    print(o.name, kit.tris(o), "%.1fs" % (time.time() - t), flush=True)
