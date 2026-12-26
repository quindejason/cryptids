"""How the Yeti carries himself: a bear that has stood up. Angles as in Shared/Moves (see Bigfoot's moves.py, whose tables he borrows where they fit).
What a standing bear does and Bigfoot doesn't: the feet are far apart and he waddles, the whole trunk rolls over the foot that carries it; the trunk is long and hardly turns at the waist;
short steps for his size; the paws hang in front of him, bent at the wrist, and flop; he stops, sways and lifts his nose to smell. Everything takes him a moment longer, and lands harder."""
import copy
import elder

OLD = elder.load("moves")
pair, FISTS, OPEN = OLD.pair, OLD.FISTS, OLD.OPEN
WHO, ROAR = "Yeti", "Bellow"
SPEC = copy.deepcopy(OLD.SPEC)
WAIT = {"LeftHand": (.04, .45, 0), "RightHand": (.04, .45, 0)}

SPEC.update({
    "pace": .92, "runs": (.55, 1.4), "stride": (4.3, .29), "stance": .46, "lift": (.07, .13), "crouch": .030, "hunch": 4, "runLean": 17, "sway": .058, "ball": .80, "flick": .55,
    "heft": {"drop": .013, "surge": .007, "chest": 2.4, "roll": 3.4, "head": 1.2, "arm": 2.8, "lag": .15, "idle": 1.5},
    "hipTurn": 8, "chestTurn": 4, "hipRoll": 7, "kneeOut": .42, "wide": 1.0, "breath": (.26, 2.8), "headPitch": 0, "headLoose": .13, "grip": .03, "rock": 1.6,
    "arms": {"shoulder": (14, 0, 3), "elbow": (26, 0, 0), "wrist": (-16, 0, 0), "hang": .55, "walk": 9, "run": 26, "pump": 16},
    "habit": {"every": (2.2, 5.2), "turn": 26, "nod": 12, "tilt": 6, "speed": 2.4},                              # nose up, into the wind
    "jaw": {"shut": 0, "wide": 33, "rest": .05, "pant": .10},
})
SPEC["Poses"] = {
    # a dark shape in the snow, not moving
    "Still": dict(pair((8, 0, 4), (18, 0, 0), (-10, 0, 0)), rooted=True, Hips=(0, 0, 0), Waist=(-4, 0, 0), Head=(-6, 0, 3), Jaw=(0, 0, 0), **WAIT),
    # as tall as he goes: the way a bear looks over the bushes
    "Tall": dict(pair((30, 0, 6), (62, 0, 0), (-40, 0, 0)), Hips=(5, 0, 0), Waist=(10, 0, 0), Head=(10, 0, 0), Shift=(0, .03, .01), Jaw=(.12, 0, 0), **WAIT),
    "Loom": dict(pair((40, 0, 14), (34, 0, 0)), Hips=(-8, 0, 0), Waist=(-18, 5, 0), Head=(4, 0, 8), Shift=(0, -.03, 0), Jaw=(.6, 0, 0), LeftHand=(.1, .7, 0), RightHand=(.1, .7, 0)),
    "Lunge": dict(pair((88, 0, 34), (26, 0, 0), (20, 0, 0)), Hips=(-14, 0, 0), Waist=(-20, 0, 0), Head=(18, 0, 5), Shift=(0, -.05, .06), Jaw=(1, 0, 0), **OPEN),
    # nose to the snow, over somebody's footprints
    "Track": dict(pair((70, 0, 14), (8, 0, 0)), Hips=(-38, 0, 0), Waist=(-28, 0, 0), Head=(30, 14, 4), Shift=(0, -.18, .05), Knees=(.7, 0, 0), Jaw=(.05, 0, 0), LeftHand=(0, .5, 0), RightHand=(0, .5, 0)),
    "Back": OLD.SPEC["Poses"]["Back"],
    # buried to the chest, one arm out of the snow
    "Dig": {"Hips": (-10, 0, 0), "Waist": (-16, 8, 0), "Head": (20, 0, 6), "Jaw": (.9, 0, 0), "LeftShoulder": (150, 0, 14), "LeftElbow": (30, 0, 0), "LeftHand": (0, .9, 0), "RightShoulder": (60, 0, 20), "RightElbow": (20, 0, 0), "RightHand": (.1, .6, 0)},
}
SPEC["Acts"] = {
    # a bear's blow: the paw goes up and out, then down across you with the claws first
    "Swing": {"low": 20, "long": 1.05, "blendOut": .34, "hit": .42, "keys": [
        (0, {}),
        (.26, {"Hips": (5, -12, 0), "Waist": (10, -26, 6), "Head": (6, 12, 0), "Jaw": (.4, 0, 0), "RightShoulder": (22, 0, 61), "RightElbow": (21, 0, 0), "RightWrist": (30, 0, 0), "RightHand": (.05, .9, 0), "LeftShoulder": (44, 0, 14), "LeftElbow": (40, 0, 0), "RightStep": (.1, -.4, 6)}),
        (.42, {"Hips": (-14, 18, 0), "Waist": (-26, 32, -8), "Head": (12, -12, 0), "Shift": (0, -.07, -.05), "Jaw": (1, 0, 0), "RightShoulder": (75, 0, -5), "RightElbow": (4, 0, 0), "RightWrist": (-18, 0, 0), "RightHand": (.25, .7, 0), "LeftShoulder": (-10, 0, 18), "LeftElbow": (26, 0, 0), "RightStep": (.05, 1.2, 0)}, "snap"),
        (.60, {"Hips": (-17, 24, 2), "Waist": (-30, 42, -8), "Head": (12, -22, 0), "Shift": (-.01, -.08, -.06), "Jaw": (.7, 0, 0), "RightShoulder": (34, 0, -38), "RightElbow": (22, 0, 0), "RightHand": (.35, .4, 0), "LeftShoulder": (-14, 0, 20), "LeftElbow": (26, 0, 0), "RightStep": (.05, 1.3, 0)}),
        (1.05, {}),
    ]},
    # a long breath in, on his toes. Then down on both paws, and everything goes white at 0.95
    "Whiteout": {"long": 2.7, "blendIn": .15, "blendOut": .55, "hit": .95, "keys": [
        (0, {}),
        (.42, dict(pair((74, 0, 44), (52, 0, 0), (-20, 0, 0)), Hips=(6, 0, 0), Waist=(16, 0, 0), Head=(16, 0, 0), Shift=(0, .02, .02), Jaw=(.35, 0, 0), **WAIT)),
        (.78, dict(pair((132, 0, 40), (48, 0, 0), (10, 0, 0)), Hips=(10, 0, 0), Waist=(24, 0, 0), Head=(20, 0, 0), Shift=(0, .045, .03), Jaw=(.2, 0, 0), **OPEN)),
        (.95, dict(pair((78, 0, 22), (6, 0, 0)), Hips=(-34, 0, 0), Waist=(-34, 0, 0), Head=(48, 0, 0), Shift=(0, -.17, .04), Knees=(.6, 0, 0), Jaw=(1, 0, 0), **OPEN), "snap"),
        (1.35, dict(pair((78, 0, 24), (10, 0, 0)), Hips=(-31, 0, 0), Waist=(-30, 6, 0), Head=(52, 10, 4), Shift=(0, -.16, .04), Knees=(.6, 0, 0), Jaw=(.95, 0, 0), **OPEN)),
        (1.80, dict(pair((78, 0, 24), (10, 0, 0)), Hips=(-32, 0, 0), Waist=(-31, -6, 0), Head=(50, -11, -4), Shift=(0, -.16, .04), Knees=(.6, 0, 0), Jaw=(1, 0, 0), **OPEN)),
        (2.10, dict(pair((66, 0, 16), (16, 0, 0)), Hips=(-24, 0, 0), Waist=(-24, 0, 0), Head=(26, 0, 0), Shift=(0, -.12, .03), Knees=(.5, 0, 0), Jaw=(.35, 0, 0), **WAIT)),
        (2.7, {}),
    ]},
    "Bellow": OLD.SPEC["Acts"]["Bellow"],
    # stands up as tall as he goes and smells the wind: left, right, and there you are
    "Sniff": {"long": 2.6, "blendIn": .3, "blendOut": .5, "keys": [
        (0, {}),
        (.50, dict(pair((30, 0, 6), (64, 0, 0), (-44, 0, 0)), Hips=(5, 0, 0), Waist=(11, 8, 0), Head=(18, 18, 0), Shift=(0, .03, .01), Jaw=(.10, 0, 0), **WAIT)),
        (.85, dict(pair((31, 0, 6), (66, 0, 0), (-46, 0, 0)), Hips=(5, 0, 0), Waist=(12, 4, 0), Head=(25, 10, 3), Shift=(0, .03, .01), Jaw=(.02, 0, 0), **WAIT)),
        (1.25, dict(pair((30, 0, 6), (64, 0, 0), (-44, 0, 0)), Hips=(5, 0, 0), Waist=(11, -8, 0), Head=(17, -20, 0), Shift=(0, .03, .01), Jaw=(.10, 0, 0), **WAIT)),
        (1.60, dict(pair((31, 0, 6), (66, 0, 0), (-46, 0, 0)), Hips=(5, 0, 0), Waist=(12, -5, 0), Head=(25, -12, -3), Shift=(0, .03, .01), Jaw=(.02, 0, 0), **WAIT)),
        (1.95, dict(pair((24, 0, 6), (48, 0, 0), (-30, 0, 0)), Hips=(0, 0, 0), Waist=(-4, 0, 0), Head=(-6, 0, 0), Jaw=(.25, 0, 0), **WAIT)),
        (2.6, {}),
    ]},
    # wades out of deep snow: shakes himself like a wet dog
    "Shake": {"long": 1.7, "blendIn": .12, "blendOut": .4, "keys": [(0, {})]
        + [(.18 + .11 * i, dict(pair((22, 0, 20), (28, 0, 0)), Hips=(-6, (-9, 9)[i % 2], (3, -3)[i % 2]), Waist=(-10, (22, -22)[i % 2], (-6, 6)[i % 2]), Head=(-4, (-30, 30)[i % 2], (14, -14)[i % 2]), Jaw=(.2, 0, 0), **WAIT)) for i in range(10)] + [(1.7, {})]},
}

