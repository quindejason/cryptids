"""How El Silbón carries himself, and everything he does. The same tables go into the game (moves_out.py writes them).
Angles as in Shared/Moves: x tips back (+) or forward (-), y turns left (+), z rolls; arms +x forward and up, +z outwards, mirrored.
New here: Step = { out, forward, turned out } in studs for a planted foot, Knees = { how far they point out }, Carry = { 1 while the right hand
holds the sack }, Lips = { pushed out }, Hat and HatSlip = the hat on his head, Brim = { front, back, sides }, Sack1-3 and SackTail,
Dig = where the free hand is in the sack, Fist = how far the hand that holds the sack has moved.
Long = { how much longer the sack is than it is made, how much wider its mouth }, Gulp = { where, how thick }: the bulge that goes down in it,
from 0, its mouth, to 1, its bottom. Exact = 1 in the finisher too: the bag has to lie where the move wants it. Left to its weight it caught
on his right knee and folded up, from 5 of 13 beginnings.
"""
import numpy as np


UPRIGHT, FACING = (.45, .06, -.86), (-.85, -.28, -.45)       # his left hand around an upright bone: fingers to the right, their backs to whoever looks at him


def facing(d, n):
    """The turn that points the right hand's fingers along d with the back of the hand towards n (Roblox axes)."""
    d = np.array(d, float) / np.linalg.norm(d)
    n = np.array(n, float)
    n = n - d * n.dot(d)
    n /= np.linalg.norm(n)
    t = np.cross(n, d)
    new = np.stack([d, n, t], 1)
    d0, n0 = np.array([.05, -.99, -.10]), np.array([1., 0, 0])                         # at rest: fingers down, back of the hand out
    d0 /= np.linalg.norm(d0)
    n0 = n0 - d0 * n0.dot(d0)
    n0 /= np.linalg.norm(n0)
    old = np.stack([d0, n0, np.cross(n0, d0)], 1)
    return new @ old.T


def tally(hand, dip=0., head=(-6, 0, 0), waist=(-27, 0, 0), grip=.8, point=UPRIGHT, face=FACING):
    """One moment of the counting while he walks: tall and thin, the open sack hangs from his right fist beside him, and his left hand feels
    from bone to bone in it. Dig: his left wrist, seen from the middle of the sack's mouth.
    The sack opens by itself in the last part of the way down (Client/Sack): it comes off his shoulder first."""
    return {"Carry": (0, 0, 0), "Held": (1, 0, 0), "Lead": (1, 0, 0), "SackDir": (.1, -1, -.1), "Mouth": (1.05, -1.0 - dip, -1.75), "MouthDir": (-.28, 1, .05), "Rim": (.75, .35, .55), "RightWrist": (20, 0, 0), "RightHand": (.95, 0, 0),
            "Dig": hand, "LeftPoint": point, "LeftFace": face, "LeftHand": (grip, 0, 0), "Hips": (-9, 0, 0), "Waist": waist, "Head": head, "Shift": (0, -.02, .03), "Brim": (7, 0, 0)}


def low(hand, dip=0., head=(-2, 0, 0), waist=(-30, 0, 0), grip=.8, point=UPRIGHT, face=FACING):
    """The same moment when he stands still: down on his heels, knees wide, the sack on the ground between them. His face stays in sight."""
    return {"Hips": (-12, 0, 0), "Waist": waist, "Head": head, "Shift": (0, -.50, .10), "Knees": (.75, 0, 0), "LeftStep": (.7, .5, 24), "RightStep": (.7, .2, 26),
            "Mouth": (.55, -3.15 - dip, -2.35), "MouthDir": (-.12, 1, .10), "Rim": (.95, .30, .55), "Dig": hand, "LeftPoint": point, "LeftFace": face, "LeftHand": (grip, 0, 0), "Brim": (9, 0, 0)}


