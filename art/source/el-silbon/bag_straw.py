"""The scarecrow's colours for the sack of bag.py: the mesh is the same, only the picture is another.
  bag_straw.py -- OUT StrawSack.glb Cloth_color.png    OUT holds sack.blend. Writes OUT/straw.blend; then bag.py -- OUT2 OUT/straw.blend StrawSack, of which only _color is used"""
import sys
import bpy

out, glb, pic = sys.argv[sys.argv.index("--") + 1:][:3]
bpy.ops.wm.open_mainfile(filepath=out + "/sack.blend")
old = bpy.data.objects["Sack"]
old.name = "SackWas"
bpy.ops.import_scene.gltf(filepath=glb)
new = next(o for o in bpy.context.selected_objects if o.type == "MESH" and o.name.split(".")[0] == "Sack")
bpy.context.view_layer.update()
new.data.transform(new.matrix_world)
new.name = "Sack"
new.parent = None
new.matrix_world.identity()
m = bpy.data.materials.new("StrawCloth")
m.use_nodes = True
t = m.node_tree.nodes.new("ShaderNodeTexImage")
t.image = bpy.data.images.load(pic)
t.image.name = "Straw_color"
new.data.materials.clear()
new.data.materials.append(m)
bpy.data.objects.remove(old)
for o in list(bpy.data.objects):
    if o.name.startswith("SackInside.") or o.name == "SackOpen":
        bpy.data.objects.remove(o)
if "SackOpen" not in bpy.data.objects and "SackInside" not in bpy.data.objects:
    raise SystemExit("no inside")
bpy.ops.wm.save_as_mainfile(filepath=out + "/straw.blend")
