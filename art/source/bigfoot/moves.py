"""How Bigfoot carries himself, and everything he does. The same tables go into the game (tools/moves_out.py writes them).
Angles as in Shared/Moves: x tips back (+) or forward (-), y turns left (+), z rolls; arms +x forward and up, +z outwards, mirrored.
A gorilla on its hind legs: knees never straight, the trunk rolls over the foot that carries it, the long arms hang and swing late, the head hardly moves.
He weighs as much as a small car. Nothing about him is quick until it is.
Moves of the whole body are written as tracks, one for every part with times of its own, and hands as places (limb.py): hips first, ribs 0.04 to 0.06 seconds
later, arms after them, and the head stays on whoever he looks at (Head is seen from the ground, not from the neck)."""
import math
import limb

WHO, ROAR = "Bigfoot", "Bellow"

FISTS = {"LeftHand": (1, 0, 0), "RightHand": (1, 0, 0)}
OPEN = {"LeftHand": (0, .7, 0), "RightHand": (0, .7, 0)}


def pair(shoulder, elbow, wrist=None, **o):
    """Both arms alike."""
    d = {"LeftShoulder": shoulder, "RightShoulder": shoulder, "LeftElbow": elbow, "RightElbow": elbow}
    if wrist:
        d.update(LeftWrist=wrist, RightWrist=wrist)
    d.update(o)
    return d


def held(tr, times, left, right, turn=((0, 30),), turn2=None):
    """Adds the arm tracks: at each of these times the hands are where left and right say: a track of places, or a function of the time.
    turn = [(t, how far the upper arm is turned in)], turn2: the right one."""
    for side, path, tu in (("Left", left, turn), ("Right", right, turn2 or turn)):
        tu = [(k[0], (k[1], 0, 0)) for k in tu]
        for t in times:
            at = lambda n: limb.value(tr[n], t)
            to = path(t) if callable(path) else limb.value(path, t)
            sh, el, short = limb.place(side, at("Hips"), at("Waist"), at("Shift"), to, limb.value(tu, t)[0])
            if short > .15:
                print("   %s hand at %.2f: %.2f studs short" % (side, t, short), [round(float(q), 2) for q in to])
            tr.setdefault(side + "Shoulder", []).append((t, sh))
            tr.setdefault(side + "Elbow", []).append((t, el))


def round_(tr, arc, gap):
    """Two fists that go round the shoulders. arc = [(t, (to his right, degrees: 0 = straight up, 90 = ahead, 180 = down, reach))], gap = [(t, half of what is between them)]."""
    import numpy as np
    def path(s):
        def to(t):
            _, at = limb.trunk(*(limb.value(tr[n], t) for n in ("Hips", "Waist", "Shift")))
            x, a, r = limb.value(arc, t)
            a = np.radians(a)
            return at((0, 2.83, -.02)) + (x + s * limb.value(gap, t)[0], r * np.cos(a), -r * np.sin(a))
        return to
    return path(-1), path(1)


def both(tr, name, keys):
    tr["Left" + name], tr["Right" + name] = list(keys), list(keys)


def hammer():
    """Both fists as one, up over his right shoulder and down. The hips have turned before the fists fall, the back folds after them, and the fists only
    stop on what they hit. Then his own weight has to be got back up: the back first, the arms hang after it."""
    tr = {
        "Hips": [(.12, (1, -9, 0)), (.27, (8, -17, 3)), (.33, (6, -15, 3)), (.44, (-9, -3, 1)), (.533, (-22, 8, 0)), (.61, (-27, 11, 0)), (.86, (-24, 10, 0)), (1.18, (-13, 4, 0)), (1.45, (-5, 0, 0))],
        "Waist": [(.12, (3, -8, 0)), (.29, (17, -21, -4)), (.36, (17, -22, -5)), (.46, (-1, -12, -3)), (.533, (-23, 2, 0)), (.63, (-37, 10, 2)), (.88, (-34, 9, 2)), (1.22, (-19, 3, 0)), (1.5, (-9, 0, 0))],
        "Head": [(.12, (-6, 3, 0)), (.31, (-4, 9, 4)), (.40, (-6, 9, 5)), (.533, (-16, -2, 0)), (.60, (-24, -4, 0)), (.80, (-12, -4, 0)), (1.2, (-4, 4, 0)), (1.5, (-5, 0, 0))],
        "Shift": [(.12, (.004, -.03, .01)), (.26, (.012, .008, .035)), (.33, (.013, .010, .038)), (.44, (.004, -.035, -.02)), (.533, (0, -.085, -.06)), (.62, (-.004, -.130, -.05)), (.86, (-.004, -.120, -.045)), (1.2, (0, -.06, -.02)), (1.5, (0, -.015, 0))],
        "Knees": [(.12, (.3, 0, 0)), (.533, (.38, 0, 0)), (.62, (.46, 0, 0)), (1.2, (.36, 0, 0))],
        "Jaw": [(.12, (.1, 0, 0)), (.32, (.5, 0, 0)), (.48, (1, 0, 0)), (.70, (.75, 0, 0)), (1.1, (.3, 0, 0)), (1.5, (.12, 0, 0))],
        "LeftStep": [(.12, (0, .2, 0)), (.30, (.08, 1.0, 2)), (.46, (.12, 1.7, 4)), (1.15, (.12, 1.7, 4)), (1.5, (.05, .5, 0))],
        "RightStep": [(.12, (.05, 0, 4)), (.30, (.12, -.4, 14)), (1.15, (.12, -.4, 14)), (1.5, (.05, -.1, 4))],
    }
    arc = [(.12, (.45, 146, 3.25)), (.19, (.75, 92, 3.1)), (.27, (.60, 8, 3.5)), (.345, (.45, -24, 3.35)), (.533, (.05, 119, 3.72), 1.75), (.575, (0, 137, 3.85)), (.64, (0, 146, 3.85)), (.92, (0, 141, 3.8))]
    gap = [(.12, (1.1, 0, 0)), (.19, (.70, 0, 0)), (.26, (.40, 0, 0)), (.75, (.40, 0, 0)), (.92, (.75, 0, 0))]
    left, right = round_(tr, arc, gap)
    held(tr, [.12, .155, .19, .23, .27, .31, .345, .39, .43, .46, .49, .512, .533, .555, .575, .64, .78, .92], left, right, ((0, 34), (.27, 50), (.533, 40), (.92, 28)), ((0, 26), (.27, 34), (.533, 36), (.92, 28)))
    for s, late in (("Right", 0), ("Left", .07)):                                     # the right hand lets go first
        tr[s + "Shoulder"] += [(1.18 + late, (34, 0, 9)), (1.45 + late * .5, (14, 0, 7))]
        tr[s + "Elbow"] += [(1.18 + late, (20, 0, 0)), (1.45 + late * .5, (8, 0, 0))]
    both(tr, "Wrist", [(.12, (6, 0, 0)), (.33, (-14, 0, 0)), (.46, (-22, 0, 0)), (.545, (8, 0, 0)), (.75, (0, 0, 0)), (1.3, (6, 0, 0))])
    both(tr, "Hand", [(.12, (.8, 0, 0)), (.2, (1, 0, 0)), (.95, (1, 0, 0)), (1.3, (.35, 0, 0))])
    return limb.bake(tr, 1.75, hits=(.533,))


