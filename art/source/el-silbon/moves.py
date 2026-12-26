"""How El Silbón carries himself, and everything he does. The same tables go into the game (moves_out.py writes them).
Angles as in Shared/Moves: x tips back (+) or forward (-), y turns left (+), z rolls; arms +x forward and up, +z outwards, mirrored.
New here: Step = { out, forward, turned out } in studs for a planted foot, Knees = { how far they point out }, Carry = { 1 while the right hand
holds the sack }, Lips = { pushed out }, Hat and HatSlip = the hat on his head, Brim = { front, back, sides }, Sack1-3 and SackTail,
Dig = where the free hand is in the sack, Fist = how far the hand that holds the sack has moved.
"""
import numpy as np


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


def tally(dig, grip, wrist, head, waist):
    """One moment of the counting while he walks: bent, the open sack held low in front of him by its rim, his left hand in it
    (Rim, Dig: where his hands are, seen from the middle of its mouth).
    Opened is only just over a half: the sack opens when it has come all the way round."""
    return {"Carry": (0, 0, 0), "Held": (1, 0, 0), "SackDir": (.1, -1, -.1), "Opened": (.53, 0, 0), "Mouth": (.25, -.9, -3.0), "MouthDir": (-.1, 1, .12), "Rim": (1.0, .25, .25), "RightWrist": (20, 0, 0), "RightHand": (.95, 0, 0),
            "Dig": dig, "LeftHand": (grip, .2, 0), "LeftWrist": (wrist, 0, 0), "Hips": (-10, 0, 0), "Waist": waist, "Head": head, "Shift": (0, -.03, .04)}


def low(dig, grip, wrist, head, waist):
    """The same moment when he stands still: down on his knees over the sack, half as tall, the brim over his eyes."""
    return {"Hips": (-20, 0, 0), "Waist": waist, "Head": head, "Shift": (0, -.49, .08), "Knees": (.6, 0, 0), "LeftStep": (.45, .8, 20), "RightStep": (.35, -1.5, 14),
            "Mouth": (.1, -2.95, -2.8), "MouthDir": (0, 1, .15), "Rim": (1.0, .2, .4), "Dig": dig, "LeftHand": (grip, .2, 0), "LeftWrist": (wrist, 0, 0), "Brim": (-8, 0, 0)}


# what every moment of the kill has in common: the right arm off the shoulder with the sack in its fist
DOWN = {"Carry": (0, 0, 0), "RightElbow": (14, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0), "LeftElbow": (16, 0, 0), "LeftWrist": (0, 0, 0), "LeftHand": (.1, .7, 0),
        "Mouth": (0, -5.0, -2.9), "MouthDir": (0, .12, -1)}
KNEEL = {"Hips": (-24, 0, 0), "Waist": (-46, -4, 0), "Head": (-24, 0, 0), "Shift": (0, -.40, .10), "Knees": (.5, 0, 0), "LeftStep": (.35, 1.0, 18), "RightStep": (.35, -1.0, 14)}
ANKLE = (-.5, -2.45, .1)

