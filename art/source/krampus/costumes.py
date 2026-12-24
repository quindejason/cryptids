"""The costumes of Krampus's village: fur suits on wooden stands, with masks carved from a block. Made from his own body, so that nobody can
tell from afar. Up close they can: a mask is wood with the marks of the knife, and a stand has a post where he has a hoof and a claw.
  costumes.py OUT look      OUT/costumes.png          costumes.py OUT      OUT/CostumeKit.glb and OUT/CostumeKitPieces.luau"""
import sys, os, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, spec, pose
from mathutils import Matrix, Vector
from render import material
from shape import Shape, V

OUT = sys.argv[sys.argv.index("--") + 1]
LOOK = "look" in sys.argv
S = 1024
# the masks' own picture: rows of painted and bare wood
ROWS = {"pine": (0, 256), "dark": (256, 448), "red": (448, 640), "green": (640, 768), "bone": (768, 896), "horn": (896, 1024)}


def turn(a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1.0]])


def grain(h, fx, fy, power=1.3, seed=[7]):
    seed[0] += 1
    g = np.random.default_rng(seed[0])
    kx, ky = np.fft.rfftfreq(S, 1 / S)[None, :], np.fft.fftfreq(h, 1 / h)[:, None]
    amp = 1 / (1 + (kx / fx) ** 2 + (ky / (fy * h / S)) ** 2) ** power
    amp[0, 0] = 0
    a = np.fft.irfft2(amp * np.exp(2j * np.pi * g.random(amp.shape)), (h, S))
    return a / a.std()


def picture():
    c, r = np.zeros((S, S, 3), np.float32), np.zeros((S, S), np.float32)
    base = {"pine": (134, 98, 64), "dark": (62, 42, 32), "red": (112, 28, 22), "green": (48, 62, 40), "bone": (196, 178, 140), "horn": (72, 58, 48)}
    for n, (a, b) in ROWS.items():
        h = b - a
        f, w, big = grain(h, 5, 130), grain(h, 14, 380, 1.0), grain(h, 5, 8)
        k = np.array(base[n]) / 255 * (1 + .13 * f + .08 * w + .10 * big)[..., None]
        if n in ("dark", "red", "green"):               # paint that the hand has worn off the edges
            bare = np.clip((grain(h, 30, 60) - 1.25) * 3, 0, 1)[..., None]
            k = k * (1 - bare) + np.array((140, 98, 62)) / 255 * bare
        c[a:b], r[a:b] = np.clip(k, 0, 1), np.clip(.62 + .06 * f, .4, .9)
    kit.save(os.path.join(OUT, "Mask_color.png"), c)
    kit.save(os.path.join(OUT, "Mask_rough.png"), r)
    m = bpy.data.materials.new("Mask")
    m.use_nodes = True
    t = m.node_tree
    p = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED")
    for what, to in (("color", "Base Color"), ("rough", "Roughness")):
        n = t.nodes.new("ShaderNodeTexImage")
        n.image = bpy.data.images.load(os.path.join(OUT, f"Mask_{what}.png"))
        if what == "rough":
            n.image.colorspace_settings.name = "Non-Color"
        t.links.new(n.outputs["Color"], p.inputs[to])
    return m


def flat_piece(name, P, F, row, mat):
    """Triangles with flat faces, each with its place in one row of the picture. row(middle, normal) -> name."""
    P, F = np.asarray(P, float), np.asarray(F, int)
    me = bpy.data.meshes.new(name)
    q = P[F].reshape(-1, 3)
    me.from_pydata(q.tolist(), [], np.arange(len(q)).reshape(-1, 3).tolist())
    n = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]])
    n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9
    mid = P[F].mean(1)
    uv = np.zeros((len(q), 2))
    g = np.random.default_rng(3)
    for i in range(len(F)):
        a, b = ROWS[row(mid[i], n[i])]
        for j in range(3):
            v = P[F[i, j]]
            uv[i * 3 + j] = ((v[2] * .32 + v[1] * .10 + .13) % 8, 1 - ((a + b) / 2 + np.clip((v[0] * .16 + v[1] * .07), -.46, .46) * (b - a)) / S)
    lay = me.uv_layers.new(name="UVMap")
    lay.data.foreach_set("uv", uv.reshape(-1))
    me.materials.append(mat)
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    return o


