"""What the player who is Mothman sees: two long dry arms with four talons each, and nothing else of him. tools/hands.py explains the numbers."""


def both(x, y, z, fx, fy, fz, nx, ny, nz, grip=.12, fan=.3, more=None):
    """The same hand on both sides."""
    out = {"Left": (-x, y, z, -fx, fy, fz, -nx, ny, nz, grip, fan), "Right": (x, y, z, fx, fy, fz, nx, ny, nz, grip, fan)}
    out.update(more or {})
    return out


HOLD = dict(fx=-.35, fy=.20, fz=-1, nx=.92, ny=.38, nz=-.10, grip=.45, fan=.35)       # by the shoulders

VIEW = {
    "Eye": (0, 3.17, -1.02),                # in the body: from the root part
    "Height": 9.2, "Ahead": 1.4,            # where the camera is in the game: above the ground, and in front of the root part
    "Pole": (1.2, -.8, .4),                 # his elbows hang out and down
    "Keep": ("LeftArmFur", "RightArmFur"),
    "Lets": 2.30,                           # when his hands let go
    "Glow": (200, 150, 140, .7, 11),
    "Call": {"Roar": "Screech"},            # the game asks for a roar
    # he stalks: the picture glides, only the head jerks a little with every step, like a bird's
    "Walk": {"swing": .22, "lift": .05, "side": .10, "bob": .08, "roll": .8, "stride": (4.2, .32)},
    "Rest": {**both(1.18, -1.20, -1.95, -.30, -.55, -.80, .55, .62, -.55, .30, .35), "Cam": (0, 0, 0, 0, 0, 0)},
    "Run": {**both(1.30, -.98, -2.05, -.25, -.20, -.95, .55, .75, -.30, .22, .55), "Cam": (-4, 0, 0, 0, -.25, 0)},
    # both arms over his eyes
    "Stunned": {"Left": (-.42, -.10, -1.25, .95, .30, -.10, -.10, .30, -.95, .15, .5), "Right": (.52, -.42, -1.40, -.95, .35, -.10, .10, .30, -.95, .15, .5), "Cam": (-12, 10, -9, 0, -.50, .4)},
    # in the air: his arms hang wide out of the way, so that he sees the ground. Falling, both hands reach for whoever is down there
    "Fly": {**both(1.62, -1.02, -1.95, .22, -.42, -.88, .55, .72, -.42, .10, .9), "Cam": (0, 0, 0, 0, .1, 0)},
    "Fall": {**both(.98, -.52, -2.45, -.12, .05, -1, .78, .58, .05, .05, 1), "Cam": (0, 0, 0, 0, 0, 0)},
    "Acts": {
        # the right one comes from far out and rakes across
        "Swing": {"long": 1.0, "blendOut": .30, "keys": [
            (0, {}),
            (.22, {"Left": (-1.25, -1.25, -1.70, .30, -.30, -.90, -.55, .70, -.40, .4, .3), "Right": (1.72, .30, -1.45, .10, .75, -.55, .80, -.10, .60, .05, 1), "Cam": (5, -11, -6, 0, .10, .15)}),
            (.38, {"Left": (-1.45, -1.45, -1.40, .10, -.50, -.80, -.55, .70, -.40, .4, .3), "Right": (-.18, -.62, -2.70, -.70, -.25, -.70, .45, .80, -.35, .30, 1), "Cam": (-9, 12, 6, 0, -.30, -.40)}, "snap"),
            (.58, {"Left": (-1.40, -1.40, -1.45, .10, -.50, -.80, -.55, .70, -.40, .4, .3), "Right": (-.72, -1.02, -2.15, -.85, -.40, -.40, .30, .85, -.35, .45, .6), "Cam": (-8, 11, 4, 0, -.25, -.30)}),
            (1.0, {}),
        ]},
        # down into his knees, and off
        "Rise": {"long": 1.1, "blendIn": .06, "blendOut": .35, "keys": [
            (0, {}),
            (.26, {**both(1.30, -1.35, -1.70, .10, -.70, -.60, .60, .60, -.50, .10, .8), "Cam": (20, 0, 0, 0, -2.0, 0)}),
            (.44, {**both(1.45, -1.55, -1.55, .15, -.85, -.40, .60, .50, -.60, .10, .9), "Cam": (14, 0, 0, 0, .6, 0)}, "snap"),
            (.70, {**both(1.50, -1.50, -1.60, .20, -.70, -.60, .60, .60, -.50, .10, .9), "Cam": (3, 0, 0, 0, .2, 0)}),
            (1.1, {}),
        ]},
        # both hands on the ground in front of him
        "Land": {"long": 1.15, "blendIn": .03, "blendOut": .45, "keys": [
            (0, {**both(1.0, -.30, -2.55, -.10, -.10, -1, .75, .60, .10, .05, 1), "Cam": (-12, 0, 0, 0, 0, 0)}),
            (.12, {**both(.85, -.95, -2.60, -.15, -.45, -.88, .45, .85, -.25, .10, 1), "Cam": (-26, 0, 3, 0, -2.6, -.3)}, "snap"),
            (.48, {**both(.88, -1.0, -2.50, -.15, -.45, -.88, .45, .85, -.25, .10, 1), "Cam": (-20, 0, -2, 0, -2.3, -.2)}),
            (1.15, {}),
        ]},
        "Screech": {"long": 1.9, "blendIn": .08, "blendOut": .45, "keys": [
            (0, {}),
            (.30, {**both(.55, -1.05, -1.55, -.55, .10, -.80, .50, .30, -.80, .8, .1), "Cam": (-14, 0, 0, 0, -.55, 0)}),
            (.50, {**both(1.75, -.40, -1.85, .35, .45, -.80, .75, .30, .55, .05, 1), "Cam": (10, 0, 0, 0, .12, 0)}, "snap"),
            (.85, {**both(1.80, -.36, -1.85, .36, .48, -.80, .75, .30, .55, .10, 1), "Cam": (8, 5, 3, 0, .08, 0)}),
            (1.30, {**both(1.78, -.40, -1.85, .35, .45, -.80, .75, .30, .55, .05, 1), "Cam": (8, -5, -3, 0, .08, 0)}),
            (1.9, {}),
        ]},
    },
    # by the shoulders, up to his eyes. The wings close, and it gets dark
    "Kill": [
        (0, {**both(.95, -.60, -2.6, -.15, .05, -1, .80, .55, 0, .05, 1), "Cam": (-12, 0, 0, 0, -.6, -.4)}),
        (.22, {**both(.70, -.72, -2.60, **HOLD), "Cam": (-14, 0, 0, 0, -.6, -.4)}, "snap"),
        (.70, {**both(.68, -.62, -2.55, **HOLD), "Cam": (-3, 0, 0, 0, 0, 0)}),
        (1.10, {**both(.68, -.55, -2.40, **HOLD), "Cam": (0, 0, 8, 0, 0, 0)}),
        (1.75, {**both(.66, -.55, -2.25, **HOLD), "Cam": (-2, 0, -7, 0, 0, -.15)}),
        (1.92, {**both(.52, -.52, -2.05, -.60, .25, -.75, .75, .30, -.60, .8, .1), "Cam": (-7, 0, 0, 0, -.1, -.35)}, "snap"),
        (2.24, {**both(.62, -.60, -2.15, **HOLD), "Cam": (-6, 0, 0, 0, -.1, -.25)}),
        (2.48, {**both(1.35, -.70, -2.35, .20, .10, -1, .60, .70, .10, .05, 1), "Cam": (3, 0, 0, 0, .05, 0)}, "snap"),
        (3.0, {**both(1.18, -1.15, -1.95, -.30, -.55, -.80, .55, .62, -.55, .30, .35), "Cam": (0, 0, 9, 0, 0, 0)}),
    ],
    "Shots": ["Swing:.22", "Swing:.38", "Swing:.58", "Rise:.44", "Land:.12", "Screech:.6"], "Ground": (.05, .055, .06),
}
