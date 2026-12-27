"""Icons for the two items that are for sale (Boost Odds, 2x Odds), cut from Brady's own Wendigo sheet and toned like the case photos.
python3 item_icons.py   writes item_boost.png and item_double.png beside this file (512 x 512, Roblox shows them in a circle)."""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

HERE = Path(__file__).parent
SHEET = Image.open(HERE.parent / "our-four" / "wendigo-sheet.png").convert("RGB")
N = 512


def tone(picture, glow):
    """Grey sheet to old photo: dark wall, bone stays bright, one warm light behind the head."""
    grey = ImageOps.grayscale(picture)
    curve = [min(255, int(255 * (max(0, v - 30) / 150) ** 1.2)) for v in range(256)]
    warm = ImageOps.colorize(grey.point(curve), (9, 8, 8), (244, 234, 208), (122, 104, 82))
    colour = Image.blend(warm, picture.point([min(255, int(v * 1.35)) for v in range(256)] * 3), 0.28)
    light = Image.new("L", (N, N), 0)
    x, y, r = glow
    ImageDraw.Draw(light).ellipse((x - r, y - r, x + r, y + r), fill=255)
    light = light.filter(ImageFilter.GaussianBlur(75)).point([34 + int(v * 0.87) for v in range(256)])
    return ImageChops.multiply(colour, Image.merge("RGB", (light,) * 3)).filter(ImageFilter.UnsharpMask(2, 70, 2))


def cut(box):
    return SHEET.crop(box).resize((N, N), Image.LANCZOS)


def boost():
    return tone(cut((152, 58, 402, 308)), (256, 270, 190))


def double():
    """Two of them, side by side."""
    left = SHEET.crop((190, 78, 336, 370)).resize((N // 2, N), Image.LANCZOS)
    both = Image.new("RGB", (N, N))
    both.paste(left, (0, 0))
    both.paste(ImageOps.mirror(left), (N // 2, 0))
    return tone(both, (256, 270, 230))


if __name__ == "__main__":
    boost().save(HERE / "item_boost.png")
    double().save(HERE / "item_double.png")
