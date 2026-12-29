"""The Skinwalker's skeleton, hair, and the pieces the game needs.
  rig.py OUT : OUT/rigged.blend (whole parts, for posing) and OUT/Double.glb (textures inside)"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, body, spec, onto
from body import SHOULDER, ELBOW, WRIST, PALM, HIP, KNEE, ANKLE, BALL, FINGERS
from sculpt import V, noise, Along
from rigging import S, add, chain, fingers, dress, both_sides, armature, bind, flip_side, cut, check, export, scatter, unit
from render import paint, material

TOES = V(.76, -.36, .05)
ROOT, to = (0, .18, spec.TALL), onto.to


def skeleton():
    """name -> (parent, place)."""
    J = {
        "LowerTorso": (None, ROOT), "UpperTorso": ("LowerTorso", tuple(onto.WAISTJ)), "Head": ("UpperTorso", tuple(onto.NECKJ)),
        "LeftUpperLeg": ("LowerTorso", tuple(to.HIP)), "LeftLowerLeg": ("LeftUpperLeg", tuple(to.KNEE)), "LeftFoot": ("LeftLowerLeg", tuple(to.ANKLE)), "LeftToeBase": ("LeftFoot", tuple(to.BALL)),
        "LeftUpperArm": ("UpperTorso", tuple(to.SHOULDER)), "LeftLowerArm": ("LeftUpperArm", tuple(to.ELBOW)), "LeftHand": ("LeftLowerArm", tuple(to.WRIST)),
        "Jaw": ("Head", onto.one("Head", body.JAW)), "ManeBack": ("UpperTorso", onto.one("UpperTorso", (0, .62, 6.05))), "LeftMane": ("UpperTorso", onto.one("UpperTorso", (.55, .10, 6.30))),
        "HeadMane": ("Head", onto.one("Head", (0, -1.86, 7.20))),
    }
    for n, (p, r) in FINGERS.items():
        for i in range(3):
            J["LeftHand%s%d" % (n, i + 1)] = ("LeftHand" if i == 0 else "LeftHand%s%d" % (n, i), onto.one("LeftHand", p[i]))
    return both_sides(J)


def neck(P):
    """How much of a place goes with the head: from the root of the neck to the skull."""
    return S(-.35, -1.45, P[:, 1]) * S(5.55, 5.95, P[:, 2])


NEAR = Along([[SHOULDER, (1.10, .04, 5.1), ELBOW, (1.41, -.10, 2.95), WRIST, PALM]] + [[np.array(q) for q in p] for p, _ in FINGERS.values()] + [[HIP, (.52, .16, 3.0), KNEE, (.64, .34, 1.7), ANKLE, (.66, .40, .55), BALL, TOES]])


def is_arm(P):
    """Below the armpit the arm hangs free of everything, so it is simply the nearer limb."""
    x, z = np.abs(P[:, 0]), P[:, 2]
    i = NEAR.at(x, P[:, 1], z)[4]
    return np.where(z > 4.0, x > .80, i < len(FINGERS) + 1)


ARM = ([SHOULDER, ELBOW, WRIST, PALM], ["LeftUpperArm", "LeftLowerArm", "LeftHand"], [.20, .11])
LEG = ([HIP, KNEE, ANKLE, BALL, TOES], ["LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToeBase"], [.22, .12, .08])


def trunk(P):
    w, h, low = {}, neck(P), 1 - S(4.25, 5.00, P[:, 2])
    add(w, "Head", h)
    add(w, "UpperTorso", (1 - low) * (1 - h))
    add(w, "LowerTorso", low * (1 - h))
    return w


def half(P):
    """The left half of the body, one skin."""
    x, y, z = P.T
    d = V(.62, 0, -.42) / np.linalg.norm(V(.62, 0, -.42))
    out = S(-.26, .34, (P - SHOULDER) @ d + .02) * S(.52, .92, x) * S(5.2, 5.6, z)
    free = is_arm(P) & (z < 5.55)
    out = np.where(free, 1, np.where(z < 5.2, 0, out))
    leg = S(4.05, 3.36, z + .30 * np.clip(.5 - y, 0, 1) - .25 * (x - .25)) * S(.0, .20, x)
    leg = np.where(z < 3.15, 1, leg) * (1 - out)
    r = {}
    for n, v in trunk(P).items():
        add(r, n, v * (1 - out) * (1 - leg))
    for n, v in fingers(P, chain(P, *ARM), "LeftHand", {n: p for n, (p, q) in FINGERS.items()}, (.095, .15)).items():
        add(r, n, v * out)
    for n, v in chain(P, *LEG).items():
        add(r, n, v * leg)
    return r


def face_weights(P):
    """The jaw takes everything under the lips with it. Behind the corners of the mouth the skin stretches."""
    a, b, c = body._local(*P.T)
    q = body.around(a, b)
    soft = .004 + .15 * S(.95, 1.45, q)
    j = S(-1, 1, (body.lipline(q, a) - c) / soft) * S(.20, .0, b) * np.where(b > -.05, S(-.74, -.50, c), 1)
    return {"Jaw": j, "Head": 1 - j}


# ---------------------------------------------------------------- hair: long and lank. It lies on what is below it and then hangs
def scalp(P, n):
    a, b, c = body._local(*P.T)
    e = body.edge(a, c)
    side = S(.20, .28, np.abs(a - .05))
    brow = (b < .05) & (c > 0) & (e < 1.10)                           # it starts behind the edge of the face, and nearly nothing falls over the eyes
    return ((e > .99) | (b > .08)) * S(-.30, -.06, c + .30 * S(.05, .3, b)) * np.where(brow, .35 + .5 * side, 1.0)


def scalp_flow(P, n):
    a, b, c = body._local(*P.T)
    s = np.where(a > .05, 1., -1.)                                    # parted a little to one side
    return np.stack([s * (.75 + .4 * S(.0, .2, -b)), -.55 * S(.10, -.10, b) + .45 * S(.05, .35, b), -.35 + 0 * a], 1)


def ridge(P, n):
    x, y, z = P.T
    a = np.abs(x)
    wide = np.interp(z, [3.5, 4.0, 4.6, 5.2, 5.9, 6.3, 6.6], [.30, .24, .18, .26, .56, .82, .82])
    back = S(-.10, .30, n[:, 1] + .9 * np.clip(n[:, 2], 0, 1))
    return S(wide + .06, wide - .10, a) * back * (y > np.interp(z, [3.6, 4.6, 5.4, 6.0], [.45, .62, .45, -1.8])) * (y > -1.80) * (z > 3.55)


def ridge_flow(P, n):
    x, y, z = P.T
    neck_ = S(-.2, -.7, y)
    return np.stack([.9 * np.sign(x) * S(0, .25, np.abs(x)) * (.25 + .75 * neck_), .45 - .35 * neck_, -np.ones_like(x)], 1)


def sleeve(P, n):
    x, y, z = P.T
    return is_arm(P) * (S(2.1, 2.6, z) * S(5.0, 4.0, z) * S(.05, .55, n[:, 1]))


def stocking(P, n):
    x, y, z = P.T
    return ~is_arm(P) * (S(1.20, 1.55, z) * S(2.45, 2.15, z) * S(-.25, .45, n[:, 1] + .35 * n[:, 0]) + .9 * S(2.9, 3.3, z) * S(4.05, 3.7, z) * S(.15, .6, n[:, 1] + .45 * n[:, 0]))


def loins(P, n):
    """What hangs in front of the hips."""
    x, y, z = P.T
    return S(.40, .28, np.abs(x)) * S(3.44, 3.58, z) * S(4.06, 3.92, z) * S(.10, -.25, n[:, 1])


def wool(P, n):
    return np.max([loins(P, n), ridge(P, n), sleeve(P, n), stocking(P, n)], 0)


def drape(name, seed, P, N, D, length, width, g, tree, steps, lift, fall, mat, sink=.035, clear=.020, twist=16, tiles=8):
    """Cards that are combed along D, pulled down by their weight and kept outside the body (tree). Gives the mesh, the root of each corner and how far along it is."""
    n, sub = len(P), 4
    lift, fall, bad = np.broadcast_to(lift, (n,)), np.broadcast_to(fall, (n,)), np.zeros(n, bool)
    T = unit(D - N * (D * N).sum(1, keepdims=True))
    d = unit(T * np.cos(lift * np.pi / 2)[:, None] + N * np.sin(lift * np.pi / 2)[:, None])
    p, out, face = P - N * sink, [P - N * sink], [N.copy()]
    nn, wob = N.copy(), g.normal(0, .10, (n, 3)) * (1, 1, 0)
    gap = clear + g.uniform(0, .045, n)
    for i in range(steps * sub):
        d = unit(d + np.array([0, 0, -1.]) * (fall / sub)[:, None] + wob / sub)
        p = p + d * (length / steps / sub)[:, None]
        for k in range(n):
            at, nor, _, far = tree.find_nearest(p[k].tolist(), .5)
            if at is None:
                continue
            v = p[k] - np.array(at)
            s = v @ np.array(nor)
            nn[k] = unit(nn[k] * .6 + np.array(nor) * .4 * max(0, 1 - far / .5))
            if s < gap[k]:
                p[k] = np.array(at) + np.array(nor) * gap[k]
                t = d[k] - np.array(nor) * min(0, d[k] @ np.array(nor))              # slides along what it lies on
                d[k] = t / (np.linalg.norm(t) + 1e-6)
        a, b, c = body._local(*onto.back(p).T)
        bad |= (np.abs(a - .02) < np.where(c < -.34, .215, .175)) & (b < -.10) & (c < .19) & (c > -.75)                                        # nothing across the eyes and the mouth
        if (i + 1) % sub == 0:
            out.append(p.copy()), face.append(unit(nn))
    Q, F_ = np.stack(out, 1)[~bad], np.stack(face, 1)[~bad]
    for i in range(5):                                                    # the comb: no strand has a corner in it
        Q[:, 1:-1] = .25 * Q[:, :-2] + .5 * Q[:, 1:-1] + .25 * Q[:, 2:]
    for k, j in np.ndindex(len(Q), steps):                                   # and it lies on him again after that, not in him
        at, nor, _, far = tree.find_nearest(Q[k, j + 1].tolist(), .4)
        if at is not None:
            Q[k, j + 1] += np.array(nor) * max(0, gap[~bad][k] - (Q[k, j + 1] - np.array(at)) @ np.array(nor))
    a, b, c = [v.reshape(Q.shape[:2]) for v in body._local(*onto.back(Q.reshape(-1, 3)).T)]
    keep = ~((np.abs(a) < .27) & (b < .02) & (c < -.36) & (c > -.85)).any(1)                    # nor across the chin
    Q, F_, bad[np.flatnonzero(~bad)[~keep]] = Q[keep], F_[keep], True
    P, length, width, n = seed[~bad], length[~bad], width[~bad], int((~bad).sum())
    along = unit((np.roll(Q, -1, 1) - Q)[:, :-1].reshape(-1, 3)).reshape(n, steps, 3)
    along = np.concatenate([along, along[:, -1:]], 1)
    side = np.cross(along, F_)
    side = unit(side.reshape(-1, 3)).reshape(side.shape)
    a = np.radians(g.uniform(-twist, twist, n))[:, None, None]
    side = side * np.cos(a) + np.cross(along, side) * np.sin(a)
    tile, mirror = g.integers(0, tiles, n), g.random(n) < .5
    u0, u1 = (tile + .02) / tiles, (tile + .98) / tiles
    u0, u1 = np.where(mirror, u1, u0), np.where(mirror, u0, u1)
    ts = np.linspace(0, 1, steps + 1)
    Vv, UV, Nn = [], [], []
    for i, t in enumerate(ts):
        for s, u in ((-1, u0), (1, u1)):
            Vv.append(Q[:, i] + side[:, i] * (width * (.42 + .10 * t) * s)[:, None])
            UV.append(np.stack([u, np.full(n, .995 - .99 * t)], 1))
            Nn.append(unit(F_[:, i] + side[:, i] * s * .35 + np.array([0, 0, .15])))
    Vv, UV, Nn = [np.stack(v, 1).reshape(-1, v[0].shape[1]) for v in (Vv, UV, Nn)]
    k = 2 * (steps + 1)
    b = (np.arange(n)[:, None] * k + np.arange(steps)[None] * 2).ravel()
    me = bpy.data.meshes.new(name)
    me.from_pydata(Vv.tolist(), [], np.stack([b, b + 1, b + 3, b + 2], 1).tolist())
    lay, vi = me.uv_layers.new(name="UVMap").data, np.empty(len(me.loops), np.int32)
    me.loops.foreach_get("vertex_index", vi)
    lay.foreach_set("uv", UV[vi].astype(np.float32).ravel())
    me.shade_smooth()
    me.normals_split_custom_set_from_vertices(Nn.tolist())
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    me.materials.append(mat)
    return ob, np.repeat(P, k, 0), np.tile(np.repeat(ts, 2), n)


def tree_of(obs):
    from mathutils.bvhtree import BVHTree
    V_, F_, k = [], [], 0
    for o in obs:
        p = kit.coords(o)
        V_ += p.tolist()
        F_ += [[k + i for i in f.vertices] for f in o.data.polygons]
        k += len(p)
    return BVHTree.FromPolygons(V_, F_)


def grow(O, tree, g, mat):
    made = {}

    def coat(name, obs, dens, flow, layers, steps, size=lambda P: 1):
        got = []
        for gap, ln, wd, lift, fall in layers:
            P, N = scatter(obs, dens, gap, g)
            m, D = len(P), flow(P, N)
            side = np.stack([np.where((P[:, 0] < 0) & (name == "Mane"), -1., 1.), np.ones(m), np.ones(m)], 1)       # only the left half knows its weights
            Pn, Nn, Dn = [q * side for q in onto.put(P * side, {"Head": np.ones(m)} if name == "Scalp" else half(P * side), N * side, D * side)]
            if name.startswith("Left"):
                Dn = D                                                  # combed down, wherever the arm points
            got.append(drape(name + "A", P, Pn, Nn, Dn, g.uniform(*ln, m) * size(P) * onto.BIG, g.uniform(*wd, m) * onto.BIG, g, tree, steps, g.uniform(*lift, m), fall, mat))
        o = kit.join(name, [q[0] for q in got])
        made[name] = o, np.concatenate([q[1] for q in got]), np.concatenate([q[2] for q in got])
        print(name, kit.tris(o), flush=True)
    down = lambda P, N: np.stack([0 * P[:, 0], np.full(len(P), .10), -np.ones(len(P))], 1)
    front = lambda P: 1 - .30 * S(.05, -.12, body._local(*P.T)[1])
    left = lambda f: (lambda P, N: f(P, N) * (P[:, 0] > 0))
    coat("Scalp", [O["Head"]], scalp, scalp_flow, ((.072, (.60, 1.10), (.20, .28), (.00, .04), .9), (.082, (1.10, 1.70), (.20, .30), (.02, .08), 1.0), (.098, (1.50, 2.30), (.15, .24), (.04, .16), 1.1)), 5, front)
    coat("Mane", [O["Body"]], lambda P, N: np.maximum(ridge(P, N), loins(P, N)), lambda P, N: np.where(loins(P, N)[:, None] > .05, down(P, N), ridge_flow(P, N)), ((.118, (.80, 1.30), (.24, .36), (.03, .14), .70), (.135, (1.30, 2.10), (.18, .28), (.08, .26), .80)), 4,
         lambda P: np.interp(P[:, 2], [3.6, 4.4, 5.4, 6.2], [.42, .50, .85, 1]) * np.interp(-P[:, 1], [.3, 1.6], [1, .80]))
    coat("LeftArmHair", [O["Left"]], left(sleeve), down, ((.110, (.40, .70), (.13, .20), (.02, .12), .5), (.150, (.60, 1.05), (.10, .16), (.08, .24), .6)), 3)
    coat("LeftLegHair", [O["Left"]], left(stocking), down, ((.110, (.40, .70), (.15, .23), (.02, .12), .5), (.150, (.55, .95), (.12, .18), (.08, .22), .6)), 3, lambda P: np.interp(P[:, 2], [1.2, 1.8, 2.4, 3.4], [.45, .75, 1, .8]))
    return made


def hair_weights(name, root, along):
    if name in ("LeftArmHair", "LeftLegHair"):
        return half(root)
    if name == "Scalp":
        w = {}
        add(w, "HeadMane", along * .85)
        add(w, "Head", 1 - along * .85)
        return w
    w, x = trunk(root), root[:, 0]
    sway = along * .85
    l, r = S(.05, .55, x), S(.05, .55, -x)
    u = w["UpperTorso"] * sway
    w["UpperTorso"] = w["UpperTorso"] * (1 - sway)
    for n, v in (("LeftMane", l), ("RightMane", r), ("ManeBack", 1 - l - r)):
        add(w, n, u * v)
    return w


def mend(o, bake):
    """Where the unwrapping folded over, two places of the skin share one spot in the picture and one of them wears the other's colour: such a triangle borrows the picture of a neighbour."""
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.to_mesh(o.data)
    bm.free()
    P, me, n = kit.coords(o), o.data, bake.shape[0]
    uv = me.uv_layers.active.data
    U = np.array([d.uv[:] for d in uv])
    F = [(list(f.loop_indices), list(f.vertices)) for f in me.polygons]
    ok, edges = [], {}
    for i, (l, v) in enumerate(F):
        far = 0
        for w in ((1, 1, 1), (4, 1, 1), (1, 4, 1), (1, 1, 4)):
            w = np.array(w, float)[:, None] / sum(w)
            u = (U[l] * w).sum(0)
            q = bake[min(n - 1, int((1 - u[1]) * n)), min(n - 1, int(u[0] * n))]
            far = max(far, np.linalg.norm(q[:3] - (P[v] * w).sum(0)) if q[3] > 0 else 0)
        ok.append(far < .07)
        for k in range(3):
            edges.setdefault(frozenset((v[k], v[k - 1])), []).append(i)
    left = [i for i, g in enumerate(ok) if not g]
    print(o.name, "folded triangles", len(left), end=" ")
    for _ in range(8):
        for i in list(left):
            l, v = F[i]
            for k in range(3):
                e = frozenset((v[k], v[k - 1]))
                j = next((j for j in edges[e] if j != i and ok[j]), None)
                if j is not None:
                    at = {b: U[a] for a, b in zip(*F[j])}
                    rest = next(at[b] for b in at if b not in e)
                    for a, b in zip(l, v):
                        U[a] = at.get(b, rest)
                        uv[a].uv = U[a]
                    ok[i] = True
                    left.remove(i)
                    break
    print("still", len(left))


