"""Pull and PullLow through his own eyes. While a hand holds something it is the hand of the body (../wendigo/own_view.py); the rest is written here as in view.py.
The view does what his head does: it falls over onto its side at the gap and stays like that, is pulled back behind the weight, comes close to a face, and ticks over to the other side. What it
looks at is a spot on them, so that they stay in the middle however far it leans: see eyes()."""
import math
import numpy as np
import pulls                              # finds ../wendigo too
from reach import hider, ease, unit, PULL
from own_view import Own, aimed, value, ang

G = pulls.G
RAISE, LEVEL = .45, -8                    # Client/Drag, aim: once they stand it looks up again, to about there (degrees)
REACH = {False: (.475, .97), True: (.425, .97)}    # the hand on them (chest height, low); after that it is free, and stays out of the way of their face
HOLDS = (.195, .62)                       # the other one on the thing


def game(VIEW, t, low):
    """How far down the game itself turns the view."""
    down = aimed(VIEW, t, low, G)
    return down + (LEVEL - down) * ease((t - PULL["hit"]) / RAISE)


def eyes(VIEW, low, keys):
    """(time, tilt, (right, up, back) of the eye, the spot on them it looks at (from their middle), (up, left) added to that) -> Cam. The game turns the view towards them from where the eye is
    without the move, so the rest of the way is worked out here."""
    out = []
    for t, tilt, at, spot, (up, left) in keys:
        eye = np.array([at[0], VIEW["Height"] - G + at[1], at[2] - VIEW["Ahead"]])
        to = (hider(min(t, PULL["hit"]), low, G) @ np.append(spot, 1))[:3] - eye
        k = ease(t / PULL["brace"]) * (1 - ease((t - 1.14) / .20))                       # nothing before he is there, and at the end the view is the player's again
        pitch, yaw = math.degrees(math.atan2(to[1], math.hypot(to[0], to[2]))) - game(VIEW, t, low), math.degrees(math.atan2(-to[0], -to[2]))
        out.append((t, (pitch * k + up, yaw * k + left, tilt, *at)))
    return out


class Seen(Own):
    """As own_view.Own, with the view going up again after they stand."""
    low = False

    def seen(self, act, side, t, cam, grip, spread):
        _, _, palm, point, face = self.body.paths[act, side]
        E = ang(game(self.view, t, self.low)) @ ang(*cam[:3])
        at = np.array([cam[3], self.view["Height"] - G + cam[4], cam[5] - self.view["Ahead"]])
        d = point(t)
        return tuple(E.T @ (palm(t) - d * np.linalg.norm(self.body.palm) - at)) + tuple(E.T @ d) + tuple(E.T @ unit(face(t))) + (grip, spread)


FACE, NECK, GRIP = (0, 1.45, .3), (0, 1.0, .2), (.42, 1.0, .2)   # GRIP: between their neck and the hand. On an upright phone the game moves the hands towards the middle of the picture (Cinema/Hands): there it must be the shoulder, not the head