def ground_slam():
    """He gathers himself, rears up with both fists over his head and all his weight on the back foot, and lets everything fall: the front foot and both fists
    come down together at .70. The arms give, the back sinks on, and only then he pushes himself off the ground again."""
    tr = {
        "Hips": [(.10, (-9, 0, 0)), (.17, (-12, 2, 0)), (.36, (8, 4, 2)), (.50, (12, 5, 2)), (.60, (0, 2, 1)), (.70, (-41, 0, 0)), (.79, (-45, -1, 0)), (.98, (-43, 0, 0)), (1.25, (-22, 2, 0)), (1.55, (-7, 0, 0))],
        "Waist": [(.10, (-10, 0, 0)), (.18, (-15, 2, 0)), (.40, (19, 5, 0)), (.54, (24, 6, -1)), (.63, (6, 2, 0)), (.70, (-37, 0, 0)), (.80, (-43, -2, 0)), (.98, (-41, 0, 0)), (1.30, (-24, 3, 0)), (1.6, (-10, 0, 0))],
        "Head": [(.10, (-14, 0, 0)), (.18, (-14, 0, 0)), (.42, (12, 2, 0)), (.55, (14, 0, 0)), (.70, (-26, 0, 0)), (.79, (-38, 0, 0)), (1.0, (-8, 0, 0)), (1.3, (-2, 3, 0)), (1.6, (-5, 0, 0))],
        "Shift": [(.10, (0, -.055, .01)), (.18, (.006, -.075, .015)), (.40, (.016, .030, .045)), (.52, (.018, .040, .050)), (.61, (.008, -.02, .01)), (.70, (0, -.222, -.03)), (.79, (0, -.242, -.03)), (.98, (0, -.232, -.03)), (1.28, (0, -.09, -.01)), (1.6, (0, -.015, 0))],
        "Knees": [(.10, (.4, 0, 0)), (.45, (.3, 0, 0)), (.70, (.6, 0, 0)), (1.0, (.65, 0, 0)), (1.5, (.35, 0, 0))],
        "Jaw": [(.10, (0, 0, 0)), (.40, (.45, 0, 0)), (.62, (1, 0, 0)), (.85, (.8, 0, 0)), (1.2, (.3, 0, 0)), (1.6, (.1, 0, 0))],
        "LeftStep": [(.10, (.05, .1, 0)), (.30, (.15, -.55, 0)), (.48, (.25, -.25, 4)), (.69, (.40, 1.55, 10)), (1.15, (.40, 1.55, 10)), (1.55, (.1, .3, 0))],
        "RightStep": [(.10, (.05, 0, 4)), (.30, (.25, -.75, 14)), (1.15, (.25, -.75, 14)), (1.55, (.1, -.1, 4))],
    }
    arc = [(.10, (.05, 192, 3.7)), (.18, (.05, 186, 3.6)), (.27, (.05, 122, 3.45)), (.37, (.05, 34, 3.7)), (.46, (.05, -6, 3.75)), (.545, (.05, -17, 3.6)), (.60, (.03, 6, 3.7))]
    gap = [(.10, (2.15, 0, 0)), (.18, (2.10, 0, 0)), (.27, (1.55, 0, 0)), (.42, (.95, 0, 0)), (.60, (.95, 0, 0))]
    up = round_(tr, arc, gap)
    import numpy as np
    def fall(i, spot):                                                                # from over his head onto one spot of the ground, round the shoulders, and there they stay
        def to(t):
            if t <= .60:
                return up[i](t)
            if t >= .70:
                return np.array(spot, float)
            _, at = limb.trunk(*(limb.value(tr[n], t) for n in ("Hips", "Waist", "Shift")))
            _, on = limb.trunk(*(limb.value(tr[n], .70) for n in ("Hips", "Waist", "Shift")))
            c, k = at((0, 2.83, -.02)), ((t - .60) / .10) ** 1.25
            a, b = up[i](.60) - at_(tr, .60), np.array(spot) - on((0, 2.83, -.02))
            pa, pb = np.arctan2(-a[2], a[1]), np.arctan2(-b[2], b[1]) % (2 * np.pi)
            ra, rb, w = np.hypot(a[1], a[2]), np.hypot(b[1], b[2]), pa + (pb - pa) * k
            r = ra + (rb - ra) * k
            return c + (a[0] + (b[0] - a[0]) * k, r * np.cos(w), -r * np.sin(w))
        return to
    held(tr, [.10, .145, .18, .225, .27, .32, .37, .415, .46, .50, .545, .575, .60, .63, .655, .68, .70, .715, .735, .79, .88, .98], fall(0, (-1.50, -4.32, -2.95)), fall(1, (1.60, -4.32, -3.25)),
         ((0, 16), (.30, 26), (.50, 38), (.62, 30), (.70, 20), (1, 20)))
    for s, late in (("Right", 0), ("Left", .08)):                                     # the right fist leaves the ground first
        tr[s + "Shoulder"] += [(1.27 + late, (40, 2, 10)), (1.56 + late * .5, (15, 0, 7))]
        tr[s + "Elbow"] += [(1.27 + late, (22, 0, 0)), (1.56 + late * .5, (8, 0, 0))]
    both(tr, "Wrist", [(.10, (4, 0, 0)), (.30, (-10, 0, 0)), (.52, (-18, 0, 0)), (.64, (-20, 0, 0)), (.71, (6, 0, 0)), (1.0, (10, 0, 0)), (1.4, (6, 0, 0))])
    both(tr, "Hand", [(.10, (.5, 0, 0)), (.26, (1, 0, 0)), (1.05, (1, 0, 0)), (1.45, (.35, 0, 0))])
    return limb.bake(tr, 1.95, first=.10, hits=(.70,))


SNIFF = {"down": .32, "breath": .34, "again": .60, "hit": 1.0, "up": 1.45}   # his knuckles are on the ground, the first breath, the second, he knows (the prints appear), he walks on


