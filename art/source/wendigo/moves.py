"""How the Wendigo carries itself, and everything it does. The same tables go into the game (tools/moves_out.py writes them).
Angles as in Shared/Moves: x tips back (+) or forward (-), y turns left (+), z rolls; arms +x forward and up, +z outwards, mirrored.
It moves like a deer that has learned to stand: every foot is lifted, held and set down without a sound, and between steps it is perfectly still."""
WHO, ROAR = "the Wendigo", "Call"

# down over somebody, both hands flat on the ground
DOWN = {"Hips": (-49, 0, 0), "Waist": (-62, 0, 0), "Shift": (0, -.53, 0), "LeftShoulder": (86, 0, 44), "RightShoulder": (86, 0, 44), "LeftElbow": (60, 0, 0), "RightElbow": (60, 0, 0),
        "LeftWrist": (12, 0, 0), "RightWrist": (12, 0, 0), "LeftHand": (.1, 1, 0), "RightHand": (.1, 1, 0), "Heel": (46, 0, 0), "Knees": (.75, 0, 0), "LeftStep": (.6, 1.3, 16), "RightStep": (.6, 1.3, 16)}

def down(shoulder, elbow, wrist):
    """Both hands flat on the ground (worked out with tools/pose.py's arms)."""
    return {k + j: v for k in ("Left", "Right") for j, v in (("Shoulder", shoulder), ("Elbow", elbow), ("Wrist", wrist))}


