"""What the player who is Bigfoot sees: two very long arms in brown fur, grey leather hands, and nothing else of him. tools/hands.py explains the numbers."""


def both(x, y, z, fx, fy, fz, nx, ny, nz, grip=.12, fan=.3, more=None):
    """The same hand on both sides, as he mostly uses them."""
    out = {"Left": (-x, y, z, -fx, fy, fz, -nx, ny, nz, grip, fan), "Right": (x, y, z, fx, fy, fz, nx, ny, nz, grip, fan)}
    out.update(more or {})
    return out


def turned(cam):
    import numpy as np
    a, b, c = (np.radians(q) for q in cam[:3])
    X = np.array([[1, 0, 0], [0, np.cos(a), -np.sin(a)], [0, np.sin(a), np.cos(a)]])
    Y = np.array([[np.cos(b), 0, np.sin(b)], [0, 1, 0], [-np.sin(b), 0, np.cos(b)]])
    return X @ Y @ np.array([[np.cos(c), -np.sin(c), 0], [np.sin(c), np.cos(c), 0], [0, 0, 1]])


def grounded(cam, x, ahead, high=.80, inward=.12, grip=1):
    """A fist that stands on the ground while the view goes where it wants: x to the right and ahead of where his eyes are when he stands."""
    R = turned(cam).T
    s = -1 if x < 0 else 1
    at = R @ (x - cam[3], high - HEIGHT - cam[4], -ahead - cam[5])
    way, back = R @ (-inward * s, -1, -.22), R @ (.10 * s, .22, -1)
    return tuple(round(float(q), 3) for q in (*at, *way, *back)) + (grip, 0)


def fists(cam, x=1.0, ahead=1.75, **o):
    return {"Left": grounded(cam, -x, ahead - .12, **o), "Right": grounded(cam, x, ahead + .12, **o), "Cam": cam}


def scent(cam, grip=1, high=.80):
    """His right hand carries him, the left one hangs, just outside the picture."""
    return {"Right": grounded(cam, 1.30, 2.35, high=high, grip=grip), "Left": (-1.62, -2.05, -1.75, .15, -.75, -.62, -.75, .30, -.58, .4, .1), "Cam": cam}


HEIGHT = 8.6
HOLD = dict(fx=-.30, fy=.12, fz=-1, nx=.95, ny=.30, nz=-.10, grip=.62, fan=.25)       # round somebody's ribs


def hold(x, y, z, cam):
    return both(x, y, z, **HOLD, more={"Cam": cam})


def beat(k):
    """His fists on his chest: one comes in while the other goes out."""
    near, far = (.42, -.98, -.98, -.80, .25, -.55, .20, .45, -.88, 1, 0), (.86, -.72, -1.62, -.62, .35, -.70, .30, .40, -.87, 1, 0)
    a, b = (near, far) if k else (far, near)
    left = tuple(q * s for q, s in zip(a, (-1, 1, 1, -1, 1, 1, -1, 1, 1, 1, 1)))
    s = 1 if k else -1
    return {"Left": left, "Right": b, "Cam": (9, 1.6 * s, 1.8 * s, 0, .10, 0)}


def aimed(t, low):
    """While he drags somebody out the game turns the camera down to them (Client/Drag, aim), never lower than 4.5 studs under his eyes. Degrees."""
    import numpy as np
    import limb, moves
    up, ahead = (HEIGHT - limb.G) * moves.SIZE, AHEAD * moves.SIZE
    at = moves.hider(min(max(t, 0), moves.PULL["hit"]), low)((0, 1, 0) if not low else (0, 0, 0)) * moves.SIZE
    k = min(max(t / moves.PULL["brace"], 0), 1)
    return -float(np.degrees(np.arctan2(min(up - at[1] - (1 if low else 0), 4.5), -at[2] - ahead))) * k * k * (3 - 2 * k)


def eyes(t, cam, low):
    """How the camera is turned then, and where it is, from the middle of his body."""
    import limb
    return turned((aimed(t, low), 0, 0)) @ turned(cam), (cam[3], HEIGHT - limb.G + cam[4], cam[5] - AHEAD)


def track(keys, t):
    import limb
    n, out = len(keys[0][1]), []
    for i in range(0, n, 3):
        out += limb.value([(k[0], (tuple(k[1][i:i + 3]) + (0, 0, 0))[:3]) for k in keys], t)
    return tuple(float(q) for q in out[:n])


