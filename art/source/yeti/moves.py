"""How the Yeti carries himself: a bear that has stood up. Angles as in Shared/Moves (see Bigfoot's moves.py, whose tables he borrows where they fit).
What a standing bear does and Bigfoot doesn't: the feet are far apart and he waddles, the whole trunk rolls over the foot that carries it; the trunk is long and hardly turns at the waist;
short steps for his size; the paws hang in front of him, bent at the wrist, and flop; he stops, sways and lifts his nose to smell. Everything takes him a moment longer, and lands harder."""
import copy, math
import elder

OLD = elder.load("moves")
pair, FISTS, OPEN = OLD.pair, OLD.FISTS, OLD.OPEN
WHO, ROAR = "Yeti", "Bellow"
SPEC = copy.deepcopy(OLD.SPEC)
WAIT = {"LeftHand": (.04, .45, 0), "RightHand": (.04, .45, 0)}


def each(left, right, **o):
    """Two arms that do different things: { shoulder, elbow, wrist } for each."""
    return dict({s + j: v for s, a in (("Left", left), ("Right", right)) for j, v in zip(("Shoulder", "Elbow", "Wrist"), a)}, **o)


def shaken(start, end, n, hz, power, first, last):
    """Keys of a wet dog's shake: it begins at the head and runs down him to the hips, and the arms are thrown after it.
    first, last: the pose under it at both ends. power(k): how hard, from 0 to 1 along the way."""
    keys = []
    for i in range(n + 1):
        k, t = i / n, start + (end - start) * i / n
        e, f = power(k), 2 * math.pi * hz * (t - start)
        s = lambda late: e * math.sin(f - late)
        on = {"Head": (0, 34 * s(0), 13 * s(.5)), "Waist": (0, 21 * s(.7), -6 * s(1.1)), "Hips": (0, 9 * s(1.4), 3 * s(1.8)), "Shift": (.012 * s(1.4), 0, 0),
              "LeftShoulder": (11 * s(1.5), 0, 13 * s(1.7)), "RightShoulder": (-11 * s(1.5), 0, -13 * s(1.7)), "LeftElbow": (13 * s(2.2), 0, 0), "RightElbow": (-13 * s(2.2), 0, 0)}
        keys.append((round(t, 3), {j: tuple(round(a + (b - a) * k + c, 3 if j == "Shift" else 1) if j in on else a + (b - a) * k for a, b, c in zip(first[j], last[j], on.get(j, (0, 0, 0)))) for j in first}))
    return keys


DUG = dict(pair((22, 0, 20), (30, 0, 0)), Hips=(-7, 0, 0), Waist=(-11, 0, 0), Head=(-6, 0, 0), Shift=(0, -.05, 0), Knees=(.4, 0, 0), Jaw=(.2, 0, 0), LeftHand=(.3, .3, 0), RightHand=(.3, .3, 0))   # bent, feet apart: how he stands while he shakes

