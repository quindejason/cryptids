"""The second Skinwalker's skeleton and weights.
  rig.py -- OUT    OUT/rigged.blend : Head, Body, Eyes, Teeth on `Rig`, bones along the limbs, IK handles for hands and feet (influence 0 until you want them)
Roblox's own part names carry the body; Spine, Neck1 and the clavicles sit between them, fingers, toes, jaw and eyes hang under them."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, body, spec
from body import SHOULDER, ELBOW, WRIST, PALM, HIP, KNEE, ANKLE, BALL, FINGERS, HEAD, EYE
from sculpt import V
from rigging import S, add, chain, fingers, dress, both_sides, bind, check
from render import paint

TIP = V(.66, -.95, .06)
ROOT, SPINE1, CHEST, NECK1, SKULL, TOP = V(0, .18, spec.TALL), V(0, .12, 5.35), V(0, .24, 6.25), V(0, .28, 7.66), V(0, -.42, 8.36), V(0, -.86, 9.35)
CLAV = V(.16, .02, 7.52)
JAW = HEAD + V(0, .02, -.13)
EYEB = HEAD + V(*EYE)


def skeleton():
    """name -> (parent, place)"""
    J = {
        "LowerTorso": (None, ROOT), "Spine": ("LowerTorso", SPINE1), "UpperTorso": ("Spine", CHEST), "Neck1": ("UpperTorso", NECK1), "Head": ("Neck1", SKULL),
        "Jaw": ("Head", JAW), "LeftEye": ("Head", EYEB), "LeftClavicle": ("UpperTorso", CLAV),
        "LeftUpperArm": ("LeftClavicle", SHOULDER), "LeftLowerArm": ("LeftUpperArm", ELBOW), "LeftHand": ("LeftLowerArm", WRIST),
        "LeftUpperLeg": ("LowerTorso", HIP), "LeftLowerLeg": ("LeftUpperLeg", KNEE), "LeftFoot": ("LeftLowerLeg", ANKLE), "LeftToeBase": ("LeftFoot", BALL)}
    for n, (p, r) in FINGERS.items():
        for i in range(3):
            J["LeftHand%s%d" % (n, i + 1)] = ("LeftHand" if i == 0 else "LeftHand%s%d" % (n, i), V(*p[i]))
    return both_sides({k: (p, tuple(map(float, h))) for k, (p, h) in J.items()})


def ends():
    """Where each bone points."""
    E = {"LowerTorso": SPINE1, "Spine": CHEST, "UpperTorso": NECK1, "Neck1": SKULL, "Head": TOP, "Jaw": HEAD + V(0, -.34, -.44), "LeftEye": EYEB + V(0, -.25, 0), "LeftClavicle": SHOULDER,
         "LeftUpperArm": ELBOW, "LeftLowerArm": WRIST, "LeftHand": PALM, "LeftUpperLeg": KNEE, "LeftLowerLeg": ANKLE, "LeftFoot": BALL, "LeftToeBase": TIP}
    for n, (p, r) in FINGERS.items():
        for i in range(3):
            E["LeftHand%s%d" % (n, i + 1)] = V(*p[i + 1])
    for n in list(E):
        if n.startswith("Left"):
            E["Right" + n[4:]] = E[n] * V(-1, 1, 1)
    return E


def trunk(P):
    """The middle line, head and neck included."""
    z = P[:, 2]
    w = {}
    a, b = S(4.95, 5.70, z), S(5.75, 6.70, z)
    t = (P - NECK1) @ (SKULL - NECK1) / ((SKULL - NECK1) @ (SKULL - NECK1))
    n = S(-.18, .30, t) * S(.75, .45, np.abs(P[:, 0]))
    h = S(.62, 1.12, t)
    add(w, "LowerTorso", 1 - a)
    add(w, "Spine", a * (1 - b))
    add(w, "UpperTorso", a * b * (1 - n))
    add(w, "Neck1", a * b * n * (1 - h))
    add(w, "Head", a * b * n * h)
    return w


ARM = ([SHOULDER, ELBOW, WRIST, PALM], ["LeftUpperArm", "LeftLowerArm", "LeftHand"], [.20, .13])
LEG = ([HIP, KNEE, ANKLE, BALL, TIP], ["LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "LeftToeBase"], [.22, .13, .09])


def half(P):
    """The left half of the body."""
    x, y, z = P.T
    w = trunk(P)
    d = V(.62, 0, -.42) / np.linalg.norm(V(.62, 0, -.42))
    out = S(-.46, .52, (P - SHOULDER) @ d + .06) * S(5.9, 6.6, z + 1.2 * (x - .75)) * S(.56, 1.18, x)           # arm
    out = np.maximum(out, S(1.44, 1.62, x) * (z > 1.3))
    cla = S(.18, .95, x) * S(6.45, 7.25, z) * S(8.25, 7.85, z) * .92
    leg = S(4.72, 4.02, z + .55 * np.abs(y - .2) * (y < .2) - .22 * (x - .3)) * S(.0, .20, x) * (out < .5)
    leg = np.where((z < 3.9) & (x < 1.25), 1, leg)
    leg = np.where(out > .5, 0, leg)
    r = {}
    for n, v in w.items():
        add(r, n, v * (1 - cla) * (1 - out) * (1 - leg))
    add(r, "LeftClavicle", cla * (1 - out) * (1 - leg))
    for n, v in fingers(P, chain(P, *ARM), "LeftHand", {n: p for n, (p, q) in FINGERS.items()}, (.085, .13)).items():
        add(r, n, v * out)
    for n, v in chain(P, *LEG).items():
        add(r, n, v * leg * (1 - out))
    return r


def face(P):
    w = trunk(P)
    a, b, c = body.local(P)
    line = np.clip(body.LIP + .010 + (b + .30) * .62, body.LIP, -.10)
    j = S(.030, -.045, c - line) * S(.10, -.10, b) * S(-.66, -.47, c)
    add(w, "Jaw", w["Head"] * j)
    w["Head"] = w["Head"] * (1 - j)
    return w


def armature(J, E):
    a = bpy.data.armatures.new("Rig")
    ob = bpy.data.objects.new("Rig", a)
    bpy.context.scene.collection.objects.link(ob)
    kit.only(ob)
    bpy.ops.object.mode_set(mode="EDIT")
    for n, (p, h) in J.items():
        b = a.edit_bones.new(n)
        b.head, b.tail = tuple(h), tuple(E[n])
        b.use_deform = True
    for n, (p, h) in J.items():
        if p:
            a.edit_bones[n].parent = a.edit_bones[p]
    for side, k in (("Left", 1), ("Right", -1)):                                    # handles: nothing of the skin hangs on them
        for n, at in (("Hand", WRIST), ("Foot", ANKLE), ("Elbow", ELBOW + V(.1, 1.6, 0)), ("Knee", KNEE + V(0, -1.8, 0))):
            b = a.edit_bones.new("IK_%s%s" % (side, n))
            q = at * V(k, 1, 1)
            b.head, b.tail, b.use_deform = tuple(q), tuple(q + V(0, 0, .35)), False
    bpy.ops.object.mode_set(mode="POSE")
    for side in ("Left", "Right"):
        for bone, goal in (("LowerArm", "Hand"), ("LowerLeg", "Foot")):
            c = ob.pose.bones[side + bone].constraints.new("IK")
            c.target, c.subtarget, c.chain_count, c.influence = ob, "IK_%s%s" % (side, goal), 2, 0
    bpy.ops.object.mode_set(mode="OBJECT")
    a.display_type = "STICK"
    return ob


def main(out):
    bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
    paint(out, spec.SHEETS)
    for m in bpy.data.materials:
        for n in (m.node_tree.nodes if m.node_tree else ()):
            if n.type == "BSDF_PRINCIPLED":                                         # the blood in it carries some light on
                n.inputs["Subsurface Weight"].default_value = .10
                n.inputs["Subsurface Radius"].default_value = (.12, .045, .025)
    O = {n: bpy.data.objects[n] for n in spec.PARTS}
    for o in O.values():
        o.data.uv_layers.active.name = "UVMap"
    dress(O["Body"], half(kit.coords(O["Body"])))
    r = kit.mirror(O["Body"], "Right")
    for g in r.vertex_groups:
        if g.name.startswith("Left"):
            g.name = "Right" + g.name[4:]
    O["Body"] = kit.join("Body", [O["Body"], r])
    kit.only(O["Body"])
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=.0012)
    bpy.ops.object.mode_set(mode="OBJECT")
    O["Body"].data.shade_smooth()
    dress(O["Head"], face(kit.coords(O["Head"])))
    P = kit.coords(O["Eyes"])
    dress(O["Eyes"], {"LeftEye": (P[:, 0] > 0) * 1., "RightEye": (P[:, 0] <= 0) * 1.})
    c = body.local(kit.coords(O["Teeth"]))[2] - body.LIP + .010
    dress(O["Teeth"], {"Head": (c > 0) * 1., "Jaw": (c <= 0) * 1.})
    rig = armature(skeleton(), ends())
    for o in O.values():
        bind(o, rig)
    print("triangles", {n: kit.tris(o) for n, o in O.items()}, sum(kit.tris(o) for o in O.values()), "bones", len(rig.data.bones))
    check(O)
    bpy.ops.file.pack_all()
    bpy.ops.wm.save_as_mainfile(filepath=out + "/rigged.blend")


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
