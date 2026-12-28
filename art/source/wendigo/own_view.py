"""The same pull through the monster's own eyes. While a hand is on the thing or on the one it takes, it is where the body has it (reach.py), seen from where the game puts the
camera: aimed at them (Client/Drag, aim) and moved by the act's own Cam (Cinema/Hands). Before and after that the hand is given as in view.py, seen from the eye.
  Own(VIEW, BODY).act(name, cam, brim, hands)    hands = {"Left": [(t, (11 numbers of view.py)), ..., (from, to, grip track[, moved by])], ...}: a stretch of the body's path stands between the keys
  Own.eye(act, t, cam)                           4 x 4: the camera, seen from the root part. low hiding places: the game never looks lower than 4.5 studs under the eye."""
import math
import numpy as np
from reach import hider, limb, ease, unit, PULL

ang = limb.ang


def value(ks, t):
    """limb.value for as many numbers as there are."""
    n = len(ks[0][1])
    out = []
    for i in range(0, n, 3):
        cut = [(k[0], (tuple(k[1][i:i + 3]) + (0, 0, 0))[:3], *k[2:]) for k in ks]
        out += limb.value(cut, t)
    return tuple(out[:n])


def aimed(VIEW, t, low, G=6.05):
    """How far down the game turns the camera (degrees), once the act has begun."""
    eye = np.array([0, VIEW["Height"] - G, -VIEW["Ahead"]])
    at = (hider(min(max(t, 0), PULL["hit"]), low, G))[:3, 3] + (0, 1, 0)
    y = max(at[1], eye[1] - 4.5)
    return math.degrees(math.atan2(y - eye[1], eye[2] - at[2])) * ease(t / PULL["brace"])


def eye(VIEW, t, cam, low=False, G=6.05, aim=True):
    M = np.eye(4)
    M[:3, :3] = ang(aimed(VIEW, t, low, G) if aim else 0) @ ang(*cam[:3])
    M[:3, 3] = cam[3], VIEW["Height"] - G + cam[4], cam[5] - VIEW["Ahead"]
    return M


class Own:
    def __init__(self, VIEW, BODY):
        self.view, self.body = VIEW, BODY

    def seen(self, act, side, t, cam, grip, spread):
        """The hand of the body at t, as the eye sees it."""
        _, _, palm, point, face = self.body.paths[act, side]
        E = eye(self.view, t, cam, act.endswith("Low"), self.body.G)
        d = point(t)
        wrist = palm(t) - d * np.linalg.norm(self.body.palm)
        at = (np.linalg.inv(E) @ np.append(wrist, 1))[:3]
        return tuple(at) + tuple(E[:3, :3].T @ d) + tuple(E[:3, :3].T @ unit(face(t))) + (grip, spread)

    def act(self, name, cam, brim, hands, long=1.55, first=.08, last=1.36, every=.05, hits=(.20, .46), extra={}):
        tracks = {"Cam": cam, "Brim": brim, **extra}
        for side, parts in hands.items():
            tr = []
            for p in parts:
                if len(p) == 2 or isinstance(p[1], tuple):
                    tr.append(p)
                    continue
                a, b, grip, *by = p                                    # by: moved a little in the picture, so that it doesn't cover them
                n = max(1, round((b - a) / every))
                for i in range(n + 1):
                    t = round(a + (b - a) * i / n, 3)
                    g = value(grip, t)
                    h = self.seen(name, side, t, value(cam, t), g[0], g[1])
                    tr.append((t, tuple(q + d for q, d in zip(h, tuple(by[0] if by else (0, 0, 0)) + (0,) * 8))))
            tracks[side] = tr
        times = {t for ks in tracks.values() for t, *_ in ks}
        for ks in tracks.values():
            for a, b in zip(ks, ks[1:]):
                if len(b) > 2:
                    times |= {a[0] + (b[0] - a[0]) * f for f in (.5, .8)}
        times = sorted({round(t, 3) for t in times if first <= t <= last})
        keys = [times[0]]
        for t in times[1:]:
            if t - keys[-1] >= .016:
                keys.append(t)
        out = [(t, {n: tuple(round(float(v), 3) + 0. for v in value(ks, t)) for n, ks in tracks.items()}) for t in keys]
        out = self.thin(out, hits)
        return [(0, {})] + out + [(long, {})]

    @staticmethod
    def thin(keys, hits):
        """Without the keys that the curve passes anyway."""
        off = {"Cam": .5, "Brim": .8, "Left": .045, "Right": .045}
        k = 1
        full = list(keys)
        while k < len(keys) - 1:
            t = keys[k][0]
            less = keys[:k] + keys[k + 1:]
            a, b = keys[k - 1][0], keys[k + 1][0]
            spots = [q for q, _ in full if a < q < b]
            if b - a <= .30 and all(abs(t - h) > .005 for h in hits) and all(
                    max(abs(u - v) for u, v in zip(value([(q, d[n]) for q, d in less], s), value([(q, d[n]) for q, d in full], s))) < off.get(n, .05) for n in keys[k][1] for s in spots):
                keys = less
            else:
                k += 1
        return keys