def dragging(low):
    """Pull and PullLow through his own eyes. While a hand holds something it is where his body has it (moves.py): the right one on their shoulder, the left one on the thing or on the ground."""
    import numpy as np
    import limb, moves
    unit = lambda v: np.array(v, float) / np.linalg.norm(v)
    if low:
        cam = [(.08, (-2, 0, 0, 0, -1.0, .1)), (.20, (0, -3, -3, 0, -3.9, .1)), (.32, (0, -2, -8, .05, -4.1, 0)), (.46, (-2, 6, -9, .10, -4.25, -.2)), (.56, (-1, 5, -6, .10, -4.1, .2)), (.72, (3, -3, 2, 0, -2.6, .55)), (.92, (3, -5, 3, 0, -1.0, .2)), (1.08, (-3, -2, 2, 0, -.6, .1)), (1.30, (0, 0, 0, 0, -.15, 0))]
        spot, ends, put = (.80, .55, -.60), (.86, 1.24, .02), (-1.80, -4.12, -2.95)
        point, face, lay, grip = (-.12, -1, -.22), (-.10, .22, -1), (-.1, -.55, -1), (1, 0)
    else:
        cam = [(.08, (-1, 0, 0, 0, -.12, 0)), (.20, (2, -4, -2, -.10, -.45, -.10)), (.42, (3, 6, -7, .15, -1.05, -.35)), (.48, (2, 6, -7, .15, -1.10, -.35)), (.60, (3, 5, -5, .10, -1.15, .05)), (.76, (6, -5, 3, 0, -.80, .45)), (.92, (3, -6, 3, 0, -.65, .15)), (1.08, (-3, -3, 2, 0, -.45, .10)), (1.30, (0, 0, 0, 0, -.12, 0))]
        spot, ends, put = (.86, 1.24, .02), (.86, 1.24, .02), (-1.85, .60, -3.75)
        point, face, lay, grip = (.10, .90, -.35), (-.15, .35, .95), (-.12, -.62, -.95), (.18, .8)
    def seen(palm, way, back, t, g):
        R, eye = eyes(t, track(cam, t), low)
        d = unit(way)
        return (*(R.T @ (np.array(palm, float) - d * limb.PALM - eye)), *(R.T @ d), *(R.T @ unit(back)), *g)
    def right(t):
        e, _, up = moves.gone(t)
        over = up if low else 1
        close = min(max((t - .425) / .04, 0), 1)
        return seen(moves.hider(t, low)(np.array(spot) + (np.array(ends) - spot) * e), np.array(lay) + ((-.02, -.10, .05) if low else (0, 0, 0)) * np.array(over), (.45, .85, -.25), t, (.05 + .68 * close, .8 * (1 - close)))
    def left(t):
        return seen(np.array(put) - (0, 0, moves.STEP / moves.SIZE * moves.gone(t)[0]), point, face, t, grip)
    let, rest = .56, both(1.20, -1.20, -2.10, -.18, -.50, -.85, .62, .52, -.55, .30, .15)
    R = [(.08, (1.30, -1.30, -1.85, -.2, -.45, -.88, .65, .55, -.5, .3, .3)), (.20, (1.50, -1.15, -1.55, -.25, 0, -.97, .75, .60, -.10, .08, .8)), (.33, (1.38, -1.08, -1.85, -.18, 0, -1, .78, .60, 0, 0, 1))]
    R += [(q, right(q)) for q in (.43, .46, .50, .54, .58, .62, .66, .70, .74, .78, .82, .87, .92)] + [(1.02, (.95, -.95, -2.45, -.10, -.02, -1, .80, .60, 0, .05, .8)), (1.24, rest["Right"])]
    L = [(.08, (-1.30, -1.05, -2.10, .1, -.2, -.97, -.6, .75, -.2, .3, .3))] + [(q, left(q)) for q in (.20, .26, .32, .38, .43, .46, .50, let)]
    L += [(.74, (-1.50, -.80, -1.95, .10, -.20, -.95, -.60, .70, -.20, .30, .3)), (.95, (-1.35, -1.00, -2.10, .10, -.30, -.95, -.60, .70, -.25, .25, .3)), (1.24, rest["Left"])]
    r3 = lambda v: tuple(round(float(q), 3) for q in v)
    times = sorted({k[0] for k in R + L + cam if k[0] <= 1.30})
    return [(0, {})] + [(q, {"Left": r3(track(L, q)), "Right": r3(track(R, q)), "Cam": r3(track(cam, q))}) for q in times] + [(1.55, {})]


