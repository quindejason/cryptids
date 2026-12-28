"""Clay pictures of the sculpt: clay.py -- OUT full | face"""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import numpy as np
import kit, spec, bpy, body
from render import light, shot
out, kind = sys.argv[sys.argv.index("--") + 1:][:2]
kit.fresh()
def mat(n, c, r):
    m = bpy.data.materials.new(n); m.use_nodes = True
    p = next(q for q in m.node_tree.nodes if q.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = (*c, 1); p.inputs["Roughness"].default_value = r
    return m
M = {"Head": mat("s", (.42, .40, .38), .6), "Eyes": mat("e", (.75, .74, .70), .1), "Teeth": mat("t", (.5, .42, .25), .3)}
M["Body"] = M["Head"]
for n in spec.PARTS:
    p = out + "/hi_%s.npz" % n
    if os.path.exists(p):
        o = kit.recall(n, p); o.data.materials.append(M[n])
        if n == "Body":
            kit.mirror(o, "Right")
light("studio", 5, 10)
if kind == "face":
    H = tuple(body.HEAD + (0, 0, -.05))
    row = [shot(out + "/_c%d.png" % i, v, H, 1.75, (620, 700)) for i, v in enumerate(("front", "three2", "left"))]
    kit.save(out + "/clay_face.png", np.concatenate(row, 1)[..., :3])
else:
    row = [shot(out + "/_c%d.png" % i, v, (0, -.1, 4.7), 10, (560, 900)) for i, v in enumerate(("front", "three2", "left", "back"))]
    kit.save(out + "/clay.png", np.concatenate(row, 1)[..., :3])