def main(out):
    bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
    paint(out, spec.SHEETS)
    O = {n: bpy.data.objects[n] for n in spec.PARTS}
    for o in O.values():
        o.data.uv_layers.active.name = "UVMap"
    for sheet, names in spec.SHEETS.items():
        for n in names:
            if n in ("Head", "Body"):
                mend(O[n], np.load(out + "/bake_%s_POSITION.npy" % sheet))
    left = O["Left"] = O["Body"]
    dress(left, half(kit.coords(left)))
    r = kit.mirror(left, "Right")
    for g in r.vertex_groups:
        if g.name.startswith("Left"):
            g.name = "Right" + g.name[4:]
    whole = O["Body"] = kit.join("Body", [kit.copy(left, "tmp"), r])
    kit.only(whole)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=.0014)
    bpy.ops.object.mode_set(mode="OBJECT")
    whole.data.shade_smooth()
    # everything so far lies where it was sculpted. Now onto the bones: the meshes first, because the hair falls over them
    P = {n: kit.coords(o).copy() for n, o in O.items()}
    side = np.where(P["Body"][:, 0] < 0, -1., 1.)[:, None] * (1, 0, 0) + np.array([0, 1, 1])
    new = {"Body": onto.put(P["Body"] * side, half(P["Body"] * side)) * side}
    for n in ("Head", "Eyes", "Teeth"):
        new[n] = onto.put(P[n], {"Head": np.ones(len(P[n]))})
    jaw, bite = face_weights(P["Head"]), halves(O["Teeth"], *body._local(*P["Teeth"].T))
    before = {n: kit.copy(O[n], n + "Was") for n in ("Head", "Body", "Left")}
    for n, p in new.items():
        kit.set_coords(O[n], p)
        print(n, "low %.2f high %.2f" % (p[:, 2].min(), p[:, 2].max()))
    coats = grow(before, tree_of([O["Head"], O["Body"]]), np.random.default_rng(8), material(out, "Fur", True))
    for o in list(before.values()) + [O.pop("Left")]:
        bpy.data.objects.remove(o)
    O["Body"].name = "Body"
    dress(O["Head"], jaw)
    dress(O["Eyes"], {"Head": np.ones(len(O["Eyes"].data.vertices))})
    dress(O["Teeth"], bite)
    for name, (o, root, along) in coats.items():
        dress(o, hair_weights(name, root, along))
        O[name] = o
    for n in ("LeftArmHair", "LeftLegHair"):
        O[n.replace("Left", "Right")] = flip_side(O[n], n.replace("Left", "Right"))
    rig = armature(skeleton())
    for o in O.values():
        bind(o, rig)
    print("triangles", {n: kit.tris(o) for n, o in O.items()}, sum(kit.tris(o) for o in O.values()))
    check(O)
    bpy.ops.wm.save_as_mainfile(filepath=out + "/rigged.blend")
    pieces(out, O, rig)


