# egret.py : the white egrets of La Creciente in the air (Game/Roosts, Client/Alive, 27 Dec 2026).     blender -b -P egret.py -- <folder> [look]
# The bird that stands asleep in the shallows is the map's own Heron (art/source/llanos/props.py). When somebody runs past it flies off, and that is
# these six meshes: Body (neck folded back, bill forward, as herons fly), ArmL/ArmR (shoulder to wrist, origin at the shoulder), HandL/HandR (the
# long feathers, origin at the wrist) and Legs (origin at the hip; they hang at first and trail behind once it flies).
# Sizes in studs: 3.2 from bill to tail, 5.3 from wing tip to wing tip, to go with a Heron 5 to 6 high. It looks along -y here, that is -Z in Roblox.
# Out: Egret.glb and EgretNotes.luau: where each piece's middle lies from its own joint, and where the joints are, in Roblox's axes (-x, z, y).
import bpy, math, os, sys
from mathutils import Vector as V
out = sys.argv[sys.argv.index("--") + 1]
look = "look" in sys.argv
bpy.ops.wm.read_factory_settings(use_empty=True)
WHITE, BILL, LEG = (.93, .92, .87), (.86, .62, .16), (.13, .13, .12)      # Roblox takes the numbers as they are (tools/stage.py)
SHOULDER, HIP = (.30, -.38, .26), (0, .42, -.2)                             # the right shoulder; the left one is mirrored
WRIST = (.95, -.13, .04)                                                    # from the shoulder, right wing


class S:
    def __init__(s): s.v, s.f, s.c, s.col = [], [], [], WHITE
    def add(s, p): s.v.append(V(p)); s.c.append(s.col); return len(s.v) - 1
    def tube(s, pts, radii, n=8, flat=1.0, cap=True):    # round a path; flat squeezes it sideways (x)
        pts = [V(p) for p in pts]; ids = []
        for i, p in enumerate(pts):
            t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            side = V((1, 0, 0)) if abs(t.x) < .9 else V((0, 1, 0))
            up = t.cross(side).normalized(); side = up.cross(t).normalized()
            r = radii[i] if isinstance(radii, (list, tuple)) else radii
            ids.append([s.add(p + side * (math.cos(2 * math.pi * k / n) * r * flat) + up * (math.sin(2 * math.pi * k / n) * r)) for k in range(n)])
        for a, c in zip(ids, ids[1:]):
            for k in range(n): s.f.append((a[k], a[(k + 1) % n], c[(k + 1) % n], c[k]))
        if cap: s.f.append(tuple(ids[0])[::-1]); s.f.append(tuple(ids[-1]))
    def feather(s, a, e, w0, w1, up, thick=.016, bow=.0):  # one feather: a long blade with a round tip
        a, e, up = V(a), V(e), V(up).normalized()
        d = e - a; side = d.cross(up).normalized()
        i = len(s.v); steps = (0, .3, .6, .8, .9, .96, 1); rows = len(steps) - 1
        for t in steps:
            w = (w0 + (w1 - w0) * t) * (1 if t < .8 else math.sqrt(max(0, 1 - ((t - .8) / .2) ** 2)) * .94 + .06)
            m = a + d * t + up * (bow * math.sin(math.pi * t * .5) ** 2)
            for q, h in ((-1, 0), (0, 1), (1, 0), (0, -1)): s.add(m + side * (q * w) + up * (h * thick))
        for r in range(rows):
            for k in range(4):
                p = i + r * 4
                s.f.append((p + k, p + (k + 1) % 4, p + 4 + (k + 1) % 4, p + 4 + k))
        s.f.append((i + 3, i + 2, i + 1, i)); j = i + rows * 4; s.f.append((j, j + 1, j + 2, j + 3))
    def sheet(s, lead, trail, a, b):                     # a wing's skin: thick where the bones are (lead), thin where the feathers end (trail)
        ids = []
        for l, t in zip(lead, trail):
            l, t = V(l), V(t); m = l.lerp(t, .3)
            ids.append([s.add(l + V((0, 0, a))), s.add(m + V((0, 0, a * .9))), s.add(t + V((0, 0, b))), s.add(t - V((0, 0, b))), s.add(m - V((0, 0, a * .55))), s.add(l - V((0, 0, a * .8)))])
        for p, q in zip(ids, ids[1:]):
            for k in range(6): s.f.append((p[k], p[(k + 1) % 6], q[(k + 1) % 6], q[k]))
        s.f.append(tuple(ids[0])[::-1]); s.f.append(tuple(ids[-1]))
    def make(s, name):
        me = bpy.data.meshes.new(name); me.from_pydata(s.v, [], s.f); me.update()
        col = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
        for i, c in enumerate(s.c): col.data[i].color = (*c, 1)
        o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o)
        for p in me.polygons: p.use_smooth = True
        bpy.context.view_layer.objects.active = o; o.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode="OBJECT"); o.select_set(False)
        return o


