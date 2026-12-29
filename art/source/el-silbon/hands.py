"""What the player who is El Silbón sees: his own arms, the edge of his hat, the neck of the sack.
  hands.py OUT look shots...   pictures, e.g. rest walk:.25 Swing:.45 Swing:.6 Whistle:1.4 Stunned Kill:1.2  (OUT/first_person.png)
  hands.py OUT lua             writes the same numbers for Cinema/Hands (OUT/ElSilbon.hands.luau, kept as scripts/.../Cinema/Views/ElSilbon.luau)

Places are in studs from the eye: x = right, y = up, z = behind (so -z is ahead), at the size he is modelled.
A hand = { wrist x y z,  way the fingers point x y z,  way the back of the hand looks x y z,  grip 0-1,  spread 0-1 }.
When it grips hard (above .7) the thumb folds over the fingers.
Cam = { up, left, tilt (degrees), right, up, back (studs) }: what the move does to the view itself."""
import sys, os, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
from motion import unit, smooth, mix, sample, ang, mat, slerp
from moves import SPEC

def tally(left, cam=(0, 0, 0), point=(.55, .30, -.78), face=(-.80, .10, -.58), grip=.8, dip=0.):
    """One moment of the counting (moves.py has the same moments for his body): the open sack hangs from his right fist, low on the right, and he looks
    down into it. The left hand is in it, low, so what he aims at stays free.
    Bag: the middle of the sack's mouth, and which way it opens."""
    return {"Left": left + point + face + (grip, 0), "Right": (1.22, -1.22 - dip, -1.62, .10, .87, .46, .706, .262, -.649, 1, 0), "Bag": (.62, -1.46 - dip, -2.17, -.14, .90, .40), "Cam": (cam[0], cam[1], cam[2], 0, 0, 0), "Brim": (cam[0] * 1.2, 0, 0),
            "Held": (1, 0, 0), "Lead": (1, 0, 0), "SackDir": (.1, -1, -.1)}   # as on his body: it comes off his shoulder and hangs from his fist before it opens


def beats():
    """His left hand stays in the sack: it goes from bone to bone in there and knocks on each (Brady, 27 Dec 2026: "he should open the sack and reach inside to
    count, not pull the bones out"). Every 1.6 s a knock, then the fingers open and feel for the next one."""
    out = []
    for i, (dx, dz, lean) in enumerate(((0, 0, .6), (.20, -.16, -.5), (.06, -.26, .9))):
        t, down = i * 1.6, dict(point=(.42, -.80, -.42), face=(-.62, .02, -.78))
        nx, nz = ((.20, -.16), (.06, -.26), (0, 0))[i]
        out += [
            (t, tally((.30 + dx, -1.40, -1.92 + dz), (-3.0, -2.2, lean), dip=.09, grip=.66, **down), "snap"),
            (t + .18, tally((.31 + dx, -1.31, -1.90 + dz), (-2.4, -2.2, lean), grip=.62, **down)),
            (t + .55, tally((.28 + dx, -1.16, -1.88 + dz), (-2.2, -2.0, lean * .5), grip=.22, **down)),
            (t + 1.05, tally((.26 + nx, -1.18, -1.90 + nz), (-2.4, -2.2, 0), grip=.18, **down)),
            (t + 1.38, tally((.29 + nx, -1.22, -1.91 + nz), (-2.6, -2.2, 0), grip=.45, **down)),
        ]
    return out + [(4.8,) + out[0][1:]]


