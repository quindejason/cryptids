"""One glass tube of the roulette for the loading screen, the way the trend's tubes and our own roll look (Brady, 28 Dec 2026):
riveted steel cap and base, a glass cylinder, a white ring lamp under the cap, a red room around it.
Three pictures from one camera, 448 x 720 each (11.8 studs wide and 19 high where the monster stands, from 1.2 under the ground; the tube's floor at 1.5, the glass up to 13.7):
  front  cap, base, ring lamp and what the room leaves on the glass. Clear where you look through.
  light  the pale light inside: the back of the tube and its floor. The screen fades it in behind the shape when a lamp comes on.
  back   the floor inside when the lamp is off. It lies behind the feet, so it cannot be part of the front picture.
Sizes follow CinemaBuilders/ReelHall (radius 4.1), a little taller so that the Wendigo's antlers fit.
blender -b --factory-startup --python-exit-code 1 -P tube.py -- OUT_FOLDER"""
import bpy, sys, math, bmesh
from mathutils import Vector

out = sys.argv[sys.argv.index("--") + 1]
R, LOW, HIGH, TOP = 4.1, 1.5, 13.7, 15.6
bpy.ops.wm.read_factory_settings(use_empty=True)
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
bg.inputs[0].default_value, bg.inputs[1].default_value = (0.02, 0.004, 0.004, 1), 0.25


def principled(name, color, rough, metal=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = (*color, 1)
    p.inputs["Roughness"].default_value, p.inputs["Metallic"].default_value = rough, metal
    return m, p


def steel(name, dark, rust, amount):  # old plate: steel where it is rubbed, rust in the rest, pitted
    m, p = principled(name, dark, 0.5, 1)
    t = m.node_tree
    co, nz, ramp, mix, bump, fine = (t.nodes.new(k) for k in ("ShaderNodeTexCoord", "ShaderNodeTexNoise", "ShaderNodeValToRGB", "ShaderNodeMix", "ShaderNodeBump", "ShaderNodeTexNoise"))
    nz.inputs["Scale"].default_value, nz.inputs["Detail"].default_value, nz.inputs["Roughness"].default_value = 1.1, 8, 0.62
    fine.inputs["Scale"].default_value, fine.inputs["Detail"].default_value = 14, 4
    ramp.color_ramp.elements[0].position, ramp.color_ramp.elements[1].position = 0.5 - amount * 0.25, 0.62 - amount * 0.25
    mix.data_type = "RGBA"
    mix.inputs[6].default_value, mix.inputs[7].default_value = (*dark, 1), (*rust, 1)
    bump.inputs["Strength"].default_value, bump.inputs["Distance"].default_value = 0.5, 0.05
    t.links.new(co.outputs["Object"], nz.inputs["Vector"])
    t.links.new(co.outputs["Object"], fine.inputs["Vector"])
    t.links.new(nz.outputs[0], ramp.inputs[0])
    t.links.new(ramp.outputs[0], mix.inputs[0])
    t.links.new(mix.outputs[2], p.inputs["Base Color"])
    t.links.new(fine.outputs[0], bump.inputs["Height"])
    t.links.new(bump.outputs[0], p.inputs["Normal"])
    inv = t.nodes.new("ShaderNodeMath")  # rust is dull and no metal
    inv.operation = "SUBTRACT"
    inv.inputs[0].default_value = 1
    t.links.new(ramp.outputs[0], inv.inputs[1])
    t.links.new(inv.outputs[0], p.inputs["Metallic"])
    rough = t.nodes.new("ShaderNodeMapRange")
    rough.inputs[3].default_value, rough.inputs[4].default_value = 0.42, 0.9
    t.links.new(ramp.outputs[0], rough.inputs[0])
    t.links.new(rough.outputs[0], p.inputs["Roughness"])
    return m


PLATE = steel("Plate", (0.075, 0.073, 0.072), (0.1, 0.036, 0.02), 0.5)
BAND = steel("Band", (0.16, 0.16, 0.165), (0.1, 0.04, 0.022), 0.15)
RUBBER, _ = principled("Rubber", (0.012, 0.012, 0.013), 0.7)
FLOOR, _ = principled("Floor", (0.03, 0.031, 0.034), 0.55)
GLASS = bpy.data.materials.new("Glass")  # clear in front, a mirror at its edges: the way a real tube looks. No bending of light: a thick wall came out black at the sides
GLASS.use_nodes = True
gt = GLASS.node_tree
for n in list(gt.nodes):
    if n.type != "OUTPUT_MATERIAL":
        gt.nodes.remove(n)
lw, pw, mx, tr, gl = (gt.nodes.new(k) for k in ("ShaderNodeLayerWeight", "ShaderNodeMath", "ShaderNodeMixShader", "ShaderNodeBsdfTransparent", "ShaderNodeBsdfGlossy"))
lw.inputs["Blend"].default_value = 0.42
pw.operation = "MULTIPLY_ADD"
pw.inputs[1].default_value, pw.inputs[2].default_value = 0.9, 0.035
pw.use_clamp = True
gl.inputs["Roughness"].default_value = 0.05
gt.links.new(lw.outputs["Facing"], pw.inputs[0])
gt.links.new(pw.outputs[0], mx.inputs[0])
gt.links.new(tr.outputs[0], mx.inputs[1])
gt.links.new(gl.outputs[0], mx.inputs[2])
gt.links.new(mx.outputs[0], next(n for n in gt.nodes if n.type == "OUTPUT_MATERIAL").inputs[0])


def drum(name, r, z0, z1, mat, segs=96, bevel=0.04):
    bpy.ops.mesh.primitive_cylinder_add(vertices=segs, radius=r, depth=z1 - z0, location=(0, 0, (z0 + z1) / 2))
    o = bpy.context.object
    o.name = name
    o.data.materials.append(mat)
    if bevel:
        b = o.modifiers.new("B", "BEVEL")
        b.width, b.segments, b.limit_method = bevel, 2, "ANGLE"
    bpy.ops.object.shade_smooth()
    try:
        bpy.ops.object.shade_auto_smooth(angle=math.radians(40))
    except Exception:
        pass
    return o


def rivets(r, z, count, size, mat, turn=0.0):
    for i in range(count):
        a = turn + i / count * math.tau
        bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=size, location=(r * math.sin(a), -r * math.cos(a), z))
        o = bpy.context.object
        o.scale = (1, 1, 1)
        o.data.materials.append(mat)
        bpy.ops.object.shade_smooth()
        o["part"] = "front"