# ---- the kill: a bear's hug. Both arms round you, off your feet and into the ice on his chest; he squeezes twice; then he lets you fall in the snow and stands over you.
HUG = dict(LeftHand=(.55, .3, 0), RightHand=(.55, .3, 0))
hug = lambda sh, el, **o: dict(pair((sh * .42, 66, 22), (el * .86, 0, 0), (20, 0, 0)), **HUG, **o)                         # y 66 lays his forearms across, not up
SPEC["Kill"] = [
    (0, dict(pair((86, 0, 40), (12, 0, 0)), Hips=(-12, 0, 0), Waist=(-18, 0, 0), Head=(16, 0, 0), Jaw=(.8, 0, 0), **OPEN)),
    (.22, hug(70, 62, Hips=(-16, 0, 0), Waist=(-20, 0, 0), Head=(22, 0, 0), Shift=(0, -.08, 0), Knees=(.45, 0, 0), Jaw=(.5, 0, 0)), "snap"),
    (.62, hug(78, 78, Hips=(5, 0, 0), Waist=(8, 0, 0), Head=(-6, 0, 0), Knees=(.35, 0, 0), Jaw=(.15, 0, 0))),
    (.90, hug(78, 76, Hips=(6, 0, 0), Waist=(11, 0, 0), Head=(-10, 0, 6), Knees=(.35, 0, 0), Jaw=(.05, 0, 0))),
    (1.04, hug(80, 92, Hips=(2, 0, 0), Waist=(1, 0, 0), Head=(4, 0, 10), Knees=(.4, 0, 0), Jaw=(.7, 0, 0)), "snap"),
    (1.36, hug(80, 88, Hips=(4, 3, 0), Waist=(5, 6, 0), Head=(0, 6, 8), Knees=(.4, 0, 0), Jaw=(.35, 0, 0))),
    (1.50, hug(80, 96, Hips=(2, -3, 0), Waist=(0, -6, 0), Head=(8, -4, 12), Knees=(.4, 0, 0), Jaw=(1, 0, 0)), "snap"),
    (1.95, hug(78, 94, Hips=(4, 0, 0), Waist=(5, 0, 0), Head=(14, 0, 4), Knees=(.35, 0, 0), Jaw=(.9, 0, 0))),
    (2.20, dict(pair((64, 0, 26), (30, 0, 0)), Hips=(-6, 0, 0), Waist=(-10, 0, 0), Head=(-8, 0, 0), Shift=(0, -.03, 0), Knees=(.4, 0, 0), Jaw=(.4, 0, 0), **OPEN)),
    (3.0, dict(pair((24, 0, 10), (30, 0, 0), (-14, 0, 0)), Hips=(-9, 0, 0), Waist=(-18, 0, 0), Head=(-14, 0, 8), Shift=(0, -.04, 0), Knees=(.35, 0, 0), Jaw=(.22, 0, 0), **WAIT)),
]
L, R = (.9, .1, .45), (-.9, .1, .45)                                                                # his hands meet behind your back
SPEC["Victim"] = {"near": 3.4, "limp": 1.50, "long": 3.0, "ends": "still", "fight": (62, 34, 46), "loose": (12, 58, 16), "keys": [
    (.22, (0, -1.25, -3.0), (0, 0, 1), (0, 1, 0), L, R, "snap"),
    (.46, (0, .35, -2.75), (0, .10, 1), (0, 1, -.10), L, R),
    (.70, (0, 1.10, -2.50), (0, .16, 1), (0, 1, -.16), L, R),
    (.96, (0, 1.10, -2.50), (.03, .18, 1), (.03, 1, -.18), L, R),
    (1.04, (0, 1.14, -2.30), (.03, .34, 1), (.05, 1, -.34), L, R, "snap"),
    (1.36, (.04, 1.12, -2.36), (.05, .28, 1), (.03, 1, -.28), L, R),
    (1.50, (-.04, 1.16, -2.22), (-.05, .55, 1), (-.08, 1, -.55), L, R, "snap"),
    (1.98, (0, 1.12, -2.30), (.05, .50, 1), (.16, 1, -.50), L, R),
    (2.14, (0, .60, -2.75), (.05, .42, 1), (.20, 1, -.42), L, R),
    (2.46, (0, -3.72, -3.5), (.10, .95, .30), (.10, .30, -.95), "snap"),
    (2.60, (0, -3.98, -3.6), (.10, .97, .22), (.10, .22, -.97)),
    (3.0, (0, -4.02, -3.6), (.10, .97, .22), (.10, .22, -.97)),
]}
