# ash.py : what gets up in "Burnt to ash", a catch effect for 149 Robux (28 Dec 2026): somebody burnt to charcoal, whole, in 33 pieces that only just hold together.
#   python /tmp/cr.py ash/ash.py <folder>  (through Blender: blender -b -P ash.py -- <folder>)        Ash.glb, ash_color/normal/rough/glow.png, ash.blend, pieces.json
# One skinned mesh, a bone for every piece (C1 to C33), so it walks as a body and falls as rubble. Inside, where a piece broke off, it still burns. No face anybody
# would know. Client/Ash moves it. It stands on 0, 0, 0 and looks along -y.
import json, math, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "wendigo-ember")]
import bpy, kit
from sculpt import Field, V, fbm, ridged, noise, rot
# piece: (what it belongs to, where)
SEEDS = [("Head", (.02, .10, 5.13)), ("Head", (.12, -.16, 4.93)), ("Head", (-.12, -.15, 4.90)), ("Head", (0, -.17, 4.62)), ("Head", (0, .15, 4.72)),
         ("Chest", (.28, -.05, 4.17)), ("Chest", (-.28, -.05, 4.12)), ("Chest", (.03, -.15, 3.80)), ("Chest", (.24, .06, 3.52)), ("Chest", (-.25, .05, 3.42)), ("Chest", (0, .22, 4.0)), ("Hips", (.18, 0, 2.93)), ("Hips", (-.19, 0, 2.87))]
for e, S in ((1, "L"), (-1, "R")):
    SEEDS += [("Upper" + S, (e * .60, .03, 4.02)), ("Upper" + S, (e * .69, .05, 3.62)), ("Fore" + S, (e * .75, 0, 3.12)), ("Fore" + S, (e * .79, -.06, 2.76)), ("Hand" + S, (e * .82, -.13, 2.30)),
              ("Thigh" + S, (e * .24, 0, 2.38)), ("Thigh" + S, (e * .27, -.02, 1.84)), ("Shin" + S, (e * .28, 0, 1.18)), ("Shin" + S, (e * .28, .03, .64)), ("Foot" + S, (e * .29, -.12, .12))]
P_ = np.array([p for _, p in SEEDS])


