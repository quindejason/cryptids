"""Turns a downloaded CC0 texture into one of our surfaces: the grain along u, its mean colour taken out so that parts and vertex colours can dye it.
  photo.py -- OUT TEXFOLDER [names]      writes OUT/s_<Name>_color.png, _normal.png, _rough.png (1024) and OUT/photos.png
All sources are from polyhaven.com (CC0, no rights reserved)."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import kit

# name: source, quarter turn, how much of its own colour it keeps (0 = grey), contrast, brightness
SETS = {
    "Rough": ("rough_wood", 1, .45, 1.10, .66),
    "Bark": ("metasequoia_bark", 1, .55, 1.05, .60),
    "PineBark": ("pine_bark", 1, .75, 1.0, .60),
    "Tin": ("rusty_metal_sheet", 1, .75, 1.15, .66),
    "Rust": ("rusty_metal_04", 1, .60, .75, .58),
    "Paint": ("green_metal_rust", 0, .30, 1.6, .74),
    "Mud": ("brown_mud_rocks_01", 0, .8, 1.1, .56),
    "MudWet": ("brown_mud_03", 0, .8, 1.0, .52),
    "Earth": ("mud_forest", 0, .9, 1.1, .50),
    "Duff": ("dry_decay_leaves", 0, .75, 1.0, .54),
    "Litter": ("forest_leaves_02", 0, .85, 1.05, .56),
    "Moss": ("forrest_ground_01", 0, .9, 1.05, .56),
    "Chips": ("wood_chips", 0, .8, 1.0, .56),
    "Burnt": ("burned_ground_01", 0, .9, 1.0, .46),
    "Rock": ("mossy_rock", 0, .42, .95, .60),
    "Stone": ("rock_face_03", 0, .5, 1.05, .62),
    "Creek": ("river_small_rocks", 0, .7, 1.05, .58),
    "Gravel": ("gray_rocks", 0, .8, 1.0, .56),
    "Dirt": ("forest_ground_04", 0, .8, 1.05, .54),
    "Cloth": ("denmin_fabric_02", 1, .0, 1.35, .66),
    # the lobby
    "Walnut": ("wood_table_001", 1, .15, .42, .70),
    "Parquet": ("herringbone_parquet", 0, .35, .95, .62),
    "Leather": ("brown_leather", 0, .15, .60, .68),
    "Plaster": ("painted_plaster_wall", 0, .20, 1.30, .76),
    "Slab": ("concrete_floor_02", 0, .35, .62, .66),
    "Brass": ("concrete_floor_02", 0, .0, .16, .84),
    # El Silbon's village
    "Thatch": ("thatch_roof_angled", 1, .15, 1.30, .62),
    "PalmBark": ("palm_bark", 1, .45, 1.15, .62),
    "RedMud": ("red_dirt_mud_01", 0, .85, 1.0, .54),
    "Pasture": ("leafy_grass", 0, .80, 1.05, .54),
    "OldBrick": ("mossy_brick_floor", 0, .80, 1.25, .56),
    # the snow of Krampus, the Wendigo and the Yeti
    "Snow": ("snow_02", 0, .20, .26, .74),
    "SnowTrod": ("snow_03", 0, .45, .34, .66),
}
SMOOTH = {"Brass": (.05, .24, .40), "Walnut": (.8, .22, .62), "Parquet": (1, .28, .75), "Leather": (1, .34, .70)}      # how much of the slopes is left, and between which two roughnesses it lies: polished things

CALM = {"Snow": .55, "SnowTrod": .5}      # how much of its slopes is left: the scans are deeper than snow looks at night

DYED = ("Rough", "Bark", "PineBark", "Tin", "Rust", "Paint", "Stone", "Gravel", "Creek", "Cloth", "Walnut", "Parquet", "Leather", "Plaster", "Slab", "Brass", "Thatch", "PalmBark", "Snow")


def pick(folder, what):
    for e in (".jpg", ".png"):
        p = os.path.join(folder, what + e)
        if os.path.exists(p):
            a = kit.load(p)
            return a[:, :, :3] if a.shape[2] >= 3 else np.repeat(a[:, :, :1], 3, 2)
    return None


def fit(a, n=1024):
    h, w = a.shape[:2]
    if h == w == n:
        return a
    if h == 2 * w:                                       # twice as high as wide: two of them side by side
        a = np.concatenate([a, a], 1)
        h, w = a.shape[:2]
    k = max(1, h // n)
    a = a[:h // k * k, :w // k * k].reshape(h // k, k, w // k, k, 3).mean((1, 3))
    ys, xs = (np.arange(n) * a.shape[0] / n).astype(int), (np.arange(n) * a.shape[1] / n).astype(int)
    return a[ys][:, xs]


if __name__ == "__main__":
    out, tex, *names = sys.argv[sys.argv.index("--") + 1:]
    looks = []
    for n in names or SETS:
        src, turn, keep, contrast, bright = SETS[n]
        c, m, r = (pick(os.path.join(tex, src), w) for w in ("color", "normal", "rough"))
        ao = pick(os.path.join(tex, src), "ao")
        c, m, r = fit(c), fit(m), fit(r)
        if ao is not None:
            c = c * (.45 + .55 * fit(ao))
        mean = c.mean((0, 1))
        grey = c.mean(2, keepdims=True)
        c = grey * (1 - keep) + c * keep                    # some of its colour differences
        q = c / ((c.mean((0, 1)) if n in DYED else c.mean()) + 1e-6)     # 1 = the mean; floors keep their own colour
        q = 1 + (q - 1) * contrast
        c = np.clip(q * bright, 0, None)
        c = np.where(c > .8, .8 + .2 * np.tanh((c - .8) / .2), c)
        if n == "Snow":                                     # its dark cracks look like marble from close by
            c = np.maximum(c, bright * .93)
        if turn:                                            # the grain ran along v. x' = y: a quarter turn of picture and of its slopes
            c, r = np.rot90(c, 1), np.rot90(r, 1)
            m = np.rot90(m, 1)
            m = np.stack([1 - m[:, :, 1], m[:, :, 0], m[:, :, 2]], 2)
        if n in CALM:
            k = CALM[n]
            m = np.stack([.5 + (m[:, :, 0] - .5) * k, .5 + (m[:, :, 1] - .5) * k, 1 - (1 - m[:, :, 2]) * k * k], 2)
        if n in SMOOTH:
            k, lo, hi = SMOOTH[n]
            m = np.stack([.5 + (m[:, :, 0] - .5) * k, .5 + (m[:, :, 1] - .5) * k, m[:, :, 2]], 2)
            a, b = np.percentile(r[:, :, 0], (3, 97))
            r = lo + (hi - lo) * np.clip((r - a) / max(b - a, 1e-3), 0, 1)
        for what, a in (("color", c), ("normal", m), ("rough", r[:, :, :1])):
            kit.save(os.path.join(out, "s_%s_%s.png" % (n, what)), a)
        d = np.array([-.55, .45, .70])
        lit = np.clip((m * 2 - 1) @ d, 0, 1)[..., None] * 1.15 + .12
        looks.append(np.tile(np.clip(c * lit, 0, 1), (2, 2, 1))[::4, ::4])
        print("SURFACE", n, "was", np.round(mean * 255), "now", np.round(c.mean((0, 1)) * 255))
    while len(looks) % 5:
        looks.append(np.zeros_like(looks[0]))
    kit.save(os.path.join(out, "photos.png"), np.concatenate([np.concatenate(looks[i:i + 5], 1) for i in range(0, len(looks), 5)], 0))
