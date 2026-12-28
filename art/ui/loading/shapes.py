"""The monsters for the loading screen, from their own rigged models: each one standing, and each one at the glass.
One picture serves twice: its colours are the monster in one hard light from the side, its alpha is its whole shape.
The screen tints the picture black (a shape in the dark) and lets the colours through for one moment (the light snaps on).

blender -b --factory-startup --python-exit-code 1 -P shapes.py -- OUT Name=path/to/rigged.blend [Name=...]
Writes OUT/stand_Name.png (256 x 512) and OUT/glass_Name.png (512 x 512). The rigged files are only read.
Front of every rig is -Y, feet at z = 0. Sheets for the upload: sheets.py."""
import bpy, sys, math
from mathutils import Matrix, Vector

a = sys.argv[sys.argv.index("--") + 1:]
OUT, JOBS = a[0], [q.split("=", 1) for q in a[1:]]
# name: (lean of the chest, (left upper arm out, left forearm up), (right ...)); None = that arm stays as it is (it carries something)
POSES = {"ElSilbon": (4, (-118, -46), None), "Krampus": (22, (-110, -52), None)}  # he stands straight: leaning, the hat hides him
BOTH = (26, (-118, -48), (102, 58))
# how far the camera stands off, how high it is, how high it looks: each as a part of the monster's height. A hat needs a look from below
CAMS = {"ElSilbon": (0.15, 0.6, 0.86), "Krampus": (0.15, 0.56, 0.8)}
NEAR = (0.15, 0.62, 0.8)
TALL = 13.4  # studs from the lower to the upper edge of a standing picture (the case is 12.4 inside)


def turn(rig, bone, axis, deg):
    pb = rig.pose.bones.get(bone)
    if not pb:
        return
    m = rig.matrix_world @ pb.matrix
    at = m.translation.copy()
    pb.matrix = rig.matrix_world.inverted() @ (Matrix.Translation(at) @ Matrix.Rotation(math.radians(deg), 4, axis) @ Matrix.Translation(-at) @ m)
    bpy.context.view_layer.update()


def bounds():
    lo, hi = Vector((1e9,) * 3), Vector((-1e9,) * 3)
    deps = bpy.context.evaluated_depsgraph_get()
    for o in bpy.data.objects:
        if o.type == "MESH" and not o.hide_render:
            e = o.evaluated_get(deps)
            for k in range(0, len(e.data.vertices), 7):
                w = e.matrix_world @ e.data.vertices[k].co
                for i in range(3):
                    lo[i], hi[i] = min(lo[i], w[i]), max(hi[i], w[i])
    return lo, hi


def shot(path, w, h, cam):
    s = bpy.context.scene
    s.camera = cam
    s.render.resolution_x, s.render.resolution_y, s.render.resolution_percentage = w, h, 100
    s.render.filepath = path
    bpy.ops.render.render(write_still=True)


for name, path in JOBS:
    bpy.ops.wm.open_mainfile(filepath=path)
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    s.cycles.device, s.cycles.samples, s.cycles.use_denoising = "CPU", 48, True
    s.render.film_transparent = True
    s.render.image_settings.file_format, s.render.image_settings.color_mode = "PNG", "RGBA"
    s.view_settings.view_transform = "Standard"
    for o in list(bpy.data.objects):
        if o.type in ("LIGHT", "CAMERA"):
            bpy.data.objects.remove(o)
    world = s.world or bpy.data.worlds.new("W")
    s.world = world
    world.use_nodes = True
    bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value, bg.inputs[1].default_value = (0.5, 0.62, 0.7, 1), 0.004  # a breath of cold light, so the dark side is not a hole

    def lamp(at, power, size, color):
        d = bpy.data.lights.new("L", "AREA")
        d.energy, d.size, d.color = power, size, color
        o = bpy.data.objects.new("L", d)
        s.collection.objects.link(o)
        o.location = at
        o.rotation_euler = (Vector((0, 0, 6.5)) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
        return o

    lamp((-7, -3.5, 15), 5200, 2.2, (1, 0.86, 0.66))  # the case's own lamp: high, from one side, a little in front
    lamp((6, 5, 9), 520, 3, (0.55, 0.7, 0.85))  # a cold edge from behind

    cd = bpy.data.cameras.new("C")
    cam = bpy.data.objects.new("C", cd)
    s.collection.objects.link(cam)
    lo, hi = bounds()
    mid = (lo + hi) / 2
    cd.type = "ORTHO"
    cd.ortho_scale = TALL  # the same for all: they stand in the case at their real size, feet on the lower edge
    cam.location, cam.rotation_euler = (0, -40, TALL / 2 - 0.12), (math.radians(90), 0, 0)
    print("SHAPES", name, "stands %.1f high, %.1f wide" % (hi.z, hi.x - lo.x))
    shot("%s/stand_%s.png" % (OUT, name), 256, 512, cam)

    rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    lean, left, right = POSES.get(name, BOTH)
    turn(rig, "UpperTorso", "X", lean)
    turn(rig, "Head", "X", -lean * 0.4)
    for side, arm in (("Left", left), ("Right", right)):
        if arm:
            turn(rig, side + "UpperArm", "Y", arm[0])
            turn(rig, side + "LowerArm", "Y", arm[1])
            turn(rig, side + "LowerArm", "X", 52)
    lo, hi = bounds()
    lamp((1.5, lo.y - 5, 2.5), 170, 1.5, (1, 0.8, 0.6))  # what comes back off the glass, from below: it finds a face under a hat
    cd.type, cd.lens = "PERSP", 21  # close and from below: the head and the hands come at you
    top = hi.z
    off, high, look = CAMS.get(name, NEAR)
    cam.location = (0.25, lo.y - top * off, top * high)
    cam.rotation_euler = (Vector((0, lo.y * 0.4, top * look)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    shot("%s/glass_%s.png" % (OUT, name), 512, 512, cam)
    print("SHAPES", name, "height %.1f" % top)