def body():
    f = Field((-1.15, -.75, -.05), (1.15, .62, 5.5), .021)
    f.ball((0, .02, 4.98), (.275, .335, .345), .02); f.ball((0, -.10, 4.76), (.215, .235, .26), .08)                                      # skull and jaw, the mouth torn open
    f.ball((0, -.33, 4.650), (.100, .19, .165), .02, how="cut")
    for e in (-1, 1): f.ball((e * .112, -.31, 4.935), (.080, .150, .070), .015, rot(0, e * -14, 0), "cut"); f.ball((e * .155, -.235, 4.80), (.05, .06, .035), .04); f.ball((e * .275, .04, 4.90), (.035, .07, .085), .02)
    f.bone((0, -.255, 5.03), (0, -.330, 4.855), .035, .042, .04); f.ball((0, -.355, 4.83), (.022, .05, .035), .012, how="cut")
    f.chain([(0, .07, 4.72), (0, .06, 4.38)], [.145, .165], .06)
    f.stack([2.62, 2.85, 3.10, 3.45, 3.90, 4.20, 4.36, 4.44], [0] * 8, [.02, .02, .02, .02, .02, .04, .05, .06], [.36, .385, .34, .37, .46, .47, .30, .16], [.235, .25, .21, .23, .275, .235, .18, .14], .08, 2.3)
    for i in range(6):                                                                                                                 # ribs, burnt through to
        z = 4.02 - i * .125
        for e in (-1, 1): f.curve([(e * .04, -.262, z + .02), (e * .22, -.262 + .02 * i * .3, z - .03), (e * .40, -.12, z - .01), (e * .44, .08, z + .08)], [.026, .030, .030, .02], .015, n=8); f.curve([(e * .06, -.30, z - .055), (e * .22, -.29, z - .10), (e * .38, -.16, z - .08)], [.012, .024, .010], .012, n=8, how="cut")
    f.ball((-.12, -.30, 3.27), (.13, .16, .17), .03, how="cut")
    for e in (-1, 1):
        f.chain([(e * .30, .03, 4.30), (e * .50, .02, 4.25), (e * .66, .05, 3.72), (e * .72, .05, 3.35)], [.15, .185, .145, .115], .07); f.chain([(e * .72, .05, 3.35), (e * .76, .0, 3.02), (e * .80, -.08, 2.56)], [.118, .125, .072], .05)
        f.chain([(e * .80, -.08, 2.56), (e * .815, -.115, 2.36)], [.075, .098], .05, .55, (0, 1, 0))
        for k, (dy, l, sp) in enumerate(((-.085, .27, -.06), (-.03, .32, -.02), (.028, .30, .025), (.08, .24, .06))): a = V(e * .815, -.125 + dy, 2.30); f.chain([a, a + (e * .02, sp * .5 - .01, -l * .5), a + (e * -.035, sp - .03, -l)], [.038, .032, .020], .015)
        f.chain([(e * .79, -.17, 2.46), (e * .76, -.26, 2.32), (e * .74, -.30, 2.20)], [.042, .036, .024], .02)
        f.chain([(e * .22, .0, 2.72), (e * .25, -.02, 2.2), (e * .27, -.03, 1.47)], [.225, .205, .135], .07); f.chain([(e * .27, -.03, 1.47), (e * .28, .05, 1.10), (e * .28, .04, .30)], [.140, .150, .085], .06)
        f.chain([(e * .28, .10, .12), (e * .29, -.10, .13), (e * .30, -.38, .08)], [.115, .115, .080], .05)
        for z, r in ((1.62, .17), (.42, .125), (.52, .13)): f.curve([(e * .27 + math.cos(a) * r, .0 + math.sin(a) * r, z + .02 * math.sin(3 * a)) for a in np.linspace(0, 6.283, 9)], [.022] * 9, .03, n=4)     # folds of what they wore
    for z, r, d in ((2.80, .385, .25), (2.72, .37, .245)): f.curve([(math.cos(a) * r, .02 + math.sin(a) * d, z + .02 * math.sin(4 * a)) for a in np.linspace(0, 6.283, 13)], [.028] * 13, .03, n=4)
    f.shift(lambda x, y, z: .016 * np.clip(ridged(x * 3.6, y * 3.6, z * 2.6, 61, 3) - .70, 0, 1) * 5 + .010 * fbm(x * 9, y * 9, z * 9, 63), far=.12); return f


def cut(f, i):
    """piece i: the body, where this seed is the nearest. The breaks are rough"""
    g = Field.__new__(Field); g.__dict__.update(f.__dict__); X, Y, Z = np.meshgrid(*[f.lo[k] + np.arange(f.n[k]) * f.vox for k in range(3)], indexing="ij", sparse=True); near = np.full(f.n, 9e9, np.float32); mine = None
    w = cut.warp if cut.warp is not None else tuple(.055 * noise(X * 5, Y * 5, Z * 5, 70 + k) + .022 * noise(X * 15, Y * 15, Z * 15, 80 + k) for k in range(3)); cut.warp = w
    if cut.d is None: cut.d = [np.sqrt((X + w[0] - p[0]) ** 2 + (Y + w[1] - p[1]) ** 2 + ((Z + w[2] - p[2]) * 1.0) ** 2).astype(np.float32) for p in P_]
    for k, d in enumerate(cut.d):
        if k != i: near = np.minimum(near, d)
    g.f = np.maximum(f.f, (cut.d[i] - near) * .5 + .004).astype(np.float32); return g


cut.warp = cut.d = None