AHEAD = 1.5
VIEW = {
    "Eye": (0, 4.14, -.98),                 # in the body: from the root part
    "Height": HEIGHT, "Ahead": AHEAD,            # where the camera is in the game: above the ground, and in front of the root part
    "Pole": (1.25, -.75, .25),              # his elbows go out to the sides, like a gorilla's
    "Keep": ("LeftArmFur", "RightArmFur"),
    "Lets": 2.10,                           # when his hands let go
    "Glow": (190, 180, 160, .75, 11),
    "Call": {"Roar": "Bellow"},             # the game asks for a roar
    # long, heavy, even steps: the picture sinks on every one of them
    "Walk": {"swing": .30, "lift": .08, "side": .20, "bob": .15, "roll": 1.5, "stride": (4.6, .30)},
    "Rest": {**both(1.30, -1.46, -1.98, -.18, -.62, -.78, .62, .42, -.66, .22, .15), "Cam": (0, 0, 0, 0, 0, 0)},
    "Run": {**both(1.34, -1.28, -2.15, -.22, -.30, -.94, .66, .60, -.40, .72, .05), "Cam": (-5, 0, 0, 0, -.40, 0)},
    # one arm across his eyes, the other one feeling for you
    "Stunned": {"Left": (-.30, -.12, -1.30, .90, .30, -.25, -.20, .30, -.93, .20, .4), "Right": (.95, -.55, -2.90, -.15, .10, -1, .30, .95, .05, .05, 1), "Cam": (-14, 14, 10, 0, -.60, .5)},
    "Acts": {
        "Swing": {"long": 1.70, "blendOut": .45, "keys": [
            (0, {}),
            (.17, {"Left": (-.62, -.72, -1.75, .60, .30, -.74, -.60, .55, .55, .9, 0), "Right": (.92, -.55, -1.80, -.45, .35, -.80, .70, .55, .30, .9, 0), "Cam": (3, -4, -2, 0, -.10, .10)}),
            (.29, {"Left": (-.10, .78, -1.55, .45, .60, -.50, -.75, .20, .55, 1, 0), "Right": (.62, .82, -1.45, -.45, .60, -.50, .75, .20, .55, 1, 0), "Cam": (8, -6, -4, 0, .15, .25)}),
            (.38, {"Left": (-.05, .98, -1.40, .45, .70, -.35, -.75, .15, .60, 1, 0), "Right": (.68, 1.02, -1.30, -.45, .70, -.35, .75, .15, .60, 1, 0), "Cam": (11, -7, -5, 0, .22, .35)}),
            (.533, {"Left": (-.56, -.62, -2.00, .42, -.20, -.88, -.45, .86, -.22, 1, 0), "Right": (.50, -.58, -2.03, -.42, -.20, -.88, .45, .86, -.22, 1, 0), "Cam": (-24, 2, 2, 0, -1.6, -.8)}, "snap"),
            (.63, {"Left": (-.60, -1.00, -1.92, .36, -.42, -.83, -.45, .80, -.38, 1, 0), "Right": (.54, -.94, -1.96, -.36, -.42, -.83, .45, .80, -.38, 1, 0), "Cam": (-30, 3, 3, .05, -2.2, -.9)}),
            (.90, {"Left": (-.72, -1.08, -1.88, .28, -.50, -.82, -.50, .74, -.42, .9, 0), "Right": (.72, -1.00, -1.95, -.28, -.50, -.82, .50, .74, -.42, .9, 0), "Cam": (-26, 2, 2, .05, -2.0, -.8)}),
            (1.24, {"Left": (-1.0, -1.18, -1.90, .20, -.60, -.78, -.60, .52, -.60, .5, .1), "Right": (1.02, -1.10, -1.98, -.20, -.58, -.79, .60, .52, -.60, .4, .1), "Cam": (-11, -1, -1, 0, -.9, -.3)}),
            (1.70, {}),
        ]},
        # gathers himself, both fists up, and down on the ground
        "Slam": {"long": 1.95, "blendIn": .10, "blendOut": .5, "keys": [
            (0, {}),
            (.17, {**both(1.02, -1.22, -1.80, -.25, -.45, -.85, .60, .55, -.55, .9, 0), "Cam": (-7, 0, 0, 0, -.55, .1)}),
            (.38, {**both(.66, .62, -1.90, -.35, .70, -.45, .55, .30, .75, 1, 0), "Cam": (12, 0, 1, 0, .25, .3)}),
            (.55, {**both(.62, .95, -1.75, -.35, .75, -.30, .55, .20, .80, 1, 0), "Cam": (17, 0, 1, 0, .38, .45)}),
            (.70, fists((-39, 0, 0, 0, -5.0, -.7)), "snap"),
            (.79, fists((-43, 0, 2, 0, -5.25, -.7))),
            (.96, fists((-40, 0, 1, 0, -5.15, -.7))),
            (1.10, fists((-33, 0, -1, 0, -4.4, -.6), high=1.15)),
            (1.38, {**both(1.10, -1.25, -1.95, -.18, -.60, -.78, .62, .44, -.64, .5, .1), "Cam": (-13, 0, -1, 0, -1.5, -.2)}),
            (1.95, {}),
        ]},
        # on a scent: the ground comes near, one hand stands on it, the nose goes from one side to the other. The moments are those of SNIFF in moves.py
        "Sniff": {"long": 1.55, "blendIn": .10, "blendOut": .35, "keys": [
            (0, {}),
            (.17, {"Right": (1.25, -1.10, -2.30, -.10, -.80, -.60, .35, .55, -.75, .9, 0), "Left": (-1.45, -1.70, -1.75, .10, -.70, -.70, -.70, .35, -.60, .4, .1), "Cam": (-16, 4, -1, 0, -2.0, -.3)}),
            (.32, scent((-33, 10, -3, 0, -4.80, -.7))),
            (.39, scent((-35, 12, -3, 0, -5.00, -.7))),
            (.52, scent((-29, 12, -3, 0, -4.75, -.75))),
            (.61, scent((-34, 1, 0, 0, -4.98, -.75))),
            (.72, scent((-32, -10, 3, 0, -4.88, -.75))),
            (.82, scent((-27, -12, 3, 0, -4.72, -.75))),
            (.985, scent((-4, -2, 1, 0, -4.30, -.7))),
            (1.12, {"Right": (1.45, -1.75, -2.10, -.10, -.70, -.70, .50, .50, -.70, .7, 0), "Left": (-1.50, -1.85, -1.80, .12, -.70, -.68, -.70, .40, -.60, .4, .1), "Cam": (1, 0, 0, 0, -2.9, -.4)}),
            (1.32, {**both(1.36, -1.60, -1.95, -.18, -.62, -.78, .62, .42, -.66, .3, .15), "Cam": (0, 0, 0, 0, -.9, -.1)}),
            (1.55, {}),
        ]},
        # his arms go wide, the view goes up, and everything trembles
        "Bellow": {"long": 2.1, "blendIn": .08, "blendOut": .45, "keys": [
            (0, {}),
            (.38, {**both(1.10, -1.55, -1.75, -.2, -.75, -.62, .6, .4, -.7, .7, .1), "Cam": (-14, 1, 0, 0, -.75, 0)}),
            (.50, {**both(1.35, -1.35, -1.70, 0, -.55, -.83, .7, .5, -.5, .7, .1), "Cam": (-6, 2, 0, 0, -.55, .15)}),
            (.62, {**both(1.86, -1.02, -1.85, .32, -.05, -.95, .72, .66, .20, 1, 0), "Cam": (10, 6, 3, 0, -.25, -.30)}),
            (1.00, {**both(1.90, -.98, -1.80, .32, 0, -.95, .72, .66, .22, .85, 0), "Cam": (8, -2, -1, .05, -.22, -.25)}),
            (1.42, {**both(1.86, -1.04, -1.85, .32, -.05, -.95, .72, .66, .20, 1, 0), "Cam": (10, -9, -3, -.05, -.26, -.30)}),
            (1.68, {**both(1.45, -1.30, -1.92, 0, -.35, -.93, .65, .58, -.35, .5, .1), "Cam": (1, -3, 0, 0, -.25, 0)}),
            (2.1, {}),
        ]},
        "Beat": {"long": 1.95, "blendIn": .10, "blendOut": .4, "keys": [(0, {}), (.16, {"Cam": (-7, 0, 0, 0, -.35, 0), **both(1.15, -1.30, -1.75, -.2, -.5, -.8, .6, .5, -.6, .5, 0)}), (.31, {**both(1.0, -.62, -1.70, -.55, .40, -.70, .30, .40, -.87, 1, 0), "Cam": (7, 0, 0, 0, .10, 0)})]
                 + [(round(.40 + i * .112, 3), beat(i % 2 == 0)) for i in range(11)] + [(1.95, {})]},
        # somebody is dragged out of where they hid: at chest height, and from under something
        "Pull": {"long": 1.55, "blendIn": .10, "blendOut": .35, "keys": dragging(False)},
        "PullLow": {"long": 1.55, "blendIn": .10, "blendOut": .35, "keys": dragging(True)},
        # something heavy: down for it, over his head, and away
        "Hurl": {"long": 2.2, "blendIn": .12, "blendOut": .45, "keys": [
            (0, {}),
            (.42, {**both(.95, -.80, -2.35, -.25, -.35, -.90, .92, .20, -.30, .35, .6), "Cam": (-32, 0, 0, 0, -2.6, -.4)}),
            (.92, {**both(.95, .82, -1.95, -.25, .85, -.45, .92, .10, .35, .35, .6), "Cam": (9, 0, 0, 0, .25, .2)}),
            (1.16, {**both(.92, 1.10, -1.55, -.25, .90, -.10, .92, .10, .35, .35, .6), "Cam": (14, 0, 0, 0, .35, .5)}),
            (1.34, {**both(.80, .10, -2.95, -.15, .10, -1, .80, .60, .05, .05, 1), "Cam": (-7, 0, 0, 0, -.40, -.7)}, "snap"),
            (1.56, {**both(.95, -.80, -2.55, -.15, -.45, -.88, .75, .60, -.30, .10, .8), "Cam": (-13, 0, 0, 0, -.60, -.6)}),
            (2.2, {}),
        ]},
    },
    # up by the ribs until you look each other in the eye, a breath, the roar, high over his head, and into the ground
    "Kill": [
        (0, {**both(.85, -.72, -2.5, -.15, .05, -1, .85, .50, 0, .05, 1), "Cam": (-14, 0, 0, 0, -.9, -.5)}),
        (.20, hold(.62, -.66, -2.55, (-18, 0, 0, 0, -1.1, -.5)), "snap"),
        (.31, hold(.62, -.70, -2.50, (-21, 1, 0, 0, -1.55, -.55))),
        (.50, hold(.62, -.60, -2.50, (-9, 1, 0, 0, -.75, -.30))),
        (.72, hold(.62, -.47, -2.60, (5, 0, 1, 0, .10, .10))),
        (.86, hold(.62, -.50, -2.36, (0, 0, 5, 0, -.05, 0))),
        (.94, hold(.62, -.47, -2.36, (4, 0, 2, 0, .02, .12))),
        (1.00, hold(.62, -.54, -2.50, (-7, 0, 0, 0, -.14, -.35)), "snap"),
        (1.22, hold(.62, -.50, -2.46, (-4, 3, 2, 0, -.08, -.32))),
        (1.52, hold(.62, -.54, -2.50, (-5, -3, -2, 0, -.10, -.32))),
        (1.68, hold(.64, -.60, -2.30, (-11, 0, 0, 0, -.60, -.10))),
        (1.91, hold(.66, 1.12, -1.74, (19, 0, 0, 0, .32, .45))),
        (1.97, hold(.66, 1.20, -1.66, (22, 0, 0, 0, .30, .50))),
        (2.10, hold(.66, -.35, -2.75, (-46, 0, 0, 0, -4.0, -1.0)), "snap"),
        (2.18, hold(.66, -.42, -2.70, (-50, 0, 1, 0, -4.3, -1.05))),
        (2.42, {**both(.72, -.36, -2.65, -.25, -.30, -.92, .70, .70, -.15, .10, .8), "Cam": (-42, 0, 2, 0, -3.8, -.9)}),
        (3.0, {**both(1.05, -1.0, -2.0, -.18, -.55, -.80, .62, .46, -.62, .22, .2), "Cam": (-16, 0, 0, 0, -.8, 0)}),
    ],
    "Shots": ["Swing:.24", "Swing:.4", "Swing:.56", "Slam:.54", "Slam:.7", "Bellow:.6", "Beat:.37", "Beat:.49", "Hurl:1.0", "Hurl:1.34"], "Ground": (.05, .055, .035),
}

import smash_view, moves                  # what somebody pulled down in his way: ../tools/smash_view.py
VIEW["Acts"]["Smash"] = smash_view.act(VIEW, moves.SPEC["Acts"]["Smash"], 3.6, "fist")
