"""Bigfoot's flash camera anew: a press camera of the fifties, no real make, with a skin of its own. The one in charms.py was a box in the
skin of a truck, and whoever holds it sees its plain back (Brady, 27 Dec 2026: "fix things that aren't AAA studio worthy").
  blender -b --factory-startup -P timber/presscam.py -- OUT look     OUT/PressCam_look.png: its back as you hold it, then front, side, top
  blender -b --factory-startup -P timber/presscam.py -- OUT          OUT/PressCam.glb (one mesh, CharmCamera_Solid), OUT/PressCamPieces.luau, the skin
It stands where the old one stood, so nothing in the game moves: on z = 0, looking along -y, the flash at +x with its bowl at (.64, .06, 1.16).
The back is what the player looks at: a ground glass in its frame, the eyepiece, the wire finder, the hand strap, the red button of the flash."""
import os, sys, math, itertools
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
import bpy
from mathutils import Vector
import kit
from pictures import grain, step, normal_of

ARGS = sys.argv[sys.argv.index("--") + 1:]
OUT, ARGS = ARGS[0], ARGS[1:]
T = 1024
EXT = 1.12                                   # studs that fit across one patch
PATCH = dict(LEATHER=(0, .5, .5, 1), CHROME=(.5, .5, 1, 1), BLACK=(0, 0, .5, .5), GLASS=(.5, .25, .75, .5), MIRROR=(.75, .375, .875, .5), SATIN=(.75, .25, .875, .375), RED=(.875, .25, 1, .5),
    CLOTH=(.5, 0, .75, .25), FROST=(.75, 0, 1, .25))      # u0, v0, u1, v1
CO, NRM, UV, FACES = [], [], [], []
unit = lambda a: np.asarray(a, float) / np.linalg.norm(a)
V = lambda *a: np.array(a, float)


def into(patch, a, b):
    """a, b in 0..1 -> a place in the patch, a little in from its edge."""
    u0, v0, u1, v1 = PATCH[patch]
    return u0 + (u1 - u0) * (.04 + .92 * min(max(a, 0), 1)), v0 + (v1 - v0) * (.04 + .92 * min(max(b, 0), 1))


def poly(ring, mid, patch):
    ring = [np.asarray(p, float) for p in ring]
    n = unit(np.cross(ring[1] - ring[0], ring[2] - ring[0]))
    if n.dot(sum(ring) / len(ring) - mid) < 0:
        ring, n = ring[::-1], -n
    k = int(np.argmax(np.abs(n)))
    a, b = [i for i in range(3) if i != k]
    base = len(CO)
    for p in ring:
        CO.append(p); NRM.append(n); UV.append(into(patch, (p[a] - mid[a]) / EXT + .5, (p[b] - mid[b]) / EXT + .5))
    FACES.append(tuple(range(base, base + len(ring))))


def box(size, at, patch, bevel=0.0, m=None):
    h = np.array(size, float) / 2
    b = min(bevel, *(h * .9))
    at = np.asarray(at, float)
    m = np.eye(3) if m is None else np.asarray(m, float)

    def corner(s, axis):
        q = np.asarray(s, float) * h
        for k in range(3):
            if k != axis:
                q[k] -= s[k] * b
        return q
    polys = []
    for axis in range(3):
        a1, a2 = [k for k in range(3) if k != axis]
        for d in (-1, 1):
            ring = []
            for s1, s2 in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                s = [0, 0, 0]; s[axis], s[a1], s[a2] = d, s1, s2
                ring.append(corner(s, axis))
            polys.append(ring)
    if b > 0:
        for i, j in ((0, 1), (0, 2), (1, 2)):
            k = 3 - i - j
            for di in (-1, 1):
                for dj in (-1, 1):
                    ring = []
                    for ax, sk in ((i, -1), (i, 1), (j, 1), (j, -1)):
                        s = [0, 0, 0]; s[i], s[j], s[k] = di, dj, sk
                        ring.append(corner(s, ax))
                    polys.append(ring)
        for s in itertools.product((-1, 1), repeat=3):
            polys.append([corner(s, ax) for ax in range(3)])
    for ring in polys:
        poly([at + m @ p for p in ring], at, patch)


