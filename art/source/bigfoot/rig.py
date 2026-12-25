"""Bigfoot's skeleton, his coat, and the pieces the game needs.
  rig.py OUT        : OUT/rigged.blend (whole parts, for posing) and OUT/Bigfoot.glb (textures inside)"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, body, spec
from body import SHOULDER, ELBOW, WRIST, HIP, KNEE, ANKLE, BALL, FINGERS, HINGE
from sculpt import V, noise
from rigging import S, add, unit, chain, fingers, dress, both_sides, armature, bind, flip_side, cut, check, export, scatter, cards
from render import paint, material

ROOT, WAIST, NECK = (0, .10, spec.TALL), (0, .10, 5.40), (0, .02, 8.12)


def skeleton():
    """name -> (parent, place)."""
    J = {
        "LowerTorso": (None, ROOT), "UpperTorso": ("LowerTorso", WAIST), "Head": ("UpperTorso", NECK), "Jaw": ("Head", tuple(HINGE)),
        "LeftUpperLeg": ("LowerTorso", tuple(HIP)), "LeftLowerLeg": ("LeftUpperLeg", tuple(KNEE)), "LeftFoot": ("LeftLowerLeg", tuple(ANKLE)), "LeftToeBase": ("LeftFoot", tuple(BALL)),
        "LeftUpperArm": ("UpperTorso", tuple(SHOULDER)), "LeftLowerArm": ("LeftUpperArm", tuple(ELBOW)), "LeftHand": ("LeftLowerArm", tuple(WRIST)),
        "Beard": ("Jaw", (0, -.95, 8.00)), "ManeFront": ("UpperTorso", (0, -.75, 7.85)), "ManeBack": ("UpperTorso", (0, .75, 8.20)), "LeftMane": ("UpperTorso", (1.05, .10, 7.95)),
        "ShirtFront": ("LowerTorso", (0, -.80, 4.55)), "ShirtBack": ("LowerTorso", (0, .95, 4.55)), "LeftFur": ("LowerTorso", (1.0, .10, 4.55)),
    }
    for n, (p, r) in FINGERS.items():
        if n != "Pinky":                                                        # the fifth finger shares the ring finger's bones
            for i in range(3):
                J["LeftHand%s%d" % (n, i + 1)] = ("LeftHand" if i == 0 else "LeftHand%s%d" % (n, i), p[i])
    return both_sides(J)


def torso_weights(P):
    x, y, z = P.T
    w = {}
    head = S(8.05, 8.60, z) * S(.80, .35, np.abs(x)) * .8
    low = 1 - S(5.00, 5.85, z)
    for s, k in (("Left", 1), ("Right", -1)):
        arm = S(.95, 1.50, x * k) * S(6.5, 7.2, z) * .62 * (1 - head)
        leg = S(4.85, 4.05, z) * S(.12, .55, x * k) * .78
        add(w, s + "UpperArm", arm * (1 - low))
        add(w, s + "UpperLeg", leg * low)
    a, l = w["LeftUpperArm"] + w["RightUpperArm"], w["LeftUpperLeg"] + w["RightUpperLeg"]
    add(w, "Head", head)
    add(w, "UpperTorso", (1 - low) * (1 - head) - a)
    add(w, "LowerTorso", low - l)
    return w


ARM = ([SHOULDER + (-.28, 0, .45), SHOULDER, ELBOW, WRIST, V(2.03, -.485, 3.40)], ["UpperTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand"], [.44, .34, .20])
LEG = ([HIP + (-.10, 0, .7), HIP, KNEE, ANKLE, BALL, BALL + (0, -.8, -.1)], ["LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToeBase"], [.42, .36, .28, .18])


def arm_weights(P):
    w = fingers(P, chain(P, *ARM), "LeftHand", {n: p for n, (p, r) in FINGERS.items()}, (.15, .23))
    for i in (1, 2, 3):
        add(w, "LeftHandRing%d" % i, w.pop("LeftHandPinky%d" % i))
    return w


def leg_weights(P):
    return chain(P, *LEG)


def head_weights(P):
    """The skin goes with the jaw below a line from the mouth to its hinge: a sharp line at the lips, a soft one on the cheeks."""
    x, y, z = P.T
    a = np.abs(x)
    front = np.interp(a, [0, .06, .135, .205, .236, .30], [-1.165, -1.160, -1.125, -1.05, -.965, -.88])
    line = np.where(y < -.925, body.lips(np.clip(x, -.24, .24), y) - .50 * np.clip(y - front, 0, .10), 8.146 + (np.clip(y, -.925, -.30) + .925) / .625 * (HINGE[2] - 8.146))
    soft = .004 + .055 * S(.225, .30, a) + .13 * S(-.93, -.45, y)
    jaw = S(soft, -soft, z - line) * S(-.16, -.42, y) * S(7.55, 7.85, z)
    neck = S(8.15, 7.65, z) * S(-.62, -.30, y) * (1 - jaw)
    return {"Jaw": jaw, "UpperTorso": neck, "Head": 1 - jaw - neck}


# ---------------------------------------------------------------- where fur grows and which way it lies
def trunk(P, n):
    x, y, z = P.T
    return 1 - .25 * S(-.3, -.7, y) * S(.7, .3, np.abs(x)) - .85 * S(.42, .18, np.abs(x)) * S(4.15, 3.95, z)


def trunk_flow(P, n):
    x, y, z = P.T
    out = np.sign(x) * S(0, .7, np.abs(x))
    top = S(7.5, 8.3, z)
    return np.stack([out * (.22 + .40 * top), .12 * np.sign(y) + .25 * S(.2, .8, y) * top, -1.0 + .25 * top], 1)


WIDE = lambda z: np.interp(z, [8.02, 8.10, 8.20, 8.45, 8.62, 8.80, 8.90], [.13, .20, .275, .325, .375, .385, .30])


def crest(P, n):
    """From his brow to the top of his head: this hair is swept up and back."""
    x, y, z = P.T
    return S(8.84, 8.88, z) * S(-.18, -.34, y) * S(.36, .30, np.abs(x))


def crest_flow(P, n):
    x, y, z = P.T
    return np.stack([np.sign(x) * S(.02, .22, np.abs(x)) * .75, np.full(len(P), .95), .80 - 1.2 * S(9.05, 9.35, z)], 1)


def crown(P, n):
    x, y, z = P.T
    a = np.abs(x)
    face = S(.03, -.03, a - WIDE(z)) * S(8.94, 8.90, z) * S(-.50, -.60, y)
    return (1 - face) * (1 - crest(P, n)) * S(7.75, 7.95, z) * (1 - S(8.12, 8.06, z) * S(-.45, -.60, y) * S(.30, .24, a)) * (1 - S(.35, .55, y) * S(8.1, 7.9, z))


def crown_flow(P, n):
    x, y, z = P.T
    k, o = S(8.75, 9.25, z), np.sign(x) * S(0, .20, np.abs(x))
    f = S(-.45, -.85, y)
    return np.stack([o * (.20 + .75 * k), .50 + .55 * k + .10 * f, -1.0 + .55 * k * (1 - .4 * np.abs(o)) + .55 * f * k], 1)


def chin(P, n):
    x, y, z = P.T
    return S(8.10, 8.04, z) * S(-.52, -.62, y) * S(.34, .29, np.abs(x))


def chin_flow(P, n):
    return np.stack([.25 * P[:, 0], np.full(len(P), -.02), -np.ones(len(P))], 1)


def sleeve(P, n):
    x, y, z = P.T
    a = np.abs(x)
    return S(3.95, 4.15, z + .35 * S(1.95, 2.15, a)) * S(8.1, 7.95, z) * S(1.02, 1.20, a)


def sleeve_flow(P, n):
    x, y, z = P.T
    low = S(5.6, 4.6, z)
    return np.stack([.30 * np.sign(x) * (1 - .4 * low), .30 * S(-.1, .3, y) - .10 * low, -np.ones_like(x)], 1)


def stocking(P, n):
    x, y, z = P.T
    return S(.50, .78, z - .18 * S(-.1, -.45, y)) * S(4.90, 4.72, z)


def stocking_flow(P, n):
    x, y, z = P.T
    foot = S(1.05, .70, z) * S(.05, -.25, y)
    return np.stack([.14 * np.sign(x) * np.ones_like(x), .14 * np.sign(y) - .9 * foot, -1 + .45 * foot], 1)


def clear(P, N, D, length, width, lift, fall):
    """False for a card that would hang over his face or his fingers."""
    T = unit(D - N * (D * N).sum(1, keepdims=True))
    d = unit(T * np.cos(lift * np.pi / 2)[:, None] + N * np.sin(lift * np.pi / 2)[:, None])
    p, ok = P.copy(), np.ones(len(P), bool)
    for i in range(8):
        r = width * .20
        x, y, z = p.T
        a = np.abs(x)
        face = (y < -.62) & (a - r < WIDE(z) - .015) & (z > 8.085) & (z < 8.90)
        ok &= ~(face | ((a > 1.45) & (z < 3.62) & (z > 2.45)) | (z < .16))
        d = unit(d + V(0, 0, -1.0) * (fall / 4))
        p = p + d * (length / 8)[:, None]
    return ok


def grow(O, g, mat):
    """The coat: name -> layers of (mesh, root, along)."""
    made = {}
    U = lambda a, n: g.uniform(a[0], a[1], n)

    def tint(P):
        """Dark in front and between his limbs, bleached on the outside, his shoulders and his crest."""
        x, y, z = P.T
        k = .22 + .30 * S(.7, 1.6, np.abs(x)) + .22 * S(-.2, .9, y) + .15 * S(7.6, 8.4, z)
        return np.clip(k * 7 + g.normal(0, 1.5, len(z)), 0, 7).round().astype(int)

    def coat(name, obs, dens, flow, layers, size=lambda P: 1.0):
        out = []
        for gap, ln, wd, lift, fall in layers:
            P, N = scatter(obs, dens, gap, g)
            n = len(P)
            m, D, up = size(P) * np.ones(n), flow(P, N), U(lift, n)
            L, W = U(ln, n) * m, U(wd, n) * np.sqrt(m)
            k = clear(P, N, D, L, W, up, fall)
            P, N, D, L, W, up = [v[k] for v in (P, N, D, L, W, up)]
            out.append(cards("tmp", P, N, D, L, W, tint(P), g, up, fall, mat=mat))
        made.setdefault(name, []).extend(out)

    long = lambda P: .62 + .45 * S(-.35, .3, P[:, 1]) + .18 * S(7.3, 7.9, P[:, 2]) + .12 * S(.5, 1.0, np.abs(P[:, 0]))         # short on his chest, so that its shape shows
    coat("Trunk", [O["Torso"]], trunk, trunk_flow, ((.172, (.58, .86), (.36, .50), (.03, .12), .16), (.200, (.62, 1.00), (.24, .36), (.10, .24), .32)), long)
    hang = lambda P: .58 + .62 * S(-.80, -.30, P[:, 1]) + .15 * S(8.9, 8.5, P[:, 2])
    coat("Mane", [O["Head"]], crown, crown_flow, ((.086, (.42, .66), (.19, .28), (.03, .12), .16), (.100, (.55, .90), (.15, .23), (.08, .22), .32)), hang)
    coat("Mane", [O["Head"]], crest, crest_flow, ((.070, (.30, .46), (.17, .25), (.00, .05), .03), (.090, (.34, .50), (.13, .20), (.03, .10), .05)))
    coat("Beard", [O["Head"]], chin, chin_flow, ((.060, (.24, .40), (.13, .20), (.03, .16), .25), (.070, (.28, .46), (.09, .14), (.15, .30), .30)))
    arm = lambda P: .78 + .28 * S(6.6, 5.4, P[:, 2]) * S(4.0, 4.8, P[:, 2]) + .15 * S(7.0, 7.6, P[:, 2]) - .45 * S(4.45, 3.7, P[:, 2])
    coat("LeftArmFur", [O["LeftArm"]], sleeve, sleeve_flow, ((.168, (.58, .84), (.34, .46), (.03, .12), .16), (.186, (.64, 1.00), (.24, .36), (.10, .26), .34)), arm)
    leg = lambda P: .80 - .15 * S(4.2, 4.6, P[:, 2]) + .18 * S(3.0, 2.0, P[:, 2]) - .38 * S(1.5, .7, P[:, 2])
    coat("LeftLegFur", [O["LeftLeg"]], stocking, stocking_flow, ((.168, (.56, .82), (.32, .44), (.04, .14), .16), (.186, (.62, .95), (.24, .35), (.12, .28), .34)), leg)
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
    if name == "Beard":
        k = .60 * along
        return {"Jaw": 1 - k, "Beard": k}
    if name == "Mane":
        w = head_weights(root)
        k = .55 * along * S(8.9, 8.3, z) * w["Head"]                                      # the ends lie on his shoulders and stay there
        w["Head"] = w["Head"] - k
        add(w, "UpperTorso", k)
        return w
    w = torso_weights(root)
    w = sway(w, "UpperTorso", root, along * S(6.6, 7.6, z), ("LeftMane", "RightMane", "ManeFront", "ManeBack"), .1, .50)
    return sway(w, "LowerTorso", root, along * S(5.2, 4.5, z), ("LeftFur", "RightFur", "ShirtFront", "ShirtBack"), .1, .60)


def main(out):
    bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
    paint(out, spec.SHEETS)
    coat = material(out, "Fur", True)
    g = np.random.default_rng(5)
    O = {n: bpy.data.objects[n] for n in spec.PARTS}
    coats, parts, J = grow(O, g, coat), {}, skeleton()
    one = lambda b: lambda P: {b: np.ones(len(P))}
    for n, f in (("Torso", torso_weights), ("LeftArm", arm_weights), ("LeftLeg", leg_weights), ("Head", head_weights), ("Upper", one("Head")), ("Lower", one("Jaw"))):
        o = O[n]
        o.data.uv_layers.active.name = "UVMap"
        dress(o, f(kit.coords(o)))
        parts[n] = o
    parts["Head"] = kit.join("Head", [parts["Head"], parts.pop("Upper"), parts.pop("Lower")])
    for name, layers in coats.items():
        for o, root, along in layers:
            dress(o, fur_weights(name, root, along))
        parts[name] = kit.join(name, [o for o, _, _ in layers])
    parts["Mane"] = kit.join("Mane", [parts["Mane"], parts.pop("Beard")])
    for n in ("LeftArm", "LeftArmFur", "LeftLeg", "LeftLegFur"):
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
    made += [parts[n] for n in ("Head", "Trunk", "Mane", "LeftArmFur", "RightArmFur", "LeftLegFur", "RightLegFur")]
    export(out + "/Bigfoot.glb", made, rig)


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
