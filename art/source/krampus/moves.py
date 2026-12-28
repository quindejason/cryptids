"""How Krampus carries himself, and everything he does. The same tables go into the game (tools/moves_out.py writes them).
Angles as in Shared/Moves: x tips back (+) or forward (-), y turns left (+), z rolls; arms +x forward and up, +z outwards, mirrored.
He is heavy, he is not in a hurry, and he limps: the hoof comes down like a hammer, the clawed foot is dragged after it. Everything he wears swings on after he has stopped.
The birch is in his right hand. The left hand is for the chain, and for you."""
WHO, ROAR = "Krampus", "Shake"

BELLS = {n: (p, .72, 1.5, 13) for n, p in (("Bell1", "UpperTorso"), ("Bell2", "UpperTorso"), ("Bell3", "LowerTorso"), ("Bell4", "LowerTorso"), ("Bell5", "LowerTorso"), ("Bell6", "LowerTorso"))}
# somebody in his left hand, by the collar, at arm's length. The game puts the hand itself where they are (Victim, below)
HOLD = {"Hips": (-3, 0, 0), "Waist": (-6, 4, 0), "Head": (-4, 0, 6), "Shift": (0, -.03, .04), "Knees": (.4, 0, 0), "LeftShoulder": (96, 0, 0), "LeftElbow": (20, 0, 0), "LeftHand": (1, 0, 0),
        "RightShoulder": (6, 0, 22), "RightElbow": (44, 0, 0)}
GRIP = (.10, 1.0, -.55)

