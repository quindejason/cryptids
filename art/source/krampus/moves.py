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
    # his own chain has caught his hoof: down on his knees and one hand, and the basket has come over his head
    "Stunned": {
        "Hips": (-42, 0, 6), "Waist": (-26, 10, 4), "Head": (-62, 0, -10), "Shift": (0, -.36, .10), "Knees": (.55, 0, 0), "Heel": (40, 0, 0), "Jaw": (.9, 0, 0), "Basket": (-104, 0, 0), "LeftStep": (.25, -.9, 10), "RightStep": (.2, .9, 8),
        "LeftShoulder": (74, 0, 18), "RightShoulder": (46, 0, 40), "LeftElbow": (8, 0, 0), "RightElbow": (50, 0, 0), "LeftWrist": (44, 0, 0), "LeftHand": (0, 1, 0),
    },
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
        # the lash: the birch flicks up behind his ear and comes straight down in front of him, like a whip. Quick and narrow: whoever steps aside is out of it
        "Swing": {"low": 16, "long": 1.05, "blendOut": .30, "hit": .42, "keys": [
            (0, {}),
            (.28, {"Hips": (5, -8, 0), "Waist": (10, -14, -5), "Head": (-14, 6, 4), "Shift": (0, -.01, .05), "RightShoulder": (150, 0, 26), "RightElbow": (78, 0, 0), "RightWrist": (24, 0, 0), "LeftShoulder": (48, 0, 10), "LeftElbow": (34, 0, 0), "LeftHand": (0, 1, 0), "Jaw": (.6, 0, 0), "RightStep": (.12, -.5, 6)}),
            (.42, {"Hips": (-18, 5, 0), "Waist": (-30, 8, 3), "Head": (4, -4, -3), "Shift": (0, -.07, -.09), "RightShoulder": (84, 0, -4), "RightElbow": (6, 0, 0), "RightWrist": (-30, 0, 0), "LeftShoulder": (-18, 0, 26), "LeftElbow": (40, 0, 0), "LeftHand": (.1, .8, 0), "Jaw": (1, 0, 0), "RightStep": (.08, 1.4, 0)}, "snap"),
            (.56, {"Hips": (-22, 7, 0), "Waist": (-36, 10, 4), "Head": (10, -8, -3), "Shift": (0, -.09, -.10), "RightShoulder": (44, 0, -10), "RightElbow": (10, 0, 0), "RightWrist": (-34, 0, 0), "LeftShoulder": (-24, 0, 32), "LeftElbow": (34, 0, 0), "Jaw": (.8, 0, 0), "RightStep": (.05, 1.5, 0), "LeftStep": (.08, -.3, 0)}),
            (1.05, {}),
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
        # takes the chain off his belt and swings the hook in a wheel beside him, like a grappling hook: twice round, each turn faster, his hand
        # a quarter turn ahead of it. Lets go on the way up with a step and his whole body behind it, and the chain runs out through his open hand.
        # Client/Chain turns the wheel by the same clock: the hook is at the top at .25 and .50, at the bottom at .39 and .60
        "Chain": {"long": 1.5, "blendIn": .10, "blendOut": .40, "hit": .62, "keys": [
            (0, {}),
            (.12, {"Hips": (0, 10, 0), "Waist": (-6, 16, 0), "Head": (0, -10, 0), "Knees": (.2, 0, 0), "LeftShoulder": (-12, 0, 14), "LeftElbow": (38, 0, 0), "LeftHand": (.9, 0, 0), "RightShoulder": (14, 0, 24), "RightElbow": (46, 0, 0), "Jaw": (.4, 0, 0)}),
            (.25, {"Hips": (1, 13, 0), "Waist": (-4, 22, 3), "Head": (-2, -14, 0), "Shift": (0, -.02, .03), "Knees": (.3, 0, 0), "LeftShoulder": (-34, 0, 18), "LeftElbow": (30, 0, 0), "LeftHand": (.9, 0, 0), "RightShoulder": (18, 0, 24), "RightElbow": (46, 0, 0), "Jaw": (.5, 0, 0)}),
            (.39, {"Hips": (-2, 8, 0), "Waist": (-8, 10, 0), "Head": (-2, -8, 0), "Shift": (0, -.03, 0), "Knees": (.3, 0, 0), "LeftShoulder": (26, 0, 14), "LeftElbow": (46, 0, 0), "LeftHand": (.9, 0, 0), "RightShoulder": (10, 0, 24), "RightElbow": (46, 0, 0), "Jaw": (.5, 0, 0)}),
            (.50, {"Hips": (2, 16, 0), "Waist": (-2, 30, 4), "Head": (-4, -18, 0), "Shift": (0, -.05, .07), "Knees": (.45, 0, 0), "LeftShoulder": (-48, 0, 20), "LeftElbow": (24, 0, 0), "LeftHand": (.9, 0, 0), "RightShoulder": (24, 0, 26), "RightElbow": (46, 0, 0), "Jaw": (.6, 0, 0), "RightStep": (.1, -.5, 6)}),
            (.62, {"Hips": (-9, -14, 0), "Waist": (-16, -24, -3), "Head": (-8, 12, 0), "Shift": (0, -.08, -.08), "Knees": (.5, 0, 0), "LeftShoulder": (58, 0, 6), "LeftElbow": (10, 0, 0), "LeftWrist": (10, 0, 0), "LeftHand": (.15, .7, 0), "RightShoulder": (-22, 0, 30), "RightElbow": (40, 0, 0), "Jaw": (1, 0, 0), "RightStep": (.08, 1.1, 0)}, "snap"),
            (.76, {"Hips": (-10, -16, 0), "Waist": (-18, -28, -3), "Head": (-8, 14, 0), "Shift": (0, -.09, -.10), "Knees": (.5, 0, 0), "LeftShoulder": (90, 0, 4), "LeftElbow": (6, 0, 0), "LeftWrist": (4, 0, 0), "LeftHand": (.3, .5, 0), "RightShoulder": (-26, 0, 30), "RightElbow": (38, 0, 0), "Jaw": (.9, 0, 0), "RightStep": (.05, 1.1, 0)}),
            (1.05, {"Hips": (-8, -10, 0), "Waist": (-14, -18, -2), "Head": (-2, 9, 0), "Shift": (0, -.06, -.05), "Knees": (.4, 0, 0), "LeftShoulder": (84, 0, 6), "LeftElbow": (14, 0, 0), "LeftHand": (.55, .2, 0), "RightShoulder": (-8, 0, 28), "RightElbow": (42, 0, 0), "Jaw": (.6, 0, 0), "RightStep": (.05, 1.1, 0)}),
            (1.5, {}),
        ]},
        # hand over hand: one reaches out along the chain and takes hold, the other pulls to his hip and lets go. He rocks back with every pull.
        # Client/Chain plays it, slower while somebody is fighting on the other end
        "Reel": {"long": 14.4, "blendIn": .14, "blendOut": .30, "keys": [(0, {})] + [k for i in range(24) for k in (
            (.10 + .6 * i, {"Hips": (-6, -8, 0), "Waist": (-10, -14, -2), "Head": (-4, 8, 0), "Shift": (0, -.06, -.02), "Knees": (.4, 0, 0), "LeftShoulder": (84, 0, 2), "LeftElbow": (12, 0, 0), "LeftHand": (1, 0, 0), "RightShoulder": (30, 0, 10), "RightElbow": (100, 0, 0), "Jaw": (.5, 0, 0)}),
            (.40 + .6 * i, {"Hips": (-5, 8, 0), "Waist": (-8, 14, 2), "Head": (-4, -8, 0), "Shift": (0, -.07, .03), "Knees": (.45, 0, 0), "LeftShoulder": (30, 0, 12), "LeftElbow": (100, 0, 0), "LeftHand": (1, 0, 0), "RightShoulder": (84, 0, -4), "RightElbow": (12, 0, 0), "Jaw": (.75, 0, 0)}),
        )] + [(14.4, {})]},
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