VIEW = {
    "Eye": (0, 3.92, -.98),                 # in the body: from the root part
    "Height": 8.4, "Ahead": .9,             # where the camera is in the game: above the ground, and in front of the root part
    "Hat": (0, .66, .06),
    # The whole sack is in his view now (it used to be a cut-off neck), so where it lies decides how much of the picture it takes. Its neck is
    # in his fist (the first three numbers move it from there, studs) and it is turned around the fist (degrees) so that it leaves the picture
    # to the right, half way up: over his right shoulder, clear of the buttons at the lower right. Seen in Studio at 16:9 and as wide as a phone.
    # Turned less (10, 20, 0) it fills the lower right quarter; turned down (42, 0, -34, the old cut-off neck's numbers) it hangs in his face.
    # 27 Dec 2026, Brady: he "should be holding his sack in such a way that the person controlling him doesn't see some weird tendril of sack coming out of his hand
    # and instead just sees like the hand in the right of their screen". The fist is higher and closer now, and the neck goes straight back past the camera (50, 40, 0).
    # 28 Dec 2026, Brady: the sack "doesn't sit well in his hand". It lay a sixth of a stud beside his palm and across his fingers. Now his fist is turned so that the
    # neck goes through it (Cinema/Hands turns the neck with the fist) and leaves the picture at the right, behind him: no offset any more.
    "Sack": (0, 0, 0, 50, 40, 0),
    "Pole": (.9, -1, .35),                  # which way the elbows point
    "Extra": {"Hat": "Hat"}, "Holds": "Right", "Fist": (.83, 2.50 - 3.92, -.80 + .98),   # the parts that stay in sight, the hand that carries, where it is on the body
    "Glow": (150, 170, 205, .35, 6),
    "Call": {"Roar": "Whistle"},            # the game asks for a roar; he has no roar
    "Walk": {"swing": .20, "lift": .10, "side": .10, "bob": .16, "roll": .9, "stride": (5.4, .32)},
    # the free hand hangs open in front of him, the other one keeps the sack shut
    "Rest": {"Left": (-.74, -.98, -1.62, .30, -.42, -1, -.55, .80, -.30, .18, .25), "Right": (1.00, -.80, -1.37, -.20, .95, .23, .627, .305, -.717, 1, 0), "Cam": (0, 0, 0, 0, 0, 0), "Brim": (0, 0, 0), "Sack": (0, 0, 0, 50, 40, 0), "Bag": (.9, -2.6, -1.0, 0, 1, 0),
             "Held": (0, 0, 0), "Lead": (0, 0, 0), "Exact": (0, 0, 0), "SackDir": (.12, -.66, .74), "Sack1": (0, 0, 0)},   # Held: the whole sack hangs on his fist and points along SackDir; Lead and Exact as in moves.py
    "Bag": ("Sack", "Sack1"), "Keep": ("Sack", "SackInside"),   # the sack itself, the one on his body: it has its weight here too (Client/Sack) and opens for the counting
    "Run": {"Left": (-.70, -.80, -1.85, .20, -.02, -1, -.45, .90, .05, .05, .55), "Cam": (-3, 0, 0, 0, -.25, 0)},
    "Stunned": {"Left": (-.30, -.10, -1.20, .62, .62, -.30, .10, .30, -1, .05, .7), "Cam": (-14, 5, 9, 0, -.5, .2), "Brim": (-9, 0, 0)},
    "Acts": {
        "Swing": {"long": 2.1, "blendOut": .45, "keys": [
            (0, {}),
            (.20, {"Right": (1.05, -.25, -1.05, .10, .95, -.20, .30, .20, -.95, 1, 0), "Held": (1, 0, 0), "SackDir": (.40, .10, .90), "Sack1": (-22, 0, 0), "Left": (-.80, -.80, -1.60, .20, .10, -1, -.55, .80, -.10, .1, .6), "Cam": (1, -4, 0, 0, .05, .05)}),
            # his fist stays in the picture while he winds up (it was far out to the right, and the sack then came out of nowhere)
            (.52, {"Right": (1.30, .12, -1.00, .85, .35, .10, .20, .85, -.30, 1, 0), "Exact": (.5, 0, 0), "Held": (1, 0, 0), "SackDir": (.45, -.30, .85), "Sack1": (-70, 0, -10), "Left": (-.55, -.55, -1.95, .45, .15, -.90, -.30, .90, .05, .05, .9), "Cam": (2, -9, -4, 0, .1, .2), "Brim": (4, 0, 0)}),
            (.72, {"Right": (.45, -.42, -2.15, .084, -.745, -.662, .933, .292, -.21, 1, 0), "Exact": (1.6, 0, 0), "Held": (1, 0, 0), "SackDir": (.25, .02, -.95), "Sack1": (-84, 0, 14), "Left": (-1.5, -.9, -.7, -.5, -.3, -.6, -.5, .8, 0, .1, .8), "Cam": (-3, 6, 4, 0, -.2, -.35), "Brim": (-5, 0, 0)}, "snap"),
            (.86, {"Right": (-1.05, -.55, -1.55, -.208, -.63, -.749, .384, .651, -.655, 1, 0), "Exact": (1.6, 0, 0), "Held": (1, 0, 0), "SackDir": (-.96, -.10, -.20), "Sack1": (-84, 0, 16), "Left": (-1.7, -1.1, -.6, -.5, -.3, -.6, -.5, .8, 0, .1, .8), "Cam": (-4, 13, 6, 0, -.25, -.3), "Brim": (-4, 0, 0)}),
            (1.15, {"Right": (-.80, -1.05, -1.35, -.60, -.55, -.50, -.40, .80, -.20, 1, 0), "Lead": (.5, 0, 0), "Held": (1, 0, 0), "SackDir": (-.50, -.84, -.15), "Sack1": (-80, 0, -6), "Left": (-1.4, -1.2, -.7, -.4, -.3, -.8, -.5, .8, 0, .1, .6), "Cam": (-7, 9, 5, 0, -.35, -.2)}),
            # and home in one move, as in moves.py: it hangs, swings out past his right side, and lands on his back; the hand never lets go
            (1.42, {"Right": (.62, -1.50, -1.25, .05, -.55, -.80, .10, .85, -.40, 1, 0), "Lead": (.8, 0, 0), "Held": (1, 0, 0), "SackDir": (.35, -.93, -.05), "Sack1": (-70, 0, 0), "Left": (-1.0, -1.1, -1.1, 0, -.35, -1, -.5, .8, -.1, .1, .4), "Cam": (-4, 3, 2, 0, -.15, -.1)}),
            (1.62, {"Right": (1.05, -1.15, -1.35, .634, .732, -.249, .326, -.545, -.772, 1, 0), "Lead": (.9, 0, 0), "Held": (1, 0, 0), "SackDir": (.72, -.66, .20), "Sack1": (-50, 0, 0), "Cam": (-1, -2, -1, 0, -.05, 0)}),
            # over the shoulder it goes: his fist comes up to where it always is, and the sack lands on his back behind it. It is one sack all the way, nothing is swapped
            (1.80, {"Right": (1.00, -1.50, -1.17, -.20, .95, .23, .627, .305, -.717, 1, 0), "Lead": (.7, 0, 0), "Held": (.7, 0, 0), "SackDir": (.45, -.60, .66), "Sack1": (-20, 0, 0), "Cam": (-2, 0, 1, 0, -.12, .05)}),
            (2.1, {}),
        ]},
        # he lifts the brim with one finger, as if he greeted somebody, and whistles
        "Whistle": {"long": 3.6, "blendIn": .15, "blendOut": .4, "keys": [
            (0, {}),
            (.55, {"Left": (-.66, .06, -1.36, .42, .86, -.28, -.55, .15, .80, .30, .1), "Cam": (3, 0, 0, 0, 0, 0), "Brim": (3, 0, 0)}),
            (1.0, {"Left": (-.62, .16, -1.34, .42, .86, -.28, -.55, .15, .80, .34, .1), "Cam": (5, 0, 1.2, 0, .05, 0), "Brim": (9, 0, 0)}),
            (1.8, {"Left": (-.63, .13, -1.34, .42, .86, -.28, -.55, .15, .80, .34, .1), "Cam": (6, 0, -1.2, 0, .07, 0), "Brim": (8, 0, 0)}),
            (2.6, {"Left": (-.62, .16, -1.34, .42, .86, -.28, -.55, .15, .80, .34, .1), "Cam": (8, 0, 1.2, 0, .10, 0), "Brim": (10, 0, 0)}),
            (3.6, {}),
        ]},
    },
    "Counting": {"long": 4.8, "blendIn": .7, "blendOut": .6, "keys": beats()},
    "Down": {"Cam": (0, 0, 0, 0, -3.0, .2), "Brim": (-2, 0, 0)},           # on his knees over the sack
    # The Last Note. A hand on the collar, he bends down until the brim is a roof over both of them, and it goes black
    "Kill": [
        (0, {"Left": (-.35, -.35, -2.30, .20, -.10, -1, -.30, .95, 0, 0, 1), "Cam": (-6, 0, 0, 0, -.3, -.3)}),
        (.30, {"Left": (-.16, -.50, -2.55, .28, -.18, -1, -.35, .92, 0, .85, 0), "Cam": (-10, 0, 2, 0, -.6, -.5), "Brim": (-2, 0, 0)}, "snap"),
        (.95, {"Left": (-.14, -.62, -2.05, .28, -.05, -1, -.35, .92, .1, .92, 0), "Cam": (-13, 2, -2, 0, -1.5, -.7), "Brim": (-7, 0, 0)}),
        (1.55, {"Left": (-.12, -.72, -1.70, .28, .02, -1, -.35, .92, .1, .95, 0), "Cam": (-14, 0, 3, 0, -2.2, -.9), "Brim": (-13, 0, 0)}),
        (1.85, {"Left": (-.12, -.74, -1.60, .28, .02, -1, -.35, .92, .1, .95, 0), "Cam": (-14, 0, 3, 0, -2.4, -1), "Brim": (-60, 0, 0)}, "snap"),
        (2.0, {"Left": (-.12, -.74, -1.60, .28, .02, -1, -.35, .92, .1, .95, 0), "Cam": (-14, 0, 3, 0, -2.4, -1), "Brim": (-60, 0, 0)}),
    ],
}