# base: a wide foot, a band with rivets, the seal the glass sits in, the floor inside
front = [
    drum("Foot", R + 0.72, 0.0, 0.5, PLATE),
    drum("BaseDrum", R + 0.55, 0.5, 1.18, PLATE),
    drum("BaseBand", R + 0.66, 1.0, 1.36, BAND),
    drum("BaseSeal", R + 0.2, 1.36, LOW + 0.08, RUBBER, bevel=0.02),
    # cap: seal, band, the riveted drum, a rim on top
    drum("CapSeal", R + 0.2, HIGH - 0.06, HIGH + 0.12, RUBBER, bevel=0.02),
    drum("CapBand", R + 0.66, HIGH + 0.12, HIGH + 0.52, BAND),
    drum("CapDrum", R + 0.55, HIGH + 0.4, TOP - 0.22, PLATE),
    drum("CapRim", R + 0.7, TOP - 0.34, TOP, BAND),
]
for o in front:
    o["part"] = "front"
rivets(R + 0.66, 1.18, 30, 0.085, BAND)
rivets(R + 0.66, HIGH + 0.32, 30, 0.085, BAND)
rivets(R + 0.55, (HIGH + 0.52 + TOP - 0.34) / 2, 22, 0.11, BAND, 0.07)
rivets(R + 0.7, TOP - 0.17, 30, 0.07, BAND, 0.05)

floor = drum("Floor", R - 0.02, LOW - 0.1, LOW, FLOOR, bevel=0)
floor["part"] = "back"

# the glass
bpy.ops.mesh.primitive_cylinder_add(vertices=128, radius=R, depth=HIGH - LOW, location=(0, 0, (LOW + HIGH) / 2), end_fill_type="NOTHING")
glass = bpy.context.object
glass.name = "Glass"
glass.data.materials.append(GLASS)
bpy.ops.object.shade_smooth()
glass["part"] = "front"

# the ring lamp under the cap: on in every tube, as in the trend
bpy.ops.mesh.primitive_torus_add(major_radius=2.95, minor_radius=0.13, major_segments=96, minor_segments=16, location=(0, 0, HIGH - 0.42))
ring = bpy.context.object
ring.name = "Ring"
rm = bpy.data.materials.new("RingLight")
rm.use_nodes = True
rt = rm.node_tree
for n in list(rt.nodes):
    if n.type != "OUTPUT_MATERIAL":
        rt.nodes.remove(n)
em = rt.nodes.new("ShaderNodeEmission")
em.inputs[0].default_value, em.inputs[1].default_value = (0.86, 0.93, 1, 1), 26
rt.links.new(em.outputs[0], next(n for n in rt.nodes if n.type == "OUTPUT_MATERIAL").inputs[0])
ring.data.materials.append(rm)
bpy.ops.object.shade_smooth()
ring["part"] = "front"
drum("RingMount", 3.6, HIGH - 0.3, HIGH - 0.05, RUBBER, bevel=0.02)["part"] = "front"  # dark inside the ring: the halo reads as a ring

# the light inside: the back half of the tube, pale, brighter under the lamp
bm = bmesh.new()
N, rows = 64, 24
grid = [[bm.verts.new(((R - 0.03) * math.cos(math.pi * i / N), (R - 0.03) * math.sin(math.pi * i / N), LOW + (HIGH + 0.5 - LOW) * j / rows)) for i in range(N + 1)] for j in range(rows + 1)]  # up behind the cap, so that no gap shows under it
for j in range(rows):
    for i in range(N):
        bm.faces.new((grid[j][i], grid[j][i + 1], grid[j + 1][i + 1], grid[j + 1][i]))