def halves(o, a, b, c):
    """Upper teeth hang on the head, lower ones and the tongue on the jaw: whole pieces of the mesh, by where their middle lies. A tooth reaches over the line."""
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bm.verts.ensure_lookup_table()
    j, seen = np.zeros(len(a)), set()
    line = body.lipline(body.around(a, b), a)
    for v in bm.verts:
        if v.index in seen:
            continue
        pile, stack = [], [v]
        seen.add(v.index)
        while stack:
            u = stack.pop()
            pile.append(u.index)
            for e in u.link_edges:
                w = e.other_vert(u)
                if w.index not in seen:
                    seen.add(w.index)
                    stack.append(w)
        d = (c - line)[pile]
        j[pile] = float(d[np.abs(d).argmax()] < 0)                      # the gum lies farthest from the lips
    bm.free()
    return {"Jaw": j, "Head": 1 - j}


def lit(o, P, N):
    """The light of the whole body on a piece of it, or every cut shows as a line."""
    from mathutils.kdtree import KDTree
    k = KDTree(len(P))
    for i, p in enumerate(P):
        k.insert(p, i)
    k.balance()
    o.data.normals_split_custom_set_from_vertices([tuple(N[k.find(p)[1]]) for p in kit.coords(o)])


def pieces(out, O, rig):
    """The fifteen pieces the game moves (CinemaBuilders/Body), the eyes and the hair."""
    from mathutils.kdtree import KDTree
    B, made = O["Body"], []
    P, N = kit.coords(B), kit.normals(B)
    names = ["LowerTorso", "UpperTorso", "Head"] + [s + n for s in ("Left", "Right") for n in ("UpperArm", "LowerArm", "Hand", "UpperLeg", "LowerLeg", "Foot")]
    top = {}
    for g in B.vertex_groups:                                           # fingers belong to the hand, toes to the foot
        n = g.name
        top[g.index] = next((q for q in ("LeftHand", "RightHand") if n.startswith(q)), n.replace("ToeBase", "Foot"))
    own = np.zeros((len(P), len(names)), np.float32)
    for v in B.data.vertices:
        for q in v.groups:
            own[v.index, names.index(top[q.group])] += q.weight
    who = np.array([own[list(f.vertices)].sum(0).argmax() for f in B.data.polygons])
    who[who == 2] = 1                                                   # the neck stays with the chest
    k = KDTree(len(who))
    for i, f in enumerate(B.data.polygons):
        k.insert(f.center, i)
    k.balance()
    for i, n in enumerate(names):
        if n == "Head":
            continue
        c = cut(B, n, lambda Q, i=i: np.array([who[k.find(q)[1]] == i for q in Q]))
        lit(c, P, N)
        made.append(c)
    made.append(kit.join("Head", [O["Head"], O["Teeth"]]))
    made += [O[n] for n in ("Eyes", "Mane", "Scalp", "LeftArmHair", "RightArmHair", "LeftLegHair", "RightLegHair")]
    export(out + "/%s.glb" % spec.NAME, made, rig)


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
