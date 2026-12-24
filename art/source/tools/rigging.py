"""Skeleton, skin weights, fur and export, shared by every creature made after El Silbón.
Joint names are Roblox's standard fifteen, so the game's own movement code drives them; extra bones hang under those.
Blender (x, y, z) arrives in Roblox as (-x, z, y)."""
import os
import numpy as np
import bpy
import kit
from mathutils import Vector


def S(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def add(w, name, v):
    w[name] = w.get(name, 0) + v


def unit(v):
    v = np.asarray(v, float)
    return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-9)


def chain(P, joints, bones, soft):
    """Shares points between the bones of a bent limb. joints = where it starts, every bend, and where it ends; bones = one for each stretch;
    soft = how far the blend reaches at each bend. The cut runs through the middle of each bend, so zigzag legs work too."""
    J = [np.asarray(j, float) for j in joints]
    out, left = {}, np.ones(len(P))
    for i, b in enumerate(bones):
        if i == len(bones) - 1:
            add(out, b, left)
            break
        n = unit(unit(J[i + 1] - J[i]) + unit(J[i + 2] - J[i + 1]))
        k = S(-soft[i], soft[i], (P - J[i + 1]) @ n)
        add(out, b, left * (1 - k))
        left = left * k
    return out


def fingers(P, w, hand, F, near=(.10, .17)):
    """Gives the fingers their share of the hand. F = finger -> four points: knuckle, two joints, tip."""
    names = list(F)
    best, who, at = np.full(len(P), 9.0), np.full(len(P), -1), np.zeros(len(P))
    for i, n in enumerate(names):
        pts = [np.asarray(q, float) for q in F[n]]
        for j in range(len(pts) - 1):
            a, b = pts[j], pts[j + 1]
            h = np.clip((P - a) @ (b - a) / ((b - a) @ (b - a)), 0 if j else -.6, 1)
            d = np.linalg.norm(P - a - np.outer(h, b - a), axis=1)
            m = d < best
            best[m], who[m], at[m] = d[m], i, j + h[m]
    whole = w[hand].copy()
    close = 1 - S(near[0], near[1], best)
    for i, n in enumerate(names):
        on = S(-.25, .16, at) * close * (who == i) * whole
        b2, b3 = S(.84, 1.16, at), S(1.86, 2.14, at)
        add(w, "%s%s1" % (hand, n), on * (1 - b2))
        add(w, "%s%s2" % (hand, n), on * b2 * (1 - b3))
        add(w, "%s%s3" % (hand, n), on * b2 * b3)
        w[hand] = w[hand] - on
    return w


def dress(o, w):
    """Writes the weights: at most four bones a point, adding up to one."""
    names = list(w)
    A = np.stack([np.broadcast_to(w[n], (len(o.data.vertices),)) for n in names], 1).astype(np.float64)
    A[A < .012] = 0
    if A.shape[1] > 4:
        cut_ = np.sort(A, 1)[:, -4][:, None]
        A[A < cut_] = 0
    A /= A.sum(1, keepdims=True)
    A = np.round(A, 3)
    for i, n in enumerate(names):
        k = np.nonzero(A[:, i] > 0)[0]
        if len(k):
            g = o.vertex_groups.get(n) or o.vertex_groups.new(name=n)
            for v in k:
                g.add([int(v)], float(A[v, i]), "REPLACE")


def both_sides(J):
    """The right side of a skeleton is the mirror of the left."""
    for n, (p, h) in list(J.items()):
        if n.startswith("Left"):
            J[n.replace("Left", "Right", 1)] = (p.replace("Left", "Right", 1), (-h[0], h[1], h[2]))
    return J


def armature(J):
    a = bpy.data.armatures.new("Rig")
    ob = bpy.data.objects.new("Rig", a)
    bpy.context.scene.collection.objects.link(ob)
    kit.only(ob)
    bpy.ops.object.mode_set(mode="EDIT")
    for n, (p, h) in J.items():
        b = a.edit_bones.new(n)
        b.head, b.tail = tuple(h), (h[0], h[1], h[2] + .2)                        # all point up, so every joint rests unturned
        b.use_deform = True
    for n, (p, h) in J.items():
        if p:
            a.edit_bones[n].parent = a.edit_bones[p]
    bpy.ops.object.mode_set(mode="OBJECT")
    return ob


