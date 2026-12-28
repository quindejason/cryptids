"""The picture behind the loading screen: a spruce forest at night in fog, in layers, the middle left open for the game's name
(Brady: "dark foggy night, the title in ivory"). Two files:
  loading_night.png   1024 x 576, the whole picture (stretched over the screen: fog is soft anyway)
  loading_fog.png     1024 x 256, fog that tiles sideways, white with alpha: the game lets two of them drift over the picture
  python art/ui/loading/night.py OUTFOLDER
Needs Pillow and numpy. Assets: in ReplicatedFirst/Loading."""
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = sys.argv[1]
W, H, S = 1024, 576, 3
rng = np.random.default_rng(1913)


def noise(w, h, cell, seed, tile=False):
    """Soft value noise 0..1."""
    r = np.random.default_rng(seed)
    gw, gh = max(2, w // cell + 2), max(2, h // cell + 2)
    g = r.random((gh, gw)).astype(np.float32)
    if tile:
        g[:, -1] = g[:, 0]
        im = Image.fromarray((g * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    else:
        im = Image.fromarray((g * 255).astype(np.uint8)).resize((w + cell * 2, h + cell * 2), Image.BICUBIC).crop((cell, cell, cell + w, cell + h))
    return np.asarray(im, np.float32) / 255


def fbm(w, h, cell, seed, tile=False):
    out, amp, total = np.zeros((h, w), np.float32), 1.0, 0.0
    for k in range(4):
        out += noise(w, h, max(4, cell >> k), seed + k * 17, tile) * amp
        total += amp
        amp *= 0.5
    return out / total


def spruce(d, x, base, h, lean):
    """One tree as a filled outline: boughs that droop, no two alike, a gap in the crown now and then."""
    tiers = max(8, int(h / (11 * S)))
    reach = h * (0.13 + 0.07 * rng.random())
    left, right = [], []
    for k in range(tiers):
        t0, t1 = k / tiers, (k + 1) / tiers
        for side, pts in ((-1, left), (1, right)):
            long = reach * t1 ** 0.8 * (0.55 + 0.6 * rng.random()) * (0.25 if rng.random() < 0.07 else 1)   # a bough that is missing
            droop = h / tiers * (0.25 + 0.5 * rng.random())
            cx0, cx1 = x + lean * (1 - t0) * h, x + lean * (1 - t1) * h
            y0, y1 = base - h + t0 * h * 0.93, base - h + t1 * h * 0.93
            inner = reach * t0 ** 0.8 * 0.22 + h * 0.004
            pts.append((cx0 + side * inner, y0))                                   # at the trunk
            pts.append((cx1 + side * long * 0.55, y1 - droop * 0.2))               # along the bough
            pts.append((cx1 + side * long, y1 + droop * (0.3 + 0.4 * rng.random())))   # its hanging tip
            pts.append((cx1 + side * long * 0.45, y1 + droop * 0.1))               # back under it
    d.polygon(left + right[::-1], fill=255)
    d.rectangle([x - h * 0.011, base - h * 0.12, x + h * 0.011, base + 4], fill=255)


def layer(count, low, high, ground, sides=None):
    """A row of trees as a mask. sides: keep the middle free (how wide, 0..1)."""
    m = Image.new("L", (W * S, H * S), 0)
    d = ImageDraw.Draw(m)
    for _ in range(count):
        x = rng.random()
        if sides and abs(x - 0.5) < sides / 2:
            x = 0.5 + math.copysign(sides / 2 + rng.random() * (0.5 - sides / 2), x - 0.5)
        hgt = (low + (high - low) * rng.random() ** 1.4) * H * S
        spruce(d, x * W * S, (ground + rng.random() * 0.02) * H * S, hgt, (rng.random() - 0.5) * 0.03)
    hill = fbm(W * S, 1, 256 * S, int(rng.integers(1 << 30)))[0]
    for xi in range(0, W * S, 4):                                   # the ground they stand on
        d.rectangle([xi, min(H * S, (ground - 0.012 + hill[xi] * 0.03) * H * S), xi + 4, H * S], fill=255)
    return np.asarray(m.resize((W, H), Image.LANCZOS), np.float32) / 255


# the sky: darkest at the top, a cold light low behind the trees where the moon hangs in the fog
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
t = yy / H
sky = np.stack([8 + 34 * t ** 1.6, 13 + 46 * t ** 1.5, 20 + 52 * t ** 1.4], -1)
moon = np.exp(-(((xx - W * 0.56) / (W * 0.30)) ** 2 + ((yy - H * 0.40) / (H * 0.34)) ** 2))
sky += moon[..., None] * np.array([30, 40, 46], np.float32)
core = np.exp(-(((xx - W * 0.56) / (W * 0.035)) ** 2 + ((yy - H * 0.40) / (W * 0.035)) ** 2))
sky += core[..., None] * np.array([70, 80, 82], np.float32)        # the moon itself, a smear
img = sky

# five rows of trees, from far and pale to near and black, fog between them
rows = [(46, 0.16, 0.30, 0.70, None, (44, 58, 66)), (34, 0.24, 0.42, 0.76, None, (31, 43, 50)), (22, 0.34, 0.58, 0.84, 0.16, (20, 29, 35)),
        (12, 0.55, 0.85, 0.93, 0.34, (10, 16, 20)), (7, 0.85, 1.25, 1.03, 0.52, (3, 6, 8))]
for i, (count, low, high, ground, sides, colour) in enumerate(rows):
    m = layer(count, low, high, ground, sides)
    if i < 4:
        m = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.8 - i * 0.45)), np.float32) / 255   # far ones are soft
    img = img * (1 - m[..., None]) + np.array(colour, np.float32) * m[..., None]
    if i < 4:                                                                                                                             # fog in front of this row
        rise = np.clip((t - (ground - 0.40)) / 0.40, 0, 1)                   # thickest where this row stands: no ground line is left
        f = (0.25 + 0.75 * fbm(W, H, 220, 40 + i)) * rise ** 1.3 * (1.25 - i * 0.12)
        f = np.clip(f, 0, 0.93)
        img = img * (1 - f[..., None]) + np.array((58, 74, 82), np.float32) * (0.55 + 0.45 * moon[..., None]) * f[..., None]

