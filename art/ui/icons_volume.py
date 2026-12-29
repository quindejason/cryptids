"""icons_volume.png: the two signs of the settings that say how loud (Brady, 29 Dec 2026: "in settings allow u to lower sound, and music separately").
Two cells of 128 in a row, in the hand of icons_menu.png: Sound (a loudspeaker with two waves) and Music (two notes under one beam).
White on nothing, flat: the game tints them.
  python art/ui/icons_volume.py OUTFOLDER
Needs Pillow. Asset: Shared/Art (Art.Sheet)."""
import math, os, sys
from PIL import Image, ImageDraw

OUT = sys.argv[1]
S, N = 8, 128
W = N * S


def cell():
    im = Image.new("L", (W, W), 0)
    return im, ImageDraw.Draw(im)


def at(*p):
    return [(x * W, y * W) for x, y in p]


def sound():
    im, d = cell()
    d.rounded_rectangle([.10 * W, .37 * W, .30 * W, .63 * W], .03 * W, fill=255)      # the box
    d.polygon(at((.25, .37), (.50, .17), (.50, .83), (.25, .63)), fill=255)            # the horn
    d.rounded_rectangle([.465 * W, .155 * W, .525 * W, .845 * W], .03 * W, fill=255)
    for r in (.17, .32):                                                              # two waves, their ends round
        c, w = (.55 * W, .5 * W), .062 * W
        box = [c[0] - r * W, c[1] - r * W, c[0] + r * W, c[1] + r * W]
        d.arc(box, -46, 46, fill=255, width=int(w))
        for a in (-46, 46):
            m = (r * W - w / 2)
            x, y = c[0] + m * math.cos(math.radians(a)), c[1] + m * math.sin(math.radians(a))
            d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=255)
    return im


def music():
    im, d = cell()
    d.polygon(at((.33, .21), (.84, .11), (.84, .27), (.33, .37)), fill=255)            # the beam
    d.rectangle([.33 * W, .22 * W, .395 * W, .76 * W], fill=255)                       # the stems
    d.rectangle([.775 * W, .13 * W, .84 * W, .66 * W], fill=255)
    for x, y in ((.275, .765), (.72, .665)):                                          # the heads lie a little askew
        t = Image.new("L", (W, W), 0)
        ImageDraw.Draw(t).ellipse([(x - .135) * W, (y - .10) * W, (x + .135) * W, (y + .10) * W], fill=255)
        im.paste(255, mask=t.rotate(18, resample=Image.BICUBIC, center=(x * W, y * W)))
    return im


sheet = Image.new("RGBA", (N * 2, N), (255, 255, 255, 0))
for i, make in enumerate((sound, music)):
    a = make().resize((N, N), Image.LANCZOS)
    sheet.paste(Image.merge("RGBA", (Image.new("L", (N, N), 255),) * 3 + (a,)), (i * N, 0))
sheet.save(os.path.join(OUT, "icons_volume.png"))
print("icons_volume.png", sheet.size)
