"""Rows of pictures of it moving, with the game's own movement maths (tools/pose.py). moves_look.py -- OUT NAME view[+view] shot shot ...
Shots as in tools/pose.py: walk:12,phase:.25,quad:1   act:Swing,t:.62   pose:Loom   cam=x/y/z/high/width/height"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import bpy, kit
from pose import body, put_all, read
from render import light, shot
out, name, view, shots = (lambda a: (a[0], a[1], a[2], a[3:]))(sys.argv[sys.argv.index("--") + 1:])
bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
rig, B = bpy.data.objects["Rig"], body()
light("studio", 4, 6)
bpy.ops.mesh.primitive_plane_add(size=80)
m = bpy.data.materials.new("floor"); m.use_nodes = True
next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (.02, .02, .022, 1)
bpy.context.active_object.data.materials.append(m)
at, high, size, pics = (0, -.8, 3.6), 9.6, (380, 330), []
for q in shots:
    if q.startswith("cam="):
        v = [float(x) for x in q[4:].split("/")]
        at, high, size = tuple(v[:3]), v[3], (int(v[4]), int(v[5]))
        continue
    put_all(rig, B.pose(**read(q)))
    dg = bpy.context.evaluated_depsgraph_get()
    low = {}
    for n in ("Body", "Scalp", "Mane", "LeftArmHair", "RightArmHair", "LeftLegHair", "RightLegHair"):
        e = bpy.data.objects[n].evaluated_get(dg).data
        p = np.empty(len(e.vertices) * 3, np.float32); e.vertices.foreach_get("co", p); p = p.reshape(-1, 3)
        low[n] = p[:, 2].min()
        if n == "Body":
            print(q, "high %.2f" % p[:, 2].max(), end=" low ")
    print(" ".join("%s %.2f" % (n, v) for n, v in low.items()))
    for v in view.split("+"):
        pics.append(shot(out + "/_m_%s.png" % name, v, at, high, size)[..., :3])
per = int(os.environ.get("PER", "5"))
rows = [np.concatenate(pics[i:i + per] + [np.zeros_like(pics[0])] * (per - len(pics[i:i + per])), 1) for i in range(0, len(pics), per)]
kit.save(out + "/moves_%s.png" % name, np.concatenate(rows, 0))