SPEC.update({
    "pace": .92, "runs": (.55, 1.4), "stride": (4.3, .29), "stance": .46, "lift": (.07, .13), "crouch": .030, "hunch": 4, "runLean": 17, "sway": .058, "ball": .80, "flick": .55,
    "heft": {"drop": .013, "surge": .007, "chest": 2.4, "roll": 3.4, "head": 1.2, "arm": 2.8, "lag": .15, "idle": 1.5},
    "hipTurn": 8, "chestTurn": 4, "hipRoll": 7, "kneeOut": .42, "wide": 1.0, "breath": (.26, 2.8), "headPitch": 0, "headLoose": .13, "grip": .03, "rock": 1.6,
    "arms": {"shoulder": (14, 0, 3), "elbow": (26, 0, 0), "wrist": (-16, 0, 0), "hang": .55, "walk": 9, "run": 26, "pump": 16},
    "habit": {"every": (2.2, 5.2), "turn": 26, "nod": 12, "tilt": 6, "speed": 2.4},                              # nose up, into the wind
    "jaw": {"shut": 0, "wide": 33, "rest": .05, "pant": .10},
})
BELOW = dict(pair((120, 0, 30), (40, 0, 0), (20, 0, 0)), Hips=(-84, 0, 0), Waist=(0, 0, 0), Head=(10, 0, 0), Shift=(0, 0, -.30), Jaw=(0, 0, 0), Under=(1.7, 1, 0), **OPEN)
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
    "Below": BELOW,
    # buried to the chest, one arm out of the snow
    "Dig": {"Hips": (-10, 0, 0), "Waist": (-16, 8, 0), "Head": (20, 0, 6), "Jaw": (.9, 0, 0), "LeftShoulder": (150, 0, 14), "LeftElbow": (30, 0, 0), "LeftHand": (0, .9, 0), "RightShoulder": (60, 0, 20), "RightElbow": (20, 0, 0), "RightHand": (.1, .6, 0)},
}
SPEC["Acts"] = {
    # goes down on his haunches, and throws his whole self at you, both paws first. His chest follows them down, and if nobody is there he slides on over his paws and heaves himself up, one arm after the other.
    # From .36 to .68 the angles of the arms were worked out so that the paws go exactly where they always went, whatever his back does: Shared/Swings hits by that way
    "Swing": {"low": 5, "long": 1.65, "blendOut": .45, "hit": .42, "keys": [
        (0, {}),
        (.16, each(((-20, 0, 30), (38, 0, 0), (6, 0, 0)), ((2, 0, 36), (58, 0, 0), (12, 0, 0)), Hips=(-15, 8, 2), Waist=(-12, 10, 0), Head=(22, -3, 3), Shift=(-.01, -.13, .08), Knees=(.65, 0, 0), Jaw=(.2, 0, 0), LeftStep=(.05, -.2, 2), RightStep=(.05, .1, 0), **OPEN)),
        (.27, each(((-24, 0, 36), (42, 0, 0), (12, 0, 0)), ((-18, 0, 38), (52, 0, 0), (12, 0, 0)), Hips=(-21, 6, 2), Waist=(-13, 8, 0), Head=(27, 0, 2), Shift=(0, -.15, .02), Knees=(.65, 0, 0), Jaw=(.45, 0, 0), LeftStep=(.05, -.4, 2), RightStep=(.05, .3, 0), **OPEN)),
        (.36, each(((44.8, -10.3, 4.1), (33.9, 0, 0), (-11.4, .9, -.8)), ((37.7, -25.3, 20.5), (34.7, 0, 0), (-2.1, .9, -9)), Hips=(-27, 4, 2), Waist=(-17, 5, 0), Head=(33, 0, 0), Shift=(0, -.12, -.07), Knees=(.55, 0, 0), Jaw=(.8, 0, 0), LeftStep=(.05, -.7, 3), RightStep=(.05, .8, 0), **OPEN)),
        (.39, each(((64.1, -4.2, 4.3), (29, 0, 0), (-12.5, .8, .8)), ((59.4, -10, 8.6), (32.7, 0, 0), (-10.1, 1.9, -3.6)), Hips=(-31, 1, 1), Waist=(-21, 1, 0), Head=(37, 0, 0), Shift=(0, -.105, -.11), Knees=(.5, 0, 0), Jaw=(.95, 0, 0), LeftStep=(.05, -.9, 4), RightStep=(.05, 1.2, 0), **OPEN)),
        (.42, each(((97.4, 6.9, 3.7), (17.2, 0, 0), (-17.2, 1.7, -1.1)), ((100.3, -4.5, -11), (9.7, 0, 0), (-14.6, 1.5, 2.5)), Hips=(-34, -2, 0), Waist=(-26, -3, 0), Head=(40, 0, 0), Shift=(0, -.1, -.13), Knees=(.45, 0, 0), Jaw=(1, 0, 0), LeftStep=(.05, -1, 4), RightStep=(.05, 1.4, 0), **OPEN)),
        (.50, each(((99.5, 9.4, 14.6), (42.8, 0, 0), (-29.7, 5.6, -6.3)), ((105.5, 1.7, -15.4), (32.7, 0, 0), (-27.5, 2.5, 3.7)), Hips=(-39, -4, -2), Waist=(-33, -5, 1), Head=(34, 0, -3), Shift=(.01, -.165, -.15), Knees=(.6, 0, 0), Jaw=(.8, 0, 0), LeftStep=(.05, -1.15, 5), RightStep=(.05, 1.5, 1), **OPEN)),
        (.59, each(((105.9, 5.2, -5.7), (12.8, 0, 0), (-5.8, 1.4, .7)), ((98.9, -7.2, .8), (37.6, 0, 0), (-24.1, 2.4, 1.6)), Hips=(-36, 2, -3), Waist=(-31, 3, 2), Head=(41, 4, 3), Shift=(.02, -.15, -.13), Knees=(.55, 0, 0), Jaw=(.95, 0, 0), LeftStep=(.05, -1.2, 6), RightStep=(.05, 1.5, 2), **OPEN)),
        (.68, each(((106.9, 1.5, -7.6), (6.8, 0, 0), (5.6, -.1, 1.1)), ((99.2, -10.5, 5.4), (39.8, 0, 0), (-19.6, 2, -1.3)), Hips=(-36, 3, -2), Waist=(-31, 5, 1), Head=(40, 4, 2), Shift=(.02, -.155, -.13), Knees=(.55, 0, 0), Jaw=(.9, 0, 0), LeftStep=(.05, -1.2, 6), RightStep=(.05, 1.5, 2), **OPEN)),
        (.82, each(((86, 0, 16), (20, 0, 0), (6, 0, 0)), ((96, 0, 4), (16, 0, 0), (2, 0, 0)), Hips=(-36, -6, 3), Waist=(-33, -10, -3), Head=(35, -9, -4), Shift=(-.01, -.165, -.12), Knees=(.6, 0, 0), Jaw=(.7, 0, 0), LeftStep=(.05, -1.2, 6), RightStep=(.05, 1.5, 2), LeftHand=(.35, .5, 0), RightHand=(.2, .6, 0))),
        (1.04, each(((76, 0, 10), (30, 0, 0), (12, 0, 0)), ((82, 0, 14), (8, 0, 0), (22, 0, 0)), Hips=(-29, 5, -2), Waist=(-30, 9, 3), Head=(30, 6, 3), Shift=(.02, -.13, -.07), Knees=(.6, 0, 0), Jaw=(.45, 0, 0), LeftStep=(.05, -.9, 6), RightStep=(.05, 1.2, 2), **OPEN)),
        (1.26, each(((32, 0, 10), (34, 0, 0), (-6, 0, 0)), ((58, 0, 12), (24, 0, 0), (6, 0, 0)), Hips=(-15, 4, -1), Waist=(-22, 5, 2), Head=(14, 3, 1), Shift=(.01, -.07, -.02), Knees=(.5, 0, 0), Jaw=(.3, 0, 0), LeftStep=(.05, -.4, 4), RightStep=(.05, .6, 1), **WAIT)),
        (1.65, {}),
    ]},
    # a long breath in, on his toes. Then down on both paws, and everything goes white at 0.95
    "Whiteout": {"long": 2.7, "blendIn": .15, "blendOut": .5, "hit": .95, "keys": [
        (0, {}),
        (.20, each(((22, 0, 20), (44, 0, 0), (4, 0, 0)), ((14, 0, 24), (50, 0, 0), (10, 0, 0)), Hips=(-9, 3, 0), Waist=(-9, 4, 0), Head=(4, 0, 0), Shift=(0, -.07, .02), Knees=(.5, 0, 0), Jaw=(.15, 0, 0), **WAIT)),
        (.46, each(((88, 0, 44), (56, 0, 0), (-20, 0, 0)), ((70, 0, 46), (62, 0, 0), (-16, 0, 0)), Hips=(5, 2, -1), Waist=(14, 5, -2), Head=(15, 0, 0), Shift=(0, .02, .02), Jaw=(.35, 0, 0), **WAIT)),
        (.76, each(((133, 0, 40), (46, 0, 0), (8, 0, 0)), ((127, 0, 43), (54, 0, 0), (14, 0, 0)), Hips=(10, 0, 1), Waist=(24, -2, 1), Head=(22, 0, 0), Shift=(0, .045, .03), Jaw=(.2, 0, 0), **OPEN)),
        (.95, each(((70.4, -13.4, 4.2), (11.5, 0, 0), (39.8, -8.8, -6.4)), ((64.3, -13.8, 1.7), (16.8, 0, 0), (41.6, -7.7, -3.5)), Hips=(-35, 0, 0), Waist=(-35, 0, 0), Head=(28, 0, 0), Shift=(0, -.18, .03), Knees=(.6, 0, 0), Jaw=(.8, 0, 0), **OPEN), "snap"),
        (1.05, each(((65.2, -11.6, 3.9), (35.4, 0, 0), (37, -7.7, -5.1)), ((59.2, -11.8, .6), (39.9, 0, 0), (38.5, -6.9, -1.8)), Hips=(-39, 0, 0), Waist=(-38, 0, 0), Head=(20, 0, 0), Shift=(0, -.225, .02), Knees=(.75, 0, 0), Jaw=(.7, 0, 0), **OPEN)),
        (1.22, each(((69.6, -12, .9), (6, 0, 0), (44.5, -9, -5.1)), ((58.7, -14.3, 3.9), (20.5, 0, 0), (45.2, -7.7, -.6)), Hips=(-36, 1, -1), Waist=(-32, 2, 1), Head=(52, 5, 2), Shift=(.01, -.19, .02), Knees=(.65, 0, 0), Jaw=(1, 0, 0), **OPEN)),
        (1.42, each(((74.9, -11.9, -1.2), (2, 0, 0), (51.8, -10.2, -6)), ((57.8, -14.6, 7.4), (21.9, 0, 0), (48, -7.8, 0)), Hips=(-36, 2, -2), Waist=(-32, 4, 1), Head=(54, 14, 6), Shift=(.015, -.19, .02), Knees=(.6, 0, 0), Jaw=(.95, 0, 0), **OPEN)),
        (1.64, each(((70.1, -11.8, 5), (6.3, 0, 0), (52.9, -9.8, -6)), ((60.8, -10.6, 1.9), (18.6, 0, 0), (48.9, -7.5, .1)), Hips=(-37, 0, 0), Waist=(-33, 0, 0), Head=(50, 0, 0), Shift=(0, -.195, .02), Knees=(.65, 0, 0), Jaw=(1, 0, 0), **OPEN)),
        (1.86, each(((65.1, -13.2, 10.9), (12.7, 0, 0), (50.8, -9.1, -3.8)), ((67.2, -8.9, -3.4), (.6, 0, 0), (53.9, -7.9, -.2)), Hips=(-36, -2, 2), Waist=(-32, -4, -1), Head=(53, -14, -6), Shift=(-.015, -.19, .02), Knees=(.6, 0, 0), Jaw=(.9, 0, 0), **OPEN)),
        (2.10, each(((52, 0, 14), (26, 0, 0), (14, 0, 0)), ((62, -4, 10), (22, 0, 0), (30, -4, 0)), Hips=(-26, -3, 1), Waist=(-25, -5, -1), Head=(28, -4, -2), Shift=(-.01, -.14, .02), Knees=(.5, 0, 0), Jaw=(.4, 0, 0), **WAIT)),
        (2.36, each(((22, 0, 12), (34, 0, 0), (-8, 0, 0)), ((36, 0, 12), (32, 0, 0), (2, 0, 0)), Hips=(-9, -2, 0), Waist=(-12, -3, 0), Head=(6, 0, 0), Shift=(0, -.05, .01), Knees=(.4, 0, 0), Jaw=(.2, 0, 0), **WAIT)),
        (2.7, {}),
    ]},
    # Snow Burrow. A fox after a mouse, at the size of a bear: he sits back with one foot behind him, throws himself up and over, and goes in steeply, all of him through one hole:
    # paws, nose, shoulders, hips, and his feet last. Snow is thrown when his paws go in, at .56 (Game/Burrow, Client/Burrow).
    # From .86 on nothing of him shows. It holds him down there until the pose "Below" has faded in under it: that one comes from the server, and takes a third of a second.
    "Burrow": {"long": 1.5, "blendIn": .06, "blendOut": .3, "hit": .56, "keys": [
        (0, {}),
        (.19, each(((-34, 0, 24), (30, 0, 0), (-10, 0, 0)), ((-12, 0, 32), (54, 0, 0), (-20, 0, 0)), Hips=(-20, -6, 0), Waist=(-20, -8, 0), Head=(14, 6, 0), Shift=(0, -.21, .09), Knees=(.75, 0, 0), Jaw=(.1, 0, 0), Under=(0, 0, 0), LeftStep=(.1, .5, 4), RightStep=(.1, -.6, 8), **OPEN)),
        (.32, each(((112, 0, 20), (44, 0, 0), (-20, 0, 0)), ((70, 0, 28), (62, 0, 0), (-24, 0, 0)), Hips=(-38, -3, 0), Waist=(-6, -4, 0), Head=(-4, 3, 0), Shift=(0, .02, -.30), Knees=(.5, 0, 0), Jaw=(.6, 0, 0), Under=(0, .1, 0), LeftStep=(.1, .5, 4), RightStep=(.1, -.6, 8), **OPEN)),
        (.43, each(((160, 0, 10), (22, 0, 0), (-10, 0, 0)), ((138, 0, 20), (40, 0, 0), (-16, 0, 0)), Hips=(-80, 3, 2), Waist=(-20, 4, 0), Head=(-34, 0, 0), Shift=(0, .37, -.54), Knees=(.5, 0, 0), Jaw=(.7, 0, 0), Under=(0, .95, 0), LeftStep=(.1, .5, 4), RightStep=(.1, -.6, 8), **OPEN)),
        (.56, each(((168, 0, 8), (6, 0, 0), (6, 0, 0)), ((160, 0, 12), (14, 0, 0), (0, 0, 0)), Hips=(-111, 2, 0), Waist=(-31, 0, 0), Head=(-84, 0, 0), Shift=(0, .37, -.72), Jaw=(.2, 0, 0), Under=(0, .94, 0), LeftStep=(.1, -4, 4), RightStep=(.1, 4, 8), **OPEN)),
        (.66, each(((150, 0, 16), (14, 0, 0), (14, 0, 0)), ((166, 0, 12), (8, 0, 0), (10, 0, 0)), Hips=(-121, 0, 0), Waist=(-25, 0, 0), Head=(-98, 0, 0), Shift=(0, .30, -.80), Jaw=(0, 0, 0), Under=(.75, .87, 0), LeftStep=(.1, 6, 4), RightStep=(.1, -5, 8), **OPEN)),
        (.75, each(((120, 0, 30), (40, 0, 0), (20, 0, 0)), ((140, 0, 24), (30, 0, 0), (20, 0, 0)), Hips=(-130, 0, 0), Waist=(-4, 0, 0), Head=(-90, 0, 0), Shift=(0, .30, -.84), Jaw=(0, 0, 0), Under=(1.5, 1, 0), LeftStep=(.1, 0, 4), RightStep=(.1, 0, 8), **OPEN)),
        (.86, each(((120, 0, 30), (40, 0, 0), (20, 0, 0)), ((130, 0, 28), (36, 0, 0), (20, 0, 0)), Hips=(-140, 0, 0), Waist=(10, 0, 0), Head=(-60, 0, 0), Shift=(0, .30, -.84), Jaw=(0, 0, 0), Under=(2.35, 1, 0), LeftStep=(.1, 0, 4), RightStep=(.1, 0, 8), **OPEN)),
        (.92, BELOW), (1.5, BELOW),
    ]},
    # and out again: curled up under the crust, one paw through it at .07, his head at .10, higher than he stands at .29; down on his feet at .44, and the weight
    # goes on into his knees and his back. Then he shakes the snow off, from the head down. From 1.0 s on he can grab
    "Burst": {"long": 1.55, "blendIn": .001, "blendOut": .5, "hit": .10, "keys": [
        (0, each(((118, 0, 14), (112, 0, 0), (0, 0, 0)), ((146, 0, 8), (96, 0, 0), (0, 0, 0)), Hips=(-34, -10, 0), Waist=(-24, -14, 0), Head=(-10, 0, 0), Shift=(0, 0, .04), Jaw=(0, 0, 0), Under=(2.15, 1, 0), **OPEN)),
        (.10, each(((132, 0, 18), (72, 0, 0), (-10, 0, 0)), ((178, 0, 4), (8, 0, 0), (0, 0, 0)), Hips=(-10, 10, 0), Waist=(4, 16, 4), Head=(20, 4, 0), Shift=(0, 0, .02), Jaw=(.5, 0, 0), Under=(1.72, 1, 0), **OPEN)),
        (.17, each(((172, 0, 12), (18, 0, 0), (-4, 0, 0)), ((172, 0, 18), (12, 0, 0), (0, 0, 0)), Hips=(2, 4, 0), Waist=(14, 6, 2), Head=(18, 0, 0), Shift=(0, 0, 0), Jaw=(.9, 0, 0), Under=(.62, 1, 0), **OPEN)),
        (.29, each(((152, 0, 36), (22, 0, 0), (-14, 0, 0)), ((134, 0, 50), (32, 0, 0), (-10, 0, 0)), Hips=(6, -4, 0), Waist=(16, -8, 0), Head=(12, -4, 0), Shift=(0, .32, 0), Knees=(.6, 0, 0), Jaw=(1, 0, 0), Under=(0, .85, 0), LeftStep=(.35, .5, 14), RightStep=(.35, -.4, 16), **OPEN)),
        (.44, each(((104, 0, 40), (24, 0, 0), (-4, 0, 0)), ((84, 0, 52), (26, 0, 0), (0, 0, 0)), Hips=(-12, -4, 0), Waist=(-6, -6, 0), Head=(12, 0, 0), Shift=(0, -.07, 0), Knees=(.7, 0, 0), Jaw=(1, 0, 0), Under=(0, 0, 0), LeftStep=(.35, .5, 14), RightStep=(.35, -.4, 16), **OPEN), "snap"),
        (.54, each(((62, 0, 32), (14, 0, 0), (16, 0, 0)), ((50, 0, 42), (16, 0, 0), (18, 0, 0)), Hips=(-26, 0, 0), Waist=(-34, 0, 0), Head=(20, 0, 0), Shift=(0, -.24, .04), Knees=(.8, 0, 0), Jaw=(.9, 0, 0), Under=(0, 0, 0), LeftStep=(.35, .5, 14), RightStep=(.35, -.4, 16), **OPEN)),
    ] + shaken(.64, 1.06, 14, 4.1, lambda k: min(1, k / .16) * (1 - .8 * k),
               each(((48, 0, 30), (30, 0, 0), (-4, 0, 0)), ((44, 0, 34), (32, 0, 0), (-4, 0, 0)), Hips=(-20, 0, 0), Waist=(-26, 0, 0), Head=(6, 0, 0), Shift=(0, -.18, .03), Knees=(.75, 0, 0), Jaw=(.6, 0, 0), Under=(0, 0, 0), LeftStep=(.35, .5, 14), RightStep=(.35, -.4, 16), **OPEN),
               each(((38, 0, 14), (34, 0, 0), (-10, 0, 0)), ((36, 0, 14), (34, 0, 0), (-10, 0, 0)), Hips=(-9, 0, 0), Waist=(-14, 0, 0), Head=(8, 0, 0), Shift=(0, -.05, .01), Knees=(.5, 0, 0), Jaw=(.4, 0, 0), Under=(0, 0, 0), LeftStep=(.25, .3, 9), RightStep=(.25, -.25, 10), **WAIT)) + [
        (1.55, {}),
    ]},
    "Bellow": OLD.SPEC["Acts"]["Bellow"],
    # stands up as tall as he goes and smells the wind: left, right, and there you are
    "Sniff": {"long": 2.6, "blendIn": .3, "blendOut": .5, "keys": [
        (0, {}),
        # breathes out and goes down, a foot forward, before the nose goes up: weight on the left, the right paw stays off the ground
        (.26, each(((20, 0, 5), (30, 0, 0), (-16, 0, 0)), ((24, 0, 6), (34, 0, 0), (-18, 0, 0)), Hips=(-4, 3, 1), Waist=(-7, 4, 0), Head=(-9, 6, 0), Shift=(-.012, -.022, .01), LeftStep=(.02, .13, 6), Jaw=(.12, 0, 0), **WAIT)),
        (.52, each(((13, 0, 7), (24, 0, 0), (-12, 0, 0)), ((26, 0, 10), (50, 0, 0), (-34, 0, 0)), Hips=(3, 8, 2), Waist=(8, 12, 2), Head=(19, 24, 2), Shift=(-.030, .012, .03), LeftStep=(.02, .13, 6), Jaw=(.03, 0, 0), **WAIT)),
        # three short pulls: chest up, chin after it, and a little back each time
        (.63, each(((15, 0, 8), (26, 0, 0), (-13, 0, 0)), ((28, 0, 11), (54, 0, 0), (-37, 0, 0)), Hips=(3, 9, 2), Waist=(11, 13, 2), Head=(27, 27, 4), Shift=(-.031, .019, .03), LeftStep=(.02, .13, 6), Jaw=(0, 0, 0), **WAIT)),
        (.75, each(((13, 0, 7), (24, 0, 0), (-12, 0, 0)), ((26, 0, 10), (51, 0, 0), (-35, 0, 0)), Hips=(3, 8, 2), Waist=(8, 10, 2), Head=(21, 21, 2), Shift=(-.030, .012, .03), LeftStep=(.02, .13, 6), Jaw=(.03, 0, 0), **WAIT)),
        (.87, each(((15, 0, 8), (26, 0, 0), (-13, 0, 0)), ((28, 0, 11), (54, 0, 0), (-37, 0, 0)), Hips=(3, 6, 1), Waist=(12, 6, 1), Head=(29, 14, 2), Shift=(-.026, .020, .03), LeftStep=(.02, .13, 6), Jaw=(0, 0, 0), **WAIT)),
        # over to the other side: the hips first, then the chest, the head last and furthest
        (1.12, each(((19, 0, 7), (32, 0, 0), (-18, 0, 0)), ((23, 0, 9), (42, 0, 0), (-28, 0, 0)), Hips=(2, -4, -1), Waist=(7, -7, -1), Head=(17, -14, -2), Shift=(.006, .004, .04), LeftStep=(.02, .13, 6), Jaw=(.05, 0, 0), **WAIT)),
        (1.30, each(((23, 0, 8), (38, 0, 0), (-22, 0, 0)), ((19, 0, 8), (33, 0, 0), (-20, 0, 0)), Hips=(3, -7, -2), Waist=(11, -13, -2), Head=(27, -27, -5), Shift=(.022, .016, .04), LeftStep=(.02, .13, 6), Jaw=(0, 0, 0), **WAIT)),
        (1.42, each(((22, 0, 7), (36, 0, 0), (-21, 0, 0)), ((18, 0, 7), (31, 0, 0), (-19, 0, 0)), Hips=(3, -7, -2), Waist=(8, -13, -2), Head=(20, -26, -4), Shift=(.022, .010, .04), LeftStep=(.02, .13, 6), Jaw=(.03, 0, 0), **WAIT)),
        # there: the head comes down first and stands still, the shoulders come up behind it
        (1.66, each(((26, 0, 10), (36, 0, 0), (-16, 0, 0)), ((24, 0, 11), (36, 0, 0), (-16, 0, 0)), Hips=(-4, -5, 0), Waist=(-7, -8, 0), Head=(-5, -9, -5), Shift=(.010, -.012, .05), LeftStep=(.02, .13, 6), Jaw=(.10, 0, 0), LeftHand=(.10, .7, 0), RightHand=(.10, .7, 0))),
        (2.02, each(((29, 0, 13), (38, 0, 0), (-14, 0, 0)), ((33, 0, 14), (45, 0, 0), (-18, 0, 0)), Hips=(-5, -4, 0), Waist=(-10, -6, 0), Head=(-2, -7, -6), Shift=(.008, -.018, .05), LeftStep=(.02, .13, 6), Jaw=(.42, 0, 0), LeftHand=(.14, .8, 0), RightHand=(.14, .8, 0))),
        (2.6, {}),
    ]},
    # wades out of deep snow: shakes himself like a wet dog
    "Shake": {"long": 1.7, "blendIn": .12, "blendOut": .4, "keys": [(0, {})]
        + shaken(.16, 1.24, 22, 4.1, lambda k: min(1, k / .22) * min(1, (1 - k) / .45) ** .8, DUG, DUG)
        + [(1.7, {})]},
}

