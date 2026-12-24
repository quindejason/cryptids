"""The Wendigo's skeleton, fur, icicles, and the pieces the game needs.
  rig.py OUT        : OUT/rigged.blend (whole parts, for posing) and OUT/Wendigo.glb (20 pieces, textures inside)"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, body, spec
from body import W, SHOULDER, ELBOW, WRIST, HIP, KNEE, HOCK, FETLOCK, FINGERS
from sculpt import V, noise
from rigging import S, add, unit, chain, fingers, dress, both_sides, armature, bind, flip_side, cut, check, export, tufts, scatter, cards
from render import paint, material

HOOF = V(1.03, -.42, .0)
ROOT, WAIST, NECK = (0, .26, spec.TALL), (0, .24, 6.80), (0, -.72, 8.70)


def skeleton():
    """name -> (parent, place)."""
    J = {
        "LowerTorso": (None, ROOT), "UpperTorso": ("LowerTorso", WAIST), "Head": ("UpperTorso", NECK),
        "LeftUpperLeg": ("LowerTorso", tuple(HIP)), "LeftLowerLeg": ("LeftUpperLeg", tuple(KNEE)), "LeftFoot": ("LeftLowerLeg", tuple(HOCK)), "LeftToeBase": ("LeftFoot", tuple(FETLOCK)),
        "LeftUpperArm": ("UpperTorso", tuple(SHOULDER)), "LeftLowerArm": ("LeftUpperArm", tuple(ELBOW)), "LeftHand": ("LeftLowerArm", tuple(WRIST)),
        "Jaw": ("Head", tuple(W(0, .28, -.05))), "LeftEar": ("Head", (.30, -1.24, 9.09)),
        "ManeFront": ("UpperTorso", (0, -.66, 8.10)), "ManeBack": ("UpperTorso", (0, .40, 8.55)), "LeftMane": ("UpperTorso", (.62, -.10, 8.55)),
        "ShirtFront": ("LowerTorso", (0, .02, 6.05)),  # the coat on its hips moves like the hem of a shirt
        "ShirtBack": ("LowerTorso", (0, .68, 6.15)), "LeftFur": ("LowerTorso", (.44, .34, 6.20)),
    }
    for n, (p, r) in FINGERS.items():
        for i in range(3):
            J["LeftHand%s%d" % (n, i + 1)] = ("LeftHand" if i == 0 else "LeftHand%s%d" % (n, i), p[i])
    return both_sides(J)


def torso_weights(P):
    x, y, z = P.T
    w = {}
    head = S(-.52, -1.10, y + .35 * (z - 8.7)) * S(8.05, 8.45, z)
    low = 1 - S(6.45, 7.15, z)
    for s, k in (("Left", 1), ("Right", -1)):
        arm = S(.58, .96, x * k) * S(7.75, 8.10, z) * .55 * (1 - head)
        leg = S(6.15, 5.55, z) * S(.10, .36, x * k) * .75
        add(w, s + "UpperArm", arm * (1 - low))
        add(w, s + "UpperLeg", leg * low)
    a, l = w["LeftUpperArm"] + w["RightUpperArm"], w["LeftUpperLeg"] + w["RightUpperLeg"]
    add(w, "Head", head)
    add(w, "UpperTorso", (1 - low) * (1 - head) - a)
    add(w, "LowerTorso", low - l)
    return w


ARM = ([SHOULDER + (-.05, 0, .5), SHOULDER, ELBOW, WRIST, FINGERS["Middle"][0][0]], ["UpperTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand"], [.22, .20, .13])
LEG = ([HIP + (-.06, 0, .6), HIP, KNEE, HOCK, FETLOCK, HOOF], ["LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToeBase"], [.34, .22, .15, .10])


def arm_weights(P):
    return fingers(P, chain(P, *ARM), "LeftHand", {n: p for n, (p, r) in FINGERS.items()})


def leg_weights(P):
    return chain(P, *LEG)


def head_weights(P):
    x, y, z = P.T
    w = {}
    for s, k in (("Left", 1), ("Right", -1)):
        base, tip = V(.30, -1.24, 9.09), V(.655, -1.05, 9.345)
        t = (P * V(k, 1, 1) - base) @ (tip - base) / ((tip - base) @ (tip - base))
        add(w, s + "Ear", S(.0, .28, t) * (y > -1.36) * (x * k > .26) * (z > 9.0))
    add(w, "Head", 1 - w["LeftEar"] - w["RightEar"])
    return w


# ---------------------------------------------------------------- where fur grows and which way it lies
def mane(P, n):
    x, y, z = P.T
    a = np.abs(x)
    low = np.where(y < -.05, 8.12 + .06 * np.sin(x * 9) + .26 * S(.42, .72, a), 8.10 + .22 * S(.45, .05, a) + .12 * S(.5, .8, a))       # how far down it reaches: the shoulders stay bare
    d = S(-.05, .20, z - low)
    d *= np.where(y < -1.16, 0, 1)
    d *= np.where((y > .1) & (a < .12), 1.0 * (z > 8.45), 1)                                                         # the bare spine
    return d * np.where(z > 8.30, S(1.10, .98, a), S(.90, .74, a))


def mane_flow(P, n):
    x, y, z = P.T
    back = S(-1.3, -.2, y) * S(8.5, 8.9, z)
    return np.stack([.55 * np.sign(x) * S(0, .5, np.abs(x)) + .15 * x, .25 + .75 * back - .45 * (y < -.3) * (z < 8.5), -.95 + .35 * back], 1)


def hips(P, n):
    x, y, z = P.T
    a = np.abs(x)
    top = np.where(y < .15, 6.02 + .62 * S(.05, .46, a), 6.50 - .06 * S(.2, 0, a))
    low = np.where(y < .15, 5.35 + .30 * S(.1, .5, a), 5.15)
    return S(.03, -.07, z - top) * S(-.05, .15, z - low)


def hips_flow(P, n):
    x, y, z = P.T
    return np.stack([.18 * np.sign(x) * S(.1, .5, np.abs(x)), .10 * np.sign(y - .3), -np.ones_like(x)], 1)


def shins(P, n):
    x, y, z = P.T
    axis = np.interp(z, [.6, 1.0, 1.45, 2.0, 2.55, 3.0], [-.16, .02, .24, .47, .62, .80])
    behind = S(-.10, .06, y - axis)
    return S(.68, .95, z) * S(3.02, 2.80, z) * (.30 + .70 * behind)


def shins_flow(P, n):
    return np.stack([.05 * np.ones(len(P)), np.full(len(P), -.12), -np.ones(len(P))], 1)


def grow(obs, legs, g, mat):
    """The three coats: name -> (mesh, weights)."""
    made = {}
    tile = lambda n, k: np.where(g.random(n) < k, g.integers(4, 8, n), g.integers(0, 4, n))
    # mane: a deep dark coat underneath, then longer frosted points that stick out
    parts = []
    for gap, ln, wd, lift, fall, frost in ((.092, (.42, .66), (.26, .36), (.10, .26), .20, .25), (.100, (.46, .80), (.18, .28), (.28, .62), .28, .85)):
        P, N = scatter(obs, mane, gap, g)
        n = len(P)
        z, y, a = P[:, 2], P[:, 1], np.abs(P[:, 0])
        k = (1 - .45 * S(-.75, -1.12, y) * (z > 8.6)) * (1 + .25 * S(8.5, 7.9, z) * (y < 0))                               # short by the skull, long on the chest
        parts.append(cards("ManeA", P, N, mane_flow(P, N), g.uniform(*ln, n) * k, g.uniform(*wd, n), tile(n, frost), g, g.uniform(*lift, n), fall, mat=mat))
    made["Mane"] = parts
    parts = []
    for gap, ln, wd, lift, fall, frost in ((.110, (.62, 1.00), (.26, .36), (.05, .18), .30, .15), (.112, (.55, .95), (.18, .28), (.20, .46), .42, .62)):
        P, N = scatter(obs[:1] + legs, hips, gap, g)
        n = len(P)
        z, y, a = P[:, 2], P[:, 1], np.abs(P[:, 0])
        k = (.62 + .38 * S(6.6, 5.7, z)) * (1 + .30 * S(.30, .05, a) * (z < 6.0))                                          # longest in the middle, between the legs
        parts.append(cards("HipA", P, N, hips_flow(P, N), g.uniform(*ln, n) * k, g.uniform(*wd, n), tile(n, frost), g, g.uniform(*lift, n), fall, mat=mat))
    made["HipFur"] = parts
    parts = []
    for gap, ln, wd, lift, fall, frost in ((.082, (.30, .48), (.18, .26), (.08, .20), .25, .15), (.094, (.32, .56), (.14, .21), (.20, .46), .35, .60)):
        P, N = scatter(legs[:1], shins, gap, g)
        n = len(P)
        k = 1 - .35 * S(1.2, .8, P[:, 2])
        parts.append(cards("ShinA", P, N, shins_flow(P, N), g.uniform(*ln, n) * k, g.uniform(*wd, n), tile(n, frost), g, g.uniform(*lift, n), fall, mat=mat))
    made["LeftShinFur"] = parts
    return made


def fur_weights(name, root, along):
    x, y, z = root.T
    if name == "LeftShinFur":
        return leg_weights(root)
    if name == "Mane":
        w = torso_weights(root)
        sway = along * .75
        a = np.arctan2(x, -(y + .1))
        l, r = np.clip(np.sin(a), 0, 1) ** 2, np.clip(-np.sin(a), 0, 1) ** 2
        f, b = (1 - l - r) * (y < -.1), (1 - l - r) * (y >= -.1)
        u = w["UpperTorso"] * sway
        w["UpperTorso"] = w["UpperTorso"] * (1 - sway)
        for n, v in (("LeftMane", l), ("RightMane", r), ("ManeFront", f), ("ManeBack", b)):
            add(w, n, u * v)
        return w
    w = {}
    t = .25 + .75 * along                                                    # the hips' coat hangs from the hips and lies on the legs
    a = np.arctan2(x, -(y - .3))
    l, r = np.clip(np.sin(a), 0, 1) ** 2, np.clip(-np.sin(a), 0, 1) ** 2
    f, b = (1 - l - r) * (y < .3), (1 - l - r) * (y >= .3)
    t = t * S(6.45, 5.9, z)
    add(w, "LowerTorso", 1 - t)
    for n, v in (("LeftFur", l), ("RightFur", r), ("ShirtFront", f), ("ShirtBack", b)):
        add(w, n, t * v)
    return w


def ice(out, obs, g):
    """Icicles along the undersides of the antlers, and a few on the jaw."""
    u, v, _ = np.load(out + "/spot_ice.npy")
    made = {}
    for name, n, gap, ln in (("Antlers", 60, .07, (.09, .62)), ("Jaw", 9, .07, (.07, .24))):
        o = bpy.data.objects[name]
        under = (lambda P, N: S(-.62, -.85, N[:, 2]) * (P[:, 2] < 10.7) * (np.abs(P[:, 0]) > .55)) if name == "Antlers" else (lambda P, N: S(-.55, -.8, N[:, 2]) * (P[:, 1] < -1.45))
        P, N = scatter([o], under, gap, g, 20000)
        k = g.permutation(len(P))[:n]
        spots = []
        for p in P[k]:
            l = ln[0] + (ln[1] - ln[0]) * g.random() ** 2.2
            spots.append((p + V(0, 0, .03), p + V(g.normal(0, .008), g.normal(0, .008), -l), .009 + .018 * l, V(0, 0, 0), 2))
        made[name] = tufts(name + "Ice", spots, [(u + g.uniform(-.008, .008), v + g.uniform(-.008, .008)) for _ in spots], 4 / 1024)
        print(name, "icicles", len(spots))
    return made


def main(out):
    bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
    paint(out, spec.SHEETS)
    coat = material(out, "Fur", True)
    g = np.random.default_rng(5)
    J = skeleton()
    O = {n: bpy.data.objects[n] for n in spec.PARTS}
    O["RightLeg"], O["RightArm"] = kit.mirror(O["LeftLeg"], "tmpLeg"), kit.mirror(O["LeftArm"], "tmpArm")
    frozen = ice(out, None, g)
    coats = grow([O["Torso"], O["LeftArm"], O["RightArm"]], [O["LeftLeg"], O["RightLeg"]], g, coat)
    for n in ("RightLeg", "RightArm"):
        bpy.data.objects.remove(O.pop(n))
    parts = {}
    for n, f in (("Torso", torso_weights), ("LeftArm", arm_weights), ("LeftLeg", leg_weights), ("Head", head_weights), ("Jaw", lambda P: {"Jaw": np.ones(len(P))}), ("Antlers", lambda P: {"Head": np.ones(len(P))})):
        o = O[n]
        o.data.uv_layers.active.name = "UVMap"
        dress(o, f(kit.coords(o)))
        if n in frozen:
            t = frozen[n]
            t.data.materials.append(o.data.materials[0])
            dress(t, f(kit.coords(t)))
            o = kit.join(n, [o, t])
        parts[n] = o
    parts["Head"] = kit.join("Head", [parts["Head"], parts.pop("Jaw")])
    for name, layers in coats.items():
        for o, root, along in layers:
            dress(o, fur_weights(name, root, along))
        parts[name] = kit.join(name, [o for o, _, _ in layers])
    for n in ("LeftArm", "LeftLeg", "LeftShinFur"):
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
    made = [cut(parts["Torso"], "LowerTorso", lambda p: p[:, 2] < 6.80), cut(parts["Torso"], "UpperTorso", lambda p: p[:, 2] >= 6.80)]
    for s, k in (("Left", 1), ("Right", -1)):
        m = np.array([k, 1, 1])
        for i, n in ((1, "UpperArm"), (2, "LowerArm"), (3, "Hand")):
            made.append(cut(parts[s + "Arm"], s + n, lambda p, i=i: np.maximum(stretch(p * m, ARM), 1) == i))
        for i, n in ((1, "UpperLeg"), (2, "LowerLeg"), (3, "Foot")):
            made.append(cut(parts[s + "Leg"], s + n, lambda p, i=i: np.clip(stretch(p * m, LEG), 1, 3) == i))
    made += [parts[n] for n in ("Head", "Antlers", "Mane", "HipFur", "LeftShinFur", "RightShinFur")]
    export(out + "/Wendigo.glb", made, rig)


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
