"""El Silbón's skeleton, his loose strands, and the pieces the game needs.
Joint names are Roblox's standard fifteen, so the game's own movement code drives him. Extra bones hang under those.
  rig.py OUT        : OUT/rigged.blend (whole parts, for posing) and OUT/ElSilbon.glb (20 pieces, textures inside)
Blender (x, y, z) arrives in Roblox as (-x, z, y).
"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, skin
from sculpt import Field, V
from show import paint
from mathutils import Vector


def S(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def fingers():
    f = Field((0, 0, 0), (.1, .1, .1), .05)
    b = {}
    skin.hand(f, V(1.16, -0.18, 5.88), V(0.05, -0.10, -1), V(0.18, -1, 0.05), 1.0, b, "Left")
    return b


FIST = (-.58, -.62, 9.0)          # where his fist holds the neck of the sack: the whole sack hangs on this bone (Sack0), and swings with it
BAG = (-1.18, .98, 7.55)          # the middle of the sack. The four SackFat bones push its sides out: the more he has caught, the fuller
MOUTH = (-1.18, .98, 8.70)        # the open sack of the kill: the middle of its rim, facing up


def skeleton():
    """name -> (parent, head). Left side only for pairs; the right is its mirror."""
    J = {
        "LowerTorso": (None, (0, -.05, 6.05)), "UpperTorso": ("LowerTorso", (0, -.08, 6.65)), "Head": ("UpperTorso", (0, -.30, 9.20)),
        "LeftUpperLeg": ("LowerTorso", (.40, -.06, 5.75)), "LeftLowerLeg": ("LeftUpperLeg", (.56, .00, 3.35)), "LeftFoot": ("LeftLowerLeg", (.62, .26, .62)), "LeftToeBase": ("LeftFoot", (.68, -.58, .12)),
        "LeftUpperArm": ("UpperTorso", (.80, -.02, 8.80)), "LeftLowerArm": ("LeftUpperArm", (1.03, 0, 7.35)), "LeftHand": ("LeftLowerArm", (1.16, -.18, 5.88)),
        "Jaw": ("Head", (0, -.70, 9.93)), "LipTop": ("Head", (0, -1.09, 9.85)), "LipLow": ("Jaw", (0, -1.09, 9.79)),
        "Hat": ("Head", (0, -.80, 10.36)), "HatFront": ("Hat", (0, -1.44, 10.27)), "HatBack": ("Hat", (0, -.24, 10.27)), "HatLeft": ("Hat", (.60, -.84, 10.27)), "HatRight": ("Hat", (-.60, -.84, 10.27)),
        "HairBack": ("Head", (0, -.36, 10.15)), "HairLeft": ("Head", (.34, -.72, 10.15)), "HairRight": ("Head", (-.34, -.72, 10.15)),
        "Sack0": ("UpperTorso", FIST), "Sack1": ("Sack0", (-.72, .16, 9.36)), "Sack2": ("Sack1", (-1.02, .66, 8.45)), "Sack3": ("Sack2", (-1.16, .95, 7.45)), "SackTail": ("Sack0", (-.60, -.58, 9.12)),
        "SackFatLeft": ("Sack2", BAG), "SackFatRight": ("Sack2", BAG), "SackFatFront": ("Sack2", BAG), "SackFatBack": ("Sack2", BAG), "Open": ("UpperTorso", MOUTH),
        "ShirtFront": ("LowerTorso", (0, -.70, 6.75)), "ShirtBack": ("LowerTorso", (0, .48, 6.75)), "LeftHem": ("LeftLowerLeg", (.62, .12, 1.75)),
    }
    for n, p in fingers().items():
        if n == "LeftLittle":
            continue                                     # it moves with the ring finger
        for i in range(3 if n != "LeftThumb" else 3):
            q = p[i] if n != "LeftThumb" else p[min(i, 2)]
            J["LeftHand%s%d" % (n[4:], i + 1)] = ("LeftHand" if i == 0 else "LeftHand%s%d" % (n[4:], i), tuple(q))
    for n, (p, h) in list(J.items()):
        if n.startswith("Left"):
            J[n.replace("Left", "Right", 1)] = (p.replace("Left", "Right", 1), (-h[0], h[1], h[2]))
    return J


def add(w, name, v):
    w[name] = w.get(name, 0) + v


def split(z, stops):
    """Shares a point between bones stacked along z. stops = [(bone, top, blend)], from the top down."""
    out, left = {}, np.ones_like(z)
    for i, (b, low, soft) in enumerate(stops):
        k = S(low - soft, low + soft, z) if low is not None else np.ones_like(z)
        add(out, b, left * k)
        left = left * (1 - k)
    return out


def weights(name, P):
    x, y, z = P.T
    side = "Left"
    if name in ("Trousers",):
        w = {}
        torso = S(5.15, 6.20, z)
        l = S(-.13, .13, x)
        add(w, "LowerTorso", torso)
        for s, k in (("Left", l), ("Right", 1 - l)):
            leg = split(z, [(s + "UpperLeg", 3.35, .48), (s + "LowerLeg", 1.35, .55), (s + "Hem", None, 0)])
            for b, v in leg.items():
                add(w, b, v * k * (1 - torso))
        return w
    if name in ("Shirt", "Chest"):
        w = {}
        arm = S(.64, .98, np.abs(x)) * S(8.05, 8.65, z) * .92 if name == "Shirt" else 0 * x
        low = 1 - S(6.25, 7.45, z)
        flap = (1 - S(5.9, 6.85, z)) * .85 if name == "Shirt" else 0 * x
        fr = 1 - S(-.35, .15, y)
        add(w, "UpperTorso", (1 - arm) * (1 - low))
        add(w, "LowerTorso", (1 - arm) * low * (1 - flap))
        add(w, "ShirtFront", (1 - arm) * low * flap * fr)
        add(w, "ShirtBack", (1 - arm) * low * flap * (1 - fr))
        add(w, "LeftUpperArm", arm * (x > 0))
        add(w, "RightUpperArm", arm * (x <= 0))
        return w
    if name == "LeftSleeve":
        w = {}
        t = 1 - S(.66, .96, x + .10 * (8.8 - z))
        e = (1 - S(7.12, 7.62, z)) * .55
        add(w, "UpperTorso", t)
        add(w, "LeftUpperArm", (1 - t) * (1 - e))
        add(w, "LeftLowerArm", (1 - t) * e)
        return w
    if name == "LeftArm":
        w = split(z, [("LeftUpperArm", 7.42, .20), ("LeftLowerArm", 5.86, .15), ("LeftHand", None, 0)])
        F = fingers()
        F["LeftRing2"] = F.pop("LeftLittle")
        best, who, at = np.full(len(P), 9.0), np.full(len(P), -1), np.zeros(len(P))
        names = list(F)
        for i, n in enumerate(names):
            pts = F[n] if n != "LeftThumb" else [F[n][0], F[n][1], F[n][2]]
            for j in range(len(pts) - 1):
                a, b = np.array(pts[j]), np.array(pts[j + 1])
                h = np.clip((P - a) @ (b - a) / ((b - a) @ (b - a)), 0 if j else -.5, 1)
                d = np.linalg.norm(P - a - np.outer(h, b - a), axis=1)
                m = d < best
                best[m], who[m], at[m] = d[m], i, j + h[m]
        hand = w["LeftHand"].copy()
        near = 1 - S(.075, .13, best)
        for i, n in enumerate(names):
            m = (who == i)
            f = {"LeftRing2": "Ring"}.get(n, n[4:])
            on = S(-.28, .14, at) * near * m * hand
            b2, b3 = S(.86, 1.14, at), S(1.86, 2.14, at) if n != "LeftThumb" else S(1.70, 1.95, at)
            add(w, "LeftHand%s1" % f, on * (1 - b2))
            add(w, "LeftHand%s2" % f, on * b2 * (1 - b3))
            add(w, "LeftHand%s3" % f, on * b2 * b3)
            w["LeftHand"] = w["LeftHand"] - on
        return w
    if name == "LeftFoot":
        w = split(z, [("LeftLowerLeg", .66, .20), ("LeftFoot", None, 0)])
        t = (1 - S(-.74, -.50, y)) * w["LeftFoot"]
        w["LeftToeBase"] = t
        w["LeftFoot"] = w["LeftFoot"] - t
        return w
    if name == "Head":
        w = {}
        neck = S(8.98, 9.66, z + .25 * np.clip(-y - .55, 0, 1))
        line = 9.812 + (y + 1.14) * -.28                                    # from the lips back to the hinge under the ear
        jaw = (1 - S(line - .035, line + .012, z)) * (1 - S(-.86, -.62, y)) * S(9.50, 9.66, z + .30 * np.clip(-y - .75, 0, 1))
        top = np.exp(-((x / .11) ** 4 + ((z - 9.850) / .040) ** 2)) * (y < -1.02) * .85
        lo = np.exp(-((x / .10) ** 4 + ((z - 9.790) / .040) ** 2)) * (y < -1.02) * .85
        up = z > 9.8185
        top, lo = top * up, lo * ~up
        add(w, "UpperTorso", 1 - neck)
        h = neck * (1 - jaw)
        add(w, "LipTop", h * top)
        add(w, "Head", h * (1 - top))
        add(w, "LipLow", neck * jaw * lo)
        add(w, "Jaw", neck * jaw * (1 - lo))
        return w
    if name == "Hat":
        w = {}
        r, a = np.hypot(x, y + .84), np.arctan2(y + .84, x)
        e = S(.55, 1.25, r) * .9
        lobes = {"HatLeft": np.cos(a), "HatRight": -np.cos(a), "HatBack": np.sin(a), "HatFront": -np.sin(a)}
        for b, c in lobes.items():
            add(w, b, e * np.clip(c, 0, 1) ** 2)
        add(w, "Hat", 1 - e)
        return w
    if name == "Sack":
        tail = (1 - S(-.42, -.05, y)) * np.maximum(S(7.9, 8.1, z), y < -.40)
        w = split(z, [("Sack0", 9.46, .16), ("Sack1", 8.55, .45), ("Sack2", 7.35, .55), ("Sack3", None, 0)])
        w = {b: v * (1 - tail) for b, v in w.items()}
        dn = 1 - S(8.55, 9.20, z)
        add(w, "SackTail", tail * dn)
        add(w, "Sack0", tail * (1 - dn))
        r, a = np.hypot(x - BAG[0], y - BAG[1]), np.arctan2(y - BAG[1], x - BAG[0])
        fat = S(6.35, 7.2, z) * (1 - S(7.9, 8.8, z)) * S(.25, .8, r) * .85 * (1 - tail)
        w = {b: v * (1 - fat) for b, v in w.items()}
        for b, c in {"SackFatLeft": np.cos(a), "SackFatRight": -np.cos(a), "SackFatBack": np.sin(a), "SackFatFront": -np.sin(a)}.items():
            add(w, b, fat * np.clip(c, 0, 1) ** 2)
        return w
    if name in ("SackOpen", "SackInside"):
        return {"Open": np.ones_like(z)}
    raise KeyError(name)


def dress(o, w):
    """Writes the weights: at most four bones a point, adding up to one."""
    names = list(w)
    A = np.stack([np.broadcast_to(w[n], (len(o.data.vertices),)) for n in names], 1).astype(np.float64)
    A[A < .012] = 0
    if A.shape[1] > 4:
        cut = np.sort(A, 1)[:, -4][:, None]
        A[A < cut] = 0
    A /= A.sum(1, keepdims=True)
    A = np.round(A, 3)
    for i, n in enumerate(names):
        k = np.nonzero(A[:, i] > 0)[0]
        if len(k):
            g = o.vertex_groups.get(n) or o.vertex_groups.new(name=n)
            for v in k:
                g.add([int(v)], float(A[v, i]), "REPLACE")


# ---------------------------------------------------------------- strands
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


def tufts(o, spots, uvs, size=6 / 2048):
    """Makes one mesh of strands. spots = [(at, to, width, bend, steps)], uvs = where each takes its colour."""
    P, F, U = [], [], []
    for s, uv in zip(spots, uvs):
        n = len(F)
        strand(P, F, *s)
        U += [uv] * (len(F) - n)
    me = bpy.data.meshes.new(o)
    me.from_pydata([tuple(p) for p in P], [], F)
    lay = me.uv_layers.new(name="UVMap").data
    for f, uv in zip(me.polygons, U):
        for i, l in enumerate(f.loop_indices):
            lay[l].uv = (uv[0] + (i == 1) * size, uv[1] + (i == 2) * size)
    me.shade_smooth()
    ob = bpy.data.objects.new(o, me)
    bpy.context.scene.collection.objects.link(ob)
    v = sum((me.vertices[f.vertices[0]].co.cross(me.vertices[f.vertices[1]].co)).dot(me.vertices[f.vertices[2]].co) for f in me.polygons)
    if v < 0:
        me.flip_normals()
    return ob


def uv_near(o, P):
    """The texture spot of the part's nearest corner, for each point."""
    from mathutils.kdtree import KDTree
    me = o.data
    t = KDTree(len(me.vertices))
    for v in me.vertices:
        t.insert(v.co, v.index)
    t.balance()
    first = {}
    lay = me.uv_layers.active.data
    for f in me.polygons:
        c = np.mean([lay[l].uv[:] for l in f.loop_indices], 0)
        for v in f.vertices:
            first.setdefault(v, tuple(c))
    return [first[t.find(Vector(p))[1]] for p in P]