def lathe(pts, at, axis, patch, n=16, flip=False):
    """Points (along the axis, away from it) turned round it, smooth."""
    pts = np.asarray(pts, float)
    axis = unit(axis)
    e1 = unit(np.cross(axis, (0, 0, 1) if abs(axis[2]) < .9 else (0, 1, 0)))
    e2 = np.cross(axis, e1)
    k, base = len(pts), len(CO)
    s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1))])
    for i in range(k):
        d = unit(pts[min(i + 1, k - 1)] - pts[max(i - 1, 0)])
        nh, nr = (-d[1], d[0]) if not flip else (d[1], -d[0])
        for j in range(n + 1):
            ang = 2 * math.pi * j / n
            out = e1 * math.cos(ang) + e2 * math.sin(ang)
            CO.append(np.asarray(at, float) + axis * pts[i][0] + out * pts[i][1])
            NRM.append(axis * nh + out * nr)
            UV.append(into(patch, j / n, s[i] / max(EXT, s[-1])))
    quads = [(base + i * (n + 1) + j, base + (i + 1) * (n + 1) + j, base + (i + 1) * (n + 1) + j + 1, base + i * (n + 1) + j + 1) for i in range(k - 1) for j in range(n)]
    for q in quads:
        g = np.cross(CO[q[1]] - CO[q[0]], CO[q[2]] - CO[q[0]])
        if np.linalg.norm(g) > 1e-9:
            if g.dot(NRM[q[0]] + NRM[q[2]]) < 0:
                quads = [q[::-1] for q in quads]
            break
    FACES.extend(quads)


def wire(pts, r, patch, n=6):
    for a, b in zip(pts, pts[1:]):
        a, b = V(*a), V(*b)
        lathe([(-r * .4, r), (np.linalg.norm(b - a) + r * .4, r)], a, b - a, patch, n)


def ring(at, axis, big, small, patch, n=18):
    lathe([(small * math.sin(a), big + small * math.cos(a)) for a in np.linspace(0, 2 * math.pi, 8)], at, axis, patch, n)


# ------------------------------------------------------------------ the shape
box((1.0, .42, .76), (0, .1, .41), "LEATHER", .028)                                  # the body, in leather
for z in (.021, .799):
    box((1.035, .455, .042), (0, .1, z), "CHROME", .009)                             # a band of metal round its foot and its head
# the back: the ground glass in its frame, four clips, a catch
box((.76, .03, .6), (0, .322, .41), "BLACK", .012)
box((.62, .016, .46), (0, .338, .41), "FROST", .004)
for x in (-.345, .345):
    for z in (.2, .62):
        box((.05, .022, .1), (x, .342, z), "CHROME", .006)
box((.14, .03, .045), (0, .34, .735), "CHROME", .008)
box((.3, .012, .05), (0, .34, .075), "CHROME", .005)                                 # the maker's plate, with nothing on it
# on top: the housing of the finder with its eyepiece, the wire frame to aim through, the post to look past
box((.58, .27, .125), (-.14, .13, .882), "BLACK", .016)
lathe([(0, .0), (.0, .05), (.012, .058), (.05, .058), (.062, .05), (.066, .036), (.05, .03)], (-.14, .265, .885), (0, 1, 0), "CHROME", 14)
lathe([(.05, .03), (.044, .0)], (-.14, .265, .885), (0, 1, 0), "GLASS", 14)
for x in (-.33, .02):
    box((.11, .012, .065), (x, -.007, .89), "GLASS", .003)
lathe([(0, .03), (.03, .03), (.036, .022), (.036, 0)], (-.37, .13, .944), (0, 0, 1), "CHROME", 12)                 # the knob that winds it
lathe([(0, .042), (.006, .048), (.03, .048), (.036, .042), (.036, 0)], (-.37, .13, .98), (0, 0, 1), "BLACK", 14)
W = [(.22, -.06, .82), (.22, -.06, 1.19), (-.2, -.06, 1.19), (-.2, -.06, .945)]
wire(W, .011, "CHROME")
wire([(.24, .27, .82), (.24, .27, 1.02)], .011, "CHROME")
ring((.24, .27, 1.05), (0, 1, 0), .032, .009, "CHROME")
# its left side: the strap for the hand, on two lugs
for z in (.16, .66):
    box((.07, .19, .05), (-.525, .1, z), "CHROME", .008)
