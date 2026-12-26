# rime.py : the picture of the snow on a spruce bough (surface "Rime" of the kits): thick and white where the needles are dense, rime on the needles at its edge, holes where the green looks out.
#   b.sh tirol/rime.py     timber_rime_color.png, _normal.jpg, _rough.png
# Made from the two sprays in the upper quarter of timber_leaf_color.png, so that snow and bough fit each other: same u, v times four.
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools")]
import numpy as np
import kit
from forge import noise, ease

out = sys.argv[sys.argv.index("--") + 1]
a = kit.load(os.path.join(out, "timber_leaf_color.png"))[:512]
h, w = a.shape[:2]
y, x = np.meshgrid(np.arange(h), np.arange(w), indexing="ij")
P = np.stack([x, y, x * 0], -1).reshape(-1, 3).astype(float)
clouds = lambda size, seed: noise(P, size, seed).reshape(h, w)


def soft(q, r):
    """Gaussian, each half of the picture for itself."""
    done = []
    for half in (q[:, :w // 2], q[:, w // 2:]):
        f = np.fft.rfft2(np.pad(half, 64))
        fy, fx = np.fft.fftfreq(h + 128)[:, None], np.fft.rfftfreq(w // 2 + 128)[None]
        done.append(np.fft.irfft2(f * np.exp(-2 * (np.pi * r) ** 2 * (fx ** 2 + fy ** 2)), (h + 128, w // 2 + 128))[64:-64, 64:-64])
    return np.concatenate(done, 1)


needles, lum = a[..., 3], a[..., :3] @ np.array([.3, .59, .11])
dense, near = soft(needles, 15), soft(needles, 3.2)
lumps = .55 * clouds(46, 1) + .35 * clouds(19, 2) + .18 * clouds(8, 3)
lies = np.minimum(dense, .58) * 1.15 + lumps * .74 - .53                              # over 0: here snow lies
thick = ease(-.02, .34, lies)
body = ease(.0, .10, lies + (near - .5) * .22)                       # its edge frays along the needles
rime = needles * ease(-.36, -.06, lies) * (.55 + .45 * ease(-.2, .3, clouds(11, 5)))
alpha = np.clip(np.maximum(body, rime), 0, 1)
grain = clouds(3.1, 7) * .5 + clouds(6.5, 8) * .5
snow = np.array([.60, .68, .80]) * (1 - thick)[..., None] + np.array([.91, .94, .98]) * thick[..., None]
snow = snow * (1 + .035 * grain + .05 * lumps)[..., None]
frost = np.array([.52, .60, .66]) + (lum[..., None] - .2) * np.array([.9, .95, .9])
col = frost * (1 - body)[..., None] + snow * body[..., None]
kit.save(os.path.join(out, "timber_rime_color.png"), np.concatenate([col, alpha[..., None]], -1))
high = soft(thick * (1 + .35 * lumps), 3) * 26 + soft(needles * (1 - body), 1) * 3 + grain * .35
gy, gx = np.gradient(high)
n = np.stack([-gx, gy, np.ones_like(gx) * 1.6], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
kit.save(os.path.join(out, "timber_rime_normal.jpg"), n * .5 + .5)
kit.save(os.path.join(out, "timber_rime_rough.png"), np.full((16, 64), .82))
print("covered", round(float((alpha > .5).mean()), 3), "needles", round(float((needles > .5).mean()), 3))