SPEC = {
    "pace": .92, "runs": (.6, 1.5), "stride": (4.4, .27), "stance": .36, "lift": (.07, .11), "crouch": .012, "hunch": 2, "runLean": 13, "bob": 0, "sway": .022, "ball": .88, "flick": .9, "rod": "Birch",
    "heft": {"drop": .006, "surge": .004, "chest": 1.6, "roll": 1.0, "head": 1.0, "arm": 1.6, "lag": .10, "idle": 1.0},
    "hipTurn": 5, "chestTurn": 4, "hipRoll": 3.5, "kneeOut": .30, "wide": 1.0, "breath": (.22, 2.2), "headPitch": 0, "headLoose": .10, "grip": -.10, "rock": 1.2,
    "limp": {"side": -1, "lift": .70, "dip": .008},
    "arms": {"shoulder": (0, 0, 2), "elbow": (4, 0, 0), "wrist": (0, 12, 0), "hang": .75, "walk": 10, "run": 15, "pump": 4},
    "habit": {"every": (2.2, 5.0), "turn": 34, "nod": 8, "tilt": 12, "speed": 3.2},
    "jaw": {"shut": -20, "wide": 13, "rest": .56, "pant": .12},
    "hang": dict(BELLS, **{
        "Tongue1": ("Head", .35, 3.0, 4), "Tongue2": ("Head", .30, 5.0, 7), "Tongue3": ("Head", .20, 7.0, 10), "Beard": ("Head", .55, 2.0, 5),
        "Basket": ("UpperTorso", 0, .8, 3.0), "ChainFront": ("LowerTorso", .85, 2.0, 12), "ChainSide": ("LowerTorso", .85, 2.0, 12), "ChainBack": ("LowerTorso", .3, 0, 3),
        "ManeFront": ("UpperTorso", .50, 1.5, 3), "ManeBack": ("UpperTorso", .15, 1.0, 2), "LeftMane": ("UpperTorso", .35, 1.5, 3), "RightMane": ("UpperTorso", .35, 1.5, 3),
        "LeftFur": ("LowerTorso", .50, 1.5, 4), "RightFur": ("LowerTorso", .50, 1.5, 4)}),
    # blinded, or his own chain has broken in his hands: down on one knee and one hand, the other arm before his eyes. The basket has slipped to one side, but the straps hold
    "Stunned": {"Hips": (-27, 6, 5), "Waist": (-27, 8, 8), "Head": (-46, 8, -14), "Shift": (-.02, -.46, .05), "Knees": (.6, 0, 0), "Heel": (30, 0, 0), "Jaw": (.85, 0, 0), "Basket": (-3, 3, 13), "LeftStep": (.3, -2.3, 12), "RightStep": (.4, 1.5, 10), "LeftShoulder": (112, 51, -55), "LeftElbow": (-28, 9, 10), "LeftWrist": (12, 11, 57), "LeftHand": (.25, .7, 0), "RightShoulder": (79, 3, 59), "RightElbow": (58, -34, -40), "RightWrist": (45, -33, -35), "RightHand": (.85, 0, 0)},
    "Poses": {
        # a costume on a stand: head low, everything hanging, the birch held up for show
        "Still": {"rooted": True, "Hips": (0, 0, 0), "Waist": (-4, 0, 0), "Head": (-24, 0, 5), "Jaw": (.30, 0, 0), "LeftShoulder": (-6, 0, -2), "LeftElbow": (-6, 0, 0), "LeftHand": (.35, 0, 0), "RightShoulder": (34, 0, 16), "RightElbow": (62, 0, 0), "RightWrist": (-6, 0, 0)},
        # bends down to have a good look at you
        "Loom": {"Hips": (-12, 0, 0), "Waist": (-24, 8, 0), "Head": (-12, 0, 13), "Shift": (0, -.05, .03), "LeftShoulder": (56, 0, 14), "LeftElbow": (30, 0, 0), "LeftWrist": (18, 0, 0), "LeftHand": (.05, .9, 0), "RightShoulder": (8, 0, 26), "RightElbow": (46, 0, 0), "Jaw": (.62, 0, 0)},
        "Lunge": {"Hips": (-20, 0, 0), "Waist": (-30, 0, 0), "Head": (-6, 0, -8), "Shift": (0, -.07, .10), "LeftShoulder": (100, 0, 22), "LeftElbow": (14, 0, 0), "LeftWrist": (26, 0, 0), "LeftHand": (0, 1, 0), "RightShoulder": (128, 0, 34), "RightElbow": (52, 0, 0), "Jaw": (1, 0, 0), "Tongue1": (26, 0, 0), "Tongue2": (18, 0, 0)},
        # horns down, to break a door or to come under one
        "Ram": {"Hips": (-24, 0, 0), "Waist": (-34, 0, 0), "Head": (-66, 0, 0), "Shift": (0, -.12, .06), "LeftShoulder": (36, 0, 20), "RightShoulder": (22, 0, 24), "LeftElbow": (50, 0, 0), "RightElbow": (60, 0, 0), "Jaw": (.3, 0, 0)},
        # fills a doorway, one hand on the frame
        "Door": {"Hips": (-10, 0, 0), "Waist": (-22, -6, 0), "Head": (-14, 10, 12), "Shift": (0, -.05, .02), "LeftShoulder": (112, 0, 38), "LeftElbow": (34, 0, 0), "LeftWrist": (20, 0, 0), "LeftHand": (.45, .5, 0), "RightShoulder": (4, 0, 14), "RightElbow": (40, 0, 0), "Jaw": (.6, 0, 0)},
        # holds the strap of a full basket, and walks off with it
        "Carry": {"Hips": (-8, 0, 0), "Waist": (-16, 0, 0), "Head": (4, 0, 0), "LeftShoulder": (62, 0, 6), "LeftElbow": (112, 0, 0), "LeftWrist": (-14, 0, 0), "LeftHand": (.9, 0, 0), "Basket": (5, 0, 0)},
    },
    "Acts": {
        # the lash: up behind his ear with an open chest, the hoof off the ground. Then the hips go, the back after them, the arm last, and the twigs come over his head and straight
        # down in front of him. Narrow: whoever steps aside is out of it. He falls after his own blow, stays bent over it for a moment, and has to heave himself up again
        "Swing": {"low": 16, "long": 2, "blendIn": .05, "blendOut": .35, "hit": .42, "keys": [
            (0, {}),
            (.12, {"Hips": (-1, -8, 1), "Waist": (-2, -13, -2), "Head": (-6, 5, 2), "Shift": (.01, -.055, .03), "Knees": (.45, 0, 0), "Jaw": (.45, 0, 0), "Basket": (5, 0, 3), "RightStep": (.12, -.4, 6), "LeftShoulder": (1, -5, 32), "LeftElbow": (82, 12, -24), "LeftWrist": (-14, 2, 24), "LeftHand": (.05, .8, 0), "RightShoulder": (67, 17, 52), "RightElbow": (60, -30, -37), "RightWrist": (-90, -20, -31), "RightHand": (.85, 0, 0)}),
            (.25, {"Hips": (8, -15, 3), "Waist": (15, -25, -6), "Head": (-7, 8, 4), "Shift": (.015, 0, .085), "Knees": (.35, 0, 0), "Jaw": (.85, 0, 0), "Basket": (-7, 0, -6), "Bell1": (-16, 0, -8), "Bell2": (-16, 0, 8), "RightStep": (.12, .5, 6), "LeftShoulder": (49, 24, 18), "LeftElbow": (-26, 3, 8), "LeftWrist": (20, 13, 19), "LeftHand": (.05, .8, 0), "RightShoulder": (36, 63, 67), "RightElbow": (20, -49, -31), "RightWrist": (45, -48, 8), "RightHand": (.85, 0, 0)}),
            (.335, {"Hips": (-3, -4, 1), "Waist": (12, -18, -4), "Head": (-7, 8, 2), "Shift": (.01, -.02, -.01), "Knees": (.4, 0, 0), "Jaw": (1, 0, 0), "Basket": (-10, 0, -3), "RightStep": (.1, 1.5, 3), "LeftShoulder": (25, 4, 36), "LeftElbow": (81, 10, -24), "LeftWrist": (-38, -5, 16), "LeftHand": (.05, .8, 0), "RightShoulder": (82, 43, 64), "RightElbow": (36, -41, -35), "RightWrist": (39, -42, 32), "RightHand": (.85, 0, 0)}),
            (.385, {"Hips": (-11, 2, 0), "Waist": (-7, -6, 0), "Head": (-5, 3, 0), "Shift": (0, -.05, -.06), "Knees": (.45, 0, 0), "Jaw": (1, 0, 0), "Basket": (-6, 0, 0), "RightStep": (.1, 1.8, 2), "LeftShoulder": (-24, -19, 53), "LeftElbow": (97, -16, -36), "LeftWrist": (-1, -22, 37), "LeftHand": (.05, .8, 0), "RightShoulder": (97, 50, 81), "RightElbow": (35, -37, -30), "RightWrist": (-37, -48, -14), "RightHand": (.85, 0, 0)}),
            (.42, {"Hips": (-19, 7, 0), "Waist": (-29, 11, 3), "Head": (1, -5, -3), "Shift": (0, -.085, -.095), "Knees": (.5, 0, 0), "Jaw": (1, 0, 0), "Basket": (4, 0, 2), "Bell1": (20, 0, 8), "Bell2": (20, 0, -8), "RightStep": (.1, 1.9, 2), "LeftStep": (.08, -.6, 8), "LeftShoulder": (-57, 31, 48), "LeftElbow": (46, -26, -29), "LeftWrist": (48, -12, 69), "LeftHand": (.05, .8, 0), "RightShoulder": (75, 61, 84), "RightElbow": (22, -57, -65), "RightWrist": (-128, -42, -53), "RightHand": (.85, 0, 0)}),
            (.455, {"Hips": (-22, 9, 0), "Waist": (-35, 15, 4), "Head": (5, -8, -3), "Shift": (0, -.115, -.11), "Knees": (.6, 0, 0), "Jaw": (.9, 0, 0), "Basket": (12, 0, 3), "Bell1": (26, 0, 10), "Bell2": (26, 0, -10), "RightStep": (.1, 1.9, 2), "LeftStep": (.08, -.6, 8), "LeftShoulder": (-51, 49, 44), "LeftElbow": (13, -36, -14), "LeftWrist": (60, -15, 55), "LeftHand": (.05, .8, 0), "RightShoulder": (78, 54, 35), "RightElbow": (27, -48, -37), "RightWrist": (-126, -48, -39), "RightHand": (.85, 0, 0)}),
            (.6, {"Hips": (-22, 10, 1), "Waist": (-37, 16, 5), "Head": (9, -9, -4), "Shift": (0, -.13, -.1), "Knees": (.65, 0, 0), "Jaw": (.7, 0, 0), "Basket": (-6, 0, -3), "Bell1": (-14, 0, -6), "Bell2": (-14, 0, 6), "RightStep": (.1, 1.9, 2), "LeftStep": (.08, -.6, 8), "LeftShoulder": (-64, 37, 64), "LeftElbow": (38, -27, -25), "LeftWrist": (62, -2, 58), "LeftHand": (.2, .5, 0), "RightShoulder": (72, 46, 50), "RightElbow": (38, -49, -52), "RightWrist": (-125, -67, -40), "RightHand": (.85, 0, 0)}),
            (.76, {"Hips": (-21, 9, 1), "Waist": (-34, 14, 5), "Head": (5, -9, -6), "Shift": (0, -.12, -.09), "Knees": (.6, 0, 0), "Jaw": (.5, 0, 0), "Basket": (4, 0, 1), "Bell1": (6, 0, 3), "Bell2": (6, 0, -3), "RightStep": (.1, 1.9, 2), "LeftStep": (.08, -.6, 8), "LeftShoulder": (-47, 35, 59), "LeftElbow": (53, -14, -25), "LeftWrist": (40, -7, 59), "LeftHand": (.25, .4, 0), "RightShoulder": (71, 42, 30), "RightElbow": (33, -39, -31), "RightWrist": (-113, -46, -30), "RightHand": (.85, 0, 0)}),
            (1.02, {"Hips": (-19, 7, 1), "Waist": (-35, 10, 3), "Head": (7, -8, -5), "Shift": (0, -.12, -.08), "Knees": (.6, 0, 0), "Jaw": (.55, 0, 0), "Basket": (3, 0, 1), "Bell1": (6, 0, 3), "Bell2": (6, 0, -3), "RightStep": (.1, 1.9, 2), "LeftStep": (.08, -.6, 8), "LeftShoulder": (-34, 30, 53), "LeftElbow": (62, -9, -26), "LeftWrist": (30, -8, 54), "LeftHand": (.3, .3, 0), "RightShoulder": (64, 37, 34), "RightElbow": (44, -38, -38), "RightWrist": (-109, -56, -26), "RightHand": (.85, 0, 0)}),
            (1.38, {"Hips": (-7, 0, 0), "Waist": (-20, -3, 1), "Head": (-6, -2, -2), "Shift": (0, -.07, -.01), "Knees": (.5, 0, 0), "Jaw": (.5, 0, 0), "Basket": (6, 0, 3), "RightStep": (.12, 1.3, 4), "LeftStep": (.05, -.3, 5), "LeftShoulder": (-29, 13, 40), "LeftElbow": (72, -15, -32), "LeftWrist": (11, -24, 46), "LeftHand": (.35, .2, 0), "RightShoulder": (54, 33, 13), "RightElbow": (24, -12, -12), "RightWrist": (-94, -16, -19), "RightHand": (.85, 0, 0)}),
            (1.72, {"Hips": (1, -3, 0), "Waist": (-2, -5, 0), "Head": (-8, 1, 0), "Shift": (0, -.03, .02), "Knees": (.4, 0, 0), "Jaw": (.55, 0, 0), "Basket": (-5, 0, -2), "RightStep": (.08, .5, 3), "RightShoulder": (22, 33, 23), "RightElbow": (37, -13, -18), "RightWrist": (-87, -21, -17), "RightHand": (.85, 0, 0)}),
            (2, {}),
        ]},
        # the chain breaks while he pulls: over backwards with his arms in the air, then his knee gives way and he is where Stunned has him. falls: until then Stunned waits (Client/Motion)
        "Topple": {"long": 0.86, "blendIn": .03, "blendOut": .25, "falls": .44, "keys": [
            (0, {}),
            (.08, {"Hips": (20, -4, 0), "Waist": (16, -6, -2), "Head": (8, 4, 0), "Shift": (0, -.06, .08), "Knees": (.5, 0, 0), "Jaw": (.7, 0, 0), "Basket": (-6, 0, 3), "LeftShoulder": (227, 125, -184), "LeftElbow": (-24, -5, 6), "LeftWrist": (37, 14, 67), "LeftHand": (.2, .7, 0), "RightShoulder": (49, 56, 1), "RightElbow": (3, -28, -7), "RightWrist": (13, -30, 13), "RightHand": (.85, 0, 0)}, "snap"),
            (.21, {"Hips": (20, 3, 2), "Waist": (15, 5, 4), "Head": (16, -6, 5), "Shift": (0, -.08, .07), "Knees": (.6, 0, 0), "Jaw": (1, 0, 0), "Basket": (3, 0, -5), "Bell1": (-26, 0, -12), "Bell2": (-26, 0, 12), "LeftShoulder": (196, 137, -115), "LeftElbow": (39, 7, -13), "LeftWrist": (1, -17, 64), "LeftHand": (.1, .95, 0), "RightShoulder": (22, 4, 72), "RightElbow": (31, -38, -28), "RightWrist": (-3, -51, 14), "RightHand": (.85, 0, 0)}),
            (.36, {"Hips": (3, 2, 5), "Waist": (-8, 2, 8), "Head": (-20, 2, -8), "Shift": (0, -.22, .04), "Knees": (.6, 0, 0), "Jaw": (1, 0, 0), "Basket": (6, 0, 8), "Bell1": (22, 0, 12), "Bell2": (22, 0, -12), "LeftShoulder": (215, 172, -93), "LeftElbow": (87, -6, -31), "LeftWrist": (-33, -6, -6), "LeftHand": (.05, .9, 0), "RightShoulder": (25, -16, 53), "RightElbow": (40, -32, -30), "RightWrist": (2, -33, -26), "RightHand": (.85, 0, 0)}),
            (.5, {"Hips": (-27, 6, 5), "Waist": (-27, 8, 8), "Head": (-46, 8, -14), "Shift": (-.02, -.46, .05), "Knees": (.6, 0, 0), "Heel": (30, 0, 0), "Jaw": (.85, 0, 0), "Basket": (-3, 3, 13), "LeftStep": (.3, -2.3, 12), "RightStep": (.4, 1.5, 10), "LeftShoulder": (112, 51, -55), "LeftElbow": (-28, 9, 10), "LeftWrist": (12, 11, 57), "LeftHand": (.25, .7, 0), "RightShoulder": (79, 3, 59), "RightElbow": (58, -34, -40), "RightWrist": (45, -33, -35), "RightHand": (.85, 0, 0)}, "snap"),
            (0.86, {}),
        ]},
        # stops, and shakes himself like a wet dog until every bell on him rings
        "Shake": {"long": 1.7, "blendIn": .12, "blendOut": .4, "keys": [
            (0, {}),
            (.28, {"Hips": (-10, 0, 0), "Waist": (-22, 0, 0), "Head": (-34, 0, 0), "Shift": (0, -.07, 0), "Knees": (.5, 0, 0), "LeftShoulder": (10, 0, 22), "RightShoulder": (10, 0, 22), "LeftElbow": (40, 0, 0), "RightElbow": (50, 0, 0), "LeftHand": (.2, .8, 0), "Jaw": (.3, 0, 0)}),
            (.42, {"Hips": (-6, 16, 0), "Waist": (-14, 24, 6), "Head": (-20, 20, 16), "LeftShoulder": (4, 0, 34), "RightShoulder": (4, 0, 34), "Jaw": (.7, 0, 0), "Bell1": (30, 0, 40), "Bell2": (34, 0, -40), "Bell3": (30, 0, 44), "Bell4": (-20, 0, 46), "Bell5": (-20, 0, -40), "Bell6": (-20, 0, 40), "Tongue2": (0, 0, 40), "Basket": (0, 0, 8)}),
            (.56, {"Hips": (-4, -16, 0), "Waist": (-10, -24, -6), "Head": (-14, -20, -16), "LeftShoulder": (4, 0, 38), "RightShoulder": (4, 0, 38), "Jaw": (.9, 0, 0), "Bell1": (30, 0, -44), "Bell2": (34, 0, 44), "Bell3": (30, 0, -44), "Bell4": (-20, 0, -30), "Bell5": (-20, 0, 40), "Bell6": (-20, 0, -40), "Tongue2": (0, 0, -40), "Basket": (0, 0, -8)}),
            (.70, {"Hips": (-3, 15, 0), "Waist": (-6, 22, 6), "Head": (-8, 18, 14), "LeftShoulder": (4, 0, 38), "RightShoulder": (4, 0, 38), "Jaw": (1, 0, 0), "Bell1": (30, 0, 44), "Bell2": (34, 0, -44), "Bell3": (30, 0, 44), "Bell4": (-20, 0, 46), "Bell5": (-20, 0, -40), "Bell6": (-20, 0, 40), "Tongue2": (0, 0, 44), "Basket": (0, 0, 8)}),
            (.84, {"Hips": (-1, -12, 0), "Waist": (0, -18, -5), "Head": (0, -14, -10), "LeftShoulder": (6, 0, 36), "RightShoulder": (6, 0, 36), "Jaw": (1, 0, 0), "Bell1": (24, 0, -34), "Bell2": (26, 0, 34), "Bell3": (24, 0, -34), "Bell4": (-14, 0, -24), "Bell5": (-14, 0, 30), "Bell6": (-14, 0, -30), "Tongue2": (0, 0, -30), "Basket": (0, 0, -6)}),
            (1.05, {"Hips": (3, 0, 0), "Waist": (8, 0, 0), "Head": (14, 0, 0), "LeftShoulder": (8, 0, 34), "RightShoulder": (8, 0, 34), "LeftHand": (0, 1, 0), "Jaw": (1, 0, 0), "Tongue1": (20, 0, 0)}),
            (1.7, {}),
        ]},
        # He tears the chain off his belt, up over his head, and swings the hook round there: once and a half, faster and faster, so that everybody sees it from far off.
        # Then the whole body goes behind it: chest open, the hoof steps out and comes down as he lets go, and he falls forwards after it with his arm out and the chain running
        # through his hand. Client/Chain turns the wheel by the same clock (FROM, ENDS, ROUND, POWER there): its hand is a quarter turn ahead of the hook
        "Chain": {"long": 1.695, "blendIn": .08, "blendOut": .40, "hit": .62, "keys": [
            (0, {}),
            (.083, {"Hips": (-4, 9, 0), "Waist": (-10, 16, 5), "Head": (-2, -8, 0), "Shift": (-.02, -.05, .02), "Knees": (.4, 0, 0), "Jaw": (.45, 0, 0), "Basket": (3, 0, -3), "LeftShoulder": (15, 53, 31), "LeftElbow": (92, -28, -42), "LeftWrist": (-74, -48, 3), "LeftHand": (.9, 0, 0), "RightShoulder": (82, -72, 99), "RightElbow": (56, -2, -22), "RightWrist": (-19, 8, -37), "RightHand": (.85, 0, 0)}),
            (.198, {"Hips": (5, 4, 2), "Waist": (12, 10, -4), "Head": (-2, -6, 0), "Shift": (-.02, 0, .03), "Knees": (.3, 0, 0), "Jaw": (.7, 0, 0), "Basket": (-5, 0, 4), "LeftShoulder": (12, 40, 72), "LeftElbow": (54, -7, -23), "LeftWrist": (50, 21, 87), "LeftHand": (1, 0, 0), "RightShoulder": (-17, -10, 26), "RightElbow": (48, -12, -22), "RightWrist": (-6, -23, 15), "RightHand": (.85, 0, 0)}),
            (.38, {"Hips": (3, 8, 0), "Waist": (8, 12, 0), "Head": (-3, -7, 0), "Shift": (0, -.03, .055), "Knees": (.4, 0, 0), "Jaw": (.75, 0, 0), "Basket": (4, 0, 0), "RightStep": (.1, -.2, 5), "LeftShoulder": (73, 53, 46), "LeftElbow": (35, -11, -17), "LeftWrist": (42, -2, 58), "LeftHand": (1, 0, 0), "RightShoulder": (-15, -20, 25), "RightElbow": (55, -12, -25), "RightWrist": (-8, -24, 15), "RightHand": (.85, 0, 0)}),
            (.454, {"Hips": (6, 16, 3), "Waist": (13, 20, 4), "Head": (-3, -7, 0), "Shift": (.035, -.03, .02), "Knees": (.4, 0, 0), "Jaw": (.75, 0, 0), "Basket": (0, 0, -6), "RightStep": (.1, -.2, 5), "LeftShoulder": (136, 60, -19), "LeftElbow": (15, -13, -9), "LeftWrist": (38, -7, 46), "LeftHand": (1, 0, 0), "RightShoulder": (-26, -32, 12), "RightElbow": (40, -11, -19), "RightWrist": (-1, -19, 6), "RightHand": (.85, 0, 0)}),
            (.523, {"Hips": (9, 8, 0), "Waist": (18, 12, 0), "Head": (-3, -7, 0), "Shift": (0, -.03, -.015), "Knees": (.4, 0, 0), "Jaw": (.75, 0, 0), "Basket": (-4, 0, 0), "RightStep": (.1, -.2, 5), "LeftShoulder": (111, 68, 1), "LeftElbow": (31, -5, -13), "LeftWrist": (21, -13, 62), "LeftHand": (1, 0, 0), "RightShoulder": (-26, -15, 21), "RightElbow": (52, -12, -24), "RightWrist": (-10, -25, 16), "RightHand": (.85, 0, 0)}),
            (.55, {"Hips": (13, 16, -2), "Waist": (22, 30, -6), "Head": (-5, -22, 0), "Shift": (-.03, -.05, .11), "Knees": (.5, 0, 0), "Jaw": (.8, 0, 0), "Basket": (-8, 0, -4), "RightStep": (.12, 1, 6), "LeftShoulder": (129, 68, -38), "LeftElbow": (7, -25, -8), "LeftWrist": (59, 11, 77), "LeftHand": (1, 0, 0), "RightShoulder": (5, -43, 52), "RightElbow": (40, -12, -19), "RightWrist": (-14, -20, -2), "RightHand": (.85, 0, 0)}),
            (.62, {"Hips": (-9, -10, 1), "Waist": (-16, -20, 4), "Head": (-6, 14, 0), "Shift": (.02, -.07, -.09), "Knees": (.55, 0, 0), "Jaw": (1, 0, 0), "Basket": (9, 0, 3), "Bell1": (-26, 0, -10), "Bell2": (-26, 0, 8), "RightStep": (.1, 1.5, 4), "LeftStep": (.05, -.6, 6), "RightShoulder": (-34, 4, 42), "RightElbow": (48, -14, -26), "RightWrist": (-10, -24, 12), "RightHand": (.85, 0, 0), "LeftShoulder": (247, 131, -64), "LeftElbow": (72, -18, -33), "LeftWrist": (-59, -23, -13), "LeftHand": (.35, .5, 0)}, "snap"),
            (.727, {"Hips": (-14, -14, 1), "Waist": (-22, -26, 4), "Head": (-2, 18, 0), "Shift": (.02, -.11, -.11), "Knees": (.65, 0, 0), "Jaw": (.95, 0, 0), "Basket": (-10, 0, -4), "Bell1": (30, 0, 12), "Bell2": (28, 0, -12), "Bell3": (20, 0, 8), "Bell4": (20, 0, -8), "RightStep": (.1, 1.5, 4), "LeftStep": (.05, -.6, 6), "RightShoulder": (-46, 0, 48), "RightElbow": (40, -12, -22), "RightWrist": (6, -22, 10), "RightHand": (.85, 0, 0), "LeftShoulder": (259, 133, -61), "LeftElbow": (89, -35, -48), "LeftWrist": (-83, -37, -19), "LeftHand": (.3, .45, 0)}),
            (.876, {"Hips": (-9, -11, 0), "Waist": (-14, -20, 3), "Head": (-4, 14, 0), "Shift": (.01, -.09, -.05), "Knees": (.6, 0, 0), "Jaw": (.7, 0, 0), "Basket": (5, 0, 2), "Bell1": (-14, 0, -6), "Bell2": (-14, 0, 6), "RightStep": (.1, 1.4, 4), "LeftStep": (.05, -.6, 6), "LeftShoulder": (247, 144, -100), "LeftElbow": (98, -17, -36), "LeftWrist": (-83, -32, -2), "LeftHand": (.45, .2, 0), "RightShoulder": (-4, 21, 35), "RightElbow": (81, -18, -35), "RightWrist": (-1, -26, 28), "RightHand": (.85, 0, 0)}),
            (1.174, {"Hips": (-6, -8, 0), "Waist": (-9, -15, 2), "Head": (-4, 10, 0), "Shift": (.01, -.08, -.01), "Knees": (.55, 0, 0), "Jaw": (.55, 0, 0), "Basket": (-2, 0, 0), "RightStep": (.1, 1.3, 4), "LeftStep": (.05, -.6, 6), "LeftShoulder": (241, 150, -127), "LeftElbow": (92, -4, -31), "LeftWrist": (-73, -23, 5), "LeftHand": (.7, 0, 0), "RightShoulder": (1, 16, 30), "RightElbow": (78, -16, -34), "RightWrist": (-13, -29, 25), "RightHand": (.85, 0, 0)}),
            (1.695, {}),
        ]},
        # the hook has bitten: the chain goes tight and tears at his arm, then he sits back into it with both hands, hoof in front
        "Brace": {"long": 0.95, "blendIn": .04, "blendOut": .30, "keys": [
            (0, {}),
            (.09, {"Hips": (-14, -12, 0), "Waist": (-20, -20, 3), "Head": (-8, 14, 0), "Shift": (.01, -.08, -.12), "Knees": (.6, 0, 0), "Jaw": (.5, 0, 0), "Basket": (-9, 0, -2), "RightStep": (.12, 1.7, 4), "LeftStep": (.1, -.9, 10), "LeftShoulder": (283, 130, -117), "LeftElbow": (31, -55, -80), "LeftWrist": (-31, -100, 68), "LeftHand": (1, 0, 0), "RightShoulder": (56, 13, 10), "RightElbow": (93, -23, -39), "RightWrist": (-64, -47, 12), "RightHand": (.85, 0, 0)}, "snap"),
            (.27, {"Hips": (15, -4, 0), "Waist": (8, -8, 0), "Head": (-9, 6, 0), "Shift": (0, -.15, .12), "Knees": (.75, 0, 0), "Jaw": (.9, 0, 0), "Basket": (10, 0, 3), "Bell1": (-24, 0, -8), "Bell2": (-24, 0, 8), "Bell3": (-18, 0, 6), "RightStep": (.12, 1.7, 4), "LeftStep": (.1, -.9, 10), "LeftShoulder": (265, 155, -197), "LeftElbow": (-19, -25, 2), "LeftWrist": (-52, -29, -4), "LeftHand": (1, 0, 0), "RightShoulder": (80, 30, -31), "RightElbow": (11, -19, -8), "RightWrist": (-65, -39, -1), "RightHand": (1, 0, 0)}),
            (.46, {"Hips": (11, -9, 0), "Waist": (5, -16, 0), "Head": (-8, 12, 0), "Shift": (0, -.13, .09), "Knees": (.7, 0, 0), "Jaw": (.7, 0, 0), "Basket": (-5, 0, -2), "Bell1": (16, 0, 6), "Bell2": (16, 0, -6), "RightStep": (.12, 1.7, 4), "LeftStep": (.1, -.9, 10), "LeftShoulder": (252, 157, -175), "LeftElbow": (-2, -20, -3), "LeftWrist": (-55, -33, -1), "LeftHand": (1, 0, 0), "RightShoulder": (57, 37, -11), "RightElbow": (57, -23, -32), "RightWrist": (-84, -54, -1), "RightHand": (1, 0, 0)}),
            (0.95, {}),
        ]},
        # hand over hand, one round a second: the left hand pulls in the first half, the right one in the second, each 4 studs, as fast as they come (Link.Reel).
        # He sits in it and pulls with his back. Client/Chain needs to know which hand has it: "round"
        "Reel": {"long": 10, "blendIn": 0.14, "blendOut": 0.3, "round": 1, "keys": [(0, {})] + [(round(max(.001, t + 1 * i), 3), w) for i in range(10) for t, w in (
            (0, {"Hips": (11, -10.4, 0), "Waist": (2.6, -15.6, -1.5), "Head": (-8, 13, 2), "Shift": (-.012, -.112, .05), "Knees": (.7, 0, 0), "Jaw": (.45, 0, 0), "Basket": (-3, 0, 1.2), "RightStep": (.12, 1.7, 4), "LeftStep": (.1, -.9, 10), "LeftShoulder": (239, 165, -169), "LeftElbow": (28, -17, -16), "LeftWrist": (-63, -48, 9), "LeftHand": (1, 0, 0), "RightShoulder": (45, 34, 6), "RightElbow": (74, -31, -43), "RightWrist": (-97, -60, -7), "RightHand": (.9, 0, 0)}),
            (.19, {"Hips": (16, 2.6, 0), "Waist": (9, 3.9, -1.5), "Head": (-10, -3.25, 2), "Shift": (-.012, -.161, .12), "Knees": (.7, 0, 0), "Jaw": (.9, 0, 0), "Basket": (5, 0, -2), "RightStep": (.12, 1.7, 4), "LeftStep": (.1, -.9, 10), "LeftShoulder": (264, 154, -211), "LeftElbow": (-6, -22, -2), "LeftWrist": (-58, -32, -4), "LeftHand": (1, 0, 0), "RightShoulder": (58, 29, 16), "RightElbow": (-1, -17, -3), "RightWrist": (-60, -13, -20), "RightHand": (.15, .5, 0)}),
            (.4, {"Hips": (14, 10.4, 0), "Waist": (5.6, 15.6, -1.5), "Head": (-8, -13, 2), "Shift": (-.012, -.14, .09), "Knees": (.7, 0, 0), "Jaw": (.7, 0, 0), "Basket": (-2, 0, .8), "RightStep": (.12, 1.7, 4), "LeftStep": (.1, -.9, 10), "LeftShoulder": (232, 145, -184), "LeftElbow": (62, -26, -35), "LeftWrist": (-93, -54, -7), "LeftHand": (1, 0, 0), "RightShoulder": (76, 25, 2), "RightElbow": (-13, -23, 1), "RightWrist": (-53, -29, -4), "RightHand": (.35, .3, 0)}),
            (.5, {"Hips": (11, 10.4, 0), "Waist": (2.6, 15.6, 1.5), "Head": (-8, -13, -2), "Shift": (.012, -.112, .05), "Knees": (.7, 0, 0), "Jaw": (.45, 0, 0), "Basket": (-3, 0, -1.2), "RightStep": (.12, 1.7, 4), "LeftStep": (.1, -.9, 10), "LeftShoulder": (225, 146, -174), "LeftElbow": (74, -31, -43), "LeftWrist": (-97, -60, -7), "LeftHand": (.9, 0, 0), "RightShoulder": (59, 15, 11), "RightElbow": (28, -17, -16), "RightWrist": (-63, -48, 9), "RightHand": (1, 0, 0)}),
            (.69, {"Hips": (16, -2.6, 0), "Waist": (9, -3.9, 1.5), "Head": (-10, 3.25, -2), "Shift": (.012, -.161, .12), "Knees": (.7, 0, 0), "Jaw": (.9, 0, 0), "Basket": (5, 0, 2), "RightStep": (.12, 1.7, 4), "LeftStep": (.1, -.9, 10), "LeftShoulder": (238, 151, -164), "LeftElbow": (-1, -17, -3), "LeftWrist": (-60, -13, -20), "LeftHand": (.15, .5, 0), "RightShoulder": (84, 26, -31), "RightElbow": (-6, -22, -2), "RightWrist": (-58, -32, -4), "RightHand": (1, 0, 0)}),
            (.9, {"Hips": (14, -10.4, 0), "Waist": (5.6, -15.6, 1.5), "Head": (-8, 13, -2), "Shift": (.012, -.14, .09), "Knees": (.7, 0, 0), "Jaw": (.7, 0, 0), "Basket": (-2, 0, -.8), "RightStep": (.12, 1.7, 4), "LeftStep": (.1, -.9, 10), "LeftShoulder": (256, 155, -178), "LeftElbow": (-13, -23, 1), "LeftWrist": (-53, -29, -4), "LeftHand": (.35, .3, 0), "RightShoulder": (52, 35, -4), "RightElbow": (62, -26, -35), "RightWrist": (-93, -54, -7), "RightHand": (1, 0, 0)}),
        )] + [(10, {})]},
        # the empty chain: upright, quick and light
        "Gather": {"long": 3.6, "blendIn": 0.12, "blendOut": 0.25, "round": 0.6, "keys": [(0, {})] + [(round(max(.001, t + 0.6 * i), 3), w) for i in range(6) for t, w in (
            (0, {"Hips": (-6, -6.4, 0), "Waist": (-4.2, -9.6, -1.5), "Head": (-8, 8, 2), "Shift": (-.012, -.032, .05), "Knees": (.4, 0, 0), "Jaw": (.45, 0, 0), "Basket": (-3, 0, 1.2), "LeftShoulder": (255, 158, -175), "LeftElbow": (43, -18, -23), "LeftWrist": (-63, -57, 18), "LeftHand": (1, 0, 0), "RightShoulder": (24, 9, 26), "RightElbow": (97, -31, -44), "RightWrist": (-72, -51, 6), "RightHand": (.9, 0, 0)}),
            (.114, {"Hips": (-1, 1.6, 0), "Waist": (.5, 2.4, -1.5), "Head": (-10, -2, 2), "Shift": (-.012, -.046, .12), "Knees": (.4, 0, 0), "Jaw": (.9, 0, 0), "Basket": (5, 0, -2), "LeftShoulder": (249, 154, -186), "LeftElbow": (50, -20, -27), "LeftWrist": (-72, -56, 10), "LeftHand": (1, 0, 0), "RightShoulder": (59, 13, 34), "RightElbow": (44, -17, -23), "RightWrist": (-77, -25, -17), "RightHand": (.15, .5, 0)}),
            (.24, {"Hips": (-3, 6.4, 0), "Waist": (-1.2, 9.6, -1.5), "Head": (-8, -8, 2), "Shift": (-.012, -.04, .09), "Knees": (.4, 0, 0), "Jaw": (.7, 0, 0), "Basket": (-2, 0, .8), "LeftShoulder": (208, 163, -162), "LeftElbow": (87, -27, -41), "LeftWrist": (-69, -53, 9), "LeftHand": (1, 0, 0), "RightShoulder": (82, 28, 1), "RightElbow": (20, -17, -12), "RightWrist": (-59, -44, 8), "RightHand": (.35, .3, 0)}),
            (.3, {"Hips": (-6, 6.4, 0), "Waist": (-4.2, 9.6, 1.5), "Head": (-8, -8, -2), "Shift": (.012, -.032, .05), "Knees": (.4, 0, 0), "Jaw": (.45, 0, 0), "Basket": (-3, 0, -1.2), "LeftShoulder": (204, 171, -154), "LeftElbow": (97, -31, -44), "LeftWrist": (-72, -51, 6), "LeftHand": (.9, 0, 0), "RightShoulder": (75, 22, 5), "RightElbow": (43, -18, -23), "RightWrist": (-63, -57, 18), "RightHand": (1, 0, 0)}),
            (.414, {"Hips": (-1, -1.6, 0), "Waist": (.5, -2.4, 1.5), "Head": (-10, 2, -2), "Shift": (.012, -.046, .12), "Knees": (.4, 0, 0), "Jaw": (.9, 0, 0), "Basket": (5, 0, 2), "LeftShoulder": (239, 167, -146), "LeftElbow": (44, -17, -23), "LeftWrist": (-77, -25, -17), "LeftHand": (.15, .5, 0), "RightShoulder": (69, 26, -6), "RightElbow": (50, -20, -27), "RightWrist": (-72, -56, 10), "RightHand": (1, 0, 0)}),
            (.54, {"Hips": (-3, -6.4, 0), "Waist": (-1.2, -9.6, 1.5), "Head": (-8, 8, -2), "Shift": (.012, -.04, .09), "Knees": (.4, 0, 0), "Jaw": (.7, 0, 0), "Basket": (-2, 0, -.8), "LeftShoulder": (262, 152, -179), "LeftElbow": (20, -17, -12), "LeftWrist": (-59, -44, 8), "LeftHand": (.35, .3, 0), "RightShoulder": (28, 17, 18), "RightElbow": (87, -27, -41), "RightWrist": (-69, -53, 9), "RightHand": (1, 0, 0)}),
        )] + [(3.6, {})]},
        # the Naughty List: his left hand goes over his shoulder into the basket and comes out with the roll, over his head and down: a flick. It runs out and
        # jerks at his arm. He holds it away from himself like an old man, reads down to the last name, snorts, and looks up at where he is going. It snaps shut
        # and goes back into the basket. Only what is above his hips: he walks on. Client/Naughty goes by the same clock: in his hand .28, flick .54,
        # name .96, shut 1.64, gone 2.07
        "List": {"long": 2.6, "blendIn": .10, "blendOut": .42, "keys": [
            (0, {}),
            (.13, {"Waist": (-3, 3, 0), "Head": (-6, 2, 2), "Jaw": (.4, 0, 0), "LeftShoulder": (9, 12, 31), "LeftElbow": (67, -12, -29), "LeftWrist": (54, 5, 44), "LeftHand": (.1, .6, 0)}),
            (.25, {"Basket": (6, 0, 7), "Waist": (7, 9, 4), "Head": (4, -8, 6), "Jaw": (.5, 0, 0), "LeftShoulder": (182, -4, -13), "LeftElbow": (80, 4, -26), "LeftWrist": (-10, -12, 37), "LeftHand": (.55, .2, 0)}),
            (.30, {"Basket": (3, 0, -6), "Waist": (6, 8, 4), "Head": (4, -8, 6), "Jaw": (.45, 0, 0), "LeftShoulder": (188, -4, -13), "LeftElbow": (81, 4, -26), "LeftWrist": (-16, -14, 36), "LeftHand": (1, 0, 0)}),
            (.43, {"Basket": (-7, 0, 4), "Waist": (4, 3, 2), "Head": (2, 4, 2), "Jaw": (.45, 0, 0), "LeftShoulder": (109, 23, 52), "LeftElbow": (70, -27, -39), "LeftWrist": (12, -39, 51), "LeftHand": (1, 0, 0)}),
            (.54, {"Basket": (5, 0, -3), "Waist": (-8, 10, -3), "Head": (-6, 18, 2), "Jaw": (.6, 0, 0), "LeftShoulder": (82, 2, 27), "LeftElbow": (46, 26, -10), "LeftWrist": (6, 31, -45), "LeftHand": (1, 0, 0)}, "snap"),
            (.66, {"Basket": (-3, 0, 2), "Waist": (-7, 11, -2), "Head": (-5, 21, 3), "Jaw": (.6, 0, 0), "LeftShoulder": (79, 3, 26), "LeftElbow": (47, 26, -11), "LeftWrist": (8, 28, -29), "LeftHand": (1, 0, 0)}),
            (.78, {"Basket": (2, 0, 0), "Waist": (-9, 11, -3), "Head": (-9, 22, 4), "Jaw": (.5, 0, 0), "LeftShoulder": (80, 0, 26), "LeftElbow": (48, 26, -11), "LeftWrist": (7, 31, -47), "LeftHand": (1, 0, 0)}),
            (.93, {"Waist": (-3, 12, 0), "Head": (-7, 24, 6), "Jaw": (.35, 0, 0), "LeftShoulder": (78, 10, 20), "LeftElbow": (40, 27, -8), "LeftWrist": (8, 27, -16), "LeftHand": (1, 0, 0)}),
            (1.42, {"Waist": (-9, 13, -1), "Head": (-28, 25, 9), "Jaw": (.3, 0, 0), "LeftShoulder": (83, 4, 24), "LeftElbow": (54, 25, -13), "LeftWrist": (3, 27, -22), "LeftHand": (1, 0, 0)}),
            (1.54, {"Waist": (-10, 13, -1), "Head": (-24, 25, 9), "Jaw": (.22, 0, 0), "LeftShoulder": (84, 3, 25), "LeftElbow": (55, 24, -14), "LeftWrist": (2, 27, -25), "LeftHand": (1, 0, 0)}),
            (1.63, {"Waist": (-13, 12, -1), "Head": (-38, 23, 7), "Jaw": (.85, 0, 0), "LeftShoulder": (87, 1, 28), "LeftElbow": (58, 23, -15), "LeftWrist": (0, 29, -40), "LeftHand": (1, 0, 0)}, "snap"),
            (1.76, {"Waist": (-4, 9, 0), "Head": (-10, 10, 0), "Jaw": (.6, 0, 0), "LeftShoulder": (78, 6, 28), "LeftElbow": (54, 25, -13), "LeftWrist": (6, 24, -2), "LeftHand": (1, 0, 0)}),
            (1.85, {"Basket": (-2, 0, 2), "Waist": (1, 5, 2), "Head": (-2, 2, -3), "Jaw": (.55, 0, 0), "LeftShoulder": (90, 4, 51), "LeftElbow": (59, -5, -23), "LeftWrist": (2, -9, 1), "LeftHand": (1, 0, 0)}),
            (1.93, {"Basket": (-3, 0, 0), "Waist": (4, 3, 2), "Head": (4, -3, -5), "Jaw": (.55, 0, 0), "LeftShoulder": (106, 24, 53), "LeftElbow": (70, -27, -38), "LeftWrist": (15, -37, 53), "LeftHand": (1, 0, 0)}),
            (2.07, {"Basket": (6, 0, -6), "Waist": (4, 6, 3), "Head": (6, -6, -4), "Jaw": (.6, 0, 0), "LeftShoulder": (194, -4, -11), "LeftElbow": (78, 4, -26), "LeftWrist": (-17, -14, 34), "LeftHand": (1, 0, 0)}),
            (2.6, {}),
        ]},
        # runs a claw down a list that only he can see, finds the line, taps it, and looks up
        "Name": {"long": 2.6, "blendIn": .2, "blendOut": .45, "keys": [
            (0, {}),
            (.45, {"Waist": (-4, 6, 0), "Head": (-20, 8, 4), "LeftShoulder": (92, 0, -10), "LeftElbow": (58, 0, 0), "LeftWrist": (6, 0, 0), "LeftHand": (.65, 0, 0), "Jaw": (.5, 0, 0)}),
            (1.35, {"Waist": (-8, 6, 0), "Head": (-34, 8, 4), "LeftShoulder": (62, 0, -10), "LeftElbow": (54, 0, 0), "LeftWrist": (-8, 0, 0), "LeftHand": (.65, 0, 0), "Jaw": (.5, 0, 0)}),
            (1.50, {"Waist": (-8, 6, 0), "Head": (-34, 8, 4), "LeftShoulder": (64, 0, -10), "LeftElbow": (48, 0, 0), "LeftWrist": (-20, 0, 0), "LeftHand": (.65, 0, 0), "Jaw": (.45, 0, 0)}),
            (1.60, {"Waist": (-8, 6, 0), "Head": (-34, 8, 4), "LeftShoulder": (63, 0, -10), "LeftElbow": (56, 0, 0), "LeftWrist": (8, 0, 0), "LeftHand": (.65, 0, 0), "Jaw": (.45, 0, 0)}, "snap"),
            (1.95, {"Waist": (-2, 0, 0), "Head": (6, 0, -6), "LeftShoulder": (56, 0, -4), "LeftElbow": (64, 0, 0), "LeftHand": (.5, .2, 0), "Jaw": (.85, 0, 0)}),
            (2.6, {}),
        ]},
    },
    # In the Basket: he picks you up by the collar, has a good look at you, shakes his head, and throws you over his shoulder
    "Kill": [
        (0, {"Hips": (-14, -10, 0), "Waist": (-24, -16, 0), "Head": (-10, 0, 0), "LeftShoulder": (84, 0, 4), "LeftElbow": (6, 0, 0), "LeftHand": (.1, .8, 0), "Jaw": (.8, 0, 0)}),
        (.34, dict(HOLD, Hips=(2, 0, 0), Waist=(4, 4, 0), Head=(-4, 0, 8), Shift=(0, -.02, .05), Jaw=(.6, 0, 0)), "snap"),
        (.62, dict(HOLD, Head=(-4, 0, 14), Jaw=(.95, 0, 0), Tongue1=(30, 0, 0), Tongue2=(28, 0, 14), Tongue3=(24, 0, 24))),
        (.80, dict(HOLD, Head=(-4, 19, 6), Jaw=(.45, 0, 0))),
        (.96, dict(HOLD, Head=(-4, -19, 6), Jaw=(.45, 0, 0))),
        (1.12, dict(HOLD, Head=(-4, 5, 4), Jaw=(.4, 0, 0))),
        # draws back, and over the left shoulder in one swing
        (1.32, dict(HOLD, Hips=(-10, -12, 0), Waist=(-16, -20, 0), Head=(-6, 10, 0), Shift=(0, -.07, 0), Knees=(.5, 0, 0), LeftShoulder=(70, 0, 0), Jaw=(.3, 0, 0))),
        (1.54, dict(HOLD, Hips=(6, 10, 0), Waist=(12, 20, 6), Head=(-2, -14, 0), Shift=(0, 0, .03), LeftShoulder=(186, 0, 4), LeftElbow=(20, 0, 0), Jaw=(.8, 0, 0)), "snap"),
        (1.70, dict(HOLD, Hips=(2, 8, 0), Waist=(5, 15, 4), Head=(-6, -4, 0), Shift=(0, -.01, .02), LeftShoulder=(188, 0, 6), LeftElbow=(62, 0, 0), LeftHand=(.05, .7, 0), Jaw=(.6, 0, 0))),
        # you land in it, and his knees give a little
        (1.96, dict(HOLD, Hips=(-10, 0, 0), Waist=(-18, 0, 0), Head=(4, 0, 0), Shift=(0, -.09, -.02), Knees=(.6, 0, 0), LeftShoulder=(150, 0, 12), LeftElbow=(96, 0, 0), LeftHand=(.3, .3, 0), Basket=(9, 0, 0), Jaw=(.2, 0, 0)), "snap"),
        (2.14, dict(HOLD, Hips=(-1, 0, 0), Waist=(-3, 0, 0), Head=(2, 0, 0), Shift=(0, -.005, 0), LeftShoulder=(112, 0, 14), LeftElbow=(102, 0, 0), LeftHand=(.4, 0, 0), Basket=(-4, 0, 0), Jaw=(.2, 0, 0))),
        # one look back at the basket
        (2.40, dict(HOLD, Hips=(-4, 4, 0), Waist=(-9, 12, 0), Head=(-2, 44, 8), Shift=(0, -.02, 0), LeftShoulder=(52, 0, 14), LeftElbow=(76, 0, 0), LeftHand=(.3, .2, 0), Jaw=(.85, 0, 0), Tongue1=(24, 0, 0), Tongue2=(22, 0, 10))),
        (2.6, dict(HOLD, Hips=(-4, 4, 0), Waist=(-9, 12, 0), Head=(-4, 40, 6), Shift=(0, -.02, 0), LeftShoulder=(40, 0, 14), LeftElbow=(66, 0, 0), LeftHand=(.3, .2, 0), Jaw=(.6, 0, 0))),
    ],
    # where that puts you: { seconds, the middle of your body, where you face, where your head points, where his left hand has you }
    # The basket is big enough for a whole avatar (gear.py), so nothing is hidden by a trick: you are let go at the top of the swing, curl up in the air
    # (tuck), and fall in as things fall, 5.6 studs in 0.24 s. inside = when your own screen goes dark
    "Victim": {"near": 3.4, "limp": 9, "long": 2.6, "ends": "gone", "inside": 1.90, "real": True, "tuck": (1.60, 1.90), "fight": (62, 26, 74), "loose": (20, 30, 20), "keys": [
        (.12, (0, -2.6, -4.1), (0, 0, 1), (0, 1, 0), GRIP),
        (.36, (-.30, 1.0, -4.1), (.05, -.10, 1), (0, 1, .10), GRIP, "snap"),
        (.70, (-.30, .85, -4.0), (.05, -.06, 1), (.05, 1, .06), GRIP),
        (1.12, (-.30, .85, -4.0), (.05, -.06, 1), (-.05, 1, .06), GRIP),
        (1.32, (.10, -.5, -4.0), (.15, .10, 1), (0, 1, -.12), GRIP),
        (1.50, (-1.5, 4.6, -2.3), (.10, -.45, .9), (0, .9, .45), GRIP),
        (1.62, (-1.0, 6.5, .6), (0, -.25, 1), (0, 1, .25)),
        (1.72, (-.2, 6.3, 1.9), (0, -.1, 1), (0, 1, .1)),
        (1.84, (.1, 4.9, 2.05), (0, 0, 1), (0, 1, 0)),
        (1.90, (.25, 3.1, 2.1), (0, .05, 1), (0, 1, -.05)),
        (1.96, (.25, 1.0, 2.25), (0, .1, 1), (0, 1, -.1), "snap"),
        (2.10, (.25, .85, 2.25), (0, .12, 1), (0, 1, -.12)),
        (2.6, (.25, .9, 2.25), (0, .1, 1), (0, 1, -.1)),
    ]},
}