def sniff():
    """On a scent, like a big male does it: down onto the knuckles of his right hand, the nose over the ground on one side, a deep breath, over to the other side,
    another one, and the head comes up to where they went. The hand on the ground carries him: it doesn't move while the rest of him does."""
    tr = {
        "Hips": [(.10, (-12, 0, 0)), (.32, (-43, 3, -4)), (.39, (-46, 4, -4)), (.51, (-43, 4, -4)), (.61, (-46, 4, -3)), (.79, (-43, 6, -3)), (.90, (-43, 6, -3)), (.985, (-40, 5, -3)), (1.22, (-18, -1, 0)), (1.42, (-7, 0, 0))],
        "Waist": [(.12, (-14, 2, 0)), (.35, (-40, 12, -6)), (.41, (-43, 13, -6)), (.53, (-34, 13, -5)), (.62, (-42, 9, -7)), (.80, (-32, 5, -8)), (.89, (-34, 6, -8)), (.985, (-32, 8, -7)), (1.27, (-14, 4, 0)), (1.42, (-9, 0, 0))],
        "Head": [(.12, (-24, 4, 0)), (.33, (-54, 26, -8)), (.44, (-48, 33, -10)), (.53, (-43, 31, -10)), (.63, (-54, -2, 0)), (.73, (-48, -29, 9)), (.82, (-42, -30, 9)), (.97, (2, -4, 1)), (1.06, (4, 0, 0)), (1.42, (-5, 0, 0))],
        "Shift": [(.10, (0, -.04, 0)), (.32, (.016, -.215, .03)), (.39, (.020, -.235, .03)), (.52, (.020, -.222, .03)), (.62, (.022, -.235, .025)), (.80, (.022, -.222, .02)), (.90, (.022, -.224, .01)), (.985, (.020, -.205, -.01)), (1.22, (0, -.060, -.01)), (1.42, (0, -.01, 0))],
        "Knees": [(.10, (.35, 0, 0)), (.32, (.62, 0, 0)), (1.0, (.62, 0, 0)), (1.42, (.34, 0, 0))],
        "Jaw": [(.12, (0, 0, 0)), (.50, (0, 0, 0)), (.57, (.16, 0, 0)), (.64, (0, 0, 0)), (.80, (0, 0, 0)), (.92, (.20, 0, 0)), (1.2, (.12, 0, 0)), (1.42, (.05, 0, 0))],
        "LeftStep": [(.12, (.05, .2, 0)), (.30, (.22, .85, 8)), (.98, (.22, .85, 8)), (1.3, (.05, .2, 0))],
        "RightStep": [(.12, (.05, -.1, 4)), (.30, (.20, -.65, 12)), (.98, (.20, -.65, 12)), (1.3, (.05, -.1, 4))],
    }
    down, off = [(.12, (1.95, -1.3, -1.5)), (.22, (1.75, -2.4, -3.2)), (.32, (1.55, -4.20, -3.55), 1.6), (.985, (1.55, -4.20, -3.55)), (1.08, (1.75, -3.4, -3.0)), (1.2, (1.95, -2.2, -1.7))], SNIFF["hit"] - .015
    loose = [(.12, (-2.0, -1.4, -1.3)), (.34, (-1.85, -3.05, -2.75)), (.42, (-1.80, -3.45, -2.70)), (.54, (-1.82, -3.25, -2.6)), (.66, (-1.75, -3.45, -2.85)), (.84, (-1.85, -3.2, -2.55)), (1.02, (-2.35, -2.5, -1.9)), (1.2, (-2.55, -1.5, -.8))]
    held(tr, [.12, .17, .22, .27, .30, .32, .35, .38, .44, .50, .56, .61, .67, .73, .79, .85, .90, .95, off, 1.03, 1.08, 1.14, 1.2], loose, down, ((0, 20), (.35, 28), (1.0, 28), (1.2, 16)), ((0, 26), (.32, 26), (1.0, 26), (1.2, 20)))
    for s in ("Left", "Right"):
        tr[s + "Shoulder"].append((1.42, (6, 4, 11)))
        tr[s + "Elbow"].append((1.42, (-2, 0, 0)))
    tr["RightWrist"] = [(.12, (4, 0, 0)), (.27, (-14, 0, 0)), (.33, (4, 0, 0)), (.98, (2, 0, 0)), (1.08, (16, 0, 0)), (1.42, (4, 0, 0))]
    tr["LeftWrist"] = [(.12, (4, 0, 0)), (.40, (14, 0, 0)), (1.0, (12, 0, 0)), (1.42, (4, 0, 0))]
    tr["RightHand"] = [(.12, (.6, 0, 0)), (.26, (1, 0, 0)), (1.02, (1, 0, 0)), (1.35, (.3, 0, 0))]
    tr["LeftHand"] = [(.12, (.3, .1, 0)), (.40, (.45, .1, 0)), (1.42, (.25, 0, 0))]
    return limb.bake(tr, 1.55, first=.10, hits=(.32, 1.0))


PULL = {"brace": .20, "grip": .46, "hit": .92, "up": 1.25}    # the left hand is on the thing, the right one has them, they stand in front of him, his hands are free


FAR, STEP, AHEAD, SIZE = 5, 2.4, 4.5, 1.15                         # Shared/Drag, in studs: how far away they are in there, how far he goes back, how far away they stand then. SIZE: how big he is in the game


def gone(t):
    """0-1: how far the way out is done, and the same without the slow start (Shared/Drag)."""
    k = min(max((t - PULL["grip"]) / (PULL["hit"] - PULL["grip"]), 0), 1)
    ease = lambda q: min(max(q, 0), 1) ** 2 * (3 - 2 * min(max(q, 0), 1))
    e = ease(k ** 1.3)
    return e, k, ease((e - .5) / .5)


def hider(t, low=False):
    """The one he drags out, seen from him: where a point of them is (theirs in studs: x = his right, y up, z towards him), in his own measure. Low: flat on the floor, head towards
    him, first along the floor and in the second half up (Drag.rise)."""
    import numpy as np
    e, k, up = gone(t)
    lean = math.sin(math.pi * k ** .8)
    turn = limb.ang(26 * lean) @ limb.ang(90 * (1 - e) if low else 0)
    mid = np.array((0, (.75 + 2.25 * up) if low else 3 + .45 * lean, -(FAR + (AHEAD - FAR) * e)))
    return lambda q: (mid + turn @ np.asarray(q, float)) / SIZE - (0, limb.G, 0)


def onto(first, spot, last, ends=None, low=False):
    """His right hand: its own way there, then on one spot of them until he lets go, then its own way back. ends = where it has slipped to by then."""
    import numpy as np
    a, b = np.array(spot, float), np.array(ends or spot, float)
    grip, hit = PULL["grip"], PULL["hit"] + .02
    at = lambda t: hider(t, low)(a + (b - a) * gone(t)[0])
    first, last = first + [(grip, tuple(at(grip)))], [(hit, tuple(at(hit)))] + last
    return lambda t: limb.value(first, t) if t < grip else at(t) if t <= hit else limb.value(last, t)


def leaning(first, last, until=.60):
    """His left hand: where it was put it stays, while the rest of him goes back, until the arm is long."""
    import numpy as np
    at = lambda t: np.array(limb.value(first, t), float) - (0, 0, STEP / SIZE * gone(t)[0])
    last = [(until, tuple(at(until)))] + last
    return lambda t: at(t) if t <= until else limb.value(last, t)


def pull():
    """Out of a hiding place: he leans on it with the left hand and looks in, the right arm goes in and closes on a shoulder. Then his weight goes back and down, the arm is only
    the rope, and the one on it comes after him. He sets them on their feet, bowed over them, and lets go."""
    tr = {
        "Hips": [(.12, (-12, 4, 0)), (.24, (-20, 10, -2)), (.40, (-28, 16, -5)), (.47, (-29, 17, -5)), (.57, (-25, 13, -4)), (.72, (-12, -3, 2)), (.82, (-12, -8, 3)), (.93, (-19, -7, 2)), (1.03, (-17, -5, 2)), (1.28, (-9, -2, 0))],
        "Waist": [(.12, (-14, 3, 0)), (.25, (-20, 8, 0)), (.42, (-26, 18, -7)), (.48, (-27, 20, -7)), (.62, (-26, 17, -5)), (.78, (-17, -3, 2)), (.95, (-24, -9, 3)), (1.06, (-20, -7, 2)), (1.30, (-14, -2, 0))],
        "Head": [(.12, (-14, 0, 0)), (.25, (-20, -4, 8)), (.42, (-14, 6, 14)), (.50, (-12, 8, 14)), (.62, (-10, 6, 8)), (.80, (-4, 0, 0)), (.96, (-12, 4, 0)), (1.12, (-14, 3, 5)), (1.30, (-10, 0, 3))],
        "Shift": [(.12, (0, -.03, -.01)), (.25, (0, -.07, -.03)), (.42, (.012, -.125, -.05)), (.49, (.012, -.135, -.05)), (.60, (.008, -.165, 0)), (.74, (0, -.150, .040)), (.92, (-.004, -.085, .020)), (1.04, (-.004, -.080, .015)), (1.30, (0, -.02, 0))],
        "Knees": [(.12, (.35, 0, 0)), (.42, (.5, 0, 0)), (.60, (.6, 0, 0)), (.95, (.45, 0, 0)), (1.3, (.35, 0, 0))],
        "Jaw": [(.12, (0, 0, 0)), (.42, (.12, 0, 0)), (.60, (.15, 0, 0)), (.78, (.65, 0, 0)), (1.0, (.4, 0, 0)), (1.3, (.12, 0, 0))],
        "LeftStep": [(.10, (.10, .5, 4)), (.26, (.15, 1.15, 6)), (.50, (.15, 1.15, 6)), (.95, (.12, .6, 5)), (1.3, (.05, .2, 2))],
        "RightStep": [(.12, (.05, -.1, 6)), (.26, (.10, -.35, 10)), (.52, (.10, -.35, 10)), (.90, (.16, -.6, 14)), (1.34, (.06, -.1, 6))],
    }
    right = onto([(.12, (1.95, -.9, -1.6)), (.24, (2.1, -.85, -2.1)), (.34, (1.45, -.70, -3.2)), (.42, (.92, -.62, -4.05))], (.86, 1.24, .02),
                 [(1.03, (.86, -.80, -3.35)), (1.14, (1.25, -.95, -2.5)), (1.36, (1.9, -1.5, -1.4))])
    left = leaning([(.10, (-1.8, -.3, -1.9)), (.20, (-1.85, .60, -3.75)), (.60, (-1.85, .60, -3.75))], [(.74, (-2.2, .15, -3.0)), (.90, (-2.1, -.5, -2.5)), (1.36, (-1.9, -1.5, -1.4))])
    held(tr, [.12, .17, .20, .24, .29, .34, .38, .42, .46, .50, .54, .58, .60, .64, .68, .72, .76, .80, .84, .88, .92, .94, .99, 1.04, 1.11, 1.18, 1.27, 1.36], left, right, PULL_TURN[0], PULL_TURN[1])
    tr["LeftWrist"] = [(.10, (10, 0, 0)), (.20, (46, 0, 0)), (.58, (46, 0, 0)), (.80, (14, 0, 0)), (1.36, (6, 0, 0))]
    tr["RightWrist"] = [(.12, (4, 0, 0)), (.26, (24, 0, 0)), (.42, (10, 0, 0)), (.60, (0, 0, 0)), (.92, (10, 0, 0)), (1.36, (6, 0, 0))]
    tr["LeftHand"] = [(.10, (.05, .7, 0)), (.22, (.18, .8, 0)), (.60, (.18, .8, 0)), (.84, (.3, .2, 0)), (1.36, (.25, 0, 0))]
    tr["RightHand"] = [(.12, (.3, .1, 0)), (.30, (0, .9, 0)), (.42, (.05, .7, 0)), (.46, (.7, 0, 0)), (.915, (.75, 0, 0)), (1.0, (.05, .8, 0)), (1.36, (.25, 0, 0))]
    return limb.bake(tr, 1.55, first=.10, hits=(.20, .46, .92))


