"""The loading screen outside the game: the same sizes, times and rules as ReplicatedFirst/Loading, drawn frame by frame from the
pictures in a folder. For judging the look and the timing before anything is uploaded. Not the game: fonts, grain and sound are missing
or only near.

python preview.py PICTURES OUT_FRAMES WIDTH HEIGHT LOAD_SECONDS [STILL_AT_SECONDS]
PICTURES holds tube.png (tubesheet.py), room.png (room.py), stand_<Name>.png (shapes.py) and logo.png. Frames are 30 a second.
With STILL_AT_SECONDS only that one frame is written, as OUT_FRAMES (a file name)."""
import sys, os, math, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter

SRC, OUT, W, H, LOAD = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), float(sys.argv[5])
STILL = float(sys.argv[6]) if len(sys.argv) > 6 else None
POOL = ["Wendigo", "ElSilbon"]  # tonight's draw
ALL = ["Wendigo", "ElSilbon", "Bigfoot", "Krampus", "Yeti", "Double"]
FPS = 30
# the same numbers as in Loading.client.luau
TUBES, TUBE_HIGH, GAP, SPEED = 9, 0.66, 0.9, 0.7
LEAST, SPIN, HOLD, CLOSE, BLACK, FADE = 1.6, 1.4, 0.5, 0.18, 0.08, 0.45
STAND = (0.567, 0.705, 0.858)
FLOOR_AT = (596 / 720, 52 / 720)
ROOM_WIDE, FLOOR_LINE = 1024 / 432, 0.788
BONE, GOLD = (226, 218, 198), (222, 176, 74)

rnd = random.Random(11)
sheet = Image.open(SRC + "/tube.png").convert("RGBA")
th = round(H * TUBE_HIGH)
tw = round(th * 448 / 720)
pitch = tw * GAP
top = round(H * 0.5 - th / 2)
front = sheet.crop((0, 0, 448, 720)).resize((tw, th), Image.LANCZOS)
light = sheet.crop((512, 0, 960, 720)).resize((tw, th), Image.LANCZOS)
floor = sheet.crop((0, 736, 448, 788)).resize((tw, round(th * FLOOR_AT[1])), Image.LANCZOS)
sw, sh = round(STAND[0] * tw), round(STAND[1] * th)
dark = {}
for n in ALL:
    im = Image.open("%s/stand_%s.png" % (SRC, n)).convert("RGBA").resize((sw, sh), Image.LANCZOS)
    k = Image.new("RGBA", im.size, (0, 0, 0, 255))
    k.putalpha(im.getchannel("A"))
    dark[n] = k