def beats(f, up, side):
    """Three bones. Every 1.6 s his hand knocks on one in the sack (the click), opens, feels for the next one and closes on it. It never comes out: he counts what
    is in there (Brady, 27 Dec 2026: "he should open the sack and reach inside to count, not pull the bones out"). side: which way his head leans.
    up is where the wrist was when he still took them out. It is kept for the hand's way in and out (Client/Motion blends from there)."""
    out, at = [], ((-.16, .10), (.12, -.14), (-.02, -.26))
    for i, ((dx, dz), tilt) in enumerate(zip(at, (4, -3, 6))):
        t, (nx, nz) = i * 1.6, at[(i + 1) % 3]
        down = dict(point=(.30, -1, -.18), face=(-.35, -.05, -1))
        look = (-24, -14 * side, tilt)
        out += [
            (t, f((dx, -.34, dz), .16, look, grip=.66, **down), "snap"),
            (t + .18, f((dx + .02, -.22, dz), .02, (-21, -14 * side, tilt), grip=.62, **down)),
            (t + .55, f((dx, -.02, dz), 0, (-20, -13 * side, tilt * .5), grip=.22, **down)),
            (t + 1.05, f((nx, -.04, nz), 0, (-22, -14 * side, 0), grip=.18, **down)),
            (t + 1.38, f((nx, -.10, nz), 0, (-23, -14 * side, 0), grip=.45, **down)),
        ]
    return out + [(4.8,) + out[0][1:]]


# what every moment of the kill has in common: the right arm off the shoulder with the sack in its fist
DOWN = {"Carry": (0, 0, 0), "RightElbow": (14, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0), "LeftElbow": (16, 0, 0), "LeftWrist": (0, 0, 0), "LeftHand": (.1, .7, 0),
        "Mouth": (1.75, -4.85, -2.75), "MouthDir": (-.574, .12, -.819)}
# The open sack lies past his right knee, 35 degrees off straight ahead (28 Dec 2026): between his knees there was only room for 2.7 studs of it. So he turns to it.
KNEEL = {"Hips": (-24, -5, 0), "Waist": (-50, -20, 0), "Head": (-20, 14, 0), "Shift": (0, -.53, .10), "Knees": (.5, 0, 0), "LeftStep": (.35, 1.0, 18), "RightStep": (.35, -1.0, 14)}
ANKLE, STUFF = (.5, -2.45, .1), (.3, 2.0, .4)          # he pulls at the ankle; then his hand stays at the mouth while they go past it


def lies(far, y, roll=0., feet=0.):
    """Where someone is who lies in line with the open sack, feet first: far = from its mouth to their middle (studs, + in it), y their height, roll = how far they are rolled over,
    feet = how much he has lifted them by the ankle."""
    x, z = -DOWN["MouthDir"][0], -DOWN["MouthDir"][2]
    return ((round(DOWN["Mouth"][0] + x * far, 3), y, round(DOWN["Mouth"][2] + z * far, 3)), (round(-.82 * roll - x * feet, 3), 1, round(.57 * roll - z * feet, 3)),
            (round(-x + .82 * roll, 3), round(.07 - feet, 3), round(-z - .57 * roll, 3)))


