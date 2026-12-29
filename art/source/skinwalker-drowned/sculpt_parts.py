"""Sculpts the named parts and stores them: sculpt_parts.py -- OUT Head Eyes Teeth Body Looker Peeper Lock Shell"""
import sys, os, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import body, kit
a = sys.argv[sys.argv.index("--") + 1:]
kit.fresh()
for n in a[1:]:
    t = time.time()
    o = body.PARTS[n]()
    kit.keep(o, a[0] + "/hi_%s.npz" % n)
    print(n, kit.tris(o), "%.1fs" % (time.time() - t), flush=True)
