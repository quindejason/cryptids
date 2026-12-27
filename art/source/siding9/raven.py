# raven.py : the ravens of Siding Nine (Game/Roosts, Client/Alive, 26 Dec 2026).     blender -b -P raven.py -- <folder> [look]
# Four meshes: Perch (sitting, wings folded), Body (flying), WingL and WingR (their origin is the shoulder). A raven, not a crow: heavy bill, shaggy
# throat, wedge-shaped tail, five long fingers at the end of the wing. Sizes in studs, 2.1 long. It looks along -y here, that is -Z in Roblox.
import bpy, math, os, sys
from mathutils import Vector as V, Matrix
out = sys.argv[sys.argv.index("--") + 1]
look = "look" in sys.argv
bpy.ops.wm.read_factory_settings(use_empty=True)
M = bpy.data.materials.new("Raven"); M.use_nodes = True
b = next(n for n in M.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
b.inputs["Base Color"].default_value = (.012, .013, .018, 1); b.inputs["Roughness"].default_value = .42


class S:
    def __init__(s): s.v, s.f = [], []
    def ring(s, c, rx, rz, n, tilt=0.0):                # an ellipse round the axis y
        i = len(s.v)
        for k in range(n):
            a = 2 * math.pi * k / n
            s.v.append(V((c[0] + rx * math.cos(a), c[1] + math.sin(a) * rz * math.sin(tilt), c[2] + rz * math.sin(a) * math.cos(tilt))))
        return i
    def loft(s, rows, n=12):                             # rows = (centre, rx, rz)
        ids = [s.ring(c, x, z, n) for c, x, z in rows]
        for a, c in zip(ids, ids[1:]):
            for k in range(n):
                s.f.append((a + k, a + (k + 1) % n, c + (k + 1) % n, c + k))
        s.f.append(tuple(ids[0] + k for k in range(n))[::-1]); s.f.append(tuple(ids[-1] + k for k in range(n)))
    def feather(s, a, e, w0, w1, up, thick=.018, bow=.0): # one feather: a long blade with a round tip
        a, e, up = V(a), V(e), V(up).normalized()
        d = e - a; side = d.cross(up).normalized()
        i = len(s.v); rows = 4
        for r in range(rows + 1):
            t = r / rows
            w = (w0 + (w1 - w0) * t) * (1 if t < .8 else math.sqrt(max(0, 1 - ((t - .8) / .2) ** 2)) * .92 + .08)
            m = a + d * t + up * (bow * math.sin(math.pi * t * .5) ** 2)
            for q, h in ((-1, 0), (0, 1), (1, 0), (0, -1)):
                s.v.append(m + side * (q * w) + up * (h * thick))
        for r in range(rows):
            for k in range(4):
                p = i + r * 4
                s.f.append((p + k, p + (k + 1) % 4, p + 4 + (k + 1) % 4, p + 4 + k))
        s.f.append((i + 3, i + 2, i + 1, i)); j = i + rows * 4; s.f.append((j, j + 1, j + 2, j + 3))
    def make(s, name):
        me = bpy.data.meshes.new(name); me.from_pydata(s.v, [], s.f); me.update()
        o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); me.materials.append(M)
        for p in me.polygons: p.use_smooth = True
        bpy.context.view_layer.objects.active = o; o.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode="OBJECT"); o.select_set(False)
        return o


def head(s, at, down):                                    # skull, bill and the shaggy throat. down = how far the bill points down
    x, y, z = at
    c, d = math.cos(down), math.sin(down)
    p = lambda f, u: (x, y - f * c - u * d, z - f * d + u * c)
    s.loft([(p(-.17, -.03), .125, .14), (p(-.04, .0), .135, .14), (p(.08, .01), .115, .115), (p(.17, -.01), .068, .082), (p(.19, -.012), .05, .074), (p(.31, -.01), .038, .062), (p(.42, -.035), .022, .036), (p(.49, -.075), .008, .01)], 10)
    for i in range(7):
        a = -.9 + i * .3
        s.feather(p(.10 - abs(a) * .05, -.08), (x + math.sin(a) * .13, p(.02, -.34)[1], p(.02, -.36)[2] + abs(a) * .05), .035, .02, (0, -1, .2))


def tail(s, root, back, spread):                          # a wedge: the middle feathers are the longest
    for i in range(-4, 5):
        a = i * spread
        n = .74 - abs(i) * .055
        d = V((math.sin(a), math.cos(a) * back[0], back[1])).normalized()
        s.feather(V(root) + V((i * .012, 0, abs(i) * -.006)), V(root) + d * n, .05, .065, (0, -back[1], back[0]))


fly = S()
fly.loft([((0, .50, .0), .05, .04), ((0, .34, 0), .15, .13), ((0, .08, -.01), .225, .20), ((0, -.18, 0), .215, .20), ((0, -.40, .03), .15, .15), ((0, -.52, .05), .11, .11)], 14)
head(fly, (0, -.56, .06), .06); tail(fly, (0, .42, 0), (1, .0), .085); fly.make("Body")