def hems(name, P, g):
    """Where threads hang from: the lowest points all round each torn edge."""
    x, y, z = P.T
    out = []
    if name == "Trousers":
        for s in (-1, 1):
            m = (np.sign(x) == s) & (z < 1.6)
            a = np.arctan2(y - .13, x - s * .63)
            out += [(P[m][k], .34) for k in lowest(a[m], z[m], 26)]
    elif name == "Shirt":
        m = z < 6.6
        out += [(P[m][k], .42) for k in lowest(np.arctan2(y + .12, x)[m], z[m], 46)]
    elif name == "LeftSleeve":
        m = z < 7.5
        out += [(P[m][k], .20) for k in lowest(np.arctan2(y, x - 1.03)[m], z[m], 9)]
    elif name == "Sack":
        m = (y < -.45) & (z < 8.6)
        out += [(P[m][k], .30) for k in lowest(x[m] * 9, z[m], 9)]
    return out


def lowest(a, z, n):
    b = np.floor((a - a.min()) / (np.ptp(a) + 1e-6) * n).astype(int).clip(0, n - 1)
    return [np.nonzero(b == i)[0][np.argmin(z[b == i])] for i in range(n) if (b == i).any()]


def strands(out, g):
    made = {}
    for name in ("Trousers", "Shirt", "LeftSleeve", "Sack"):
        o = bpy.data.objects[name]
        spots = []
        for p, l in hems(name, kit.coords(o), g):
            for _ in range(2 if name in ("Shirt", "Trousers") and g.random() < .55 else 1):
                l2 = l * g.uniform(.35, 1.1)
                q = p + V(g.uniform(-.07, .07), g.uniform(-.07, .07), 0)
                spots.append((q + V(0, 0, .05), q + V(g.uniform(-.10, .10), g.uniform(-.10, .10), -l2), g.uniform(.006, .011), V(g.uniform(-.05, .05), g.uniform(-.05, .05), 0), 2))
        made[name] = tufts(name + "Threads", spots, uv_near(o, [s[0] + V(0, 0, .30) for s in spots]))
    # straws: round the brim, in bunches, and a few sprung out of the crown
    o = bpy.data.objects["Hat"]
    P = kit.coords(o)
    r, a = np.hypot(P[:, 0], P[:, 1] + .84), np.arctan2(P[:, 1] + .84, P[:, 0])
    spots = []
    bunch = g.uniform(-np.pi, np.pi, 26)
    for i in range(170):
        t = (bunch[g.integers(26)] + g.normal(0, .07)) if i < 125 else g.uniform(-np.pi, np.pi)
        t = (t + np.pi) % (2 * np.pi) - np.pi
        near = np.nonzero((np.abs((a - t + np.pi) % (2 * np.pi) - np.pi) < .10) & (r > 1.0))[0]
        if not len(near):
            continue
        p = P[near[np.argmax(r[near])]]
        d = V(np.cos(t), np.sin(t), 0)
        b = t + g.normal(0, .75)
        l = g.uniform(.07, .27)
        spots.append((p - d * .07, p + V(np.cos(b) * l, np.sin(b) * l, g.uniform(-.16, .07)), g.uniform(.006, .012), V(0, 0, g.uniform(-.02, .05)), 2))
    for i in range(20):
        k = np.nonzero((P[:, 2] > 10.45) & (r > .25))[0]
        p = P[g.choice(k)]
        t = np.arctan2(p[1] + .84, p[0]) + g.normal(0, .8)
        l = g.uniform(.06, .16)
        spots.append((p - V(np.cos(t), np.sin(t), 0) * .02, p + V(np.cos(t) * l, np.sin(t) * l, g.uniform(-.02, .10)), g.uniform(.005, .009), V(0, 0, .02), 2))
    made["Hat"] = tufts("Straws", spots, uv_near(o, [s[0] for s in spots]))
    # hair: long and wet, thin at the ends, more of it behind
    u, v, _ = np.load(out + "/hair_spot.npy")
    spots, uvs = [], []
    for i in range(74):
        a = np.radians(g.uniform(38, 322))                                        # 0 is his face
        k = g.uniform(.84, 1.0)
        at = V(np.sin(a) * .33 * k, -.70 - np.cos(a) * .42 * k, 10.40 + g.uniform(-.06, .05))
        fall = g.uniform(.70, 1.30) * (1 if 75 < np.degrees(a) < 285 else .82)
        to = at + V(np.sin(a) * g.uniform(.03, .17), -np.cos(a) * g.uniform(-.02, .10) + .05, -fall)
        spots.append((at, to, g.uniform(.014, .034), V(np.sin(a), -np.cos(a), 0) * g.uniform(.04, .10) + V(g.uniform(-.03, .03), g.uniform(-.03, .03), 0), 4))
        uvs.append((u + g.uniform(-.006, .006), v + g.uniform(-.012, .012)))
    made["Hair"] = tufts("Hair", spots, uvs, 4 / 1024)
    return made