import pulls_view                      # Pull, PullLow and Chill: where his left hand holds something it is the hand of the body
VIEW["Acts"].update(pulls_view.acts(VIEW))
import smash_view                      # what somebody pulled down in his way: ../tools/smash_view.py
VIEW["Acts"]["Smash"] = smash_view.act(VIEW, SPEC["Acts"]["Smash"], 5, "claw", right=1, sack=VIEW["Acts"]["Swing"]["keys"], wide=.30, brim=True)


def layers(q):
    """Which numbers hold at one moment of one move."""
    name, _, v = q.partition(":")
    v = float(v or 0)
    now = {k: np.array(VIEW["Rest"][k], float) for k in VIEW["Rest"]}

    def lay(a, b, k, w):
        for n in now:
            p, r = a.get(n), b.get(n)
            if p or r:
                p, r = np.array(p or VIEW["Rest"][n], float), np.array(r or VIEW["Rest"][n], float)
                now[n] = mix(now[n], mix(p, r, k), w)
    if name in ("walk", "run"):
        ph = v * 2 * math.pi
        if name == "run":
            lay(VIEW["Run"], VIEW["Run"], 0, 1)
        w = VIEW["Walk"]
        now["Left"][2] += w["swing"] * math.cos(ph)
        now["Left"][1] += w["lift"] * abs(math.cos(ph)) - .05
        now["Right"][1] += .03 * math.cos(2 * ph)
        now["Cam"][4] += w["bob"] * math.cos(2 * ph)
        now["Cam"][3] += .10 * math.sin(ph)
        now["Cam"][2] += w["roll"] * math.sin(ph)
    elif name == "Stunned":
        lay(VIEW["Stunned"], VIEW["Stunned"], 0, 1)
    elif name == "Kill":
        a, b, k = sample(VIEW["Kill"], v)
        lay(a, b, k, 1)
    elif name in ("Counting", "Down"):
        a, b, k = sample(VIEW["Counting"]["keys"], v)
        lay(a, b, k, 1)
    elif name != "rest":
        d = VIEW["Acts"][name]
        a, b, k = sample(d["keys"], v)
        lay(a, b, k, smooth(0, d.get("blendIn", .08), v) * (1 - smooth(d["long"] - d.get("blendOut", .2), d["long"], v)))
    return now


