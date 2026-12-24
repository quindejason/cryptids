# scene.py : the pieces put together the way MapKit does it (thatch, eave, ridge, zinc), to check them before they are in Roblox.
#   b.sh village/scene.py      writes village_scene.png
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import props
from props import *
from mathutils import Matrix

r = R(1)
made = build(["Thatch1", "Thatch2", "ThatchEave", "ThatchRidge", "ZincSheet1", "ZincSheet2", "ZincSheet3", "Moriche1", "Moriche2", "Reeds", "Chair", "Harp", "Cuatro", "Canoe", "LoneTree", "Grass"])
T, X = lambda *a: Matrix.Translation(a), lambda a: Matrix.Rotation(math.radians(a), 4, "X")
Z, Y = lambda a: Matrix.Rotation(math.radians(a), 4, "Z"), lambda a: Matrix.Rotation(math.radians(a), 4, "Y")


def put(name, m, s=(1, 1, 1)):
    for o in made[name]:
        c = o.copy()
        c.matrix_world = m @ Matrix.Diagonal((*s, 1))
        bpy.context.scene.collection.objects.link(c)


def box(size, m, color):
    bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.object
    o.matrix_world = m @ Matrix.Diagonal((*size, 1))
    a = bpy.data.materials.new("m")
    a.use_nodes = True
    b = next(n for n in a.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Roughness"].default_value = 0.9
    o.data.materials.append(a)


def house(at, w, d, h, rise, roof):
    box((w, d, h), at @ T(0, 0, h / 2), (0.42, 0.40, 0.34) if roof == "palm" else (0.20, 0.33, 0.36))
    a = math.atan(rise / (d / 2))
    wide = w + 3.4
    for e in (0, 1):
        long = (d / 2 + 1.7) / math.cos(a) + (0.8 if roof == "palm" else 0)
        cf = at @ T(0, 0, h + rise + 0.15) @ Z(e * 180) @ X(math.degrees(a))       # -y now runs down the slope
        box((wide, long, 0.5 if roof == "palm" else 0.16), cf @ T(0, -long / 2, 0.1 if roof == "palm" else 0), (0.05, 0.04, 0.025))
        if roof == "palm":
            n = max(1, round(wide / 7))
            ww = (wide + 0.8) / n
            rows = max(2, round(long / 2.3))
            step = long / rows
            for k in range(rows):
                for i in range(n):
                    m = cf @ T(-(wide + 0.8) / 2 + (i + 0.5) * ww + r.uniform(-0.25, 0.25), -k * step + 0.2, 0.36) @ X(-12.5 + r.uniform(-1.2, 1.2))
                    put("Thatch%d" % r.integers(1, 3), m, ((ww + 0.5) / 8, (step + 1.35) / 3.5, 1))
            edge = cf @ T(0, -long, 0)
            flat = T(*edge.translation) @ (at.to_3x3().to_4x4() @ Z(e * 180))
            for i in range(n):
                put("ThatchEave", flat @ T(-(wide + 0.8) / 2 + (i + 0.5) * ww, 0.25, 0.55), ((ww + 0.4) / 8, 1, r.uniform(0.7, 0.95)))
        else:
            n = round(wide / 2.9)
            ww = wide / n
            for i in range(n):
                long2 = long + r.uniform(0.05, 0.45)
                put("ZincSheet%d" % r.integers(1, 4), cf @ T(-wide / 2 + (i + 0.5) * ww, 0, 0.19 + (i % 2) * 0.05), ((ww + 0.2) / 3, long2 / 8, 1))
    if roof == "palm":
        n = max(1, round((w + 2) / 7))
        for i in range(n):
            put("ThatchRidge", at @ T(-(w + 2) / 2 + (i + 0.5) * (w + 2) / n, 0, h + rise + 0.25) @ Z((i % 2) * 180), (((w + 2) / n + 0.3) / 8, 1, 1))


for obs in made.values():
    for o in obs:
        o.location = (0, 0, -500)
        o.hide_render = False
box((400, 400, 1), T(0, 0, -0.5), (0.16, 0.10, 0.06))
house(T(0, 0, 0), 24, 18, 13, 6.5, "palm")
house(T(34, 3, 0), 22, 18, 13, 5, "zinc")
for x, y, z, k, s in ((-22, 6, 20, 1, 1.1), (18, 22, 140, 2, 1.2), (-30, 20, 250, 2, 0.95), (52, 18, 10, 1, 1.15)):
    put("Moriche%d" % k, T(x, y, 0) @ Z(z), (s, s, s))
for i in range(26):
    put("Reeds", T(-24 + r.uniform(-7, 6), -13 + r.uniform(-6, 4), 0) @ Z(r.uniform(0, 360)), (1, 1, r.uniform(0.8, 1.2)))
for i in range(40):
    put("Grass", T(r.uniform(-16, 46), r.uniform(-15, -9), 0) @ Z(r.uniform(0, 360)), (1, 1, r.uniform(0.5, 1)))
put("Chair", T(4, -15, 0) @ Z(20))
put("Chair", T(8, -15.5, 0) @ Z(-14))
put("Harp", T(12.5, -16, 0) @ Z(70), (0.94,) * 3)
put("Cuatro", T(4.2, -15.2, 2.3) @ X(-14) @ Z(16))
put("Canoe", T(-14, -21, -0.2) @ Z(58) @ Y(6))
put("LoneTree", T(-44, 22, 0), (0.95,) * 3)

sc = bpy.context.scene
try:
    sc.render.engine = "BLENDER_EEVEE"
except TypeError:
    sc.render.engine = "BLENDER_EEVEE_NEXT"
w = bpy.data.worlds.new("W")
sc.world = w
w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
bg.inputs[0].default_value = (0.30, 0.36, 0.44, 1)
bg.inputs[1].default_value = 0.6
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
sun.data.energy = 2.6
sun.rotation_euler = (math.radians(52), 0, math.radians(-34))
sc.collection.objects.link(sun)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.clip_end = 900
sc.view_settings.view_transform = "Standard"
sc.render.resolution_x, sc.render.resolution_y = 1280, 720
pics = []
for at, to, lens in (((-6, -56, 7), (6, 0, 10), 30), ((6, -30, 14), (0, 0, 15), 30), ((13, -24, 5), (7, -15, 2.6), 34)):
    cam.location = at
    cam.rotation_euler = (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = lens
    sc.render.filepath = os.path.join(OUT, "tmp_look.png")
    bpy.ops.render.render(write_still=True)
    pics.append(kit.load(sc.render.filepath)[:, :, :3])
kit.save(os.path.join(OUT, "village_scene.png"), np.concatenate(pics, 0))