def bind(o, rig):
    o.parent = rig
    m = o.modifiers.new("Rig", "ARMATURE")
    m.object = rig


def flip_side(o, name):
    c = kit.mirror(o, name)
    for g in c.vertex_groups:
        if g.name.startswith("Left"):
            g.name = "Right" + g.name[4:]
    return c


def cut(o, name, keep):
    c = kit.copy(o, name)
    kit.drop(c, keep)
    kit.only(c)
    return c


def check(parts):
    for n, o in parts.items():
        free = sum(1 for v in o.data.vertices if not v.groups)
        most = max(len(v.groups) for v in o.data.vertices)
        if free or most > 4:
            print("WEIGHTS WRONG", n, "without a bone:", free, "most bones:", most)


def export(path, made, rig):
    for o in made:
        used = {q.group for v in o.data.vertices for q in v.groups if q.weight > 0}
        for g in list(o.vertex_groups):                                    # only the bones a piece uses
            if g.index not in used:
                g.name = "zz_" + g.name
        for g in [g for g in o.vertex_groups if g.name.startswith("zz_")]:
            o.vertex_groups.remove(g)
    bpy.ops.object.select_all(action="DESELECT")
    for o in made + [rig]:
        o.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_yup=True, export_skins=True, export_all_influences=False,
                              export_animations=False, export_tangents=False, export_image_format="AUTO", export_apply=False)
    print("pieces", {o.name: kit.tris(o) for o in made}, "=", sum(kit.tris(o) for o in made))
    print("file %.1f MB" % (os.path.getsize(path) / 1e6))


# ---------------------------------------------------------------- spikes: hair, threads, icicles
def strand(P, F, at, to, width, bend, steps):
    """A three-sided spike with a bend in it."""
    at, to, bend = np.array(at, float), np.array(to, float), np.array(bend, float)
    d = to - at
    u = np.cross(d, (.31, .77, .55))
    u /= np.linalg.norm(u) + 1e-9
    v = np.cross(d, u)
    v /= np.linalg.norm(v) + 1e-9
    k = len(P)
    for i in range(steps):
        t = i / steps
        c = at + d * t + bend * np.sin(np.pi * t)
        w = width * (1 - t) ** .7
        for q in range(3):
            a = q * 2 * np.pi / 3
            P.append(c + (u * np.cos(a) + v * np.sin(a)) * w)
    P.append(to)
    for i in range(steps - 1):
        for q in range(3):
            a, b = k + i * 3 + q, k + i * 3 + (q + 1) % 3
            F.append((a, b, b + 3))
            F.append((a, b + 3, a + 3))
    e = k + (steps - 1) * 3
    for q in range(3):
        F.append((e + q, e + (q + 1) % 3, k + steps * 3))


def tufts(name, spots, uvs, size=6 / 2048):
    """One mesh of spikes. spots = [(at, to, width, bend, steps)], uvs = where each takes its colour."""
    P, F, U = [], [], []
    for s, uv in zip(spots, uvs):
        n = len(F)
        strand(P, F, *s)
        U += [uv] * (len(F) - n)
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(p) for p in P], [], F)
    lay = me.uv_layers.new(name="UVMap").data
    for f, uv in zip(me.polygons, U):
        for i, l in enumerate(f.loop_indices):
            lay[l].uv = (uv[0] + (i == 1) * size, uv[1] + (i == 2) * size)
    me.shade_smooth()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    v = sum((me.vertices[f.vertices[0]].co.cross(me.vertices[f.vertices[1]].co)).dot(me.vertices[f.vertices[2]].co) for f in me.polygons)
    if v < 0:
        me.flip_normals()
    return ob


