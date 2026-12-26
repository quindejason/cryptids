"""The Yeti's own hair in front of his eyes, for when he runs downhill (Client/Lens).   blender -b --factory-startup -P hair.py -- out.png
Locks of hair hang from the upper edge, longer at the sides, thin at the end. White on clear: the game gives it its colour."""
import sys, numpy as np, bpy
W, H = 1024, 512
r = np.random.default_rng(11)
rgb, a = np.zeros((H, W, 3)), np.zeros((H, W))
yy, xx = np.arange(H)[:, None], np.arange(W)[None]
locks = []
for i in range(46):
    c = r.uniform(-30, W + 30)
    side = abs(c / W - .5) * 2
    locks.append((c, H * (.42 + .42 * side ** 1.5 + r.uniform(-.14, .14)), r.uniform(-60, 60) - (c - W / 2) * .06, r.uniform(-26, 26), r.uniform(.35, 1)))
locks.sort(key=lambda k: k[4])                                    # dark ones behind
for c, long, lean, bend, shade in locks:
    for j in range(26):
        o = r.normal(0, 17)
        L = long * r.uniform(.72, 1.05) * (1 - abs(o) / 110)
        t = np.clip(yy[:, 0] / L, 0, 1)
        x = c + o * (1 - .72 * t ** 1.4) + lean * t ** 1.5 + bend * np.sin(t * 3.4 + o * .05) * t
        w = r.uniform(1.0, 2.7) * (1 - t ** 3) * (yy[:, 0] < L)
        cov = np.clip(w[:, None] - np.abs(xx - x[:, None]) + .5, 0, 1) * (w[:, None] > .05)
        s = shade * r.uniform(.62, 1.05) * (.55 + .45 * t[:, None])
        s = np.clip(s, 0, 1)
        n = cov + a * (1 - cov)
        rgb = np.where(n[..., None] > 1e-4, (s[..., None] * cov[..., None] + rgb * (a * (1 - cov))[..., None]) / np.maximum(n, 1e-4)[..., None], rgb)
        a = n
im = bpy.data.images.new("hair", W, H, alpha=True)
im.colorspace_settings.name = "Non-Color"
im.pixels = np.dstack([rgb, a])[::-1].astype(np.float32).ravel()
im.filepath_raw, im.file_format = sys.argv[-1], "PNG"
im.save()
