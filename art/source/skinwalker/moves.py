"""How the Skinwalker carries itself, and everything it does. The same tables go into the game (tools/moves_out.py writes them).
Angles as in Shared/Moves: x tips back (+) or forward (-), y turns left (+), z rolls; arms +x forward and up, +z outwards, mirrored.
It goes on its hands and feet whenever it moves, fast and low, its head held still and turned to you. When it stops, it gets up, slowly, and is much taller than you thought.
The times of the acts are the ones of the first body (art/source/double): Shared/Config and Game/Disguise count on them."""
WHO, ROAR = "the Skinwalker", "Crack"


def pair(**k):
    """The same for both arms: Shoulder, Elbow, Wrist, Hand."""
    return {s + n: v for s in ("Left", "Right") for n, v in k.items()}


# folded up small: knees to its chest, the neck laid down between them, the arms round the outside
FOLDED = dict({"Hips": (-34, 0, 0), "Waist": (-44, 0, 0), "Head": (-62, 0, 0), "Shift": (0, -.40, .06), "Knees": (.35, 0, 0), "Heel": (0, 0, 0), "LeftStep": (.0, .35, 4), "RightStep": (.0, .35, 4)},
              **pair(Shoulder=(58, 0, 12), Elbow=(128, 0, 0), Wrist=(34, 0, 0), Hand=(.8, .1, 0)))

