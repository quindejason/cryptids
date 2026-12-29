"""The scarecrow on El Silbón's own bones. rig.py OUT : OUT/rigged.blend and OUT/ElSilbonStraw.glb. Head, Chest, LeftArm and LeftFoot are his own (OUT/straw/low.blend).
More pieces than the free one: Post (on his back) and Straw (all the blades that come out of him, on the bones of what they come out of). Hair is straw too.
Five stiff ones without bones, of the crow on the post (bird.py; Client/Living moves them). Afterwards el-silbon/sack.py OUT makes his sack, as for the free one.
The crow's pictures are those of crows/crow.py, copied into OUT as Crow_color.png and so on."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "el-silbon")]
import spec, body, bird, kit, bpy
from sculpt import V, noise
from look import load, shines
shines(); import render; rig = load("el-silbon", "rig")
OUT = None
S = rig.S


def paint(out):
    global mats, OUT
    OUT = out; mats = {s: render.material(out, s) for s in ("Cloth", "Straw", "Crow")}
    for n in spec.PARTS:
        if n in bpy.data.objects: bpy.data.objects.remove(bpy.data.objects[n])
    with bpy.data.libraries.load(out + "/straw/low.blend") as (a, b): b.objects = [n for n in a.objects if n in spec.PARTS]
    for o in b.objects: bpy.context.scene.collection.objects.link(o)
    for s, names in (("Cloth", spec.CLOTH), ("Straw", spec.PARTS)):
        for n in names: o = bpy.data.objects[n]; o.data.materials.clear(); o.data.materials.append(mats[s])
    for n in spec.PARTS: bpy.data.objects[n].data.uv_layers.active.name = "UVMap"


old = rig.weights
def weights(name, P):
    if name != "Head": return old(name, P)
    x, y, z = P.T; neck = S(9.20, 9.50, z); under = (1 - S(-.004, .004, z - body.mouth(x))) * S(.05, .0, np.abs(x) - body.WIDE) * (1 - S(-.86, -.66, y)); jaw = under * S(9.34, 9.44, z)                                                # his mouth is where the free one's jaw is, so it opens when he whistles
    return {"UpperTorso": 1 - neck, "Head": neck * (1 - jaw), "Jaw": neck * jaw}


# ---------------------------------------------------------------- straw
def blades(name, spots, g):
    """flat stalks, bent, broken off at the end. spots: (at, to, half its width, bend)"""
    P, F, U = [], [], []; uv = [np.load(OUT + "/spot_straw%d.npy" % i) for i in range(4)]
    for at, to, w, bend in spots:
        d = to - at; L = np.linalg.norm(d); u = np.cross(d / L, g.normal(0, 1, 3)); u /= np.linalg.norm(u); n = np.cross(u, d / L); q = uv[g.choice(4, p=(.4, .3, .15, .15))]; cu = q[0] + g.uniform(-.7, .7) * q[2]; k = len(P); st = 2 if L < .3 else 3
        for i in range(st + 1):
            t = i / st; c = at + d * t + bend * np.sin(np.pi * .5 * t) * t; ww = w * (1 - .45 * t)
            P += [c - u * ww, c + n * ww * .7, c + u * ww]; U += [(cu - .1 * q[2], q[1] + (t - .5) * q[2]), (cu, q[1] + (t - .5) * q[2]), (cu + .1 * q[2], q[1] + (t - .5) * q[2])]
        for i in range(st):
            a = k + i * 3; F += [(a, a + 1, a + 4, a + 3), (a + 1, a + 2, a + 5, a + 4), (a + 2, a, a + 3, a + 5)]
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(map(float, p)) for p in P], [], F); lay = me.uv_layers.new(name="UVMap").data
    for l in me.loops: lay[l.index].uv = U[l.vertex_index]
    me.materials.append(mats["Straw"]); o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    import bmesh
    b = bmesh.new(); b.from_mesh(me); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(me); b.free(); me.shade_smooth(); return o


def bundle(g, n, at, way, long, wide=(.008, .015), spread=.35, droop=.25):
    """at(i) -> a point, way(i, point) -> outwards"""
    out = []
    for i in range(n):
        p = at(i); w = way(i, p); w = w / np.linalg.norm(w) + g.normal(0, spread, 3) * (1, 1, .8); w /= np.linalg.norm(w); L = g.uniform(*long); out.append((p - w * .06, p + w * L, g.uniform(*wide), V(g.normal(0, .03), g.normal(0, .03), -droop * L * g.uniform(.3, 1.2))))
    return out


def strands(out, g):
    made = _strands(out, g); h = made["Hair"]; bpy.data.objects.remove(h); spots = []
    for i in range(120):                                                                                                                                    # out from under his hat, more of it behind
        a = np.radians(g.uniform(52, 308)); k = g.uniform(.95, 1.05); p = V(np.sin(a) * .37 * k, -.72 - np.cos(a) * .41 * k, 10.34 + g.uniform(-.05, .05)); L = g.uniform(.45, 1.05) * (1 if 80 < np.degrees(a) < 280 else .70); spots.append((p, p + V(np.sin(a) * g.uniform(.10, .30), -np.cos(a) * g.uniform(.05, .22) + .04, -L), g.uniform(.009, .016), V(np.sin(a), -np.cos(a), 0) * g.uniform(.04, .12)))
    made["Hair"] = blades("Hair", spots, g); return made
_strands = rig.strands


def straw(g):
    """out of his collar, his cuffs, the gap of his shirt, the hems of his trousers, the neck of the sack"""
    ring = lambda c, r, a: V(c[0] + np.sin(a) * r[0], c[1] - np.cos(a) * r[1], c[2]); A = lambda: g.uniform(-np.pi, np.pi); made = []
    def put(spots, name, side=None):
        o = blades("s", spots, g); P = np.array([s[0] for s in spots]); W = weights(name, P) if isinstance(name, str) else name(P); W = {b: np.repeat(np.broadcast_to(v, len(P)), [3 * ((2 if np.linalg.norm(s[1] - s[0]) < .3 else 3) + 1) for s in spots]) for b, v in W.items()}; rig.dress(o, W); made.append(o); return o
    neck = lambda P: {"UpperTorso": np.ones(len(P))}
    put(bundle(g, 120, lambda i: ring((0, -.42, 9.16 + g.uniform(-.05, .06)), (.30, .30), A()), lambda i, p: V(p[0], p[1] + .42, g.uniform(-.10, .30) * .6), (.16, .42)), neck)
    put(bundle(g, 90, lambda i: V(.05 + g.normal(0, .09), -.60 - g.uniform(0, .03), g.uniform(6.9, 8.95)), lambda i, p: V(p[0] * 3 + g.normal(0, .3), -1, g.uniform(-.8, .2)), (.10, .30), droop=.5), "Chest")
    for s, n in ((1, "Left"), (-1, "Right")):
        flip = lambda P, n=n, s=s: {b if s > 0 else b.replace("Left", "Right"): v for b, v in old("LeftArm", P * (s, 1, 1)).items()}
        put(bundle(g, 74, lambda i, s=s: ring((s * 1.03, 0, 7.42), (.17, .17), A()), lambda i, p, s=s: V((p[0] - s * 1.03) * 2.2, p[1] * 2.2, -1.), (.16, .46), spread=.22, droop=.05), flip)
        leg = lambda P, n=n: {n + "LowerLeg": np.full(len(P), .45), n + "Hem": np.full(len(P), .55)}
        put(bundle(g, 84, lambda i, s=s: ring((s * .63, .13, 1.12 + g.uniform(-.05, .10)), (.24, .30), A()), lambda i, p, s=s: V((p[0] - s * .63) * 1.8, (p[1] - .13) * 1.8, -1.), (.22, .55), spread=.20, droop=.05), leg)
    put(bundle(g, 40, lambda i: ring((-.62, -.02, 9.34), (.17, .17), A()), lambda i, p: V(p[0] + .62, p[1] + .02, .10), (.12, .34)), lambda P: {"Sack0": np.ones(len(P))})
    P = kit.coords(bpy.data.objects["Shirt"]); m = np.flatnonzero((P[:, 2] < 6.3)); put(bundle(g, 60, lambda i: P[g.choice(m)] + (0, 0, .08), lambda i, p: V(p[0] * .5, (p[1] + .12) * .5, -1.), (.14, .40), spread=.2, droop=.0), "Shirt")
    o = kit.join("Straw", made); return o


def game(out, parts, r):
    g = np.random.default_rng(17); p = bpy.data.objects["Post"]; rig.dress(p, {"UpperTorso": np.ones(len(p.data.vertices))}); more = [p, straw(g)]
    for o in more: rig.bind(o, r)
    made, hinge = bird.pieces()
    for n, (P, F, U) in made.items():
        me = bpy.data.meshes.new(n); me.from_pydata([tuple(map(float, q)) for q in P], [], F); lay = me.uv_layers.new(name="UVMap").data
        for l in me.loops: lay[l.index].uv = U[l.vertex_index]
        me.shade_smooth(); me.materials.append(mats["Crow"]); o = bpy.data.objects.new(n, me); bpy.context.scene.collection.objects.link(o); more.append(o); o.hide_render = n in ("CrowLeft", "CrowRight")
    print("hinges, in Roblox's axes", {k: [round(float(-v[0]), 3), round(float(v[2]), 3), round(float(v[1]), 3)] for k, v in hinge.items()})
    for o in more: print(o.name, kit.tris(o), flush=True)
    for n in ("SackOpen", "SackInside"): bpy.data.objects[n].hide_render = True
    bpy.ops.wm.save_as_mainfile(filepath=out + "/rigged.blend"); keep(out, parts, r, more, "ElSilbonStraw")


rig.paint, keep, rig.game, rig.weights, rig.strands = paint, rig.game, game, weights, strands
if __name__ == "__main__":
    rig.main(sys.argv[sys.argv.index("--") + 1])
