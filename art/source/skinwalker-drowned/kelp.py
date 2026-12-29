"""Straps of kelp for the drowned one, since he is quindejason's hairless Skinwalker again (Brady, 29 Dec 2026, 14:07 ET: "make a drowned skin for that model"). Before that he wore
the long hair of double/ as waterweed (rig.py, weed); those six pieces stay out of the game now, and these three come on: HeadKelp, BackKelp, HipKelp.
  blender -b --factory-startup -P kelp.py -- DoubleDrowned2.glb OUT      writes OUT/DrownedKelp.glb, OUT/Kelp_color.png, _normal, _rough and OUT/all.blend (everything together, to look at)
They lie close on the skin and each piece hangs on one part of the body, so they need no bones and nothing goes through them when he runs on all fours.
The last lines printed are for Specs.Drowned.extra: where the middle of each piece is, from the root, as Roblox counts, and how big it is."""
import sys, os, math
import numpy as np, bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
SRC, OUT = sys.argv[sys.argv.index("--") + 1:][:2]
TALL, N = 4.72, 512
HAIR = ("Scalp", "Mane", "LeftArmHair", "RightArmHair", "LeftLegHair", "RightLegHair")
g = np.random.default_rng(5)

# ---- the picture: two straps side by side, each half of the sheet: a thick midrib, ruffled thin edges, holes, a pale rim of slime
def sheet():
    v, u = np.mgrid[0:N, 0:N] / N; col = np.zeros((N, N, 4), np.float32); high = np.zeros((N, N))
    def soft(sx, sy, seed):
        r = np.random.default_rng(seed); a = r.random((sy + 1, sx + 1)); a[-1] = a[0]; x, y = u * sx, v * sy; i, j = x.astype(int), y.astype(int); f, h = x - i, y - j; f, h = f * f * (3 - 2 * f), h * h * (3 - 2 * h)
        return (a[j, i] * (1 - f) + a[j, i + 1] * f) * (1 - h) + (a[j + 1, i] * (1 - f) + a[j + 1, i + 1] * f) * h
    blot, fine, long = soft(8, 10, 1), soft(48, 40, 2), soft(90, 6, 3)
    for k, (dark, pale) in enumerate((((.030, .055, .018), (.20, .235, .06)), ((.060, .045, .014), (.27, .20, .055)))):
        x = (u - k * .5) * 4 - 1; on = (x >= -1) & (x < 1); wave = .80 + .10 * np.sin(v * 2 * np.pi * 7 + k) + .07 * np.sin(v * 2 * np.pi * 13 + 2 * k); a = np.abs(x) / wave
        t = np.clip(.18 + .5 * blot + .35 * (long - .5) + .25 * (fine - .5), 0, 1); rib = np.exp(-(x / .10) ** 2); t = np.clip(t + .30 * rib + .35 * np.exp(-((a - .94) / .05) ** 2), 0, 1)
        c = np.array(dark) * (1 - t[..., None]) + np.array(pale) * t[..., None]; hole = (fine > .86) & (np.abs(x) > .25) & (a < .85)
        col[on, :3] = c[on]; col[..., 3][on] = ((a < 1) & ~hole)[on]; h = .9 * rib + .25 * np.sin(np.abs(x) * 16 + v * 60) * np.clip(np.abs(x) - .2, 0, 1) + .35 * long; high[on] = h[on]
    srgb = lambda c: np.where(c < .0031308, c * 12.92, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - .055)
    gx, gy = np.gradient(high, axis=1) * 5, np.gradient(high, axis=0) * 5; n = np.dstack([-gx, -gy, np.ones_like(gx)]); n /= np.linalg.norm(n, axis=2)[..., None]
    rough = np.clip(.24 + .22 * fine, 0, 1)
    def save(name, a):
        im = bpy.data.images.new(name, N, N, alpha=True); im.colorspace_settings.name = "sRGB" if name.endswith("color") else "Non-Color"; im.pixels.foreach_set(np.ascontiguousarray(a, np.float32).ravel()); im.filepath_raw = OUT + "/" + name + ".png"; im.file_format = "PNG"; im.save(); return im
    one = np.ones((N, N)); return save("Kelp_color", np.dstack([srgb(col[..., :3]), col[..., 3]])), save("Kelp_normal", np.dstack([n * .5 + .5, one])), save("Kelp_rough", np.dstack([rough] * 3 + [one]))

