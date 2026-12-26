"""Mothman's skeleton, his fur, his wings, and the pieces the game needs.
  rig.py OUT        : OUT/rigged.blend (whole parts, for posing) and OUT/Mothman.glb (textures inside)"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, body, spec, wings
from body import SHOULDER, ELBOW, WRIST, HIP, KNEE, ANKLE, BALL, FINGERS, EYE
from sculpt import V, noise
from rigging import S, add, unit, chain, fingers, dress, both_sides, armature, bind, flip_side, cut, check, export, scatter, cards
from render import paint, material

ROOT, WAIST, NECK = (0, -.10, spec.TALL), (0, -.28, 6.70), (0, -.42, 8.50)


def skeleton():
    """name -> (parent, place)."""
    J = {
        "LowerTorso": (None, ROOT), "UpperTorso": ("LowerTorso", WAIST), "Head": ("UpperTorso", NECK),
        "LeftUpperLeg": ("LowerTorso", tuple(HIP)), "LeftLowerLeg": ("LeftUpperLeg", tuple(KNEE)), "LeftFoot": ("LeftLowerLeg", tuple(ANKLE)), "LeftToeBase": ("LeftFoot", tuple(BALL)),
        "LeftUpperArm": ("UpperTorso", tuple(SHOULDER)), "LeftLowerArm": ("LeftUpperArm", tuple(ELBOW)), "LeftHand": ("LeftLowerArm", tuple(WRIST)),
        "ManeFront": ("UpperTorso", (0, -.95, 8.20)), "ManeBack": ("UpperTorso", (0, .45, 8.40)), "LeftMane": ("UpperTorso", (1.05, -.25, 8.30)), "ShirtFront": ("LowerTorso", (0, -.62, 6.10)), "ShirtBack": ("LowerTorso", (0, .22, 6.20)),
    }
    for n, (p, r) in FINGERS.items():
        for i in range(3):
            J["LeftHand%s%d" % (n, i + 1)] = ("LeftHand" if i == 0 else "LeftHand%s%d" % (n, i), p[i])
    J.update(wings.joints())
    return both_sides(J)


def torso_weights(P):
    x, y, z = P.T
    w = {}
    head = S(8.42, 8.80, z) * .85
    low = 1 - S(6.35, 7.05, z)
    for s, k in (("Left", 1), ("Right", -1)):
        arm = S(.62, 1.10, x * k) * S(7.2, 7.75, z) * .60 * (1 - head)
        leg = S(6.30, 5.75, z) * S(.06, .40, x * k) * .72
        add(w, s + "UpperArm", arm * (1 - low))
        add(w, s + "UpperLeg", leg * low)
    a, l = w["LeftUpperArm"] + w["RightUpperArm"], w["LeftUpperLeg"] + w["RightUpperLeg"]
    add(w, "Head", head)
    add(w, "UpperTorso", (1 - low) * (1 - head) - a)
    add(w, "LowerTorso", low - l)
    return w


ARM = ([SHOULDER + (-.22, 0, .30), SHOULDER, ELBOW, WRIST, V(1.95, -1.02, 3.9)], ["UpperTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand"], [.26, .20, .12])
LEG = ([HIP + (-.08, 0, .6), HIP, KNEE, ANKLE, BALL, BALL + (0, -.8, -.1)], ["LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToeBase"], [.34, .24, .15, .14])


def arm_weights(P):
    return fingers(P, chain(P, *ARM), "LeftHand", {n: p for n, (p, r) in FINGERS.items()}, (.09, .15))


def leg_weights(P):
    return chain(P, *LEG)


# ---------------------------------------------------------------- where fur grows and which way it lies
def eyes_off(p):
    """How far a place is from his nearer eye, seen from the front."""
    return np.minimum(*[np.hypot(p[:, 0] - s * EYE[0], p[:, 2] - EYE[2]) for s in (-1, 1)])


def crown(P, n):
    x, y, z = P.T
    face = S(-.86, -.98, y) * S(9.62, 9.54, z)                                  # brows, eyes and beak stay bare
    face = np.maximum(face, S(.33, .29, eyes_off(P)) * (y < -.6))
    return 1 - face


def crown_flow(P, n):
    x, y, z = P.T
    return np.stack([1.1 * x, .55 + .5 * S(9.2, 9.7, z), -.75 + .75 * S(9.2, 9.7, z)], 1)


def ruff(P, n):
    x, y, z = P.T
    front = S(-.45, -.75, y)
    edge = 7.62 + .32 * np.abs(x) - .22 * S(.35, .0, np.abs(x)) + .10 * noise(x * 5, y * 5, z * 3, 8)     # comes to a point on his breastbone
    return S(-.10, .12, z - (edge * front + (1 - front) * 7.0))


def ruff_flow(P, n):
    x, y, z = P.T
    return np.stack([.38 * x, .22 * np.sign(y + .3) + .35 * S(8.3, 8.8, z), -np.ones_like(x)], 1)


def loin(P, n):
    x, y, z = P.T
    return S(5.55, 5.70, z) * S(6.32 + .3 * (y > 0), 6.12 + .3 * (y > 0), z) * np.maximum(S(.30, .12, np.abs(x)), .8 * (y > -.1))


def down(P, n):
    x, y, z = P.T
    return np.stack([.12 * x, .10 * np.sign(y + .3), -np.ones_like(x)], 1)


def sleeve(P, n):
    z = P[:, 2]
    return S(6.75, 7.55, z) + .10 * S(4.9, 5.6, z)


def thigh(P, n):
    z = P[:, 2]
    return .14 * S(4.6, 5.4, z)


def clear(P, N, D, length, lift, fall):
    """False for a card that would hang over an eye or his beak."""
    T = unit(D - N * (D * N).sum(1, keepdims=True))
    d = unit(T * np.cos(lift * np.pi / 2)[:, None] + N * np.sin(lift * np.pi / 2)[:, None])
    p, ok = P.copy(), np.ones(len(P), bool)
    for i in range(8):
        ok &= ~((p[:, 1] < -.7) & (eyes_off(p) < .30)) & ~((p[:, 1] < -1.05) & (np.abs(p[:, 0]) < .20) & (p[:, 2] > 8.72) & (p[:, 2] < 9.5))
        d = unit(d + V(0, 0, -1.0) * (fall / 4))
        p = p + d * (length / 8)[:, None]
    return ok


def grow(O, g, mat):
    """name -> layers of (mesh, root, along, weights or None)."""
    made = {}
    U = lambda a, n: g.uniform(a[0], a[1], n)
    pale = lambda P: np.where(g.random(len(P)) < np.clip((P[:, 2] - 7.0) / 1.1, .05, .90) * np.where(P[:, 1] < -.7, .45, 1), g.integers(0, 4, len(P)), g.integers(4, 8, len(P)))
    dark = lambda P: g.integers(4, 8, len(P))

    def coat(name, ob, dens, flow, layers, size=lambda P: 1.0, colour=pale):
        for gap, ln, wd, lift, fall in layers:
            P, N = scatter([ob], dens, gap, g)
            m, D, up, n = size(P), flow(P, N), U(lift, len(P)), len(P)
            L, W = U(ln, n) * m, U(wd, n) * np.sqrt(m)
            k = clear(P, N, D, L, up, fall)
            P, N, D, L, W, up = [v[k] for v in (P, N, D, L, W, up)]
            made.setdefault(name, []).append(cards("tmp", P, N, D, L, W, colour(P), g, up, fall, mat=mat) + (None,))
    face = lambda P: .55 + .75 * S(-.9, -.3, P[:, 1])                                # short round his eyes, long on his neck
    coat("Mane", O["Head"], crown, crown_flow, ((.088, (.55, .90), (.26, .38), (.14, .34), .25), (.092, (.70, 1.20), (.16, .27), (.34, .66), .35)), face)
    long = lambda P: 1 + .35 * S(-.6, -1.0, P[:, 1]) + .35 * S(-.1, .3, P[:, 1]) + .30 * S(8.2, 8.5, P[:, 2]) + .20 * S(.6, .9, np.abs(P[:, 0]))
    coat("Trunk", O["Torso"], ruff, ruff_flow, ((.150, (.55, .85), (.32, .44), (.08, .22), .25), (.150, (.60, 1.10), (.20, .32), (.24, .52), .40)), long)
    coat("HipFur", O["Torso"], loin, down, ((.12, (.40, .75), (.20, .30), (.08, .26), .40),), colour=dark)
    arm = lambda P: .60 + .45 * S(7.2, 7.9, P[:, 2])
    coat("LeftArmFur", O["LeftArm"], sleeve, down, ((.135, (.50, .80), (.24, .36), (.06, .22), .25), (.150, (.45, .90), (.14, .24), (.20, .42), .35)), arm, lambda P: np.where(P[:, 2] > 7.4, pale(P), dark(P)))
    coat("LeftLegFur", O["LeftLeg"], thigh, down, ((.15, (.30, .55), (.12, .20), (.12, .32), .30),), colour=dark)
    # the front edge of the wing and the part that lies on his back when it is folded
    for side, many in ((1, 380), (-1, 220)):                                         # outside, inside
        a = g.random(many * 3) ** 1.5 * 4.4
        b = g.random(many * 3) ** (1.2 if side > 0 else 2.2)
        k = g.random(many * 3) < np.clip(1.15 - b * (.35 + a * .55), 0, 1) * np.clip((4.4 - a) / 1.4, .1, 1)
        a, b = a[k][:many], b[k][:many]
        n = len(a)
        lead, trail = wings.spline(wings.LEAD, a), wings.spline(wings.TRAIL, a)
        b = np.maximum(b, .05)
        P = wings.studs(lead * (1 - b)[:, None] + trail * b[:, None], wings.Y0) + V(0, side * .07, 0)
        ahead = wings.studs(wings.spline(wings.LEAD, a + .1), wings.Y0) - wings.studs(lead, wings.Y0)
        N = unit(np.array([0, side, 0]) + np.array([0, 0, 1.0]) * np.clip(.6 - 5 * b, 0, 1)[:, None])
        D = unit(unit(ahead) * 1.0 + V(0, 0, -.55) + np.array([0, 0, .9]) * np.clip(.5 - 5 * b, 0, 1)[:, None])
        wf, wg = wings.tents(a, wings.NODE["F"]), wings.tents(a, wings.NODE["G"])
        w = {**{"LeftF%d" % i: wf[:, i] * (1 - b) for i in range(5)}, **{"LeftG%d" % i: wg[:, i] * b for i in range(5)}}
        ln = U((.50, 1.05), n) * (1.25 - .15 * a)
        made.setdefault("LeftWingFur", []).append(cards("tmp", P, N, D, ln, U((.18, .34), n), np.where(g.random(n) < .75, g.integers(0, 4, n), g.integers(4, 8, n)), g, U((.10, .40), n), .22, mat=mat) + ({q: np.repeat(v, 6) for q, v in w.items()},))
    return made


def fur_weights(name, root, along):
    x, y, z = root.T
    if name == "LeftArmFur":
        return arm_weights(root)
    if name == "LeftLegFur":
        return leg_weights(root)
    if name == "Mane":
        k = .45 * along * S(9.1, 8.6, z)
        return {"Head": 1 - k, "ManeFront": k * (y < -.45), "ManeBack": k * (y >= -.45)}
    w = torso_weights(root)
    if name == "HipFur":
        u = w["LowerTorso"] * (.2 + .8 * along) * .85
        w["LowerTorso"] = w["LowerTorso"] - u
        add(w, "ShirtFront", u * (y < -.2)), add(w, "ShirtBack", u * (y >= -.2))
        return w
    a = np.arctan2(x, -(y + .3))
    l, r = np.clip(np.sin(a), 0, 1) ** 2, np.clip(-np.sin(a), 0, 1) ** 2
    u = w["UpperTorso"] * along * .55
    w["UpperTorso"] = w["UpperTorso"] - u
    for n, v in (("LeftMane", l), ("RightMane", r), ("ManeFront", (1 - l - r) * (y < -.3)), ("ManeBack", (1 - l - r) * (y >= -.3))):
        add(w, n, u * v)
    return w


def main(out):
    bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
    paint(out, spec.SHEETS)
    coat, wing = material(out, "Fur", True), material(out, "Wing", True)
    g = np.random.default_rng(5)
    O = {n: bpy.data.objects[n] for n in spec.PARTS}
    coats, parts = grow(O, g, coat), {}
    one = lambda b: lambda P: {b: np.ones(len(P))}
    for n, f in (("Torso", torso_weights), ("LeftArm", arm_weights), ("LeftLeg", leg_weights), ("Head", one("Head")), ("Eyes", one("Head"))):
        o = O[n]
        o.data.uv_layers.active.name = "UVMap"
        dress(o, f(kit.coords(o)))
        parts[n] = o
    for name, layers in coats.items():
        for o, root, along, w in layers:
            dress(o, w or fur_weights(name, root, along))
        parts[name] = kit.join(name, [q[0] for q in layers])
    for n in ("Fore", "Hind"):
        o, w = wings.sheet(n, wing)
        dress(o, w)
        parts["Left" + n] = o
        o.name = "Left" + n
    for n in ("LeftArm", "LeftLeg", "LeftArmFur", "LeftLegFur", "LeftWingFur", "LeftFore", "LeftHind"):
        parts[n.replace("Left", "Right")] = flip_side(parts[n], n.replace("Left", "Right"))
    rig = armature(skeleton())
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
    made += [parts[n] for n in ("Head", "Eyes", "Mane", "Trunk", "HipFur") + tuple(s + n for s in ("Left", "Right") for n in ("ArmFur", "LegFur", "WingFur", "Fore", "Hind"))]
    export(out + "/Mothman.glb", made, rig)


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
