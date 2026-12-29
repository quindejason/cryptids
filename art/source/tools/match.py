"""Makes a paid look as bright as the free monster, picture by picture, so that nobody is easier or harder to see. match.py OUT_FREE OUT_LOOK Sheet[=FreeSheet]... [more=1.2]  (more: what seen.py says is still missing)
The game wears the matched picture in the hunt. For its owner, up close, and in the draw, the catch and the films it is multiplied with DEEP (printed, at most 1),
which gives back the look as it was painted (kept as <Sheet>_deep.png). Where it glows the picture stays as it was. Check with seen.py.
A look that is brighter than the free one keeps its pictures. It gets a tint for the hunt instead (HUNT, printed as Roblox takes it, and in OUT_LOOK/hunt.json, which
seen.py puts on before it measures), with the free one's hue."""
import sys, os, shutil, json
import numpy as np
from PIL import Image
LUM = np.array([.2126, .7152, .0722])
lin = lambda c: np.where(c < .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
srgb = lambda c: np.where(c < .0031308, c * 12.92, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - .055)
load = lambda p: np.asarray(Image.open(p).convert("RGBA"), float) / 255


def mean(c, a):
    y = lin(c) @ LUM; on = (a > .5) & (y > 1e-4); return y[on].mean(), y, on


if __name__ == "__main__":
    A = sys.argv[sys.argv.index("--") + 1:]; free, out = A[:2]; more = float(next((a[5:] for a in A if a.startswith("more=")), 1))
    hunt = {}
    for s in [a for a in A[2:] if not a.startswith("more=")]:
        s, f = (s.split("=") + [s])[:2]; p = out + "/%s_color.png" % s; deep = out + "/%s_deep.png" % s
        if not os.path.exists(deep): shutil.copy(p, deep)
        F = load(free + "/%s_color.png" % f); D = load(deep); want = mean(F[..., :3], F[..., 3])[0] * more; have, y, on = mean(D[..., :3], D[..., 3]); g = out + "/%s_glow.png" % s
        cold = 1 - np.clip(np.asarray(Image.open(g).convert("L").resize(D.shape[1::-1]), float) / 255 * 4, 0, 1) if os.path.exists(g) else np.ones(y.shape); k = want / have; c = lin(D[..., :3])
        if k < 1:
            shutil.copy(deep, p); f_ = F[..., 3] > .5; t = lin(F[..., :3])[f_ & (lin(F[..., :3]) @ LUM > 1e-4)].mean(0) / c[on].mean(0); t = t * k / (t * c[on].mean(0) @ LUM / have); t = np.clip(t, 0, 1); hunt[s] = t.round(4).tolist(); print("%s: HUNT { %s }  (it is %.2f times as bright as the free one)" % (s, ", ".join("%.3f" % q for q in srgb(t)), 1 / k)); continue
        for _ in range(30):
            q = c * (1 + (k - 1) * cold[..., None]); q = np.where(q > .6, .6 + .3 * (1 - np.exp(-(q - .6) / .3)), q); now = (q @ LUM)[on].mean(); k *= (want / now) ** .8
        Image.fromarray((np.clip(np.dstack([srgb(q), D[..., 3]]), 0, 1) * 255 + .5).astype("u1")).convert(Image.open(deep).mode).save(p); print("%s: DEEP %.2f  (it was %.2f times as bright as the free one)" % (s, 1 / k, have / want))
    if hunt: json.dump(hunt, open(out + "/hunt.json", "w"))
    elif os.path.exists(out + "/hunt.json"): os.remove(out + "/hunt.json")