for e, name in ((1, "WingR"), (-1, "WingL")):             # spread out along x, origin at the shoulder
    w = S()
    arm = [V((0, 0, 0)), V((.50 * e, -.16, .03)), V((1.02 * e, -.05, .02)), V((1.22 * e, .02, .0))]
    for a, c, q0, q1 in ((arm[0], arm[1], .085, .07), (arm[1], arm[2], .07, .05), (arm[2], arm[3], .05, .03)):
        i = len(w.v); n = 8
        for t in range(4):
            m, q = a.lerp(c, t / 3), q0 + (q1 - q0) * t / 3
            for k in range(n):
                g = 2 * math.pi * k / n
                w.v.append(m + V((0, math.cos(g) * q * 1.5, math.sin(g) * q * .7)))
        for t in range(3):
            for k in range(n): w.f.append((i + t * n + k, i + t * n + (k + 1) % n, i + (t + 1) * n + (k + 1) % n, i + (t + 1) * n + k))
    for i in range(12):                                   # the inner wing: broad, straight back
        t = i / 11; m = arm[0].lerp(arm[1], min(1, t * 2.05)) if t < .49 else arm[1].lerp(arm[2], (t - .49) / .51)
        w.feather(m + V((0, .0, -.01)), m + V((e * (.05 + .10 * t), .66 - .04 * t, -.05)), .055, .068, (0, .08, 1), bow=-.03)
        w.feather(m + V((0, -.02, .02)), m + V((e * .04, .30, .0)), .05, .055, (0, .05, 1))
    for i in range(9):                                    # the hand: the outer five stand apart like fingers
        t = i / 8; a = math.radians(74 - 78 * t ** .85); n = .70 + .30 * math.sin(math.pi * min(1, t * .9 + .1))
        m = arm[2].lerp(arm[3], t)
        w.feather(m, m + V((e * math.cos(a) * n, math.sin(a) * n, -.03)), .05, .05 if i < 4 else .036, (0, 0, 1), bow=.05 * t)
    w.make(name)

p = S()                                                   # sitting: upright, wings folded over the tail
p.loft([((0, .30, .16), .05, .05), ((0, .20, .28), .15, .14), ((0, .06, .46), .225, .20), ((0, -.06, .68), .215, .19), ((0, -.14, .86), .16, .15), ((0, -.18, .96), .13, .13)], 14)
head(p, (0, -.20, 1.02), .12); tail(p, (0, .24, .22), (.74, -.62), .04)
for e in (-1, 1):
    for i in range(7):
        o = V((e * (.17 + .012 * i), -.06 + .035 * i, .80 - .05 * i))
        p.feather(o, o + V((-e * (.10 + .01 * i), .52 + .02 * i, -.60 - .012 * i)), .085, .045, (e, .25, .25))
    p.feather((e * .10, .05, .36), (e * .09, .0, .12), .07, .025, (0, 1, .3), thick=.05)      # the trousers, then the leg and three toes
    p.feather((e * .09, .01, .18), (e * .09, .0, .0), .02, .02, (0, 1, 0), thick=.02)
    for k in (-1, 0, 1): p.feather((e * .09, .02, .015), (e * .09 + k * .07, -.15, .0), .016, .012, (0, 0, 1), thick=.014)
p.make("Perch")
for o in bpy.data.objects: print("TRIS", o.name, sum(len(q.vertices) - 2 for q in o.data.polygons), [round(x, 2) for x in o.dimensions])
if look:
    s = bpy.context.scene
    for n, at in (("Perch", (-1.6, 0, 0)),): bpy.data.objects[n].location = at; bpy.data.objects[n].rotation_euler = (0, 0, 1.2)
    for n, at, tilt in (("Body", (1.2, 0, .6), 0), ("WingR", (1.34, -.12, .68), -.5), ("WingL", (1.06, -.12, .68), .5)):
        o = bpy.data.objects[n]; o.location = at; o.rotation_euler = (0, tilt, 0)
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); bpy.context.collection.objects.link(cam); s.camera = cam
    cam.location = (1.0, -6.2, 2.4); cam.rotation_euler = (V((0, 0, .6)) - cam.location).to_track_quat("-Z", "Y").to_euler(); cam.data.lens = 50
    for at, pw in (((3, -4, 5), 700), ((-4, 3, 4), 900)):
        l = bpy.data.lights.new("l", "AREA"); l.energy = pw; l.size = 3; q = bpy.data.objects.new("l", l); bpy.context.collection.objects.link(q); q.location = at; q.rotation_euler = (V((0, 0, .5)) - q.location).to_track_quat("-Z", "Y").to_euler()
    w = bpy.data.worlds.new("w"); s.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.35, .4, .5, 1)
    s.render.resolution_x, s.render.resolution_y = 1000, 560; s.cycles.samples = 24
    s.render.engine = "CYCLES"; s.render.filepath = os.path.join(out, "raven.png"); bpy.ops.render.render(write_still=True)
else:
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, "Raven.glb"), export_format="GLB", export_yup=True)
