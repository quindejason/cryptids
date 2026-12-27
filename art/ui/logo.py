"""logo.png: the name of the game over the lobby, WHO'S HUNTING YOU TONIGHT? (Brady, 27 Dec 2026: "the title of the game is
Who's hunting you tonight? So fix that"). It said CRYPTIDS before (draw.swift, on a Mac).
Two lines of the typewriter (Special Elite, the file that comes with Roblox Studio), worn and speckled like the old one, in the
ivory of every screen, the word YOU in the red of the file, a soft darkness behind them so they read in front of the moon.
The colours are in the picture: draw it with ImageColor3 white.
  python art/ui/logo.py FONTFOLDER OUTFOLDER        FONTFOLDER: Studio's content/fonts
Needs Pillow and numpy. Asset: Shared/Art (Logo), 1024 x 320."""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONTS, OUT = sys.argv[1], sys.argv[2]
W, H, S = 1024, 320, 2                                  # drawn twice as large, then made smaller: clean edges
BONE, RED = (226, 218, 198), (204, 46, 36)               # View.Bone; View.Red, a little lighter so it holds against a dark hall
LINES = [[("WHO'S HUNTING", BONE)], [("YOU", RED), (" TONIGHT?", BONE)]]
SIZE, KERN, FAT, GAP = 118 * S, 5 * S, 2 * S, 148 * S    # letters, the air between them, how fat, from line to line

font = ImageFont.truetype(os.path.join(FONTS, "SpecialElite-Regular.ttf"), SIZE)
ink = Image.new("L", (W * S, H * S), 0)                  # where there are letters
red = Image.new("L", (W * S, H * S), 0)                  # which of them are red
for row, parts in enumerate(LINES):
    wide = sum(font.getlength(ch) + KERN for text, _ in parts for ch in text) - KERN
    x, y = (W * S - wide) / 2, H * S / 2 + (row - 0.5) * GAP
    for text, colour in parts:
        for ch in text:
            for layer in ([ink, red] if colour == RED else [ink]):
                ImageDraw.Draw(layer).text((x, y), ch, 255, font=font, anchor="lm", stroke_width=FAT, stroke_fill=255)
            x += font.getlength(ch) + KERN

rng = np.random.default_rng(5)
def cloud(cell_x, cell_y, octaves):                      # soft noise between 0 and 1: random grids, blown up and added
    total, weight, amp = np.zeros((H * S, W * S), np.float32), 0.0, 1.0
    for o in range(octaves):
        gw, gh = int(W * S / cell_x * 2 ** o) + 2, int(H * S / cell_y * 2 ** o) + 2
        grid = Image.fromarray((rng.random((gh, gw)) * 255).astype(np.uint8))
        total += amp * np.asarray(grid.resize((W * S, H * S), Image.BICUBIC), np.float32) / 255
        weight += amp
        amp *= 0.5
    return total / weight
def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)

worn = smooth(0.30, 0.48, cloud(90 * S, 60 * S, 5))      # large patches where the ribbon was dry
speck = smooth(0.17, 0.35, cloud(5 * S, 5 * S, 3))       # small holes here and there
alpha = np.asarray(ink, np.float32) / 255 * (0.55 + 0.45 * worn) * (0.25 + 0.75 * speck)
is_red = (np.asarray(red, np.float32) / 255)[..., None]
rgb = np.asarray(BONE, np.float32) * (1 - is_red) + np.asarray(RED, np.float32) * is_red
# A darkness behind the letters, with no edge: the name hangs in front of a lit window and a full moon, where ivory alone is lost
halo = np.asarray(ink.filter(ImageFilter.GaussianBlur(9 * S)), np.float32) / 255
halo = np.clip(halo * 1.9, 0, 1) * 0.8
both = alpha + halo * (1 - alpha)
rgb = rgb * (alpha / np.maximum(both, 1e-4))[..., None]
out = np.dstack([rgb, both[..., None] * 255]).clip(0, 255).astype(np.uint8)
Image.fromarray(out, "RGBA").resize((W, H), Image.LANCZOS).save(os.path.join(OUT, "logo.png"))
print("logo.png", W, H, "covered", round(float((alpha > 0.5).mean()), 3))