def both(VIEW, low):
    end = [(.90, -7, (.10, -1.45, -.45), FACE, (-1, -3)), (.955, -12, (.12, -1.75, -.62), FACE, (0, -3)), (1.005, -13, (.10, -1.75, -.64), FACE, (0, -2)), (1.055, -25, (.08, -1.80, -.66), FACE, (0, 0)),
           (1.14, -26, (.08, -1.80, -.68), FACE, (0, 0)), (1.28, -14, (.02, -.85, -.35), FACE, (0, 0)), (1.40, 0, (0, 0, 0), FACE, (0, 0))]
    keys = [(.08, 0, (0, -.25, 0), NECK, (0, 0)), (.20, 3, (-.05, -1.00, .05), FACE, (0, -2)), (.275, 23, (-.10, -1.12, .02), FACE, (0, -2)), (.345, 24, (-.10, -1.13, .02), FACE, (0, -2)),
            (.44, 27, (-.10, -1.10, .10), NECK, (0, 2)), (.52, 13, (.05, -1.65, -.45), GRIP, (2, 1)), (.67, 13, (.08, -1.00, .20), GRIP, (2, 1)), (.79, 8, (.08, -.95, .15), GRIP, (0, 0))] + end
    if low:                              # Client/Drag counts on the eyes being 3.1 further down while he looks in (BENT)
        keys = [(.08, 0, (0, -.75, 0), NECK, (0, 0)), (.20, 4, (-.05, -3.10, .15), NECK, (0, -2)), (.285, 26, (-.10, -3.15, .20), NECK, (0, -2)), (.345, 27, (-.10, -3.15, .20), NECK, (0, -2)),
                (.45, 18, (.10, -3.75, -.25), GRIP, (0, 0)), (.54, 14, (.20, -3.50, .10), GRIP, (3, 0)), (.68, 14, (.20, -2.00, .35), GRIP, (2, 0)), (.80, 9, (.15, -1.00, .20), GRIP, (0, 0))] + end
    right = [(.08, (1.10, -.95, -1.80, -.05, -.72, -.75, .40, .60, -.65, .12, .4)), (.20, (1.30, -1.20, -1.55, 0, -.75, -.70, .45, .60, -.65, 0, 1)), (.35, (1.30, -1.20, -1.55, 0, -.75, -.70, .45, .60, -.65, 0, 1)),
             *([(.39, (1.18, -1.05, -1.95, -.05, -.30, -1, .45, .85, -.20, -.05, 1))] if low else [(.39, (1.35, -.85, -1.45, -.02, -.05, -1, .50, .85, -.05, -.05, 1)), (.45, (1.30, -.50, -1.35, -.05, .15, -1, .55, .85, .10, .10, .85))]),
             (*REACH[low], ([(.425, (-.10, 1, 0)), (.445, (0, .9, 0)), (.475, (.42, .1, 0))] if low else [(.475, (-.05, 1, 0)), (.488, (-.05, 1, 0)), (.515, (.42, .1, 0))]) + [(.60, (.48, 0, 0)), (.93, (.46, 0, 0)), (.97, (.30, .2, 0))], (.36, -.09, 0)),
             (1.05, (1.62, -.42, -1.25, -.10, .35, -1, .45, .85, .10, -.05, .9)), (1.12, (1.60, -.46, -1.25, -.10, .30, -1, .45, .85, .10, .05, .8)),
             (1.22, (1.15, -1.00, -1.85, -.05, -.55, -.85, .38, .70, -.55, .15, .5)), (1.40, tuple(VIEW["Rest"]["Right"]))]
    left = [(.08, (-1.15, -.75, -2.05, .05, -.10, -1, -.40, .80, 0, .10, .7)), (.14, (-1.40, -.40, -2.30, .10, .45, -.90, -.35, .75, .45, .02, 1)),
            (*HOLDS, [(.195, (0, 1, 0)), (.22, (.06, .8, 0)), (.62, (.06, .8, 0))], (-.20, 0, 0) if low else (.10, 0, 0)),
            (.74, (-1.85, -.90, -1.70, -.25, -.30, -1, -.55, .80, -.20, 0, .9)), (.86, (-1.55, -1.75, -1.75, -.05, -.90, -.45, -.40, .40, -.80, 0, 1)), (1.12, (-1.45, -1.75, -1.75, -.05, -.90, -.45, -.40, .40, -.80, 0, 1)),
            (1.40, tuple(VIEW["Rest"]["Left"]))]
    return eyes(VIEW, low, keys), {"Left": left, "Right": right}


def acts(VIEW):
    pulls.acts()                          # works out where the hands of the body are
    own, out = Seen(VIEW, pulls.BODY), {}
    for n in ("Pull", "PullLow"):
        own.low = n == "PullLow"
        cam, hands = both(VIEW, own.low)
        keys = own.act(n, cam, [(.08, (0, 0, 0)), (1.40, (0, 0, 0))], hands, last=1.40)
        out[n] = {"long": pulls.LONG, "blendIn": .08, "blendOut": .3, "keys": [(t, {k: v for k, v in d.items() if k != "Brim"}) for t, d in keys]}
    return out


if __name__ == "__main__":
    from view import VIEW
    for n, a in acts(VIEW).items():
        print(n, len(a["keys"]), "keys")
        for t, d in a["keys"][1:-1]:
            print("  %.3f Cam %s R %s L %s" % (t, tuple(round(q, 1) for q in d["Cam"]), tuple(round(q, 2) for q in d["Right"][:3]), tuple(round(q, 2) for q in d["Left"][:3])))
