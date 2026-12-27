"""Krampus's skeleton, his coat, what he carries, and the pieces the game needs.
  rig.py OUT        : OUT/rigged.blend (whole parts, for posing) and OUT/Krampus.glb (textures inside)"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, body, spec, gear
from body import SHOULDER, ELBOW, WRIST, HIP, KNEE, ANKLE, BALL, FINGERS, TONGUE
from sculpt import V, noise
from rigging import S, add, unit, chain, fingers, dress, both_sides, armature, bind, flip_side, cut, check, export, scatter, cards
from render import paint, material
from mathutils import Vector
from mathutils.bvhtree import BVHTree

ROOT, WAIST, NECK = (0, .10, spec.TALL), (0, .02, 6.15), (0, -1.55, 8.70)
# bells: where they hang from (x, z on his front or back), how high they are, and which part carries them
BELLS = {"Bell1": (-1.16, 7.28, -1, .46, "UpperTorso"), "Bell2": (-.62, 6.42, -1, .62, "UpperTorso"), "Bell3": (.36, 5.42, -1, .66, "LowerTorso"),
         "Bell4": (-1.42, 4.42, -1, .66, "LowerTorso"), "Bell5": (.96, 5.42, 1, .58, "LowerTorso"), "Bell6": (-1.22, 4.98, 1, .60, "LowerTorso")}


def skeleton():
    """name -> (parent, place)."""
    J = {
        "LowerTorso": (None, ROOT), "UpperTorso": ("LowerTorso", WAIST), "Head": ("UpperTorso", NECK),
        "LeftUpperLeg": ("LowerTorso", tuple(HIP)), "LeftLowerLeg": ("LeftUpperLeg", tuple(KNEE)), "LeftFoot": ("LeftLowerLeg", tuple(ANKLE)), "LeftToeBase": ("LeftFoot", tuple(BALL)),
        "LeftUpperArm": ("UpperTorso", tuple(SHOULDER)), "LeftLowerArm": ("LeftUpperArm", tuple(ELBOW)), "LeftHand": ("LeftLowerArm", tuple(WRIST)),
        "Jaw": ("Head", (0, -2.50, 8.28)), "Tongue1": ("Jaw", TONGUE[1]), "Tongue2": ("Tongue1", TONGUE[4]), "Tongue3": ("Tongue2", TONGUE[6]),
        "LeftEar": ("Head", (.50, -2.46, 8.97)), "Beard": ("Head", (0, -2.60, 7.95)),
        "ManeFront": ("UpperTorso", (0, -1.45, 8.10)), "ManeBack": ("UpperTorso", (0, -.30, 9.20)), "LeftMane": ("UpperTorso", (.95, -.90, 8.55)),
        "ShirtFront": ("LowerTorso", (0, -.75, 5.15)), "ShirtBack": ("LowerTorso", (0, .95, 5.15)), "LeftFur": ("LowerTorso", (1.05, .10, 5.10)),
        "Basket": ("UpperTorso", (0, .55, 8.40)), "ChainFront": ("LowerTorso", (-.62, -1.12, 5.02)), "ChainSide": ("LowerTorso", (.86, -1.0, 5.85)), "ChainBack": ("LowerTorso", (0, 1.25, 5.6)),
    }
    for n, (p, r) in FINGERS.items():
        if n != "Pinky":
            for i in range(3):
                J["LeftHand%s%d" % (n, i + 1)] = ("LeftHand" if i == 0 else "LeftHand%s%d" % (n, i), p[i])
    J = both_sides(J)
    for n, (x, z, way, size, on) in BELLS.items():
        J[n] = (on, (x, {-1: -1.32, 1: 1.22}[way], z))
    return J


def torso_weights(P):
    x, y, z = P.T
    w = {}
    head = S(-1.45, -2.10, y) * S(7.9, 8.4, z)
    low = 1 - S(5.70, 6.60, z)
    for s, k in (("Left", 1), ("Right", -1)):
        arm = S(1.02, 1.55, x * k) * S(7.0, 7.7, z) * .60 * (1 - head)
        leg = S(5.35, 4.65, z) * S(.15, .55, x * k) * .75
        add(w, s + "UpperArm", arm * (1 - low))
        add(w, s + "UpperLeg", leg * low)
    a, l = w["LeftUpperArm"] + w["RightUpperArm"], w["LeftUpperLeg"] + w["RightUpperLeg"]
    add(w, "Head", head)
    add(w, "UpperTorso", (1 - low) * (1 - head) - a)
    add(w, "LowerTorso", low - l)
    return w


ARM = ([SHOULDER + (-.25, 0, .5), SHOULDER, ELBOW, WRIST, V(2.33, -.24, 4.28)], ["UpperTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand"], [.42, .30, .16])
LEG = ([HIP + (-.10, 0, .7), HIP, KNEE, ANKLE, BALL, BALL + (0, -.8, -.2)], ["LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToeBase"], [.42, .36, .26, .16])


def arm_weights(P):
    w = fingers(P, chain(P, *ARM), "LeftHand", {n: p for n, (p, r) in FINGERS.items()}, (.13, .21))
    for i in (1, 2, 3):
        add(w, "LeftHandRing%d" % i, w.pop("LeftHandPinky%d" % i))
    return w


def leg_weights(P, toes=True):
    w = chain(P, *LEG)
    if not toes:
        add(w, "LeftFoot", w.pop("LeftToeBase"))
    return w


def right(w):
    return {n.replace("Left", "Right"): v for n, v in w.items()}


def head_weights(P):
    x, y, z = P.T
    w = {}
    for s, k in (("Left", 1), ("Right", -1)):
        base, tip = V(.50, -2.46, 8.97), V(1.26, -1.93, 9.22)
        t = (P * V(k, 1, 1) - base) @ (tip - base) / ((tip - base) @ (tip - base))
        add(w, s + "Ear", S(.0, .30, t) * (x * k > .48) * (y > -2.62))
    add(w, "Head", 1 - w["LeftEar"] - w["RightEar"])
    return w


def tongue_weights(P):
    pts = [V(*TONGUE[0]), V(*TONGUE[1]), V(*TONGUE[4]), V(*TONGUE[6]), V(*TONGUE[-1])]
    return chain(P, pts, ["Jaw", "Tongue1", "Tongue2", "Tongue3"], [.10, .20, .18])


# ---------------------------------------------------------------- where fur grows and which way it lies
def under_basket(P, more=0.0):
    """1 where the basket lies against his back: no fur there, it would come through the wicker."""
    x, y, z = P.T
    return S(1.75 + more, 1.35 + more, np.abs(x)) * S(.1, .35, y) * S(4.9, 5.2, z) * S(9.25, 8.95, z)


def trunk(P, n):
    x, y, z = P.T
    strap = S(.34, .22, np.abs(np.abs(x) - 1.18)) * S(.3, -.1, y) * S(6.8, 7.1, z)                  # the straps stay in sight
    return (1 - .93 * strap) * (1 - under_basket(P)) * (1 - .8 * S(.45, .2, np.abs(x)) * S(4.75, 4.55, z))


def trunk_flow(P, n):
    x, y, z = P.T
    back = S(-1.6, -.2, y) * S(8.1, 8.8, z)                                          # over the hump it runs backwards, then falls
    return np.stack([.35 * np.sign(x) * S(0, .8, np.abs(x)) * S(7.8, 8.8, z), .15 * np.sign(y) + 1.1 * back, -1.0 + .55 * back], 1)


def crown(P, n):
    """Head: behind the horns, on the temples and down the jaw. The face stays bare."""
    x, y, z = P.T
    a = np.abs(x)
    top = S(-2.74, -2.58, y) * S(9.12, 9.22, z) * S(.46, .30, a)
    sides = S(-2.60, -2.46, y) * (z < 9.2) * (a < .56) * np.where((z > 8.78) & (a > .36), 0, 1)
    return np.clip(top + sides, 0, 1)


def crown_flow(P, n):
    x, y, z = P.T
    up = S(9.05, 9.30, z)
    return np.stack([.10 * np.sign(x) * (1 - up), .45 + .9 * up, -1.0 + 1.15 * up], 1)


def chin(P, n):
    x, y, z = P.T
    return S(8.02, 7.93, z) * S(-3.02, -2.96, y)


def chin_flow(P, n):
    return np.stack([.10 * P[:, 0], np.full(len(P), .10), -np.ones(len(P))], 1)


def sleeve(P, n):
    z = P[:, 2]
    return S(4.80, 5.05, z) * S(8.75, 8.55, z) * S(1.35, 1.50, np.abs(P[:, 0]))


def sleeve_flow(P, n):
    x, y, z = P.T
    return np.stack([.25 * np.sign(x), .16 * np.sign(y + .1), -np.ones_like(x)], 1)


def stocking(P, n):
    x, y, z = P.T
    front = S(.25, -.05, y)
    return S(.86 + .16 * front, 1.12 + .16 * front, z)


def stocking_flow(P, n):
    x, y, z = P.T
    return np.stack([.12 * np.sign(x) * np.ones_like(x), .12 * np.sign(y), -np.ones_like(x)], 1)


def clear(P, N, D, length, width, lift, fall):
    """False for a card that would hang over his face, his tongue or an ear: those have to stay in sight."""
    T = unit(D - N * (D * N).sum(1, keepdims=True))
    d = unit(T * np.cos(lift * np.pi / 2)[:, None] + N * np.sin(lift * np.pi / 2)[:, None])
    p, ok = P.copy(), np.ones(len(P), bool)
    ear0, ear1 = V(.52, -2.46, 8.97), V(1.30, -1.93, 9.24)
    for i in range(8):
        r = width * .22
        x, y, z = p.T
        q = p * V(1, 1, 1)
        q[:, 0] = np.abs(x)
        face = (y < -2.50) & (np.abs(x) - r < .40 - .10 * S(8.5, 8.0, z)) & (z > 8.10) & (z < 9.12)
        t = np.clip((q - ear0) @ (ear1 - ear0) / ((ear1 - ear0) @ (ear1 - ear0)), 0, 1)[:, None]
        off = q - (ear0 + (ear1 - ear0) * t)
        ear = (np.linalg.norm(off, axis=1) < .17 + .6 * r) | ((np.linalg.norm(off * V(1, 0, 1), axis=1) < .15 + .6 * r) & (off[:, 1] < 0))
        lick = (z < 8.1) & (z > 6.7) & (np.abs(x - np.interp(z, [7.2, 8.0], [.088, .0])) < .13 + .5 * r) & (y < -2.98)
        back = (np.abs(x) > 1.5) & (z < 4.72)                                       # and the backs of his hands
        ok &= ~(face | ear | lick | back)
        d = unit(d + V(0, 0, -1.0) * (fall / 4)) if np.ndim(fall) == 0 else d
        p = p + d * (length / 8)[:, None]
    return ok


def grow(O, g, mat):
    """The coat: name -> layers of (mesh, root, along)."""
    made = {}
    cold = lambda z: np.where(g.random(len(z)) < np.clip((z - 4.8) / 2.6, .06, .95), g.integers(0, 4, len(z)), g.integers(4, 8, len(z)))      # dark on his back, browner below
    U = lambda a, n: g.uniform(a[0], a[1], n)

    def coat(name, obs, dens, flow, layers, size=lambda P: 1.0, colour=cold, keep=None):
        out = []
        for gap, ln, wd, lift, fall in layers:
            P, N = scatter(obs, dens, gap, g)
            if keep is not None:
                k = keep(P)
                P, N = P[k], N[k]
            n = len(P)
            m, D, up = size(P), flow(P, N), U(lift, n)
            L, W = U(ln, n) * m, U(wd, n) * np.sqrt(m)
            k = clear(P, N, D, L, W, up, fall)
            P, N, D, L, W, up = [v[k] for v in (P, N, D, L, W, up)]
            out.append(cards("tmp", P, N, D, L, W, colour(P[:, 2]), g, up, fall, mat=mat))
        made.setdefault(name, []).extend(out)

    long = lambda P: 1 + .55 * S(-.9, -1.5, P[:, 1]) * S(7.2, 7.9, P[:, 2]) + .20 * S(8.4, 9.2, P[:, 2])                            # longest on the chest under his beard
    coat("Trunk", [O["Torso"]], trunk, trunk_flow, ((.215, (.70, 1.25), (.44, .60), (.10, .24), .20), (.215, (.65, 1.55), (.28, .42), (.26, .52), .42)), long)
    # hips: long rags that hang between his legs
    hips = lambda P, n: S(5.55, 5.35, P[:, 2]) * S(4.55, 4.75, P[:, 2])
    hem = lambda P: .85 + .75 * S(.75, .10, np.abs(P[:, 0]))
    coat("HipFur", [O["Torso"]], hips, stocking_flow, ((.215, (.95, 1.45), (.36, .52), (.10, .28), .35), (.23, (1.05, 1.65), (.26, .40), (.25, .45), .50)), hem)
    fall = lambda P: 1 + .75 * S(9.1, 8.7, P[:, 2])                                                      # hair hangs down on both sides of his face
    coat("Mane", [O["Head"]], crown, crown_flow, ((.120, (.62, .95), (.28, .40), (.10, .26), .30), (.130, (.75, 1.20), (.20, .30), (.28, .50), .50)), fall)
    coat("Mane", [O["Jaw"]], chin, chin_flow, ((.085, (.75, 1.30), (.22, .32), (.04, .20), .20),))
    arm = lambda P: .82 + .30 * S(7.2, 6.0, P[:, 2]) - .52 * S(5.9, 5.0, P[:, 2])
    coat("LeftArmFur", [O["LeftArm"]], sleeve, sleeve_flow, ((.200, (.72, 1.05), (.42, .56), (.10, .24), .20), (.205, (.80, 1.25), (.30, .44), (.26, .50), .42)), arm)
    leg = lambda P: .80 + .25 * S(4.2, 3.2, P[:, 2]) - .32 * S(2.2, 1.1, P[:, 2])
    for part, name in (("ClawLeg", "LeftLegFur"), ("HoofLeg", "RightLegFur")):
        coat(name, [O[part]], stocking, stocking_flow, ((.195, (.70, 1.02), (.40, .54), (.12, .26), .20), (.200, (.78, 1.18), (.28, .42), (.30, .55), .45)), leg)
    return made


def sway(w, on, root, along, names, mid, most):
    """Gives the tips of the fur on one part to the loose bones round it: names = left, right, front, back."""
    x, y, _ = root.T
    a = np.arctan2(x, -(y - mid))
    l, r = np.clip(np.sin(a), 0, 1) ** 2, np.clip(-np.sin(a), 0, 1) ** 2
    f, b = (1 - l - r) * (y < mid), (1 - l - r) * (y >= mid)
    u = w[on] * along * most
    w[on] = w[on] - u
    for n, v in zip(names, (l, r, f, b)):
        add(w, n, u * v)
    return w


def fur_weights(name, root, along):
    x, y, z = root.T
    if name == "LeftArmFur":
        return arm_weights(root)
    if name == "LeftLegFur":
        return leg_weights(root)
    if name == "RightLegFur":
        return right(leg_weights(root * V(-1, 1, 1)))
    if name == "Mane":
        chin_ = (z < 8.06) & (y < -2.35)
        k = .75 * along
        return {"Jaw": chin_ * (1 - k), "Beard": chin_ * k + (~chin_) * k * (z < 8.8) * .8, "Head": (~chin_) * (1 - k * (z < 8.8) * .8)}
    w = torso_weights(root)
    if name == "HipFur":
        return sway(w, "LowerTorso", root, .25 + .75 * along, ("LeftFur", "RightFur", "ShirtFront", "ShirtBack"), .1, .85)
    return sway(w, "UpperTorso", root, along * S(6.6, 7.4, z), ("LeftMane", "RightMane", "ManeFront", "ManeBack"), -.5, .55)


# ---------------------------------------------------------------- what he carries
def outfit(out, O, mat):
    """Straps, chains and bells are laid on his body: a ray from outside finds his skin, and the fur's thickness is added."""
    t, g = gear.T(), np.random.default_rng(31)
    P = kit.coords(O["Torso"])
    O["Torso"].data.calc_loop_triangles()
    tree = BVHTree.FromPolygons([Vector(p) for p in P.tolist()], [q.vertices[:] for q in O["Torso"].data.loop_triangles])
    core = lambda p: V(0, np.interp(p[2], [4.5, 6, 7.5, 8.6], [.1, 0, -.4, -.7]), p[2])

    def away(p):
        q = np.asarray(p, float) - core(p)
        return unit(q * V(1, 1, 0) + V(0, 0, .15 * S(8.2, 8.8, p[2])))

    def on(x, z, way, lift=.20):
        """The place on his front (way = -1) or back (1) at x, z."""
        h = tree.ray_cast(Vector((x, 4 * way, z)), Vector((0, -way, 0)))[0]
        return V(x, h[1] + way * lift, z) if h else V(x, way * .9, z)

    def round_(angle, z, lift=.20):
        """The place on his side: angle 0 = in front, 90 = his left."""
        a = np.radians(angle)
        d = Vector((np.sin(a), -np.cos(a), 0))
        c = Vector(core((0, 0, z)).tolist())
        h = tree.ray_cast(c + d * 4, -d)[0]
        return np.array(h) + np.array(d) * lift
    made = {}
    # straps: from the basket's upper band over the shoulders, down the chest and back under the arms
    s = gear.Shape("Straps")
    for k in (-1, 1):
        up = [V(k * .92, .62, 8.12), V(k * 1.12, .34, 8.62), V(k * 1.24, -.20, 9.02), V(k * 1.26, -.82, 9.02), on(k * 1.20, 8.42, -1, .46), on(k * 1.16, 7.70, -1, .46), on(k * 1.10, 7.05, -1, .38)]
        gear.strap(s, t, up, away, .23)
        gear.strap(s, t, [up[-1] + V(0, .02, .05), round_(k * 62, 6.72), round_(k * 95, 6.52), V(k * .74, 1.26, 6.12)], away, .20)
        for i, (p, d) in enumerate(((up[4] * .5 + up[5] * .5, up[5] - up[4]), (up[5] * .6 + up[6] * .4, up[6] - up[5]), (up[1] * .6 + up[2] * .4, up[2] - up[1]))):
            if not (k < 0 and i == 0):
                o = away(p)
                gear.buckle(s, t, p + o * .055, o, unit(np.cross(unit(d), o)), .27, .28)
    made["Straps"] = [(s, None)]
    # chains
    c = gear.Shape("Chains")
    lay = lambda q, lift=.33: [on(x, z, way, lift) for x, z, way in q]
    A = [V(-1.16, -1.74, 8.10)] + lay([(-1.02, 7.62, -1), (-.80, 7.02, -1), (-.44, 6.45, -1), (.02, 6.14, -1), (.34, 5.98, -1)])
    gear.chain(c, t, A, away, g)
    B = lay([(1.08, 7.40, -1), (.92, 6.88, -1), (.66, 6.36, -1), (.40, 5.98, -1), (.34, 5.66, -1), (.10, 5.38, -1), (-.28, 5.16, -1), (-.62, 5.04, -1)])
    gear.chain(c, t, B, away, g)
    belt = [round_(172, 5.62), round_(200, 5.52), round_(232, 5.86), round_(262, 6.10), round_(292, 6.16), round_(312, 6.00), on(-.90, 5.62, -1, .22), on(-.62, 5.04, -1, .24)]                # round his right hip
    gear.chain(c, t, belt, away, g)
    belt = [on(.38, 5.98, -1, .24), on(.72, 6.08, -1, .22), round_(48, 6.14), round_(76, 6.10), round_(104, 5.98), round_(132, 5.74), round_(155, 5.60), round_(172, 5.62)]                 # and his left
    gear.chain(c, t, belt, away, g)
    gear.chain(c, t, [on(-.62, 5.04, -1, .26), on(-1.00, 4.92, -1, .24), round_(-52, 4.96, .26), round_(-64, 5.26, .24), round_(-72, 5.66, .22), round_(-76, 6.02, .22)], away, g)
    back = [round_(104, 5.80), round_(128, 5.22, .24), round_(152, 4.94, .24), round_(180, 4.86, .24), round_(208, 4.94, .24), round_(232, 5.22, .24), round_(256, 5.86)]
    gear.chain(c, t, back, away, g)
    made["Chains"] = [(c, None)]
    f = gear.Shape("ChainFront")
    p = on(-.62, 5.02, -1, .26)
    gear.chain(f, t, [p + V(0, 0, -.02), p + V(0, -.02, -.75), p + V(.02, -.02, -1.52)], away, g)
    q = on(.86, 5.98, -1, .24)
    e = gear.Shape("ChainSide")
    gear.chain(e, t, [q, q + V(0, -.02, -.6), q + V(.02, .0, -1.42)], away, g)
    made["Loose"] = [(f, "ChainFront"), (e, "ChainSide")]
    # bells
    made["Bells"] = []
    for n, (x, z, way, size, part) in BELLS.items():
        b = gear.Shape(n)
        at = on(x, z, way, .30)
        gear.bell(b, t, at, size, g.uniform(0, 6))
        made["Bells"].append((b, n))
        BELL_AT[n] = tuple(at)
    made["Basket"] = [(gear.basket(t), "Basket")]
    made["Birch"] = [(gear.birch(t), "RightHand")]
    parts = {}
    for name, shapes in made.items():
        obs = []
        for s, bone in shapes:
            o = s.mesh(mat)
            P = kit.coords(o)
            if bone:
                w = {bone: np.ones(len(P))}
            else:
                w = torso_weights(P)
                for k in ("Left", "Right"):                                            # iron and leather don't follow the arms or legs
                    add(w, "UpperTorso", w.pop(k + "UpperArm"))
                    add(w, "LowerTorso", w.pop(k + "UpperLeg"))
                add(w, "UpperTorso", w.pop("Head"))
            dress(o, w)
            obs.append(o)
        parts[name] = kit.join(name, obs) if len(obs) > 1 else obs[0]
        parts[name].name = name
    return parts


