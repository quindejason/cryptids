"""The double's skeleton and the pieces the game needs.
  rig.py OUT : OUT/rigged.blend (whole parts, for posing) and OUT/Double.glb (textures inside)"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, body, spec
from body import SHOULDER, ELBOW, WRIST, HIP, KNEE, ANKLE, BALL, FINGERS
from sculpt import V
from rigging import S, add, chain, fingers, dress, both_sides, armature, bind, flip_side, cut, check, export
from render import paint

TOES = V(.72, -.78, .05)
ROOT, WAIST, NECK = (0, .62, spec.TALL), (0, .70, 4.60), (0, -.92, 6.33)


def skeleton():
    """name -> (parent, place)."""
    J = {
        "LowerTorso": (None, ROOT), "UpperTorso": ("LowerTorso", WAIST), "Head": ("UpperTorso", NECK),
        "LeftUpperLeg": ("LowerTorso", tuple(HIP)), "LeftLowerLeg": ("LeftUpperLeg", tuple(KNEE)), "LeftFoot": ("LeftLowerLeg", tuple(ANKLE)), "LeftToeBase": ("LeftFoot", tuple(BALL)),
        "LeftUpperArm": ("UpperTorso", tuple(SHOULDER)), "LeftLowerArm": ("LeftUpperArm", tuple(ELBOW)), "LeftHand": ("LeftLowerArm", tuple(WRIST)),
        "CapeBack": ("UpperTorso", (0, 1.10, 5.35)), "LeftCape": ("UpperTorso", (.62, .70, 5.35)),      # the empty skin hangs straight down, whatever the back does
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


def shroud_weights(P):
    x, y, z = P.T
    w, head = {}, neck(P)
    hang = S(5.75, 4.55, z) * S(.45, .75, y + .5 * S(5.0, 4.0, z))
    left = np.zeros(len(P))
    for s, k in (("Left", 1), ("Right", -1)):
        arm = S(.52, .98, x * k) * S(.62, .22, y) * S(5.0, 5.35, z) * (1 - head)                         # the torn half sleeve goes with the arm
        add(w, s + "UpperArm", arm * .92)
        left = left + arm * .92
    rest = (1 - left) * (1 - head)
    side = {s: S(.12, .70, x * k) for s, k in (("Left", 1), ("Right", -1))}
    for s in side:
        add(w, s + "Cape", rest * hang * side[s])
    add(w, "CapeBack", rest * hang * (1 - side["Left"] - side["Right"]))
    add(w, "UpperTorso", rest * (1 - hang))
    add(w, "Head", head)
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
    for n, f in (("Torso", torso_weights), ("Shroud", shroud_weights), ("LeftArm", arm_weights), ("LeftLeg", leg_weights), ("Head", lambda P: {"Head": np.ones(len(P))})):
        parts[n].data.uv_layers.active.name = "UVMap"
        dress(parts[n], f(kit.coords(parts[n])))
    for n in ("LeftArm", "LeftLeg"):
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
    made += [parts["Head"], parts["Shroud"]]
    export(out + "/%s.glb" % spec.NAME, made, rig)


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