SPEC = {
    "pace": .9, "runs": (.6, 1.4), "stride": (2.6, .30), "stance": .46, "lift": (.05, .10), "crouch": .03, "hunch": 9, "runLean": 6, "bob": .008, "sway": .022, "ball": .7,
    "heft": {"drop": .005, "surge": .003, "chest": 1.6, "roll": 1.4, "head": 1.0, "arm": 2.4, "lag": .15, "idle": 1.6},
    "hipTurn": 7, "chestTurn": 6, "hipRoll": 4, "kneeOut": .30, "wide": 1.15, "breath": (.22, 1.6), "headPitch": 0, "headLoose": 0, "grip": .22, "rock": 0,
    "arms": {"shoulder": (6, 0, 5), "elbow": (16, 0, 0), "wrist": (-6, 0, 0), "hang": .9, "walk": 7, "run": 16, "pump": 4},
    "habit": {"every": (2.6, 6.5), "turn": 34, "nod": 6, "tilt": 38, "speed": 4.5},                               # the head goes over onto its side, like an animal that heard something
    # on all fours from the first step: feet and hands crosswise, the hands wide apart and flat on the ground
    "gallop": {"from": .8, "after": .12, "wide": 1.55, "reach": .80, "order": (0, .50, .56, .06), "pitch": -58, "flex": 4, "waist": -22, "drop": -.34, "bounce": .014, "shift": .16, "phase": .4, "palm": 66, "head": 2, "hand": 1.72},
    "jaw": {"shut": -4, "wide": 30, "rest": .10, "pant": .12},
    "hang": {},
    # glass and light: it covers the face that isn't its own
    "Stunned": {
        "Hips": (6, 8, 0), "Waist": (12, 22, 0), "Head": (-10, 46, 20), "Shift": (0, -.05, .06), "Knees": (.3, 0, 0),
        "LeftShoulder": (40, 0, -4), "LeftElbow": (98, 0, 0), "LeftWrist": (34, 0, 0), "LeftHand": (.1, 1, 0), "RightShoulder": (62, 0, 14), "RightElbow": (62, 0, 0), "RightWrist": (-20, 0, 0), "RightHand": (0, 1, 0),
    },
    "Poses": {
        "Still": {"Waist": (-2, 0, 0), "Head": (0, 0, 26)},
        # how he waits in the roller until it is his turn (quindejason, 28 Dec 2026: "before he is animated have him do a little pose"): squatting on his toes, the long arms down
        # between his knees, the head on its side, looking up at you. Then he rises into "Loom"
        "Wait": dict({"rooted": True, "Jaw": (.12, 0, 0), "Hips": (-34, 0, 0), "Waist": (-30, 0, 0), "Head": (34, 8, 40), "Shift": (0, -.40, .06), "Knees": (1.0, 0, 0), "Heel": (24, 0, 0), "LeftStep": (.10, .10, 14), "RightStep": (.10, .10, 14)},
                     **pair(Shoulder=(88, 0, 6), Elbow=(46, 0, 0), Wrist=(-66, 0, 0), Hand=(.1, .9, 0))),
        # the roller's end picture, seen from below: at its full height, both arms lifted towards the glass with the long hands hanging from them, the head on its side, the jaw all the way down.
        # It must not bend: the name covers the lower part of the picture, and bent down it was behind it. Hands turned up look like giving up. Look at it with reel_look.py
        "Loom": dict({"Jaw": (1, 0, 0), "Hips": (-3, 0, 0), "Waist": (-14, 0, 0), "Head": (-2, 0, 38), "Shift": (0, 0, 0)}, **pair(Shoulder=(88, 0, 16), Elbow=(20, 0, 0), Wrist=(-70, 0, 0), Hand=(.1, 1, 0))),
        # what it was: bent down, the face close to yours. For a film
        "Bend": dict({"Hips": (-10, 0, 0), "Waist": (-20, 0, 0), "Head": (-6, 0, 34), "Shift": (0, -.05, .03)}, **pair(Shoulder=(34, 0, 8), Elbow=(22, 0, 0), Hand=(.1, .7, 0))),
        "Lunge": dict({"Hips": (-16, 0, 0), "Waist": (-20, 0, 0), "Head": (2, 0, 0), "Shift": (0, -.07, .06), "Knees": (.35, 0, 0)}, **pair(Shoulder=(84, 0, 16), Elbow=(14, 0, 0), Wrist=(16, 0, 0), Hand=(0, 1, 0))),
        "Folded": dict(FOLDED, rooted=True),
        # it reels you in: both hands hold a head that isn't there yet
        "Reel": dict({"Hips": (-6, 0, 0), "Waist": (-12, 0, 0), "Head": (-10, 0, 0), "Shift": (0, -.05, .02)}, **pair(Shoulder=(78, 0, -4), Elbow=(28, 0, 0), Wrist=(18, 0, 0), Hand=(.4, .4, 0))),
    },
    "Acts": {
        # the hook: one long arm goes out past you, open and harmless, and comes back shut
        "Swing": {"low": 14, "long": 1.35, "blendOut": .35, "stand": 1, "hit": .62, "keys": [
            (0, {}),
            (.18, {"Jaw": (.6, 0, 0), "Hips": (8, -10, 0), "Waist": (16, -24, 0), "Head": (6, 4, 0), "Shift": (0, .01, .04), "RightShoulder": (30, 0, 58), "RightElbow": (70, 0, 0), "RightWrist": (-10, 0, 0), "RightHand": (0, 1, 0), "LeftShoulder": (40, 0, 24), "LeftElbow": (60, 0, 0), "LeftHand": (0, 1, 0)}),
            (.45, {"Jaw": (1, 0, 0), "Hips": (-26, 12, 0), "Waist": (-26, 40, 0), "Head": (6, -4, 0), "Shift": (0, -.13, -.10), "Knees": (.45, 0, 0), "RightShoulder": (116, 0, -12), "RightElbow": (0, 0, 0), "RightWrist": (-8, 0, 0), "RightHand": (-.1, 1, 0), "LeftShoulder": (-14, 0, 30), "LeftElbow": (30, 0, 0), "LeftHand": (0, 1, 0), "RightStep": (.1, 1.5, 0), "LeftStep": (.1, -.9, 0)}, "snap"),
            (.55, {"Jaw": (1, 0, 0), "Hips": (-27, 12, 0), "Waist": (-27, 38, 0), "Head": (4, -4, 12), "Shift": (0, -.14, -.10), "Knees": (.45, 0, 0), "RightShoulder": (110, 0, -20), "RightElbow": (2, 0, 0), "RightWrist": (44, 0, 0), "RightHand": (.6, .7, 0), "LeftShoulder": (-14, 0, 30), "LeftElbow": (30, 0, 0), "LeftHand": (0, 1, 0), "RightStep": (.1, 1.5, 0), "LeftStep": (.1, -.9, 0)}),
            (.70, {"Jaw": (.8, 0, 0), "Hips": (-20, 0, 0), "Waist": (-22, -18, 0), "Head": (0, 2, 16), "Shift": (0, -.11, -.06), "Knees": (.4, 0, 0), "RightShoulder": (90, 0, 22), "RightElbow": (16, 0, 0), "RightWrist": (52, 0, 0), "RightHand": (.9, .35, 0), "LeftShoulder": (16, 0, 24), "LeftElbow": (26, 0, 0), "LeftHand": (0, 1, 0), "RightStep": (.1, 1.2, 0), "LeftStep": (.1, -.7, 0)}),
            (.90, {"Jaw": (.4, 0, 0), "Hips": (-6, -14, 0), "Waist": (-10, -34, 0), "Head": (-4, 10, 24), "Shift": (0, -.07, .01), "RightShoulder": (48, 0, 12), "RightElbow": (84, 0, 0), "RightWrist": (46, 0, 0), "RightHand": (1, .2, 0), "LeftShoulder": (30, 0, 16), "LeftElbow": (34, 0, 0), "RightStep": (.05, .7, 0), "LeftStep": (.05, -.3, 0)}, "snap"),
            (1.35, {}),
        ]},
        # the second ability: he goes down on all fours like a cat, and springs. .35 down there, half a second in the air (Shared/Config, Second)
        "Lunge": {"long": 1.6, "stand": 1, "blendIn": .08, "blendOut": .4, "keys": [
            (0, {}),
            (.20, dict({"Jaw": (.35, 0, 0), "Hips": (-50, 0, 0), "Waist": (-26, 0, 0), "Head": (46, 0, 12), "Shift": (0, -.34, .20), "Knees": (.7, 0, 0), "Heel": (18, 0, 0)}, **pair(Shoulder=(100, 0, 26), Elbow=(34, 0, 0), Wrist=(-50, 0, 0), Hand=(.1, 1, 0)))),
            (.35, dict({"Jaw": (.5, 0, 0), "Hips": (-52, 0, 0), "Waist": (-28, 0, 0), "Head": (50, 0, -8), "Shift": (0, -.38, .28), "Knees": (.8, 0, 0), "Heel": (24, 0, 0)}, **pair(Shoulder=(110, 0, 28), Elbow=(26, 0, 0), Wrist=(-54, 0, 0), Hand=(.1, 1, 0)))),
            (.47, dict({"Jaw": (1, 0, 0), "Hips": (-66, 0, 0), "Waist": (4, 0, 0), "Head": (46, 0, 0), "Shift": (0, -.10, -.10), "Heel": (40, 0, 0), "LeftStep": (.30, -1.5, 0), "RightStep": (.36, -1.9, 0)}, **pair(Shoulder=(142, 0, 30), Elbow=(4, 0, 0), Wrist=(-10, 0, 0), Hand=(-.1, 1, 0))), "snap"),
            (.74, dict({"Jaw": (1, 0, 0), "Hips": (-58, 0, 0), "Waist": (-16, 0, 0), "Head": (46, 0, 0), "Shift": (0, -.14, -.08), "Heel": (30, 0, 0), "LeftStep": (.26, -.9, 0), "RightStep": (.30, -1.2, 0)}, **pair(Shoulder=(124, 0, 14), Elbow=(10, 0, 0), Wrist=(16, 0, 0), Hand=(.35, .9, 0)))),
            (.90, dict({"Jaw": (.7, 0, 0), "Hips": (-50, 0, 0), "Waist": (-34, 0, 0), "Head": (44, 0, 0), "Shift": (0, -.36, .04), "Knees": (.7, 0, 0)}, **pair(Shoulder=(114, 0, 20), Elbow=(26, 0, 0), Wrist=(-44, 0, 0), Hand=(.1, 1, 0)))),
            (1.6, {}),
        ]},
        # out of somebody's skin (quindejason: "a cool animation of him jumping out the skin"). At 0 he is still pressed together inside it, and it tears
        "Burst": {"long": 1.6, "stand": 1, "blendIn": .01, "blendOut": .4, "keys": [
            (0, dict({"Hips": (-14, 0, 0), "Waist": (-30, 0, 0), "Head": (-46, 0, 0), "Shift": (0, -.30, .05), "Knees": (.3, 0, 0)}, **pair(Shoulder=(44, 0, -8), Elbow=(132, 0, 0), Wrist=(20, 0, 0), Hand=(.8, .1, 0)))),
            (.11, dict({"Jaw": (1, 0, 0), "Hips": (-10, 0, 0), "Waist": (16, 0, 0), "Head": (22, 0, 14), "Shift": (0, -.10, 0), "Knees": (.4, 0, 0), "Heel": (30, 0, 0)}, **pair(Shoulder=(76, 0, 74), Elbow=(40, 0, 0), Wrist=(-30, 0, 0), Hand=(-.1, 1, 0))), "snap"),
            (.24, dict({"Jaw": (1, 0, 0), "Hips": (-62, 0, 0), "Waist": (2, 0, 0), "Head": (46, 0, 0), "Shift": (0, -.08, -.10), "Heel": (40, 0, 0), "LeftStep": (.30, -1.3, 0), "RightStep": (.40, -1.9, 0)}, **pair(Shoulder=(140, 0, 34), Elbow=(4, 0, 0), Wrist=(-10, 0, 0), Hand=(-.1, 1, 0))), "snap"),
            (.44, dict({"Jaw": (1, 0, 0), "Hips": (-56, 0, 0), "Waist": (-18, 0, 0), "Head": (46, 0, 0), "Shift": (0, -.16, -.06), "Heel": (30, 0, 0), "LeftStep": (.24, -.8, 0), "RightStep": (.28, -1.1, 0)}, **pair(Shoulder=(120, 0, 14), Elbow=(12, 0, 0), Wrist=(16, 0, 0), Hand=(.35, .9, 0)))),
            (.62, dict({"Jaw": (.8, 0, 0), "Hips": (-48, 0, 0), "Waist": (-34, 0, 0), "Head": (42, 0, 20), "Shift": (0, -.36, .04), "Knees": (.7, 0, 0)}, **pair(Shoulder=(114, 0, 20), Elbow=(26, 0, 0), Wrist=(-44, 0, 0), Hand=(.1, 1, 0)))),
            (1.6, {}),
        ]},
        # its voice is its joints: from the hips up, one after the other, each a crack
        "Crack": {"long": 2.2, "stand": 1, "blendIn": .08, "blendOut": .4, "keys": [
            (0, {}),
            (.30, dict({"Hips": (4, 0, 7), "Waist": (2, 0, -12), "Head": (0, 0, 14)}, **pair(Hand=(.9, 0, 0))), "snap"),
            (.62, dict({"Jaw": (.35, 0, 0), "Hips": (4, 0, -5), "Waist": (8, 16, 12), "Head": (4, -10, -26)}, **pair(Shoulder=(10, 0, 26), Elbow=(50, 0, 0), Hand=(1, 0, 0))), "snap"),
            (.94, dict({"Jaw": (.8, 0, 0), "Hips": (6, 0, 0), "Waist": (18, -10, 0), "Head": (14, 12, 48)}, **pair(Shoulder=(16, 0, 44), Elbow=(24, 0, 0), Hand=(0, 1, 0))), "snap"),
            (1.60, dict({"Jaw": (1, 0, 0), "Hips": (6, 0, 0), "Waist": (20, 0, 0), "Head": (20, 0, 62)}, **pair(Shoulder=(18, 0, 50), Elbow=(16, 0, 0), Hand=(-.1, 1, 0)))),
            (1.76, {"Head": (0, 0, 0)}, "snap"),
            (2.2, {}),
        ]},
        # puts the face on: folds up to the size of a person. At the end the game shows the copy instead
        # it stays folded until the copy is there: that comes a moment after 1.6 s over the internet, and it stood up for that moment
        "Fold": {"long": 2.4, "stand": 1, "blendOut": .4, "keys": [
            (0, {}),
            (.35, dict({"Hips": (4, 0, 0), "Waist": (12, 0, 0), "Head": (10, 0, 30)}, **pair(Shoulder=(20, 0, 34), Elbow=(30, 0, 0), Hand=(0, 1, 0)))),
            (.70, dict({"Hips": (-10, 0, 4), "Waist": (-26, 14, 0), "Head": (-20, 0, -20), "Shift": (0, -.12, .03)}, **pair(Shoulder=(60, 0, 20), Elbow=(60, 0, 0), Hand=(.6, .3, 0))), "snap"),
            (1.05, dict({"Hips": (-24, 0, -3), "Waist": (-36, -8, 0), "Head": (-44, 0, 14), "Shift": (0, -.28, .05), "Heel": (0, 0, 0)}, **pair(Shoulder=(78, 0, 10), Elbow=(74, 0, 0), Hand=(.8, .2, 0))), "snap"),
            (1.45, FOLDED, "snap"),
            (1.6, FOLDED),
        ]},
        # and off again: it stands up out of itself, neck last
        "Unfold": {"long": 1.2, "stand": 1, "blendIn": .01, "blendOut": .35, "keys": [
            (0, FOLDED),
            (.25, dict({"Hips": (-18, 0, 0), "Waist": (-40, 0, 0), "Head": (-60, 0, 0), "Shift": (0, -.20, .04)}, **pair(Shoulder=(62, 0, 40), Elbow=(70, 0, 0), Hand=(.2, 1, 0))), "snap"),
            (.55, dict({"Hips": (2, 0, 0), "Waist": (-10, 0, 0), "Head": (-50, 0, 10), "Shift": (0, -.04, 0)}, **pair(Shoulder=(20, 0, 58), Elbow=(26, 0, 0), Hand=(0, 1, 0)))),
            (.80, dict({"Jaw": (1, 0, 0), "Hips": (4, 0, 0), "Waist": (12, 0, 0), "Head": (14, 0, -18)}, **pair(Shoulder=(8, 0, 36), Elbow=(10, 0, 0), Hand=(0, 1, 0))), "snap"),
            (1.2, {}),
        ]},
        # through a crawl hole (never a window): arms, then the neck, then the rest is pulled after them
        "Squeeze": {"long": 2.2, "blendIn": .1, "blendOut": .3, "keys": [
            (0, {}),
            (.45, dict({"Hips": (-26, 0, 0), "Waist": (-34, 0, 0), "Head": (4, 0, 0), "Shift": (0, -.18, .02)}, **pair(Shoulder=(118, 0, -4), Elbow=(4, 0, 0), Hand=(0, .8, 0)))),
            (1.0, dict({"Hips": (-50, 0, 8), "Waist": (-32, 0, 0), "Head": (0, 0, 40), "Shift": (0, -.26, -.05), "LeftStep": (0, -1.2, 0), "RightStep": (0, -1.6, 0), "Heel": (-30, 0, 0)}, **pair(Shoulder=(128, 0, -6), Elbow=(30, 0, 0), Hand=(.7, .3, 0)))),
            (1.6, dict({"Hips": (-44, 0, -8), "Waist": (-26, 0, 0), "Head": (0, 0, -30), "Shift": (0, -.28, -.05), "LeftStep": (0, -.9, 0), "RightStep": (0, -.4, 0), "Heel": (-20, 0, 0)}, **pair(Shoulder=(86, 0, 8), Elbow=(50, 0, 0), Hand=(.4, .6, 0)))),
            (2.2, {}),
        ]},
    },
    # The Borrowed Face: it brings you to your knees, holds your head and looks. Then it folds, and you stand up and walk away without yourself
    "Kill": [
        (0, dict({"Hips": (-10, 0, 0), "Waist": (-14, 0, 0), "Head": (0, 0, 0)}, **pair(Shoulder=(84, 0, 16), Elbow=(10, 0, 0), Hand=(0, 1, 0)))),
        (.26, dict({"Hips": (-12, 0, 0), "Waist": (-26, 0, 0), "Head": (-20, 0, 0), "Shift": (0, -.09, .04)}, **pair(Shoulder=(92, 0, -3), Elbow=(22, 0, 0), Wrist=(6, 0, 0), Hand=(.35, .3, 0))), "snap"),
        (.70, dict({"Jaw": (.25, 0, 0), "Hips": (-14, 0, 0), "Waist": (-34, 0, 0), "Head": (-28, 0, 26), "Shift": (0, -.13, .05)}, **pair(Shoulder=(88, 0, -3), Elbow=(38, 0, 0), Wrist=(4, 0, 0), Hand=(.35, .3, 0)))),
        (1.25, dict({"Jaw": (.85, 0, 0), "Hips": (-14, 0, 0), "Waist": (-36, 0, 0), "Head": (-30, 0, 32), "Shift": (0, -.14, .05)}, **pair(Shoulder=(88, 0, -3), Elbow=(40, 0, 0), Wrist=(4, 0, 0), Hand=(.35, .3, 0)))),
        (1.45, dict({"Hips": (-12, 0, 5), "Waist": (-26, 12, 0), "Head": (-30, 0, -24), "Shift": (0, -.16, .10)}, **pair(Shoulder=(58, 0, 24), Elbow=(56, 0, 0), Hand=(.7, .2, 0))), "snap"),
        (1.70, dict(FOLDED), "snap"),
        (2.0, dict(FOLDED)),
    ],
    # it stays on its knees and looks after itself. "gone": there is nobody there when the others come
    "Victim": {"near": 4.9, "limp": 1.5, "long": 3, "sure": 1.3, "kneel": True, "ends": "gone", "from": 5, "fight": (58, 24, 70), "loose": (4, 8, 12), "keys": [
        (.26, (0, -1.9, -5.05), (0, .10, 1), (0, 1, -.10), "snap"),
        (.70, (0, -2.40, -4.85), (0, .22, 1), (0, 1, -.22)),
        (1.25, (0, -2.40, -4.85), (0, .24, 1), (0, 1, -.24)),
        (1.50, (0, -2.5, -4.90), (0, -.14, 1), (0, 1, .14)),
        (3.0, (0, -2.55, -4.90), (0, .06, 1), (0, 1, -.06)),
    ]},
}

import pulls                                                                    # Pull and PullLow: tracks and hands as places, too long for here
SPEC["Acts"].update(pulls.acts())