def hair_weights(P):
    x, y, z = P.T
    d = 1 - S(9.45, 10.15, z)
    a = np.arctan2(x, -(y + .72))
    l, r = np.clip(np.sin(a), 0, 1) ** 2, np.clip(-np.sin(a), 0, 1) ** 2
    b = np.clip(1 - l - r, 0, 1)
    return {"Head": 1 - d, "HairLeft": d * l, "HairRight": d * r, "HairBack": d * b}


# ---------------------------------------------------------------- putting it together
def armature(J):
    a = bpy.data.armatures.new("Rig")
    ob = bpy.data.objects.new("Rig", a)
    bpy.context.scene.collection.objects.link(ob)
    kit.only(ob)
    bpy.ops.object.mode_set(mode="EDIT")
    for n, (p, h) in J.items():
        b = a.edit_bones.new(n)
        b.head, b.tail = h, (h[0], h[1], h[2] + .2)                               # all point up, so every joint rests unturned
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


def slim(o):
    """The sculpt's legs were a tenth wider than on the sheet from the hip to the shin. Draws them in towards the bone; the texture stays."""
    P = kit.coords(o)
    z, side = P[:, 2], np.where(P[:, 0] < 0, -1, 1)
    stops = [.62, 3.35, 5.75]
    mx, my = np.interp(z, stops, [.62, .56, .40]) * side, np.interp(z, stops, [.26, 0, -.06])
    k = 1 - .11 * (1 - S(4.6, 5.9, z)) * S(1.0, 2.6, z)
    for v, x, y in zip(o.data.vertices, mx + (P[:, 0] - mx) * k, my + (P[:, 1] - my) * k):
        v.co.x, v.co.y = x, y


