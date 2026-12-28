"""The hall's tall glass case from the front, for the loading screen: walnut, brass, and what a lamp leaves on its glass.
Clear where you look through the glass. blender -b --factory-startup --python-exit-code 1 -P case.py -- ArchiveThings.glb OUT.png
The kit comes from ../../source/archive/things.py (TallCase: 10.6 wide, 16.2 high, room inside from 2.2 to 14.6)."""
import bpy, sys, math
from mathutils import Vector

a = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=a[0])
LOOK = {"Walnut": ((0.036, 0.016, 0.008), 0.38, 0), "Brass": ((0.5, 0.34, 0.12), 0.3, 1), "Cloth": ((0.05, 0.012, 0.012), 0.95, 0)}
for o in list(bpy.data.objects):
    kind = next((k for k in LOOK if o.name.startswith("TallCase_" + k)), None)
    if not kind or o.name == "TallCase_Walnut2":  # Walnut2 is a loose board the game turns into place
        bpy.data.objects.remove(o)
        continue
    m = bpy.data.materials.new(kind)
    m.use_nodes = True
    p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = (*LOOK[kind][0], 1)
    p.inputs["Roughness"].default_value, p.inputs["Metallic"].default_value = LOOK[kind][1], LOOK[kind][2]
    if kind == "Walnut":  # grain: long dark streaks along the board, and a little of it in the shine
        t = m.node_tree
        co, mp, nz, mix = t.nodes.new("ShaderNodeTexCoord"), t.nodes.new("ShaderNodeMapping"), t.nodes.new("ShaderNodeTexNoise"), t.nodes.new("ShaderNodeMix")
        mp.inputs["Scale"].default_value = (9, 9, 0.5)
        nz.inputs["Scale"].default_value, nz.inputs["Detail"].default_value = 2.2, 6
        mix.data_type = "RGBA"
        mix.inputs[6].default_value, mix.inputs[7].default_value = (0.012, 0.005, 0.003, 1), (0.062, 0.028, 0.013, 1)
        t.links.new(co.outputs["Object"], mp.inputs["Vector"])
        t.links.new(mp.outputs["Vector"], nz.inputs["Vector"])
        t.links.new(nz.outputs[0], mix.inputs[0])
        t.links.new(mix.outputs[2], p.inputs["Base Color"])
    o.data.materials.clear()
    o.data.materials.append(m)
s = bpy.context.scene
s.render.engine = "CYCLES"
s.cycles.device, s.cycles.samples, s.cycles.use_denoising = "CPU", 96, True
s.cycles.film_transparent_glass = True
s.render.film_transparent = True
s.render.image_settings.file_format, s.render.image_settings.color_mode = "PNG", "RGBA"
s.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("W")
s.world = w
w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
bg.inputs[0].default_value, bg.inputs[1].default_value = (0, 0, 0, 1), 0

# the pane: the game makes it, here it is only there to catch the lamps
bpy.ops.mesh.primitive_plane_add(size=1, location=(0, -4.3, 8.4), rotation=(math.radians(90), 0, 0))
pane = bpy.context.object
pane.scale = (9.3, 12.5, 1)
g = bpy.data.materials.new("Glass")
g.use_nodes = True
p = next(n for n in g.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
p.inputs["Transmission Weight"].default_value, p.inputs["Roughness"].default_value, p.inputs["IOR"].default_value = 1, 0.06, 1.5
pane.data.materials.append(g)


def lamp(at, to, power, size, color):
    d = bpy.data.lights.new("L", "AREA")
    d.shape, d.size, d.size_y, d.energy, d.color = "RECTANGLE", size[0], size[1], power, color
    o = bpy.data.objects.new("L", d)
    s.collection.objects.link(o)
    o.location = at
    o.rotation_euler = (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler()


lamp((-6, -16, 21), (0, -5, 9), 9000, (3, 3), (1, 0.84, 0.62))  # the hall's lamp: lights the wood and the brass
for x, wide, power in ((-2.5, 0.5, 120), (-1.5, 0.14, 60), (3.3, 0.2, 40)):  # tall windows far behind you: the streaks on the glass
    d = bpy.data.lights.new("W", "AREA")
    d.shape, d.size, d.size_y, d.energy, d.color = "RECTANGLE", wide, 15, power, (1, 0.93, 0.8)
    o = bpy.data.objects.new("W", d)
    s.collection.objects.link(o)
    o.location, o.rotation_euler = (x, -30, 9.5), (math.radians(90), math.radians(9), 0)  # it has to stand square in front of the pane to be mirrored in it
cd = bpy.data.cameras.new("C")
cam = bpy.data.objects.new("C", cd)
s.collection.objects.link(cam)
cd.type, cd.ortho_scale = "ORTHO", 16.6
cam.location, cam.rotation_euler = (0, -60, 8.15), (math.radians(90), 0, 0)
s.camera = cam
s.render.resolution_x, s.render.resolution_y, s.render.resolution_percentage = 352, 512, 100  # 11.4 wide, 16.6 high
s.render.filepath = a[1]
bpy.ops.render.render(write_still=True)
print("CASE done")