BELL_AT = {}


def main(out):
    bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
    paint(out, spec.SHEETS)
    coat, iron = material(out, "Fur", True), material(out, "Gear")
    g = np.random.default_rng(5)
    O = {n: bpy.data.objects[n] for n in spec.PARTS}
    coats = grow(O, g, coat)
    parts = outfit(out, O, iron)
    J = skeleton()
    for n, at in BELL_AT.items():
        J[n] = (J[n][0], at)
    np.save(out + "/bells.npy", np.array([BELL_AT[n] for n in sorted(BELL_AT)]))
    one = lambda b: lambda P: {b: np.ones(len(P))}
    for n, f in (("Torso", torso_weights), ("LeftArm", arm_weights), ("ClawLeg", leg_weights), ("HoofLeg", lambda P: right(leg_weights(P * V(-1, 1, 1), False))), ("Head", head_weights), ("Jaw", one("Jaw")), ("Tongue", tongue_weights), ("Horns", one("Head"))):
        o = O[n]
        o.data.uv_layers.active.name = "UVMap"
        dress(o, f(kit.coords(o)))
        parts[n] = o
    parts["Head"] = kit.join("Head", [parts["Head"], parts.pop("Jaw"), parts.pop("Tongue")])
    parts["LeftLeg"], parts["RightLeg"] = parts.pop("ClawLeg"), parts.pop("HoofLeg")
    parts["LeftLeg"].name, parts["RightLeg"].name = "LeftLeg", "RightLeg"
    for name, layers in coats.items():
        for o, root, along in layers:
            dress(o, fur_weights(name, root, along))
        parts[name] = kit.join(name, [o for o, _, _ in layers])
    for n in ("LeftArm", "LeftArmFur"):
        parts[n.replace("Left", "Right")] = flip_side(parts[n], n.replace("Left", "Right"))
    rig = armature(J)
    for o in parts.values():
        bind(o, rig)
    print("triangles", sum(kit.tris(o) for o in parts.values()), {n: kit.tris(o) for n, o in parts.items()})
    check(parts)
    bpy.ops.wm.save_as_mainfile(filepath=out + "/rigged.blend")
    game(out, parts, rig)


