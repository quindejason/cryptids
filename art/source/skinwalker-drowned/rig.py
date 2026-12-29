"""The drowned one on the Skinwalker's own bones. rig.py OUT : OUT/game/rigged.blend and OUT/game/DoubleDrowned.glb. Pieces that are only his:
Eels    two that slide through the ribs for ever. Every body.STEP of them has a bone (EelA0, EelA1, ... on the chest); Client/Living slides each bone to the place of the
        next one and starts again, and because the skin repeats just as often nobody sees where. Their ends lie in the flesh of the back
Looker  the one that looks out of the belly, on bones Look0, Look1, ...
Peeper  the one in the eye, Shackle the loose end of the chain: without bones, Client/Living moves them round body.PEEP and body.HANG
Chain, weed and mussels follow the skin they lie on, one piece for every part of the body: a skin only follows the bones of the part it is joined to"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import spec, body, kit, bpy
from sculpt import V, rot
from look import load, shines, plain
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
shines(); import render, rigging; rig = load("skinwalker", "rig")
class Own: PARTS, SHEETS, TALL, NAME = ["Head", "Eyes", "Teeth", "Body"], spec.SHEETS, spec.TALL, "DoubleDrowned"
rig.spec, rig.GAME = Own, True
bones, export = rig.skeleton, rigging.export
MORE, mats, unit = [], {}, rigging.unit


def skeleton():
    J = bones()
    for n, p in body.PATHS.items():
        for i, q in enumerate(p): J["%s%d" % (n, i)] = ("UpperTorso", tuple(map(float, q)))
    for i, q in enumerate(body.LOOKJ): J["Look%d" % i] = ("Look%d" % (i - 1) if i else "UpperTorso", tuple(map(float, q)))
    return J


def paint(out, sheets):
    render.paint(out, spec.SHEETS); mats["Eel"] = render.material(out, "Eel", True); mats["Face"] = bpy.data.objects["Head"].data.materials[0]


def mesh(name, P, F, U, mat):
    """U: one for every corner"""
    me = bpy.data.meshes.new(name); me.from_pydata(np.asarray(P, float).tolist(), [], [tuple(int(i) for i in f) for f in F]); lay = me.uv_layers.new(name="UVMap").data; lay.foreach_set("uv", np.asarray(U, np.float32).ravel())
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons)); me.materials.append(mat); o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o


def frames(p):
    """a direction across at each point that never turns more than it has to"""
    t = np.gradient(p, axis=0); t = unit(t); u = np.cross(t[0], (0, 0, 1)); u = [u / np.linalg.norm(u)]
    for a in t[1:]: v = u[-1] - a * (u[-1] @ a); u.append(v / np.linalg.norm(v))
    return t, np.array(u), np.cross(t, np.array(u))


def eels():
    from scipy.interpolate import CubicSpline
    P, F, U, W, per, n = [], [], [], {}, 3, 10
    for name, J in body.PATHS.items():
        s = np.arange((len(J) - 1) * per + 1) / per; p = CubicSpline(np.arange(len(J)), J)(s); t, a, b = frames(p); k = len(P); m = n + 2                               # a ring, and then the fin
        for i in range(len(s)):
            r = body.RAD * min(1, .45 + .55 * min(s[i], s[-1] - s[i]) / 1.2); ang = np.arange(n) / n * 2 * np.pi; P += [p[i] + r * (np.sin(q) * a[i] + np.cos(q) * b[i]) for q in ang] + [p[i] + (r + .034) * b[i], p[i] + r * .9 * b[i]]
            j = min(int(s[i]), len(J) - 2); f = s[i] - j
            for q in range(m): W.setdefault("%s%d" % (name, j), {})[k + i * m + q] = 1 - f; W.setdefault("%s%d" % (name, j + 1), {})[k + i * m + q] = f
        for i in range(len(s) - 1):
            for q in range(n): c = [(i, q), (i, q + 1), (i + 1, q + 1), (i + 1, q)]; F.append([k + x * m + y % n for x, y in c]); U += [(s[x], .502 + .496 * y / n) for x, y in c]
            c = [(i, n, .53), (i, n + 1, .505), (i + 1, n + 1, .505), (i + 1, n, .53)]; F.append([k + x * m + y for x, y, _ in c]); U += [(s[x], v) for x, y, v in c]
    o = mesh("Eels", P, F, U, mats["Eel"]); return o, {b: np.array([w.get(i, 0.) for i in range(len(P))]) for b, w in W.items()}


def on_skin(O):
    """the bones of the skin nearest to any place"""
    at, who = [], []
    for o in [O["Body"], O["Head"]]:
        g = {x.index: x.name for x in o.vertex_groups}
        for v, p in zip(o.data.vertices, kit.coords(o)): at.append(p); who.append({g[q.group]: q.weight for q in v.groups})
    k = KDTree(len(at)); [k.insert(p, i) for i, p in enumerate(at)]; k.balance(); return lambda P: [who[k.find(p)[1]] for p in P]


def worn(o, W):
    names = sorted({b for w in W for b in w}); rig.dress(o, {b: np.array([w.get(b, 0.) for w in W]) for b in names}); return o


def link(c, along, flat, wide=.052, long=.112, r=.017):
    """one link of the chain, 8 by 4"""
    along, flat = unit(np.array([along]))[0], np.array(flat, float); flat = unit(np.array([flat - along * (flat @ along)]))[0]; out = np.cross(along, flat); P, F, U = [], [], []
    for i in range(8):
        a = (i + .5) / 8 * 2 * np.pi; m = c + flat * np.cos(a) * wide + along * np.sin(a) * long; e = unit(np.array([flat * np.cos(a) / wide + along * np.sin(a) / long]))[0]; P += [m + (e * np.cos(q) + out * np.sin(q)) * r for q in np.arange(4) * np.pi / 2]
    for i in range(8):
        for j in range(4): q = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]; F.append([(x % 8) * 4 + y % 4 for x, y in q]); U += [(.1 + x * .06, .02 + y * .055) for x, y in q]
    return P, F, U


def chained(O):
    tree = BVHTree.FromPolygons([tuple(p) for p in kit.coords(O["Body"])], [tuple(f.vertices) for f in O["Body"].data.polygons]); P, F, U = [], [], []
    def round_(z, tilt, turn, n=260):
        q = []
        for a in np.linspace(0, 2 * np.pi, n, endpoint=False):
            d = V(np.sin(a), -np.cos(a), 0); h = z + tilt * np.cos(a + turn); hit = tree.ray_cast(Vector(V(0, .14, h) + d * 1.6), Vector(-d), 1.6)[0]; q.append(np.array(hit) + d * .022 if hit else None)
        return np.array([x for x in q if x is not None])
    def add(c, along, flat): p, f, u = link(c, along, flat); k = len(P); P.extend(p); F.extend([[k + i for i in q] for q in f]); U.extend(u)
    for z, tilt, turn in ((4.93, .10, .3), (4.90, .15, 2.6)):
        q = round_(z, tilt, turn); q = np.r_[q, q[:1]]; d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; n = int(round(d[-1] / .178)); c = np.stack([np.interp(np.arange(n) / n * d[-1], d, q[:, i]) for i in range(3)], 1); mid = c.mean(0)
        for i in range(n): t = c[(i + 1) % n] - c[i - 1]; out = (c[i] - mid) * (1, 1, 0); up = np.cross(t, out); add(c[i], t, up * .8 + out * .6 if i % 2 else out * .8 - up * .6)
    ch = mesh("Chain", P, F, U, mats["Eel"]); rig.dress(ch, {"LowerTorso": np.ones(len(P))}); P, F, U = [], [], []
    hit = tree.ray_cast(Vector((1.6, -.02, 4.80)), Vector((-1, 0, 0)), 1.6)[0]; body.HANG = np.array(hit) + V(.05, 0, 0)
    for i in range(4): add(body.HANG + V(0, 0, -.10 - .178 * i), V(.02 * (-1) ** i, .02, -1), V(1, 0, 0) if i % 2 else V(0, 1, 0))
    sh = mesh("Shackle", P, F, U, mats["Eel"]); print("HANG", (body.HANG).round(3), flush=True); return ch, sh, tree


GROUP = {"Head": "Head", "UpperTorso": "Back", "LowerTorso": "Hip", **{s + n: s for s in ("Left", "Right") for n in ("UpperArm", "LowerArm", "Hand")}}
def parted(o, W, kind, size):
    """one piece for the head, the back, each arm, the hips. W: the bones of every corner, size: how many corners a leaf or a shell has"""
    first = [max(w, key=w.get) for w in W[::size]]; g = np.array([GROUP.get(b, "") for b in first]); me = o.data; made = []
    for n in ("Head", "Back", "Left", "Right", "Hip"):
        on = np.repeat(g == n, size)
        if n + kind not in PIECES or not on.any(): continue
        c = kit.copy(o, n + kind); made.append((c, [w for w, k in zip(W, on) if k], on))
    for c, w, on in made: at = on[[f.vertices[0] for f in c.data.polygons]]; kit.drop(c, lambda Q: at); worn(c, w)
    bpy.data.objects.remove(o); return [c for c, _, _ in made]
PIECES = ("HeadWeed", "BackWeed", "LeftWeed", "RightWeed", "HeadMussels", "BackMussels", "HipMussels")


def free_of(p):                                                                              # nothing grows over the hole, the eyes and the mouth
    X = np.abs(p[:, 0]); return ~((X < .84) & (p[:, 2] > 5.1) & (p[:, 2] < 7.25) & (body.torn(*p.T) > -.10)) & ~((p[:, 1] < -1.02) & (p[:, 2] > 8.1) & (p[:, 2] < 9.0))


def mussels(O, g, near):
    src = bpy.data.objects["Shell"]; src.data.uv_layers.active.name = "UVMap"; p0 = kit.coords(src); fs = [list(f.vertices) for f in src.data.polygons]; uv = [src.data.uv_layers.active.data[l].uv[:] for f in src.data.polygons for l in f.loop_indices]; P, F, U, W = [], [], [], []
    spots = [((.86, .30, 7.72), .36), ((1.05, -.10, 7.78), .26), ((-.42, .62, 7.55), .22), ((.40, .42, 4.72), .20), ((-2.02, .14, 4.1), .18), ((.32, -.55, 9.02), .17), ((.60, .02, 2.55), .16)]
    Pt, Nt = rigging.scatter([O["Body"], O["Head"]], lambda p, n: np.max([np.clip(1.3 - np.linalg.norm(p - np.array(c), axis=1) / r, 0, 1) for c, r in spots], 0) ** 1.2 * free_of(p), .066, g)
    for p, n in list(zip(Pt, Nt))[:120]:
        a = g.uniform(0, 2 * np.pi); u = np.cross(n, (np.cos(a), np.sin(a), .4)); u /= np.linalg.norm(u); w = np.cross(n, u); n2 = n + .5 * g.normal(0, .5) * w; n2 /= np.linalg.norm(n2); w = np.cross(n2, u); k = len(P); s = g.uniform(.17, .32)
        q = p - n * .012 + s * (p0[:, :1] * w + p0[:, 1:2] * u + p0[:, 2:] * n2); P += list(q); F += [[k + i for i in f] for f in fs]; U += uv; W += near([p]) * len(q)
    bpy.data.objects.remove(src); return parted(mesh("Mussels", P, F, U, mats["Face"]), W, "Mussels", len(p0))


def weed(O, g, near):
    def dens(p, n):
        x, y, z = p.T; X = np.abs(x)
        top = (z > 8.70) * np.clip((y + 1.10) * 5, 0, 1) * .55; nape = (z > 7.95) * (z <= 8.70) * (y > -.35) * .45; back = (z > 7.35) * (z < 8.1) * (X < 1.35) * (n[:, 2] > .15) * (y > .05) * .30; arm = (X > 1.5) * (z > 3.6) * (z < 6.6) * (n[:, 1] > .2) * .10; hip = (z > 4.60) * (z < 4.85) * .55 * (X < .8); rib = (X < .75) * (X > .12) * (z > 7.12) * (z < 7.32) * (y < 0) * .45
        return np.maximum.reduce([top, nape, back, arm, hip, rib]) * free_of(p)
    P, N = rigging.scatter([O["Body"], O["Head"]], dens, .135, g); z = P[:, 2]; head = z > 8.1; part = np.stack([P[:, 0] * 1.4, (P[:, 1] + .75) * .9, 0 * z], 1); D = np.where(head[:, None], part * (.55 * (z > 8.9))[:, None] + V(0, .10, -.9), V(0, 0, -1)); n = len(P)
    o, root, along = rigging.cards("Weed", P, N, D, np.where(head, g.uniform(.55, 1.05, n), g.uniform(.55, 1.15, n)), np.where(head, .26, .20), g.integers(0, 8, n), g, lift=.03, fall=.22, sink=.004, steps=4, twist=10, mat=mats["Eel"])
    lay = o.data.uv_layers.active.data; uv = np.empty(len(lay) * 2, np.float32); lay.foreach_get("uv", uv); uv[1::2] = .252 + .246 * uv[1::2]; lay.foreach_set("uv", uv); Q = kit.coords(o)
    tree = BVHTree.FromPolygons([tuple(p) for q in ("Body", "Head") for p in kit.coords(O[q])], [tuple(i + k for i in f.vertices) for q, k in (("Body", 0), ("Head", len(O["Body"].data.vertices))) for f in O[q].data.polygons])
    for i, q in enumerate(Q):                                                                 # laid wet on the skin
        at, nn, _, d = tree.find_nearest(Vector(q)); at, nn = np.array(at), np.array(nn); s = (q - at) @ nn
        if s < .012 or d < .60: Q[i] = q + (at + nn * (.012 + .012 * along[i]) - q) * (1 if s < .012 else .85)
    kit.set_coords(o, Q); W = near(Q); return parted(o, W, "Weed", 10)


def check(O):
    g = np.random.default_rng(11); arm = bpy.data.objects["Rig"]; near = on_skin(O); e, w = eels(); rig.dress(e, w); ch, sh, tree = chained(O); mu, we = mussels(O, g, near), weed(O, g, near)
    lo = bpy.data.objects["Looker"]; lo.data.uv_layers.active.name = "UVMap"; s = np.clip(body.along(kit.coords(lo), body.LOOK)[0] / .30, 0, len(body.LOOKJ) - 1.001); i = s.astype(int); f = s - i; rig.dress(lo, {"Look%d" % k: (i == k) * (1 - f) + (i + 1 == k) * f for k in range(len(body.LOOKJ))})
    lk = bpy.data.objects["Lock"]; lk.data.uv_layers.active.name = "UVMap"; hit = tree.ray_cast(Vector((.13, -1.6, 4.72)), Vector((0, 1, 0)), 2)[0]; q = kit.coords(lk) @ rot(6, 14, 8).T + np.array(hit) + V(0, -.075, -.03); kit.set_coords(lk, q); rig.dress(lk, {"LowerTorso": np.ones(len(q))}); lk.name = "Padlock"
    for o in [e, ch, lo, lk] + mu + we: rig.bind(o, arm)
    pe = bpy.data.objects["Peeper"]; pe.data.uv_layers.active.name = "UVMap"; MORE[:] = [e, lo, plain(pe), ch, lk, sh] + we + mu
    for o in MORE: print(o.name, kit.tris(o), flush=True)
    rigging.check({**O, **{o.name: o for o in MORE if o.vertex_groups}})


rig.skeleton, rig.paint, rig.check = skeleton, paint, check
rigging.export = lambda path, made, r: export(path, made + MORE, r)
if __name__ == "__main__":
    out = sys.argv[sys.argv.index("--") + 1]; os.makedirs(out + "/game", exist_ok=True); rig.main(out)