def open_sack(sack):
    """The same sack with its mouth pulled wide open, for the kill: without neck and strap, straightened up. And its dark inside."""
    o = kit.copy(sack, "SackOpen")
    kit.drop(o, lambda p: (p[:, 2] < MOUTH[2]) & ~((p[:, 1] < -.2) & (p[:, 2] > 7.9)))
    P = kit.coords(o)
    x, y, z = P.T
    mx = np.interp(z, [7.6, 8.5, 9.07], [BAG[0], BAG[0] + .10, BAG[0] + .28])
    my = np.interp(z, [7.6, 8.5, 9.07], [BAG[1], BAG[1] - .18, BAG[1] - .50])
    r, a = np.hypot(x - mx, y - my), np.arctan2(y - my, x - mx)
    rim = 1.16 + .09 * np.sin(3 * a + 1) + .05 * np.sin(7 * a)
    k = S(7.3, 8.6, z)
    r = r * (1 - k) + rim * k
    z = MOUTH[2] - (MOUTH[2] - z) * 1.3 + k * (.10 * np.sin(2 * a) + .05 * np.sin(5 * a + 2))
    for v, *q in zip(o.data.vertices, BAG[0] + r * np.cos(a), BAG[1] + r * np.sin(a), z):
        v.co = q
    i = kit.copy(o, "SackInside")
    for v in i.data.vertices:
        d = Vector((v.co.x - BAG[0], v.co.y - BAG[1], (v.co.z - 7.6) * .6 if v.co.z < 7.6 else 0))
        v.co -= d.normalized() * .05
    i.data.flip_normals()
    m = bpy.data.materials.new("SackInside")
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value, b.inputs["Roughness"].default_value = (.012, .009, .007, 1), 1
    m.diffuse_color = (.012, .009, .007, 1)
    i.data.materials.clear()
    i.data.materials.append(m)
    return o, i


