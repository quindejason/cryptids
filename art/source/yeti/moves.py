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

# ---- the kill: a bear's hug. Both arms round you, off your feet and up to his face; he smells you; he squeezes twice, the second time roaring into your eyes; then he lets you fall in the snow and stands over you.
# The one who is caught sees it through their own eyes, and that is what it is made for (28 Dec 2026, "his finisher looks bad": held against his belly they had looked up at his chin for two seconds).
# So their eyes come first: at every key they are a little under his, 1.4 to 2.2 studs away (1.7 to 2.7 in the game, he is drawn 1.22 times as big), his face straight in the picture and nothing of him in between.
# They hang in his arms like a V, their hips on his chest, their back leaning away from him; his head is turned a little further up than straight at them (16 to 33 degrees), or the brow would hide the eyes.
# His arms are worked out from their back: the paws lie flat on it, one over the other, under their arms, and follow the place at every key. That is why Victim has no spots for the hands: with spots the game would
# hold the wrists straight (Motion, arm.k), and the paws would stand off their back. Lifting: .30 to .62, slowed down in Shared/Moves (PACE), because their camera follows the head a moment late and would drop into his paws.
FLAT, TIGHT = ({"LeftHand": h, "RightHand": h} for h in ((.10, .35, 0), (.12, .10, 0)))
SPEC["Kill"] = [
    # weight: he sits back and down to take them, the legs lift, and once they are up he leans back against the load with bent knees
    (0, each(((74, 0, 58), (34, 0, 0), (-6, 0, 0)), ((74, 0, 58), (34, 0, 0), (-6, 0, 0)), Hips=(-10, 0, 0), Waist=(-10, 0, 0), Head=(-14, 0, 0), Shift=(0, -.09, .04), Knees=(.55, 0, 0), Jaw=(.7, 0, 0), LeftStep=(.1, .9, 4), RightStep=(.1, -.5, 6), **OPEN)),
    (.12, each(((74, 0, 52), (24, 0, 0), (0, 0, 0)), ((74, 0, 52), (24, 0, 0), (0, 0, 0)), Hips=(-19, 1, 0), Waist=(-16, 1, 0), Head=(-14, 0, 2), Shift=(0, -.16, .08), Knees=(.65, 0, 0), Jaw=(.95, 0, 0), LeftStep=(.1, .9, 4), RightStep=(.1, -.5, 6), **OPEN)),
    # arms shut round them, low, his hips far back
    (.22, each(((100.8, 40.2, -27), (-19.8, -6.1, 6.7), (58, -27.6, -28.7)), ((99.4, 42.1, -21.3), (-6.1, -1.6, 2.3), (44.4, -27, -27.2)), Hips=(-25, 0, 0), Waist=(-22, 0, 0), Head=(-2, 0, 4), Shift=(0, -.2, .09), Knees=(.65, 0, 0), Jaw=(.85, 0, 0), LeftStep=(.1, .9, 4), RightStep=(.1, -.5, 6), **FLAT), "snap"),
    (.30, each(((87, 41.6, -13.7), (6.2, 1.4, -2.5), (41.1, -28.7, -22.8)), ((88.5, 42.4, -10.2), (15.9, 2.9, -6.5), (29, -30.2, -22.8)), Hips=(-25, 0, 0), Waist=(-23, 0, 0), Head=(-3, 0, 5), Shift=(0, -.215, .085), Knees=(.65, 0, 0), Jaw=(.55, 0, 0), LeftStep=(.1, .9, 4), RightStep=(.1, -.5, 6), **FLAT)),
    # the legs drive up
    (.38, each(((70.6, 41.6, -9.8), (13.9, 2.6, -5.6), (34.8, -32.4, -20.7)), ((73.8, 42.3, -7.1), (21.2, 3.5, -8.7), (24.1, -35.2, -21.4)), Hips=(-19, 0, 0), Waist=(-18, 0, 0), Head=(-25.9, 0, 4), Shift=(0, -.18, .055), Knees=(.62, 0, 0), Jaw=(.4, 0, 0), LeftStep=(.1, .9, 4), RightStep=(.1, -.5, 6), **FLAT)),
    (.46, each(((44.7, 39.6, -3.7), (23.8, 3.6, -9.9), (26.7, -35.2, -22.7)), ((55.4, 43.2, -9.2), (22.9, 3.6, -9.5), (18.6, -38.1, -26)), Hips=(-8, -1, 0), Waist=(-7, -1, 0), Head=(-24.7, 0, 2), Shift=(0, -.12, .01), Knees=(.55, 0, 0), Jaw=(.25, 0, 0), LeftStep=(.1, .9, 4), RightStep=(.1, -.5, 6), **FLAT)),
    (.54, each(((26.6, 37.8, 1.1), (38.3, 3.8, -16.2), (8.9, -43.2, -24.2)), ((38.2, 42.4, -3.7), (34.6, 3.9, -14.6), (.4, -46.6, -30.5)), Hips=(3, -1, 0), Waist=(6, -1, 0), Head=(-12.1, 0, 0), Shift=(0, -.065, -.03), Knees=(.45, 0, 0), Jaw=(.15, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **FLAT)),
    # a little too far: the load pulls him, he leans back against it
    (.62, each(((20.2, 36, 3.6), (40.2, 3.7, -17), (-4.9, -50.4, -29.4)), ((39.5, 44.9, -7.9), (27.8, 3.8, -11.6), (-14.4, -52.3, -42.7)), Hips=(10, -2, 0), Waist=(17, -2, 0), Head=(-3.2, 0, -2), Shift=(0, -.03, -.05), Knees=(.4, 0, 0), Jaw=(.08, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **FLAT)),
    # smells them: one cheek, the other
    (.70, each(((25.7, 34.5, 11), (55.2, 1.9, -23.4), (-6.2, -51.3, -22.7)), ((46.3, 43.7, -3.4), (45, 3.3, -19.1), (-15.5, -54.8, -30)), Hips=(7, -1, 0), Waist=(8, -2, 0), Head=(0, 6, -8), Shift=(0, -.05, -.04), Knees=(.45, 0, 0), Jaw=(.02, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **FLAT)),
    (.77, each(((32.5, 39.1, 3.4), (46.9, 3.1, -19.9), (-7.4, -52.1, -26.5)), ((41.5, 41.5, 2.7), (43.7, 3.4, -18.6), (-18.1, -55.6, -35.7)), Hips=(7, 0, 0), Waist=(11, 0, 0), Head=(5.2, 2, -2), Shift=(0, -.045, -.04), Knees=(.45, 0, 0), Jaw=(.08, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **FLAT)),
    (.85, each(((41.2, 42.9, -5.6), (45.8, 3.2, -19.5), (-4, -50, -20.7)), ((33.6, 35.4, 14.3), (54.7, 2, -23.2), (-17.2, -55.5, -31.7)), Hips=(6, 1, 0), Waist=(7, 3, 0), Head=(-.3, -6, 7), Shift=(0, -.05, -.04), Knees=(.45, 0, 0), Jaw=(.02, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **FLAT)),
    # and looks at them. Nothing moves
    (.93, each(((36.4, 39.9, .3), (36.9, 3.8, -15.6), (-5.5, -50.9, -32)), ((46, 42.4, -2.1), (32.9, 3.9, -13.8), (-15, -53.4, -39.9)), Hips=(7, 0, 0), Waist=(11, 0, 0), Head=(1.3, 0, 6), Shift=(0, -.05, -.04), Knees=(.45, 0, 0), Jaw=(.03, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **FLAT)),
    (1.00, each(((36.4, 39.9, .3), (36.9, 3.8, -15.6), (-5.5, -50.9, -32)), ((46, 42.4, -2.1), (32.9, 3.9, -13.8), (-15, -53.4, -39.9)), Hips=(7, 0, 0), Waist=(11, 0, 0), Head=(1.3, 0, 6), Shift=(0, -.05, -.04), Knees=(.45, 0, 0), Jaw=(.03, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **FLAT)),
    # the first squeeze: his knees give, he bends back under them
    (1.05, each(((10.6, 38.1, 6), (59, 1.2, -25), (-9.7, -49.7, -30.2)), ((18.4, 39.8, 4.7), (54.9, 1.9, -23.3), (-16.5, -52.2, -36.6)), Hips=(13, 0, 0), Waist=(17, 0, 0), Head=(3.8, 0, 5), Shift=(0, -.105, -.075), Knees=(.7, 0, 0), Jaw=(.45, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **TIGHT), "snap"),
    (1.17, each(((14.6, 52.5, 10.2), (51.8, 2.4, -22), (-12.1, -55.6, -41.5)), ((13.4, 25, 0), (56.6, 1.6, -24), (-13.9, -45.4, -30.2)), Hips=(12, 6, 3), Waist=(18, 8, 3), Head=(2.8, 4, 8), Shift=(-.02, -.085, -.07), Knees=(.5, 0, 0), Jaw=(.3, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **TIGHT)),
    # he breathes in, away from them
    (1.38, each(((16.1, 33.2, -3.3), (36.6, 3.8, -15.5), (2.5, -40.3, -35.2)), ((28.4, 48.1, -4.5), (27.1, 3.8, -11.3), (-1.5, -48.4, -46.2)), Hips=(11, -3, -1), Waist=(21, -4, -1), Head=(6.3, -3, -4), Shift=(.01, -.03, -.05), Knees=(.4, 0, 0), Jaw=(.25, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **FLAT)),
    # the roar into their face, and the second squeeze; the head throws it from side to side
    (1.50, each(((10.1, 38.5, 4.3), (57.4, 1.5, -24.3), (-6, -47.2, -27.7)), ((15.9, 39.3, 5.8), (54.7, 2, -23.2), (-12.9, -50.3, -35)), Hips=(13, 0, 0), Waist=(16, 0, 0), Head=(9, 0, 0), Shift=(0, -.115, -.08), Knees=(.75, 0, 0), Jaw=(1, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **TIGHT), "snap"),
    (1.62, each(((11.9, 47.8, 7.2), (52.1, 2.4, -22.1), (-3.2, -54.2, -31.7)), ((15.3, 30.1, 1.6), (53.5, 2.2, -22.7), (-16.3, -44.3, -35.7)), Hips=(12, 4, 2), Waist=(16, 5, 2), Head=(6.8, 5, 8), Shift=(-.01, -.1, -.07), Knees=(.5, 0, 0), Jaw=(1, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **TIGHT)),
    (1.76, each(((8.8, 28.7, -.3), (56.7, 1.6, -24), (-9.9, -41.5, -28.8)), ((18.6, 49.6, 7.3), (47.8, 3, -20.3), (-11.5, -56.5, -41.9)), Hips=(12, -4, -2), Waist=(16, -6, -2), Head=(6.8, -5, -8), Shift=(.015, -.1, -.07), Knees=(.5, 0, 0), Jaw=(1, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **TIGHT)),
    # it is over: he looks, and lets them sink
    (1.90, each(((32.9, 42.4, -5.6), (32.8, 3.9, -13.8), (8.2, -44.6, -36.2)), ((32.9, 38.5, 1.4), (37.4, 3.8, -15.8), (-4.9, -43.1, -39)), Hips=(7, 1, 0), Waist=(10, 2, 0), Head=(4.1, 2, 4), Shift=(0, -.065, -.04), Knees=(.5, 0, 0), Jaw=(.8, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **FLAT)),
    (2.10, each(((72.3, 41.1, -26.2), (-11.1, -3.1, 4), (28.7, -40.3, -40.1)), ((62.9, 40.5, -9.8), (10.1, 2.1, -4), (10.1, -38.7, -35.6)), Hips=(-4, 1, 0), Waist=(-6, 2, 0), Head=(-19.5, 0, 6), Shift=(0, -.08, .01), Knees=(.5, 0, 0), Jaw=(.3, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **FLAT)),
    # his arms open
    (2.22, each(((66, 0, 44), (40, 0, 0), (0, 0, 0)), ((60, 0, 40), (48, 0, 0), (0, 0, 0)), Hips=(-2, 0, 0), Waist=(-3, 0, 0), Head=(-32.3, 0, 5), Shift=(0, -.06, .02), Knees=(.45, 0, 0), Jaw=(.35, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **OPEN)),
    (2.36, each(((50, 0, 48), (30, 0, 0), (-6, 0, 0)), ((44, 0, 42), (36, 0, 0), (-4, 0, 0)), Hips=(1, 0, 0), Waist=(0, -2, 0), Head=(-38.9, 0, 3), Shift=(0, -.02, .03), Knees=(.35, 0, 0), Jaw=(.4, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **OPEN)),
    (2.44, each(((38, 0, 38), (28, 0, 0), (-8, 0, 0)), ((36, 0, 38), (30, 0, 0), (-6, 0, 0)), Hips=(-3, 1, 0), Waist=(-6, 1, 1), Head=(-40.4, 0, 1), Shift=(0, -.03, .02), Knees=(.4, 0, 0), Jaw=(.35, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **OPEN)),
    (2.52, each(((28, 0, 30), (27, 0, 0), (-9, 0, 0)), ((28, 0, 32), (25, 0, 0), (-7, 0, 0)), Hips=(-7, 2, 1), Waist=(-12, 3, 1), Head=(-41.8, 0, -1), Shift=(0, -.045, 0), Knees=(.42, 0, 0), Jaw=(.3, 0, 0), LeftStep=(.12, .75, 5), RightStep=(.16, -.8, 11), **OPEN)),
    # one step to them, beside their legs, and he bends down over them
    (2.60, each(((20, 0, 24), (26, 0, 0), (-10, 0, 0)), ((20, 0, 26), (22, 0, 0), (-8, 0, 0)), Hips=(-11, 2, 1), Waist=(-17, 4, 2), Head=(-45.5, 0, -3), Shift=(0, -.065, -.02), Knees=(.45, 0, 0), Jaw=(.28, 0, 0), LeftStep=(.34, 1.75, 8), RightStep=(.16, -.8, 11), **OPEN)),
    (2.69, each(((18, 0, 18), (28, 0, 0), (-11, 0, 0)), ((18, 0, 21), (24, 0, 0), (-9, 0, 0)), Hips=(-14, 3, 1), Waist=(-20, 5, 2), Head=(-46, 0, 0), Shift=(0, -.085, -.05), Knees=(.5, 0, 0), Jaw=(.28, 0, 0), LeftStep=(.34, 1.75, 8), RightStep=(.16, -.8, 11), **OPEN)),
    (2.80, each(((22, 0, 13), (30, 0, 0), (-12, 0, 0)), ((17, 0, 17), (26, 0, 0), (-10, 0, 0)), Hips=(-17, 4, 2), Waist=(-24, 6, 3), Head=(-45.4, 0, 5), Shift=(.01, -.085, -.07), Knees=(.5, 0, 0), Jaw=(.26, 0, 0), LeftStep=(.34, 1.75, 8), RightStep=(.16, -.8, 11), **WAIT)),
    (3.00, each(((25, 0, 11), (32, 0, 0), (-14, 0, 0)), ((16, 0, 15), (26, 0, 0), (-10, 0, 0)), Hips=(-18, 4, 2), Waist=(-26, 6, 3), Head=(-45.4, 0, 8), Shift=(.01, -.09, -.075), Knees=(.5, 0, 0), Jaw=(.22, 0, 0), LeftStep=(.34, 1.75, 8), RightStep=(.16, -.8, 11), **WAIT)),
]
SPEC["Victim"] = {"near": 4.2, "limp": 1.50, "long": 3.0, "ends": "still", "fight": (72, 44, 44), "loose": (14, 56, 16), "keys": [
    (.22, (0, -2.036, -4.243), (0, .276, .961), (0, .961, -.276), "snap"),
    (.30, (0, -1.907, -4.092), (0, .375, .927), (0, .927, -.375)),
    (.38, (0, -1.155, -3.878), (0, .469, .883), (0, .883, -.469)),
    (.46, (0, .151, -3.441), (0, .5, .866), (0, .866, -.5)),
    (.54, (0, 1.491, -2.821), (0, .5, .866), (0, .866, -.5)),
    (.62, (0, 2.165, -2.358), (0, .469, .883), (0, .883, -.469)),
    (.70, (-.122, 2.229, -2.472), (0, .407, .914), (0, .914, -.407)),
    (.77, (-.009, 2.362, -2.512), (0, .407, .914), (0, .914, -.407)),
    (.85, (.17, 2.199, -2.564), (0, .407, .914), (0, .914, -.407)),
    (.93, (-.031, 2.279, -2.738), (0, .423, .906), (0, .906, -.423)),
    (1.00, (-.031, 2.279, -2.738), (0, .423, .906), (0, .906, -.423)),
    (1.05, (-.02, 2.235, -1.821), (0, .515, .857), (0, .857, -.515), "snap"),
    (1.17, (-.713, 2.247, -1.829), (.002, .529, .848), (-.063, .847, -.528)),
    (1.38, (.347, 2.31, -2.139), (-.014, .469, .883), (.047, .882, -.468)),
    (1.50, (.032, 2.051, -1.857), (0, .515, .857), (0, .857, -.515), "snap"),
    (1.62, (-.451, 2.042, -1.937), (-.005, .557, .83), (-.101, .826, -.555)),
    (1.76, (.562, 2.031, -1.923), (.005, .557, .83), (.101, .826, -.555)),
    (1.90, (-.064, 2.109, -2.657), (-.025, .484, .875), (-.046, .873, -.485)),
    (2.10, (-.074, .442, -3.709), (-.017, .5, .866), (-.03, .865, -.5)),
    # nothing holds them any more: they land on their feet, the legs give way, over backwards, flat in the snow in front of him
    (2.22, (0, -.25, -3.35), (0, .37, .93), (0, .93, -.37), "snap"),
    (2.36, (0, -2.15, -3.6), (0, .4, .92), (0, .92, -.4), "snap"),
    (2.44, (0, -2.45, -3.95), (.02, .58, .81), (-.03, .81, -.58)),
    (2.52, (0, -3.1, -4.42), (.03, .82, .57), (-.05, .57, -.82)),
    (2.60, (0, -4.06, -4.85), (.05, 1, .1), (-.08, .1, -1)),
    (2.69, (0, -3.98, -4.92), (.05, .99, .12), (-.08, .12, -.99)),
    (2.80, (0, -4.12, -4.95), (.05, 1, .03), (-.08, .03, -1)),
    (3.00, (0, -4.12, -4.95), (.05, 1, .03), (-.08, .03, -1)),
]}
