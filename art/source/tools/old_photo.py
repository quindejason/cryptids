"""Turns a screenshot into the old photo of a case file, 768 x 512, like the four that were there first.
blender -b --factory-startup -P old_photo.py -- shot.jpg out.png left seed [x y radius darkness]
left = where the 3:2 picture begins, in pixels of the shot. The last four make one spot darker, for somebody who shouldn't be easy to see."""
import bpy, sys, numpy as np
a = sys.argv[sys.argv.index("--") + 1:]
im = bpy.data.images.load(a[0]); W, H = im.size
p = np.empty(W * H * 4, "f"); im.pixels.foreach_get(p); p = p.reshape(H, W, 4)[::-1, :, :3]
left = int(a[2]); w = min(W - left, int(H * 1.5)); h = int(w / 1.5); p = p[:h, left:left + w]
g = p @ np.array((.35, .5, .15), "f")
if len(a) > 4:
    x, y, r, k = map(float, a[4:8]); Y, X = np.mgrid[0:h, 0:w]
    m = np.exp(-(((X + left - x) / r) ** 2 + ((Y - y) / (r * 2.4)) ** 2) ** 2); g = g * (1 - m * k)
OW, OH = 768, 512  # area average, then a little softer, as old lenses were
ys = np.linspace(0, h, OH + 1).astype(int); xs = np.linspace(0, w, OW + 1).astype(int)
g = g.astype("d"); c = np.pad(g.cumsum(0).cumsum(1), ((1, 0), (1, 0))); n = (np.diff(ys)[:, None] * np.diff(xs)[None])
s = (c[ys[1:]][:, xs[1:]] - c[ys[:-1]][:, xs[1:]] - c[ys[1:]][:, xs[:-1]] + c[ys[:-1]][:, xs[:-1]]) / np.maximum(n, 1)
soft = sum(np.roll(np.roll(s, i, 0), j, 1) for i in (-1, 0, 1) for j in (-1, 0, 1)) / 9; s = s * .45 + soft * .55
lo, hi = np.percentile(s, (1, 99)); s = np.clip((s - lo) / (hi - lo), 0, 1) ** .8
rng = np.random.default_rng(int(a[3]))
Y, X = np.mgrid[-1:1:OH * 1j, -1:1:OW * 1j]; s = s * (1 - .42 * np.clip((X ** 2 + Y ** 2) / 1.7, 0, 1) ** 1.4)
s = .10 + .80 * s + rng.normal(0, .035, s.shape)
for _ in range(9): s[:, rng.integers(0, OW)] += rng.uniform(.03, .10)            # scratches
for _ in range(34):                                                             # where the emulsion came off
    cx, cy, r = rng.integers(0, OW), rng.integers(0, OH), rng.uniform(1, 4.6); yy, xx = np.mgrid[0:OH, 0:OW]
    an = np.arctan2(yy - cy, xx - cx); ed = r * (1 + .35 * np.sin(an * rng.integers(2, 5) + rng.uniform(0, 6)) + .2 * np.sin(an * 7))
    s = np.where((xx - cx) ** 2 + (yy - cy) ** 2 < ed ** 2, .88, s)
s = np.clip(s, 0, 1)[..., None]
o = np.ones((OH, OW, 4), "f"); o[..., :3] = np.array((.06, .055, .045)) + s * (np.array((.93, .91, .82)) - np.array((.06, .055, .045)))
out = bpy.data.images.new("o", OW, OH); out.pixels.foreach_set(o[::-1].ravel()); out.filepath_raw = a[1]; out.file_format = "PNG"; out.save()
