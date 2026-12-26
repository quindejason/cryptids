"""The Yeti's skeleton, his frozen coat, and the pieces the game needs.
  rig.py OUT        : OUT/rigged.blend (whole parts, for posing) and OUT/Yeti.glb (textures inside)"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, body, spec, elder
from body import SHOULDER, ELBOW, WRIST, HIP, KNEE, ANKLE, BALL, FINGERS, HINGE, from_head, to_head
from sculpt import V, noise
from rigging import S, add, unit, chain, fingers, dress, both_sides, armature, bind, flip_side, cut, check, export, scatter, cards
from render import paint, material
OLD = elder.load("rig", body=body.B, spec=elder.load("spec"))                  # his skull is Bigfoot's, so where hair grows on it and how the jaw pulls the skin are too

ROOT, WAIST, NECK = (0, .10, spec.TALL), (0, .22, 5.45), (0, -1.25, 7.85)


def skeleton():
    """name -> (parent, place)."""
    J = {
        "LowerTorso": (None, ROOT), "UpperTorso": ("LowerTorso", WAIST), "Head": ("UpperTorso", NECK), "Jaw": ("Head", tuple(HINGE)),
        "LeftUpperLeg": ("LowerTorso", tuple(HIP)), "LeftLowerLeg": ("LeftUpperLeg", tuple(KNEE)), "LeftFoot": ("LeftLowerLeg", tuple(ANKLE)), "LeftToeBase": ("LeftFoot", tuple(BALL)),
        "LeftUpperArm": ("UpperTorso", tuple(SHOULDER)), "LeftLowerArm": ("LeftUpperArm", tuple(ELBOW)), "LeftHand": ("LeftLowerArm", tuple(WRIST)),
        "Beard": ("Jaw", (0, -2.45, 7.20)), "ManeFront": ("UpperTorso", (0, -1.45, 7.45)), "ManeBack": ("UpperTorso", (0, .55, 8.45)), "LeftMane": ("UpperTorso", (1.35, -.35, 8.05)),
        "ShirtFront": ("LowerTorso", (0, -.55, 4.65)), "ShirtBack": ("LowerTorso", (0, 1.35, 4.65)), "LeftFur": ("LowerTorso", (1.25, .40, 4.65)),
    }
    for n, (p, r) in FINGERS.items():
        if n != "Pinky":                                                        # the fifth finger shares the ring finger's bones
            for i in range(3):
                J["LeftHand%s%d" % (n, i + 1)] = ("LeftHand" if i == 0 else "LeftHand%s%d" % (n, i), tuple(p[i]))
    return both_sides(J)


def torso_weights(P):
    x, y, z = P.T
    w = {}
    head = S(-.85, -1.45, y) * S(7.55, 8.10, z) * S(1.0, .45, np.abs(x)) * .7
    low = 1 - S(5.00, 5.95, z)
    for s, k in (("Left", 1), ("Right", -1)):
        arm = S(1.10, 1.75, x * k) * S(6.6, 7.4, z) * .62 * (1 - head)
        leg = S(4.85, 3.95, z) * S(.18, .75, x * k) * .78
        add(w, s + "UpperArm", arm * (1 - low))
        add(w, s + "UpperLeg", leg * low)
    a, l = w["LeftUpperArm"] + w["RightUpperArm"], w["LeftUpperLeg"] + w["RightUpperLeg"]
    add(w, "Head", head * (1 - low))
    add(w, "UpperTorso", (1 - low) * (1 - head) - a)
    add(w, "LowerTorso", low - l)
    return w


ARM = ([SHOULDER + (-.35, 0, .55), SHOULDER, ELBOW, WRIST, WRIST + (.10, -.09, -.60)], ["UpperTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand"], [.54, .40, .24])
LEG = ([HIP + (-.10, 0, .7), HIP, KNEE, ANKLE, BALL, BALL + (0, -.8, -.1)], ["LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToeBase"], [.48, .42, .34, .22])


def arm_weights(P):
    w = fingers(P, chain(P, *ARM), "LeftHand", {n: list(p) + [body.claw(p, r)[0][-1]] for n, (p, r) in FINGERS.items()}, (.18, .27))   # to the tip of the claw: without that point the claws stayed with the palm when a finger bent (Brady, 26 Dec 2026)
    for i in (1, 2, 3):
        add(w, "LeftHandRing%d" % i, w.pop("LeftHandPinky%d" % i))
    return w


leg_weights = lambda P: chain(P, *LEG)
head_weights = lambda P: OLD.head_weights(from_head(P))


# ---------------------------------------------------------------- where fur grows and which way it lies
def trunk(P, n):
    x, y, z = P.T
    under = S(-1.05, -1.35, y) * S(7.75, 7.95, z) * S(.75, .5, np.abs(x))                                       # hidden behind his head
    return (1 - .85 * S(.50, .22, np.abs(x)) * S(4.05, 3.85, z)) * (1 - under)


def trunk_flow(P, n):
    x, y, z = P.T
    out = np.sign(x) * S(0, .8, np.abs(x))
    top = S(7.6, 8.5, z)
    return np.stack([out * (.22 + .55 * top), .12 * np.sign(y) + .70 * top, -1.0 + .55 * top], 1)


def on_skull(f, flow=False):
    return lambda P, n: f(from_head(P), n)


def sleeve(P, n):
    x, y, z = P.T
    a = np.abs(x)
    return S(3.42, 3.70, z + .30 * S(2.35, 2.65, a)) * S(1.05, 1.30, a)


def sleeve_flow(P, n):
    x, y, z = P.T
    low = S(5.4, 4.2, z)
    return np.stack([.34 * np.sign(x) * (1 - .3 * low), .30 * S(-.7, -.2, y) - .12 * low, -np.ones_like(x)], 1)


def stocking(P, n):
    x, y, z = P.T
    return S(.62, .92, z - .22 * S(.3, -.25, y)) * S(4.95, 4.72, z)


def stocking_flow(P, n):
    x, y, z = P.T
    foot = S(1.30, .85, z) * S(.45, .05, y)
    return np.stack([.16 * np.sign(x) * np.ones_like(x), .16 * np.sign(y - .4) - .9 * foot, -1 + .45 * foot], 1)


def clear(P, N, D, length, width, lift, fall):
    """False for a card that would hang over his face or his fingers."""
    T = unit(D - N * (D * N).sum(1, keepdims=True))
    d = unit(T * np.cos(lift * np.pi / 2)[:, None] + N * np.sin(lift * np.pi / 2)[:, None])
    p, ok = P.copy(), np.ones(len(P), bool)
    for i in range(8):
        r = width * .20
        x, y, z = p.T
        q = from_head(p)
        a = np.abs(q[:, 0])
        face = (q[:, 1] < -.62) & (a - r / 1.3 < OLD.WIDE(q[:, 2]) - .015) & (q[:, 2] > 8.085) & (q[:, 2] < 8.90)
        ok &= ~(face | ((np.abs(x) > 1.7) & (y < -.5) & (z < 3.30) & (z > 1.9)) | (z < .16))
        d = unit(d + V(0, 0, -1.0) * (np.broadcast_to(fall, (len(P),))[:, None] / 4))
        p = p + d * (length / 8)[:, None]
    return ok


def grow(O, g, mat):
    """The coat: name -> layers of (mesh, root, along)."""
    made = {}
    U = lambda a, n: g.uniform(a[0], a[1], n)

    def frost(P, N):
        """How frozen each place is: whatever snow falls on, whatever drags through it, and whatever the wind hits."""
        x, y, z = P.T
        h = from_head(P)
        top = S(.15, .80, N[:, 2]) * .50
        edge = .40 * S(1.7, 2.9, np.abs(x)) + .30 * S(2.0, .7, z) + .25 * S(7.9, 8.7, z)
        front = .16 * S(.2, 1.3, y)
        beard = .85 * S(8.12, 7.95, h[:, 2]) * S(-.5, -.75, h[:, 1])
        return np.clip(.22 + top * 1.3 + edge + front + beard + .12 * S(5.5, 3.5, z) + .80 * noise(x * 1.7, y * 1.7, z * 1.7, 9), 0, 1.1)

    def tint(P, N):
        k = frost(P, N)
        red = np.clip(1.0 + .7 * g.normal(0, 1, len(P)) + .5 * S(1, 2.4, np.abs(P[:, 0])), 0, 2)
        t = np.where(g.random(len(P)) < k * 1.05, 3 + np.clip(k * 3.6 + g.normal(0, .6, len(P)), 0, 3), red)
        return t.round().astype(int)

    def coat(name, obs, dens, flow, layers, size=lambda P: 1.0):
        out = []
        for gap, ln, wd, lift, fall in layers:
            P, N = scatter(obs, dens, gap, g)
            n = len(P)
            m, D, up = size(P) * np.ones(n), flow(P, N), U(lift, n)
            L, W = U(ln, n) * m, U(wd, n) * np.sqrt(m)
            flat = S(.25, .85, N[:, 2])                                                         # on top of him there is nowhere to fall to, so it stands up more
            up, drop = up + .03 * flat, fall * (1 - .50 * flat)
            k = clear(P, N, D, L, W, up, drop)
            P, N, D, L, W, up, drop = [v[k] for v in (P, N, D, L, W, up, drop)]
            out.append(cards("tmp", P, N, D, L, W, tint(P, N), g, up, drop, mat=mat))
        made.setdefault(name, []).extend(out)

    def hang(name, obs, dens, gap, ln, wd):
        """Icicles: straight down, whatever they hang from."""
        P, N = scatter(obs, dens, gap, g)
        k = (N[:, 2] < .35) & (g.random(len(P)) < .25 + frost(P, N))
        P, N = P[k], N[k]
        n = len(P)
        side = unit(N * V(1, 1, 0) + 1e-6)
        P = P + side * .17                                                                      # from the tips of the fur, not from the skin
        L, W, up = U(ln, n), U(wd, n), U((.0, .02), n)
        k = clear(P, side, np.tile(V(0, 0, -1.0), (n, 1)), L, W, up, 0)
        P, side, L, W, up = [v[k] for v in (P, side, L, W, up)]
        made[name].append(cards("tmp", P, side, np.tile(V(0, 0, -1.0), (len(P), 1)), L, W, np.full(len(P), 7), g, up, 0, mat=mat))

    long = lambda P: .74 + .34 * S(-.9, .2, P[:, 1]) + .22 * S(7.3, 8.1, P[:, 2]) + .12 * S(.6, 1.2, np.abs(P[:, 0])) + .28 * S(.7, .1, np.abs(P[:, 2] - 5.25))
    coat("Trunk", [O["Torso"]], trunk, trunk_flow, ((.205, (.70, 1.02), (.42, .58), (.03, .12), .16), (.235, (.76, 1.24), (.28, .42), (.12, .30), .32)), long)
    hang("Trunk", [O["Torso"]], lambda P, n: S(7.2, 6.9, P[:, 2]) * S(4.0, 4.3, P[:, 2]), .80, (.55, .95), (.20, .30))
    droop = lambda P: .62 + .70 * S(-.80, -.30, from_head(P)[:, 1]) + .15 * S(8.9, 8.5, from_head(P)[:, 2])
    flow = lambda f: (lambda P, n: f(from_head(P), n))
    coat("Mane", [O["Head"]], flow(OLD.crown), flow(OLD.crown_flow), ((.112, (.55, .86), (.25, .36), (.03, .12), .16), (.130, (.72, 1.20), (.20, .30), (.10, .28), .32)), droop)
    coat("Mane", [O["Head"]], flow(OLD.crest), flow(OLD.crest_flow), ((.092, (.38, .58), (.22, .32), (.00, .06), .03), (.115, (.44, .68), (.17, .26), (.05, .16), .05)))
    coat("Beard", [O["Head"]], flow(OLD.chin), flow(OLD.chin_flow), ((.078, (.44, .70), (.17, .26), (.03, .14), .20), (.090, (.56, .92), (.12, .19), (.12, .26), .25)))
    throat = lambda P, n: S(7.72, 7.55, P[:, 2]) * S(-1.0, -1.35, P[:, 1])                                       # his neck, down to where the chest begins
    coat("Beard", [O["Head"]], throat, lambda P, n: np.stack([.2 * P[:, 0], -.15 * np.ones(len(P)), -np.ones(len(P))], 1), ((.150, (.55, .85), (.26, .38), (.04, .14), .18),))
    hang("Beard", [O["Head"]], flow(OLD.chin), .15, (.45, .80), (.15, .22))
    arm = lambda P: .82 + .34 * S(6.6, 5.4, P[:, 2]) * S(3.6, 4.6, P[:, 2]) + .15 * S(7.0, 7.8, P[:, 2]) - .42 * S(4.30, 3.5, P[:, 2])
    coat("LeftArmFur", [O["LeftArm"]], sleeve, sleeve_flow, ((.205, (.70, 1.02), (.40, .56), (.03, .12), .16), (.228, (.78, 1.26), (.28, .42), (.12, .30), .34)), arm)
    hang("LeftArmFur", [O["LeftArm"]], lambda P, n: S(3.7, 3.9, P[:, 2]) * S(6.6, 6.2, P[:, 2]), .50, (.55, 1.0), (.20, .30))
    leg = lambda P: .84 - .15 * S(4.2, 4.6, P[:, 2]) + .20 * S(3.0, 2.0, P[:, 2]) - .36 * S(1.6, .8, P[:, 2])
    coat("LeftLegFur", [O["LeftLeg"]], stocking, stocking_flow, ((.205, (.68, .98), (.38, .53), (.04, .14), .16), (.228, (.76, 1.14), (.28, .42), (.14, .32), .34)), leg)
    hang("LeftLegFur", [O["LeftLeg"]], lambda P, n: S(1.5, 1.8, P[:, 2]) * S(4.0, 3.6, P[:, 2]), .85, (.45, .75), (.18, .26))
    return made


def sway(w, on, root, along, names, mid, most):
    """Gives the tips of the fur on one part to the loose bones round it: names = left, right, front, back."""
    return OLD.sway(w, on, root, along, names, mid, most)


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
        k = .55 * along * S(8.9, 8.3, from_head(root)[:, 2]) * w["Head"]
        w["Head"] = w["Head"] - k
        add(w, "UpperTorso", k)
        return w
    w = torso_weights(root)
    w = sway(w, "UpperTorso", root, along * S(6.6, 7.6, z), ("LeftMane", "RightMane", "ManeFront", "ManeBack"), -.3, .50)
    return sway(w, "LowerTorso", root, along * S(5.2, 4.5, z), ("LeftFur", "RightFur", "ShirtFront", "ShirtBack"), .4, .60)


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
    export(out + "/Yeti.glb", made, rig)


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