# mist over the ground in front of everything, so that no row ends in a line
f = np.clip((0.35 + 0.65 * fbm(W, H, 300, 99)) * np.clip((t - 0.70) / 0.30, 0, 1) ** 1.2 * 0.8, 0, 0.8)
img = img * (1 - f[..., None]) + np.array((40, 53, 60), np.float32) * (0.6 + 0.4 * moon[..., None]) * f[..., None]
# darker towards the corners, and a little grain so that flat fog doesn't band
v = 1 - 0.55 * np.clip(((xx / W - 0.5) ** 2 + (yy / H - 0.5) ** 2) * 2.2, 0, 1)
img = img * v[..., None] + (rng.random((H, W, 1)).astype(np.float32) - 0.5) * 3
Image.fromarray(img.clip(0, 255).astype(np.uint8), "RGB").save(os.path.join(OUT, "loading_night.png"))

# the fog that drifts: tiles sideways, thick low and gone at the top and the very bottom
FW, FH = 1024, 256
f = fbm(FW, FH, 256, 7, tile=True) * 0.6 + fbm(FW, FH, 128, 9, tile=True) * 0.4
ty = np.linspace(0, 1, FH, dtype=np.float32)[:, None]
a = np.clip((f - 0.34) * 2.6, 0, 1) * np.clip(ty / 0.45, 0, 1) * np.clip((1 - ty) / 0.25, 0, 1)
fog = np.dstack([np.full((FH, FW), 255, np.uint8)] * 3 + [(a * 255).astype(np.uint8)])
Image.fromarray(fog, "RGBA").save(os.path.join(OUT, "loading_fog.png"))
print("loading_night.png", (W, H), "loading_fog.png", (FW, FH))