def material(c, n, r):
    m = bpy.data.materials.new("Kelp"); m.use_nodes = True; t = m.node_tree; b = next(x for x in t.nodes if x.type == "BSDF_PRINCIPLED")
    def pic(i): x = t.nodes.new("ShaderNodeTexImage"); x.image = i; return x
    pc, pn, pr = pic(c), pic(n), pic(r); nm = t.nodes.new("ShaderNodeNormalMap"); t.links.new(pc.outputs[0], b.inputs["Base Color"]); t.links.new(pc.outputs[1], b.inputs["Alpha"]); t.links.new(pn.outputs[0], nm.inputs["Color"]); t.links.new(nm.outputs[0], b.inputs["Normal"]); t.links.new(pr.outputs[0], b.inputs["Roughness"])
    return m

bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=SRC)
for o in list(bpy.data.objects):
    if o.type == "MESH" and (o.name in HAIR or o.name.startswith("Icosphere")): bpy.data.objects.remove(o)
OWN = {"HeadKelp": ("Head",), "BackKelp": ("UpperTorso",), "HipKelp": ("LowerTorso", "UpperTorso")}
def tree(names):
    P, F = [], []
    for n in names:
        o = bpy.data.objects[n]; k = len(P); P += [o.matrix_world @ v.co for v in o.data.vertices]; F += [[k + i for i in f.vertices] for f in o.data.polygons]
    return BVHTree.FromPolygons(P, F)
trees = {k: tree(v) for k, v in OWN.items()}
unit = lambda a: a / np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-9)

def strap(piece, way, wide, half, lift=.02, start=0.):
    """way: points near the skin. It is laid on the skin of its own part of the body, a little ruffled, narrow at both ends"""
    tight = .38 if piece == "HeadKelp" else .8                                              # wet on a bald skull: from the side a gap of .07 looked like a handle
    from_ = np.array(way, float); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(from_, axis=0), axis=1))]; n = max(6, int(d[-1] / .10)); s = np.linspace(0, d[-1], n); p = np.stack([np.interp(s, d, from_[:, i]) for i in range(3)], 1)
    for _ in range(3): p[1:-1] = (p[:-2] + 2 * p[1:-1] + p[2:]) / 4
    T = trees[piece]; hit = [T.find_nearest(Vector(q)) for q in p]; q = np.array([h[0] for h in hit]); nn = np.array([h[1] for h in hit])
    for _ in range(6): q[1:-1] = (q[:-2] + 2 * q[1:-1] + q[2:]) / 4; nn[1:-1] = unit(nn[:-2] + 2 * nn[1:-1] + nn[2:])
    t = unit(np.gradient(q, axis=0)); side = unit(np.cross(t, nn)); P, U = [], []; m = 5; ph = g.uniform(0, 6)
    for i in range(n):
        k = i / (n - 1); w = wide * min(1, .30 + 3.2 * k, .22 + 2.4 * (1 - k)) * (1 + .12 * math.sin(s[i] * 5 + ph))
        for j in range(m):
            x = j / (m - 1) * 2 - 1; e = q[i] + side[i] * x * w; h = T.find_nearest(Vector(e)); at, no = np.array(h[0]), np.array(h[1]); no = unit(no * .6 + nn[i] * .4)
            P.append(at + no * tight * (lift + .022 * (1 - abs(x)) + .016 * abs(x) * (1 + math.sin(s[i] * 9 + 2.6 * x + ph)))); U.append(((x * .97 + 1) / 4 + half * .5, start + s[i] / 1.7))
    F = [(i * m + j, i * m + j + 1, (i + 1) * m + j + 1, (i + 1) * m + j) for i in range(n - 1) for j in range(m - 1)]; return P, F, U

