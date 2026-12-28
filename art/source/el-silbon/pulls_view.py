"""Pull, PullLow and Chill as he sees them himself. While his left hand holds something it is the hand of the body (../wendigo/own_view.py); the rest is written here as in hands.py.
The view turns a little to the right of them, so the arm comes in from the lower left; the right hand stays where it always is, with the sack, and only gives with its weight."""
import pulls                              # finds ../wendigo too
from own_view import Own, value

HOLDS = (.195, .94)                       # his hand on the thing, in there, and on them


def sack(rest, ks):
    """The hand with the sack: at rest, moved by a few hundredths of a stud."""
    return [(t, tuple(r + d for r, d in zip(rest, tuple(by) + (0,) * 8))) for t, by in ks]


def both(low, rest):
    cam = [(.08, (-1, 0, 0, 0, -.08, 0)), (.20, (-6, 3, -2, .05, -.42, -.20)), (.33, (-7, 3, -5, .05, -.55, -.30)), (.46, (-5, -4, -3, -.05, -.95, -.55)), (.58, (-1, -6, 1, -.08, -1.02, -.20)), (.78, (7, -5, 5, 0, -1.15, .12)), (.94, (-4, -3, 1, .08, -.80, -.22)),
           (1.08, (-4, -1, -3, 0, -.55, -.15)), (1.28, (-1, 0, -1, 0, -.15, 0)), (1.40, (0, 0, 0, 0, 0, 0))]
    if low:                               # his eyes go down with him, further than the game turns the view
        cam = [(.08, (-2, 0, 0, 0, -.35, -.05)), (.20, (2, 3, -3, .05, -2.05, -.60)), (.33, (3, 3, -7, .08, -2.95, -.95)), (.46, (2, -4, -4, .12, -3.45, -1.15)), (.58, (2, -6, 1, .12, -3.35, -.90)), (.78, (6, -5, 5, .05, -1.60, .05)), (.94, (-4, -3, 1, .08, -.82, -.22)),
               (1.08, (-4, -1, -3, 0, -.55, -.15)), (1.28, (-1, 0, -1, 0, -.15, 0)), (1.40, (0, 0, 0, 0, 0, 0))]
    brim = [(.08, (-2, 0, 0)), (.22, (-9, 0, 0)), (.38, (-4, 0, 0)), (.50, (-7, 0, 0)), (.76, (7, 0, 0)), (.92, (-8, 0, 0)), (1.08, (-5, 0, 0)), (1.40, (0, 0, 0))]
    left = [(.08, (-.92, -.96, -1.75, .20, -.40, -1, -.50, .80, -.30, .15, .4)), (.14, (-1.15, -.80, -2.05, .15, .05, -1, -.40, .85, 0, .03, .8)),
            (*HOLDS, [(.195, (.05, .6, 0)), (.29, (.12, .35, 0)), (.38, (.02, .9, 0)), (.44, (.08, .6, 0)), (.48, (.44, .1, 0)), (.60, (.50, 0, 0)), (.90, (.48, 0, 0)), (.94, (.32, .3, 0))]),
            (1.03, (-.98, -.88, -2.30, .08, .05, -1, -.40, .85, .10, .02, .9)), (1.18, (-1.00, -1.00, -1.95, .15, -.30, -1, -.50, .80, -.20, .10, .5)), (1.40, tuple(rest["Left"]))]
    right = sack(rest["Right"], [(.08, (0, 0, 0)), (.24, (.02, .05, .02)), (.46, (.04, .03, -.03)), (.60, (.06, -.09, .07)), (.78, (.04, -.12, .08)), (.95, (.01, .06, -.03)), (1.10, (.02, -.04, .02)), (1.40, (0, 0, 0))])
    return cam, brim, {"Left": left, "Right": right}


def chill(rest):
    """The view goes up and back with the breath, the open palm comes up below it on the left, and then he bends over it and blows it out ahead: the fingers open and shake in it."""
    cam = [(.12, (-1, 0, 0, 0, -.04, 0)), (.38, (6, 1.5, 2, 0, .08, .12)), (.62, (10, 2, 3, 0, .10, .22)), (.80, (0, -.5, 0, 0, -.12, -.05)), (.92, (-6, -1.5, -1, 0, -.42, -.42)), (1.24, (-5, -1.2, -1, 0, -.38, -.38)), (1.46, (-2, 0, 0, 0, -.10, -.06)), (1.60, (0, 0, 0, 0, 0, 0))]
    brim = [(.16, (-2, 0, 0)), (.60, (9, 0, 0)), (.84, (-6, 0, 0)), (.94, (4, 0, 0)), (1.02, (0, 0, 0)), (1.10, (4, 0, 0)), (1.18, (0, 0, 0)), (1.26, (3, 0, 0)), (1.42, (-3, 0, 0)), (1.60, (0, 0, 0))]
    blow = (.14, .22, -1, -.22, -1, -.12)
    left = [(.12, (-.82, -1.00, -1.62, .30, -.38, -1, -.60, .75, -.25, .15, .4)), (.34, (-1.05, -1.02, -1.55, .35, -.05, -.95, -.95, 0, -.30, .08, .5)), (.60, (-.86, -.90, -1.25, .62, .08, -.78, -.20, -1, -.15, .06, .2)), (.78, (-.82, -.86, -1.30, .55, .10, -.84, -.20, -1, -.15, .03, .1)),
            (.90, (-.70, -.62, -2.05, .20, .20, -.98, -.22, -1, -.12, -.04, .8), 1.6), (1.00, (-.70, -.60, -2.36) + blow + (.04, 1)), (1.09, (-.71, -.62, -2.33) + blow + (-.04, .85)), (1.17, (-.71, -.61, -2.34) + blow + (.05, 1)), (1.26, (-.74, -.66, -2.28) + blow + (0, .9)),
            (1.42, (-.95, -.95, -1.95, .15, -.20, -1, -.95, -.10, -.10, .12, .5)), (1.60, tuple(rest["Left"]))]
    right = sack(rest["Right"], [(.12, (0, 0, 0)), (.60, (.02, -.07, .09)), (.80, (.04, .02, .04)), (.95, (0, .08, -.05)), (1.10, (.01, .03, -.02)), (1.26, (.01, .04, -.02)), (1.46, (.02, -.04, .03)), (1.60, (0, 0, 0))])
    return cam, brim, {"Left": left, "Right": right}


def acts(VIEW):
    pulls.acts()                          # works out where the hand of the body is
    own, rest = Own(VIEW, pulls.BODY), VIEW["Rest"]
    out = {}
    for n in ("Pull", "PullLow"):
        cam, brim, hands = both(n == "PullLow", rest)
        out[n] = {"long": 1.55, "blendIn": .08, "blendOut": .3, "keys": own.act(n, cam, brim, hands, last=1.40)}
    cam, brim, hands = chill(rest)
    out["Chill"] = {"long": 1.7, "blendIn": .14, "blendOut": .4, "keys": own.act("Chill", cam, brim, hands, long=1.7, first=.12, last=1.60, hits=(.90,))}
    return out
