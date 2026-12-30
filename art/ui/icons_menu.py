"""icons_menu.png: the pictures at the lobby's menu entries that icons.png doesn't have (Brady, 28 Dec 2026: "Icons on the buttons").
Four cells of 128 in a row: Tag (the shop), Folder (the case files), Gear (the settings), People (invite friends, 30 Dec 2026). The looks use the Flashlight of icons.png.
White on nothing, flat, as the first sheet: the game tints them.
  python art/ui/icons_menu.py OUTFOLDER
Needs Pillow. Asset: Shared/Art (Art.Sheet)."""
import math, os, sys
from PIL import Image, ImageDraw

OUT = sys.argv[1]
S, N = 8, 128
W = N * S


def cell():
    im = Image.new("L", (W, W), 0)
    return im, ImageDraw.Draw(im)


def tag():
    im, d = cell()
    # a luggage tag, drawn upright and then turned: a body with two cut corners, a hole, a string
    x0, x1, y0, y1, cut = 0.30 * W, 0.70 * W, 0.20 * W, 0.86 * W, 0.13 * W
    d.polygon([(x0 + cut, y0), (x1 - cut, y0), (x1, y0 + cut), (x1, y1 - 0.04 * W), (x1 - 0.04 * W, y1), (x0 + 0.04 * W, y1), (x0, y1 - 0.04 * W), (x0, y0 + cut)], fill=255)
    r = 0.055 * W
    d.ellipse([W / 2 - r, y0 + 0.10 * W - r, W / 2 + r, y0 + 0.10 * W + r], fill=0)
    for k in range(3):  # three written lines
        y = (0.50 + k * 0.10) * W
        d.rounded_rectangle([x0 + 0.07 * W, y, x1 - (0.07 + 0.08 * (k == 2)) * W, y + 0.035 * W], 0.017 * W, fill=0)
    im = im.rotate(-32, resample=Image.BICUBIC, center=(W / 2, W / 2))
    d = ImageDraw.Draw(im)
    # the string: a loop out of the hole
    hx, hy = W / 2 + math.sin(math.radians(32)) * (W / 2 - (y0 + 0.10 * W)), W / 2 - math.cos(math.radians(32)) * (W / 2 - (y0 + 0.10 * W))
    d.arc([hx - 0.02 * W, hy - 0.27 * W, hx + 0.22 * W, hy + 0.03 * W], 150, 400, fill=255, width=int(0.028 * W))
    return im


def folder():
    im, d = cell()
    x0, x1, y0, y1 = 0.11 * W, 0.89 * W, 0.24 * W, 0.80 * W
    d.rounded_rectangle([x0, y0 + 0.09 * W, x1, y1], 0.05 * W, fill=255)                       # the back, with its tab
    d.polygon([(x0, y0 + 0.14 * W), (x0, y0 + 0.04 * W), (x0 + 0.04 * W, y0), (x0 + 0.27 * W, y0), (x0 + 0.36 * W, y0 + 0.10 * W), (x0 + 0.36 * W, y0 + 0.14 * W)], fill=255)
    d.rounded_rectangle([x0 + 0.07 * W, y0 + 0.05 * W, x1 - 0.07 * W, y0 + 0.30 * W], 0.02 * W, fill=0)   # a sheet looks out
    d.rounded_rectangle([x0 + 0.085 * W, y0 + 0.065 * W, x1 - 0.085 * W, y0 + 0.30 * W], 0.015 * W, fill=255)
    d.rounded_rectangle([x0 - 0.0 * W, y0 + 0.21 * W, x1, y1], 0.05 * W, fill=0)                # the gap to the front
    d.rounded_rectangle([x0, y0 + 0.235 * W, x1, y1], 0.05 * W, fill=255)                       # the front
    return im


def gear():
    im, d = cell()
    c, teeth = W / 2, 8
    for k in range(teeth):
        a = k * 2 * math.pi / teeth
        t = Image.new("L", (W, W), 0)
        ImageDraw.Draw(t).rounded_rectangle([c - 0.085 * W, c - 0.40 * W, c + 0.085 * W, c - 0.20 * W], 0.025 * W, fill=255)
        im.paste(255, mask=t.rotate(math.degrees(a), resample=Image.BICUBIC, center=(c, c)))
    d = ImageDraw.Draw(im)
    d.ellipse([c - 0.30 * W, c - 0.30 * W, c + 0.30 * W, c + 0.30 * W], fill=255)
    d.ellipse([c - 0.125 * W, c - 0.125 * W, c + 0.125 * W, c + 0.125 * W], fill=0)
    return im


def people():
    im, d = cell()

    def one(x, y, k, gap):  # a head and shoulders; gap: the dark line round whoever stands in front
        r, w, h = 0.135 * W * k, 0.235 * W * k, 0.30 * W * k
        g = 0.035 * W * gap
        for grow, fill in ((g, 0), (0, 255)) if gap else ((0, 255),):
            d.ellipse([x - r - grow, y - r - grow, x + r + grow, y + r + grow], fill=fill)
            top = y + r + 0.045 * W * k
            d.rounded_rectangle([x - w - grow, top - grow, x + w + grow, top + h * 2], w * 0.8 + grow, fill=fill)

    one(0.66 * W, 0.33 * W, 0.86, 0)
    one(0.36 * W, 0.40 * W, 1.0, 1)
    d.rectangle([0, 0.82 * W, W, W], fill=0)
    return im


sheet = Image.new("RGBA", (N * 4, N), (255, 255, 255, 0))
for i, make in enumerate((tag, folder, gear, people)):
    a = make().resize((N, N), Image.LANCZOS)
    sheet.paste(Image.merge("RGBA", (Image.new("L", (N, N), 255),) * 3 + (a,)), (i * N, 0))
sheet.save(os.path.join(OUT, "icons_menu.png"))
print("icons_menu.png", sheet.size)
