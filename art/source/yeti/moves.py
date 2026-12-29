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

DRAG = {"brace": .20, "grip": .46, "hit": .92, "up": 1.25}                    # Shared/Drag: a paw on the thing, the other one has them, let go in front of him, paws free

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
    # dragging somebody out of a hiding place they stand in (Shared/Drag moves both; the times are the same for everybody). The left paw slams on the frame and stays there in the world until .68, pushing him off while he hauls;
    # the right one goes in and takes them by the shoulder. Hips down and back first, then the arm is pulled straight, then the back comes up; the weight arrives last and he staggers back under it (.92 to 1.02).
    # The right foot stays, the left one steps back: that is the foot Client/Motion lifts first when the server moves him. The angles are solved from where the paws have to be, with the feet and the drag of the game.
    "Pull": {"long": 1.55, "blendIn": .08, "blendOut": .3, "stand": 1, **DRAG, "keys": [
        (0, {}),
        (.05, each(((34, 0, 24), (50, 0, 0), (-10, 0, 0)), ((-4, 0, 16), (56, 0, 0), (-10, 0, 0)), Hips=(-2, 4, 0), Waist=(0, 6, 0), Head=(-10, 0, 0), Shift=(0, -.03, .03), Knees=(.45, 0, 0), Jaw=(.05, 0, 0), LeftStep=(.05, .4, 2), RightStep=(.05, -.1, 6), LeftHand=(.05, .5, 0), RightHand=(.25, .3, 0))),
        (.09, each(((56, 0, 26), (70, 0, 0), (6, 5, 10)), ((-2, 0, 23), (66.5, 0, 0), (-3, 1.1, 6.9)), Hips=(-2.6, 4.1, -.1), Waist=(-.4, 5.9, 0), Head=(-10.6, -.1, .2), Shift=(0, -.034, .031), Knees=(.451, 0, 0), Jaw=(.051, 0, 0), LeftStep=(.054, .435, 2.127), RightStep=(.053, -.119, 6.292), LeftHand=(.042, .562, 0), RightHand=(.235, .336, 0))),
        (.14, each(((36, 22, 29), (77, 0, 0), (2, 20, 42)), ((-.4, -.1, 31.5), (84.6, 0, 0), (4, 3.5, 20.3)), Hips=(-7.2, 5.3, -.6), Waist=(-4, 5.5, 0), Head=(-15.8, -.9, 1.7), Shift=(0, -.073, .038), Knees=(.462, 0, 0), Jaw=(.066, 0, 0), LeftStep=(.089, .707, 3.115), RightStep=(.082, -.28, 8.7), LeftHand=(.013, .796, 0), RightHand=(.162, .511, 0))),
        (.2, each(((7, 51.3, 30), (86.3, 0, 0), (-8.5, 41.3, 84.5)), ((-8, -1, 33), (96, 0, 0), (4, 6, 32)), Hips=(-13, 7, -1), Waist=(-9.4, 5, 0), Head=(-24.1, -1.9, 4.2), Shift=(0, -.13, .045), Knees=(.487, 0, 0), Jaw=(.097, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.117, -.481, 11.708), LeftHand=(.041, .874, 0), RightHand=(.054, .77, 0))),
        (.22, each(((7.6, 52, 31.3), (91.4, 0, 0), (-13.3, 40.9, 85.4)), ((-7.9, -1, 33), (96, 0, 0), (4, 6, 32)), Hips=(-14, 7.4, -1), Waist=(-10.6, 5.1, 0), Head=(-26, -2, 5), Shift=(0, -.146, .045), Knees=(.498, 0, 0), Jaw=(.109, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.117, .826, 0), RightHand=(.026, .838, 0))),
        (.25, each(((10.8, 54.6, 31.2), (95.7, 0, 0), (-18.1, 40.2, 86.1)), ((-7.7, -1, 32.9), (95.7, 0, 0), (4, 6, 31.8)), Hips=(-15, 8, -1), Waist=(-12.4, 6.7, 0), Head=(-28.4, -1.6, 6.2), Shift=(0, -.165, .045), Knees=(.514, 0, 0), Jaw=(.128, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.161, .8, 0), RightHand=(.002, .896, 0))),
        (.29, each(((15.9, 57.5, 28.1), (96, 0, 0), (-18.1, 39.7, 85.1)), ((-20.3, -3.4, 35), (112.5, 0, 0), (3, 8.3, 45.9)), Hips=(-15.8, 8.8, -1.4), Waist=(-13.2, 9.2, -.2), Head=(-31.7, -.2, 8), Shift=(.002, -.175, .045), Knees=(.537, 0, 0), Jaw=(.153, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.166, .8, 0), RightHand=(.001, .899, 0))),
        (.32, each(((19.9, 58, 24.3), (94.8, 0, 0), (-14.9, 39.7, 83.3)), ((-18, .1, 37.8), (114.8, 0, 0), (-5.9, 8.9, 47.5)), Hips=(-16.3, 9.4, -1.9), Waist=(-13.4, 11.2, -1), Head=(-33.9, 1.3, 9.4), Shift=(.004, -.18, .045), Knees=(.555, 0, 0), Jaw=(.17, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.168, .8, 0), RightHand=(.003, .894, 0))),
        (.35, each(((23.8, 58, 20.1), (93.2, 0, 0), (-10.9, 39.9, 81.2)), ((-13, 9.8, 42.5), (113.2, 0, 0), (-18.9, 6.9, 50.3)), Hips=(-16.7, 10, -2.5), Waist=(-13.6, 13.4, -2.2), Head=(-35.9, 2.9, 10.6), Shift=(.008, -.184, .045), Knees=(.571, 0, 0), Jaw=(.184, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.17, .8, 0), RightHand=(.006, .884, 0))),
        (.39, each(((29.1, 58.1, 14.7), (91.3, 0, 0), (-6.4, 39.8, 78.7)), ((-3.1, 27.4, 40.7), (100.1, 0, 0), (-34.1, -.8, 50.8)), Hips=(-17, 10.8, -3), Waist=(-13.8, 15.8, -3.6), Head=(-37.6, 4.9, 11.7), Shift=(.011, -.189, .045), Knees=(.589, 0, 0), Jaw=(.197, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.172, .8, 0), RightHand=(.014, .864, 0))),
        (.42, each(((32.4, 58.9, 12), (90.7, 0, 0), (-5.7, 39.5, 77.8)), ((3.4, 32.1, 36.7), (91.4, 0, 0), (-37, -3.7, 48.2)), Hips=(-17, 11.5, -3), Waist=(-14, 17, -4), Head=(-38, 6, 12), Shift=(.012, -.195, .045), Knees=(.6, 0, 0), Jaw=(.2, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.173, .8, 0), RightHand=(.084, .773, 0))),
        (.46, each(((37.5, 59.6, 8.8), (91, 0, 0), (-6.8, 38.7, 77.1)), ((3.1, 30.4, 38.6), (94.9, 0, 0), (-39.4, -4.7, 47.8)), Hips=(-17, 12, -3), Waist=(-14.8, 17.9, -4), Head=(-37.7, 7.3, 12), Shift=(.011, -.207, .052), Knees=(.613, 0, 0), Jaw=(.18, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.174, .8, 0), RightHand=(.62, .15, 0))),
        (.5, each(((40.8, 57.8, 7.4), (87.4, 0, 0), (-6.6, 36.8, 74.7)), ((3.7, 33.2, 37.9), (95, 0, 0), (-41.6, -6.2, 46.1)), Hips=(-14.6, 10.2, -2.4), Waist=(-14.8, 17.4, -3.9), Head=(-37, 8, 12), Shift=(.006, -.223, .073), Knees=(.626, 0, 0), Jaw=(.139, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.175, .8, 0), RightHand=(.629, .139, 0))),
        (.54, each(((40, 54.3, 10), (81.6, 0, 0), (-5.7, 34.7, 72)), ((9.2, 38.6, 32.9), (84.7, 0, 0), (-36.9, -6.5, 41.2)), Hips=(-11.5, 7.5, -1.5), Waist=(-13.7, 14.6, -3.3), Head=(-35.1, 7.7, 11.3), Shift=(0, -.239, .098), Knees=(.638, 0, 0), Jaw=(.106, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.176, .8, 0), RightHand=(.637, .129, 0))),
        (.58, each(((33.3, 50.1, 16.2), (76.9, 0, 0), (-3.9, 33.9, 70.6)), ((15.7, 44.9, 23.4), (71.3, 0, 0), (-29.1, -5.3, 38.4)), Hips=(-8, 3.6, -.1), Waist=(-12, 11.1, -2.6), Head=(-31.7, 6.9, 9.7), Shift=(0, -.24, .098), Knees=(.647, 0, 0), Jaw=(.124, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.178, .8, 0), RightHand=(.643, .122, 0))),
        (.62, each(((24.4, 42.4, 24.3), (71.3, 0, 0), (.3, 33, 67.7)), ((31.2, 51.5, 4.4), (50.5, 0, 0), (-17.9, -3.7, 35.1)), Hips=(-5, 0, 1), Waist=(-8.9, 6.2, -1.4), Head=(-28, 6, 8), Shift=(0, -.24, .092), Knees=(.65, 0, 0), Jaw=(.281, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.18, .8, 0), RightHand=(.648, .115, 0))),
        (.66, each(((20.3, 34.7, 29.7), (64.3, 0, 0), (6.2, 31.9, 64.1)), ((49.9, 52, -17.5), (30.6, 0, 0), (-7.5, -1.2, 32.6)), Hips=(-2.7, -2.9, 1.5), Waist=(-5.6, 1.1, -.2), Head=(-23.6, 4.6, 6.4), Shift=(0, -.24, .08), Knees=(.644, 0, 0), Jaw=(.508, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.183, .77, 0), RightHand=(.652, .11, 0))),
        (.7, each(((12.4, 25.1, 36.5), (66.1, 0, 0), (7, 28.3, 61.2)), ((64.5, 44.5, -36.2), (9.4, 0, 0), (3.3, 4.3, 30.3)), Hips=(-.8, -5.4, 1.9), Waist=(-3.2, -3.2, .6), Head=(-18.3, 2.5, 4.7), Shift=(0, -.238, .06), Knees=(.629, 0, 0), Jaw=(.712, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.188, .696, 0), RightHand=(.655, .106, 0))),
        (.74, each(((2, 9.8, 43.1), (79, 0, 0), (-5.3, 13.2, 53.3)), ((72.8, 35.4, -48.7), (-11.1, -3.1, 4), (15.1, 10.3, 26)), Hips=(0, -7, 2), Waist=(-1, -7.2, 1.4), Head=(-13.9, .8, 3.1), Shift=(0, -.235, .045), Knees=(.606, 0, 0), Jaw=(.8, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.192, .6, 0), RightHand=(.657, .104, 0))),
        (.78, each(((-2.9, -5.3, 45.9), (91, 0, 0), (-25.5, 9.4, 39.7)), ((76.9, 33.1, -54.2), (-18, -5.4, 6.2), (20.6, 10.8, 23.6)), Hips=(-.8, -7.8, 2), Waist=(0, -10, 2), Head=(-12, 0, 2), Shift=(0, -.226, .038), Knees=(.579, 0, 0), Jaw=(.788, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.196, .504, 0), RightHand=(.659, .102, 0))),
        (.82, each(((-3.8, -15.7, 46), (101.7, 0, 0), (-34.9, 11.5, 28.7)), ((71.3, 37.3, -47.9), (.2, 0, 0), (10.6, 9.8, 28.7)), Hips=(-2.5, -8.4, 2), Waist=(-1.4, -11.7, 2.4), Head=(-14.4, .8, 1.2), Shift=(0, -.212, .033), Knees=(.549, 0, 0), Jaw=(.755, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.199, .43, 0), RightHand=(.659, .101, 0))),
        (.87, each(((-4.5, -27.2, 41.1), (111, 0, 0), (-40.9, 13.1, 17.6)), ((73.3, 50.1, -46.2), (20.7, 0, 0), (1.9, 1.9, 31.5)), Hips=(-4.5, -8.9, 2), Waist=(-5, -13.3, 2.8), Head=(-20.5, 2.8, .3), Shift=(0, -.195, .025), Knees=(.512, 0, 0), Jaw=(.697, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.2, .4, 0), RightHand=(.66, .1, 0))),
        (.92, each(((-17.7, -28.4, 31.6), (110.4, 0, 0), (-40.2, 9.7, 18)), ((72, 50.1, -43.9), (19.4, 0, 0), (4, 2.6, 31.4)), Hips=(-4.1, -9, 2), Waist=(-7, -14, 3), Head=(-24, 4, 0), Shift=(0, -.175, .02), Knees=(.48, 0, 0), Jaw=(.634, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.195, .404, 0), RightHand=(.583, .185, 0))),
        (.97, each(((-34.3, -8.4, 31.9), (90, 0, 0), (-31.3, -4.6, 28.3)), ((61.3, 41.3, -40), (-3, -.8, 1.1), (18.1, 12, 28.7)), Hips=(1.1, -9, 2), Waist=(-1.2, -13.6, 2.5), Head=(-20, 3.5, .3), Shift=(0, -.136, .03), Knees=(.457, 0, 0), Jaw=(.578, 0, 0), LeftStep=(.12, .95, 4), RightStep=(.12, -.5, 12), LeftHand=(.185, .412, 0), RightHand=(.263, .543, 0))),
        (1.02, each(((-35.9, 3.1, 30.3), (73.6, 0, 0), (-21.4, -7.3, 28.3)), ((35.2, 58.9, -15.8), (23.9, 0, 0), (7.8, 4.4, 36.5)), Hips=(.6, -8.6, 1.9), Waist=(2.7, -12.8, 1.9), Head=(-16, 3, 1), Shift=(0, -.125, .037), Knees=(.447, 0, 0), Jaw=(.519, 0, 0), LeftStep=(.119, .944, 3.982), RightStep=(.119, -.497, 11.947), LeftHand=(.171, .424, 0), RightHand=(.103, .735, 0))),
        (1.08, each(((-36.1, 9.1, 31.8), (75.4, 0, 0), (-10.4, -7.7, 31.6)), ((8.8, 60.9, 14.9), (48.8, 0, 0), (-7.5, -8.4, 35.7)), Hips=(-5.6, -6.6, 1.2), Waist=(-6, -10.4, 1.4), Head=(-25, 3, 2.7), Shift=(0, -.125, .043), Knees=(.439, 0, 0), Jaw=(.443, 0, 0), LeftStep=(.111, .868, 3.748), RightStep=(.111, -.462, 11.243), LeftHand=(.151, .441, 0), RightHand=(.05, .796, 0))),
        (1.18, each(((22, 0, 30), (40, 0, 0), (-4, 0, 0)), ((34, 0, 16), (44, 0, 0), (-4, 0, 0)), Hips=(-10.4, -3.9, .2), Waist=(-15.8, -5.8, .4), Head=(-32.4, 2.7, 3.9), Shift=(0, -.113, .024), Knees=(.429, 0, 0), Jaw=(.322, 0, 0), LeftStep=(.085, .625, 3), RightStep=(.085, -.35, 9), LeftHand=(.115, .47, 0), RightHand=(.061, .694, 0))),
        (1.27, each(((19.6, 0, 22), (35.1, 0, 0), (-8.3, 0, 0)), ((28, 0, 12.4), (37.8, 0, 0), (-8.4, 0, 0)), Hips=(-9.8, -2, 0), Waist=(-15.2, -3.1, 0), Head=(-22.6, 1.1, 3.4), Shift=(0, -.076, .005), Knees=(.422, 0, 0), Jaw=(.216, 0, 0), LeftStep=(.061, .402, 2.313), RightStep=(.061, -.247, 6.938), LeftHand=(.09, .491, 0), RightHand=(.074, .565, 0))),
        (1.36, each(((18, 0, 14), (32, 0, 0), (-12, 0, 0)), ((22, 0, 10), (34, 0, 0), (-12, 0, 0)), Hips=(-7, -1, 0), Waist=(-9, -2, 0), Head=(-16, 0, 3), Shift=(0, -.04, 0), Knees=(.42, 0, 0), Jaw=(.15, 0, 0), LeftStep=(.05, .3, 2), RightStep=(.05, -.2, 6), LeftHand=(.08, .5, 0), RightHand=(.08, .5, 0))),
        (1.55, {}),
    ]},
    # out from under something low: down on the left knee, the right paw planted on the ground beside the right foot, and the left arm swept in along the ground from the side, a hook round their shoulder. He gets up with them:
    # first the knee, pushing off the right paw (until .56), then the back
    "PullLow": {"long": 1.55, "blendIn": .08, "blendOut": .3, "stand": 1, **DRAG, "keys": [
        (0, {}),
        (.05, each(((6, 0, 24), (40, 0, 0), (-8, 0, 0)), ((30, 0, 22), (46, 0, 0), (-10, 0, 0)), Hips=(-6, -3, 0), Waist=(-4, -5, 0), Head=(-14, 0, 0), Shift=(0, -.08, .02), Knees=(.45, 0, 0), Heel=(-4, 0, 0), Jaw=(.05, 0, 0), LeftStep=(.05, -.318, 4.04), RightStep=(.05, .2, 6), LeftHand=(.25, .3, 0), RightHand=(.05, .5, 0))),
        (.09, each(((10.5, 0, 37.3), (43.6, 0, 0), (1.7, 0, 0)), ((52, 0, 26), (56, 0, 0), (12, 0, 0)), Hips=(-7.3, -3.2, .1), Waist=(-4.8, -4.9, 0), Head=(-15, 0, -.2), Shift=(0, -.097, .022), Knees=(.461, 0, 0), Heel=(-10.7, 0, 0), Jaw=(.051, 0, 0), LeftStep=(.06, -.676, 4.835), RightStep=(.076, .296, 7.052), LeftHand=(.235, .344, 0), RightHand=(.039, .586, 0))),
        (.12, each(((14, 0, 46), (46, 0, 0), (8, 0, 0)), ((52, 0, 26.3), (56, 0, 0), (12, 0, 0)), Hips=(-12.4, -3.9, .3), Waist=(-8.4, -4.6, 0), Head=(-19.4, 0, -.9), Shift=(0, -.167, .032), Knees=(.511, 0, 0), Heel=(-21.1, 0, 0), Jaw=(.058, 0, 0), LeftStep=(.073, -1.121, 5.824), RightStep=(.118, .448, 8.7), LeftHand=(.198, .456, 0), RightHand=(.018, .759, 0))),
        (.2, each(((17.1, 0, 45.7), (46, 0, 0), (7.9, 0, 0)), ((5.1, 56.3, 27.5), (35.9, 0, 0), (-8.5, 27.1, 61.7)), Hips=(-26.1, -6.6, 1.3), Waist=(-18.7, -4.1, .1), Head=(-34, 0, -4), Shift=(0, -.389, .063), Knees=(.683, 0, 0), Heel=(-42, 0, 0), Jaw=(.097, 0, 0), LeftStep=(.1, -2.082, 7.96), RightStep=(.2, .75, 12), LeftHand=(.075, .824, 0), RightHand=(.073, .9, 0))),
        (.235, each(((18.4, 0, 45.4), (46, 0, 0), (7.8, 0, 0)), ((-.5, 57.2, 34.8), (49.7, 0, 0), (-15.4, 25.6, 62.9)), Hips=(-28.8, -7.8, 1.9), Waist=(-20.9, -6.2, 1.1), Head=(-37.6, -.3, -5.6), Shift=(0, -.43, .07), Knees=(.705, 0, 0), Heel=(-42, 0, 0), Jaw=(.119, 0, 0), LeftStep=(.1, -2.1, 8), RightStep=(.2, .75, 12), LeftHand=(.05, .899, 0), RightHand=(.102, .9, 0))),
        (.27, each(((-3.3, -23.4, 36.4), (73.8, 0, 0), (22.6, -5.8, 34.9)), ((7.4, 61, 29.1), (46.5, 0, 0), (-12.9, 26, 63)), Hips=(-29.9, -9, 2.5), Waist=(-22.4, -8.6, 2.3), Head=(-41.1, -1, -7.6), Shift=(0, -.415, .07), Knees=(.716, 0, 0), Heel=(-42, 0, 0), Jaw=(.141, 0, 0), LeftStep=(.1, -2.1, 8), RightStep=(.2, .75, 12), LeftHand=(.052, .899, 0), RightHand=(.105, .898, 0))),
        (.305, each(((.4, -19.1, 37.9), (73.5, 0, 0), (27.5, .1, 39.1)), ((14.6, 63.7, 23.3), (44.5, 0, 0), (-10.9, 26.4, 62.8)), Hips=(-30.9, -10.2, 3.1), Waist=(-23.4, -10.9, 3.7), Head=(-44.4, -2.1, -9.7), Shift=(0, -.41, .07), Knees=(.726, 0, 0), Heel=(-42, 0, 0), Jaw=(.162, 0, 0), LeftStep=(.1, -2.1, 8), RightStep=(.2, .75, 12), LeftHand=(.058, .894, 0), RightHand=(.108, .895, 0))),
        (.34, each(((3.6, -11.7, 38.6), (77.6, 0, 0), (28.3, 10.6, 40.1)), ((22.5, 66, 16.7), (43.1, 0, 0), (-8.8, 26.8, 62.4)), Hips=(-31.5, -11.4, 3.6), Waist=(-24.3, -13.3, 5.1), Head=(-47.1, -3.4, -11.7), Shift=(-.003, -.413, .07), Knees=(.733, 0, 0), Heel=(-42, 0, 0), Jaw=(.18, 0, 0), LeftStep=(.1, -2.1, 8), RightStep=(.2, .75, 12), LeftHand=(.071, .885, 0), RightHand=(.109, .89, 0))),
        (.38, each(((.6, 5, 33.9), (95.8, 0, 0), (3, 32.8, 41.6)), ((30.2, 67.7, 10.3), (42.2, 0, 0), (-7.2, 27.1, 61.8)), Hips=(-31.9, -12.5, 3.9), Waist=(-25.2, -15.9, 6.4), Head=(-49.2, -4.8, -13.3), Shift=(-.008, -.418, .07), Knees=(.741, 0, 0), Heel=(-42, 0, 0), Jaw=(.195, 0, 0), LeftStep=(.1, -2.1, 8), RightStep=(.2, .75, 12), LeftHand=(.095, .868, 0), RightHand=(.111, .883, 0))),
        (.42, each(((4.6, 19.1, 28.8), (101.5, 0, 0), (-20.4, 48.5, 47)), ((36.8, 69.6, 4.9), (42.3, 0, 0), (-7.1, 27.2, 61.4)), Hips=(-32, -13.4, 4), Waist=(-26, -18, 7), Head=(-50, -6, -14), Shift=(-.01, -.425, .07), Knees=(.746, 0, 0), Heel=(-42, 0, 0), Jaw=(.2, 0, 0), LeftStep=(.1, -2.1, 8), RightStep=(.2, .75, 12), LeftHand=(.178, .773, 0), RightHand=(.112, .873, 0))),
        (.46, each(((3.3, 16.8, 30.7), (106.4, 0, 0), (-24, 47.4, 48)), ((40.6, 71.2, 2.6), (44.6, 0, 0), (-8.8, 26.8, 60.8)), Hips=(-32, -14, 4), Waist=(-26.9, -19.8, 7), Head=(-50, -7.3, -14), Shift=(-.01, -.439, .078), Knees=(.749, 0, 0), Heel=(-42, 0, 0), Jaw=(.18, 0, 0), LeftStep=(.1, -2.1, 8), RightStep=(.2, .75, 12), LeftHand=(.62, .15, 0), RightHand=(.112, .862, 0))),
        (.5, each(((6.4, 17.8, 29.9), (99.8, 0, 0), (-17.2, 45.8, 43.2)), ((41.4, 69.6, 1.6), (41.5, 0, 0), (-8.3, 27, 59.6)), Hips=(-30.3, -12.2, 3.2), Waist=(-26.8, -19.4, 6.8), Head=(-50, -8, -14), Shift=(-.007, -.43, .088), Knees=(.75, 0, 0), Heel=(-42, 0, 0), Jaw=(.139, 0, 0), LeftStep=(.1, -2.1, 8), RightStep=(.2, .75, 12), LeftHand=(.629, .139, 0), RightHand=(.113, .849, 0))),
        (.54, each(((8.4, 26.3, 29.1), (83.3, 0, 0), (-9.5, 35.1, 45.9)), ((41.6, 65.2, .4), (31.7, 0, 0), (-5, 28, 57.5)), Hips=(-27, -9, 2), Waist=(-26, -16.6, 5.9), Head=(-48.2, -7.8, -13.1), Shift=(-.001, -.4, .098), Knees=(.738, 0, 0), Heel=(-38.9, 0, 0), Jaw=(.106, 0, 0), LeftStep=(.1, -2.1, 8), RightStep=(.2, .75, 12), LeftHand=(.637, .129, 0), RightHand=(.115, .834, 0))),
        (.58, each(((6.7, 39.5, 31), (68.6, 0, 0), (-6.6, 15.7, 55)), ((38, 60.1, 1.9), (22.3, 0, 0), (.5, 28.7, 55.4)), Hips=(-23, -5.7, 1.1), Waist=(-24.5, -13.1, 4.7), Head=(-43.8, -7.2, -11.1), Shift=(0, -.37, .099), Knees=(.708, 0, 0), Heel=(-31.5, 0, 0), Jaw=(.124, 0, 0), LeftStep=(.1, -2.1, 8), RightStep=(.2, .75, 12), LeftHand=(.643, .122, 0), RightHand=(.117, .818, 0))),
        (.62, each(((15.1, 50.7, 20.8), (45, 0, 0), (5.5, 6.1, 54.7)), ((18.5, 55, 15.4), (25, 0, 0), (5, 21.3, 52.1)), Hips=(-18.2, -2.3, .4), Waist=(-21, -8.3, 2.7), Head=(-38.5, -6.4, -8.9), Shift=(0, -.335, .096), Knees=(.666, 0, 0), Heel=(-22.8, 0, 0), Jaw=(.281, 0, 0), LeftStep=(.1, -2.1, 8), RightStep=(.2, .75, 12), LeftHand=(.648, .115, 0), RightHand=(.12, .8, 0))),
        (.66, each(((26.5, 53.3, 6.1), (27.8, 0, 0), (15.4, 6.5, 48.6)), ((-.8, 48.7, 27.2), (34.9, 0, 0), (5.7, 11.4, 50)), Hips=(-13.8, .1, -.4), Waist=(-16.2, -3.1, .7), Head=(-33.3, -5.4, -7.2), Shift=(0, -.305, .09), Knees=(.621, 0, 0), Heel=(-16, 0, 0), Jaw=(.508, 0, 0), LeftStep=(.099, -2.019, 8), RightStep=(.197, .735, 11.868), LeftHand=(.652, .11, 0), RightHand=(.128, .758, 0))),
        (.7, each(((36.2, 52.5, -7.3), (13, 0, 0), (22, 7.6, 41.7)), ((-10.4, 42.7, 28.5), (36.2, 0, 0), (7.1, 6.8, 48.1)), Hips=(-9, 2, -1.3), Waist=(-11.7, .8, -.5), Head=(-26.3, -3.6, -5.5), Shift=(0, -.283, .075), Knees=(.58, 0, 0), Heel=(-10.7, 0, 0), Jaw=(.712, 0, 0), LeftStep=(.097, -1.809, 8), RightStep=(.188, .694, 11.513), LeftHand=(.655, .106, 0), RightHand=(.144, .68, 0))),
        (.74, each(((41.2, 52, -15.8), (5.9, 0, 0), (22.1, 7.7, 36)), ((-18.5, 37.2, 27.8), (36.9, 0, 0), (8.4, 4.1, 46)), Hips=(-5.5, 3.5, -1.9), Waist=(-6.5, 4, -1.3), Head=(-19.3, -1.6, -3.9), Shift=(0, -.265, .053), Knees=(.55, 0, 0), Heel=(-5.5, 0, 0), Jaw=(.8, 0, 0), LeftStep=(.094, -1.517, 8), RightStep=(.175, .635, 10.994), LeftHand=(.657, .104, 0), RightHand=(.163, .586, 0))),
        (.78, each(((42.7, 58.7, -17.4), (13.8, 0, 0), (13.2, 2.3, 34.1)), ((-26.6, 32.1, 28.9), (43.2, 0, 0), (8.2, 1.3, 45.3)), Hips=(-5, 4.4, -2), Waist=(-3.2, 6.5, -1.9), Head=(-14.7, -.2, -2.5), Shift=(0, -.245, .039), Knees=(.529, 0, 0), Heel=(-1.6, 0, 0), Jaw=(.788, 0, 0), LeftStep=(.091, -1.193, 8), RightStep=(.159, .564, 10.373), LeftHand=(.658, .102, 0), RightHand=(.181, .495, 0))),
        (.82, each(((52.4, 64, -24.4), (21.4, 0, 0), (4.1, -2, 32.7)), ((-34.3, 25.5, 29.8), (52.7, 0, 0), (8.4, -2.2, 45.5)), Hips=(-5, 5.2, -2), Waist=(-3.5, 8.3, -2.3), Head=(-14.7, -.3, -1.5), Shift=(0, -.225, .029), Knees=(.51, 0, 0), Heel=(0, 0, 0), Jaw=(.755, 0, 0), LeftStep=(.087, -.883, 8), RightStep=(.143, .489, 9.711), LeftHand=(.659, .101, 0), RightHand=(.195, .427, 0))),
        (.87, each(((72.5, 64.6, -40.8), (23.3, 0, 0), (-2, -4.4, 31.3)), ((-43.8, 16.5, 30.1), (65.2, 0, 0), (9.6, -8.4, 44.9)), Hips=(-5, 5.9, -2), Waist=(-5.7, 10.2, -2.8), Head=(-20.2, -2.5, -.5), Shift=(0, -.202, .019), Knees=(.487, 0, 0), Heel=(0, 0, 0), Jaw=(.697, 0, 0), LeftStep=(.082, -.59, 8), RightStep=(.123, .4, 8.916), LeftHand=(.66, .1, 0), RightHand=(.2, .4, 0))),
        (.92, each(((83.2, 57.6, -51.2), (12.7, 0, 0), (2, -1.6, 30.8)), ((-48.7, 10.7, 29.6), (70.3, 0, 0), (11.2, -13.7, 42.6)), Hips=(-4.2, 6, -2), Waist=(-7, 11, -3), Head=(-24, -4, 0), Shift=(0, -.179, .015), Knees=(.469, 0, 0), Heel=(0, 0, 0), Jaw=(.634, 0, 0), LeftStep=(.079, -.468, 7.978), RightStep=(.107, .329, 8.268), LeftHand=(.583, .185, 0), RightHand=(.195, .404, 0))),
        (.97, each(((68.3, 51.1, -43.9), (.7, 0, 0), (9.3, 7.7, 32.6)), ((-42.5, 14.6, 28.9), (55.7, 0, 0), (9.5, -17.7, 34.5)), Hips=(.2, 6, -2), Waist=(-1.8, 10.6, -2.5), Head=(-20, -3.5, -.3), Shift=(0, -.137, .024), Knees=(.455, 0, 0), Heel=(0, 0, 0), Jaw=(.578, 0, 0), LeftStep=(.075, -.394, 7.75), RightStep=(.096, .285, 7.858), LeftHand=(.263, .543, 0), RightHand=(.185, .412, 0))),
        (1.02, each(((35.4, 66.4, -14), (31.3, 0, 0), (-2.2, 2.3, 40)), ((-40.1, 16.9, 29.9), (52.1, 0, 0), (5.2, -17.2, 31)), Hips=(-.2, 6, -1.9), Waist=(1.8, 9.9, -1.9), Head=(-16, -3, -1), Shift=(0, -.125, .033), Knees=(.447, 0, 0), Heel=(0, 0, 0), Jaw=(.519, 0, 0), LeftStep=(.07, -.327, 7.325), RightStep=(.088, .249, 7.505), LeftHand=(.103, .735, 0), RightHand=(.171, .424, 0))),
        (1.08, each(((12, 65.7, 13.2), (49.7, 0, 0), (-11.8, -9.3, 37.3)), ((-42.1, 13.8, 34), (67.7, 0, 0), (2.1, -14.2, 36.9)), Hips=(-5.7, 6, -1.2), Waist=(-6.3, 9, -1.4), Head=(-25, -3, -2.7), Shift=(0, -.125, .042), Knees=(.439, 0, 0), Heel=(0, 0, 0), Jaw=(.443, 0, 0), LeftStep=(.065, -.257, 6.642), RightStep=(.077, .208, 7.096), LeftHand=(.05, .796, 0), RightHand=(.151, .441, 0))),
        (1.18, each(((34, 0, 16), (44, 0, 0), (-4, 0, 0)), ((22, 0, 30), (40, 0, 0), (-4, 0, 0)), Hips=(-10.4, 4.1, -.2), Waist=(-15.7, 6, -.4), Head=(-32.4, -2.7, -3.9), Shift=(0, -.113, .024), Knees=(.429, 0, 0), Heel=(0, 0, 0), Jaw=(.322, 0, 0), LeftStep=(.057, -.167, 5.358), RightStep=(.063, .149, 6.505), LeftHand=(.061, .694, 0), RightHand=(.115, .47, 0))),
        (1.27, each(((28, 0, 12.3), (38.9, 0, 0), (-8.5, 0, 0)), ((19.5, 0, 22), (35.4, 0, 0), (-8.6, 0, 0)), Hips=(-9.8, 2, 0), Waist=(-15.2, 3.1, 0), Head=(-22.6, -1.1, -3.4), Shift=(0, -.076, .005), Knees=(.422, 0, 0), Heel=(0, 0, 0), Jaw=(.216, 0, 0), LeftStep=(.052, -.117, 4.399), RightStep=(.053, .113, 6.138), LeftHand=(.074, .565, 0), RightHand=(.09, .491, 0))),
        (1.36, each(((22, 0, 10), (34, 0, 0), (-12, 0, 0)), ((18, 0, 14), (32, 0, 0), (-12, 0, 0)), Hips=(-7, 1, 0), Waist=(-9, 2, 0), Head=(-16, 0, -3), Shift=(0, -.04, 0), Knees=(.42, 0, 0), Heel=(0, 0, 0), Jaw=(.15, 0, 0), LeftStep=(.05, -.1, 4), RightStep=(.05, .1, 6), LeftHand=(.08, .5, 0), RightHand=(.08, .5, 0))),
        (1.55, {}),
    ]},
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

import smash                                                                                  # what somebody pulled down in his way: ../tools/smash.py. Two paws like a bear on ice
SPEC["Acts"]["Smash"] = smash.act(smash.body("Yeti"), smash.rest(SPEC), 3.4, claw=False, fist=(.25, .3, 0), wide=.75, bow=.95, low=.2)
