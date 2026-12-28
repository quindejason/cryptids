"""evidence.png: the sign for Evidence, the game's money (Brady, 27 Dec 2026: "give evidence an icon like a question mark on a small
scrap of paper ... or like a coin with a question mark u pick"). The scrap, because everything else is a case file: a torn piece of
our own paper (paper.png) with a typed red question mark, a little askew, a soft shadow under it. 256 x 256, read at 18 pixels.
  python art/ui/evidence.py FONTFOLDER OUTFOLDER        FONTFOLDER: Studio's content/fonts
Needs Pillow and numpy. Asset: Shared/Art (Evidence)."""
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONTS, OUT = sys.argv[1], sys.argv[2]
HERE = os.path.dirname(os.path.abspath(__file__))
N, S = 256, 3
rng = np.random.default_rng(11)
# The scrap: a rough four-sided piece, every edge torn in small steps
corners = [(0.17, 0.13), (0.86, 0.19), (0.82, 0.88), (0.13, 0.81)]
edge = []
for i in range(4):
    (ax, ay), (bx, by) = corners[i], corners[(i + 1) % 4]
    steps = 26
    for k in range(steps):
        t = k / steps
        nx, ny = -(by - ay), bx - ax
        d = (rng.random() - 0.5) * 0.035 + math.sin(t * 9 + i) * 0.012
        edge.append(((ax + (bx - ax) * t + nx * d) * N * S, (ay + (by - ay) * t + ny * d) * N * S))
mask = Image.new("L", (N * S, N * S), 0)
ImageDraw.Draw(mask).polygon(edge, fill=255)
paper = Image.open(os.path.join(HERE, "paper.png")).convert("RGB").crop((200, 300, 200 + 420, 300 + 420)).resize((N * S, N * S), Image.LANCZOS)
paper = Image.eval(paper, lambda v: min(255, int(v * 1.06 + 6)))            # a little lighter than the page it lies on, so it reads small
ink = Image.new("L", (N * S, N * S), 0)
font = ImageFont.truetype(os.path.join(FONTS, "SpecialElite-Regular.ttf"), int(N * S * 0.74))
ImageDraw.Draw(ink).text((N * S * 0.5, N * S * 0.54), "?", 255, font=font, anchor="mm", stroke_width=S * 2, stroke_fill=255)
ink = ink.rotate(-7, resample=Image.BICUBIC)
a = np.asarray(ink, np.float32)[..., None] / 255
rgb = np.asarray(paper, np.float32) * (1 - a) + np.asarray((158, 26, 20), np.float32) * a
m = np.asarray(mask, np.float32) / 255
rim = np.asarray(mask.filter(ImageFilter.GaussianBlur(S * 5)), np.float32) / 255         # darker towards the torn edge
rgb *= (0.82 + 0.18 * np.clip((rim - 0.5) * 2.4, 0, 1))[..., None]
shadow = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(S * 6)).transform((N * S, N * S), Image.AFFINE, (1, 0, -S * 3, 0, 1, -S * 5)), np.float32) / 255 * 0.6
alpha = m + shadow * (1 - m)
rgb = rgb * (m / np.maximum(alpha, 1e-4))[..., None]
out = np.dstack([rgb, alpha[..., None] * 255]).clip(0, 255).astype(np.uint8)
Image.fromarray(out, "RGBA").resize((N, N), Image.LANCZOS).save(os.path.join(OUT, "evidence.png"))
small = Image.fromarray(out, "RGBA").resize((20, 20), Image.LANCZOS)
print("evidence.png", N, "ink at 20 px", int((np.asarray(small)[..., 0] > 120).sum()))
