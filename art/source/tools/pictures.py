"""Painting the two pictures that the props of one map share: a solid one, in rows, and one with holes, for leaves and frost.
From noise and strokes, no photographs. siding/atlas.py is the example."""
import os, math
import numpy as np
import kit

S = 2048
rng = np.random.default_rng(74)


def grain(h, fx, fy, power=1.6, w=S):
    """Noise that repeats in both directions. fx, fy = how many features across the picture."""
    kx = np.fft.rfftfreq(w, 1 / w)[None, :]
    ky = np.fft.fftfreq(h, 1 / h)[:, None]
    amp = 1 / (1 + (kx / fx) ** 2 + (ky / (fy * h / S)) ** 2) ** power
    amp[0, 0] = 0
    a = np.fft.irfft2(amp * np.exp(2j * np.pi * rng.random(amp.shape)), (h, w))
    return (a / a.std()).astype(np.float32)


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def mix(a, b, k):
    return a + (b - a) * k[..., None]


def rgb(*c):
    return np.array(c, np.float32) / 255


def flat(h, *c):
    return rgb(*c) * np.ones((h, S, 1), np.float32)


def normal_of(height, strength):
    gx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * strength
    gy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * strength
    n = np.stack([-gx, gy, np.ones_like(gx)], -1)     # y up
    return n / np.linalg.norm(n, axis=-1, keepdims=True) * 0.5 + 0.5


def boards(h, count, gap=.03, wander=0.0):
    """Rows of boards that run along u: which board a pixel is on, and how close to a seam it is (1 = in the seam)."""
    y = np.arange(h)[:, None] / h * count + wander * grain(h, 2, 2)
    k = y % 1
    return np.floor(y).astype(int) % count, step(gap, gap * .3, np.minimum(k, 1 - k))


class Rows:
    """The solid picture. rows = {name: height in pixels}, from the top."""
    def __init__(self, rows):
        self.at, y = {}, 0
        for n, h in rows.items():
            self.at[n] = (y, y + h)
            y += h
        assert y == S, y
        self.color, self.normal = np.zeros((S, S, 3), np.float32), np.zeros((S, S, 3), np.float32)
        self.rough, self.metal = np.zeros((S, S), np.float32), np.zeros((S, S), np.float32)

    def lay(self, name, c, height, strength, r, m=0.0):
        a, b = self.at[name]
        self.color[a:b], self.normal[a:b], self.rough[a:b], self.metal[a:b] = np.clip(c, 0, 1), normal_of(height, strength), r, m

    def save(self, out, name):
        for n, a in (("color", self.color), ("normal", self.normal), ("rough", self.rough), ("metal", self.metal)):
            kit.save(os.path.join(out, f"{name}_solid_{n}." + ("jpg" if n == "normal" else "png")), a)


def strips(rows):
    """The same rows as (v0, v1), for Shape."""
    out, y = {}, 0
    for n, h in rows.items():
        out[n] = (y / S, (y + h) / S)
        y += h
    return out


class Leaves:
    """Strokes with a height, so that upper leaves cover lower ones. Coordinates in pixels, y down."""
    def __init__(self):
        self.c = np.zeros((S, S, 3), np.float32)
        self.a = np.zeros((S, S), np.float32)
        self.h = np.full((S, S), -9.0, np.float32)

    def blade(self, a, b, w0, w1, color, z=0.0, bend=0.0, belly=0.0, rib=0.35, clip=None, alpha=1.0):
        """A leaf, twig or icicle from a to b. belly > 0 makes it widest in the middle."""
        a, b = np.asarray(a, float), np.asarray(b, float)
        d = b - a
        long = np.hypot(*d) + 1e-6
        u = d / long
        s = np.array([-u[1], u[0]])
        big = max(w0, w1, belly) + abs(bend) + 3
        x0, y0 = np.floor(np.minimum(a, b) - big).astype(int)
        x1, y1 = np.ceil(np.maximum(a, b) + big).astype(int) + 1
        lo = clip or (0, 0, S, S)
        x0, y0, x1, y1 = max(x0, lo[0]), max(y0, lo[1]), min(x1, lo[2]), min(y1, lo[3])
        if x1 <= x0 or y1 <= y0:
            return
        X, Y = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
        t = ((X - a[0]) * u[0] + (Y - a[1]) * u[1]) / long
        q = (X - a[0]) * s[0] + (Y - a[1]) * s[1] - bend * 4 * t * (1 - t)
        k = np.clip(t, 0, 1)
        wide = w0 + (w1 - w0) * k + belly * np.sin(np.pi * k ** 0.8)
        edge = np.maximum(np.abs(q) - wide, np.maximum(-t, t - 1) * long)
        cover = np.clip(0.5 - edge, 0, 1)
        round_ = 1 - np.clip(np.abs(q) / np.maximum(wide, 0.5), 0, 1) ** 2
        height = z + round_ * min(1.0, 0.12 * np.max(wide)) - rib * np.exp(-(q / 1.3) ** 2) * (wide > 3)
        win = (slice(y0, y1), slice(x0, x1))
        top = (cover > 0.5) & (height > self.h[win])
        shade = (0.78 + 0.22 * round_) * (0.9 + 0.1 * np.sign(q) * (wide > 3)) * (1 - 0.18 * np.exp(-(q / 1.5) ** 2) * (wide > 3))
        self.c[win][top] = (np.asarray(color, np.float32)[None, :] * shade[top][:, None])
        self.h[win][top] = height[top]
        self.a[win] = np.maximum(self.a[win], cover * alpha)

    def save(self, out, name, rough=0.72):
        a = self.a
        # the colour runs on under the holes, so that no dark edge shows from far away
        solid = a > 0.25
        pc, pw = self.c * solid[..., None], solid.astype(np.float32)
        pyramid = []
        while pc.shape[0] > 8:
            pyramid.append((pc, pw))
            n = pc.shape[0] // 2
            pc, pw = pc.reshape(n, 2, n, 2, 3).sum((1, 3)), pw.reshape(n, 2, n, 2).sum((1, 3))
        fill = pc / np.maximum(pw, 1e-6)[..., None]
        for pc, pw in pyramid[::-1]:
            up = np.repeat(np.repeat(fill, 2, 0), 2, 1)
            fill = np.where((pw > 0)[..., None], pc / np.maximum(pw, 1e-6)[..., None], up)
        nrm = normal_of(np.where(self.h > -5, self.h, 0), 0.9)
        nrm = np.where(solid[..., None], nrm, np.array([0.5, 0.5, 1.0], np.float32))
        kit.save(os.path.join(out, name + "_leaf_color.png"), np.dstack([np.clip(fill, 0, 1), a]))
        kit.save(os.path.join(out, name + "_leaf_normal.jpg"), nrm)
        kit.save(os.path.join(out, name + "_leaf_rough.png"), np.full((256, 256), rough, np.float32))


def tint(base, spread=0.12):
    return np.clip(np.asarray(base) * (1 + rng.normal(0, spread)) * (1 + rng.normal(0, 0.012, 3)), 0, 1)


def preview(out, name):
    pic = [kit.load(os.path.join(out, f"{name}_{n}_color.png")) for n in ("solid", "leaf")]
    l = pic[1]
    l = l[:, :, :3] * l[:, :, 3:] + np.array([0.35, 0.4, 0.6], np.float32) * (1 - l[:, :, 3:])
    kit.save(os.path.join(out, name + "_atlas.png"), np.concatenate([pic[0][::2, ::2, :3], l[::2, ::2]], 1))