for (z0, x0), (z1, x1) in zip([(.16, -.555), (.3, -.59), (.52, -.59)], [(.3, -.59), (.52, -.59), (.66, -.555)]):
    d = V(x1 - x0, 0, z1 - z0)
    ang = math.atan2(d[0], d[2])
    m = np.array([[math.cos(ang), 0, math.sin(ang)], [0, 1, 0], [-math.sin(ang), 0, math.cos(ang)]])
    box((.024, .15, np.linalg.norm(d) + .02), ((x0 + x1) / 2, .1, (z0 + z1) / 2), "LEATHER", .007, m)
# its right side: the flash. Two brackets, the case for three batteries with its red button, the bowl and the bulb
for z in (.26, .6):
    box((.16, .1, .05), (.55, .1, z), "BLACK", .008)
lathe([(0, .0), (.0, .064), (.02, .078), (.06, .078), (.07, .07), (.86, .07), (.87, .078), (.92, .078), (.94, .062), (.96, .05), (1.02, .045)], (.64, .1, .04), (0, 0, 1), "CHROME", 16)
lathe([(0, .026), (.02, .026), (.026, .016), (.026, 0)], (.64, .168, .5), (0, 1, 0), "RED", 12)
ring((.64, .168, .5), (0, 1, 0), .03, .006, "CHROME", 12)
lathe([(.055, .0), (.05, .04), (.03, .1), (-.02, .2), (-.1, .28), (-.19, .33), (-.205, .342), (-.215, .335)][::-1], (.64, .06, 1.16), (0, 1, 0), "SATIN", 24)      # the bowl from behind
lathe([(-.215, .335), (-.19, .322), (-.1, .272), (-.02, .192), (.03, .095), (.045, .0)], (.64, .06, 1.16), (0, 1, 0), "MIRROR", 24, flip=True)            # and its inside
lathe([(.04, .03), (0, .035), (-.06, .07), (-.13, .085), (-.19, .06), (-.22, .0)][::-1], (.64, .06, 1.16), (0, 1, 0), "FROST", 14)                              # the bulb
# the front: the bed let down, its two stays, the bellows, the board with the lens
box((.8, .52, .04), (0, -.37, .06), "BLACK", .01)
box((.26, .46, .022), (0, -.37, .09), "CHROME", .005)
for e in (-1, 1):
    wire([(e * .41, -.11, .5), (e * .41, -.56, .085)], .012, "CHROME")
for i in range(7):
    t = i / 6
    w, h = .68 - .26 * t, .58 - .22 * t
    k = 1 if i % 2 == 0 else .9
    box((w * k, .056, h * k), (0, -.135 - .052 * i, .41), "CLOTH", .012)
box((.48, .04, .48), (0, -.5, .41), "BLACK", .012)
for e in (-1, 1):
    box((.03, .045, .44), (e * .262, -.5, .32), "CHROME", .006)
lathe([(0, .175), (.03, .175), (.04, .145), (.13, .145), (.14, .16), (.17, .16), (.18, .135)], (0, -.52, .41), (0, -1, 0), "CHROME", 22)
lathe([(.18, .135), (.166, .105)], (0, -.52, .41), (0, -1, 0), "BLACK", 22)
lathe([(.166, .105), (.186, .062), (.196, .0)], (0, -.52, .41), (0, -1, 0), "GLASS", 22)
box((.03, .05, .09), (.11, -.6, .56), "CHROME", .006)                                # the lever that cocks it


