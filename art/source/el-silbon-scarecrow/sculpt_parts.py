"""Sculpts and stores the parts. sculpt_parts.py OUT [names]"""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
A = sys.argv[sys.argv.index("--") + 1:]
kit.fresh()
for n in A[1:] or spec.PARTS: o = getattr(body, n.lower())(); kit.keep(o, A[0] + "/hi_%s.npz" % o.name); print(o.name, kit.tris(o), flush=True)
