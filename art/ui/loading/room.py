"""The room behind the tubes of the loading screen: the cellar of our own roll (CinemaBuilders/ReelHall), red lamps on a stone wall,
steel posts, a wet floor with the rail. 1024 x 432: wider than any phone, because the screen fits it by its height and cuts the sides.
It stands still behind the row; the eye is where tube.py has it, so the tubes stand on this floor: the ground under them is at
78.8 % of the height (FLOOR_LINE in the script).
blender -b --factory-startup --python-exit-code 1 -P room.py -- OUT.png"""
import bpy, sys, math, random
from mathutils import Vector

out = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
s = bpy.context.scene
s.render.engine = "CYCLES"
s.cycles.device, s.cycles.samples, s.cycles.use_denoising = "CPU", 128, True
s.render.image_settings.file_format, s.render.image_settings.color_mode = "PNG", "RGB"
s.view_settings.view_transform = "Standard"
w = bpy.data.worlds.new("W")
s.world = w
w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
bg.inputs[0].default_value, bg.inputs[1].default_value = (0, 0, 0, 1), 0
rng = random.Random(7)


def mat(name, color, rough, metal=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = (*color, 1)
    p.inputs["Roughness"].default_value, p.inputs["Metallic"].default_value = rough, metal
    return m, p


def box(name, size, at, m, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=at, rotation=rot)
    o = bpy.context.object
    o.name, o.scale = name, size
    o.data.materials.append(m)
    return o


# stone wall: blocks with deep joints
STONE, sp = mat("Stone", (0.09, 0.08, 0.075), 0.85)
t = STONE.node_tree
co, mp, br, bump, nz, mix = (t.nodes.new(k) for k in ("ShaderNodeNewGeometry", "ShaderNodeMapping", "ShaderNodeTexBrick", "ShaderNodeBump", "ShaderNodeTexNoise", "ShaderNodeMix"))  # the place in the room, not in the box: a scaled box has only one stone
mp.inputs["Rotation"].default_value = (math.radians(90), 0, 0)
br.inputs["Scale"].default_value = 0.3
br.inputs["Mortar Size"].default_value, br.inputs["Mortar Smooth"].default_value, br.inputs["Bias"].default_value = 0.03, 0.4, -0.3
br.inputs["Color1"].default_value, br.inputs["Color2"].default_value, br.inputs["Mortar"].default_value = (0.11, 0.1, 0.095, 1), (0.065, 0.058, 0.055, 1), (0.012, 0.011, 0.011, 1)
nz.inputs["Scale"].default_value, nz.inputs["Detail"].default_value = 0.5, 8
mix.data_type, mix.blend_type = "RGBA", "MULTIPLY"
mix.inputs[0].default_value = 0.7
bump.inputs["Strength"].default_value, bump.inputs["Distance"].default_value = 1, 0.5
t.links.new(co.outputs["Position"], mp.inputs["Vector"])
t.links.new(mp.outputs[0], br.inputs["Vector"])
t.links.new(co.outputs["Position"], nz.inputs["Vector"])
t.links.new(br.outputs["Color"], mix.inputs[6])
t.links.new(nz.outputs[0], mix.inputs[7])
t.links.new(mix.outputs[2], sp.inputs["Base Color"])
t.links.new(br.outputs["Fac"], bump.inputs["Height"])
bump.invert = True
t.links.new(bump.outputs[0], sp.inputs["Normal"])
FLOOR, fp = mat("Floor", (0.03, 0.03, 0.032), 0.22)  # wet concrete
ft = FLOOR.node_tree
fn, fr, fg = ft.nodes.new("ShaderNodeTexNoise"), ft.nodes.new("ShaderNodeMapRange"), ft.nodes.new("ShaderNodeNewGeometry")
fn.inputs["Scale"].default_value, fn.inputs["Detail"].default_value = 0.16, 6
ft.links.new(fg.outputs["Position"], fn.inputs["Vector"])
fr.inputs[1].default_value, fr.inputs[2].default_value, fr.inputs[3].default_value, fr.inputs[4].default_value = 0.42, 0.56, 0.1, 0.75
ft.links.new(fn.outputs[0], fr.inputs[0])
ft.links.new(fr.outputs[0], fp.inputs["Roughness"])  # puddles: smooth where the noise is low
STEEL, _ = mat("Steel", (0.05, 0.05, 0.052), 0.5, 1)
RAIL, _ = mat("Rail", (0.3, 0.3, 0.31), 0.3, 1)
DARK, _ = mat("Dark", (0.02, 0.02, 0.021), 0.8)
WOOD, _ = mat("Wood", (0.05, 0.035, 0.025), 0.8)

W = 150
box("Wall", (W, 2, 26), (0, 20, 11), STONE)
box("Ground", (W, 80, 1), (0, -10, -0.5), FLOOR)
box("Ceiling", (W, 80, 2), (0, -10, 22), DARK)
for y in range(-24, 19, 6):  # beams under the ceiling, towards you
    box("Joist", (W, 0.7, 1.1), (0, y, 20.5), STEEL)
haze = box("Haze", (W, 60, 23), (0, -6, 11), DARK)  # damp air: the red hangs in it
hz = bpy.data.materials.new("Haze")
hz.use_nodes = True
ht = hz.node_tree
for n in list(ht.nodes):
    if n.type != "OUTPUT_MATERIAL":
        ht.nodes.remove(n)
vs = ht.nodes.new("ShaderNodeVolumeScatter")
vs.inputs["Density"].default_value = 0.007
ht.links.new(vs.outputs[0], next(n for n in ht.nodes if n.type == "OUTPUT_MATERIAL").inputs["Volume"])
haze.data.materials.clear()
haze.data.materials.append(hz)
box("Trench", (W, 6.6, 0.05), (0, 0, 0.0), DARK)
for y in (-2.4, 2.4):
    box("Rail", (W, 0.22, 0.16), (0, y, 0.1), RAIL)
for x in range(-66, 67, 11):  # steel posts against the wall, a beam over them
    box("Post", (0.7, 0.7, 21), (x + 5.5, 18.6, 10.5), STEEL)
    box("Foot", (1.3, 1.3, 0.5), (x + 5.5, 18.6, 0.25), STEEL)
box("Beam", (W, 0.8, 0.9), (0, 18.6, 17.2), STEEL)
box("Pipe", (W, 0.5, 0.5), (0, 18.7, 14.2), DARK)
box("Pipe", (W, 0.3, 0.3), (0, 18.8, 13.4), STEEL)
for i in range(16):  # crates and drums left along the wall
    x = rng.uniform(-60, 60)
    k = rng.uniform(1.4, 2.6)
    box("Crate", (k, k, k * rng.uniform(0.7, 1.2)), (x, 17.4 + rng.uniform(-0.6, 0.6), k * 0.45), WOOD, (0, 0, rng.uniform(-0.5, 0.5)))

RED = bpy.data.materials.new("Red")
RED.use_nodes = True
rt = RED.node_tree
for n in list(rt.nodes):
    if n.type != "OUTPUT_MATERIAL":
        rt.nodes.remove(n)
em = rt.nodes.new("ShaderNodeEmission")
em.inputs[0].default_value, em.inputs[1].default_value = (1, 0.05, 0.025, 1), 9
rt.links.new(em.outputs[0], next(n for n in rt.nodes if n.type == "OUTPUT_MATERIAL").inputs[0])
for x in range(-66, 67, 22):  # the red lamps: a cage lamp on every second bay
    bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=0.42, depth=1.3, location=(x, 18.5, 9.8))
    bpy.context.object.data.materials.append(RED)
    box("Cage", (1.2, 0.9, 0.2), (x, 18.6, 10.6), STEEL)
    d = bpy.data.lights.new("Glow", "POINT")
    d.energy, d.color, d.shadow_soft_size = 2600, (1, 0.07, 0.04), 0.6
    o = bpy.data.objects.new("Glow", d)
    s.collection.objects.link(o)
    o.location = (x, 16.6, 9.8)
d = bpy.data.lights.new("Cold", "AREA")  # the little cold light that falls in from the front, so that the floor is not a black hole
d.shape, d.size, d.size_y, d.energy, d.color = "RECTANGLE", 60, 6, 1500, (0.55, 0.68, 0.9)
o = bpy.data.objects.new("Cold", d)
s.collection.objects.link(o)
o.location, o.rotation_euler = (0, -20, 19), (math.radians(35), 0, 0)

cd = bpy.data.cameras.new("C")
cam = bpy.data.objects.new("C", cd)
s.collection.objects.link(cam)
HIGH = 19 / 0.66  # the tubes' picture is 19 studs high and takes 0.66 of the screen
cd.sensor_fit, cd.sensor_height, cd.lens = "VERTICAL", 24, 24 / (HIGH / 30)
cd.shift_y = 3.8 / HIGH
cam.location, cam.rotation_euler = (0, -30, 4.5), (math.radians(90), 0, 0)
s.camera = cam
s.render.resolution_x, s.render.resolution_y, s.render.resolution_percentage = 1024, 432, 100
s.render.filepath = out
bpy.ops.render.render(write_still=True)
print("ROOM done")
