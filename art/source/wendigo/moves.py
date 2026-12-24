"""How the Wendigo carries itself, and everything it does. The same tables go into the game (tools/moves_out.py writes them).
Angles as in Shared/Moves: x tips back (+) or forward (-), y turns left (+), z rolls; arms +x forward and up, +z outwards, mirrored.
It moves like a deer that has learned to stand: every foot is lifted, held and set down without a sound, and between steps it is perfectly still."""
WHO, ROAR = "the Wendigo", "Call"

SPEC = {
    "stride": (5.0, .30), "stance": .46, "lift": (.17, .20), "wade": .55, "crouch": .012, "hunch": 5, "runLean": 15, "bob": .012, "sway": .020, "ball": 1.15, "flick": .72,
    "hipTurn": 6, "chestTurn": 6, "hipRoll": 3, "kneeOut": .22, "wide": .95, "breath": (.15, 1.0), "headPitch": -2, "headLoose": 0, "grip": .10, "rock": .5,
    "arms": {"shoulder": (3, 0, 2), "elbow": (6, 0, 0), "wrist": (0, 0, 0), "hang": .85, "walk": 13, "run": 24, "pump": 16},
    "habit": {"every": (1.8, 5.5), "turn": 30, "nod": 5, "tilt": 14, "speed": 5.5},                                  # holds still, then the head snaps round
    "jaw": {"shut": 0, "wide": 33, "rest": .04, "pant": .05},
    "hang": {"ManeFront": ("UpperTorso", .60, 2.0), "ManeBack": ("UpperTorso", .22, 1.5), "LeftMane": ("UpperTorso", .45, 2.0), "RightMane": ("UpperTorso", .45, 2.0),
             "LeftFur": ("LowerTorso", .60, 1.5), "RightFur": ("LowerTorso", .60, 1.5)},
    # the antlers catch on the ground, and it has to tear them loose
    "Stunned": {
        "Hips": (-30, 0, 0), "Waist": (-46, 12, 0), "Head": (-96, 12, 18), "Shift": (0, -.26, .05), "Knees": (.5, 0, 0), "Heel": (24, 0, 0), "Jaw": (.8, 6, 0),
        "LeftShoulder": (78, 0, 22), "RightShoulder": (66, 0, 26), "LeftElbow": (26, 0, 0), "RightElbow": (34, 0, 0), "LeftWrist": (28, 0, 0), "RightWrist": (20, 0, 0), "LeftHand": (.1, 1, 0), "RightHand": (.1, 1, 0),
    },
    "Poses": {
        "Still": {"Hips": (-2, 0, 0), "Waist": (-4, 0, 0), "Head": (-4, 0, 0)},
        # bends down to look in at you, and holds its head like somebody listening
        "Loom": {"Hips": (-12, 0, 0), "Waist": (-26, 6, 0), "Head": (-10, 0, 17), "Shift": (0, -.06, .04), "LeftShoulder": (30, 0, 12), "RightShoulder": (18, 0, 8), "LeftElbow": (34, 0, 0), "RightElbow": (26, 0, 0), "LeftHand": (.05, .8, 0), "RightHand": (.05, .8, 0), "Jaw": (.12, 0, 0)},
        "Lunge": {"Hips": (-22, 0, 0), "Waist": (-34, 0, 0), "Head": (-16, 0, -10), "Shift": (0, -.08, .10), "LeftShoulder": (88, 0, 26), "RightShoulder": (96, 0, 26), "LeftElbow": (24, 0, 0), "RightElbow": (16, 0, 0), "LeftWrist": (28, 0, 0), "RightWrist": (28, 0, 0), "LeftHand": (0, 1, 0), "RightHand": (0, 1, 0), "Jaw": (1, 0, 0)},
        # a bare tree: feet together, arms down, the skull hidden against its chest, and only the antlers up
        "Tree": {"rooted": True, "Hips": (3, 0, 0), "Waist": (16, 0, 0), "Head": (-20, 0, 0), "LeftShoulder": (-14, 0, -8), "RightShoulder": (-14, 0, -8), "LeftElbow": (-14, 0, 0), "RightElbow": (-14, 0, 0), "LeftWrist": (4, 0, 0), "RightWrist": (4, 0, 0),
                 "LeftHand": (0, 0, 0), "RightHand": (0, 0, 0), "LeftStep": (-.30, 0, -6), "RightStep": (-.30, 0, -6), "Knees": (.05, 0, 0), "Jaw": (0, 0, 0)},
        # too tall for a door: one antler first, then the other
        "Door": {"Hips": (-24, 0, 0), "Waist": (-34, 10, 0), "Head": (-8, 8, 46), "Shift": (0, -.15, .06), "LeftShoulder": (70, 0, 34), "RightShoulder": (60, 0, 38), "LeftElbow": (40, 0, 0), "RightElbow": (40, 0, 0), "LeftHand": (.2, 1, 0), "RightHand": (.2, 1, 0)},
        # low over something on the ground, eating and never filled
        "Feed": {"rooted": True, "Hips": (-26, 0, 0), "Waist": (-44, 0, 0), "Head": (-58, 0, 8), "Shift": (0, -.42, .10), "Knees": (.6, 0, 0), "Heel": (44, 0, 0), "LeftStep": (.3, 1.2, 12), "RightStep": (.3, 1.2, 12), "Jaw": (.35, 0, 1), "LeftShoulder": (72, 0, 12), "RightShoulder": (72, 0, 12), "LeftElbow": (30, 0, 0), "RightElbow": (30, 0, 0), "LeftHand": (.3, .8, 0), "RightHand": (.3, .8, 0)},
    },
    "Acts": {
        # draws one arm back as slowly as it can, then rakes it round flat
        "Swing": {"long": 1.2, "blendOut": .35, "hit": .58, "keys": [
            (0, {}),
            (.44, {"Hips": (-6, -16, 0), "Waist": (-12, -44, -6), "Head": (-8, 10, 8), "Shift": (0, -.05, .04), "RightShoulder": (52, 0, 78), "RightElbow": (62, 0, 0), "RightWrist": (-14, 0, 0), "RightHand": (0, 1, 0), "LeftShoulder": (46, 0, 8), "LeftElbow": (24, 0, 0), "LeftHand": (.1, .7, 0), "Jaw": (.2, 0, 0), "RightStep": (.15, -.5, 8)}),
            (.62, {"Hips": (-16, 20, 0), "Waist": (-30, 40, 5), "Head": (-14, -8, -6), "Shift": (0, -.09, -.06), "RightShoulder": (84, 0, 0), "RightElbow": (6, 0, 0), "RightWrist": (16, 0, 0), "RightHand": (.15, 1, 0), "LeftShoulder": (-10, 0, 22), "LeftElbow": (30, 0, 0), "Jaw": (1, 0, 0), "RightStep": (.1, 1.0, 0)}, "snap"),
            (.80, {"Hips": (-12, 34, 0), "Waist": (-24, 62, 6), "Head": (-10, -20, -4), "Shift": (0, -.07, -.06), "RightShoulder": (64, 0, -36), "RightElbow": (26, 0, 0), "RightWrist": (-16, 0, 0), "RightHand": (.55, .4, 0), "LeftShoulder": (-14, 0, 24), "LeftElbow": (34, 0, 0), "Jaw": (.7, 0, 0), "RightStep": (.1, 1.0, 0)}),
            (1.2, {}),
        ]},
        # stops dead, lifts its chin, and lets its jaw hang open. The voice that comes out is not its own, and nothing in its face moves
        "Call": {"long": 3.2, "blendIn": .10, "blendOut": .5, "keys": [
            (0, {}),
            (.25, {"Hips": (-2, 0, 0), "Waist": (-4, 0, 0), "Head": (-6, 0, 0), "Jaw": (0, 0, 0), "LeftHand": (.1, 0, 0), "RightHand": (.1, 0, 0)}),
            (.85, {"Hips": (2, 0, 0), "Waist": (6, 0, 0), "Head": (20, 0, 14), "Jaw": (.95, 0, 0), "LeftShoulder": (-6, 0, 6), "RightShoulder": (-6, 0, 6), "LeftHand": (0, .4, 0), "RightHand": (0, .4, 0)}),
            (2.55, {"Hips": (2, 0, 0), "Waist": (7, 0, 0), "Head": (22, 0, 17), "Jaw": (1, 0, 0), "LeftShoulder": (-7, 0, 7), "RightShoulder": (-7, 0, 7), "LeftHand": (0, .5, 0), "RightHand": (0, .5, 0)}),
            (2.75, {"Hips": (0, 0, 0), "Waist": (0, 0, 0), "Head": (2, 0, 4), "Jaw": (0, 0, 0)}, "snap"),
            (3.2, {}),
        ]},
    },
    # The Cage: you are on your back; the antlers stab into the snow on both sides of you like bars, and the skull comes down between them
    "Kill": [
        (0, {"Hips": (-10, 0, 0), "Waist": (-20, 0, 0), "Head": (-10, 0, 0), "LeftShoulder": (84, 0, 14), "RightShoulder": (84, 0, 14), "LeftElbow": (20, 0, 0), "RightElbow": (20, 0, 0), "LeftHand": (0, 1, 0), "RightHand": (0, 1, 0), "Jaw": (.5, 0, 0)}),
        (.26, {"Hips": (-26, 0, 0), "Waist": (-40, 0, 0), "Head": (-34, 0, 0), "Shift": (0, -.12, .0), "LeftShoulder": (80, 0, 6), "RightShoulder": (80, 0, 6), "LeftElbow": (6, 0, 0), "RightElbow": (6, 0, 0), "LeftWrist": (30, 0, 0), "RightWrist": (30, 0, 0), "LeftHand": (.1, 1, 0), "RightHand": (.1, 1, 0), "Jaw": (.6, 0, 0), "Knees": (.5, 0, 0)}, "snap"),
        (.55, {"Hips": (-26, 0, 0), "Waist": (-30, 0, 0), "Head": (-30, 0, 0), "Shift": (0, -.14, .02), "LeftShoulder": (74, 0, 24), "RightShoulder": (74, 0, 24), "LeftElbow": (20, 0, 0), "RightElbow": (20, 0, 0), "LeftWrist": (30, 0, 0), "RightWrist": (30, 0, 0), "LeftHand": (.1, 1, 0), "RightHand": (.1, 1, 0), "Jaw": (.2, 0, 0), "Knees": (.6, 0, 0)}),
        (0.78, {"Hips": (-44, 0, 0), "Waist": (-54, 0, 0), "Head": (-118, 0, 0), "Shift": (0, -0.45, 0), "LeftShoulder": (86, 0, 44), "RightShoulder": (86, 0, 44), "LeftElbow": (60, 0, 0), "RightElbow": (60, 0, 0), "LeftWrist": (12, 0, 0), "RightWrist": (12, 0, 0), "LeftHand": (.1, 1, 0), "RightHand": (.1, 1, 0), "Jaw": (0, 0, 0), "Heel": (46, 0, 0), "Knees": (.75, 0, 0), "LeftStep": (.6, 1.3, 16), "RightStep": (.6, 1.3, 16)}, "snap"),
        (1.12, {"Hips": (-44, 0, 0), "Waist": (-53, 0, 0), "Head": (-114, 0, 4), "Shift": (0, -0.44, 0), "LeftShoulder": (86, 0, 44), "RightShoulder": (86, 0, 44), "LeftElbow": (58, 0, 0), "RightElbow": (58, 0, 0), "LeftWrist": (12, 0, 0), "RightWrist": (12, 0, 0), "LeftHand": (.1, 1, 0), "RightHand": (.1, 1, 0), "Jaw": (0.05, 0, 0), "Heel": (46, 0, 0), "Knees": (.75, 0, 0), "LeftStep": (.6, 1.3, 16), "RightStep": (.6, 1.3, 16)}),
        (1.66, {"Hips": (-42, 0, 0), "Waist": (-54, 0, 0), "Head": (-94, 0, -5), "Shift": (0, -0.43, 0), "LeftShoulder": (82, 0, 42), "RightShoulder": (82, 0, 42), "LeftElbow": (55, 0, 0), "RightElbow": (55, 0, 0), "LeftWrist": (16, 0, 0), "RightWrist": (16, 0, 0), "LeftHand": (.1, 1, 0), "RightHand": (.1, 1, 0), "Jaw": (0.35, 0, 0), "Heel": (46, 0, 0), "Knees": (.75, 0, 0), "LeftStep": (.6, 1.3, 16), "RightStep": (.6, 1.3, 16)}),
        (2.0, {"Hips": (-46, 0, 0), "Waist": (-52, 0, 0), "Head": (-88, 0, 0), "Shift": (0, -0.46, 0), "LeftShoulder": (80, 0, 46), "RightShoulder": (80, 0, 46), "LeftElbow": (68, 0, 0), "RightElbow": (68, 0, 0), "LeftWrist": (16, 0, 0), "RightWrist": (16, 0, 0), "LeftHand": (.1, 1, 0), "RightHand": (.1, 1, 0), "Jaw": (1, 0, 0), "Heel": (46, 0, 0), "Knees": (.75, 0, 0), "LeftStep": (.6, 1.3, 16), "RightStep": (.6, 1.3, 16)}, "snap"),
    ],
    # where that puts you: { seconds, the middle of your body, where you face, where your head points }
    "Victim": {"near": 3.0, "limp": 1.78, "astride": 1.55, "fight": (60, 40, 70), "loose": (4, 34, 14), "keys": [
        (.26, (0, -5.35, -2.4), (0, 1, .05), (0, .05, -1), "snap"),
        (.60, (0, -5.35, -.85), (0, 1, .12), (0, .12, -1)),
        (1.12, (0, -5.35, -.85), (0, 1, .12), (.04, .12, -1)),
        (1.66, (0, -5.35, -.80), (0, 1, .12), (-.03, .12, -1)),
        (2.0, (0, -5.35, -.75), (0, 1, .04), (0, .04, -1)),
    ]},
}
