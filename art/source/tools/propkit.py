"""The workshop for the props of one map: builds them, takes pictures of them, and writes one file for Roblox.
A map's props.py:   from propkit import *   ...   @prop functions that return shapes ...   main("siding", "SidingKit")
Then:   props.py OUT look [names]   pictures (OUT/<map>_props.png)
        props.py OUT [names]        OUT/<Kit>.glb and OUT/<Kit>Pieces.luau, the list that CinemaBuilders/Kit sorts them by
One prop = one or two meshes: <Name>_Solid (closed, solid picture) and <Name>_Leaf (cards, picture with holes).
Front is -y, which arrives in Roblox as -Z."""
import sys, os, math
import numpy as np
import bpy
from mathutils import Vector
import kit
from shape import Shape, V, unit, frame
from sculpt import rot, spline, Field, fbm

ARGS = sys.argv[sys.argv.index("--") + 1:]
OUT, ARGS = ARGS[0], ARGS[1:]
PROPS, VIEWS = {}, {}


def prop(f):
    PROPS[f.__name__] = f
    return f


def R(seed):
    return np.random.default_rng(seed)


def Z(a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1.0]])


def X(a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    return np.array([[1.0, 0, 0], [0, c, -s], [0, s, c]])


def Y(a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    return np.array([[c, 0, s], [0, 1.0, 0], [-s, 0, c]])


def away(c, up=0.35):
    """Leaves are lit as one round crown instead of as loose cards."""
    c = np.asarray(c, float)
    return lambda p, n: unit(p - c) + V(0, 0, up)


def card(s, at, d, up, w, h, rect, normal=None, curl=0.0, rows=3, cols=3, cup=0.0):
    """A leaf card. It starts at `at`, runs h studs along d, is w wide, and its face looks along up."""
    d, up = unit(d), np.asarray(up, float)
    side = unit(np.cross(d, up))
    up = np.cross(side, d)
    g = []
    for i in range(rows):
        t = 1 - i / (rows - 1)          # the first row is the top of the picture = the far end
        g.append([at + d * h * t + side * w * (j / (cols - 1) - 0.5) - up * (curl * t * t + cup * (2 * j / (cols - 1) - 1) ** 2) for j in range(cols)])
    s.sheet(g, rect, normal)


def cross(s, w, h, rect, at=(0, 0, 0), n=2, turn=0.0):
    """Grass and the like: cards that stand up and cross each other."""
    for i in range(n):
        a = turn + math.pi * i / n
        d = V(math.cos(a), math.sin(a), 0) * w / 2
        s.sheet([[V(*at) - d + V(0, 0, h), V(*at) + d + V(0, 0, h)], [V(*at) - d, V(*at) + d]], rect, lambda p, q: V(q[0] * .4, q[1] * .4, 1))


def ring(s, at, axis, r, thick, strip, sides=18, around=6, squash=1.0, arc=1.0, start=0.0):
    """A hoop: a tyre, a rim, a handle."""
    a, b = frame(axis)
    q = [V(*at) + r * (a * math.cos(start + 2 * math.pi * arc * i / sides) + b * math.sin(start + 2 * math.pi * arc * i / sides)) for i in range(sides + 1)]
    s.tube(q, thick, strip, around, caps=arc < 1, squash=squash, side=axis)


def lathe(s, at, axis, profile, strip, sides=14, scale=None, caps=True):
    """A turned piece: profile = [(distance along axis, radius), ...]. Round where the profile bends gently, sharp where it turns by more than 50 degrees.
    caps=False: a ring you can look through, its ends stay open."""
    axis, at = unit(axis), V(*at)
    a = np.cross(axis, (0, 0, 1) if abs(axis[2]) < .9 else (1, 0, 0))
    a = unit(a)
    b = np.cross(axis, a)
    q = [np.array(p, float) for p in profile]
    v = (strip[0] + strip[1]) / 2
    A = [2 * math.pi * i / sides for i in range(sides + 1)]
    ring = lambda p: [at + axis * p[0] + (a * math.cos(t) + b * math.sin(t)) * p[1] for t in A]
    face = lambda n: [unit((a * math.cos(t) + b * math.sin(t)) * n[0] + axis * n[1]) for t in A]
    norms = [np.array([y[0] - x[0], x[1] - y[1]]) for x, y in zip(q, q[1:])]
    norms = [n / (np.linalg.norm(n) + 1e-9) * (1 if q[-1][0] >= q[0][0] else -1) for n in norms]

    def at_(i, j):                                          # the normal of step i at point j
        n = norms[i]
        o = norms[j - 1] if j == i else (norms[j] if j < len(norms) else None)
        if j == i and i == 0:
            o = None
        return n if o is None or n @ o < .64 else (n + o) / (np.linalg.norm(n + o) + 1e-9)

    def work():
        for i in range(len(q) - 1):
            if np.linalg.norm(q[i + 1] - q[i]) < 1e-6:
                continue
            pts, nrm = ring(q[i]) + ring(q[i + 1]), face(at_(i, i)) + face(at_(i, i + 1))
            fs = []
            for k in range(sides):
                f = (k, k + 1, sides + 2 + k, sides + 1 + k)
                g = np.cross(pts[f[2]] - pts[f[0]], pts[f[3]] - pts[f[1]])
                fs.append(f if g @ (nrm[f[0]] + nrm[f[2]]) > 0 else f[::-1])
            s.add(pts, nrm, fs, [tuple((q[i][0] if j <= sides else q[i + 1][0], v) for j in f) for f in fs])
        for p, way in ((q[0], -1), (q[-1], 1)):
            if caps and p[1] > .02:
                pts = ring(p)[:-1]
                n = axis * way * (1 if q[-1][0] >= q[0][0] else -1)
                g = np.cross(pts[1] - pts[0], pts[2] - pts[0])
                f = tuple(range(sides)) if g @ n > 0 else tuple(range(sides))[::-1]
                s.add(pts, [n] * sides, [f], [tuple((float(pts[j] @ a), v) for j in f)])
    (s._one(work) if hasattr(s, "_one") else work())


def picture(name, kind, one):
    m = bpy.data.materials.new(name.title() + kind.title())
    m.use_nodes = True
    t = m.node_tree
    b = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED")

    def pic(what, data=True):
        n = t.nodes.new("ShaderNodeTexImage")
        n.image = bpy.data.images.load(os.path.join(OUT, f"{name}_{kind}_{what}." + ("jpg" if what == "normal" else "png")))
        if data:
            n.image.colorspace_settings.name = "Non-Color"
        return n
    c = pic("color", False)
    t.links.new(c.outputs["Color"], b.inputs["Base Color"])
    nm = t.nodes.new("ShaderNodeNormalMap")
    t.links.new(pic("normal").outputs["Color"], nm.inputs["Color"])
    t.links.new(nm.outputs["Normal"], b.inputs["Normal"])
    t.links.new(pic("rough").outputs["Color"], b.inputs["Roughness"])
    if kind == "solid":
        t.links.new(pic("metal").outputs["Color"], b.inputs["Metallic"])
    else:
        t.links.new(c.outputs["Alpha"], b.inputs["Alpha"])
    m.use_backface_culling = kind != "leaf"
    return m


def build(name, names):
    kit.fresh()
    mats = {k: picture(name, k, None) for k in ("solid", "leaf")}
    return {n: [s.mesh(mats["leaf" if s.name.endswith("_Leaf") else "solid"]) for s in PROPS[n]()] for n in names}


def bounds(obs):
    a = np.concatenate([kit.coords(o) for o in obs])
    return a.min(0), a.max(0)


def shoot(name, names):
    made = build(name, names)
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    if os.environ.get("CYCLES"):                 # a machine without a screen (our cloud): pip install bpy, no window needed
        sc.render.engine, sc.cycles.samples, sc.cycles.use_denoising = "CYCLES", int(os.environ["CYCLES"]), False
    w = sc.world = bpy.data.worlds.new("W")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value, bg.inputs[1].default_value = (0.36, 0.40, 0.46, 1), 0.8
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
    sun.data.energy, sun.rotation_euler = 3.2, (math.radians(48), 0, math.radians(-38))
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    for o in (sun, cam):
        sc.collection.objects.link(o)
    sc.camera = cam
    cam.data.lens, cam.data.clip_end = 55, 900
    sc.render.resolution_x, sc.render.resolution_y = 620, 620
    sc.view_settings.view_transform = "Standard"
    pics = []
    for n, obs in made.items():
        for m, o2 in made.items():
            for o in o2:
                o.hide_render = m != n
        lo, hi = bounds(obs)
        big = np.linalg.norm(hi - lo)
        for d in VIEWS.get(n, ((-0.55, -1, 0.32), (0.8, 0.75, 0.45))):
            d = Vector(d).normalized()
            cam.location = Vector((lo + hi) / 2) + d * big * 1.32
            cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
            sc.render.filepath = os.path.join(OUT, "tmp_look%d.png" % os.getpid())
            bpy.ops.render.render(write_still=True)
            pics.append(kit.load(sc.render.filepath)[:, :, :3])
        print("PROP", n, "size", np.round(hi - lo, 2), "tris", [kit.tris(o) for o in obs])
    cols = min(6, len(pics))
    while len(pics) % cols:
        pics.append(np.zeros_like(pics[0]))
    kit.save(os.path.join(OUT, name + "_props" + os.environ.get("TAG", "") + ".png"), np.concatenate([np.concatenate(pics[i:i + cols], 1) for i in range(0, len(pics), cols)], 0))


def main(name, file, folder=None):
    """name = whose pictures. folder = where its props.py lies, if another one. TINY=1: the file for Roblox carries only specks
    instead of pictures, for a kit whose pieces get their SurfaceAppearance from another kit in the place."""
    if ARGS and ARGS[0] == "look":
        return shoot(name, ARGS[1:] or list(PROPS))
    made = build(name, ARGS or list(PROPS))
    # where each mesh sits and how big it is, as Roblox sees it: x -> -x, z -> y, y -> z
    rows = []
    for n, obs in made.items():
        for o in obs:
            lo, hi = bounds([o])
            q = [-(lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2, (lo[1] + hi[1]) / 2, hi[0] - lo[0], hi[2] - lo[2], hi[1] - lo[1]]
            rows.append("\t%s = { %s }," % (o.name, ", ".join("%.3f" % v for v in q)))
        print("PROP", n, [kit.tris(o) for o in obs])
    open(os.path.join(OUT, file + "Pieces.luau"), "w", newline="\n").write("-- The pieces of %s.glb: middle x y z, size x y z. Written in art/source/%s, sorted by CinemaBuilders/Kit.\nreturn {\n%s\n}\n" % (file, folder or name, "\n".join(rows)))
    if os.environ.get("TINY"):
        for i in bpy.data.images:
            if i.size[0] > 16:
                i.scale(16, 16)
    glb = os.path.join(OUT, file + ".glb")
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", export_image_format="AUTO", export_yup=True, export_apply=True)
    print("GLB", os.path.getsize(glb) / 1e6, "MB")