def thin(o, ratio):
    m = o.modifiers.new("D", "DECIMATE")
    m.ratio = ratio
    bpy.context.view_layer.objects.active = o
    for q in bpy.context.selected_objects:
        q.select_set(False)
    o.select_set(True)
    bpy.ops.object.modifier_apply(modifier="D")


def posed(o):
    """The mesh as it stands now, without its skeleton."""
    d = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(d))
    n = bpy.data.objects.new(o.name + "_", me)
    bpy.context.scene.collection.objects.link(n)
    n.matrix_world = o.matrix_world
    return n


def tri(o):
    o.data.calc_loop_triangles()
    F = np.empty(len(o.data.loop_triangles) * 3, int)
    o.data.loop_triangles.foreach_get("vertices", F)
    return kit.coords(o), F.reshape(-1, 3)


def main():
    bpy.ops.wm.open_mainfile(filepath=OUT + "/rigged.blend")
    rig = bpy.data.objects["Rig"]
    wood = picture()
    B = pose.body()
    kits = {}
    # three suits: how it hangs, what it wears, and how its mask was cut
    SUITS = {
        "Costume1": dict(pose="Still", basket=True, paint=("dark", "red"), long=1.0, wide=1.0, chin=0.0, nose=.0),
        "Costume2": dict(pose="Loom", basket=False, paint=("pine", "dark"), long=1.16, wide=.90, chin=-.34, nose=.20),
        "Costume3": dict(pose="Still", basket=False, paint=("red", "bone"), long=.92, wide=1.20, chin=.05, nose=-.16),
    }
    for name, o in SUITS.items():
        D = B.pose(**pose.read("pose:" + o["pose"]))
        pose.put_all(rig, D[0] if isinstance(D, tuple) else D)
        get = lambda n: posed(bpy.data.objects[n])
        head = np.array((rig.matrix_world @ rig.pose.bones["Head"].matrix).translation)
        # the coat, without anything below the knee
        fur = [get(n) for n in ("Trunk", "HipFur", "Mane", "LeftArmFur", "RightArmFur")]
        coat = kit.join(name + "_Fur", fur)
        gear = [get(n) for n in ("Straps", "Bells") + (("Basket",) if o["basket"] else ()) + (("Chains",) if name == "Costume1" else ())]
        for g in gear:
            if len(g.data.polygons) > 1500:
                thin(g, .45)
        gear = kit.join(name + "_Gear", gear)
        lining = kit.join(name + "_Hide", [get(n) for n in ("Torso", "LeftArm", "RightArm")])
        thin(lining, .30)
        # the mask: his face, cut again with big strokes
        face, horns = get("Head"), get("Horns")
        thin(face, .24)
        thin(horns, .42)
        P, F = tri(face)
        P = P.copy()
        d = P - head
        front = np.clip((-d[:, 1] - .2) / 1.0, 0, 1)
        P[:, 0] = head[0] + d[:, 0] * o["wide"]
        P[:, 2] = head[2] + d[:, 2] * o["long"] + o["chin"] * front * np.clip(-(d[:, 2] + .3), 0, 1.5)
        P[:, 1] -= o["nose"] * front * np.exp(-(d[:, 0] / .28) ** 2) * np.exp(-((d[:, 2] - .05) / .4) ** 2) * 1.6
        a, b = o["paint"]
        rows = lambda m, n: b if (m[2] - head[2]) > .55 or abs(n[0]) > .86 else a
        skin = np.ones(len(F), bool)
        mask = flat_piece(name + "_m", P, F[skin], rows, wood)
        H, G = tri(horns)
        crown = flat_piece(name + "_h", H, G, lambda m, n: "horn", wood)
        kits[name] = [coat, gear, lining, kit.join(name + "_Mask", [mask, crown])]
        stand(name, B, rig, kits[name], wood, head)
    for q in list(bpy.data.objects):
        if q.name not in {o.name for v in kits.values() for o in v}:
            bpy.data.objects.remove(q)
    if LOOK:
        return look(kits)
    rows = []
    for v in kits.values():
        for o in v:
            c = kit.coords(o)
            lo, hi = c.min(0), c.max(0)
            q = [-(lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2, (lo[1] + hi[1]) / 2, hi[0] - lo[0], hi[2] - lo[2], hi[1] - lo[1]]
            rows.append("\t%s = { %s }," % (o.name, ", ".join("%.3f" % x for x in q)))
    open(os.path.join(OUT, "CostumeKitPieces.luau"), "w", newline="\n").write("-- The pieces of CostumeKit.glb: middle x y z, size x y z. Written by art/source/krampus/costumes.py, sorted by CinemaBuilders/Kit.\nreturn {\n%s\n}\n" % "\n".join(rows))
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "CostumeKit.glb"), export_format="GLB", export_yup=True, export_apply=True)
    print("GLB", os.path.getsize(os.path.join(OUT, "CostumeKit.glb")) / 1e6)


