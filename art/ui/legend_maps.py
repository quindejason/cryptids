"""Draws art/ui/legend_maps.png: six small ink maps for the first leaf of the case files (Client/Legend), 3 x 2 cells of 340 x 300 in 1024 x 600.
Real coastlines and borders, so nothing is invented: Natural Earth 1:50m, public domain (naturalearthdata.com). Only the red ring is ours.
    python3 art/ui/legend_maps.py <folder with 50m_land.json, 50m_admin_0_countries.json, 50m_admin_1_states_provinces_lines.json>
The three files are geojson/ne_<name>.geojson of github.com/nvkelso/natural-earth-vector."""
import json, math, pathlib, random, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter
W, H, S = 340, 300, 4
INK, RED = (42, 34, 28), (150, 26, 20)
# name, middle (lon, lat), degrees of latitude shown, ring (lon, lat), its radius in cells' pixels, country drawn darker
MAPS = [("ElSilbon", (-68.5, 6.5), 19, (-69.2, 8.4), 20, "Venezuela"), ("Krampus", (12.6, 47.2), 8.6, (12.6, 47.35), 24, "Austria"), ("Wendigo", (-87, 50), 27, (-87, 50.8), 44, "Canada"),
        ("Yeti", (85.5, 27), 15, (86.6, 27.95), 17, "Nepal"), ("Double", (-83, 36.5), 22, (-82.2, 37.4), 32, "United States of America"), ("Bigfoot", (-120.5, 39.5), 17, (-123.7, 41.4), 17, "United States of America")]
src = pathlib.Path(sys.argv[1])
land, lands, states = (json.load(open(src / f)) for f in ("50m_land.json", "50m_admin_0_countries.json", "50m_admin_1_states_provinces_lines.json"))


def rings(g):
    if g["type"] == "Polygon": return g["coordinates"]
    if g["type"] == "MultiPolygon": return [r for p in g["coordinates"] for r in p]
    return [g["coordinates"]] if g["type"] == "LineString" else g["coordinates"]


sheet = Image.new("RGBA", (1024, 600), INK + (0,))
for n, (name, (lon, lat), span, spot, radius, home) in enumerate(MAPS):
    k = H * S / span; sx = math.cos(math.radians(lat))
    at = lambda p: (W * S / 2 + (p[0] - lon) * sx * k, H * S / 2 - (p[1] - lat) * k)
    near = lambda r: any(-W * S < x < 2 * W * S and -H * S < y < 2 * H * S for x, y in map(at, r))
    ink = Image.new("L", (W * S, H * S), 0); d = ImageDraw.Draw(ink)
    body = Image.new("L", ink.size, 0); b = ImageDraw.Draw(body)
    for f in land["features"]:
        for i, r in enumerate(rings(f["geometry"])):
            if near(r): b.polygon([at(p) for p in r], fill=0 if i and f["geometry"]["type"] == "Polygon" else 255)
    own = Image.new("L", ink.size, 0); o = ImageDraw.Draw(own)
    for f in lands["features"]:
        rs = [r for r in rings(f["geometry"]) if near(r)]
        for r in rs:
            pts = [at(p) for p in r]
            if f["properties"]["NAME"] == home: o.polygon(pts, fill=255)
            d.line(pts + pts[:1], fill=150, width=5, joint="curve")
    own = Image.composite(own, Image.new("L", ink.size, 0), body)
    if home in ("United States of America", "Canada"):
        for f in states["features"]:
            for r in rings(f["geometry"]):
                if near(r): d.line([at(p) for p in r], fill=80, width=3)
    # the sea: short pen strokes along the shore, as on an old map
    sea = Image.new("L", ink.size, 0); q = ImageDraw.Draw(sea)
    for y in range(0, H * S, 20): q.line([(0, y), (W * S, y)], fill=105, width=3)
    shore = body.resize((W, H)).filter(ImageFilter.GaussianBlur(9)).resize(ink.size)
    sea = Image.composite(sea, Image.new("L", ink.size, 0), Image.eval(shore, lambda v: min(255, int(v * 2.4))))
    sea = Image.composite(Image.new("L", ink.size, 0), sea, body)
    edge = body.filter(ImageFilter.GaussianBlur(3)); rim = Image.eval(edge, lambda v: 235 if 40 < v < 215 else 0)
    full = Image.new("L", ink.size, 0)
    for layer in (Image.eval(own, lambda v: 34 if v else 0), sea, ink, rim): full = ImageChops.lighter(full, layer)
    # it runs out before the edge, like a rubbed drawing
    fade = Image.new("L", (W, H), 0); ImageDraw.Draw(fade).rounded_rectangle((22, 22, W - 22, H - 22), 40, fill=255)
    fade = fade.filter(ImageFilter.GaussianBlur(11)).resize(ink.size); full = ImageChops.multiply(full, fade)
    cell = Image.new("RGBA", ink.size, INK + (0,)); cell.putalpha(full)
    red = Image.new("L", ink.size, 0); r = ImageDraw.Draw(red); random.seed(n); cx, cy = at(spot); pts = []
    for i in range(0, 400, 6):                                      # a pencil ring that overshoots its start
        a = math.radians(i - 100); w = radius * S * (1 + .05 * math.sin(a * 2 + n) + i / 400 * .08); pts.append((cx + math.cos(a) * w * 1.12, cy + math.sin(a) * w * .95))
    r.line(pts, fill=235, width=13, joint="curve")
    red = red.filter(ImageFilter.GaussianBlur(1.5)); cell.paste(Image.new("RGBA", ink.size, RED + (255,)), (0, 0), red)
    small = cell.resize((W, H), Image.LANCZOS); sheet.paste(small, (n % 3 * W, n // 3 * H))
sheet.save(pathlib.Path(__file__).with_name("legend_maps.png"))