SPEC = {
    "pace": 1.0, "runs": (.7, 1.6), "stride": (5.4, .32), "stance": .34, "lift": (.07, .12), "crouch": .004, "hunch": 17, "runLean": 13, "load": (4, -5), "turnLead": 5, "bob": 0, "sway": .016,
    "heft": {"drop": .004, "surge": .003, "chest": 1.0, "roll": .7, "head": .6, "arm": 1.4, "lag": .10, "idle": 1.0, "sack": 3},
    "hipTurn": 5, "chestTurn": 4, "hipRoll": 2.5, "kneeOut": .14, "wide": .82, "breath": (.17, 1.1), "headPitch": -9, "headLoose": 0, "grip": .32, "rock": 1.4,
    "arms": {"shoulder": (2, 0, 2), "elbow": (5, 0, 0), "wrist": (0, 0, 0), "hang": .85, "walk": 12, "run": 17, "pump": 5, "loose": (.25, 11, .14)},
    "habit": {"every": (2.6, 6.5), "turn": 16, "nod": 2, "tilt": 5, "speed": 1.7},
    "jaw": {"shut": 0, "wide": 24, "rest": 0.02, "pant": 0.0},
    "carry": {"Right": {"at": (.83, 2.50, -.80), "pole": (.55, -1, .10), "turn": facing((-.78, .58, -.10), (.10, .10, -1)), "grip": .95}},
    "Stunned": {
        "Hips": (-16, 0, 0), "Waist": (-30, 10, 0), "Head": (-34, 8, 16), "Shift": (0, -.10, .03), "Carry": (0, 0, 0), "Knees": (.35, 0, 0),
        "LeftShoulder": (104, 0, 40), "RightShoulder": (104, 0, 40), "LeftElbow": (128, 0, -18), "RightElbow": (128, 0, -18), "LeftWrist": (-10, 0, 0), "RightWrist": (-10, 0, 0),
        "LeftHand": (.05, .5, 0), "RightHand": (.05, .5, 0), "Hat": (-16, 0, -20), "HatSlip": (.10, -.05, -.10), "Sack1": (0, 0, 14), "Jaw": (.75, 0, 0),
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
        "Swing": {"low": 26, "long": 2.0, "blendIn": .10, "blendOut": .45, "hit": .72, "keys": [
            (0, {}),
            (.20, {"Hips": (-4, -10, 0), "Waist": (-6, -22, 0), "Head": (-8, 6, 0), "Carry": (0, 0, 0), "RightShoulder": (96, 0, 34), "RightElbow": (74, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0),
                   "Held": (1, 0, 0), "SackDir": (.40, .10, .90), "Sack1": (-22, 0, 0), "LeftShoulder": (26, 0, 14), "LeftElbow": (18, 0, 0), "LeftHand": (.1, .6, 0)}),
            (.52, {"Hips": (-12, -26, 0), "Waist": (-22, -50, -4), "Head": (-10, 16, 0), "Shift": (.02, -.05, .05), "Carry": (0, 0, 0), "RightShoulder": (62, 0, 78), "RightElbow": (16, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0),
                   "Held": (1, 0, 0), "SackDir": (.45, -.30, .85), "Sack1": (-70, 0, -10), "Sack2": (0, 0, -8), "LeftShoulder": (62, 0, 10), "LeftElbow": (20, 0, 0), "LeftHand": (.05, .9, 0), "LeftStep": (.1, .7, 6), "RightStep": (.2, -.5, 24)}),
            (.72, {"Hips": (-26, 16, 0), "Waist": (-46, 22, 4), "Head": (-6, -8, 0), "Shift": (0, -.12, -.06), "Carry": (0, 0, 0), "RightShoulder": (120, 0, 24), "RightElbow": (6, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0),
                   "Held": (1, 0, 0), "SackDir": (.35, .02, -.92), "Sack1": (-84, 0, 14), "Sack2": (0, 0, 10), "LeftShoulder": (-24, 0, 34), "LeftElbow": (24, 0, 0), "LeftHand": (.1, .8, 0), "LeftStep": (.1, .9, 6), "RightStep": (.2, -.6, 24)}, "snap"),
            (.86, {"Hips": (-27, 32, 0), "Waist": (-48, 46, 6), "Head": (-8, -20, 0), "Shift": (-.03, -.13, -.06), "Carry": (0, 0, 0), "RightShoulder": (104, 0, -18), "RightElbow": (14, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0),
                   "Held": (1, 0, 0), "SackDir": (-.96, -.12, -.10), "Sack1": (-84, 0, 16), "Sack2": (0, 0, 12), "LeftShoulder": (-40, 0, 40), "LeftElbow": (30, 0, 0), "LeftHand": (.1, .8, 0), "LeftStep": (.1, .9, 6), "RightStep": (.2, -.6, 24)}),
            (1.15, {"Hips": (-24, 28, 0), "Waist": (-46, 38, 8), "Head": (-10, -14, 0), "Shift": (-.03, -.15, -.05), "Carry": (0, 0, 0), "RightShoulder": (52, 0, -22), "RightElbow": (12, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0),
                   "Held": (1, 0, 0), "SackDir": (-.55, -.80, .10), "Sack1": (-80, 0, -6), "Sack2": (0, 0, -6), "LeftShoulder": (-16, 0, 40), "LeftElbow": (30, 0, 0), "LeftHand": (.1, .6, 0), "LeftStep": (.1, .9, 6), "RightStep": (.2, -.6, 24)}),
            (1.60, {"Hips": (-6, 0, 0), "Waist": (-14, -14, 0), "Head": (-10, 4, 0), "Carry": (0, 0, 0), "RightShoulder": (112, 0, 34), "RightElbow": (84, 0, 0), "RightWrist": (0, 0, 0), "RightHand": (.95, 0, 0),
                   "Held": (1, 0, 0), "SackDir": (.35, .12, .93), "Sack1": (-14, 0, 0), "LeftShoulder": (10, 0, 14), "LeftElbow": (16, 0, 0)}),
            (2.0, {}),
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
    # Count the bones: he keeps walking, slowly, head down over the open sack. Four bones, then the hand comes out. The game starts it with the
    # attribute Counting on his body, and the clicks come when the hand is down: at 0, .9, 1.8 and 2.7 s (Shared/Moves, Client/Score).
    "Counting": {"long": 3.6, "blendIn": .8, "blendOut": .7, "every": .9, "pole": (-1, .1, .5), "keys": [
        (0.00, tally((-0.25, -0.35, 0.10), 0.55, -20, (-40, -13, -3), (-30, -5, 0))),
        (0.42, tally((-0.29, 0.55, 0.10), 0.25, -20, (-34, -12, -2), (-28, -4, 0))),
        (0.90, tally((-0.09, -0.35, 0.10), 0.55, -20, (-40, -16, 2), (-30, -6, 0))),
        (1.32, tally((-0.21, 0.55, 0.10), 0.25, -20, (-34, -14, 1), (-28, -5, 0))),
        (1.80, tally((-0.40, -0.35, 0.10), 0.55, -20, (-40, -11, -4), (-30, -4, 0))),
        (2.22, tally((-0.31, 0.55, 0.10), 0.25, -20, (-34, -12, -2), (-28, -4, 0))),
        (2.70, tally((-0.15, -0.35, 0.10), 0.60, -20, (-40, -14, 0), (-30, -5, 0))),
        (3.16, tally((-0.47, 1.00, 0.10), 0.10, -20, (-34, -6, 5), (-28, -2, 0))),
        (3.60, tally((-0.25, -0.35, 0.10), 0.55, -20, (-40, -13, -3), (-30, -5, 0))),
    ], "Down": [
        (0.00, low((-0.25, -0.35, 0.10), 0.55, -20, (-46, -13, -3), (-34, -5, 0))),
        (0.42, low((-0.29, 0.55, 0.10), 0.25, -20, (-40, -12, -2), (-34, -4, 0))),
        (0.90, low((-0.09, -0.35, 0.10), 0.55, -20, (-46, -16, 2), (-34, -6, 0))),
        (1.32, low((-0.21, 0.55, 0.10), 0.25, -20, (-40, -14, 1), (-34, -5, 0))),
        (1.80, low((-0.40, -0.35, 0.10), 0.55, -20, (-46, -11, -4), (-34, -4, 0))),
        (2.22, low((-0.31, 0.55, 0.10), 0.25, -20, (-40, -12, -2), (-34, -4, 0))),
        (2.70, low((-0.15, -0.35, 0.10), 0.60, -20, (-46, -14, 0), (-34, -5, 0))),
        (3.16, low((-0.47, 1.00, 0.10), 0.10, -20, (-40, -6, 5), (-34, -2, 0))),
        (3.60, low((-0.25, -0.35, 0.10), 0.55, -20, (-46, -13, -3), (-34, -5, 0))),
    ]},
    # Into the sack. It has knocked them flat (feet towards him); he goes down on one knee, claps the open sack on the ground, has them by the
    # ankle, two heaves, and they are in. Shut, up, over the shoulder. What is in there kicks for a while. Opened = the open sack instead of
    # the shut one, at Mouth, facing MouthDir (from the middle of his body). Fat = how far it bulges, Kick = how much it still moves.
    "Kill": [
        (0, dict(DOWN, Held=(1, 0, 0), SackDir=(-.75, -.45, -.45), Hips=(-22, 22, 0), Waist=(-40, 30, 4), Head=(-6, -10, 0), Shift=(0, -.10, -.03), RightShoulder=(84, 0, -8), LeftShoulder=(-20, 0, 36))),
        (.30, dict(DOWN, Held=(1, 0, 0), SackDir=(-.45, -.85, -.25), Hips=(-22, 14, 0), Waist=(-42, 16, 4), Head=(-8, -4, 0), Shift=(0, -.14, 0), RightShoulder=(70, 0, -4), LeftShoulder=(10, 0, 30))),
        (.62, dict(DOWN, **KNEEL, Held=(1, 0, 0), SackDir=(-.1, -.95, -.35), RightShoulder=(78, 0, 4), LeftShoulder=(50, 0, 18)), "snap"),
        (.66, dict(DOWN, **KNEEL, Held=(1, 0, 0), SackDir=(-.1, -.95, -.35), Opened=(1, 0, 0), RightShoulder=(66, 0, 10), LeftShoulder=(70, 0, 8), LeftHand=(.2, .8, 0))),
        (.98, dict(DOWN, **KNEEL, Held=(1, 0, 0), SackDir=(-.1, -.95, -.35), Opened=(1, 0, 0), RightShoulder=(62, 0, 12), LeftShoulder=(96, 0, 0), LeftHand=(.9, 0, 0))),
        (1.24, dict(DOWN, **dict(KNEEL, Waist=(-34, -12, 0), Shift=(0, -.36, .13)), Held=(1, 0, 0), SackDir=(-.1, -.95, -.35), Opened=(1, 0, 0), RightShoulder=(62, 0, 12), LeftShoulder=(60, 0, 10), LeftHand=(.9, 0, 0)), "snap"),
        (1.42, dict(DOWN, **KNEEL, Held=(1, 0, 0), SackDir=(-.1, -.95, -.35), Opened=(1, 0, 0), RightShoulder=(62, 0, 12), LeftShoulder=(84, 0, 4), LeftHand=(.9, 0, 0))),
        (1.72, dict(DOWN, **dict(KNEEL, Waist=(-30, -14, 0), Shift=(0, -.34, .14)), Held=(1, 0, 0), SackDir=(-.1, -.95, -.35), Opened=(1, 0, 0), RightShoulder=(60, 0, 8), LeftShoulder=(58, 0, -6), LeftHand=(.9, 0, 0)), "snap"),
        (1.92, dict(DOWN, **dict(KNEEL, Waist=(-40, 0, 0), Shift=(0, -.34, .10)), Held=(1, 0, 0), SackDir=(.05, -.30, .95), Sack1=(-84, 0, 0), Opened=(1, 0, 0), RightShoulder=(66, 0, -6), LeftShoulder=(66, 0, -6), LeftHand=(.9, 0, 0), Fat=(.5, 0, 0), Kick=(1, 0, 0))),
        (1.96, dict(DOWN, **dict(KNEEL, Waist=(-38, 0, 0), Shift=(0, -.33, .10)), Held=(1, 0, 0), SackDir=(.05, -.30, .95), Sack1=(-84, 0, 0), RightShoulder=(66, 0, -6), LeftShoulder=(66, 0, -6), LeftHand=(.9, 0, 0), Fat=(.5, 0, 0), Kick=(1, 0, 0))),
        (2.25, dict(DOWN, Hips=(-12, 0, 0), Waist=(-26, 10, 0), Head=(-16, 0, 0), Shift=(0, -.10, .04), Held=(1, 0, 0), SackDir=(.25, -.93, .25), Sack1=(-84, 0, 0), RightShoulder=(74, 0, 6), LeftShoulder=(40, 0, 8), Fat=(.45, 0, 0), Kick=(1, 0, 0))),
        (2.55, dict(DOWN, Hips=(-4, -8, 0), Waist=(-8, -18, 0), Head=(-10, 6, 0), Held=(1, 0, 0), SackDir=(.40, .05, .91), Sack1=(-20, 0, 0), RightShoulder=(108, 0, 34), RightElbow=(80, 0, 0), LeftShoulder=(16, 0, 16), Fat=(.40, 0, 0), Kick=(.8, 0, 0))),
        (2.9, {"Fat": (.35, 0, 0), "Kick": (.5, 0, 0)}),
    ],
    # where that puts you: { seconds, the middle of your body, where you face, where your head points, the spot his left hand holds (your ankle) }.
    # mouth: past this edge you are gone. room: how much free ground he needs in front of him
    "Victim": {"near": 4.4, "limp": 9, "long": 2.9, "ends": "gone", "inside": .98, "within": 1.76, "mouth": ((0, -5.0, -2.9), (0, .12, -1)), "room": 8.4, "fight": (58, 30, 66), "loose": (24, 26, 16), "keys": [
        (.14, (.1, -2.3, -5.0), (0, .45, .9), (0, .9, -.45), "snap"),
        (.36, (0, -5.3, -6.1), (0, 1, .10), (0, .10, -1), "snap"),
        (.70, (0, -5.4, -6.1), (0, 1, .06), (.05, .06, -1)),
        (.96, (0, -5.4, -6.1), (0, 1, .06), (-.05, .06, -1), ANKLE),
        (1.24, (.06, -5.3, -4.4), (.08, 1, .06), (.08, .08, -1), ANKLE, "snap"),
        (1.42, (0, -5.35, -4.5), (-.08, 1, .06), (-.08, .08, -1), ANKLE),
        (1.72, (0, -5.0, -.3), (0, 1, .06), (0, .10, -1), ANKLE, "snap"),
        (2.9, (0, -5.0, -.3), (0, 1, .06), (0, .10, -1)),
    ]},
}