def stand(name, B, rig, pieces, wood, head):
    """A post in a cross of beams, a bar for the shoulders. It joins the mask's mesh, which is wood too."""
    s = Shape(name + "_post", 6)
    strip = lambda n: (ROWS[n][0] / S + .01, ROWS[n][1] / S - .01)
    neck = V(head[0], head[1] + .35, head[2] - .1)
    s.tube([V(0, .15, 0), V(0, .10, 3.0), V(0, 0, 6.0), neck], .19, strip("pine"), 8)
    for a in (45, 135):
        s.box((5.2, .5, .42), (0, .15, .21), strip("pine"), turn(a))
        for e in (-1, 1):
            q = turn(a) @ V(e, 0, 0)
            s.tube([V(0, .15, 1.9), V(0, .15, .35) + q * 1.7], .10, strip("pine"), 6)
    bones = {n: np.array((rig.matrix_world @ rig.pose.bones[n].matrix).translation) for n in ("LeftUpperArm", "RightUpperArm")}
    s.tube([bones["LeftUpperArm"], bones["RightUpperArm"]], .15, strip("pine"), 6)
    o = s.mesh(wood)
    pieces[-1] = kit.join(name + "_Mask", [pieces[-1], o])


def look(kits):
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    w = sc.world = bpy.data.worlds.new("W")
    w.use_nodes = True
    next(n for n in w.node_tree.nodes if n.type == "BACKGROUND").inputs[0].default_value = (.30, .33, .38, 1)
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
    sun.data.energy, sun.rotation_euler = 3.4, (math.radians(50), 0, math.radians(-35))
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    for o in (sun, cam):
        sc.collection.objects.link(o)
    sc.camera, cam.data.lens = cam, 60
    sc.render.resolution_x = sc.render.resolution_y = 640
    sc.view_settings.view_transform = "Standard"
    pics = []
    for n, v in kits.items():
        for m, q in kits.items():
            for o in q:
                o.hide_render = m != n
        print("COSTUME", n, {o.name: kit.tris(o) for o in v})
        for at, d, far in (((0, 0, 5), (-.35, -1, .12), 21), ((0, -1.6, 9), (-.4, -1, .05), 8.5), ((0, 0, 5), (1, .5, .2), 21)):
            d = Vector(d).normalized()
            cam.location, cam.rotation_euler = Vector(at) + d * far, (-d).to_track_quat("-Z", "Y").to_euler()
            sc.render.filepath = os.path.join(OUT, "tmp_look.png")
            bpy.ops.render.render(write_still=True)
            pics.append(kit.load(sc.render.filepath)[:, :, :3])
    kit.save(os.path.join(OUT, "costumes.png"), np.concatenate([np.concatenate(pics[i:i + 3], 1) for i in range(0, 9, 3)], 0))


main()
