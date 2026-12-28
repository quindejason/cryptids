"""Lays the pictures of pull_look.py out on one sheet, with their times (needs Pillow): pull_sheet.py FOLDER SHEET views per_row"""
import os, sys
from PIL import Image, ImageDraw, ImageFont

folder, sheet, views, per = sys.argv[1], sys.argv[2], sys.argv[3].split("+"), int(sys.argv[4])
font = ImageFont.load_default(20)
rows = []
for v in views:
    fs = sorted(f for f in os.listdir(folder) if f.startswith(v + "_"))
    for i in range(0, len(fs), per):
        rows.append(fs[i:i + per])
pics = [[Image.open(folder + "/" + f).convert("RGB") for f in r] for r in rows]
W, H = max(sum(p.width for p in r) for r in pics), sum(r[0].height for r in pics)
out = Image.new("RGB", (W, H), (20, 20, 22))
y = 0
for r, fs in zip(pics, rows):
    x = 0
    for p, f in zip(r, fs):
        out.paste(p, (x, y))
        ImageDraw.Draw(out).text((x + 8, y + 5), "%.2f" % (int(f.split("_")[1][:4]) / 1000), (255, 225, 120), font)
        x += p.width
    y += r[0].height
out.save(sheet)
print(sheet, out.size)