PULL_TURN = ((0, 24), (.22, 34), (.34, 22), (.6, 20), (.85, 8), (1.36, 20)), ((0, 24), (.24, 0), (.46, 10), (.7, 16), (.95, 16), (1.36, 22))


def pull_low():
    """From under a bed, out of a log: he falls on his right knee, props himself up on the left fist, his chin nearly on the floor, and the right arm goes in flat, up to the shoulder. He has a
    collar. The back starts it and drags them out along the floor; once they are out from under it, the leg in front pushes, and he comes up with them on his arm."""
    tr = {
        "Hips": [(.09, (-16, 0, 0)), (.20, (-33, 5, -4)), (.30, (-35, 8, -6)), (.45, (-40, 13, -8)), (.52, (-40, 12, -8)), (.62, (-39, 4, -3)), (.76, (-29, -6, 2)), (.86, (-19, -8, 3)), (.94, (-19, -7, 2)), (1.04, (-17, -5, 2)), (1.28, (-9, -2, 0))],
        "Waist": [(.10, (-16, 0, 0)), (.21, (-29, 5, -4)), (.32, (-30, 9, -8)), (.46, (-35, 20, -13)), (.54, (-36, 18, -12)), (.67, (-34, 4, -4)), (.80, (-28, -6, 2)), (.95, (-24, -9, 3)), (1.06, (-20, -7, 2)), (1.30, (-14, -2, 0))],
        "Head": [(.10, (-10, 0, 0)), (.20, (2, 4, 6)), (.32, (8, 6, 20)), (.46, (10, 10, 24)), (.56, (6, 8, 18)), (.72, (2, 0, 2)), (.84, (-4, 2, 0)), (.98, (-12, 4, 0)), (1.12, (-14, 3, 5)), (1.30, (-10, 0, 3))],
        "Shift": [(.08, (0, -.12, .01)), (.20, (0, -.425, .065)), (.245, (0, -.410, .065)), (.34, (.004, -.425, .06)), (.46, (.010, -.435, .045)), (.56, (.006, -.425, .075)), (.68, (.002, -.345, .055)), (.80, (0, -.215, .045)), (.92, (-.004, -.085, .020)), (1.04, (-.004, -.080, .015)), (1.30, (0, -.02, 0))],
        "Knees": [(.09, (.35, 0, 0)), (.20, (.45, 0, 0)), (.60, (.45, 0, 0)), (.95, (.45, 0, 0)), (1.3, (.35, 0, 0))],
        "Jaw": [(.12, (0, 0, 0)), (.42, (.15, 0, 0)), (.56, (.2, 0, 0)), (.72, (.75, 0, 0)), (1.0, (.4, 0, 0)), (1.3, (.12, 0, 0))],
        "LeftStep": [(.06, (.10, .5, 4)), (.18, (.30, 1.55, 10)), (.52, (.30, 1.55, 10)), (.78, (.25, 1.3, 9)), (.97, (.12, .6, 5)), (1.3, (.05, .2, 2))],
        "RightStep": [(.06, (.10, -.4, 6)), (.18, (.20, -1.75, 8)), (.62, (.20, -1.75, 8)), (.84, (.18, -.9, 12)), (1.02, (.16, -.5, 12)), (1.34, (.06, -.1, 6))],
    }
    right = onto([(.10, (1.9, -1.7, -1.8)), (.20, (1.95, -3.1, -2.4)), (.30, (1.75, -3.45, -2.75)), (.40, (1.05, -3.50, -3.55))], (.80, .55, -.60),
                 [(1.03, (.86, -.80, -3.35)), (1.14, (1.25, -.95, -2.5)), (1.36, (1.9, -1.5, -1.4))], ends=(.86, 1.24, .02), low=True)
    left = leaning([(.10, (-1.85, -2.0, -2.2)), (.20, (-1.80, -4.12, -2.95)), (.58, (-1.80, -4.12, -2.95))], [(.70, (-2.2, -2.9, -2.7)), (.84, (-2.3, -1.3, -2.5)), (1.0, (-2.0, -1.0, -2.2)), (1.36, (-1.9, -1.5, -1.4))], .58)
    held(tr, [.10, .13, .16, .20, .24, .28, .32, .36, .40, .43, .46, .50, .54, .58, .62, .66, .70, .74, .78, .82, .86, .90, .94, .99, 1.04, 1.11, 1.18, 1.27, 1.36], left, right,
         ((0, 24), (.20, 26), (.58, 26), (.8, 14), (1.36, 20)), ((0, 24), (.24, 20), (.46, 24), (.7, 20), (.95, 16), (1.36, 22)))
    tr["LeftWrist"] = [(.10, (8, 0, 0)), (.20, (4, 0, 0)), (.58, (4, 0, 0)), (.80, (10, 0, 0)), (1.36, (6, 0, 0))]
    tr["RightWrist"] = [(.10, (4, 0, 0)), (.26, (30, 0, 0)), (.44, (24, 0, 0)), (.62, (10, 0, 0)), (.92, (10, 0, 0)), (1.36, (6, 0, 0))]
    tr["LeftHand"] = [(.10, (.7, 0, 0)), (.18, (1, 0, 0)), (.60, (1, 0, 0)), (.80, (.4, .2, 0)), (1.36, (.25, 0, 0))]
    tr["RightHand"] = [(.12, (.2, .3, 0)), (.30, (0, .9, 0)), (.42, (.05, .8, 0)), (.46, (.75, 0, 0)), (.915, (.75, 0, 0)), (1.0, (.05, .8, 0)), (1.36, (.25, 0, 0))]
    return limb.bake(tr, 1.55, first=.08, hits=(.20, .46, .92))


