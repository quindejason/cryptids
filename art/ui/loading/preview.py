"""The loading screen outside the game: the same sizes, times and rules as ReplicatedFirst/Loading, drawn frame by frame from the
pictures in a folder. For judging the look and the timing before anything is uploaded. Not the game: fonts and light are near, not same.
Which case it stops on is picked more simply here (every second case is one of the draw); the script dresses the next case that comes in.

python preview.py PICTURES OUT_FRAMES WIDTH HEIGHT LOAD_SECONDS [MONSTER]
PICTURES holds case.png, stand_<Name>.png, glass_<Name>.png (shapes.py, case.py) and logo.png. Frames are 30 a second."""
import sys, os, math, random
from PIL import Image, ImageDraw, ImageFont, ImageChops, ImageFilter

SRC, OUT, W, H, LOAD = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), float(sys.argv[5])
POOL = ["Wendigo", "ElSilbon"]  # tonight's draw
OTHERS = ["Bigfoot", "Krampus", "Yeti", "Double", ""]  # "" = the empty case
FPS, TUBES = 30, 8
# the same numbers as in Loading.client.luau
TUBE_HIGH, GAP, SPEED = 0.66, 1.1, 0.5  # of the screen's height; pitch in tube widths; pitches a second
LEAST, SPIN, DARK, LIT, LUNGE, BLACK, FADE = 1.6, 1.1, 0.18, 0.42, 0.26, 0.08, 0.45
OPEN = (30 / 352, 62 / 512, 322 / 352, 436 / 512)  # the glass in the case's picture
STAND = (72.7 / 352, 30 / 512, 279.3 / 352, 443 / 512)  # where a standing picture sits in the case's picture
BONE = (226, 218, 198)

rnd = random.Random(7)
case = Image.open(SRC + "/case.png").convert("RGBA")
names = sorted(set(POOL + [n for n in OTHERS if n]))
stand = {n: Image.open("%s/stand_%s.png" % (SRC, n)).convert("RGBA") for n in names}
glass = {n: Image.open("%s/glass_%s.png" % (SRC, n)).convert("RGBA") for n in POOL}
logo = Image.open(SRC + "/logo.png").convert("RGBA")
th = round(H * TUBE_HIGH)
tw = round(th * 352 / 512)
pitch = tw * GAP
top = round(H * 0.5 - th / 2)
case_s = case.resize((tw, th), Image.LANCZOS)
ox0, oy0, ox1, oy1 = [round(v * (tw if i % 2 == 0 else th)) for i, v in enumerate(OPEN)]
sx0, sy0, sx1, sy1 = [round(v * (tw if i % 2 == 0 else th)) for i, v in enumerate(STAND)]
stand_s = {n: im.resize((sx1 - sx0, sy1 - sy0), Image.LANCZOS) for n, im in stand.items()}
dark_s = {}
for n, im in stand_s.items():
    k = Image.new("RGBA", im.size, (3, 4, 6, 255))
    k.putalpha(im.getchannel("A"))
    dark_s[n] = k
glow = Image.new("RGBA", (ox1 - ox0, oy1 - oy0))
gd = ImageDraw.Draw(glow)
for y in range(glow.size[1]):
    u = y / glow.size[1]
    gd.line([(0, y), (glow.size[0], y)], fill=(round(255 - 110 * u), round(196 - 110 * u), round(128 - 90 * u), round(255 * (0.56 - 0.46 * u))))

