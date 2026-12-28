"""The standing pictures on one sheet for one upload: 1024 x 1024, four across and two down, each 256 x 512.
python sheet.py FOLDER Name Name ... writes FOLDER/shapes.png. The order here is the order in Loading.client.luau (SHAPES)."""
import sys
from PIL import Image

src, names = sys.argv[1], sys.argv[2:]
sheet = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
for i, n in enumerate(names):
    sheet.paste(Image.open("%s/stand_%s.png" % (src, n)).convert("RGBA"), (i % 4 * 256, i // 4 * 512))
sheet.save(src + "/shapes.png")
print("SHEET", len(names), names)
