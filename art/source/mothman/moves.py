"""How Mothman carries himself, and everything he does. The same tables go into the game (tools/moves_out.py writes them).
Angles as in Shared/Moves: x tips back (+) or forward (-), y turns left (+), z rolls; arms +x forward and up, +z outwards, mirrored.
Wings = how far open (0 a cloak, 1 spread), beat (degrees, + = forward), lift (degrees). Wrap = closed around somebody. Tuck = pulled in while he falls. Talons = his feet reach for you.
A tall bird that has learned to stand: he doesn't sway, he doesn't breathe where you can see it. Only his head moves, and it moves all at once."""
import wings
WHO, ROAR = "Mothman", "Screech"

OPEN = {"LeftHand": (0, .8, 0), "RightHand": (0, .8, 0)}
GRAB_L, GRAB_R = (1.0, .35, 0), (-1.0, .35, 0)
game = lambda net: {n: (round(-p[0], 3), round(p[2] - 6.05, 3), round(p[1], 3)) for n, p in net.items()}         # Blender -> studs from the root part, for his right side turned over


def right(net):
    """motion.py mirrors by side: it wants x for a right wing."""
    return {n: (-p[0], p[1], p[2]) for n, p in game(net).items()}


def pair(shoulder, elbow, wrist=None, **o):
    """Both arms alike."""
    d = {"LeftShoulder": shoulder, "RightShoulder": shoulder, "LeftElbow": elbow, "RightElbow": elbow}
    if wrist:
        d.update(LeftWrist=wrist, RightWrist=wrist)
    d.update(o)
    return d