def dazzled():
    """A flash in the face: he turns away from it and folds up behind his left arm, the elbow in front of his eyes, and the right hand feels for what must be there."""
    d = {"Hips": (-10, -10, 0), "Waist": (-15, -20, 5), "Head": (-24, -36, 10), "Shift": (0, -.085, .05), "Knees": (.45, 0, 0), "Jaw": (.45, 0, 0), "LeftStep": (.2, .5, 6), "RightStep": (.25, -.7, 14),
         "LeftWrist": (10, 0, 0), "RightWrist": (30, 0, 0), "LeftHand": (.45, .1, 0), "RightHand": (0, .9, 0)}
    for s, at, turn in (("Left", DAZZLED_L, 70), ("Right", (2.0, .55, -3.7), 30)):
        d[s + "Shoulder"], d[s + "Elbow"], short = limb.place(s, d["Hips"], d["Waist"], d["Shift"], at, turn)
        if short > .15:
            print("   dazzled, %s: %.2f studs short" % (s, short))
    return d


DAZZLED_L = (1.0, 3.2, -2.6)


def on_knuckles():
    """Down on the knuckles of the right hand, not moving, one ear to where it came from."""
    d = {"Hips": (-43, 4, -4), "Waist": (-36, 13, -5), "Head": (-6, 26, -12), "Shift": (.020, -.222, .03), "Knees": (.62, 0, 0), "Jaw": (0, 0, 0), "LeftStep": (.22, .85, 8), "RightStep": (.20, -.65, 12),
         "RightWrist": (4, 0, 0), "LeftWrist": (12, 0, 0), "RightHand": (1, 0, 0), "LeftHand": (.45, .1, 0)}
    for s, at, turn in (("Left", (-1.82, -3.25, -2.6), 28), ("Right", (1.55, -4.20, -3.55), 26)):
        d[s + "Shoulder"], d[s + "Elbow"], _ = limb.place(s, d["Hips"], d["Waist"], d["Shift"], at, turn)
    return d


def felled():
    """A tree came down on his back (Game/Topples): down on his right fist, head in, the left arm over his neck."""
    d = {"Hips": (-46, -5, 5), "Waist": (-37, -9, 6), "Head": (-38, -8, 6), "Shift": (-.015, -.245, .02), "Knees": (.65, 0, 0), "Jaw": (.6, 0, 0), "LeftStep": (.30, .75, 10), "RightStep": (.25, -.75, 14),
         "RightWrist": (4, 0, 0), "LeftWrist": (20, 0, 0), "RightHand": (1, 0, 0), "LeftHand": (.35, .3, 0)}
    _, at = limb.trunk(d["Hips"], d["Waist"], d["Shift"])
    for s, to, turn in (("Left", at((-.62, 3.2, 1.05)), 60), ("Right", (1.75, -4.42, -3.30), 26)):
        d[s + "Shoulder"], d[s + "Elbow"], short = limb.place(s, d["Hips"], d["Waist"], d["Shift"], to, turn)
        if short > .15: print("   felled, %s: %.2f studs short" % (s, short))
    return d


def on_him(tr, track):
    """A path given on his ribs (as they are at rest) instead of in the room: his fists go where his chest goes."""
    def to(t):
        _, at = limb.trunk(*(limb.value(tr[n], t) for n in ("Hips", "Waist", "Shift")))
        return at(limb.value(track, t))
    return to


def drum():
    """Rears up, chest out, and beats it with cupped hands, eleven times in a second and a quarter, his weight going from one foot to the other."""
    tr = {
        "Hips": [(.10, (-10, 0, 0)), (.30, (5, 0, 0)), (.62, (6, 3, 3)), (.98, (5, -3, -3)), (1.34, (6, 2, 2)), (1.60, (-5, 0, 0))],
        "Waist": [(.12, (-18, 0, 0)), (.34, (13, 0, 0)), (.66, (12, 5, 3)), (1.02, (14, -5, -3)), (1.36, (11, 3, 2)), (1.64, (-11, 0, 0))],
        "Head": [(.12, (-18, 0, 0)), (.36, (14, 0, 0)), (.70, (12, 8, 5)), (1.06, (16, -8, -5)), (1.38, (12, 4, 2)), (1.66, (-9, 0, 0))],
        "Shift": [(.10, (0, -.07, 0)), (.32, (0, .008, .015)), (.62, (.022, -.004, .015)), (.98, (-.022, -.004, .015)), (1.34, (.012, -.004, .01)), (1.62, (0, -.03, 0))],
        "Knees": [(.10, (.45, 0, 0)), (.34, (.3, 0, 0)), (1.6, (.35, 0, 0))],
        "Jaw": [(.12, (0, 0, 0)), (.36, (.75, 0, 0)), (.80, (.55, 0, 0)), (1.1, (.85, 0, 0)), (1.40, (.6, 0, 0)), (1.66, (.1, 0, 0))],
        "LeftStep": [(.12, (.05, .1, 2)), (.32, (.28, .45, 8)), (1.40, (.28, .45, 8)), (1.66, (.05, .1, 2))],
        "RightStep": [(.16, (.05, 0, 4)), (.36, (.28, -.35, 14)), (1.42, (.28, -.35, 14)), (1.68, (.05, 0, 4))],
    }
    on = {"Left": (-.86, 1.42, -1.75), "Right": (.86, 1.30, -1.75)}
    off = {"Left": (-1.75, 1.75, -3.0), "Right": (1.75, 1.65, -3.0)}
    n, first, each, times = 11, .40, .112, [.12, .22, .32]
    track = {s: [(.12, (k * 1.9, .2, -1.3)), (.30, (k * 1.85, 1.8, -2.9))] for s, k in (("Left", -1), ("Right", 1))}
    for i in range(n):
        at = round(first + i * each, 3)
        hits, lifts = ("Left", "Right") if i % 2 == 0 else ("Right", "Left")
        track[hits].append((at, on[hits], 1.5))
        track[lifts].append((at, off[lifts]))
        times += [round(at - .05, 3), at]
    end = first + (n - 1) * each
    for s, k in (("Left", -1), ("Right", 1)):
        track[s] += [(end + .13, (k * 1.8, .9, -2.4)), (end + .30, (k * 1.95, .1, -1.0))]
    held(tr, times + [end + .06, end + .13, end + .21], on_him(tr, track["Left"]), on_him(tr, track["Right"]), ((0, 30), (.3, 34), (end, 34), (end + .3, 26)))
    both(tr, "Wrist", [(.12, (6, 0, 0)), (.34, (14, 0, 0)), (end, (14, 0, 0)), (end + .25, (4, 0, 0))])
    both(tr, "Hand", [(.12, (.4, .1, 0)), (.34, (.45, .1, 0)), (end, (.45, .1, 0)), (end + .25, (.25, 0, 0))])
    return limb.bake(tr, 1.95, first=.10, hits=tuple(round(first + i * each, 3) for i in range(n)))