order = []
pool, others = POOL[:], OTHERS[:]
rnd.shuffle(others)
for i in range(TUBES):  # every second case holds one of tonight's draw
    order.append(pool[(i // 2) % len(pool)] if i % 2 == 0 else others[(i // 2) % len(others)])
lamp_at = list(range(TUBES))
rnd.shuffle(lamp_at)  # lamp_at[i] = which place in the row of lamps tube i has
FONT = ImageFont.truetype("courbd.ttf", max(13, round(H * 0.036)))


def lamp(since):  # one stutter, then on
    if since < 0:
        return 0
    if since < 0.07:
        return 0.6
    if since < 0.17:
        return 0.12
    return min(1, 0.12 + (since - 0.17) / 0.3)


def mul(im, f):
    r, g, b, a = im.split()
    return Image.merge("RGBA", (r.point(lambda v: min(255, v * f)), g.point(lambda v: min(255, v * f)), b.point(lambda v: min(255, v * f)), a))


def fade(im, f):
    r, g, b, a = im.split()
    return Image.merge("RGBA", (r, g, b, a.point(lambda v: v * f)))


def progress(t):  # the place creeps in, then the things arrive one by one
    return min(1, 0.18 * min(1, t / (LOAD * 0.3)) + 0.82 * max(0, (t - LOAD * 0.3) / (LOAD * 0.7)))


os.makedirs(OUT, exist_ok=True)
L = TUBES * pitch
scroll, shown, t, frame = 0.0, 0.0, 0.0, 0
lit_time = [None] * TUBES
end = None  # when the ending began
chosen, spin_from, spin_far = None, 0, 0
while True:
    p = progress(t)
    shown += (p - shown) * min(1, 5 / FPS)
    for i in range(TUBES):
        if lit_time[i] is None and p >= (lamp_at[i] + 0.4) / TUBES:
            lit_time[i] = t
    if end is None and p >= 1 and t >= LEAST:
        end = t
        best = None
        for i in range(0, TUBES, 2):
            x = (i * pitch - scroll + pitch) % L - pitch
            d = (x - W / 2) % L
            if d < 1.2 * pitch:
                d += L
            if best is None or d < best[1]:
                best = (i, d)
        chosen, spin_far, spin_from = best[0], best[1], scroll
    e = None if end is None else t - end
    if e is None:
        scroll += SPEED * pitch / FPS
    elif e < SPIN:
        u = e / SPIN
        scroll = spin_from + spin_far * (3 * u * u - 2 * u ** 3) + SPEED * pitch * SPIN * (u - 2 * u * u + u ** 3)
    else:
        scroll = spin_from + spin_far
    img = Image.new("RGBA", (W, H), (7, 11, 16, 255))
    d = ImageDraw.Draw(img)
    for y in range(top + th - 2, H):  # the floor: a little lighter towards you
        u = (y - top - th) / max(1, H - top - th)
        d.line([(0, y), (W, y)], fill=(round(10 + 8 * u), round(13 + 7 * u), round(17 + 6 * u), 255))
    shake = 0
    if e is not None and e > SPIN + DARK + LIT:
        k = e - SPIN - DARK - LIT
        shake = round(math.sin(k * 70) * H * 0.012 * max(0, 1 - k / 0.22))
    for i in range(TUBES):
        x = (i * pitch - scroll + pitch) % L - pitch
        if x < -tw or x > W + tw:
            continue
        left = round(x - tw / 2) + shake
        b = lamp(t - lit_time[i]) if lit_time[i] is not None else 0
        seen = "dark"
        if e is not None:
            b *= max(0, 1 - e / 0.5)  # the lamps go out as it spins
            if i == chosen and e >= SPIN + DARK:
                b, seen = 1.25, "lit"
                if e >= SPIN + DARK + LIT:
                    seen = "lunge"
        name = order[i]
        if b > 0.01:
            img.alpha_composite(fade(glow, min(1, b)), (left + ox0, top + oy0))
        if name:
            sway = round(math.sin(t * 0.9 + i * 1.7) * tw * 0.006)
            if seen == "dark":
                img.alpha_composite(dark_s[name], (left + sx0 + sway, top + sy0))
            elif seen == "lit":
                img.alpha_composite(stand_s[name], (left + sx0, top + sy0))
            else:
                k = min(1, (e - SPIN - DARK - LIT) / 0.14)
                k = 1 - (1 - k) ** 3
                side = round((oy1 - oy0) * (1.12 + 0.42 * k))
                g = glass[name].resize((side, side), Image.LANCZOS)
                box = Image.new("RGBA", (ox1 - ox0, oy1 - oy0))
                box.alpha_composite(fade(glow, 1), (0, 0))
                gx, gy = round((ox1 - ox0) / 2 - side / 2), round((oy1 - oy0) - side * (1 - 0.06 * k))
                crop = g.crop((max(0, -gx), max(0, -gy), min(side, -gx + box.size[0]), min(side, -gy + box.size[1])))
                box.alpha_composite(crop, (max(0, gx), max(0, gy)))
                img.alpha_composite(box, (left + ox0, top + oy0))
        img.alpha_composite(mul(case_s, 0.2 + 0.8 * min(1, b)), (left, top))
    lh = round(H * 0.115)
    lg = logo.resize((round(lh * logo.size[0] / logo.size[1]), lh), Image.LANCZOS)
    img.alpha_composite(lg, (round(W / 2 - lg.size[0] / 2), round(H * 0.085 - lh / 2)))
    words = "ONE OF YOU IS THE MONSTER"
    wide = d.textlength(words, font=FONT)
    d.text((W / 2 - wide / 2, H * 0.895 - FONT.size / 2), words, font=FONT, fill=BONE + (215,))
    lw = min(460, W * 0.36)
    d.line([(W / 2 - lw / 2, H - 0.045 * H), (W / 2 + lw / 2, H - 0.045 * H)], fill=(60, 60, 58, 255), width=1)
    d.line([(W / 2 - lw / 2, H - 0.045 * H), (W / 2 - lw / 2 + lw * shown, H - 0.045 * H)], fill=BONE + (255,), width=2)
    if e is not None:
        over = e - SPIN - DARK - LIT - LUNGE
        if over >= 0:  # black, then the hall comes up (here: a grey that stands for it)
            f = 0 if over < BLACK else min(1, (over - BLACK) / FADE)
            hall = Image.new("RGBA", (W, H), (58, 52, 44, 255))
            ImageDraw.Draw(hall).text((W / 2 - 60, H / 2), "(the hall)", font=FONT, fill=(120, 110, 96, 255))
            img = Image.blend(Image.new("RGBA", (W, H), (0, 0, 0, 255)), hall, f)
            if f >= 1:
                img.convert("RGB").save("%s/f%04d.png" % (OUT, frame))
                break
    img.convert("RGB").save("%s/f%04d.png" % (OUT, frame))
    frame += 1
    t += 1 / FPS
print("PREVIEW", frame + 1, "frames, ending began at %.2f s, monster %s" % (end, order[chosen]))
