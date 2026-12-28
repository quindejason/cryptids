"""Pictures of the empty skin falling. skin_look.py -- OUT NAME frame frame ..."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import bpy, kit
from render import light, shot
a = sys.argv[sys.argv.index("--") + 1:]
out, name, frames = a[0], a[1], [int(x) for x in a[2:]]
D = np.load(out + "/skin/sim.npz"); F, tri, reg = D["F"], D["tri"], D["reg"]
kit.fresh(); light("studio", 2, 6)
COL = [(.62, .40, .28), (.10, .16, .30), (.62, .40, .28), (.05, .05, .06), (.03, .02, .015)]
ob = kit.mesh_from("S", F[0], tri)
for i, c in enumerate(COL):
    m = bpy.data.materials.new("m%d" % i); m.use_nodes = True; m.use_backface_culling = False
    n = m.node_tree; b = next(x for x in n.nodes if x.type == "BSDF_PRINCIPLED"); b.inputs["Roughness"].default_value = .7
    g, mx = n.nodes.new("ShaderNodeNewGeometry"), n.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"
    mx.inputs[6].default_value, mx.inputs[7].default_value = (*c, 1), (.16, .012, .01, 1)
    n.links.new(g.outputs["Backfacing"], mx.inputs[0]); n.links.new(mx.outputs[2], b.inputs["Base Color"])
    ob.data.materials.append(m)
fr = np.array([np.bincount(reg[t]).argmax() for t in tri]); ob.data.polygons.foreach_set("material_index", fr.astype(np.int32))
bpy.ops.mesh.primitive_plane_add(size=60); m = bpy.data.materials.new("f"); m.use_nodes = True
next(x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (.09, .075, .055, 1); bpy.context.active_object.data.materials.append(m)
pics = []
for i in frames:
    kit.set_coords(ob, F[i])
    pics.append(shot(out + "/_s.png", (-.55, -1, .75), (0, 1.7, 1.5), 7.4, (460, 420))[..., :3])
kit.save(out + "/skin_%s.png" % name, np.concatenate([np.concatenate(pics[i:i + 4], 1) for i in range(0, len(pics), 4)], 0))