def frame(d, n):
    d = unit(np.array(d, float))
    n = np.array(n, float)
    n = unit(n - d * n.dot(d))
    return np.stack([d, n, np.cross(d, n)], 1)


def pose(B, now):
    """The body's joints, with its eye in the place where it rests: D for every part and bone."""
    B.D = {}
    B.set("Root", np.eye(3))
    B.set("Waist", np.eye(3))
    B.set("Neck", np.eye(3))
    for s in ("Left", "Right"):
        for j in ("Hip", "Knee", "Ankle"):
            B.set(s + j, np.eye(3))
    eye = np.array(VIEW["Eye"])
    for s, k in (("Left", -1), ("Right", 1)):
        h = now[s]
        pole = np.array(VIEW["Pole"]) * (k, 1, 1)
        r1, r2, low = B.solve((s + "Shoulder", s + "Elbow", s + "Wrist"), "UpperTorso", eye + h[:3], pole)
        B.set(s + "Shoulder", r1)
        B.set(s + "Elbow", r2)
        tip, root = np.array(B.bones[s + "HandMiddle3"][1]), np.array(B.bones[s + "HandMiddle1"][1])
        rest = frame(tip - root, (k, 0, 0))
        want = frame(h[3:6], h[6:9])
        B.set(s + "Wrist", low.T @ (want @ rest.T))
    turns = {}
    for s in ("Left", "Right"):
        side = 1 if s == "Left" else -1
        grip, fan = now[s][9], now[s][10]
        for n, c, w in (("Thumb", ((6, 45), (4, 35), (0, 30)), 0), ("Index", ((8 - 14 * fan, 62), (12, 58), (8, 40)), 13 * fan), ("Middle", ((10 - 16 * fan, 66), (14, 60), (8, 42)), 0), ("Ring", ((12 - 14 * fan, 70), (16, 62), (8, 42)), -13 * fan)):
            for i in range(3):
                turns["%sHand%s%d" % (s, n, i + 1)] = ang(w if i == 0 else 0, 0, mix(*c[i], grip) * side * (-.7 if n == "Thumb" else 1))
            if n == "Thumb":
                fold = smooth(.7, 1, grip)
                for i, (x, y) in enumerate(((-34, 62), (-26, 26), (-12, 34))):
                    turns["%sHandThumb%d" % (s, i + 1)] = turns["%sHandThumb%d" % (s, i + 1)] @ slerp(np.eye(3), ang(x, -y * side, 0), fold)
    for n in B.bones:
        B.bone(n, turns.get(n), None)


