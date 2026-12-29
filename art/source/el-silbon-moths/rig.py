"""Moth-eaten on El Silbón's own bones. rig.py OUT : OUT/rigged.blend and OUT/ElSilbonMoths.glb. Besides his own pieces: Moth, and its four wings (LeftFore,
LeftHind, RightFore, RightHind), without bones: Client/Living beats them round body.HINGE; HatMoths and CoatMoths, small ones that have settled; Cocoons, in his hat.
Afterwards el-silbon/sack.py OUT makes his sack, as for the free one."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "el-silbon")]
import spec, body, kit, bpy
from sculpt import V, rot
from look import load, shines, plain
from mathutils import Vector
shines(); import render; rig = load("el-silbon", "rig")


def mesh(name, P, F, U, mat):
    me = bpy.data.meshes.new(name); me.from_pydata(np.asarray(P, float).tolist(), [], [tuple(int(i) for i in f) for f in F]); lay = me.uv_layers.new(name="UVMap").data
    for l in me.loops: lay[l.index].uv = U[l.vertex_index]
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons)); me.materials.append(mat); o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o


def small(at, n, up, size, turn, open_):
    """a moth of its own, flat on what it sits on: a spindle and four wings, all from the sheet of the wings. x across, y out of the ground, z towards its head"""
    P, F, U = [], [], []
    for kind in ("Hind", "Fore"):
        for side in (1, -1):
            p, f, u = body.wing(kind, 4, 2); p = body.placed(p, kind, side, open_) - (0, -1.265, 9.74); k = len(P); P += p.tolist(); U += u.tolist(); F += [[k + i for i in q] for q in f]
    k = len(P); ring = [(0, .26, 0), (.055, .16, .05), (.085, .0, .07), (.055, -.22, .05), (0, -.42, 0)]
    for r, z, h in ring: P += [(-r, -.02, z), (0, -.02 - h * 1.3, z), (r, -.02, z)]; U += [(.03 + .02 * j, .74 + .03 * z) for j in range(3)]
    F += [(k + i * 3 + j, k + i * 3 + 3 + j, k + i * 3 + 4 + j, k + i * 3 + 1 + j) for i in range(4) for j in range(2)]
    n = n / np.linalg.norm(n); u = up - n * (up @ n); u /= np.linalg.norm(u); w = np.cross(u, n); a = np.radians(turn); u, w = u * np.cos(a) + w * np.sin(a), w * np.cos(a) - u * np.sin(a); Q = np.array(P) * size; return at + n * .012 + Q[:, :1] * w - Q[:, 1:2] * n + Q[:, 2:] * u, F, U


def settled(name, places, mats, g):
    """places: (part, how many, where: points and normals -> bool, sizes)"""
    P, F, U, W = [], [], [], []
    for part, many, ok, (a, b) in places:
        me = bpy.data.objects[part].data; C = np.array([f.center[:] for f in me.polygons]); N = np.array([f.normal[:] for f in me.polygons]); A = np.array([f.area for f in me.polygons]) * ok(C, N); taken = []
        while len(taken) < many and A.sum() > 0:
            i = g.choice(len(A), p=A / A.sum()); A = A * (np.linalg.norm(C - C[i], axis=1) > .42); taken.append(i); p, f, u = small(C[i], N[i], V(0, 0, 1) if abs(N[i][2]) < .8 else V(0, 1, 0), g.uniform(a, b), g.normal(0, 55), g.choice([0, 0, 0, .6])); k = len(P); P += p.tolist(); U += u; F += [[k + j for j in q] for q in f]
            W.append(({q: float(np.ravel(v)[0]) for q, v in rig.weights(part, C[i][None]).items()}, len(p)))                                   # it is stiff: all of it follows the spot it sits on
    o = mesh(name, P, F, U, mats["Wing"]); names = sorted({q for w, _ in W for q in w}); rig.dress(o, {q: np.concatenate([np.full(n, w.get(q, 0.)) for w, n in W]) for q in names}); return o


def cocoons(mats):
    src = bpy.data.objects["Cocoon"]; P0 = kit.coords(src) - body.COCOON; made = []
    for a, r, long, s in ((-34, 1.12, .34, .95), (-146, 1.10, .16, .75), (8, 1.05, .15, .70), (168, 1.00, .42, 1.0), (62, 1.02, .24, .85)):
        t = np.radians(a); hat = bpy.data.objects["Hat"]; top = V(r * np.cos(t), -.84 + r * np.sin(t), 0); C = kit.coords(hat); i = np.argmin(np.hypot(C[:, 0] - top[0], C[:, 1] - top[1]) + .2 * (C[:, 2] - C[:, 2].min())); top = C[i]; mid = top - V(0, 0, long + .2 * s)
        o = kit.copy(src, "c"); o.data.vertices.foreach_set("co", ((P0 * s) @ rot(0, 0, a) + mid).astype(np.float32).ravel()); uv = np.array([q.uv[:] for q in o.data.uv_layers.active.data]).mean(0); st = rig.tufts("s", [(top + V(0, 0, .03), mid + V(0, 0, .2 * s), .006, V(.01, 0, 0), 3)] + [(top + V(dx, .02, .02), mid + V(0, 0, .2 * s), .004, V(0, .01, 0), 2) for dx in (-.05, .05)], [tuple(src["thread"])] * 3, 3 / 1024); st.data.materials.append(mats["Moth"])
        w = {q: float(np.ravel(v)[0]) for q, v in rig.weights("Hat", top[None]).items()}
        o.data.uv_layers.active.name = "UVMap"
        for q in (o, st): rig.dress(q, {b: np.full(len(q.data.vertices), v) for b, v in w.items()})
        made += [o, st]
    o = kit.join("Cocoons", made); bpy.data.objects.remove(src); return o


def paint(out):
    global mats
    mats = {s: render.material(out, s, s in ("Cloth", "Wing")) for s in ("Skin", "Cloth", "Moth", "Wing")}
    with bpy.data.libraries.load(out + "/moth/low.blend") as (a, b): b.objects = ["Moth", "Cocoon"]
    for o in b.objects: bpy.context.scene.collection.objects.link(o)
    for s, names in {**spec.FREE, **spec.SHEETS}.items():
        for n in names: o = bpy.data.objects[n]; o.data.materials.clear(); o.data.materials.append(mats[s])
    src = bpy.data.objects["Cocoon"]; co = kit.coords(src); f = max(src.data.polygons, key=lambda f: f.center[2] * 5 + f.area); src["thread"] = list(np.mean([src.data.uv_layers.active.data[l].uv[:] for l in f.loop_indices], 0))


def game(out, parts, r):
    g = np.random.default_rng(7); more = [settled("HatMoths", [("Hat", 9, lambda C, N: (N[:, 2] > .25) * (C[:, 2] > 10.0) * (C[:, 1] < .3) * (1 + 2. * (C[:, 1] < -.9)), (.22, .38))], mats, g),
        settled("CoatMoths", [("Shirt", 11, lambda C, N: (C[:, 2] > 6.5) * ((C[:, 0] > -.25) | (C[:, 1] < -.1) & (C[:, 2] < 8.2)) * (np.abs(C[:, 0]) + (C[:, 2] > 8.7) * 0 > .12) * ((N[:, 1] * C[:, 1] > 0) | (np.abs(N[:, 0]) > .5) & (N[:, 0] * C[:, 0] > 0)), (.22, .36))], mats, g), cocoons(mats)]
    for o in more: rig.bind(o, r)
    m = plain(bpy.data.objects["Moth"]); m.data.uv_layers.active.name = "UVMap"; more.append(m)
    for s, n in ((1, "Left"), (-1, "Right")):
        for kind in ("Fore", "Hind"): P, F, U = body.wing(kind); more.append(mesh(n + kind, body.placed(P, kind, s), F if s > 0 else [f[::-1] for f in F], U, mats["Wing"]))
    for o in more: print(o.name, kit.tris(o), flush=True)
    for n in ("SackOpen", "SackInside"): bpy.data.objects[n].hide_render = True
    bpy.ops.wm.save_as_mainfile(filepath=out + "/rigged.blend"); keep(out, parts, r, more, "ElSilbonMoths")


rig.paint, keep, rig.game = paint, rig.game, game
if __name__ == "__main__":
    rig.main(sys.argv[sys.argv.index("--") + 1])
