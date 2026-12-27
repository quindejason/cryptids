# egret_flight.py : the egret's take-off as Client/Alive works it out (`soar`), frame by frame, before it ever runs in Studio.
#     blender -b -P egret_flight.py -- <folder with Egret.glb> [side|front|top] [t0 t1 frames]
# The numbers below are a copy of `soar`: change them there and here together. Everything is worked out in Roblox's axes and turned into Blender's
# at the end (Roblox x y z = Blender -x z y), so a wrong sign shows here exactly as it would in the game.
import bpy, math, os, sys
from mathutils import Matrix, Vector as V
a = sys.argv[sys.argv.index("--") + 1:]
out = a[0]
view = a[1] if len(a) > 1 else "side"
t0, t1, frames = (float(a[2]), float(a[3]), int(a[4])) if len(a) > 4 else (0.0, 2.2, 12)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(out, "Egret.glb"))
ob = bpy.data.objects
C = Matrix(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))        # Roblox -> Blender, and back
CF = lambda v: Matrix.Translation(V(v))
def Angles(x, y, z): return Matrix.Rotation(x, 4, "X") @ Matrix.Rotation(y, 4, "Y") @ Matrix.Rotation(z, 4, "Z")
def lookAlong(p, d):
    z = -V(d).normalized(); x = V((0, 1, 0)).cross(z).normalized(); y = z.cross(x)
    m = Matrix(((x.x, y.x, z.x, p[0]), (x.y, y.y, z.y, p[1]), (x.z, y.z, z.z, p[2]), (0, 0, 0, 1)))
    return m
SHOULDER, WRIST, HIP = V((-.300, .260, -.380)), V((-.950, .040, -.130)), V((0, -.200, .420))
WAY, CLIMB = V((0, 0, -1)), 1.85


def pose(t):
    far = 1.5 * t + 2.6 * t * t if t < 2.5 else 20 + 14.5 * (t - 2.5)
    fast = min(14.5, 1.5 + 5.2 * t)
    up = 1.2 * (1 - math.exp(-4 * t)) + CLIMB * t * (1 - .04 * t)
    rise = 4.8 * math.exp(-4 * t) + CLIMB * (1 - .08 * t)
    deep = .5 + .3 * math.exp(-1.2 * t)
    phase = 2 * math.pi * (2.4 * t + .36 * (1 - math.exp(-2.2 * t)))
    p = WAY * far + V((0, up - .2 * deep * math.sin(phase), 0))
    tilt = .12 + .78 * math.exp(-2.2 * t)
    nose = (WAY * fast + V((0, rise, 0))).normalized()
    base = lookAlong(p, nose) @ Angles(tilt - math.atan2(rise, fast), 0, 0)
    got = {"Body": base, "Legs": base @ CF(HIP) @ Angles((math.pi / 2 - tilt) * math.exp(-1.8 * t), 0, 0)}
    for side, e in (("R", 1), ("L", -1)):
        flip = lambda v: V((v.x * e, v.y, v.z))
        arm = .12 + deep * math.sin(phase)
        hand = -.22 + .55 * deep / .5 * math.sin(phase - 1.1)
        joint = base @ CF(flip(SHOULDER)) @ Angles(0, .14 * e * math.cos(phase), -e * arm)
        got["Arm" + side] = joint
        got["Hand" + side] = joint @ CF(flip(WRIST)) @ Angles(0, 0, -e * hand)
    return got, p


s = bpy.context.scene
mat = bpy.data.materials.new("m"); mat.use_nodes = True
bs = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
vc = mat.node_tree.nodes.new("ShaderNodeVertexColor"); mat.node_tree.links.new(vc.outputs["Color"], bs.inputs["Base Color"])
for o in ob:
    if o.type == "MESH": o.data.materials.clear(); o.data.materials.append(mat)
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); s.collection.objects.link(cam); s.camera = cam; cam.data.lens = 50
sun = bpy.data.objects.new("l", bpy.data.lights.new("l", "SUN")); s.collection.objects.link(sun); sun.rotation_euler = (.7, .1, .5); sun.data.energy = 3
w = bpy.data.worlds.new("w"); s.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.16, .2, .26, 1)
s.render.resolution_x, s.render.resolution_y = 520, 400
for i in range(frames):
    t = t0 + (t1 - t0) * i / (frames - 1)
    got, p = pose(t)
    for name, m in got.items(): ob[name].matrix_world = C @ m @ C
    mid = (C @ CF(p)).translation
    cam.location = mid + {"side": V((9, 0, .5)), "front": V((0, -9, 1.5)), "top": V((0, .01, 10)), "back": V((3, 8, 3))}[view]
    cam.rotation_euler = (mid - cam.location).to_track_quat("-Z", "Y").to_euler()
    s.render.filepath = os.path.join(out, "fly-%s-%02d.png" % (view, i)); bpy.ops.render.render(write_still=True)
    print("FRAME", i, round(t, 2), flush=True)