def S(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


def main(out, N=1024):
    os.makedirs(out, exist_ok=True); kit.fresh(); f = body(); lows, his = [], []
    for i in range(len(SEEDS)):
        h = kit.from_field("H%d" % (i + 1), cut(f, i)); l = kit.copy(h, "C%d" % (i + 1)); kit.reduce(l, 340 if SEEDS[i][0] not in ("Head", "HandL", "HandR") else 800 if SEEDS[i][0] == "Head" else 460); lows.append(l); his.append(h)
    print("TRIS", sum(kit.tris(o) for o in lows)); np.savez(out + "/body.npz", f=f.f, lo=f.lo, vox=f.vox)
    bpy.ops.object.select_all(action="DESELECT")
    for o in lows: o.data.shade_smooth(); o.data.set_sharp_from_angle(angle=math.radians(50)); o.select_set(True)
    bpy.context.view_layer.objects.active = lows[0]; bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0); bpy.ops.uv.select_all(action="SELECT"); bpy.ops.uv.average_islands_scale(); bpy.ops.uv.pack_islands(rotate=True, margin_method="FRACTION", margin=4 / N); bpy.ops.object.mode_set(mode="OBJECT")
    sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = 2; sc.cycles.use_denoising = False; m = bpy.data.materials.new("bake"); m.use_nodes = True; node = m.node_tree.nodes.new("ShaderNodeTexImage"); m.node_tree.nodes.active = node; R = {}
    for o in lows: o.data.materials.clear(); o.data.materials.append(m)
    for kind, op in (("POSITION", {}), ("NORMAL", {"normal_space": "TANGENT"}), ("OBJ", {"normal_space": "OBJECT"})):
        sc.cycles.samples = 1 if kind == "POSITION" else 2                                      # places are added up, not averaged
        img = bpy.data.images.new(kind, N, N, float_buffer=True, alpha=True); img.colorspace_settings.name = "Non-Color"; img.generated_color = (0, 0, 0, 0); node.image = img
        for l, h in zip(lows, his):
            for q in lows + his: q.hide_render = q is not l and q is not h
            bpy.ops.object.select_all(action="DESELECT"); h.select_set(True); l.select_set(True); bpy.context.view_layer.objects.active = l
            bpy.ops.object.bake(type="NORMAL" if kind == "OBJ" else kind, use_selected_to_active=True, cage_extrusion=.03, max_ray_distance=.08, margin=0, use_clear=False, **op)
        a = np.empty(N * N * 4, np.float32); img.pixels.foreach_get(a); R[kind] = a.reshape(N, N, 4)
    q = R["POSITION"]; q = q[q[..., 3] > .5]; print("TRIS where", q.min(0), q.max(0))
    for h in his: bpy.data.objects.remove(h)
    paint(out, f, R, N)
    import atlas_material
    mat = atlas_material.material(out, "ash", 2.0); bones = {}
    for i, o in enumerate(lows): o.data.materials.clear(); o.data.materials.append(mat); o.vertex_groups.new(name="C%d" % (i + 1)).add(range(len(o.data.vertices)), 1, "REPLACE"); o.hide_render = False
    bpy.ops.object.select_all(action="DESELECT")
    for o in lows: o.select_set(True)
    bpy.context.view_layer.objects.active = lows[0]; bpy.ops.object.join(); o = bpy.context.view_layer.objects.active; o.data.validate(); o.name = o.data.name = "Ash"
    ar = bpy.data.objects.new("AshRig", bpy.data.armatures.new("AshRig")); bpy.context.collection.objects.link(ar); bpy.context.view_layer.objects.active = ar; bpy.ops.object.select_all(action="DESELECT"); ar.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
    for k, a, b in [("Body", (0, 0, 0), (0, 0, .3))] + [("C%d" % (i + 1), p, V(*p) + (0, 0, .1)) for i, (_, p) in enumerate(SEEDS)]: e = ar.data.edit_bones.new(k); e.head, e.tail = a, b; e.parent = ar.data.edit_bones["Body"] if k != "Body" else None
    bpy.ops.object.mode_set(mode="OBJECT"); o.parent = ar; o.modifiers.new("Rig", "ARMATURE").object = ar
    json.dump([[s, [round(v, 3) for v in p]] for s, p in SEEDS], open(out + "/pieces.json", "w")); bpy.ops.wm.save_as_mainfile(filepath=out + "/ash.blend"); bpy.ops.export_scene.gltf(filepath=out + "/Ash.glb", export_format="GLB", export_yup=True, export_animations=False)