# ---- the kill: a bear's hug. Both arms round you, off your feet and into the ice on his chest; he squeezes twice; then he lets you fall in the snow and stands over you.
HUG = dict(LeftHand=(.55, .3, 0), RightHand=(.55, .3, 0))
hug = lambda sh, el, **o: dict(pair((sh * .42, 66, 22), (el * .86, 0, 0), (20, 0, 0)), **HUG, **o)                         # y 66 lays his forearms across, not up
SPEC["Kill"] = [
    # Why the first ones looked bad (Brady, 27 Dec 2026: "yeti looks kinda bad"), held against the Wendigo's frame by frame: he stood on one spot for three seconds, and nothing carried weight.
    # Now every part moves all of him, his feet too, as lifting 70 kilos does: a step in and down to take them round the middle; the legs drive up, and he staggers back under the load;
    # a crunch; he shakes them as a bear shakes what it holds, from one foot to the other, their legs flying after; then he arches right back with them on his chest and roars at the sky.
    # In the end he only opens his arms. While he holds them the game itself keeps his paws on their back (Motion, arm.k): the arms written here are seen before and after that.
    (0, dict(pair((86, 0, 40), (12, 0, 0)), Hips=(-12, 0, 0), Waist=(-18, 0, 0), Head=(16, 0, 0), Jaw=(.8, 0, 0), **OPEN)),
    (.22, hug(66, 58, Hips=(-24, 5, 1), Waist=(-28, 6, 1), Head=(16, 20, 10), Shift=(.03, -.165, -.05), Knees=(.65, 0, 0), Jaw=(.7, 0, 0), LeftStep=(.1, 1, 4), RightStep=(.1, -.5, 4)), "snap"),
    (.48, hug(74, 74, Hips=(-9, 1, 0), Waist=(-9, 2, 0), Head=(20, 14, 9), Shift=(.02, -.085, 0), Knees=(.55, 0, 0), Jaw=(.35, 0, 0), LeftStep=(.1, 1, 4), RightStep=(.1, -.5, 4))),
    (.70, hug(46, 80, Hips=(9, -4, 0), Waist=(15, -5, 0), Head=(16, 4, -4), Shift=(0, -.005, .05), Knees=(.35, 0, 0), Jaw=(.15, 0, 0), LeftStep=(.1, .4, 4), RightStep=(.1, -.6, 5))),
    (.90, hug(50, 78, Hips=(5, 2, 1), Waist=(8, 4, 2), Head=(8, 4, 7), Shift=(.01, -.045, .03), Knees=(.45, 0, 0), Jaw=(.1, 0, 0), LeftStep=(.1, .2, 5), RightStep=(.1, -.6, 5))),
    (1.04, hug(74, 94, Hips=(-1, 4, 0), Waist=(-7, 6, 0), Head=(20, 0, 9), Shift=(0, -.08, .01), Knees=(.55, 0, 0), Jaw=(.7, 0, 0), LeftStep=(.1, .2, 5), RightStep=(.1, -.6, 5)), "snap"),
    (1.20, hug(56, 90, Hips=(3, 15, 5), Waist=(6, 24, 5), Head=(16, 20, 10), Shift=(-.055, -.05, .01), Knees=(.5, 0, 0), Jaw=(.55, 0, 0), LeftStep=(.2, -.3, 8), RightStep=(.15, .3, 0))),
    (1.36, hug(56, 90, Hips=(3, -16, -5), Waist=(6, -26, -6), Head=(16, -22, -10), Shift=(.06, -.05, .01), Knees=(.5, 0, 0), Jaw=(.7, 0, 0), LeftStep=(.15, .5, 0), RightStep=(.2, -.5, 10))),
    (1.50, hug(36, 98, Hips=(13, -2, 0), Waist=(22, -3, 0), Head=(44, 0, 0), Shift=(0, .01, .075), Knees=(.3, 0, 0), Jaw=(1, 0, 0), LeftStep=(.15, .4, 4), RightStep=(.2, -.8, 10)), "snap"),
    (1.66, hug(38, 98, Hips=(12, 3, 1), Waist=(24, 4, 2), Head=(48, 7, 6), Shift=(.01, 0, .075), Knees=(.35, 0, 0), Jaw=(.9, 0, 0), LeftStep=(.15, .4, 4), RightStep=(.2, -.8, 10))),
    (1.84, hug(40, 96, Hips=(10, -2, 0), Waist=(18, -3, -1), Head=(36, -6, -4), Shift=(0, -.015, .06), Knees=(.35, 0, 0), Jaw=(1, 0, 0), LeftStep=(.15, .4, 4), RightStep=(.2, -.8, 10))),
    (2.08, hug(70, 88, Hips=(-3, 2, 0), Waist=(-6, 3, 0), Head=(6, 0, 6), Shift=(0, -.055, .01), Knees=(.45, 0, 0), Jaw=(.4, 0, 0), LeftStep=(.15, .4, 4), RightStep=(.15, -.6, 8))),
    (2.25, dict(each(((58, 30, 30), (62, 0, 0), (6, 0, 0)), ((50, 30, 30), (70, 0, 0), (8, 0, 0))), Hips=(-6, 1, 0), Waist=(-11, 2, 0), Head=(-14, 0, 5), Shift=(0, -.07, 0), Knees=(.5, 0, 0), Jaw=(.35, 0, 0), LeftStep=(.15, .4, 4), RightStep=(.15, -.6, 8), **OPEN)),
    (2.40, dict(each(((52, 0, 50), (26, 0, 0), (-6, 0, 0)), ((44, 0, 44), (34, 0, 0), (-4, 0, 0))), Hips=(1, 0, 0), Waist=(-1, -2, 0), Head=(-14, 0, 3), Shift=(0, -.015, .03), Knees=(.35, 0, 0), Jaw=(.45, 0, 0), LeftStep=(.15, .2, 6), RightStep=(.15, -.7, 8), **OPEN)),
    (2.66, dict(each(((20, 0, 24), (26, 0, 0), (-10, 0, 0)), ((22, 0, 28), (22, 0, 0), (-8, 0, 0))), Hips=(-8, 2, 1), Waist=(-15, 4, 2), Head=(-26, 0, -4), Shift=(0, -.05, .01), Knees=(.45, 0, 0), Jaw=(.3, 0, 0), LeftStep=(.15, .2, 6), RightStep=(.15, -.7, 8), **OPEN)),
    (3.00, dict(each(((24, 0, 10), (32, 0, 0), (-14, 0, 0)), ((14, 0, 14), (26, 0, 0), (-10, 0, 0))), Hips=(-9, 4, 2), Waist=(-18, 7, 3), Head=(-30, 0, 7), Shift=(.01, -.055, 0), Knees=(.45, 0, 0), Jaw=(.25, 0, 0), LeftStep=(.15, .2, 6), RightStep=(.15, -.7, 8), **WAIT)),
]
# where his paws lie on their back, one over the other; seen from their middle, in their own studs
L, R = (.50, -.30, .92), (-.45, .42, .92)
# Their places are worked out, not guessed: chest against his fur (nothing of them inside him), as high up on him as each moment says, leaning as he throws them about
SPEC["Victim"] = {"near": 3.4, "limp": 1.50, "long": 3.0, "ends": "still", "fight": (62, 34, 46), "loose": (12, 58, 16), "keys": [
    (.22, (0, -2, -3.45), (0, .31, .95), (0, .95, -.31), L, R, "snap"),
    (.48, (.03, -.8, -2.35), (0, .45, .89), (0, .89, -.45), L, R),
    (.70, (.18, .34, -1.35), (-.16, .34, .93), (.06, .94, -.34), L, R),
    (.90, (-.06, .15, -1.51), (.08, .41, .91), (-.09, .91, -.4), L, R),
    (1.04, (-.35, .06, -1.82), (.14, .56, .82), (-.1, .83, -.55), L, R, "snap"),
    (1.20, (-1.04, .14, -1.6), (.5, .39, .77), (-.44, .88, -.16), L, R),
    (1.36, (1.11, .14, -1.59), (-.53, .39, .75), (.47, .87, -.12), L, R),
    (1.50, (.11, .7, -1.26), (-.1, .34, .93), (.04, .94, -.34), L, R, "snap"),
    (1.66, (-.14, .62, -1.29), (.14, .37, .92), (-.06, .93, -.37), L, R),
    (1.84, (.12, .46, -1.37), (-.11, .41, .91), (-.01, .91, -.41), L, R),
    (2.08, (-.05, -.5, -2.25), (0, .52, .86), (0, .86, -.52), L, R),
    # he opens his arms: from here on nothing holds them. They fall as things fall in the game, land on their feet, and the legs give way: over backwards, flat in the snow in front of him
    (2.25, (-.05, -.75, -2.55), (.05, .50, .86), (-.09, .86, -.50)),
    (2.32, (-.05, -1.12, -2.65), (.05, .45, .89), (-.09, .89, -.45), "snap"),
    (2.41, (-.05, -2.22, -2.85), (.05, .42, .90), (-.09, .90, -.42), "snap"),
    (2.52, (-.05, -2.45, -3.45), (.05, .62, .78), (-.09, .78, -.62)),
    (2.66, (-.05, -4.06, -4.65), (.07, 1, .06), (-.10, .06, -1), "snap"),
    (2.74, (-.05, -3.98, -4.75), (.07, .99, .10), (-.10, .10, -.99)),
    (2.84, (-.05, -4.12, -4.80), (.07, 1, .03), (-.10, .03, -1)),
    (3.0, (-.05, -4.12, -4.80), (.07, 1, .03), (-.10, .03, -1)),
]}