def bellow():
    """The breath goes in from the knees, one foot steps out, and then it comes out of all of him: neck long, fists low and wide, the head going across the valley."""
    tr = {
        "Hips": [(.14, (-8, 0, 0)), (.40, (-14, -4, -2)), (.60, (-9, 3, 1)), (.95, (-8, 5, 2)), (1.35, (-9, -5, -2)), (1.62, (-8, 0, 0)), (1.90, (-6, 0, 0))],
        "Waist": [(.14, (-10, 0, 0)), (.34, (-20, -5, -2)), (.46, (2, -5, -2)), (.62, (-17, 4, 2)), (1.00, (-14, 8, 3)), (1.40, (-18, -8, -3)), (1.66, (-15, 0, 0)), (1.90, (-9, 0, 0))],
        "Head": [(.14, (-14, 0, 0)), (.36, (-26, 0, 0)), (.50, (-12, -4, 0)), (.64, (26, -14, -4)), (1.02, (21, 4, 3)), (1.44, (24, 20, 7)), (1.68, (2, 6, 0)), (1.90, (-6, 0, 0))],
        "Shift": [(.14, (0, -.035, 0)), (.38, (0, -.085, .015)), (.48, (0, -.060, .03)), (.60, (.004, -.050, -.045)), (1.00, (.016, -.045, -.04)), (1.40, (-.014, -.055, -.045)), (1.66, (0, -.06, -.02)), (1.90, (0, -.02, 0))],
        "Knees": [(.14, (.4, 0, 0)), (.40, (.55, 0, 0)), (1.6, (.5, 0, 0)), (1.9, (.32, 0, 0))],
        "Jaw": [(.14, (0, 0, 0)), (.48, (.05, 0, 0)), (.60, (1, 0, 0)), (.95, (.9, 0, 0)), (1.35, (1, 0, 0)), (1.62, (.45, 0, 0)), (1.90, (.08, 0, 0))],
        "LeftStep": [(.14, (.05, .1, 2)), (.36, (.15, .3, 4)), (.60, (.32, 1.45, 8)), (1.60, (.32, 1.45, 8)), (1.88, (.05, .2, 2))],
        "RightStep": [(.14, (.05, 0, 4)), (.36, (.28, -.55, 16)), (1.64, (.28, -.55, 16)), (1.90, (.05, 0, 4))],
    }
    left = [(.14, (-1.95, -1.3, -1.0)), (.40, (-1.7, -1.9, -2.3)), (.50, (-1.9, -1.3, -1.6)), (.64, (-2.75, -1.35, -.9)), (1.00, (-2.7, -1.15, -.7)), (1.40, (-2.65, -1.4, -1.2)), (1.66, (-2.2, -1.6, -1.4)), (1.88, (-1.95, -1.4, -1.0))]
    right = [(.14, (1.95, -1.3, -.9)), (.40, (1.6, -2.1, -2.0)), (.50, (1.9, -1.3, -1.4)), (.62, (2.6, -1.25, -1.5)), (1.00, (2.55, -1.4, -1.8)), (1.40, (2.65, -1.25, -1.1)), (1.66, (2.2, -1.5, -1.3)), (1.88, (1.95, -1.4, -.9))]
    held(tr, [.14, .22, .31, .40, .45, .50, .56, .62, .70, .80, .90, 1.0, 1.1, 1.2, 1.3, 1.4, 1.53, 1.66, 1.77, 1.88], left, right, ((0, 26), (.6, 40), (1.5, 40), (1.9, 24)))
    both(tr, "Wrist", [(.14, (4, 0, 0)), (.40, (8, 0, 0)), (.60, (-12, 0, 0)), (1.5, (-12, 0, 0)), (1.88, (4, 0, 0))])
    both(tr, "Hand", [(.14, (.3, 0, 0)), (.40, (.7, 0, 0)), (.60, (1, 0, 0)), (1.0, (.85, 0, 0)), (1.35, (1, 0, 0)), (1.88, (.25, 0, 0))])
    return limb.bake(tr, 2.1, first=.12)


def at_(tr, t):
    """The middle between his shoulders at that moment."""
    return limb.trunk(*(limb.value(tr[n], t) for n in ("Hips", "Waist", "Shift")))[1]((0, 2.83, -.02))


GRAB_L, GRAB_R = (1.0, .35, 0), (-1.0, .35, 0)                                      # under both arms
# Where the finisher puts you: { seconds, the middle of your body, where you face, where your head points, where his left and right hand have you }
CAUGHT = [
    (.20, (0, -1.35, -3.3), (0, 0, 1), (0, 1, 0), GRAB_L, GRAB_R, "snap"),
    (.31, (0, -1.50, -3.2), (0, .06, 1), (.03, 1, -.04), GRAB_L, GRAB_R),                # he gets under the weight
    (.45, (0, -.35, -3.3), (0, -.10, 1), (.05, 1, .05), GRAB_L, GRAB_R),
    (.59, (0, 1.75, -3.5), (0, -.14, 1), (.02, 1, .10), GRAB_L, GRAB_R),
    (.72, (0, 3.02, -3.4), (0, -.02, 1), (-.05, 1, .02), GRAB_L, GRAB_R),                # a little too high, and back down into his knees
    (.83, (0, 2.70, -3.4), (0, .05, 1), (-.02, 1, -.05), GRAB_L, GRAB_R),
    (.93, (0, 2.80, -2.80), (0, .02, 1), (.02, 1, 0), GRAB_L, GRAB_R),                    # drawn closer while he breathes in
    (.99, (0, 2.62, -3.70), (0, .10, 1), (0, 1, -.12), GRAB_L, GRAB_R),                  # the roar goes through both of them
    (1.12, (.34, 2.72, -3.62), (.16, .06, 1), (.18, 1, -.06), GRAB_L, GRAB_R),
    (1.25, (-.32, 2.60, -3.70), (-.16, .07, 1), (-.18, 1, -.10), GRAB_L, GRAB_R),
    (1.39, (.30, 2.74, -3.60), (.14, .05, 1), (.15, 1, -.05), GRAB_L, GRAB_R),
    (1.52, (-.16, 2.66, -3.62), (-.05, .05, 1), (-.06, 1, -.04), GRAB_L, GRAB_R),
    (1.68, (0, 2.15, -3.25), (0, .02, 1), (0, 1, -.02), GRAB_L, GRAB_R),                 # down into his knees, for the swing
    (1.80, (0, 4.15, -3.0), (0, -.25, 1), (0, 1, .25), GRAB_L, GRAB_R),
    (1.90, (0, 5.45, -1.95), (0, -.22, 1), (0, 1, .22), GRAB_L, GRAB_R),
    (1.95, (0, 5.55, -1.70), (0, -.10, 1), (0, 1, .10), GRAB_L, GRAB_R),
    (2.04, (0, 2.45, -4.90), (0, .55, 1), (0, 1, -.55), GRAB_L, GRAB_R),               # round his shoulders, not through his head
    (2.10, (0, -3.95, -4.1), (0, .90, .42), (0, .42, -.90), GRAB_L, GRAB_R, "snap"),
    (2.20, (0, -3.72, -4.2), (0, .92, .36), (0, .36, -.92), GRAB_L, GRAB_R),
    (2.34, (0, -4.00, -4.2), (.04, .96, .28), (0, .28, -.96)),
    (3.0, (0, -4.00, -4.2), (.10, .96, .26), (0, .26, -.96)),
]