def lua():
    def v(x):
        if isinstance(x, dict):
            return "{ " + ", ".join("%s = %s" % (k, v(q)) for k, q in x.items()) + " }"
        if isinstance(x, str):
            return '"%s"' % x
        if isinstance(x, (tuple, list)):
            return "{ " + ", ".join(v(q) for q in x) + " }"
        return ("%.3f" % x).rstrip("0").rstrip(".")

    def key(k):
        d = [v(k[0]), v(k[1]) if k[1] else "{}"]
        return "{ " + ", ".join(d) + (", snap = true" if len(k) > 2 else "") + " }"
    out = []
    for k, x in VIEW.items():
        if k == "Kill":
            out.append("\tKill = {\n" + "".join("\t\t%s,\n" % key(q) for q in x) + "\t},")
        elif k == "Acts":
            out.append("\tActs = {")
            for n, a in x.items():
                out.append("\t\t%s = { long = %s, blendIn = %s, blendOut = %s, keys = {\n" % (n, v(a["long"]), v(a.get("blendIn", .08)), v(a.get("blendOut", .2))) + "".join("\t\t\t%s,\n" % key(q) for q in a["keys"]) + "\t\t} },")
            out.append("\t},")
        elif k == "Counting":
            out.append("\tCounting = { long = %s, blendIn = %s, blendOut = %s, keys = {\n" % (v(x["long"]), v(x["blendIn"]), v(x["blendOut"])) + "".join("\t\t%s,\n" % key(q) for q in x["keys"]) + "\t} },")
        elif isinstance(x, dict) and k in ("Rest", "Run", "Stunned", "Down"):
            out.append("\t%s = {\n" % k + "".join("\t\t%s = %s,\n" % (n, v(q)) for n, q in x.items()) + "\t},")
        else:
            out.append("\t%s = %s," % (k, v(x)))
    return "-- What El Silbón's hands do in his own view. Written by art/source/el-silbon/hands.py, which also explains the numbers.\nreturn {\n" + "\n".join(out) + "\n}\n"