# ------------------------------------------------------------------ the skin
def paint():
    rng = np.random.default_rng(31)
    color, rough, metal, high = np.zeros((T, T, 3), np.float32), np.full((T, T), .5, np.float32), np.zeros((T, T), np.float32), np.zeros((T, T), np.float32)
    g = lambda fx, fy, p=1.4: grain(T, fx, fy * 2, p, w=T)

    def area(name):
        u0, v0, u1, v1 = PATCH[name]
        return slice(int((1 - v1) * T), int((1 - v0) * T)), slice(int(u0 * T), int(u1 * T))
    # leather: black, pebbled, grey where hands have had it for years
    a = area("LEATHER")
    peb = g(330, 330, 1.0)
    worn = step(.4, 2.2, g(6, 6) + .5 * g(20, 20))
    c = .13 + .06 * step(-1, 1.5, peb) + .10 * worn
    color[a] = (c[..., None] * np.array([1.0, .93, .85]))[a]
    rough[a], high[a] = (.62 - .16 * worn)[a], (.8 * peb - .4 * worn * peb)[a]
    # chrome: bright, brushed, a few dull spots and hairlines
    a = area("CHROME")
    br = g(3, 500, 1.0)
    dull = step(1.3, 2.4, g(14, 14) + .4 * g(60, 60))
    c = .36 + .012 * br - .08 * dull
    color[a] = (c[..., None] * np.array([1.0, .99, .95]) - dull[..., None] * np.array([0, .03, .07]))[a]
    rough[a], metal[a], high[a] = (.44 + .12 * dull)[a], .6, 0.0      # no brushing in height or gloss: on the bowl it read as the rings of a tree (seen in play, 27 Dec)
    # black paint, wrinkled as on instruments, brass where it has chipped
    a = area("BLACK")
    wr = g(280, 280, 1.1)
    chip = step(2.9, 3.2, g(50, 50) + .8 * g(7, 7))
    c = .10 + .03 * step(-1, 1, wr)
    col = c[..., None] * np.array([1.0, 1.0, 1.02]) * (1 - chip[..., None]) + chip[..., None] * np.array([.62, .46, .2])
    color[a] = col[a]
    rough[a], metal[a], high[a] = (.5 - .22 * chip)[a], (.25 + .75 * chip)[a], (.35 * wr - .5 * chip)[a]
    # glass: nearly black, with the purple of a coated lens
    a = area("GLASS")
    yy = np.linspace(0, 1, T)[:, None] * np.ones((1, T))
    color[a] = (np.stack([.035 + .05 * yy, .03 + .02 * yy, .07 + .08 * yy], -1))[a]
    rough[a], metal[a] = .05, 0.0
    a = area("MIRROR")
    color[a], rough[a], metal[a] = (.6, .6, .58), .12, 1.0
    a = area("SATIN")                                            # the back of the bowl: nothing on it at all. Spots, wrapped round a pole, turn into the rings of a tree (seen in play, 27 Dec)
    color[a], rough[a], metal[a] = (.36, .357, .345), .46, .6
    a = area("RED")
    color[a], rough[a], metal[a] = (.5, .05, .04), .38, 0.0
    # the bellows: black cloth, grey along its folds
    a = area("CLOTH")
    weave = np.sin(np.arange(T)[None, :] * 2.1) * np.sin(np.arange(T)[:, None] * 2.1)
    c = .09 + .015 * weave + .02 * step(0, 2, g(9, 9))
    color[a] = (c[..., None] * np.ones(3))[a]
    rough[a], high[a] = .9, (.4 * weave)[a]
    # the ground glass: milky, a cross scratched into it to find the middle
    a = area("FROST")
    fr = g(420, 420, .9)
    c = .26 + .02 * fr + .03 * g(4, 4)
    color[a] = (c[..., None] * np.array([.95, 1.0, .97]))[a]
    rough[a], high[a] = .82, (.1 * fr)[a]
    kit.save(os.path.join(OUT, "PressCam_color.png"), np.clip(color, 0, 1))
    kit.save(os.path.join(OUT, "PressCam_normal.png"), normal_of(high, 1.8))
    kit.save(os.path.join(OUT, "PressCam_mr.png"), np.stack([np.ones_like(rough), np.clip(rough, .04, 1), np.clip(metal, 0, 1)], -1))