def finisher():
    """Up from his legs, not from his arms: he gets under the weight, the knees push, the back follows, and the one he has comes up last and a little too
    high. A breath, and the roar. Then once more down into his knees, high over his head, and a step into the throw: hips, back, arms, one after the other."""
    import numpy as np
    tr = {
        "Hips": [(0, (-16, 0, 0)), (.20, (-33, 0, 0)), (.31, (-39, 1, 0)), (.44, (-27, 1, 0)), (.58, (-7, -1, 0)), (.72, (6, -1, 0)), (.83, (1, 0, 0)), (.93, (4, 0, 0)), (.99, (-10, 0, 0)), (1.12, (-8, -5, 3)), (1.25, (-11, 5, -3)), (1.39, (-8, -4, 3)), (1.54, (-8, 1, -1)),
                 (1.68, (-15, 0, 0)), (1.80, (-2, 0, 0)), (1.90, (11, 0, 0)), (1.95, (6, 0, 0)), (2.10, (-43, 0, 0), 1.6), (2.17, (-47, 0, 0)), (2.42, (-44, 1, 0)), (2.68, (-33, 2, 0)), (3.0, (-17, 0, 0))],
        "Waist": [(0, (-22, 0, 0)), (.20, (-33, 0, 0)), (.33, (-35, 0, 0)), (.47, (-34, 0, 0)), (.61, (-15, 0, 0)), (.75, (9, 0, 0)), (.85, (3, 0, 0)), (.94, (13, 0, 0)), (1.00, (-21, 0, 0)), (1.14, (-16, -9, 3)), (1.27, (-22, 9, -3)), (1.41, (-15, -8, 3)), (1.56, (-13, 2, 0)),
                  (1.70, (-18, 0, 0)), (1.83, (6, 0, 0)), (1.92, (23, 0, 0)), (1.97, (20, 0, 0)), (2.10, (-38, 0, 0), 1.7), (2.18, (-45, 0, 0)), (2.32, (-41, 0, 0)), (2.50, (-44, 2, 0)), (2.74, (-35, -3, 0)), (3.0, (-27, 0, 0))],
        "Head": [(0, (4, 0, 0)), (.20, (2, 0, 0)), (.31, (-4, 0, 0)), (.46, (6, 0, 2)), (.60, (6, 0, 4)), (.74, (-6, 0, 7)), (.85, (-9, 0, 8)), (.94, (-14, 0, 2)), (1.01, (24, 0, 0)), (1.15, (18, -8, 6)), (1.29, (25, 8, -6)), (1.43, (18, -7, 5)), (1.58, (13, 1, -1)),
                 (1.72, (2, 0, 0)), (1.92, (14, 0, 0)), (2.02, (8, 0, 0)), (2.10, (-16, 0, 0)), (2.18, (-34, 0, 0)), (2.45, (-30, 0, 5)), (2.8, (-26, 0, 9)), (3.0, (-24, 0, 8))],
        "Shift": [(0, (0, -.06, 0)), (.20, (0, -.195, .01)), (.31, (0, -.235, .03)), (.44, (0, -.130, .02)), (.58, (0, -.020, .01)), (.70, (0, .014, 0)), (.83, (0, -.034, .01)), (.93, (0, -.006, .035)), (.99, (0, -.030, -.03)), (1.12, (.028, -.022, -.025)), (1.25, (-.028, -.042, -.035)), (1.39, (.024, -.022, -.025)), (1.54, (-.006, -.032, -.01)),
                  (1.68, (0, -.115, .02)), (1.80, (0, -.030, .035)), (1.90, (0, .026, .045)), (1.96, (0, .0, .025)), (2.10, (0, -.235, -.02), 1.7), (2.17, (0, -.262, -.02)), (2.42, (0, -.245, -.02)), (2.68, (0, -.165, -.01)), (3.0, (0, -.060, 0))],
        "Knees": [(0, (.4, 0, 0)), (.20, (.6, 0, 0)), (.44, (.6, 0, 0)), (.72, (.35, 0, 0)), (1.68, (.5, 0, 0)), (1.92, (.3, 0, 0)), (2.10, (.65, 0, 0)), (2.6, (.65, 0, 0)), (3.0, (.4, 0, 0))],
        "Jaw": [(0, (.5, 0, 0)), (.20, (.2, 0, 0)), (.44, (.25, 0, 0)), (.66, (.1, 0, 0)), (.90, (0, 0, 0)), (.99, (1, 0, 0)), (1.25, (.92, 0, 0)), (1.54, (1, 0, 0)), (1.70, (.35, 0, 0)), (1.92, (.5, 0, 0)), (2.10, (.95, 0, 0)), (2.45, (.35, 0, 0)), (3.0, (.18, 0, 0))],
        "LeftStep": [(0, (.10, .9, 4)), (.16, (.15, 1.2, 6)), (.50, (.15, 1.2, 6)), (.68, (.15, .55, 6)), (1.84, (.15, .55, 6)), (2.03, (.35, 1.7, 8)), (2.72, (.35, 1.7, 8)), (2.95, (.2, .7, 6))],
        "RightStep": [(0, (.10, -.3, 8)), (.16, (.20, -.55, 12)), (1.70, (.20, -.55, 12)), (1.86, (.25, -1.15, 16)), (3.0, (.25, -1.15, 16))],
    }
    mid, head = [(k[0], k[1]) for k in CAUGHT], [(k[0], k[3]) for k in CAUGHT]
    def on(s):                                                                         # his hands where they have you. Afterwards the fists hold him up, one on each side
        rest = [(2.34, (s * 1.25, -4.15, -3.75)), (2.68 if s < 0 else 2.60, (s * 1.35, -4.22, -3.45)), (3.0, (s * 1.95, -2.3 - .3 * s, -2.4))]
        def to(t):
            if t >= 2.22:
                last = np.array(limb.value(mid, 2.20)) + (s, .05, -.33)
                k = min(1, (t - 2.22) / .12)
                return last * (1 - k) + np.array(limb.value(rest, max(t, 2.34))) * k
            up = np.array(limb.value(head, max(t, .20)))
            return np.array(limb.value(mid, max(t, .20))) + np.array((s, 0, 0)) + up / np.linalg.norm(up) * .35 + (np.array((0, .5, .3)) * (1 - t / .20) if t < .20 else 0)
        return to
    held(tr, [0, .08, .14, .20, .26, .31, .38, .45, .52, .59, .66, .72, .78, .83, .88, .93, .96, .99, 1.05, 1.12, 1.19, 1.25, 1.32, 1.39, 1.46, 1.52, 1.60, 1.68, 1.74, 1.80, 1.86, 1.92, 1.95, 1.975, 1.995, 2.02, 2.04, 2.05, 2.06, 2.073, 2.085, 2.10, 2.15, 2.20, 2.27, 2.34, 2.42, 2.5, 2.6, 2.7, 2.8, 2.9, 3.0],
         on(-1), on(1), ((0, 30), (1.6, 34), (1.95, 40), (2.10, 24), (3, 24)))
    both(tr, "Wrist", [(0, (10, 0, 0)), (.20, (0, 0, 0)), (2.2, (0, 0, 0)), (2.40, (6, 0, 0)), (3.0, (6, 0, 0))])
    both(tr, "Hand", [(0, (0, .8, 0)), (.12, (.05, .7, 0)), (.20, (.60, .1, 0)), (.72, (.65, 0, 0)), (1.9, (.75, 0, 0)), (2.10, (.65, .1, 0)), (2.24, (.3, .2, 0)), (2.40, (1, 0, 0)), (2.7, (1, 0, 0)), (3.0, (.45, 0, 0))])
    return limb.bake(tr, 3.0, first=0, last=0, hits=(.20, .99, 2.10), ends=False)