def look(out, shots, wide=(960, 540)):
    import bpy, kit
    from mathutils import Matrix, Vector, Euler
    import act
    from act import body, put_all, C, CI
    bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
    rig = bpy.data.objects["Rig"]
    B = act.B0 = body()
    in_hand, in_sack = act.bones(os.environ.get("BONES", out + "/../bf/BoneKit.glb"))
    from rig import cut, NECK
    keep = {"SackOpen", "SackInside", "LeftArm", "RightArm", "LeftSleeve", "RightSleeve", "Hat", "Sack", cut(bpy.data.objects["Sack"], "SackNeck", NECK).name}
    for o in list(bpy.data.objects):
        if o.type == "MESH" and o.name not in keep and o.parent == rig:
            o.hide_render = True
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    w = sc.world = bpy.data.worlds.new("w")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value, bg.inputs[1].default_value = (.045, .065, .10, 1), 1
    sc.view_settings.view_transform = "Standard"
    for kind, at, power, color in (("AREA", (-5, 3, 19), 2600, (.62, .75, 1)), ("POINT", (5, -7, 10.5), 1100, (1, .66, .36))):
        l = bpy.data.lights.new("l", kind)
        l.energy, l.color = power, color
        if kind == "AREA":
            l.size = 5
        o = bpy.data.objects.new("l", l)
        o.location = at
        o.rotation_euler = (Vector((0, -3, 7)) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
        sc.collection.objects.link(o)

    def thing(kind, size, at, color):
        getattr(bpy.ops.mesh, "primitive_%s_add" % kind)(location=at)
        o = bpy.context.object
        o.scale = size
        m = bpy.data.materials.new("m")
        m.use_nodes = True
        b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        b.inputs["Base Color"].default_value = (*color, 1)
        b.inputs["Roughness"].default_value = .9
        o.data.materials.append(m)
        return o
    ground = VIEW["Eye"][1] + 6.05 - VIEW["Height"]
    thing("plane", (90, 90, 1), (0, 0, ground), (.05, .035, .025))
    man = [thing("cube", s, (x, 0, ground + z), (.12, .17, .28)) for s, x, z in (((.6, .6, .6), 0, 4.6), ((1, .5, 1), 0, 3), ((.45, .5, 1), -1.5, 3), ((.45, .5, 1), 1.5, 3), ((.48, .5, 1), -.5, 1), ((.48, .5, 1), .5, 1))]
    cam = bpy.data.objects.new("C", bpy.data.cameras.new("C"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.sensor_fit, cam.data.clip_start = "VERTICAL", .1
    cam.data.angle = math.radians(70)
    pics = []
    for q in shots:
        size = wide
        if q.startswith("tall-"):
            q, size = q[5:], (300, 540)
        now = layers(q)
        narrow = min(1, max(.52, size[0] / size[1] / 1.25))              # on an upright phone the hands come closer together
        for s in ("Left", "Right"):
            now[s][0] *= narrow
            now[s][1] -= (1 - narrow) * .4
        pose(B, now)
        shift = {"Hat": mat(None, VIEW["Hat"]), "Sack": mat(None, np.array(VIEW["Rest"]["Right"][:3]) * (narrow, 1, 1) - (0, (1 - narrow) * .4, 0) + VIEW["Eye"] - np.array((.83, 2.50, -.80)) + np.array(VIEW["Sack"][:3]))}
        for n in ("Hat", "HatFront", "HatBack", "HatLeft", "HatRight"):
            p = np.array(VIEW["Eye"]) + (0, .3, .4)
            B.D[n] = shift["Hat"] @ mat(p=p) @ mat(ang(now["Brim"][0])) @ mat(p=-p)
        for n in ("Sack1", "Sack2", "Sack3", "SackTail"):
            B.D[n] = shift["Sack"]
        whole = bool(now["Held"][0] > .01)
        if whole:
            turns = {}
            B.spec = SPEC
            B.sack(lambda n, base: now.get(n, base), turns)
            for n in ("Sack0", "Sack1", "Sack2", "Sack3", "SackTail", "SackFatLeft", "SackFatRight", "SackFatFront", "SackFatBack"):
                B.bone(n, *(turns.get(n) or ((ang(*now["Sack1"]), None) if n == "Sack1" else (None, None))))
        name, _, at = q.partition(":")
        counts = name == "Counting"
        if counts:
            B.spec = SPEC
            turns, bag = {}, now["Bag"]
            B.sack(lambda n, base: {"Mouth": np.array(VIEW["Eye"]) + bag[:3] * (narrow, 1, 1) - (0, (1 - narrow) * .4, 0), "MouthDir": bag[3:]}.get(n, base), turns)
            B.bone("Open", *turns["Open"])
        else:
            B.D["Open"] = np.eye(4)
        every, shown = SPEC["Counting"]["every"], SPEC["Counting"]["shown"]
        act.put_bones(B.D, in_hand, in_sack, int(float(at) / every) % 3 if counts and shown[0] < float(at) % every < shown[1] else -1, counts, .82)
        for n in ("SackOpen", "SackInside"):
            bpy.data.objects[n].hide_render = not counts
        bpy.data.objects["Sack"].hide_render, bpy.data.objects["SackNeck"].hide_render = not whole, whole or counts
        put_all(rig, B.D)
        e = np.array(VIEW["Eye"])
        b = (CI @ np.append(e, 1))[:3]
        cam.location = b
        cam.rotation_euler = Euler((math.radians(90), 0, math.radians(180)))
        # the man stands 5 studs away, or in the grip; the view's own tilt moves him instead of the hands
        c = now["Cam"]
        far = 2.9 if q.startswith("Kill") else 6.5
        for o, (s, x, z) in zip(man, (((.6, .6, .6), 0, 4.6), ((1, .5, 1), 0, 3), ((.45, .5, 1), -1.5, 3), ((.45, .5, 1), 1.5, 3), ((.48, .5, 1), -.5, 1), ((.48, .5, 1), .5, 1))):
            o.matrix_world = Matrix.Translation(b) @ Euler((math.radians(c[0]), 0, 0)).to_matrix().to_4x4() @ Matrix.Rotation(math.radians(-c[1]), 4, "Z") @ Matrix.Rotation(math.radians(c[2]), 4, "Y") @ Matrix.Translation((x + c[3], -far - c[5], ground + z - b[2] - c[4])) @ Matrix.Diagonal((*s, 1))
        sc.render.resolution_x, sc.render.resolution_y = size
        sc.render.filepath = out + "/_h.png"
        bpy.ops.render.render(write_still=True)
        pics.append(kit.load(out + "/_h.png")[:, :, :3])
    cols, rows, row, used = 3, [], [], 0
    for p in pics:
        if used + p.shape[1] > cols * wide[0]:
            rows.append(row)
            row, used = [], 0
        row.append(p)
        used += p.shape[1]
    rows.append(row)
    full = []
    for r in rows:
        a = np.concatenate(r, 1)
        full.append(np.pad(a, ((0, 0), (0, cols * wide[0] - a.shape[1]), (0, 0))))
    kit.save(out + "/first_person.png", np.concatenate(full, 0))


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    if a[1] == "lua":
        open(a[0] + "/ElSilbon.hands.luau", "w", newline="\n", encoding="utf-8").write(lua())
    else:
        look(a[0], a[2:] or ["rest", "walk:0", "run:.5", "Swing:.42", "Swing:.60", "Swing:.78", "Whistle:1", "Whistle:2.6", "Stunned", "Kill:.3", "Kill:.95", "Kill:1.7", "tall-rest", "tall-Swing:.6"])
