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


def tally(dig, grip, wrist, head, waist, slump=0):
    """One moment of the counting: the sack has swung round in front of him, his left hand is in it (Dig: where, seen from his chest)."""
    return {"Sack1": (8, 165, 0), "Sack2": (4 + slump, 0, 0), "Fist": (0, 0, -.3), "Dig": dig, "LeftHand": (grip, .2, 0), "LeftWrist": (wrist, 0, 0), "Hips": (-3, 0, 0), "Waist": waist, "Head": head}


LOW = {"Hips": (-24, 0, 0), "Waist": (-34, 0, 0)}

SPEC = {
    "pace": 1.0, "runs": (.7, 1.6), "stride": (5.4, .32), "stance": .34, "lift": (.07, .12), "crouch": .004, "hunch": 4, "runLean": 8, "bob": 0, "sway": .016,
    "heft": {"drop": .004, "surge": .003, "chest": 1.0, "roll": .7, "head": .6, "arm": 1.4, "lag": .10, "idle": 1.0, "sack": 3},
    "hipTurn": 5, "chestTurn": 4, "hipRoll": 2.5, "kneeOut": .14, "wide": .82, "breath": (.17, 1.1), "headPitch": -5, "headLoose": 0, "grip": .10, "rock": 1.4,
    "arms": {"shoulder": (2, 0, 2), "elbow": (5, 0, 0), "wrist": (0, 0, 0), "hang": .85, "walk": 14, "run": 20, "pump": 20},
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
        # the free arm swings back low, then comes round flat at head height; the sack pulls him past if he misses
        "Swing": {"low": 40, "long": 1.25, "blendOut": .40, "hit": .58, "keys": [
            (0, {}),
            (.45, {"Hips": (-10, 16, 0), "Waist": (-20, 48, 6), "Head": (-6, -12, 0), "Shift": (0, -.05, .02), "LeftShoulder": (49, 0, 58), "LeftElbow": (25, 0, 0), "LeftWrist": (-18, 0, 0), "LeftHand": (0, 1, 0), "Sack1": (0, 0, -10), "LeftStep": (.1, -.5, 10)}),
            (.62, {"Hips": (-20, -24, 0), "Waist": (-34, -42, -4), "Head": (6, 10, 0), "Shift": (0, -.1, -.12), "LeftShoulder": (52, 0, 9), "LeftElbow": (4, 0, 0), "LeftWrist": (12, 0, 0), "LeftHand": (.10, 1, 0), "Sack1": (0, 0, 22), "LeftStep": (.1, .9, 0)}, "snap"),
            (.80, {"Hips": (-10, -36, 0), "Waist": (-26, -62, -6), "Head": (-8, -6, 0), "Shift": (.02, -.06, -.06), "LeftShoulder": (56, 0, -34), "LeftElbow": (22, 0, 0), "LeftWrist": (-14, 0, 0), "LeftHand": (.45, .3, 0), "Sack1": (0, 0, 34), "Sack2": (0, 0, 12), "LeftStep": (.1, .9, 0)}),
            (1.25, {}),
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
    "Counting": {"long": 3.6, "blendIn": .8, "blendOut": .7, "every": .9, "pole": (-1, .1, .5), "tilt": 30, "keys": [
        (0, tally((.20, 1.55, -1.25), .55, -30, (-34, -13, -3), (-15, -5, 0), 5)),
        (.42, tally((.16, 1.95, -1.32), .25, -26, (-31, -12, -2), (-14, -4, 0))),
        (.90, tally((.34, 1.50, -1.20), .55, -34, (-35, -16, 2), (-15, -7, 0), 5)),
        (1.32, tally((.24, 1.95, -1.32), .25, -28, (-31, -14, 1), (-14, -5, 0))),
        (1.80, tally((.10, 1.45, -1.25), .55, -30, (-36, -11, -4), (-16, -4, 0), 6)),
        (2.22, tally((.14, 1.95, -1.35), .25, -26, (-32, -12, -2), (-14, -4, 0))),
        (2.70, tally((.28, 1.50, -1.22), .60, -32, (-35, -14, 0), (-15, -6, 0), 5)),
        (3.16, tally((-.02, 2.55, -1.72), .10, -14, (-24, -6, 5), (-11, -2, 0))),
        (3.60, tally((.20, 1.55, -1.25), .55, -30, (-34, -13, -3), (-15, -5, 0), 5)),
    ]},
    # The Last Note: a hand on the collar turns you round, he bends until the brim is a roof over you, and whistles. Then it goes black.
    "Kill": [
        (0, {"Hips": (-10, 0, 0), "Waist": (-20, 0, 0), "LeftShoulder": (66, 0, 10), "LeftElbow": (10, 0, 0), "LeftWrist": (8, 0, 0), "LeftHand": (0, 1, 0), "Head": (-10, 0, 0)}),
        (.30, {"Hips": (-14, -8, 0), "Waist": (-30, -10, 0), "LeftShoulder": (58, 0, 0), "LeftElbow": (22, 0, 0), "LeftWrist": (4, 0, 0), "LeftHand": (.85, 0, 0), "Head": (-12, 0, 0), "Shift": (0, -.05, 0)}, "snap"),
        (.75, {"Hips": (-24, -4, 0), "Waist": (-44, -4, 0), "LeftShoulder": (70, 0, 0), "LeftElbow": (40, 0, 0), "LeftWrist": (8, 0, 0), "LeftHand": (.9, 0, 0), "Head": (-20, 0, 6), "Shift": (0, -.16, .06), "Lips": (.6, 0, 0)}),
        (1.20, {"Hips": (-28, 0, 0), "Waist": (-54, 0, 0), "LeftShoulder": (78, 0, 0), "LeftElbow": (52, 0, 0), "LeftWrist": (10, 0, 0), "LeftHand": (.9, 0, 0), "Head": (-26, 0, -6), "Shift": (0, -.22, .08), "Lips": (1, 0, 0), "Jaw": (.12, 0, 0), "Knees": (.4, 0, 0)}),
        (1.62, {"Hips": (-28, 0, 0), "Waist": (-54, 0, 0), "LeftShoulder": (80, 0, 0), "LeftElbow": (56, 0, 0), "LeftWrist": (10, 0, 0), "LeftHand": (.9, 0, 0), "Head": (-28, 0, 0), "Shift": (0, -.21, .08), "Lips": (.2, 0, 0), "Jaw": (.30, 0, 0), "Knees": (.4, 0, 0)}),
        (2.0, {"Hips": (-28, 0, 0), "Waist": (-54, 0, 0), "LeftShoulder": (82, 0, 0), "LeftElbow": (60, 0, 0), "LeftWrist": (10, 0, 0), "LeftHand": (.9, 0, 0), "Head": (-31, 0, 0), "Shift": (0, -.20, .08), "Lips": (0, 0, 0), "Jaw": (.05, 0, 0), "Brim": (-10, 0, 0), "Knees": (.4, 0, 0)}, "snap"),
    ],
    # where that puts you: { seconds, the middle of your body, where you face, where your head points, the spot his left hand holds }.
    # You are turned to face him and end up under the hat.
    "Victim": {"near": 3.7, "limp": 1.76, "fight": (74, 10, 84), "loose": (4, 8, 12), "keys": [
        (.30, (-.05, -3.05, -3.80), (0, 0, 1), (0, 1, 0), (.30, 1.05, -.45), "snap"),
        (.75, (0, -3.00, -3.70), (0, 0, 1), (.04, 1, -.06), (.30, 1.05, -.45)),
        (1.20, (.03, -3.00, -3.62), (0, .06, 1), (-.05, 1, -.10), (.30, 1.05, -.45)),
        (1.62, (-.03, -3.02, -3.60), (0, .06, 1), (.05, 1, -.10), (.30, 1.05, -.45)),
        (1.84, (0, -3.05, -3.56), (0, .10, 1), (0, 1, -.14), (.30, 1.05, -.45), "snap"),
        (2.0, (0, -3.25, -3.60), (0, .06, 1), (.10, 1, -.08), (.30, 1.05, -.45)),
    ]},
}