def main(out):
    bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
    paint(out)
    slim(bpy.data.objects["Trousers"])
    g = np.random.default_rng(12)
    J = skeleton()
    extra = strands(out, g)
    parts = {}
    for n in ("Head", "Chest", "LeftArm", "LeftFoot", "Trousers", "Shirt", "LeftSleeve", "Hat", "Sack"):
        o = bpy.data.objects[n]
        dress(o, weights(n, kit.coords(o)))
        t = extra.get(n)
        if t:
            t.data.materials.append(o.data.materials[0])
            dress(t, weights(n, kit.coords(t)))
            o.data.uv_layers.active.name = "UVMap"
            o = kit.join(n, [o, t])
        parts[n] = o
    h = extra["Hair"]
    h.data.materials.append(parts["Head"].data.materials[0])
    dress(h, hair_weights(kit.coords(h)))
    parts["Hair"] = h
    for o in open_sack(parts["Sack"]):
        o.vertex_groups.clear()
        dress(o, weights(o.name, kit.coords(o)))
        parts[o.name] = o
    for n in ("LeftArm", "LeftFoot", "LeftSleeve"):
        parts[n.replace("Left", "Right")] = flip_side(parts[n], n.replace("Left", "Right"))
    rig = armature(J)
    for o in parts.values():
        bind(o, rig)
    print("triangles", sum(kit.tris(o) for o in parts.values()), {n: kit.tris(o) for n, o in parts.items()})
    for n, o in parts.items():
        free = sum(1 for v in o.data.vertices if not v.groups)
        most = max(len(v.groups) for v in o.data.vertices)
        if free or most > 4:
            print("WEIGHTS WRONG", n, "without a bone:", free, "most bones:", most)
    bpy.ops.wm.save_as_mainfile(filepath=out + "/rigged.blend")
    game(out, parts, rig)


