"""What the player who is Bigfoot sees: two very long arms in brown fur, grey leather hands, and nothing else of him. tools/hands.py explains the numbers."""


def both(x, y, z, fx, fy, fz, nx, ny, nz, grip=.12, fan=.3, more=None):
    """The same hand on both sides, as he mostly uses them."""
    out = {"Left": (-x, y, z, -fx, fy, fz, -nx, ny, nz, grip, fan), "Right": (x, y, z, fx, fy, fz, nx, ny, nz, grip, fan)}
    out.update(more or {})
    return out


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


VIEW = {
    "Eye": (0, 4.14, -.98),                 # in the body: from the root part
    "Height": 8.6, "Ahead": 1.5,            # where the camera is in the game: above the ground, and in front of the root part
    "Pole": (1.25, -.75, .25),              # his elbows go out to the sides, like a gorilla's
    "Keep": ("LeftArmFur", "RightArmFur"),
    "Lets": 2.10,                           # when his hands let go
    "Glow": (190, 180, 160, .30, 7),
    "Call": {"Roar": "Bellow"},             # the game asks for a roar
    # long, heavy, even steps: the picture sinks on every one of them
    "Walk": {"swing": .30, "lift": .08, "side": .20, "bob": .15, "roll": 1.5, "stride": (4.6, .30)},
    "Rest": {**both(1.12, -1.16, -1.95, -.18, -.62, -.78, .62, .42, -.66, .22, .15), "Cam": (0, 0, 0, 0, 0, 0)},
    "Run": {**both(1.12, -.98, -2.15, -.22, -.30, -.94, .66, .60, -.40, .30, .25), "Cam": (-5, 0, 0, 0, -.40, 0)},
    # one arm across his eyes, the other one feeling for you
    "Stunned": {"Left": (-.30, -.12, -1.30, .90, .30, -.25, -.20, .30, -.93, .20, .4), "Right": (.95, -.55, -2.90, -.15, .10, -1, .30, .95, .05, .05, 1), "Cam": (-14, 14, 10, 0, -.60, .5)},
    "Acts": {
        "Swing": {"long": 1.0, "blendOut": .32, "keys": [
            (0, {}),
            (.24, {"Right": (1.95, .42, -1.25, .10, .70, -.70, .30, .62, .72, .10, .8), "Left": (-1.0, -1.0, -2.0, .2, -.3, -.9, -.6, .6, -.4, .2, .5), "Cam": (2, -10, -5, 0, .10, .25)}),
            (.40, {"Right": (.10, -.30, -2.95, -.92, -.05, -.38, .30, .35, -.88, .35, .5), "Left": (-1.35, -1.3, -1.5, .2, -.5, -.85, -.6, .6, -.4, .3, .4), "Cam": (-6, 12, 6, 0, -.25, -.55)}, "snap"),
            (.56, {"Right": (-1.25, -.70, -2.05, -.95, -.25, .15, -.10, .45, -.88, .40, .3), "Left": (-1.45, -1.4, -1.4, .2, -.5, -.85, -.6, .6, -.4, .3, .4), "Cam": (-7, 18, 8, 0, -.30, -.55)}),
            (1.0, {}),
        ]},
        # both fists up, and down on the ground
        "Slam": {"long": 1.8, "blendIn": .10, "blendOut": .5, "keys": [
            (0, {}),
            (.40, {**both(.62, .75, -1.90, -.35, .70, -.45, .55, .30, .75, 1, 0), "Cam": (12, 0, 0, 0, .25, .3)}),
            (.54, {**both(.58, .92, -1.80, -.35, .75, -.30, .55, .20, .80, 1, 0), "Cam": (16, 0, 0, 0, .35, .4)}),
            (.70, {**both(.62, -.10, -2.85, -.30, -.55, -.78, .45, .72, -.50, 1, 0), "Cam": (-38, 0, 0, 0, -3.6, -.9)}, "snap"),
            (.80, {**both(.66, -.05, -2.75, -.30, -.50, -.80, .45, .74, -.48, 1, 0), "Cam": (-41, 0, 2, 0, -3.8, -.9)}),
            (1.10, {**both(.68, -.12, -2.75, -.30, -.52, -.80, .45, .74, -.48, 1, 0), "Cam": (-34, 0, -1, 0, -3.5, -.8)}),
            (1.8, {}),
        ]},
        # his arms go wide, the view goes up, and everything trembles
        "Bellow": {"long": 2.1, "blendIn": .08, "blendOut": .45, "keys": [
            (0, {}),
            (.34, {**both(1.0, -1.35, -1.6, -.2, -.7, -.7, .6, .4, -.7, .5, .1), "Cam": (-11, 0, 0, 0, -.45, 0)}),
            (.58, {**both(1.62, -.52, -1.95, .30, .35, -.85, .70, .55, .45, .10, 1), "Cam": (11, 0, 0, 0, .10, 0)}),
            (.90, {**both(1.68, -.46, -1.95, .32, .40, -.85, .70, .55, .45, .15, 1), "Cam": (9, 7, 3, 0, .06, 0)}),
            (1.30, {**both(1.66, -.50, -1.95, .30, .36, -.85, .70, .55, .45, .10, 1), "Cam": (8, -7, -3, 0, .06, 0)}),
            (1.60, {**both(1.30, -.95, -1.95, 0, -.2, -.95, .65, .60, 0, .30, .5), "Cam": (1, 0, 0, 0, -.1, 0)}),
            (2.1, {}),
        ]},
        "Beat": {"long": 1.9, "blendIn": .10, "blendOut": .4, "keys": [(0, {}), (.18, {**both(1.0, -.62, -1.70, -.55, .40, -.70, .30, .40, -.87, 1, 0), "Cam": (7, 0, 0, 0, .10, 0)})]
                 + [(round(.26 + i * .115, 3), beat(i % 2)) for i in range(10)] + [(1.9, {})]},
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
        (.66, hold(.62, -.52, -2.60, (3, 0, 0, 0, .05, .1))),
        (.84, hold(.62, -.50, -2.35, (0, 0, 5, 0, 0, 0))),
        (.98, hold(.62, -.54, -2.50, (-6, 0, 0, 0, -.12, -.35)), "snap"),
        (1.22, hold(.62, -.50, -2.46, (-4, 3, 2, 0, -.08, -.32))),
        (1.58, hold(.62, -.54, -2.50, (-5, -3, -2, 0, -.10, -.32))),
        (1.92, hold(.66, 1.15, -1.70, (20, 0, 0, 0, .35, .5))),
        (2.10, hold(.66, -.35, -2.75, (-46, 0, 0, 0, -4.0, -1.0)), "snap"),
        (2.42, {**both(.72, -.36, -2.65, -.25, -.30, -.92, .70, .70, -.15, .10, .8), "Cam": (-42, 0, 2, 0, -3.8, -.9)}),
        (3.0, {**both(1.05, -1.0, -2.0, -.18, -.55, -.80, .62, .46, -.62, .22, .2), "Cam": (-16, 0, 0, 0, -.8, 0)}),
    ],
    "Shots": ["Swing:.24", "Swing:.4", "Swing:.56", "Slam:.54", "Slam:.7", "Bellow:.6", "Beat:.37", "Beat:.49", "Hurl:1.0", "Hurl:1.34"], "Ground": (.05, .055, .035),
}