def stretch(P, c):
    """Which bone of a limb each place belongs to most."""
    w = chain(P, *c)
    return np.argmax(np.stack([w[b] for b in c[1]], 1), 1)


def game(out, parts, rig):
    made = [cut(parts["Torso"], "LowerTorso", lambda p: p[:, 2] < WAIST[2]), cut(parts["Torso"], "UpperTorso", lambda p: p[:, 2] >= WAIST[2])]
    for s, k in (("Left", 1), ("Right", -1)):
        m = np.array([k, 1, 1])
        for i, n in ((1, "UpperArm"), (2, "LowerArm"), (3, "Hand")):
            made.append(cut(parts[s + "Arm"], s + n, lambda p, i=i: np.maximum(stretch(p * m, ARM), 1) == i))
        for i, n in ((1, "UpperLeg"), (2, "LowerLeg"), (3, "Foot")):
            made.append(cut(parts[s + "Leg"], s + n, lambda p, i=i: np.clip(stretch(p * m, LEG), 1, 3) == i))
    made += [parts[n] for n in ("Head", "Horns", "Trunk", "HipFur", "Mane", "LeftArmFur", "RightArmFur", "LeftLegFur", "RightLegFur", "Straps", "Chains", "Loose", "Bells", "Basket", "Birch")]
    export(out + "/Krampus.glb", made, rig)


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