b = S()                                                    # the body: deep in the chest, slim behind
b.tube([(0, 1.02, .03), (0, .82, .03), (0, .48, .0), (0, .0, -.03), (0, -.45, .0), (0, -.80, .07), (0, -.98, .13)], [.035, .13, .30, .37, .345, .25, .16], 12, flat=1.08)
b.tube([(0, -.90, .10), (0, -1.16, -.02), (0, -1.27, -.16), (0, -1.17, -.24), (0, -1.04, -.13), (0, -1.06, .10), (0, -1.22, .27), (0, -1.36, .32)],
       [.16, .15, .135, .125, .12, .115, .105, .10], 9, flat=.9)                       # the neck: forward, down, back under itself and up again, in a tight S
b.tube([(0, -1.28, .31), (0, -1.40, .34), (0, -1.52, .335), (0, -1.60, .32)], [.10, .125, .105, .06], 9, flat=.85)     # the head
b.col = BILL
b.tube([(0, -1.57, .32), (0, -1.80, .30), (0, -2.05, .275), (0, -2.24, .255)], [.05, .042, .026, .006], 7, flat=.75)    # a dagger of a bill
b.col = WHITE
for i in range(-3, 4):                                     # a short square tail
    a = i * .13
    b.feather((i * .03, .86, .02), (math.sin(a) * .5, .86 + math.cos(a) * .5, .0), .06, .075, (0, 0, 1))
for e in (-1, 1):                                          # the feathers of the back lie over the wing roots
    for i in range(4):
        b.feather((e * (.10 + .07 * i), -.5 + .1 * i, .30 - .03 * i), (e * (.16 + .08 * i), .35 + .12 * i, .22 - .04 * i), .09, .07, (e * .3, 0, 1), bow=.03)
b.make("Body")

for e, side in ((1, "R"), (-1, "L")):
    w = S()                                                # the arm: out and a little forward, the broad feathers straight back
    wrist = V((WRIST[0] * e, WRIST[1], WRIST[2]))
    elbow = V((.46 * e, .06, .05))
    w.tube([(0, 0, 0), elbow, wrist], [.085, .065, .05], 7)
    at = lambda t: V((0, 0, 0)).lerp(elbow, min(1, t / .48)) if t < .48 else elbow.lerp(wrist, (t - .48) / .52)
    w.sheet([at(i / 6) + V((0, -.03, 0)) for i in range(7)], [at(i / 6) + V((e * .04 * i / 6, .62, -.035)) for i in range(7)], .05, .012)
    for i in range(11):                                    # the long feathers lie over each other; only their round ends show, as a scalloped edge
        t = i / 10; m = at(t)
        w.feather(m + V((0, .30, -.03)), m + V((e * (.02 + .07 * t), .90 - .04 * t, -.07)), .095, .09, (0, .07, 1), thick=.012)
    w.make("Arm" + side)
    h = S()                                                # the hand: ten long feathers, close together at first, spread like fingers at the tip
    tip = V((.5 * e, .05, -.01))
    h.tube([(0, 0, 0), tip * .55, tip], [.05, .04, .022], 6)
    ang = lambda t: math.radians(86 - 88 * t ** .8)
    far = lambda t: .92 + .22 * math.sin(math.pi * min(1, t * .85 + .12))
    h.sheet([V((0, 0, 0)).lerp(tip, i / 5) + V((0, -.03, 0)) for i in range(6)],
            [V((0, 0, 0)).lerp(tip, i / 5) + V((e * math.cos(ang(i / 5)), math.sin(ang(i / 5)), 0)) * (.62 + (far(i / 5) * .6 - .62) * i / 5) + V((e * .04 * (1 - i / 5), 0, -.035)) for i in range(6)], .045, .012)
    for i in range(10):
        t = i / 9; a, n = ang(t), far(t)
        m = V((0, 0, 0)).lerp(tip, t)
        d = V((e * math.cos(a), math.sin(a), 0))
        h.feather(m + d * (n * .3) + V((0, 0, -.025)), m + d * n + V((0, 0, -.06)), .095 if i < 5 else .085, .09 if i < 5 else .06, (0, 0, 1), thick=.012, bow=.05 * t)
    h.make("Hand" + side)

