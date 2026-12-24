"""Draws the picture for fur cards: tufts side by side, root at the top, with holes between the hairs.
A tuft is a few locks (`locks`, with `hairs_each`) that end in points, plus `strays`. spread = how far apart the locks start, short = the shortest lock.
Each tuft is a dict: root and tip colour, and if wanted frost (0-1). Saves <name>_color, _normal and _rough."""
import numpy as np
import kit
from project import blur, fill


def draw(out, tiles, name="Fur", W=1024, Hh=512, k=2, seed=7, locks=5, hairs_each=15, strays=16, gather=.085, point=.016, wild=.20, thick=(1.3, 2.7), wave=.010, back=(.36, .36, .38), short=.55, spread=.55):
    g = np.random.default_rng(seed)
    w, h = W * k, Hh * k
    col, al = np.zeros((h, w, 3), np.float32), np.zeros((h, w), np.float32)
    n = len(tiles)
    cw = w // n
    for q, tile in enumerate(tiles):
        bunch = [(g.uniform(.18, .82), g.uniform(short, .98), g.uniform(-.10, .10)) for _ in range(locks + q % 2)]          # each lock: where it points, how long, its curl
        bunch[0] = (g.uniform(.42, .58), .985, bunch[0][2])
        hairs = []
        for b0, l0, curl in bunch:
            for _ in range(hairs_each):
                a = np.clip(.5 + (b0 - .5) * spread + g.normal(0, gather), .18, .82)
                hairs.append((a, np.clip(b0 + g.normal(0, point), .04, .96), l0 * (1 - abs(g.normal(0, .10))), curl + g.normal(0, .012), g.uniform(*thick)))
        for _ in range(strays):
            a = g.uniform(.24, .76)
            hairs.append((a, np.clip(a + g.normal(0, wild), .03, .97), g.uniform(.30, .92), g.normal(0, .06), g.uniform(.9, 1.5)))
        for a, b, ln, curl, th in [hairs[i] for i in g.permutation(len(hairs))]:
            ph, tone_ = g.uniform(0, 6), g.uniform(.55, 1.35)
            root, tip = np.array(tile["root"]), np.array(tile["tip"])
            spots = g.uniform(8, 26), g.uniform(0, 6)
            for y in range(int(ln * h)):
                t = y / h / ln
                x0 = (a + (b - a) * t ** 1.25 + curl * np.sin(t * np.pi) + wave * np.sin(t * 9 + ph) * t) * cw + q * cw
                r = (th * (1 - t) ** .6 + .28) * k / 2
                X = np.arange(max(int(x0 - r - 1), q * cw), min(int(x0 + r + 1), (q + 1) * cw - 1) + 1)
                if not len(X):
                    continue
                cv = np.clip(r + .5 - np.abs(X + .5 - x0), 0, 1)
                s = 1 - .45 * ((X + .5 - x0) / (r + .5)) ** 2
                c = (root + (tip - root) * t ** .9) * tone_
                if tile.get("frost"):
                    f = np.clip((t - .30) / .55, 0, 1) ** 1.2 * np.clip(.5 + .8 * np.sin(t * spots[0] + spots[1]), 0, 1) * .85 * tile["frost"]
                    c = c * (1 - f) + np.array([.80, .81, .82]) * f * (.75 + .25 * tone_)
                col[y, X] = col[y, X] * (1 - cv[:, None]) + (c * s[:, None]) * cv[:, None]
                al[y, X] = np.maximum(al[y, X], cv)
    al[-3 * k:] = 0
    down = lambda a: a.reshape(Hh, k, W, k, -1).mean((1, 3))
    A = down(al)[..., 0]
    c = down(col * al[..., None]) / np.maximum(A, 1e-3)[..., None]
    c = fill(c, A > .35)
    kit.save(out + "/%s_color.png" % name, np.concatenate([np.clip(c, 0, 1), np.clip(A * 1.35, 0, 1)[..., None]], 2))
    lum = blur(c.mean(2), 1)
    gx = np.zeros_like(lum)
    gx[:, 1:-1] = lum[:, 2:] - lum[:, :-2]
    m = np.stack([-np.clip(gx * 4, -.5, .5), 0 * lum, np.ones_like(lum)], 2)
    m /= np.linalg.norm(m, axis=2, keepdims=True)
    kit.save(out + "/%s_normal.png" % name, m * .5 + .5)
    kit.save(out + "/%s_rough.png" % name, np.clip(.86 - .8 * np.clip(c.mean(2) - .38, 0, 1), .40, 1))
    bg = np.array(back)
    kit.save(out + "/%s_look.png" % name.lower(), np.clip(c * A[..., None] + bg * (1 - A[..., None]), 0, 1))