def home(**more):
    """The sack back over his shoulder in one move: it hangs from his fist, swings out past his right side, and the hand comes up in front of
    the shoulder, never over his head. It lands on his back, and he gives a little under the weight."""
    arm = {"RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0)}
    return [(t, dict(k, **arm, **more)) for t, k in (
        (.27, {"Lead": (.8, 0, 0), "Hips": (-14, 8, 0), "Waist": (-30, 6, 0), "Head": (-10, -4, 0), "Shift": (0, -.08, -.02), "Carry": (0, 0, 0), "Held": (1, 0, 0), "SackDir": (.35, -.93, -.05), "Sack1": (-70, 0, 0), "RightShoulder": (34, 0, 14), "RightElbow": (24, 0, 0), "LeftShoulder": (4, 0, 22), "LeftElbow": (20, 0, 0)}),
        (.47, {"Lead": (.9, 0, 0), "Hips": (-8, -4, 0), "Waist": (-18, -14, 0), "Head": (-10, 6, 0), "Shift": (0, -.05, 0), "Carry": (.35, 0, 0), "Held": (1, 0, 0), "SackDir": (.90, -.42, .20), "Sack1": (-50, 0, 0), "RightShoulder": (52, 0, 16), "RightElbow": (70, 0, 0), "LeftShoulder": (10, 0, 14), "LeftElbow": (16, 0, 0)}),
        (.72, {"Lead": (.7, 0, 0), "Hips": (-5, -2, 0), "Waist": (-15, -5, 0), "Head": (-10, 2, 0), "Shift": (0, -.05, .02), "Carry": (1, 0, 0), "Held": (.35, 0, 0), "SackDir": (.55, .05, .85), "Sack1": (-14, 0, 0)}),
        (.82, {"Hips": (-4, 0, 0), "Waist": (-15, 0, 0), "Shift": (0, -.06, .02), "Carry": (1, 0, 0), "Held": (0, 0, 0), "Sack1": (6, 0, 0)}))]


def bag():
    """His sack as Client/Sack and motion.py want it, in the game's axes. fist = where his fist has it (the bone Sack0), bottom = its lowest point as built, radii = how thick it is around its five
    points, loose and stiff = how it follows (Client/Heft), knot = from his fist to where it is tied, short = how long the open sack is, of the shut one,
    at and open = how far down its two rings of bones sit and how wide they open, RimA and RimB = which way the sack runs there, then which way each of
    its eight bones points."""
    from sack import rings, axes, AT, OPEN
    C = np.array([[-1, 0, 0], [0, 0, 1], [0, 1, 0]], float)
    out = {"fist": (.58, 2.95, -.62), "bottom": (1.16, .25, .97), "radii": (.12, .30, .62, .92, .72), "loose": 11, "stiff": .72, "knot": .466, "short": .74, "at": AT, "open": OPEN}
    r = rings()
    for n, a in axes().items():
        out[n] = tuple(np.concatenate([C @ a] + [C @ r["%s%d" % (n, j)][2] for j in range(8)]).round(4))
    return out


SPEC = {
    "bag": bag(),
    "pace": 1.0, "runs": (.7, 1.6), "stride": (5.4, .32), "stance": .34, "lift": (.07, .12), "crouch": .004, "hunch": 17, "runLean": 13, "load": (4, -5), "turnLead": 5, "killIn": .32, "bob": 0, "sway": .016,
    "heft": {"drop": .004, "surge": .003, "chest": 1.0, "roll": .7, "head": .6, "arm": 1.4, "lag": .10, "idle": 1.0, "sack": 3},
    "hipTurn": 5, "chestTurn": 4, "hipRoll": 2.5, "kneeOut": .14, "wide": .82, "breath": (.17, 1.1), "headPitch": -9, "headLoose": 0, "grip": .32, "rock": 1.4,
    "arms": {"shoulder": (2, 0, 2), "elbow": (5, 0, 0), "wrist": (0, 0, 0), "hang": .85, "walk": 12, "run": 17, "pump": 5, "loose": (.25, 11, .14)},
    "habit": {"every": (2.6, 6.5), "turn": 16, "nod": 2, "tilt": 5, "speed": 1.7},
    "jaw": {"shut": 0, "wide": 24, "rest": 0.02, "pant": 0.0},
    "carry": {"Right": {"at": (.83, 2.50, -.80), "pole": (.55, -1, .10), "turn": facing((-.78, .58, -.10), (.10, .10, -1)), "grip": .95}},
    "Stunned": {
        "Hips": (-16, 0, 0), "Waist": (-30, 10, 0), "Head": (-34, 8, 16), "Shift": (0, -.10, .03), "Knees": (.35, 0, 0),
        "Carry": (1, 0, 0), "Held": (0, 0, 0),  # one arm over his eyes, the other never lets go of the sack
        "LeftShoulder": (104, 0, 40), "LeftElbow": (128, 0, -18), "LeftWrist": (-10, 0, 0), "LeftHand": (.05, .5, 0), "Hat": (-16, 0, -20), "HatSlip": (.10, -.05, -.10), "Sack1": (0, 0, 14), "Jaw": (.75, 0, 0),
    },
    "Poses": {
        # in the glass bay: too tall for it, bent under the frame
        "Still": {"Hips": (-3, 0, 0), "Waist": (-8, 0, 0), "Head": (-20, 0, 0)},
        "Loom": {"Hips": (-14, 0, 0), "Waist": (-30, 6, 0), "Head": (4, 0, -9), "Shift": (0, -.07, .05), "LeftShoulder": (52, 0, 6), "LeftElbow": (24, 0, 0), "LeftWrist": (22, 0, 0), "LeftHand": (.05, .8, 0),
                 "Lips": (1, 0, 0), "Jaw": (.12, 0, 0), "Brim": (6, 0, 0)},
        "Lunge": {"Hips": (-26, 0, 0), "Waist": (-46, 0, 0), "Head": (10, 0, 12), "Shift": (0, -.10, .10), "LeftShoulder": (96, 0, 16), "LeftElbow": (10, 0, 0), "LeftWrist": (32, 0, 0), "LeftHand": (0, 1, 0),
                  "Jaw": (1, 0, 0), "Brim": (12, 0, 0)},
        # folds down on a doorstep, knees beside his ears, and counts what is in the sack
        "Count": {"rooted": True, "Hips": (-16, 0, 0), "Waist": (-34, -14, 0), "Head": (-30, -30, 0), "Shift": (0, -.60, .13), "Knees": (.55, 0, 0), "LeftStep": (.10, .10, 14), "RightStep": (.10, .10, 14),
                  "LeftShoulder": (44, 0, -30), "LeftElbow": (56, 0, 0), "LeftWrist": (10, 0, 0), "LeftHand": (.35, .2, 0), "Sack1": (6, 0, -8), "Sack2": (14, 0, 0)},
    },
    "Acts": {
        # The sack: off the shoulder and far back (the bones clack), then round flat at the height of a head, and it pulls him along.
        # Whoever crouches once he has begun is under it. Held = the sack hangs on his fist, SackDir = where it points.
        "Swing": {"low": 26, "long": 2.1, "blendIn": .10, "blendOut": .45, "hit": .72, "keys": [
            (0, {}),
            (.20, {"Hips": (-4, -10, 0), "Waist": (-6, -22, 0), "Head": (-8, 6, 0), "Carry": (0, 0, 0), "RightShoulder": (96, 0, 34), "RightElbow": (74, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0),
                   "Held": (1, 0, 0), "SackDir": (.40, .10, .90), "Sack1": (-22, 0, 0), "LeftShoulder": (26, 0, 14), "LeftElbow": (18, 0, 0), "LeftHand": (.1, .6, 0)}),
            (.52, {"Exact": (.5, 0, 0), "Hips": (-12, -26, 0), "Waist": (-22, -50, -4), "Head": (-10, 16, 0), "Shift": (.02, -.05, .05), "Carry": (0, 0, 0), "RightShoulder": (62, 0, 78), "RightElbow": (16, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0),
                   "Held": (1, 0, 0), "SackDir": (.45, -.30, .85), "Sack1": (-70, 0, -10), "Sack2": (0, 0, -8), "LeftShoulder": (62, 0, 10), "LeftElbow": (20, 0, 0), "LeftHand": (.05, .9, 0), "LeftStep": (.1, .7, 6), "RightStep": (.2, -.5, 24)}),
            (.72, {"Exact": (1.6, 0, 0), "Hips": (-26, 16, 0), "Waist": (-46, 22, 4), "Head": (-6, -8, 0), "Shift": (0, -.12, -.06), "Carry": (0, 0, 0), "RightShoulder": (120, 0, 24), "RightElbow": (6, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0),
                   "Held": (1, 0, 0), "SackDir": (.35, .02, -.92), "Sack1": (-84, 0, 14), "Sack2": (0, 0, 10), "LeftShoulder": (-24, 0, 34), "LeftElbow": (24, 0, 0), "LeftHand": (.1, .8, 0), "LeftStep": (.1, .9, 6), "RightStep": (.2, -.6, 24)}, "snap"),
            (.86, {"Exact": (1.6, 0, 0), "Hips": (-27, 32, 0), "Waist": (-48, 46, 6), "Head": (-8, -20, 0), "Shift": (-.03, -.13, -.06), "Carry": (0, 0, 0), "RightShoulder": (104, 0, -18), "RightElbow": (14, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0),
                   "Held": (1, 0, 0), "SackDir": (-.96, -.12, -.10), "Sack1": (-84, 0, 16), "Sack2": (0, 0, 12), "LeftShoulder": (-40, 0, 40), "LeftElbow": (30, 0, 0), "LeftHand": (.1, .8, 0), "LeftStep": (.1, .9, 6), "RightStep": (.2, -.6, 24)}),
            (1.15, {"Lead": (.5, 0, 0), "Hips": (-24, 28, 0), "Waist": (-46, 38, 8), "Head": (-10, -14, 0), "Shift": (-.03, -.15, -.05), "Carry": (0, 0, 0), "RightShoulder": (52, 0, -22), "RightElbow": (12, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0),
                   "Held": (1, 0, 0), "SackDir": (-.55, -.80, .10), "Sack1": (-80, 0, -6), "Sack2": (0, 0, -6), "LeftShoulder": (-16, 0, 40), "LeftElbow": (30, 0, 0), "LeftHand": (.1, .6, 0), "LeftStep": (.1, .9, 6), "RightStep": (.2, -.6, 24)}),
        ] + [(1.15 + t, k) for t, k in home()] + [
            (2.1, {}),
        ]},
        # seven notes; the body leans into each, and only the mouth comes out of the hat's shadow
        "Whistle": {"long": 3.6, "blendIn": .15, "blendOut": .4, "keys": [
            (0, {}),
            (.30, {"Waist": (-14, 0, 0), "Head": (-12, 0, 0), "Lips": (.5, 0, 0)}),
            (.62, {"Waist": (-6, 0, -3), "Head": (2, 0, -4), "Lips": (1, 0, 0), "Jaw": (.10, 0, 0)}),
            (1.02, {"Waist": (-3, 0, 3), "Head": (5, 0, 4), "Lips": (.8, 0, 0), "Jaw": (.10, 0, 0)}),
            (1.42, {"Waist": (0, 0, -4), "Head": (8, 0, -5), "Lips": (1, 0, 0), "Jaw": (.12, 0, 0)}),
            (1.82, {"Waist": (3, 0, 4), "Head": (11, 0, 5), "Lips": (.8, 0, 0), "Jaw": (.12, 0, 0)}),
            (2.22, {"Waist": (6, 0, -4), "Head": (14, 0, -6), "Lips": (1, 0, 0), "Jaw": (.14, 0, 0)}),
            (2.62, {"Waist": (9, 0, 3), "Head": (17, 0, 5), "Lips": (.9, 0, 0), "Jaw": (.14, 0, 0)}),
            (3.05, {"Waist": (12, 0, 0), "Head": (21, 0, 0), "Lips": (1, 0, 0), "Jaw": (.16, 0, 0), "LeftShoulder": (-10, 0, 12), "LeftHand": (0, .7, 0)}),
            (3.6, {}),
        ]},
    },
    # Count the bones, one by one, as at the doorsteps in the legend. The game starts it with the attribute Counting on his body, and time runs from CountFrom,
    # when he begins to see whoever moves: the click comes when he knocks on a bone in the sack, every 1.6 s (Client/Motion, Client/Score).
    # hold: where a bone sits in his left hand, from the wrist (studs, degrees). shown: from when to when in each beat. inside: what sticks out of the sack
    "Counting": {"long": 4.8, "blendIn": .7, "blendOut": .6, "every": 1.6, "pole": (-1, -.6, .3), "hold": (.16, -.62, -.62, 0, 0, 0), "shown": (9, 9), "bones": [],
                 "inside": [("BoneThigh", 0.7, (0.02, -0.52, 0.1, 0, 14, 62)), ("BoneArm", 0.66, (0.08, -0.7, -0.12, 0, 72, -60)), ("BoneRibs", 0.7, (-0.3, -0.78, -0.2, -10, 40, 34)), ("BoneArm", 0.62, (0.3, -0.86, 0.16, 0, 128, 66))],
                 "keys": beats(tally, (-2.45, 2.75, -.55), 1), "Down": beats(low, (-2.0, 2.35, -.15), 1)},
    # Into the sack. It has knocked them flat (feet towards him); he goes down on one knee, claps the open sack on the ground, has them by the
    # ankle, two heaves, and they are in. Shut, up, over the shoulder. What is in there kicks for a while. Opened = the open sack instead of
    # the shut one, at Mouth, facing MouthDir (from the middle of his body). Fat = how far it bulges, Kick = how much it still moves.
    "Kill": [
        (0, dict(DOWN, Held=(1, 0, 0), Lead=(.7, 0, 0), SackDir=(-.55, -.80, .10), Hips=(-22, 22, 0), Waist=(-40, 30, 4), Head=(-6, -10, 0), Shift=(0, -.10, -.03), RightShoulder=(84, 0, -8), LeftShoulder=(-20, 0, 36))),
        (.30, dict(DOWN, Held=(1, 0, 0), Exact=(.5, 0, 0), Lead=(1, 0, 0), SackDir=(.15, -.95, .30), Hips=(-22, 9, 0), Waist=(-42, 6, 3), Head=(-8, -4, 0), Shift=(0, -.14, 0), RightShoulder=(70, 0, -4), LeftShoulder=(10, 0, 30))),
        (.62, dict(DOWN, **KNEEL, Held=(1, 0, 0), Exact=(1, 0, 0), Lead=(1, 0, 0), SackDir=(.60, -.55, .60), Opened=(.8, 0, 0), RightShoulder=(60, 1, -23), RightElbow=(78, 0, 0), LeftShoulder=(50, 0, 18)), "snap"),
        (.66, dict(DOWN, **KNEEL, Held=(1, 0, 0), Exact=(1, 0, 0), SackDir=(.3, -.90, .30), Opened=(1, 0, 0), RightShoulder=(58, 1, -11), RightElbow=(74, 0, 0), LeftShoulder=(70, 0, 8), LeftHand=(.2, .8, 0), Long=(1.1, 1.15, 0))),
        (.98, dict(DOWN, **KNEEL, Held=(1, 0, 0), Exact=(1, 0, 0), SackDir=(.3, -.90, .30), Opened=(1, 0, 0), RightShoulder=(54, 1, -6), RightElbow=(73, 0, 0), LeftShoulder=(96, 0, 0), LeftHand=(.9, 0, 0), Long=(1.4, 1.5, 0), Gulp=(.3, .12, 0))),
        (1.24, dict(DOWN, **dict(KNEEL, Waist=(-40, -32, 0), Shift=(0, -.49, .12)), Held=(1, 0, 0), Exact=(1, 0, 0), SackDir=(.3, -.90, .30), Opened=(1, 0, 0), RightShoulder=(58, 1, -17), RightElbow=(49, 0, 0), LeftShoulder=(60, 0, 10), LeftHand=(.9, 0, 0), Long=(1.62, 1.6, 0), Gulp=(.42, .55, 0)), "snap"),
        (1.42, dict(DOWN, **KNEEL, Held=(1, 0, 0), Exact=(1, 0, 0), SackDir=(.3, -.90, .30), Opened=(1, 0, 0), RightShoulder=(54, 1, -5), RightElbow=(75, 0, 0), LeftShoulder=(84, 0, 4), LeftHand=(.9, 0, 0), Long=(1.62, 1.55, 0), Gulp=(.46, .60, 0))),
        (1.72, dict(DOWN, **dict(KNEEL, Waist=(-36, -38, 0), Shift=(0, -.46, .13)), Held=(1, 0, 0), Exact=(1, 0, 0), SackDir=(.3, -.90, .30), Opened=(1, 0, 0), RightShoulder=(66, 0, -22), RightElbow=(27, 0, 0), LeftShoulder=(58, 0, -6), LeftHand=(.9, 0, 0), Long=(1.76, 1.6, 0), Gulp=(.66, .85, 0)), "snap"),
        (1.92, dict(DOWN, **dict(KNEEL, Waist=(-42, -16, 0), Shift=(0, -.42, .11)), Held=(1, 0, 0), Exact=(.4, 0, 0), SackDir=(.57, -.30, .77), Sack1=(-84, 0, 0), Opened=(.25, 0, 0), RightShoulder=(54, 0, -6), RightElbow=(52, 0, 0), LeftShoulder=(66, 0, -6), LeftHand=(.9, 0, 0), Fat=(.5, 0, 0), Kick=(1, 0, 0), Long=(1.62, 1.2, 0), Gulp=(.72, .72, 0))),
        (1.96, dict(DOWN, **dict(KNEEL, Waist=(-39, -14, 0), Shift=(0, -.39, .10)), Held=(1, 0, 0), SackDir=(.57, -.30, .77), Sack1=(-84, 0, 0), RightShoulder=(52, 0, -5), RightElbow=(48, 0, 0), LeftShoulder=(66, 0, -6), LeftHand=(.9, 0, 0), Fat=(.5, 0, 0), Kick=(1, 0, 0), Long=(1.56, 1, 0), Gulp=(.74, .66, 0))),
    ] + [(1.98 + t, dict(k, Long=(long, 1, 0), Gulp=(at, .42, 0))) for (t, k), long, at in zip(home(Fat=(.42, 0, 0), Kick=(.8, 0, 0)), (1.42, 1.32, 1.14, 1.07), (.86, .86, .8, .76))] + [
        (2.9, {"Fat": (.35, 0, 0), "Kick": (.5, 0, 0)}),
    ],
    # where that puts you: { seconds, the middle of your body, where you face, where your head points, the spot his left hand holds (your ankle) }.
    # mouth: past this edge you are gone. room: how much free ground he needs in front of him
    "Victim": {"near": 4.4, "limp": 9, "long": 2.9, "ends": "gone", "inside": .98, "within": 1.76, "mouth": ((2.27, -5.0, -2.01), (-.574, .12, -.819)), "room": 8.4, "fight": (58, 30, 66), "loose": (24, 26, 16), "keys": [
        (.14, (-.05, -2.3, -4.9), (.2, .45, .87), (-.28, .9, -.40), "snap"),
        (.36, *lies(-3.6, -5.3), "snap"),
        (.70, *lies(-3.6, -5.4, .05)),
        (.96, *lies(-3.5, -5.35, -.05, .12), ANKLE),
        (1.24, *lies(-1.45, -5.2, .08, .20), ANKLE, "snap"),
        (1.42, *lies(-1.55, -5.3, -.08, .14), ANKLE),
        (1.72, *lies(2.5, -4.95, 0, .05), STUFF, "snap"),
        (2.9, *lies(2.5, -4.95, 0, .05)),
    ]},
}

import pulls                                                                                                          # Pull, PullLow and Chill: tracks and hands as places, too long for here
SPEC["Acts"].update(pulls.acts())

import smash                                                                                                          # what somebody pulled down in his way: ../tools/smash.py. The sack is his hammer
SPEC["Acts"]["Smash"] = smash.slung(pulls.BODY, pulls.REST, 5, home, bow=1.12, low=.1, sack=((-1.0, -5.0), (-1.15, -5.0), (-2.0, -4.7)))