grow = max(1, W / (H * ROOM_WIDE))
room = Image.open(SRC + "/room.png").convert("RGB").resize((math.ceil(H * ROOM_WIDE * grow), math.ceil(H * grow)), Image.LANCZOS)
room_at = (round(W / 2 - room.size[0] / 2), round(H * FLOOR_LINE * (1 - grow)))
logo = Image.open(SRC + "/logo.png").convert("RGBA")
FONT = ImageFont.truetype("courbd.ttf", max(13, round(H * 0.036)))
SMALL = ImageFont.truetype("courbd.ttf", max(11, round(H * 0.026)))
vig = Image.new("L", (W // 8, H // 8), 0)  # the vignette, near enough: dark corners
for y in range(vig.size[1]):
    for x in range(vig.size[0]):
        r = math.hypot((x / vig.size[0] - 0.5) * 2, (y / vig.size[1] - 0.5) * 2)
        vig.putpixel((x, y), round(255 * 0.65 * min(1, max(0, r - 0.45) / 0.9) ** 1.4))
vig = vig.resize((W, H), Image.BILINEAR)
black = Image.new("RGBA", (W, H), (0, 0, 0, 255))
spill = Image.new("RGBA", (round(tw * 1.5), round(th * 0.16)), (196, 220, 244, 0))
ImageDraw.Draw(spill).ellipse([spill.size[0] * 0.1, spill.size[1] * 0.15, spill.size[0] * 0.9, spill.size[1] * 0.85], fill=(196, 220, 244, 70))
spill = spill.filter(ImageFilter.GaussianBlur(th * 0.03))


def lamp(since):  # a light coming on: it catches, drops once, and holds
    if since < 0.07:
        return 0.6
    if since < 0.17:
        return 0.12
    return min(1, 0.12 + (since - 0.17) / 0.3)


def fade(im, f):
    r, g, b, a = im.split()
    return Image.merge("RGBA", (r, g, b, a.point(lambda v: v * f)))


def dim(im, f):
    r, g, b, a = im.split()
    return Image.merge("RGBA", (r.point(lambda v: v * f), g.point(lambda v: v * f), b.point(lambda v: v * f), a))


def progress(t):  # the place creeps in, then the things arrive one by one
    return min(1, 0.18 * min(1, t / (LOAD * 0.3)) + 0.82 * max(0, (t - LOAD * 0.3) / (LOAD * 0.7)))


bag = []


def draw():
    global bag
    if not bag:
        bag = ALL[:]
        rnd.shuffle(bag)
    return bag.pop()


tubes = [{"name": draw(), "need": rnd.uniform(0.03, 0.97), "lap": 0, "lit": None, "x": None, "kept": False} for _ in range(TUBES)]
tubes[2]["need"] = 0
if STILL is None:
    os.makedirs(OUT, exist_ok=True)
at, shown, t, frame = 0.0, 0.0, 0.0, 0
ended, chosen, spin_from, spin_far, closing = None, None, 0, 0, None
next_lamp = 0.4
while True:
    p = progress(t)
    shown += (max(p, shown) - shown) * min(1, 5 / FPS)
    if p >= 1 and ended is None and t >= LEAST:
        ended = t
        best = None
        for tb in tubes:
            if tb["x"] is not None and tb["x"] - tw / 2 > W:
                d = (tb["x"] - W / 2) / pitch
                if best is None or d < best[1]:
                    best = (tb, d)
        chosen, spin_far, spin_from = best[0], best[1], at
        chosen["name"], chosen["kept"] = rnd.choice(POOL), True
        chosen["lit"] = chosen["lit"] if chosen["lit"] is not None else t - 1
    e = None if ended is None else t - ended
    if e is None:
        at += SPEED / FPS
    elif e < SPIN:
        w = 1 - (1 - e / SPIN) ** 1.6
        at = spin_from + spin_far * (3 * w * w - 2 * w ** 3) + SPEED * SPIN / 1.6 * (w - 2 * w * w + w ** 3)
    else:
        at = spin_from + spin_far
        if e >= SPIN + HOLD and closing is None:
            closing = t
    alone = 0 if e is None else min(1, max(0, (e - SPIN) / 0.2))
    img = Image.new("RGBA", (W, H), (14, 6, 6, 255))
    img.paste(room, room_at)
    for i, tb in enumerate(tubes, 1):
        lap = math.floor((i - at) / TUBES + 1 / TUBES)
        x = ((i - at + 1) % TUBES - 1) * pitch
        if lap != tb["lap"]:
            tb["lap"] = lap
            if not tb["kept"]:
                tb["name"], tb["need"], tb["lit"] = draw(), rnd.uniform(0.03, 0.97), None
                if shown >= tb["need"]:
                    tb["lit"] = t - 1
        tb["x"] = x
        if tb["lit"] is None and shown >= tb["need"] and t >= next_lamp:
            tb["lit"], next_lamp = t, t + 0.16
        if x < -tw or x > W + tw:
            continue
        b = lamp(t - tb["lit"]) if tb["lit"] is not None else 0
        v = 0.5 + 0.5 * b
        if tb is not chosen:
            b *= 1 - 0.7 * alone
            v *= 1 - 0.5 * alone
        left = round(x - tw / 2)

        def put(im, dx, dy):  # onto the frame, cut at its edges
            px, py = left + dx, top + dy
            box = (max(0, -px), max(0, -py), min(im.size[0], W - px), min(im.size[1], H - py))
            if box[2] > box[0] and box[3] > box[1]:
                img.alpha_composite(im.crop(box), (max(0, px), max(0, py)))

        if b > 0.01:
            put(fade(spill, b), round(tw / 2 - spill.size[0] / 2), round(th * 0.94 - spill.size[1] / 2))
        put(floor, 0, round(th * FLOOR_AT[0]))
        if b > 0.01:
            put(fade(light, b), 0, 0)
        back = max(0, 1 - (t - tb["lit"]) / 0.6) ** 2 * 0.05 if tb["lit"] is not None and e is None else 0
        shape = dark[tb["name"]]
        if back > 0.001:
            shape = shape.resize((round(sw * (1 + back)), round(sh * (1 + back))), Image.BILINEAR)
        sway = math.sin(t * 0.9 + i * 1.7) * tw * 0.006
        put(shape, round(tw / 2 + sway - shape.size[0] / 2), round(STAND[2] * th + back * th * 0.4 - shape.size[1]))
        put(dim(front, v), 0, 0)
    d = ImageDraw.Draw(img, "RGBA")
    lw = max(2, round(H / 360))
    for y in range(top, top + th):  # the gold line, fading out at its ends
        u = (y - top) / th
        a = min(1, u / 0.1, (1 - u) / 0.1) * (0.75 + 0.25 * alone)
        d.line([(W / 2 - lw / 2, y), (W / 2 + lw / 2 - 1, y)], fill=GOLD + (round(255 * a),))
    img.paste(black, (0, 0), vig)
    lh = round(H * 0.115)
    lg = logo.resize((round(lh * logo.size[0] / logo.size[1]), lh), Image.LANCZOS)
    img.alpha_composite(lg, (round(W / 2 - lg.size[0] / 2), round(H * 0.085 - lh / 2)))
    d = ImageDraw.Draw(img, "RGBA")
    words = "ONE OF YOU IS THE MONSTER"
    wide = d.textlength(words, font=FONT)
    d.text((W / 2 - wide / 2, H * 0.895 - FONT.size / 2), words, font=FONT, fill=BONE + (215,))
    lw = min(460, W * 0.36)
    d.line([(W / 2 - lw / 2, H * 0.955), (W / 2 + lw / 2, H * 0.955)], fill=(120, 110, 100, 120), width=1)
    d.line([(W / 2 - lw / 2, H * 0.955), (W / 2 - lw / 2 + lw * shown, H * 0.955)], fill=BONE + (255,), width=2)
    if p >= 1:
        sk = "CLICK TO SKIP"
        d.text((W - 24 - d.textlength(sk, font=SMALL), H * 0.955 - SMALL.size / 2), sk, font=SMALL, fill=BONE + (128,))
    stop = False
    if closing is not None:  # dark in a moment, then the hall comes up (here: a grey that stands for it)
        c = t - closing
        if c < CLOSE + BLACK:
            img = Image.blend(img, black, min(1, c / CLOSE))
        else:
            f = min(1, (c - CLOSE - BLACK) / FADE) ** 2
            hall = Image.new("RGBA", (W, H), (58, 52, 44, 255))
            ImageDraw.Draw(hall).text((W / 2 - 90, H / 2), "(you are in the hall)", font=SMALL, fill=(150, 140, 126, 255))
            img = Image.blend(black, hall, f)
            stop = c > CLOSE + BLACK + FADE + 0.6
    if STILL is not None:
        if t >= STILL:
            img.convert("RGB").save(OUT)
            break
    else:
        img.convert("RGB").save("%s/f%04d.png" % (OUT, frame))
        if stop:
            break
    frame += 1
    t += 1 / FPS
print("PREVIEW", frame + 1, "frames; the last pull began at", ended, "and stops on", chosen and chosen["name"])