SPEC = {
    "pace": .95, "runs": (.55, 1.4), "stride": (4.6, .30), "stance": .42, "lift": (.06, .12), "crouch": .045, "hunch": 9, "runLean": 13, "bob": 0, "sway": .062, "ball": .92, "flick": .8,
    "heft": {"drop": .024, "surge": .008, "chest": 3.0, "roll": 2.4, "head": .9, "arm": 3.0, "lag": .16, "idle": 3.0},
    "hipTurn": 10, "chestTurn": 7, "hipRoll": 5.5, "kneeOut": .30, "wide": 1.0, "breath": (.22, 3.6), "headPitch": 0, "headLoose": .10, "grip": .22, "rock": 1.0,
    "arms": {"shoulder": (4, 6, 8), "elbow": (-6, 0, 0), "wrist": (4, 0, 0), "hang": .85, "walk": 17, "run": 25, "pump": 3},
    "habit": {"every": (1.8, 4.8), "turn": 32, "nod": 7, "tilt": 5, "speed": 3.0},
    "jaw": {"shut": -1.5, "wide": 33, "rest": 0, "pant": .07},
    "hang": {"Beard": ("Head", .45, 1.6, 4), "ManeFront": ("UpperTorso", .40, 1.2, 3), "ManeBack": ("UpperTorso", .12, .9, 2), "LeftMane": ("UpperTorso", .30, 1.2, 3), "RightMane": ("UpperTorso", .30, 1.2, 3),
             "ShirtFront": ("LowerTorso", .45, 1.4, 4), "ShirtBack": ("LowerTorso", .45, 1.4, 4), "LeftFur": ("LowerTorso", .40, 1.3, 4), "RightFur": ("LowerTorso", .40, 1.3, 4)},
    # a flare in the face: one arm across his eyes, the other one feeling for you
    "Stunned": dazzled(),
    "Poses": {
        # between two trees, not moving, looking at you from under his brow
        "Still": {"rooted": True, "Hips": (0, 0, 0), "Waist": (-7, 0, 0), "Head": (-9, 0, 3), "Jaw": (0, 0, 0), "LeftShoulder": (4, 0, 3), "RightShoulder": (4, 0, 3), "LeftElbow": (10, 0, 0), "RightElbow": (10, 0, 0), "LeftHand": (.35, 0, 0), "RightHand": (.35, 0, 0)},
        "Loom": dict(pair((34, 0, 8), (30, 0, 0)), Hips=(-9, 0, 0), Waist=(-20, 6, 0), Head=(-2, 0, 8), Shift=(0, -.04, 0), Jaw=(.45, 0, 0), LeftHand=(.15, .6, 0), RightHand=(.15, .6, 0)),
        "Lunge": dict(pair((84, 0, 22), (24, 0, 0), (24, 0, 0)), Hips=(-14, 0, 0), Waist=(-20, 0, 0), Head=(16, 0, 5), Shift=(0, -.05, .06), Jaw=(1, 0, 0), **OPEN),
        # leans out from behind a trunk, one hand on it
        "Peek": {"Hips": (0, 0, -7), "Waist": (-8, -8, -14), "Head": (-6, 14, -10), "Shift": (-.03, -.03, 0), "Jaw": (0, 0, 0), "LeftShoulder": (86, 0, 26), "LeftElbow": (52, 0, 0), "LeftWrist": (28, 0, 0), "LeftHand": (.1, .5, 0), "RightShoulder": (4, 0, 6), "RightElbow": (14, 0, 0)},
        # down on his knuckles to listen
        "Listen": on_knuckles(),
        # under a tree that came down on him. Meant instead of Stunned, for as long as that stun lasts
        "Felled": felled(),
        # up to the thighs in water: the arms stay clear of it, the legs do the rest (only arms and head, so he walks on under it)
        "Wade": {"LeftShoulder": (13, 0, 23), "RightShoulder": (5, 0, 25), "LeftElbow": (44, 0, 0), "RightElbow": (52, 0, 0), "LeftWrist": (8, 0, 0), "RightWrist": (4, 0, 0), "LeftHand": (.25, .4, 0), "RightHand": (.3, .3, 0), "Head": (-14, 0, 2)},
        # walking away, he looks back once
        "Back": {"Hips": (0, -6, 0), "Waist": (-6, -30, 0), "Head": (-6, -52, 0), "Jaw": (0, 0, 0)},
        # something heavy over his head
        "Aloft": dict(pair((164, 0, 8), (38, 0, 0), (30, 0, 0)), Hips=(6, 0, 0), Waist=(12, 0, 0), Head=(8, 0, 0), Jaw=(.8, 0, 0), LeftHand=(.25, .3, 0), RightHand=(.25, .3, 0)),
    },
    "Acts": {
        # both fists together, up over one shoulder and down like a hammer. Slow, and nobody stops it once it falls. It lands at .533 (Shared/Swings)
        "Swing": {"low": 8, "long": 1.75, "blendOut": .40, "hit": .533, "keys": hammer()},
        # rears up with both fists over his head, and down with everything he has. The ground shakes at .70 (Ability.Windup says how fast it is played)
        "Slam": {"long": 1.95, "blendIn": .1, "blendOut": .45, "hit": .70, "keys": ground_slam()},
        # his second ability. The five moments are SNIFF above, for whoever has something to time by them
        "Sniff": {"long": 1.55, "blendIn": .1, "blendOut": .3, "stand": 1, **SNIFF, "keys": sniff()},
        # rips somebody out of a hiding place. The moments are PULL above
        "Pull": {"long": 1.55, "blendIn": .1, "blendOut": .3, "stand": 1, **PULL, "keys": pull()},
        # the same from under a bed, out of a log, a hole
        "PullLow": {"long": 1.55, "blendIn": .1, "blendOut": .3, "stand": 1, **PULL, "keys": pull_low()},
        # draws a breath from his knees, and lets the whole valley have it
        "Bellow": {"long": 2.1, "blendIn": .1, "blendOut": .4, "keys": bellow()},
        # beats his chest with open hands, like the big males do
        "Beat": {"long": 1.95, "blendIn": .1, "blendOut": .4, "keys": drum()},
        # bends down for whatever lies there, and throws it: an oil drum, a wheel, a rock
        "Hurl": {"long": 2.2, "blendIn": .12, "blendOut": .45, "hit": 1.34, "keys": [
            (0, {}),
            (.42, dict(pair((66, 0, 4), (18, 0, 0), (10, 0, 0)), Hips=(-38, 0, 0), Waist=(-36, 0, 0), Head=(34, 0, 0), Shift=(0, -.18, .05), Knees=(.6, 0, 0), Jaw=(.1, 0, 0), LeftHand=(.25, .4, 0), RightHand=(.25, .4, 0))),
            (.92, dict(pair((166, 0, 8), (40, 0, 0), (30, 0, 0)), Hips=(8, 0, 0), Waist=(16, 0, 0), Head=(4, 0, 0), Shift=(0, 0, .02), Jaw=(.6, 0, 0), LeftHand=(.25, .3, 0), RightHand=(.25, .3, 0))),
            (1.16, dict(pair((178, 0, 8), (62, 0, 0), (34, 0, 0)), Hips=(12, 0, 0), Waist=(24, 0, 0), Head=(2, 0, 0), Shift=(0, -.02, .05), Jaw=(.8, 0, 0), LeftHand=(.25, .3, 0), RightHand=(.25, .3, 0), LeftStep=(.1, .2, 0))),
            (1.34, dict(pair((96, 0, 6), (6, 0, 0), (-6, 0, 0)), Hips=(-16, 0, 0), Waist=(-28, 0, 0), Head=(26, 0, 0), Shift=(0, -.06, -.07), Jaw=(1, 0, 0), LeftHand=(0, .7, 0), RightHand=(0, .7, 0), LeftStep=(.1, 1.5, 0)), "snap"),
            (1.56, dict(pair((58, 0, 8), (14, 0, 0)), Hips=(-20, 0, 0), Waist=(-34, 0, 0), Head=(30, 0, 0), Shift=(0, -.08, -.07), Jaw=(.7, 0, 0), LeftHand=(.1, .5, 0), RightHand=(.1, .5, 0), LeftStep=(.1, 1.5, 0))),
            (2.2, {}),
        ]},
    },
    # Both hands under your arms. Up until your face is in front of his, one roar you can feel, over his head, and down.
    "Kill": finisher(),
    "Victim": {"near": 3.6, "limp": 2.1, "long": 3.0, "ends": "still", "fight": (70, 40, 52), "loose": (12, 62, 16), "keys": CAUGHT},
}

import smash                                                                                  # what somebody pulled down in his way: ../tools/smash.py. He needs one blow
SPEC["Acts"]["Smash"] = smash.act(smash.body("Bigfoot"), smash.rest(SPEC), 3.6, wide=.62, bow=.9, heavy=True)
