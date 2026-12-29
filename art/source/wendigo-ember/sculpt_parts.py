"""sculpt_parts.py OUT Torso Core (the other parts are the Wendigo's: copy its hi_*.npz)"""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import body, kit
a = sys.argv[sys.argv.index("--") + 1:]
kit.fresh()
for n in a[1:]:
    o = body.PARTS[n]()
    kit.keep(o, a[0] + "/hi_%s.npz" % n)
    print(n, kit.tris(o), flush=True)