def build():
    kit.fresh()
    paint()
    m = bpy.data.materials.new("PressCam")
    m.use_nodes = True
    t = m.node_tree
    b = next(x for x in t.nodes if x.type == "BSDF_PRINCIPLED")

    def pic(file, data):
        x = t.nodes.new("ShaderNodeTexImage")
        x.image = bpy.data.images.load(os.path.join(OUT, file))
        if data:
            x.image.colorspace_settings.name = "Non-Color"
        return x
    t.links.new(pic("PressCam_color.png", False).outputs[0], b.inputs["Base Color"])
    nm = t.nodes.new("ShaderNodeNormalMap")
    t.links.new(pic("PressCam_normal.png", True).outputs[0], nm.inputs["Color"])
    t.links.new(nm.outputs[0], b.inputs["Normal"])
    sep = t.nodes.new("ShaderNodeSeparateColor")
    t.links.new(pic("PressCam_mr.png", True).outputs[0], sep.inputs[0])
    t.links.new(sep.outputs[1], b.inputs["Roughness"])
    t.links.new(sep.outputs[2], b.inputs["Metallic"])
    me = bpy.data.meshes.new("CharmCamera_Solid")
    me.from_pydata([tuple(c) for c in CO], [], [tuple(int(i) for i in f) for f in FACES])
    me.update()
    lay = me.uv_layers.new(name="UVMap")
    for loop in me.loops:
        lay.data[loop.index].uv = UV[loop.vertex_index]
    for p in me.polygons:
        p.use_smooth = True
    me.normals_split_custom_set_from_vertices([tuple(unit(n)) for n in NRM])
    me.materials.append(m)
    ob = bpy.data.objects.new("CharmCamera_Solid", me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def look():
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    w = sc.world = bpy.data.worlds.new("W")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value, bg.inputs[1].default_value = (.5, .5, .52, 1), .5
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    sc.render.resolution_x, sc.render.resolution_y = 960, 540
    sc.render.image_settings.file_format = "PNG"
    sc.view_settings.view_transform = "Standard"
    for at, power, color, size in (((-2.5, 2.5, 3.2), 260, (1.0, .96, .9), 2.5), ((2.5, -2.5, 1.5), 120, (.75, .82, 1.0), 2.0), ((0, 3, .5), 60, (1, 1, 1), 2.0)):
        l = bpy.data.objects.new("L", bpy.data.lights.new("L", "AREA"))
        sc.collection.objects.link(l)
        l.location = at
        l.rotation_euler = (Vector((0, 0, .5)) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
        l.data.energy, l.data.color, l.data.size = power, color, size
    shots = []
    for at in ((-.5, 3.3, 1.5), (-1.9, -2.7, 1.3), (3.3, .4, 1.0), (2.2, 2.2, 2.2)):         # behind, as you hold it. Front. Its flash side. From above
        cam.location = at
        cam.rotation_euler = (Vector((.05, 0, .58)) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
        cam.data.sensor_fit, cam.data.angle = "VERTICAL", math.radians(30)
        sc.render.filepath = os.path.join(OUT, "PressCam_tmp.png")
        bpy.ops.render.render(write_still=True)
        shots.append(kit.load(sc.render.filepath)[:, :, :3])
    os.remove(os.path.join(OUT, "PressCam_tmp.png"))
    kit.save(os.path.join(OUT, "PressCam_look.png"), np.concatenate([np.concatenate(shots[:2], 1), np.concatenate(shots[2:], 1)], 0))


if __name__ == "__main__":
    ob = build()
    print("PressCam:", sum(len(f) - 2 for f in FACES), "triangles")
    if ARGS and ARGS[0] == "look":
        look()
    else:
        c = np.array(CO)
        lo, hi = c.min(0), c.max(0)
        mid, size = (lo + hi) / 2, hi - lo                    # Roblox: x = -x, y = z, z = y
        line = "\tCharmCamera = { %.3f, %.3f, %.3f, %.3f, %.3f, %.3f }," % (-mid[0], mid[2], mid[1], size[0], size[2], size[1])
        with open(os.path.join(OUT, "PressCamPieces.luau"), "w") as f:
            f.write("-- middle x y z, size x y z, in studs: written by art/source/timber/presscam.py\nreturn {\n" + line + "\n}\n")
        glb = os.path.join(OUT, "PressCam.glb")
        bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", export_yup=True)
        print("GLB", round(os.path.getsize(glb) / 1e6, 2), "MB")
        print(line)
