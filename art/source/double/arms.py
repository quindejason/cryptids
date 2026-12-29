"""arms.py -- OUT : OUT/arms/rigged.blend, in which the arms are pieces of their own, for tools/hands.py double OUT/arms look rest Swing:.48 ..."""
import sys, os
import bpy, bmesh
out = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
b = bpy.data.objects["Body"]
for s in ("Left", "Right"):
    o = b.copy()
    o.data, o.name = b.data.copy(), s + "Arm"
    bpy.context.scene.collection.objects.link(o)
    mine = {g.index for g in o.vertex_groups if g.name.startswith((s + "UpperArm", s + "LowerArm", s + "Hand"))}
    m = bmesh.new()
    m.from_mesh(o.data)
    w = m.verts.layers.deform.active
    bmesh.ops.delete(m, geom=[v for v in m.verts if not v[w] or max(v[w].items(), key=lambda q: q[1])[0] not in mine], context="VERTS")
    m.to_mesh(o.data)
    m.free()
os.makedirs(out + "/arms", exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=out + "/arms/rigged.blend")
