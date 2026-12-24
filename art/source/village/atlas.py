# atlas.py : the two pictures that every prop of the village shares. Painted from noise and strokes, no photographs.
#   b.sh village/atlas.py            writes village_solid_{color,normal,rough,metal}.png and village_leaf_{color,normal,rough}.png
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
import kit

OUT = sys.argv[sys.argv.index("--") + 1]
S = 2048
rng = np.random.default_rng(74)
# rows of the solid picture, in pixels from the top
ROWS = {"bark": (0, 512), "palm": (512, 768), "old": (768, 1024), "varnish": (1024, 1280), "hide": (1280, 1536), "zinc": (1536, 1792), "bronze": (1792, 2048)}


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


def normal_of(height, strength):
    gx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * strength
    gy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * strength
    n = np.stack([-gx, gy, np.ones_like(gx)], -1)     # y up
    return n / np.linalg.norm(n, axis=-1, keepdims=True) * 0.5 + 0.5


def solid():
    color, normal = np.zeros((S, S, 3), np.float32), np.zeros((S, S, 3), np.float32)
    rough, metal = np.zeros((S, S), np.float32), np.zeros((S, S), np.float32)

    def lay(name, c, height, strength, r, m=0.0):
        a, b = ROWS[name]
        color[a:b], normal[a:b], rough[a:b], metal[a:b] = c, normal_of(height, strength), r, m

    # samán: deep furrows along the trunk, plates between them, lichen
    h = 512
    n1, n2 = grain(h, 7, 60), grain(h, 26, 170)
    furrow = np.minimum(np.abs(n1), np.abs(grain(h, 9, 90)) * 1.3)
    plate = step(0.02, 0.45, furrow)
    height = plate * 1.0 + 0.16 * n2 + 0.05 * grain(h, 200, 420, 1.0)
    lichen = step(0.9, 1.7, grain(h, 14, 22)) * plate
    c = mix(rgb(38, 31, 26) * np.ones((h, S, 1), np.float32), rgb(104, 90, 76), plate * (0.72 + 0.14 * np.clip(n2, -2, 2)))
    c = mix(c, rgb(128, 134, 112), lichen * 0.55)
    lay("bark", c, height, 3.4, np.clip(0.9 - 0.06 * n2, 0.6, 1))

    # moriche: a smooth grey pole with a ring wherever a leaf once sat
    h = 256
    x = np.arange(S)[None, :] / S
    wob = grain(h, 3, 8) * 0.0022
    ring = np.abs(((x + wob) * 22) % 1 - 0.5) * 2
    scar = step(0.80, 0.97, ring)
    fibre = grain(h, 30, 420, 1.1)
    c = mix(rgb(112, 102, 88) * np.ones((h, S, 1), np.float32), rgb(52, 44, 37), scar * 0.8)
    c = c * (1 + 0.09 * fibre + 0.10 * grain(h, 5, 9))[..., None]
    c = mix(c, rgb(92, 100, 78), step(0.7, 1.8, grain(h, 9, 12)) * 0.45)
    lay("palm", c, -scar * 1.2 + 0.10 * fibre, 2.6, 0.86 + 0.03 * fibre)

    # old wood: grey, split, handled for years
    f1, f2 = grain(h, 5, 190, 1.3), grain(h, 12, 640, 1.1)
    split = step(1.7, 2.3, grain(h, 4, 260, 1.4))
    c = mix(rgb(92, 72, 54) * np.ones((h, S, 1), np.float32), rgb(134, 112, 88), step(-1.2, 1.6, f1))
    c = c * (1 + 0.10 * f2)[..., None]
    c = mix(c, rgb(26, 20, 16), split * 0.85)
    c = mix(c, rgb(60, 48, 38), step(0.6, 1.8, grain(h, 6, 9)) * 0.5)
    lay("old", c, 0.16 * f1 + 0.10 * f2 - split * 0.9, 2.4, np.clip(0.78 + 0.05 * f1, 0.55, 0.95))

    # varnished cedar, for the instruments
    f1, f2 = grain(h, 2.5, 120, 1.5), grain(h, 20, 700, 1.0)
    pore = step(1.6, 2.4, grain(h, 24, 600, 1.0))
    c = mix(rgb(112, 50, 24) * np.ones((h, S, 1), np.float32), rgb(188, 108, 52), step(-1.6, 1.7, f1 + 0.4 * np.sin(np.arange(h)[:, None] / h * 2 * np.pi * 9 + 1.6 * grain(h, 1.5, 4))))
    c = c * (1 + 0.05 * f2)[..., None]
    c = mix(c, rgb(56, 24, 14), pore * 0.6)
    lay("varnish", c, 0.05 * f2 - pore * 0.35, 1.2, np.clip(0.30 + 0.05 * grain(h, 10, 14) + pore * 0.2, 0.16, 0.6))

    # cowhide with the hair still on, rubbed bare where people sit
    patch = step(0.05, 0.22, grain(h, 7, 7, 1.7) + 0.10 * grain(h, 80, 160))
    hair = grain(h, 150, 700, 0.9)
    c = mix(rgb(112, 66, 38) * np.ones((h, S, 1), np.float32), rgb(206, 190, 160), patch)
    c = mix(c, rgb(148, 112, 80), step(0.8, 1.6, grain(h, 9, 9)) * 0.7)
    c = c * (1 + 0.09 * hair + 0.07 * grain(h, 12, 12))[..., None]
    lay("hide", c, 0.16 * hair + 0.35 * grain(h, 16, 18), 1.1, 0.82 + 0.04 * hair)

    # zinc: dull grey, crystals, and rust that ran down with the rain (u = down the roof)
    h = 256
    spangle = grain(h, 90, 90, 1.2)
    run = grain(h, 3, 70, 1.5)
    rust = np.clip(step(0.35, 1.5, grain(h, 8, 14, 1.5) + 0.5 * run) + step(1.0, 2.2, run) * 0.6, 0, 1)
    deep = step(0.55, 1.0, rust) * step(-0.4, 1.0, grain(h, 40, 60))
    c = mix(rgb(122, 126, 128) * np.ones((h, S, 1), np.float32), rgb(150, 154, 154), step(-1, 1.5, spangle) * 0.6)
    c = mix(c, rgb(126, 72, 42), rust * 0.85)
    c = mix(c, rgb(70, 36, 24), deep * 0.8)
    c = c * (1 + 0.05 * grain(h, 200, 200, 0.8))[..., None]
    lay("zinc", c, 0.08 * spangle + rust * 0.12 * grain(h, 160, 160, 0.9), 1.1, np.clip(0.46 + rust * 0.42, 0, 1), np.clip(0.85 - rust * 0.9, 0, 1))

    # bronze gone green
    h = 256
    green = step(-0.1, 1.5, grain(h, 14, 14, 1.4) + 0.35 * grain(h, 70, 70, 1.2))
    c = mix(rgb(62, 50, 37) * np.ones((h, S, 1), np.float32), rgb(78, 102, 88), green * 0.75) * (1 + 0.07 * grain(h, 90, 90))[..., None]
    lay("bronze", c, 0.10 * grain(h, 70, 90), 1.0, np.clip(0.46 + green * 0.36, 0, 1), np.clip(0.55 - green * 0.5, 0, 1))
    for name, a in (("color", color), ("normal", normal), ("rough", rough), ("metal", metal)):
        kit.save(os.path.join(OUT, f"village_solid_{name}." + ("jpg" if name == "normal" else "png")), a)