SPEC = {
    "pace": .95, "runs": (.55, 1.4), "stride": (4.2, .32), "stance": .42, "lift": (.09, .15), "crouch": .030, "hunch": 9, "runLean": 17, "bob": 0, "sway": .014, "ball": .95, "flick": .9, "wade": .55,
    "heft": {"drop": .006, "surge": .003, "chest": 1.4, "roll": .8, "head": .4, "arm": 1.6, "lag": .10, "idle": .3},
    "hipTurn": 6, "chestTurn": 5, "hipRoll": 2.5, "kneeOut": .28, "wide": 1.0, "breath": (.16, .5), "headPitch": 0, "headLoose": .04, "grip": .30,
    "arms": {"shoulder": (10, 0, 2), "elbow": (22, 0, 0), "wrist": (12, 0, 0), "hang": .75, "walk": 9, "run": 16, "pump": 24},
    "habit": {"every": (.4, 3.4), "turn": 62, "nod": 12, "tilt": 34, "speed": 34},                    # the head snaps from place to place, like an owl's
    "jaw": {"shut": 0, "wide": 0, "rest": 0},
    "airPitch": -48, "airWaist": -16, "airArm": (-10, 0, 10, 30),
    "wings": {"beat": 40, "pace": 1.7, "run": (.10, -14), "fold": right(wings.FOLD), "wrap": right(wings.WRAP)},        # run = how far they open when he runs, and how far they stream back
    "hang": {"ManeFront": ("UpperTorso", .35, 1.0, 2), "ManeBack": ("UpperTorso", .10, .8, 1), "LeftMane": ("UpperTorso", .20, .9, 2), "RightMane": ("UpperTorso", .20, .9, 2), "ShirtFront": ("LowerTorso", .5, 1.2, 4), "ShirtBack": ("LowerTorso", .5, 1.2, 4)},
    # a flare in those eyes: he folds up behind his own wings
    "Stunned": {"Hips": (4, 0, 0), "Waist": (-22, 14, 0), "Head": (-24, 40, -14), "Shift": (0, -.09, .05), "Knees": (.4, 0, 0), "LeftShoulder": (84, 0, -20), "RightShoulder": (94, 0, -24), "LeftElbow": (132, 0, 0), "RightElbow": (126, 0, 0), "Wings": (.30, 34, 4), "Wrap": (.35, 0, 0), **OPEN},
    "Poses": {
        # on a roof, not moving. The head on one side
        "Still": {"rooted": True, "Hips": (0, 0, 0), "Waist": (-7, 0, 0), "Head": (-6, 0, 22), "LeftShoulder": (6, 0, 1), "RightShoulder": (6, 0, 1), "LeftElbow": (14, 0, 0), "RightElbow": (14, 0, 0), "LeftHand": (.5, 0, 0), "RightHand": (.5, 0, 0), "Wings": (0, 0, 0)},
        "Loom": dict(pair((46, 0, 10), (68, 0, 0), (-10, 0, 0)), Hips=(-3, 0, 0), Waist=(-10, 0, 0), Head=(-10, 0, 18), Wings=(.62, 16, 10), **OPEN),
        "Lunge": dict(pair((84, 0, 20), (26, 0, 0), (22, 0, 0)), Hips=(-14, 0, 0), Waist=(-18, 0, 0), Head=(14, 0, 12), Shift=(0, -.05, .06), Wings=(.95, -12, 14), **OPEN),
        # crouched on an edge, wings half closed around his knees
        "Perch": dict(pair((44, 0, -4), (46, 0, 0)), Hips=(-24, 0, 0), Waist=(-20, 0, 0), Head=(26, 0, 0), Shift=(0, -.32, .04), Knees=(.6, 0, 0), Wings=(.08, 10, 0), LeftHand=(.4, .2, 0), RightHand=(.4, .2, 0)),
        "Spread": dict(pair((4, 0, 14), (18, 0, 0)), Hips=(0, 0, 0), Waist=(-2, 0, 0), Head=(-2, 0, 0), Wings=(1, 0, 4), LeftHand=(.1, .6, 0), RightHand=(.1, .6, 0)),
        # what you see last: wings shut behind him, feet first
        "Fall": {"Hips": (16, 0, 0), "Waist": (-26, 0, 0), "Head": (-6, 0, 0), "Tuck": (1, 0, 0), "Talons": (1, 0, 0), "Wings": (.42, -34, 26), "LeftShoulder": (40, 0, 30), "RightShoulder": (40, 0, 30), "LeftElbow": (40, 0, 0), "RightElbow": (40, 0, 0), **OPEN},
    },
    "Acts": {
        # one wing throws him forward, the claws of the other side come round after it
        "Swing": {"low": 8, "long": 1.0, "blendOut": .30, "hit": .36, "keys": [
            (0, {}),
            (.22, {"Hips": (2, 10, 0), "Waist": (6, 30, 0), "Head": (-4, -30, -14), "Shift": (0, -.04, .04), "RightShoulder": (96, 0, 52), "RightElbow": (78, 0, 0), "RightWrist": (34, 0, 0), "RightHand": (0, 1, 0), "LeftShoulder": (30, 0, 14), "LeftElbow": (50, 0, 0), "Wings": (.75, -26, 16), "LeftStep": (.1, .3, 0)}),
            (.38, {"Hips": (-14, -12, 0), "Waist": (-26, -36, 0), "Head": (14, 30, 8), "Shift": (0, -.07, -.07), "RightShoulder": (80, 0, -60), "RightElbow": (12, 0, 0), "RightWrist": (-18, 0, 0), "RightHand": (.35, 1, 0), "LeftShoulder": (-14, 0, 20), "LeftElbow": (40, 0, 0), "Wings": (.95, 38, 4), "RightStep": (.05, 1.5, 0)}, "snap"),
            (.58, {"Hips": (-13, -13, 0), "Waist": (-25, -40, 0), "Head": (14, 32, 8), "Shift": (0, -.065, -.07), "RightShoulder": (62, 0, -78), "RightElbow": (26, 0, 0), "RightWrist": (-22, 0, 0), "RightHand": (.5, .6, 0), "LeftShoulder": (-10, 0, 18), "LeftElbow": (40, 0, 0), "Wings": (.80, 30, 0), "RightStep": (.05, 1.5, 0)}),
            (1.0, {}),
        ]},
        # wings up, down with everything they have, and he is gone from the ground
        "Rise": {"long": 1.1, "blendIn": .06, "blendOut": .30, "hit": .42, "keys": [
            (0, {}),
            (.26, dict(pair((-24, 0, 16), (30, 0, 0)), Hips=(-24, 0, 0), Waist=(-22, 0, 0), Head=(34, 0, 0), Shift=(0, -.24, .02), Knees=(.5, 0, 0), Wings=(1, -58, 34), **OPEN)),
            (.44, dict(pair((14, 0, 10), (12, 0, 0)), Hips=(2, 0, 0), Waist=(4, 0, 0), Head=(16, 0, 0), Shift=(0, .05, 0), Wings=(1, 52, -18), **OPEN), "snap"),
            (.70, dict(pair((6, 0, 10), (16, 0, 0)), Hips=(-10, 0, 0), Waist=(-4, 0, 0), Head=(16, 0, 0), Shift=(0, .02, 0), Wings=(1, 10, 6), **OPEN)),
            (1.1, {"Wings": (1, 0, 0)}),
        ]},
        # comes down on both feet and one hand, wings up behind him
        "Land": {"long": 1.15, "blendIn": .03, "blendOut": .45, "keys": [
            (0, dict(pair((30, 0, 30), (30, 0, 0)), Hips=(-6, 0, 0), Waist=(-10, 0, 0), Head=(10, 0, 0), Wings=(1, -40, 30), **OPEN)),
            (.12, dict(pair((62, 0, 18), (20, 0, 0)), Hips=(-34, 0, 0), Waist=(-30, 0, 0), Head=(44, 0, 0), Shift=(0, -.30, .05), Knees=(.7, 0, 0), Wings=(.95, 24, 26), **OPEN), "snap"),
            (.48, dict(pair((54, 0, 16), (24, 0, 0)), Hips=(-30, 0, 0), Waist=(-28, 0, 0), Head=(42, 0, 12), Shift=(0, -.27, .05), Knees=(.7, 0, 0), Wings=(.70, 6, 18), **OPEN)),
            (1.15, {}),
        ]},
        # the sound people drove home from: opens everything at once
        "Screech": {"long": 1.9, "blendOut": .45, "keys": [
            (0, {}),
            (.30, dict(pair((30, 0, -8), (70, 0, 0)), Hips=(-8, 0, 0), Waist=(-28, 0, 0), Head=(-22, 0, 0), Shift=(0, -.08, 0), Knees=(.4, 0, 0), Wings=(.12, 22, -6), LeftHand=(.9, 0, 0), RightHand=(.9, 0, 0))),
            (.50, dict(pair((-8, 0, 44), (24, 0, 0)), Hips=(6, 0, 0), Waist=(12, 0, 0), Head=(20, 0, 0), Shift=(0, .02, 0), Wings=(1, -16, 22), **OPEN), "snap"),
            (.85, dict(pair((-6, 0, 42), (26, 0, 0)), Hips=(6, 0, 0), Waist=(11, 4, 0), Head=(18, 8, 6), Shift=(0, .02, 0), Wings=(1, -9, 18), **OPEN)),
            (1.30, dict(pair((-6, 0, 42), (26, 0, 0)), Hips=(5, 0, 0), Waist=(10, -4, 0), Head=(18, -8, -8), Shift=(0, .02, 0), Wings=(1, -15, 21), **OPEN)),
            (1.9, {}),
        ]},
    },
    # Takes you by the shoulders, ducks, and with two beats he has you up in the air. There the wings close, and it is dark. Two red eyes. They open again, and there is
    # nobody in them. Under a low roof he does the same with his feet on the ground (Moves.lift).
    "Kill": [
        (0, dict(pair((86, 0, 16), (18, 0, 0)), Hips=(-12, 0, 0), Waist=(-16, 0, 0), Head=(10, 0, 0), Wings=(.9, -20, 14), **OPEN)),
        (.22, dict(pair((74, 0, 4), (30, 0, 0)), Hips=(-12, 0, 0), Waist=(-16, 0, 0), Head=(8, 0, 0), Shift=(0, -.05, 0), Wings=(1, 6, 8), LeftHand=(.55, .2, 0), RightHand=(.55, .2, 0)), "snap"),
        (.56, dict(pair((66, 0, 2), (48, 0, 0)), Hips=(-24, 0, 0), Waist=(-14, 0, 0), Head=(22, 0, 0), Shift=(0, -.20, .03), Knees=(.5, 0, 0), Wings=(1, -56, 36), LeftHand=(.6, .1, 0), RightHand=(.6, .1, 0))),
        (.82, dict(pair((78, 0, 2), (26, 0, 0)), Hips=(6, 0, 0), Waist=(4, 0, 0), Head=(-4, 0, 0), Shift=(0, .03, 0), Wings=(1, 54, -20), LeftHand=(.6, .1, 0), RightHand=(.6, .1, 0)), "snap"),
        (1.14, dict(pair((90, 0, 2), (28, 0, 0)), Hips=(-6, 0, 0), Waist=(0, 0, 0), Head=(-12, 0, 0), Wings=(1, -34, 28), LeftHand=(.6, .1, 0), RightHand=(.6, .1, 0))),
        (1.38, dict(pair((92, 0, 2), (30, 0, 0)), Hips=(2, 0, 0), Waist=(-2, 0, 0), Head=(-14, 0, 8), Wings=(1, 40, -10), Wrap=(.08, 0, 0), LeftHand=(.6, .1, 0), RightHand=(.6, .1, 0))),
        (1.76, dict(pair((92, 0, 0), (34, 0, 0)), Hips=(0, 0, 0), Waist=(-6, 0, 0), Head=(-16, 0, 14), Wings=(1, 20, 0), Wrap=(1, 0, 0), LeftHand=(.6, 0, 0), RightHand=(.6, 0, 0))),
        (2.20, dict(pair((92, 0, 0), (44, 0, 0)), Hips=(-2, 0, 0), Waist=(-14, 0, 0), Head=(-18, 0, -10), Wings=(1, 20, 0), Wrap=(1, 0, 0), LeftHand=(.65, 0, 0), RightHand=(.65, 0, 0))),
        (2.36, dict(pair((90, 0, -6), (70, 0, 0)), Hips=(-6, 0, 0), Waist=(-26, 0, 0), Head=(-24, 0, 0), Shift=(0, -.03, 0), Wings=(1, 20, 0), Wrap=(1, 0, 0), LeftHand=(.9, 0, 0), RightHand=(.9, 0, 0)), "snap"),
        (2.68, dict(pair((74, 0, 0), (60, 0, 0)), Hips=(-6, 0, 0), Waist=(-20, 0, 0), Head=(-16, 0, 0), Wings=(1, 20, 0), Wrap=(.95, 0, 0), LeftHand=(.7, .1, 0), RightHand=(.7, .1, 0))),
        (2.90, dict(pair((14, 0, 30), (26, 0, 0)), Hips=(2, 0, 0), Waist=(6, 0, 0), Head=(6, 0, 0), Wings=(1, -30, 26), Wrap=(0, 0, 0), **OPEN), "snap"),
        (3.24, dict(pair((24, 0, 26), (24, 0, 0)), Hips=(-6, 0, 0), Waist=(-8, 0, 0), Head=(8, 0, 0), Wings=(1, -38, 32), **OPEN)),
        (3.40, dict(pair((40, 0, 16), (24, 0, 0)), Hips=(-24, 0, 0), Waist=(-22, 0, 0), Head=(30, 0, 0), Shift=(0, -.20, .03), Knees=(.6, 0, 0), Wings=(.85, 22, 16), LeftHand=(.3, .5, 0), RightHand=(.3, .5, 0))),
        (3.80, dict(pair((10, 0, 8), (24, 0, 0)), Hips=(0, 0, 0), Waist=(-6, 0, 0), Head=(-4, 0, 26), Wings=(.30, -4, 8), LeftHand=(.3, .3, 0), RightHand=(.3, .3, 0))),
    ],
    "Lift": [(.68, 0), (.84, 1.5), (1.10, 4.7), (1.40, 6.2), (1.76, 7.3), (2.20, 7.4), (2.36, 6.9), (2.68, 7.1), (2.92, 6.9), (3.30, 0)],
    "Victim": {"near": 3.4, "limp": 2.36, "long": 3.80, "ends": "dust", "gone": 2.78, "fight": (46, 26, 52), "loose": (8, 10, 14), "keys": [
        (.22, (0, -1.35, -3.0), (0, 0, 1), (0, 1, 0), GRAB_L, GRAB_R, "snap"),
        (.56, (0, -2.1, -2.9), (0, -.06, 1), (0, 1, .06), GRAB_L, GRAB_R),
        (.84, (0, -1.0, -3.0), (0, .28, 1), (0, 1, -.28), GRAB_L, GRAB_R),
        (1.14, (0, .15, -3.05), (0, .04, 1), (.05, 1, -.04), GRAB_L, GRAB_R),
        (1.40, (0, .45, -3.0), (0, .14, 1), (-.04, 1, -.14), GRAB_L, GRAB_R),
        (1.76, (0, .75, -2.9), (0, .16, 1), (.03, 1, -.16), GRAB_L, GRAB_R),
        (2.20, (0, .80, -2.7), (0, .22, 1), (-.03, 1, -.22), GRAB_L, GRAB_R),
        (2.36, (0, .55, -2.45), (0, .45, 1), (0, 1, -.45), GRAB_L, GRAB_R, "snap"),
        (2.74, (0, .30, -2.55), (0, .55, 1), (0, 1, -.55), GRAB_L, GRAB_R),
        (3.80, (0, .30, -2.55), (0, .55, 1), (0, 1, -.55)),
    ]},
}