# ---------------------------------------------------------------- fur: cards with a drawn tuft on each
def scatter(obs, dens, gap, g, tries=60000):
    """Points spread evenly over the skin where dens(points, normals) says so (0-1), at least `gap` apart: places and normals."""
    A, B, C, N = [], [], [], []
    for o in obs:
        P, Q = kit.coords(o), kit.normals(o)
        o.data.calc_loop_triangles()
        T = np.array([t.vertices[:] for t in o.data.loop_triangles])
        A.append(P[T[:, 0]]), B.append(P[T[:, 1]]), C.append(P[T[:, 2]]), N.append(Q[T])
    A, B, C, N = [np.concatenate(v) for v in (A, B, C, N)]
    area = np.linalg.norm(np.cross(B - A, C - A), axis=1)
    k = g.choice(len(area), tries, p=area / area.sum())
    u, v = g.random((2, tries))
    m = u + v > 1
    u[m], v[m] = 1 - u[m], 1 - v[m]
    P = A[k] + (B - A)[k] * u[:, None] + (C - A)[k] * v[:, None]
    n = unit(N[k, 0] * (1 - u - v)[:, None] + N[k, 1] * u[:, None] + N[k, 2] * v[:, None])
    d = dens(P, n)
    keep = g.random(tries) < d
    P, n, d = P[keep], n[keep], d[keep]
    cell, out = {}, []
    for i, p in enumerate(P):
        r = gap / np.sqrt(max(d[i], .08))
        c = tuple(np.floor(p / gap).astype(int))
        ok = True
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                for dz in (-1, 0, 1):
                    for j in cell.get((c[0] + dx, c[1] + dy, c[2] + dz), ()):
                        if ((P[j] - p) ** 2).sum() < min(r, gap * 1.6) ** 2:
                            ok = False
        if ok:
            cell.setdefault(c, []).append(i)
            out.append(i)
    return P[out], n[out]


def cards(name, P, N, D, length, width, tile, g, lift=.4, fall=.45, sink=.04, tiles=8, steps=2, twist=30, mat=None):
    """One mesh of fur cards. D = which way the fur lies; length, width, lift (0 flat, 1 straight out) for each card; tile = which drawn tuft.
    Each card bends towards the ground on its way. Light falls on it as on the skin below."""
    n = len(P)
    L = lambda v: np.broadcast_to(np.asarray(v, float), (n,)).copy()
    length, width, lift, fall = L(length), L(width), L(lift), L(fall)
    T = unit(D - N * (D * N).sum(1, keepdims=True))
    d = unit(T * np.cos(lift * np.pi / 2)[:, None] + N * np.sin(lift * np.pi / 2)[:, None])
    side = unit(np.cross(d, N))
    a = np.radians(g.uniform(-twist, twist, n))[:, None]
    side = side * np.cos(a) + np.cross(d, side) * np.sin(a)
    p = P - N * sink - d * .03
    V, UV, Nn = [], [], []
    down = np.array([0, 0, -1.])
    mirror = g.random(n) < .5
    u0, u1 = (tile + .02) / tiles, (tile + .98) / tiles
    u0, u1 = np.where(mirror, u1, u0), np.where(mirror, u0, u1)
    for i in range(steps + 1):
        t = i / steps
        w = width * (.42 + .10 * t)
        for s, u in ((-1, u0), (1, u1)):
            V.append(p + side * (w * s)[:, None])
            UV.append(np.stack([u, np.full(n, .995 - .99 * t)], 1))
            Nn.append(unit(N * (1 - .35 * t) + d * .55 * t + np.array([0, 0, .25])))
        d = unit(d + down * (fall * 1.0 / steps * 2)[:, None])
        p = p + d * (length / steps)[:, None]
    V, UV, Nn = [np.stack(v, 1).reshape(-1, v[0].shape[1]) for v in (V, UV, Nn)]
    F = []
    k = 2 * (steps + 1)
    for i in range(steps):
        b = np.arange(n) * k + i * 2
        F.append(np.stack([b, b + 1, b + 3, b + 2], 1))
    F = np.stack(F, 1).reshape(-1, 4)
    me = bpy.data.meshes.new(name)
    me.from_pydata(V.tolist(), [], F.tolist())
    lay = me.uv_layers.new(name="UVMap").data
    vi = np.empty(len(me.loops), np.int32)
    me.loops.foreach_get("vertex_index", vi)
    lay.foreach_set("uv", UV[vi].astype(np.float32).ravel())
    me.shade_smooth()
    me.normals_split_custom_set_from_vertices(Nn.tolist())
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    if mat:
        me.materials.append(mat)
    root = np.repeat(P, k, 0)                                       # where each corner's card grows, and how far along the card it is
    along = np.tile(np.repeat(np.linspace(0, 1, steps + 1), 2), n)
    return ob, root, along