# ------------------------------------------------------------------ leaves
class Leaves:
    """Strokes with a height, so that upper leaves cover lower ones. Coordinates in pixels, y down."""
    def __init__(self):
        self.c = np.zeros((S, S, 3), np.float32)
        self.a = np.zeros((S, S), np.float32)
        self.h = np.full((S, S), -9.0, np.float32)

    def blade(self, a, b, w0, w1, color, z=0.0, bend=0.0, belly=0.0, rib=0.35, clip=None):
        """A leaf from a to b. belly > 0 makes it widest in the middle."""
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
        self.a[win] = np.maximum(self.a[win], cover)


def tint(base, spread=0.12):
    k = 1 + rng.normal(0, spread)
    return np.clip(np.asarray(base) * k * (1 + rng.normal(0, 0.05, 3)), 0, 1)


def leaf():
    L = Leaves()
    green, light, dead, straw = rgb(66, 88, 42), rgb(96, 116, 56), rgb(122, 96, 60), rgb(168, 140, 92)

    # A (0,0,1024,1024): a bough of the samán. Feathered twigs with small paired leaves
    box = (4, 4, 1020, 1020)
    for n in range(46):
        a0 = rng.uniform(0, 2 * math.pi)
        r0, r1 = rng.uniform(0, 210), rng.uniform(260, 470)
        p, q = np.array([512 + r0 * math.cos(a0), 512 + r0 * math.sin(a0)]), None
        a1 = a0 + rng.normal(0, 0.35)
        q = np.array([512 + r1 * math.cos(a1), 512 + r1 * math.sin(a1)])
        z = rng.uniform(0, 6)
        L.blade(p, q, 4.5, 1.6, rgb(58, 46, 34), z - 0.5, clip=box)
        d = (q - p) / np.linalg.norm(q - p)
        side = np.array([-d[1], d[0]])
        for t in np.linspace(0.12, 1, 7):
            base = p + (q - p) * t
            for w in (-1, 1):
                sway = rng.uniform(0.5, 0.9)
                tip = base + (d * sway + side * w) * rng.uniform(70, 105) * (1 - 0.35 * t)
                L.blade(base, tip, 1.8, 1, rgb(72, 70, 40), z, clip=box)
                e = (tip - base) / np.linalg.norm(tip - base)
                es = np.array([-e[1], e[0]])
                c = tint(green if rng.random() < 0.7 else light)
                for k in np.linspace(0.1, 1, 6):
                    g = base + (tip - base) * k
                    for ww in (-1, 1):
                        L.blade(g, g + (e * 0.55 + es * ww * 0.85) * rng.uniform(17, 25), 2.5, 1.5, tint(c, 0.07), z + 0.3 + rng.uniform(0, 0.6), belly=6.5, clip=box)

    # B (1024,0,2048,1024): the fan of a moriche palm. The stalk comes in at the bottom middle
    box = (1028, 4, 2044, 1020)
    hub = np.array([1536.0, 700.0])
    L.blade((1536, 1024), hub, 15, 11, rgb(112, 108, 62), 3, clip=box)
    count = 58
    for i in range(count):
        a = math.radians(-90 + (i / (count - 1) - 0.5) * 292)
        r = 480 * (0.92 + 0.08 * math.cos(a + math.pi / 2)) * rng.uniform(0.9, 1.0)
        if math.sin(a) > 0:
            r *= 0.72
        tip = hub + r * np.array([math.cos(a), math.sin(a)])
        z = 1 + (i % 2) * 0.5
        knee = hub + (tip - hub) * rng.uniform(0.62, 0.8)
        c = tint(green * 0.95 if rng.random() < 0.75 else light, 0.10)
        L.blade(hub, knee, 5, 12, c, z, clip=box)
        droop = knee + (tip - knee) * 1.0 + np.array([0, rng.uniform(0, 46)])
        L.blade(knee, droop, 12, 1, c * 0.97, z - 0.1, clip=box)
        if rng.random() < 0.4:
            L.blade(knee + (tip - knee) * 0.6, droop + np.array([rng.normal(0, 9), rng.uniform(0, 14)]), 5, 1, tint(straw * 0.8), z + 0.2, clip=box)

    # C (0,1024,2048,1536): thatch, a course of dry fronds. Repeats sideways. Solid at the top, shaggy at the bottom
    for n in range(1500):
        x, y = rng.uniform(0, S), 1024 + rng.uniform(-60, 330) ** 1.0
        long = rng.uniform(130, 240)
        lean = rng.normal(0, 26)
        c = tint(straw * 0.66 if rng.random() < 0.55 else dead * 0.72, 0.18) * (0.62 + 0.38 * np.clip((y - 1024) / 330, 0, 1))
        w = rng.uniform(4, 11)
        for shift in (-S, 0, S):
            L.blade((x + shift, y), (x + shift + lean, min(y + long, 1534)), w, rng.uniform(0.8, 2.5), c, (y - 1024) / 40 + rng.uniform(0, 2.5), bend=rng.normal(0, 7), clip=(0, 1024, S, 1535))

    # D (0,1536,512,2048): a dead palm leaf, folded shut, hanging from the top middle
    box = (3, 1540, 509, 2045)
    L.blade((256, 1536), (256, 1610), 9, 8, dead * 0.7, 4, clip=box)
    for n in range(44):
        k = rng.uniform(-1, 1)
        L.blade((256 + k * 14, 1604), (256 + k * 190 * rng.uniform(0.5, 1), rng.uniform(1860, 2036)), 4, rng.uniform(1.5, 5), tint(dead if rng.random() < 0.6 else straw * 0.8, 0.16), rng.uniform(0, 4), bend=k * -46, belly=5, clip=box)

    # E (512,1536,1024,2048) reeds, F (1024,1536,1536,2048) grass. Both grow from the bottom edge
    for x0, tall, thick, c0, n in ((512, 480, 5.5, rgb(96, 104, 58), 34), (1024, 400, 4.2, rgb(88, 98, 50), 90)):
        box = (x0 + 3, 1540, x0 + 509, 2048)
        for i in range(n):
            x = x0 + 256 + rng.normal(0, 92)
            top = rng.uniform(0.45, 1) * tall
            lean = rng.normal(0, 58) * top / tall
            c = tint(c0 if rng.random() < 0.7 else straw * 0.75, 0.15)
            tip = np.array([np.clip(x + lean, x0 + 14, x0 + 498), 2048 - top])
            L.blade((x, 2050), tip, thick, 1, c, rng.uniform(0, 5), bend=rng.normal(0, 16), clip=box)
            if x0 == 512 and i % 4 == 0:      # a cattail
                L.blade(tip + (0, -4), tip + (0, 62), 8, 8, tint(rgb(84, 54, 34)), 7, clip=box)

    # G (1536,1536,2048,2048): old man's beard, hanging from the top edge
    box = (1539, 1536, 2045, 2045)
    for n in range(150):
        k = rng.normal(0, 0.34)
        x = 1792 + np.clip(k, -1, 1) * 200
        y0 = 1536 + rng.uniform(0, 160)
        y1 = y0 + rng.uniform(90, 330) * (1 - 0.55 * min(abs(k), 1))
        L.blade((x, y0), (x + rng.normal(0, 16), min(y1, 2040)), 2.6, 0.8, tint(rgb(116, 122, 100), 0.16), rng.uniform(0, 4), bend=rng.normal(0, 13), clip=box)

    a = L.a
    # the colour runs on under the holes, so that no dark edge shows from far away
    c, m = L.c * (a > 0.5)[..., None], (a > 0.5).astype(np.float32)
    fill, w = c.copy(), m.copy()
    size = 2
    while size <= 256:
        big_c = fill.reshape(S // 2, 2, S // 2, 2, 3).sum((1, 3)) if size == 2 else None
        break
    pyramid, pc, pw = [], c.copy(), m.copy()
    while pc.shape[0] > 8:
        pyramid.append((pc, pw))
        n = pc.shape[0] // 2
        pc, pw = pc.reshape(n, 2, n, 2, 3).sum((1, 3)), pw.reshape(n, 2, n, 2).sum((1, 3))
    out = pc / np.maximum(pw, 1e-6)[..., None]
    for pc, pw in pyramid[::-1]:
        up = np.repeat(np.repeat(out, 2, 0), 2, 1)
        own = pc / np.maximum(pw, 1e-6)[..., None]
        out = np.where((pw > 0)[..., None], own, up)
    h = np.where(L.h > -5, L.h, 0)
    nrm = normal_of(h, 0.9)
    nrm = np.where((a > 0.5)[..., None], nrm, np.array([0.5, 0.5, 1.0], np.float32))
    kit.save(os.path.join(OUT, "village_leaf_color.png"), np.dstack([out, a]))
    kit.save(os.path.join(OUT, "village_leaf_normal.jpg"), nrm)
    kit.save(os.path.join(OUT, "village_leaf_rough.png"), np.full((256, 256), 0.72, np.float32))


if __name__ == "__main__":
    what = sys.argv[sys.argv.index("--") + 2:] or ["solid", "leaf"]
    if "solid" in what:
        solid()
    if "leaf" in what:
        leaf()
    pic = [kit.load(os.path.join(OUT, f"village_{n}_color.png")) for n in ("solid", "leaf")]
    l = pic[1]
    l = l[:, :, :3] * l[:, :, 3:] + np.array([0.35, 0.4, 0.6], np.float32) * (1 - l[:, :, 3:])
    kit.save(os.path.join(OUT, "village_atlas.png"), np.concatenate([pic[0][::2, ::2, :3], l[::2, ::2]], 1))
