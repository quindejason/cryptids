"""The tube's three pictures (tube.py) on one sheet of 1024 x 1024, so that a tube costs one upload and one fetch:
front at 0,0 and light at 512,0 (448 x 720 each), the strip of floor (rows 596 to 648 of the back picture) at 0,736.
The colour of clear pixels is taken from their neighbours, so that no dark seam shows where the game scales the picture.
python tubesheet.py FOLDER_WITH_TUBE_PICTURES OUT.png"""
import sys
from PIL import Image, ImageFilter

src, out = sys.argv[1], sys.argv[2]


def bleed(im, rounds=6):  # each round carries the colours one pixel further into the clear part
    im = im.convert("RGBA")
    a = im.getchannel("A")
    solid = a.point(lambda v: 255 if v > 0 else 0)
    rgb = im.convert("RGB")
    for _ in range(rounds):
        rgb = Image.composite(rgb, rgb.filter(ImageFilter.MaxFilter(3)), solid)
    return Image.merge("RGBA", (*rgb.split(), a))


sheet = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
front, light, back = (Image.open("%s/tube_%s.png" % (src, n)).convert("RGBA") for n in ("front", "light", "back"))
sheet.paste(bleed(front), (0, 0))
sheet.paste(bleed(light), (512, 0))
sheet.paste(bleed(back.crop((0, 596, 448, 648))), (0, 736))
sheet.save(out)
print("SHEET", out)