SPEC = {
    "stride": (5.0, .30), "stance": .46, "lift": (.17, .20), "wade": .55, "crouch": .012, "hunch": 5, "runLean": 15, "bob": 0, "sway": .034, "ball": 1.15, "flick": .72,
    "heft": {"drop": .048, "surge": .020, "chest": 5, "roll": 3, "head": 4, "arm": 12, "lag": .15, "idle": 1.0},
    # fast, it goes down on all fours like the animal it wears
    "gallop": {"from": 11, "after": .7, "wide": 1.0, "reach": .50, "order": (0, .13, .50, .63), "pitch": -56, "flex": 14, "waist": -22, "drop": -.25, "bounce": .045, "shift": .12, "phase": .4, "palm": 62, "hand": 2.1, "head": 14},
    "hipTurn": 10, "chestTurn": 10, "hipRoll": 5, "kneeOut": .22, "wide": .95, "breath": (.15, 1.0), "headPitch": -2, "headLoose": 0, "grip": .10, "rock": .5,
    "arms": {"shoulder": (-3, 0, 3), "elbow": (5, 0, 0), "wrist": (0, 0, 0), "hang": .85, "walk": 23, "run": 32, "pump": 20},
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
        # from behind a tree on its right: a hand around the trunk, one antler, the skull, and then the rest of it, in no hurry at all
        "Peek": {"long": 7.0, "blendIn": .5, "blendOut": 1.4, "keys": [
            (0, {}),
            (1.5, {"Hips": (-4, 0, 5), "Waist": (-8, -8, 12), "Head": (-4, -6, 15), "Shift": (0, -.03, 0), "RightShoulder": (74, 0, 30), "RightElbow": (46, 0, 0), "RightWrist": (-22, 0, 0), "RightHand": (.35, .9, 0), "LeftShoulder": (8, 0, 4), "LeftElbow": (22, 0, 0), "LeftHand": (.1, .8, 0)}),
            (3.0, {"Hips": (-5, 0, 6), "Waist": (-11, -10, 14), "Head": (-6, -8, 25), "Shift": (0, -.04, 0), "RightShoulder": (76, 0, 32), "RightElbow": (50, 0, 0), "RightWrist": (-22, 0, 0), "RightHand": (.45, .9, 0), "LeftShoulder": (12, 0, 5), "LeftElbow": (28, 0, 0), "LeftHand": (.15, .8, 0)}),
            (4.7, {"Hips": (-8, 0, 2), "Waist": (-17, -4, 4), "Head": (-10, -4, 12), "Shift": (0, -.05, 0), "RightShoulder": (58, 0, 40), "RightElbow": (38, 0, 0), "RightWrist": (-12, 0, 0), "RightHand": (.3, 1, 0), "LeftShoulder": (24, 0, 12), "LeftElbow": (34, 0, 0), "LeftHand": (.2, 1, 0)}),
            (7.0, {"Hips": (-10, 0, 0), "Waist": (-22, 0, 0), "Head": (-12, 0, 0), "LeftShoulder": (26, 0, 18), "RightShoulder": (26, 0, 18), "LeftElbow": (32, 0, 0), "RightElbow": (32, 0, 0), "LeftHand": (.2, 1, 0), "RightHand": (.2, 1, 0)}),
        ]},
        # draws one arm back as slowly as it can, then rakes it round flat
        "Swing": {"long": 1.2, "blendOut": .35, "stand": 1, "hit": .58, "keys": [
            (0, {}),
            (.44, {"Hips": (-6, -16, 0), "Waist": (-12, -44, -6), "Head": (-8, 10, 8), "Shift": (0, -.05, .04), "RightShoulder": (52, 0, 78), "RightElbow": (62, 0, 0), "RightWrist": (-14, 0, 0), "RightHand": (0, 1, 0), "LeftShoulder": (46, 0, 8), "LeftElbow": (24, 0, 0), "LeftHand": (.1, .7, 0), "Jaw": (.2, 0, 0), "RightStep": (.15, -.5, 8)}),
            (.62, {"Hips": (-16, 20, 0), "Waist": (-30, 40, 5), "Head": (-14, -8, -6), "Shift": (0, -.09, -.06), "RightShoulder": (84, 0, 0), "RightElbow": (6, 0, 0), "RightWrist": (16, 0, 0), "RightHand": (.15, 1, 0), "LeftShoulder": (-10, 0, 22), "LeftElbow": (30, 0, 0), "Jaw": (1, 0, 0), "RightStep": (.1, 1.0, 0)}, "snap"),
            (.80, {"Hips": (-12, 34, 0), "Waist": (-24, 62, 6), "Head": (-10, -20, -4), "Shift": (0, -.07, -.06), "RightShoulder": (64, 0, -36), "RightElbow": (26, 0, 0), "RightWrist": (-16, 0, 0), "RightHand": (.55, .4, 0), "LeftShoulder": (-14, 0, 24), "LeftElbow": (34, 0, 0), "Jaw": (.7, 0, 0), "RightStep": (.1, 1.0, 0)}),
            (1.2, {}),
        ]},
        # stops dead, lifts its chin, and lets its jaw hang open. The voice that comes out is not its own, and nothing in its face moves
        "Call": {"long": 3.2, "stand": 1, "blendIn": .10, "blendOut": .5, "keys": [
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
        # one motion: it runs into you with both arms, the same push throws its own head back, and the head comes down with everything it has
        (0, {"Hips": (-16, 0, 0), "Waist": (-26, 0, 0), "Head": (-6, 0, 0), "Shift": (0, -.05, 0), "LeftShoulder": (58, 0, 20), "RightShoulder": (58, 0, 20), "LeftElbow": (54, 0, 0), "RightElbow": (54, 0, 0), "LeftHand": (0, 1, 0), "RightHand": (0, 1, 0), "Jaw": (.3, 0, 0)}),
        (.14, {"Hips": (-14, 0, 0), "Waist": (-22, 0, 0), "Head": (0, 0, 0), "Shift": (0, -.04, -.04), "LeftShoulder": (92, 0, 14), "RightShoulder": (92, 0, 14), "LeftElbow": (10, 0, 0), "RightElbow": (10, 0, 0), "LeftWrist": (44, 0, 0), "RightWrist": (44, 0, 0), "LeftHand": (0, 1, 0), "RightHand": (0, 1, 0), "Jaw": (.6, 0, 0), "RightStep": (.1, 1.2, 4)}),
        (.46, {"Hips": (8, 0, 0), "Waist": (24, 0, 0), "Head": (36, 0, 0), "Shift": (0, .0, .06), "LeftShoulder": (138, 0, 58), "RightShoulder": (138, 0, 58), "LeftElbow": (36, 0, 0), "RightElbow": (36, 0, 0), "LeftWrist": (18, 0, 0), "RightWrist": (18, 0, 0), "LeftHand": (0, 1, 0), "RightHand": (0, 1, 0), "Jaw": (.95, 0, 0), "LeftStep": (.3, .5, 8), "RightStep": (.3, 1.2, 8)}),
        (.70, dict(DOWN, **down((67, 28, 64), (38, 10, 2), (105, -48, 94)), Head=(-120, 0, 0), Jaw=(.1, 0, 0)), "snap"),
        (.80, dict(DOWN, **down((74, 23, 68), (43, 11, 1), (107, -52, 98)), Hips=(-51, 0, 0), Waist=(-66, 0, 0), Head=(-124, 0, 3), Shift=(0, -.55, 0), Jaw=(0, 0, 0))),
        # it tears the antlers out of the ice, and screams in your face
        (1.06, dict(DOWN, **down((54, 38, 61), (20, 5, 2), (107, -41, 87)), Hips=(-46, 0, 0), Waist=(-54, 3, 0), Head=(-96, 0, -9), Shift=(0, -.48, 0), Jaw=(.15, 0, 0))),
        (1.34, dict(DOWN, **down((47, 48, 48), (3, 1, 0), (111, -32, 80)), Hips=(-41, 0, 0), Waist=(-47, 0, 0), Head=(-34, 0, 4), Shift=(0, -.46, -.05), Jaw=(1, 0, 0))),
        (1.52, dict(DOWN, **down((51, 49, 46), (6, 1, 1), (110, -32, 81)), Hips=(-42, 0, 0), Waist=(-48, -3, 0), Head=(-38, 0, -9), Shift=(0, -.465, -.05), Jaw=(1, 0, 0))),
        (1.72, dict(DOWN, **down((45, 38, 56), (17, 4, 2), (107, -34, 83)), Hips=(-43, 0, 0), Waist=(-50, 3, 0), Head=(-42, 0, 9), Shift=(0, -.475, -.05), Jaw=(1, 0, 0))),
        (2.0, dict(DOWN, **down((51, 34, 57), (28, 7, 2), (104, -38, 86)), Hips=(-46, 0, 0), Waist=(-52, 0, 0), Head=(-52, 0, 0), Shift=(0, -.50, -.04), Jaw=(.8, 0, 0))),
    ],
    # where that puts you: { seconds, the middle of your body, where you face, where your head points }
    "Victim": {"near": 3.6, "limp": 1.05, "astride": 1.55, "fight": (70, 46, 50), "loose": (24, 40, 30), "keys": [
        (.12, (0, -2.9, -3.9), (0, .12, 1), (0, 1, -.12), "snap"),
        (.24, (0, -3.0, -4.7), (0, .62, .8), (0, .8, -.62)),
        (.42, (0, -5.35, -4.3), (0, 1, .06), (0, .06, -1)),
        (.50, (0, -5.15, -3.9), (0, 1, .14), (0, .14, -1)),
        (.62, (0, -5.35, -3.2), (0, 1, .03), (0, .03, -1)),
        (.80, (0, -5.38, -2.4), (0, 1, 0), (0, 0, -1)),
        (2.0, (0, -5.38, -2.0), (0, 1, 0), (0, 0, -1)),
    ]},
}