NECK = lambda p: p[:, 1] < -.20


def cut(o, name, keep):
    c = kit.copy(o, name)
    kit.drop(c, keep)
    kit.only(c)
    return c


def game(out, parts, rig, more=(), file="ElSilbon"):
    """The fifteen standard pieces plus shirt, hat, sack, hair, the sack held open, and the neck of the sack on its own."""
    T, A = parts["Trousers"], {s: parts[s + "Arm"] for s in ("Left", "Right")}
    made = [cut(T, "LowerTorso", lambda p: p[:, 2] >= 5.70)]
    for s, k in (("Left", 1), ("Right", -1)):
        made.append(cut(T, s + "UpperLeg", lambda p, k=k: (p[:, 2] < 5.70) & (p[:, 2] >= 3.35) & (p[:, 0] * k > 0)))
        made.append(cut(T, s + "LowerLeg", lambda p, k=k: (p[:, 2] < 3.35) & (p[:, 0] * k > 0)))
        made.append(cut(A[s], s + "LowerArm", lambda p: p[:, 2] >= 5.88))
        made.append(cut(A[s], s + "Hand", lambda p: p[:, 2] < 5.88))
        for a, b in (("Sleeve", "UpperArm"), ("Foot", "Foot")):
            c = parts[s + a]
            c.name = c.data.name = s + b
            made.append(c)
    parts["Chest"].name = parts["Chest"].data.name = "UpperTorso"
    made += [parts["Head"], parts["Chest"], parts["Shirt"], parts["Hat"], parts["Sack"], parts["Hair"], parts["SackOpen"], parts["SackInside"]]
    made.append(cut(parts["Sack"], "SackNeck", NECK))                     # only for his own view: what his fist holds
    made += list(more)                                                     # what a look has besides (el-silbon-moths)
    for o in made:
        for g in list(o.vertex_groups):                                    # only the bones a piece uses
            i = g.index
            if not any(q.group == i and q.weight > 0 for v in o.data.vertices for q in v.groups):
                o.vertex_groups.remove(g)
    bpy.ops.object.select_all(action="DESELECT")
    for o in made + [rig]:
        o.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.export_scene.gltf(filepath=out + "/%s.glb" % file, export_format="GLB", use_selection=True, export_yup=True, export_skins=True, export_all_influences=False,
                              export_animations=False, export_tangents=False, export_image_format="AUTO", export_apply=False)
    print("pieces", {o.name: kit.tris(o) for o in made})
    print("file %.1f MB" % (os.path.getsize(out + "/%s.glb" % file) / 1e6))


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