def paint(out, f, R, N):
    from PIL import Image
    import importlib.util; sp = importlib.util.spec_from_file_location("ember", os.path.join(HERE, "..", "wendigo-ember", "paint.py")); E = importlib.util.module_from_spec(sp); sp.loader.exec_module(E)
    P = R["POSITION"][..., :3]; on = R["POSITION"][..., 3] > .5; p = P[on]; nn = R["OBJ"][..., :3][on] * 2 - 1; x, y, z = p.T; q = np.clip(((p - f.lo) / f.vox).round().astype(int), 0, f.n - 1); deep = -f.f[q[:, 0], q[:, 1], q[:, 2]]           # how far under the skin: a break
    inner = S(.012, .040, deep); fine, wide = fbm(x * 15, y * 15, z * 15, 201, 4), fbm(x * 2, y * 2, z * 2, 205, 3); e1, w1 = E.cells(p, .20, 11); e2, w2 = E.cells(p, .085, 23)
    ash = np.clip(.12 + .35 * S(4.5, 4.7, z) + .5 * nn[:, 2] + .3 * w1 + .5 * fbm(x * 4, y * 4, z * 4, 31, 3), 0, 1); c = np.array([.050, .044, .042]) * (.7 + .55 * w1 + .3 * w2 + .35 * fine)[:, None]; c = c * (1 - .6 * ash[:, None]) + np.array([.50, .47, .44]) * (.6 * ash * (.85 + .4 * fine))[:, None]
    D = np.sort(np.linalg.norm(p[:, None] - P_[None], axis=2), axis=1); seam = S(.085, .0, D[:, 1] - D[:, 0] + .03 * noise(x * 9, y * 9, z * 9, 44))                                                       # it glows along the breaks between the pieces, and little elsewhere
    heat = np.clip(.30 + .22 * wide + .42 * np.exp(-((z - 3.7) / .55) ** 2 - (x / .34) ** 2) + .35 * seam - .5 * S(4.55, 4.7, z), 0, 1); wd = (.0025 + .008 * heat ** 1.5) * np.clip(1 + noise(x * 3, y * 3, z * 3, 41), .3, 2.2); t = np.maximum(S(wd * 2, wd * .15, e1) * S(.35, .7, heat), S(wd, 0, e2) * S(.75, 1., heat) * .6) * (.42 + .45 * heat); t = np.maximum(t, seam ** 3 * .5 * (.5 + .5 * noise(x * 6, y * 6, z * 6, 45)))
    sock = np.min([np.linalg.norm((p - (e * .112, -.235, 4.935)) / (.080, .085, .072), axis=1) for e in (-1, 1)] + [np.linalg.norm((p - (0, -.225, 4.650)) / (.105, .10, .165), axis=1)], 0); hole = S(1.12, .95, sock); t = np.maximum(t * (1 - hole), S(.92, .55, sock) * np.clip(.80 + .45 * noise(x * 16, y * 16, z * 10, 46), .5, .97)); c = c * (1 - .85 * hole)[:, None]                       # it burns behind the eyes and in the mouth
    core = np.clip(.50 + .40 * noise(x * 7, y * 7, z * 7, 47) + 1.6 * np.clip(deep - .03, 0, .2), 0, 1); t = np.maximum(t * (1 - inner), inner * core); F = E.fire(t); c = c * (1 - t[:, None]) + F * np.clip(t * 1.6, 0, 1)[:, None]; g = np.clip(t * 1.15, 0, 1)
    srgb = lambda v: np.where(v < .0031308, v * 12.92, 1.055 * np.clip(v, 0, None) ** (1 / 2.4) - .055)
    def save(v, name, base):
        a = np.zeros((N, N, 3), np.float32) + base; a[on] = v if v.ndim == 2 else np.repeat(v[:, None], 3, 1)
        from project import fill
        a = fill(a * on[..., None], on.astype(np.float32)); Image.fromarray((np.clip(a[::-1], 0, 1) * 255 + .5).astype("u1")).save(out + "/ash_%s.png" % name)
    save(srgb(c), "color", 0); save(np.clip(.85 - .25 * w2 * (1 - ash), .3, 1), "rough", .8); save(g, "glow", 0); save(R["NORMAL"][..., :3][on], "normal", (.5, .5, 1))


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
