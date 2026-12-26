"""The Skinwalker's skeleton, hair, and the pieces the game needs.
  rig.py OUT : OUT/rigged.blend (whole parts, for posing) and OUT/Double.glb (textures inside)"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, body, spec
from body import SHOULDER, ELBOW, WRIST, HIP, KNEE, ANKLE, BALL, FINGERS
from sculpt import V, noise
from rigging import S, add, chain, fingers, dress, both_sides, armature, bind, flip_side, cut, check, export, scatter, cards
from render import paint, material

TOES = V(.76, -.36, .05)
ROOT, WAIST, NECK = (0, .62, spec.TALL), (0, .70, 4.60), (0, -.92, 6.33)


def skeleton():
    """name -> (parent, place)."""
    J = {
        "LowerTorso": (None, ROOT), "UpperTorso": ("LowerTorso", WAIST), "Head": ("UpperTorso", NECK),
        "LeftUpperLeg": ("LowerTorso", tuple(HIP)), "LeftLowerLeg": ("LeftUpperLeg", tuple(KNEE)), "LeftFoot": ("LeftLowerLeg", tuple(ANKLE)), "LeftToeBase": ("LeftFoot", tuple(BALL)),
        "LeftUpperArm": ("UpperTorso", tuple(SHOULDER)), "LeftLowerArm": ("LeftUpperArm", tuple(ELBOW)), "LeftHand": ("LeftLowerArm", tuple(WRIST)),
        "Jaw": ("Head", tuple(body.JAW)), "ManeBack": ("UpperTorso", (0, .62, 6.05)), "LeftMane": ("UpperTorso", (.55, .10, 6.30)), "HeadMane": ("Head", (0, -1.86, 7.20)),
    }
    for n, (p, r) in FINGERS.items():
        for i in range(3):
            J["LeftHand%s%d" % (n, i + 1)] = ("LeftHand" if i == 0 else "LeftHand%s%d" % (n, i), p[i])
    return both_sides(J)


def neck(P):
    """How much of a place goes with the head: from the root of the neck to the skull."""
    return S(-.35, -1.45, P[:, 1]) * S(5.55, 5.95, P[:, 2])


def torso_weights(P):
    x, y, z = P.T
    w, head, low = {}, neck(P), 1 - S(4.25, 5.00, z)
    for s, k in (("Left", 1), ("Right", -1)):
        add(w, s + "UpperArm", S(.55, .98, x * k) * S(5.6, 5.95, z) * .60 * (1 - head) * (1 - low))
        add(w, s + "UpperLeg", S(3.95, 3.35, z) * S(.08, .34, x * k) * .70 * low)
    a, l = w["LeftUpperArm"] + w["RightUpperArm"], w["LeftUpperLeg"] + w["RightUpperLeg"]
    add(w, "Head", head)
    add(w, "UpperTorso", (1 - low) * (1 - head) - a)
    add(w, "LowerTorso", low - l)
    return w


# ---------------------------------------------------------------- hair: long and lank, down the spine and over the face
def scalp(P, n):
    a, b, c = body._local(*P.T)
    edge = np.hypot(a / .345, (c + .07) / np.where(c < -.07, .74, .47))
    brow = (b < .02) & (np.abs(a) < .24) & (c > 0)                    # nearly nothing over the eyes: they have to show
    return ((edge > .97) | (b > .06)) * S(-.25, -.02, c + .35 * S(0, .3, b)) * np.where(brow, .05, 1.0)


def scalp_flow(P, n):
    a, b, c = body._local(*P.T)
    return np.stack([1.1 * np.sign(a + .02) * S(0, .2, np.abs(a)) + .5 * a, -.35 * S(.1, -.1, b) + .55 * S(.1, .35, b), -.9 + 0 * a], 1)


def ridge(P, n):
    x, y, z = P.T
    a = np.abs(x)
    wide = np.interp(z, [3.6, 4.4, 5.2, 5.9, 6.3, 6.6], [.14, .20, .26, .60, .95, .95])
    back = S(-.10, .30, n[:, 1] + .9 * np.clip(n[:, 2], 0, 1))
    return S(wide + .06, wide - .10, a) * back * (y > np.interp(z, [3.6, 4.6, 5.4, 6.0], [.45, .62, .45, -1.8])) * (y > -1.80) * (z > 3.6)


def ridge_flow(P, n):
    x, y, z = P.T
    neck = S(-.2, -.7, y)
    return np.stack([.9 * np.sign(x) * S(0, .25, np.abs(x)) * (.35 + .65 * neck), .35 + .25 * neck, -np.ones_like(x)], 1)


def sleeve(P, n):
    x, y, z = P.T
    return S(1.95, 2.5, z) * S(4.9, 3.9, z) * S(-.1, .45, n[:, 1]) + .8 * S(5.3, 5.9, z) * S(-.35, .2, n[:, 1] + n[:, 0] * .6)


def stocking(P, n):
    x, y, z = P.T
    return S(1.15, 1.5, z) * S(3.95, 3.5, z) * S(-.35, .35, n[:, 1] + .35 * n[:, 0])


def grow(O, g, mat):
    made = {}
    def coat(name, obs, dens, flow, layers, size=lambda P: 1):
        got = []
        for gap, ln, wd, lift, fall in layers:
            P, N = scatter(obs, dens, gap, g)
            m = len(P)
            got.append(cards(name + "A", P, N, flow(P, N), g.uniform(*ln, m) * size(P), g.uniform(*wd, m), g.integers(0, 8, m), g, g.uniform(*lift, m), fall, steps=3, twist=24, mat=mat))
        o = kit.join(name, [q[0] for q in got])
        made[name] = o, np.concatenate([q[1] for q in got]), np.concatenate([q[2] for q in got])
        print(name, kit.tris(o))
    right = kit.mirror(O["LeftArm"], "tmpArm")
    down = lambda P, N: np.stack([0 * P[:, 0], np.full(len(P), .15), -np.ones(len(P))], 1)
    coat("Scalp", [O["Head"]], scalp, scalp_flow, ((.075, (.55, 1.05), (.20, .30), (.04, .14), .22), (.085, (.80, 1.45), (.14, .22), (.08, .26), .30)))
    coat("Mane", [O["Torso"]], ridge, ridge_flow, ((.115, (.60, 1.05), (.26, .38), (.05, .18), .28), (.125, (.95, 1.75), (.20, .30), (.14, .40), .36)), lambda P: np.interp(P[:, 2], [3.6, 4.4, 5.4, 6.2], [.55, .75, 1, 1]) * np.interp(-P[:, 1], [.3, 1.6], [1, .75]))
    crown = lambda P, N: S(.55, .85, N[:, 2]) * (np.abs(P[:, 0]) < .34) * scalp(P, N) * (body._local(*P.T)[1] > .0)
    coat("Crown", [O["Head"]], crown, lambda P, N: np.stack([P[:, 0] * 1.2, np.where(g.random(len(P)) < .35, -1., 1.) * 1.0, 0 * P[:, 0]], 1), ((.050, (.45, .85), (.18, .28), (.02, .08), .30),))
    nape = lambda P, N: S(.35, .7, N[:, 2]) * (np.abs(P[:, 0]) < .55) * (P[:, 1] > -1.95) * (P[:, 1] < .5) * (P[:, 2] > 5.8)
    coat("Nape", [O["Torso"]], nape, lambda P, N: np.stack([P[:, 0] * 1.6, np.ones(len(P)), 0 * P[:, 0]], 1), ((.090, (.50, .95), (.24, .34), (.03, .12), .30),))
    for a, b in (("Scalp", "Crown"), ("Mane", "Nape")):
        (o, r, l), (p, s, m) = made[a], made.pop(b)
        made[a] = kit.join(a, [o, p]), np.concatenate([r, s]), np.concatenate([l, m])
    coat("LeftArmHair", [O["LeftArm"]], sleeve, down, ((.105, (.40, .75), (.15, .23), (.05, .20), .30), (.130, (.55, 1.00), (.12, .18), (.16, .38), .40)))
    coat("LeftLegHair", [O["LeftLeg"]], stocking, down, ((.105, (.40, .70), (.18, .26), (.04, .16), .28), (.130, (.50, .90), (.14, .20), (.12, .32), .38)))
    bpy.data.objects.remove(right)
    return made


def hair_weights(name, root, along):
    if name == "LeftArmHair":
        return arm_weights(root)
    if name == "LeftLegHair":
        return leg_weights(root)
    if name == "Scalp":
        w = {}
        add(w, "HeadMane", along * .85)
        add(w, "Head", 1 - along * .85)
        return w
    w, x = torso_weights(root), root[:, 0]
    sway = along * .85
    l, r = S(.05, .55, x), S(.05, .55, -x)
    u = w["UpperTorso"] * sway
    w["UpperTorso"] = w["UpperTorso"] * (1 - sway)
    for n, v in (("LeftMane", l), ("RightMane", r), ("ManeBack", 1 - l - r)):
        add(w, n, u * v)
    return w


PALM = V(1.39, -.80, 1.36)
ARM = ([SHOULDER + (-.08, 0, .4), SHOULDER, ELBOW, WRIST, PALM], ["UpperTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand"], [.20, .20, .11])
LEG = ([HIP + (-.06, 0, .6), HIP, KNEE, ANKLE, BALL, TOES], ["LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToeBase"], [.28, .22, .12, .08])


def arm_weights(P):
    return fingers(P, chain(P, *ARM), "LeftHand", {n: p for n, (p, r) in FINGERS.items()}, (.10, .16))


def leg_weights(P):
    return chain(P, *LEG)


def main(out):
    bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
    paint(out, spec.SHEETS)
    parts = {n: bpy.data.objects[n] for n in spec.PARTS}
    coats = grow(parts, np.random.default_rng(8), material(out, "Fur", True))
    for n, f in (("Torso", torso_weights), ("LeftArm", arm_weights), ("LeftLeg", leg_weights), ("Head", lambda P: {"Head": np.ones(len(P))}), ("Jaw", lambda P: {"Jaw": np.ones(len(P))})):
        parts[n].data.uv_layers.active.name = "UVMap"
        dress(parts[n], f(kit.coords(parts[n])))
    parts["Head"] = kit.join("Head", [parts["Head"], parts.pop("Jaw")])
    for name, (o, root, along) in coats.items():
        dress(o, hair_weights(name, root, along))
        parts[name] = o
    for n in ("LeftArm", "LeftLeg", "LeftArmHair", "LeftLegHair"):
        parts[n.replace("Left", "Right")] = flip_side(parts[n], n.replace("Left", "Right"))
    rig = armature(skeleton())
    for o in parts.values():
        bind(o, rig)
    print("triangles", sum(kit.tris(o) for o in parts.values()))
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
    made += [parts[n] for n in ("Head", "Mane", "Scalp", "LeftArmHair", "RightArmHair", "LeftLegHair", "RightLegHair")]
    export(out + "/%s.glb" % spec.NAME, made, rig)


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