Z = lambda *a: [(x, y, z) for x, y, z in a]
LAID = {
    "HeadKelp": [(Z((.10, -1.05, 9.05), (.08, -.75, 9.45), (.10, -.2, 9.5), (.16, .25, 9.2), (.22, .35, 8.7), (.20, .3, 8.3)), .15, 0), (Z((-.05, -.80, 9.45), (-.30, -.4, 9.42), (-.55, -.25, 9.0), (-.58, -.30, 8.6), (-.48, -.35, 8.2)), .12, 1),
                 (Z((.25, -.5, 9.4), (.5, -.35, 9.1), (.55, -.2, 8.7), (.45, -.1, 8.3)), .09, 1)],
    "BackKelp": [(Z((-.72, -.95, 6.85), (-.78, -.95, 7.3), (-.80, -.5, 7.85), (-.74, .2, 8.0), (-.62, .9, 7.5), (-.50, 1.0, 6.8), (-.42, .9, 6.1), (-.38, .7, 5.5)), .22, 0), (Z((-1.12, -.8, 6.95), (-1.10, -.4, 7.75), (-1.02, .3, 7.9), (-.95, .9, 7.3), (-.86, .9, 6.7)), .15, 1),
                 (Z((.40, -.9, 6.95), (.40, -.7, 7.55), (.36, .1, 8.0), (.16, .9, 7.7), (.0, 1.0, 7.0), (.12, .9, 6.2), (.10, .7, 5.6)), .17, 1), (Z((.62, .9, 7.7), (.6, 1.0, 7.1), (.45, .9, 6.5), (.4, .8, 5.9)), .12, 0)],
    "HipKelp": [(Z((.10, -.7, 4.98), (.45, -.6, 4.86), (.72, -.1, 4.8), (.62, .45, 4.75), (.25, .7, 4.8), (-.2, .7, 4.86), (-.6, .4, 4.9), (-.7, 0, 4.9)), .12, 0), (Z((-.16, .8, 4.95), (-.24, .8, 4.6), (-.28, .8, 4.2)), .15, 1), (Z((.28, .8, 4.95), (.34, .8, 4.55), (.30, .8, 4.15)), .13, 0),
                (Z((-.42, -.7, 5.0), (-.42, -.7, 4.65), (-.36, -.7, 4.35)), .11, 1), (Z((-.8, 0, 4.95), (-.8, .05, 4.6), (-.8, .1, 4.3)), .12, 0)],
}
mat = material(*sheet()); made = []
for name, list_ in LAID.items():
    P, F, U = [], [], []
    for i, (way, wide, half) in enumerate(list_): p, f, u = strap(name, way, wide, half, .016 + .012 * i, i * .37); k = len(P); P += p; F += [tuple(k + a for a in q) for q in f]; U += u
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(map(float, q)) for q in P], [], F); me.materials.append(mat); lay = me.uv_layers.new(name="UVMap").data
    for l in me.loops: lay[l.index].uv = U[l.vertex_index]
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons)); o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); made.append(o)
bpy.ops.wm.save_as_mainfile(filepath=OUT + "/all.blend")
for o in bpy.data.objects: o.select_set(o in made)
bpy.ops.export_scene.gltf(filepath=OUT + "/DrownedKelp.glb", use_selection=True, export_apply=True, export_yup=True)
for o in made:
    c = np.array([v.co for v in o.data.vertices]); lo, hi = c.min(0), c.max(0); m, z = (lo + hi) / 2, hi - lo; print("%s = { V3(%.3f, %.3f, %.3f), V3(%.3f, %.3f, %.3f) }, -- %d triangles" % (o.name, -m[0], m[2] - TALL, m[1], z[0], z[2], z[1], 2 * len(o.data.polygons)))