me = bpy.data.meshes.new("Back")
bm.to_mesh(me)
back = bpy.data.objects.new("Back", me)
s.collection.objects.link(back)
bk = bpy.data.materials.new("BackLight")
bk.use_nodes = True
bt = bk.node_tree
for n in list(bt.nodes):
    if n.type != "OUTPUT_MATERIAL":
        bt.nodes.remove(n)
co, sep, mr, ramp, e2 = (bt.nodes.new(k) for k in ("ShaderNodeTexCoord", "ShaderNodeSeparateXYZ", "ShaderNodeMapRange", "ShaderNodeValToRGB", "ShaderNodeEmission"))
mr.inputs[1].default_value, mr.inputs[2].default_value = LOW, HIGH
ramp.color_ramp.elements[0].color, ramp.color_ramp.elements[1].color = (0.24, 0.3, 0.36, 1), (0.8, 0.9, 1.0, 1)
ramp.color_ramp.elements[0].position, ramp.color_ramp.elements[1].position = 0.0, 0.92
bt.links.new(co.outputs["Object"], sep.inputs[0])
bt.links.new(sep.outputs["Z"], mr.inputs[0])
bt.links.new(mr.outputs[0], ramp.inputs[0])
bt.links.new(ramp.outputs[0], e2.inputs[0])
e2.inputs[1].default_value = 1.0
bt.links.new(e2.outputs[0], next(n for n in bt.nodes if n.type == "OUTPUT_MATERIAL").inputs[0])
back.data.materials.append(bk)
back["part"] = "light"
fl, fp = principled("FloorLit", (0.5, 0.56, 0.62), 0.6)
lit = drum("FloorLit", R - 0.02, LOW - 0.1, LOW + 0.005, fl, bevel=0)
lit["part"] = "light"


def lamp(at, to, power, size, color, name="L"):
    d = bpy.data.lights.new(name, "AREA")
    d.shape, d.size, d.size_y, d.energy, d.color = "RECTANGLE", size[0], size[1], power, color
    o = bpy.data.objects.new(name, d)
    s.collection.objects.link(o)
    o.location = at
    o.rotation_euler = (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
    return o


RED = (1, 0.07, 0.04)
room = [
    lamp((-15, 9, 10), (0, 0, 8), 1700, (3, 14), RED),  # the red room, from behind on both sides: the red edge on steel and glass
    lamp((15, 9, 10), (0, 0, 8), 1700, (3, 14), RED),
    lamp((-9, -24, 15), (0, 0, 9), 2600, (5, 5), (0.8, 0.86, 1)),  # cold light from the front, so that the steel reads as steel
    lamp((-3.4, -34, 8), (-3.4, 0, 8), 190, (0.35, 13), (0.9, 0.95, 1)),  # two tall slits far behind you: the streaks on the glass
    lamp((3.9, -34, 8), (3.9, 0, 8), 90, (0.16, 13), (0.9, 0.95, 1)),
]
down = bpy.data.lights.new("Down", "SPOT")  # what the ring throws down, for the lit floor
down.energy, down.spot_size, down.color = 5200, math.radians(110), (0.86, 0.93, 1)
dl = bpy.data.objects.new("Down", down)
s.collection.objects.link(dl)
dl.location = (0, 0, HIGH - 0.6)
dl["part"] = "light"

cd = bpy.data.cameras.new("C")
cam = bpy.data.objects.new("C", cd)
s.collection.objects.link(cam)
cd.sensor_fit, cd.sensor_height, cd.lens = "VERTICAL", 24, 24 / (19 / 30)  # 19 studs high where the monster stands: from 1.2 under the ground to 17.8
cd.shift_y = 3.8 / 19  # the eye is low (4.5), as in the trend's pictures: you look up into the cap and its ring, and the picture is moved up instead of tilted
cam.location, cam.rotation_euler = (0, -30, 4.5), (math.radians(90), 0, 0)
s.camera = cam
s.render.resolution_x, s.render.resolution_y, s.render.resolution_percentage = 448, 720, 100


def show(which):
    for o in s.objects:
        if o.get("part"):
            o.hide_render = o["part"] != which


show("front")
s.render.filepath = out + "/tube_front.png"
bpy.ops.render.render(write_still=True)
show("back")  # the floor inside, dark: it lies behind the feet, so it cannot be in the front picture
s.render.filepath = out + "/tube_back.png"
bpy.ops.render.render(write_still=True)
show("light")
for o in room:
    o.hide_render = True
s.cycles.film_transparent_glass = False
s.render.filepath = out + "/tube_light.png"
bpy.ops.render.render(write_still=True)
print("TUBE done")
