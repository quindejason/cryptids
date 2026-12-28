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
    # under the snow: nothing of him shows, wherever the ground goes (Client/Burrow draws the ridge)
    "Below": dict(pair((120, 0, 30), (40, 0, 0), (20, 0, 0)), Hips=(-84, 0, 0), Waist=(0, 0, 0), Head=(10, 0, 0), Shift=(0, 0, -.30), Jaw=(0, 0, 0), Under=(1.7, 1, 0), **OPEN),
    # buried to the chest, one arm out of the snow
    "Dig": {"Hips": (-10, 0, 0), "Waist": (-16, 8, 0), "Head": (20, 0, 6), "Jaw": (.9, 0, 0), "LeftShoulder": (150, 0, 14), "LeftElbow": (30, 0, 0), "LeftHand": (0, .9, 0), "RightShoulder": (60, 0, 20), "RightElbow": (20, 0, 0), "RightHand": (.1, .6, 0)},
}
SPEC["Acts"] = {
    # goes down on his haunches, and throws his whole self at you, both paws first. If nobody is there he slides on
    "Swing": {"low": 5, "long": 1.65, "blendOut": .5, "hit": .42, "keys": [
        (0, {}),
        (.20, dict(pair((-12, 0, 34), (46, 0, 0), (10, 0, 0)), Hips=(-16, 0, 0), Waist=(-14, 0, 0), Head=(26, 0, 0), Shift=(0, -.12, .06), Knees=(.6, 0, 0), Jaw=(.3, 0, 0), **OPEN)),
        (.42, dict(pair((104, 0, -4), (5, 0, 0), (-14, 0, 0)), Hips=(-34, 0, 0), Waist=(-26, 0, 0), Head=(40, 0, 0), Shift=(0, -.10, -.12), Jaw=(1, 0, 0), LeftStep=(.05, -1.0, 4), RightStep=(.05, 1.4, 0), **OPEN), "snap"),
        (.66, dict(pair((102, 0, 0), (10, 0, 0), (4, 0, 0)), Hips=(-36, 0, 0), Waist=(-28, 0, 0), Head=(42, 0, 0), Shift=(0, -.15, -.12), Knees=(.5, 0, 0), Jaw=(.9, 0, 0), LeftStep=(.05, -1.2, 6), RightStep=(.05, 1.5, 2), **OPEN)),
        (1.05, dict(pair((88, 0, 8), (18, 0, 0), (12, 0, 0)), Hips=(-28, 0, 0), Waist=(-28, 0, 0), Head=(36, 0, 0), Shift=(0, -.13, -.06), Knees=(.6, 0, 0), Jaw=(.5, 0, 0), LeftStep=(.05, -.9, 6), RightStep=(.05, 1.2, 2), **OPEN)),
        (1.65, {}),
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
    # Snow Burrow. How a polar bear breaks into a seal's den: he sits back on his haunches, goes up on his hind legs, and comes down with his whole weight behind both paws.
    # Here he keeps going: paws, nose, shoulders, and his legs are the last to go. Snow is thrown when his paws go in, at .56 (Game/Burrow, Client/Burrow)
    "Burrow": {"long": .92, "blendIn": .06, "blendOut": .06, "hit": .56, "keys": [
        (0, {}),
        (.20, dict(pair((-24, 0, 26), (52, 0, 0), (-6, 0, 0)), Hips=(-14, 0, 0), Waist=(-16, 0, 0), Head=(24, 0, 0), Shift=(0, -.17, .07), Knees=(.7, 0, 0), Jaw=(.1, 0, 0), Under=(0, 0, 0), **OPEN)),
        (.40, dict(pair((158, 0, 16), (26, 0, 0), (-14, 0, 0)), Hips=(12, 0, 0), Waist=(16, 0, 0), Head=(4, 0, 0), Shift=(0, .10, -.02), Jaw=(.7, 0, 0), Under=(0, .25, 0), **OPEN)),
        (.56, dict(pair((166, 0, 8), (6, 0, 0), (10, 0, 0)), Hips=(-74, 0, 0), Waist=(-26, 0, 0), Head=(-4, 0, 0), Shift=(0, -.02, -.40), Jaw=(.3, 0, 0), Under=(.16, 1, 0), **OPEN), "snap"),
        (.72, dict(pair((150, 0, 20), (14, 0, 0), (20, 0, 0)), Hips=(-104, 0, 0), Waist=(-12, 0, 0), Head=(-10, 0, 0), Shift=(0, 0, -.62), Jaw=(0, 0, 0), Under=(.86, 1, 0), **OPEN)),
        (.92, dict(pair((120, 0, 30), (40, 0, 0), (20, 0, 0)), Hips=(-84, 0, 0), Waist=(0, 0, 0), Head=(10, 0, 0), Shift=(0, 0, -.30), Jaw=(0, 0, 0), Under=(1.7, 1, 0), **OPEN)),
    ]},
    # and out again: straight up through the crust with both arms, higher than he stands; down on his feet, and the weight goes on into his knees. A second later he can grab
    "Burst": {"long": 1.55, "blendIn": .01, "blendOut": .5, "hit": .10, "keys": [
        (0, dict(pair((172, 0, 6), (18, 0, 0), (0, 0, 0)), Hips=(0, 0, 0), Waist=(4, 0, 0), Head=(10, 0, 0), Shift=(0, 0, -.10), Jaw=(.2, 0, 0), Under=(1.15, 1, 0), **OPEN)),
        (.10, dict(pair((176, 0, 10), (8, 0, 0), (0, 0, 0)), Hips=(4, 0, 0), Waist=(8, 0, 0), Head=(16, 0, 0), Shift=(0, 0, -.04), Jaw=(.7, 0, 0), Under=(.42, 1, 0), **OPEN)),
        (.24, dict(pair((150, 0, 40), (22, 0, 0), (-10, 0, 0)), Hips=(8, 0, 0), Waist=(16, 0, 0), Head=(14, 0, 0), Shift=(0, .16, 0), Jaw=(1, 0, 0), Under=(0, .75, 0), **OPEN)),
        (.44, dict(pair((86, 0, 44), (34, 0, 0), (6, 0, 0)), Hips=(-20, 0, 0), Waist=(-26, 0, 0), Head=(34, 0, 0), Shift=(0, -.19, .03), Knees=(.75, 0, 0), Jaw=(1, 0, 0), Under=(0, 0, 0), LeftStep=(.35, .3, 14), RightStep=(.35, -.3, 14), **OPEN), "snap"),
        (.62, dict(pair((74, 0, 40), (40, 0, 0), (4, 0, 0)), Hips=(-16, 6, 0), Waist=(-20, 14, 3), Head=(26, 20, 6), Shift=(0, -.14, .03), Knees=(.65, 0, 0), Jaw=(.8, 0, 0), Under=(0, 0, 0), LeftStep=(.35, .3, 14), RightStep=(.35, -.3, 14), **OPEN)),
        (.80, dict(pair((66, 0, 34), (42, 0, 0), (2, 0, 0)), Hips=(-13, -6, 0), Waist=(-16, -14, -3), Head=(22, -18, -5), Shift=(0, -.10, .02), Knees=(.55, 0, 0), Jaw=(.7, 0, 0), Under=(0, 0, 0), LeftStep=(.30, .3, 12), RightStep=(.30, -.3, 12), **OPEN)),
        (1.05, dict(pair((44, 0, 18), (36, 0, 0), (-6, 0, 0)), Hips=(-8, 0, 0), Waist=(-14, 0, 0), Head=(14, 0, 0), Shift=(0, -.04, 0), Knees=(.4, 0, 0), Jaw=(.45, 0, 0), Under=(0, 0, 0), **WAIT)),
        (1.55, {}),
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
    # Why the first one looked bad (Brady, 27 Dec 2026: "yeti looks kinda bad"), held against the Wendigo's frame by frame: he stood still for a second and a half,
    # the squeezes moved a fifth of a stud under the fur, and nothing carried weight. Now every part moves his whole body, as lifting 70 kilos does:
    # down to take them round the middle, legs drive up and his back leans away from the load, he shakes them as a bear shakes what it holds,
    # arches right back for the squeeze that ends it, and then only opens his arms.
    (0, dict(pair((86, 0, 40), (12, 0, 0)), Hips=(-12, 0, 0), Waist=(-18, 0, 0), Head=(16, 0, 0), Jaw=(.8, 0, 0), **OPEN)),
    (.22, hug(66, 58, Hips=(-22, 0, 0), Waist=(-28, 0, 0), Head=(24, 0, 0), Shift=(0, -.15, -.04), Knees=(.6, 0, 0), Jaw=(.5, 0, 0)), "snap"),
    (.48, hug(74, 74, Hips=(-4, 0, 0), Waist=(-4, 0, 0), Head=(10, 0, 0), Shift=(0, -.05, 0), Knees=(.4, 0, 0), Jaw=(.3, 0, 0))),
    (.70, hug(46, 80, Hips=(10, 0, 0), Waist=(15, 0, 0), Head=(-2, 0, 0), Shift=(0, 0, .05), Knees=(.25, 0, 0), Jaw=(.15, 0, 0))),
    (.90, hug(50, 78, Hips=(7, 0, 0), Waist=(10, 0, 0), Head=(2, 0, 6), Shift=(0, -.02, .03), Knees=(.3, 0, 0), Jaw=(.1, 0, 0))),
    (1.04, hug(74, 94, Hips=(0, 0, 0), Waist=(-7, 0, 0), Head=(12, 0, 8), Shift=(0, -.05, 0), Knees=(.42, 0, 0), Jaw=(.7, 0, 0)), "snap"),
    (1.20, hug(56, 90, Hips=(4, 10, 3), Waist=(6, 18, 4), Head=(6, 8, 6), Shift=(.05, -.03, 0), Knees=(.4, 0, 0), Jaw=(.5, 0, 0))),
    (1.36, hug(56, 90, Hips=(4, -10, -3), Waist=(6, -18, -4), Head=(6, -8, -6), Shift=(-.05, -.03, 0), Knees=(.4, 0, 0), Jaw=(.6, 0, 0))),
    (1.50, hug(36, 98, Hips=(12, 0, 0), Waist=(21, 0, 0), Head=(16, 0, 0), Shift=(0, .01, .07), Knees=(.22, 0, 0), Jaw=(1, 0, 0)), "snap"),
    (1.82, hug(40, 96, Hips=(10, 0, 0), Waist=(17, 0, 0), Head=(12, 0, 5), Shift=(0, 0, .06), Knees=(.25, 0, 0), Jaw=(1, 0, 0))),
    (2.08, hug(70, 88, Hips=(-3, 0, 0), Waist=(-7, 0, 0), Head=(-6, 0, 4), Shift=(0, -.03, 0), Knees=(.35, 0, 0), Jaw=(.5, 0, 0))),
    (2.25, dict(pair((64, 0, 30), (30, 0, 0)), Hips=(-6, 0, 0), Waist=(-10, 0, 0), Head=(-8, 0, 0), Shift=(0, -.03, 0), Knees=(.4, 0, 0), Jaw=(.4, 0, 0), **OPEN)),
    (2.50, dict(pair((40, 0, 18), (30, 0, 0)), Hips=(-9, 0, 0), Waist=(-16, 0, 0), Head=(-14, 0, 4), Shift=(0, -.04, 0), Knees=(.38, 0, 0), Jaw=(.3, 0, 0), **OPEN)),
    (3.0, dict(pair((24, 0, 10), (30, 0, 0), (-14, 0, 0)), Hips=(-9, 0, 0), Waist=(-18, 0, 0), Head=(-16, 0, 8), Shift=(0, -.04, 0), Knees=(.35, 0, 0), Jaw=(.22, 0, 0), **WAIT)),
]
L, R = (.9, .1, .45), (-.9, .1, .45)                                                                # his hands meet behind your back
SIDE = -1                                                                                           # which way his shake carries you (checked in a render)
SPEC["Victim"] = {"near": 3.4, "limp": 1.50, "long": 3.0, "ends": "still", "fight": (62, 34, 46), "loose": (12, 58, 16), "keys": [
    (.22, (0, -1.25, -3.0), (0, 0, 1), (0, 1, 0), L, R, "snap"),
    (.48, (0, .30, -2.80), (0, .08, 1), (0, 1, -.08), L, R),
    (.70, (0, 1.10, -1.85), (0, .34, 1), (0, 1, -.34), L, R),
    (.90, (0, 1.00, -1.95), (.03, .28, 1), (.03, 1, -.28), L, R),
    (1.04, (0, .95, -2.30), (.03, .36, 1), (.05, 1, -.36), L, R, "snap"),
    (1.20, (SIDE * .65, 1.00, -2.00), (-SIDE * .32, .30, 1), (SIDE * .10, 1, -.30), L, R),
    (1.36, (-SIDE * .65, 1.00, -2.00), (SIDE * .32, .30, 1), (-SIDE * .10, 1, -.30), L, R),
    (1.50, (0, 1.30, -1.50), (0, .62, 1), (0, 1, -.62), L, R, "snap"),
    (1.82, (0, 1.20, -1.60), (.05, .56, 1), (.14, 1, -.56), L, R),
    (2.08, (0, .75, -2.50), (.05, .40, 1), (.18, 1, -.40), L, R),
    # he opens his arms and you fall as things fall: 1.2 studs in the first tenth of a second, 4.3 by the second
    (2.25, (0, .45, -2.85), (.05, .40, 1), (.20, 1, -.40), L, R),
    (2.36, (0, -.75, -3.05), (.08, .70, .70), (.14, .70, -.70)),
    (2.46, (0, -3.72, -3.5), (.10, .95, .30), (.10, .30, -.95), "snap"),
    (2.60, (0, -3.98, -3.6), (.10, .97, .22), (.10, .22, -.97)),
    (3.0, (0, -4.02, -3.6), (.10, .97, .22), (.10, .22, -.97)),
]}