g = S()                                                    # the legs: longer than the body, held together, toes shut
g.col = LEG
for e in (-1, 1):
    g.tube([(e * .11, 0, 0), (e * .10, .55, -.03), (e * .09, 1.28, -.04), (e * .085, 1.36, -.045), (e * .08, 2.75, -.06)], [.06, .04, .034, .046, .03], 6)
    for k in (-1, 0, 1):
        g.feather((e * .08, 2.72, -.06), (e * .08 + k * .06, 3.18, -.07 - abs(k) * .01), .022, .014, (0, 0, 1), thick=.014)
g.make("Legs")

rb = lambda p: "Vector3.new(%.3f, %.3f, %.3f)" % (-p[0], p[2], p[1])   # Roblox's axes
rows = []
for o in bpy.data.objects:
    co = [v.co for v in o.data.vertices]
    lo, hi = V([min(c[i] for c in co) for i in range(3)]), V([max(c[i] for c in co) for i in range(3)])
    rows.append("\t%s = { mid = %s, size = Vector3.new(%.3f, %.3f, %.3f) }," % (o.name, rb((lo + hi) / 2), hi.x - lo.x, hi.z - lo.z, hi.y - lo.y))
    print("TRIS", o.name, sum(len(q.vertices) - 2 for q in o.data.polygons), [round(x, 2) for x in o.dimensions])
open(os.path.join(out, "EgretNotes.luau"), "w", newline="\n").write(
    "-- The egret in the air (art/source/life/egret.py). mid = the middle of the piece seen from its own joint, in Roblox's axes; it looks along -Z.\n"
    "-- Joints: the body's is the bird itself; shoulder and hip are seen from the body, the wrist from the shoulder. Left = right with x turned round.\nreturn {\n%s\n"
    "\tshoulder = %s,\n\twrist = %s,\n\thip = %s,\n}\n" % ("\n".join(rows), rb(SHOULDER), rb(WRIST), rb(HIP)))

if look:
    s = bpy.context.scene
    mat = bpy.data.materials.new("m"); mat.use_nodes = True
    bs = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    vc = mat.node_tree.nodes.new("ShaderNodeVertexColor"); mat.node_tree.links.new(vc.outputs["Color"], bs.inputs["Base Color"])
    for o in bpy.data.objects: o.data.materials.append(mat)
    ob = bpy.data.objects
    def pose(x0, down, fold, legs):                        # one bird: wings so far down, hands so far folded, legs so far hanging
        made = []
        for n in ("Body", "ArmR", "ArmL", "HandR", "HandL", "Legs"):
            c = ob[n].copy(); s.collection.objects.link(c); made.append(c)
            e = 1 if n.endswith("R") else -1
            if n == "Body": c.location = (x0, 0, 0)
            elif n == "Legs": c.location = V((x0, 0, 0)) + V(HIP); c.rotation_euler = (-legs, 0, 0)
            elif n.startswith("Arm"): c.location = V((x0 + SHOULDER[0] * e, SHOULDER[1], SHOULDER[2])); c.rotation_euler = (0, e * down, 0)
            else:
                sh = V((x0 + SHOULDER[0] * e, SHOULDER[1], SHOULDER[2]))
                wr = V((WRIST[0] * e * math.cos(down) + WRIST[2] * math.sin(down) * e * e, WRIST[1], WRIST[2] * math.cos(down) - WRIST[0] * math.sin(down)))
                c.location = sh + wr; c.rotation_euler = (0, e * (down + fold), 0)
        return made
    which = [x for x in sys.argv if x.startswith("view=")]
    which = which[0][5:] if which else "front"
    pose(-3.4, -.45, -.25, .0); pose(3.4, .5, .5, 1.2)
    for o in list(ob):
        if o.name in ("Body", "ArmR", "ArmL", "HandR", "HandL", "Legs"): o.hide_render = True
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); s.collection.objects.link(cam); s.camera = cam
    cam.location = {"front": (1.5, -11.5, 6.5), "top": (0, .4, 14), "back": (2, 12, 5), "side": (14, .5, 1.5)}[which]
    cam.rotation_euler = (V((0, .6, 0)) - cam.location).to_track_quat("-Z", "Y").to_euler(); cam.data.lens = 42
    sun = bpy.data.objects.new("l", bpy.data.lights.new("l", "SUN")); s.collection.objects.link(sun); sun.rotation_euler = (.7, .1, .5); sun.data.energy = 3
    w = bpy.data.worlds.new("w"); s.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.16, .2, .26, 1)
    s.render.resolution_x, s.render.resolution_y = 1400, 700
    s.render.filepath = os.path.join(out, "egret-%s.png" % which); bpy.ops.render.render(write_still=True)
else:
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, "Egret.glb"), export_format="GLB", export_yup=True, export_materials="NONE", export_vertex_color="ACTIVE", export_all_vertex_colors=True)
