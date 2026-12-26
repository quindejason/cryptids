"""Surfaces that repeat in both directions, for MaterialVariants: sharp at any size, shared by every map, and dyed by the Color of the part.
  surfaces.py -- OUT [names]     OUT/s_<Name>_color.png, _normal.jpg, _rough.png (1024) and OUT/surfaces.png to look at
Each one is painted from noise that repeats, no photographs. The grain of wood and bark runs along u: turn the piece, not the picture
(see forge.py). Keep them bright and nearly grey: the part's Color and the shade in its corners make them dark."""
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import kit
from pictures import step, mix, rgb, normal_of, Leaves
import pictures

N = 1024
SURFACES = {}


def surface(f):
    SURFACES[f.__name__] = f
    return f


class Noise:
    def __init__(self, seed):
        self.r = np.random.default_rng(seed)

    def __call__(self, fx, fy, power=1.6):
        """Repeating noise, about fx features across and fy down."""
        kx, ky = np.fft.rfftfreq(N, 1 / N)[None, :], np.fft.fftfreq(N, 1 / N)[:, None]
        amp = 1 / (1 + (kx / fx) ** 2 + (ky / fy) ** 2) ** power
        amp[0, 0] = 0
        a = np.fft.irfft2(amp * np.exp(2j * np.pi * self.r.random(amp.shape)), (N, N))
        return (a / a.std()).astype(np.float32)


def bend(a, dx, dy):
    """The picture a, looked up dx, dy pixels further on."""
    y, x = np.mgrid[0:N, 0:N].astype(np.float32)
    x, y = (x + dx) % N, (y + dy) % N
    x0, y0 = np.floor(x).astype(int) % N, np.floor(y).astype(int) % N
    fx, fy = x - np.floor(x), y - np.floor(y)
    if a.ndim == 3:
        fx, fy = fx[..., None], fy[..., None]
    x1, y1 = (x0 + 1) % N, (y0 + 1) % N
    return a[y0, x0] * (1 - fx) * (1 - fy) + a[y0, x1] * fx * (1 - fy) + a[y1, x0] * (1 - fx) * fy + a[y1, x1] * fx * fy


def spots(r, n, big, small=.35):
    """Distance to the nearest of n points, 0 in the middle and 1 at its edge, and which one it is. Repeats."""
    d, w = np.full((N, N), 9.0, np.float32), np.zeros((N, N), int)
    for i in range(n):
        q = big * r.uniform(small, 1)
        cx, cy, a = r.uniform(0, N), r.uniform(0, N), r.uniform(0, math.pi)
        e = r.uniform(.6, 1)
        k = int(q) + 2
        xs, ys = np.arange(int(cx) - k, int(cx) + k), np.arange(int(cy) - k, int(cy) + k)
        X, Y = np.meshgrid(xs - cx, ys - cy)
        u, v = X * math.cos(a) + Y * math.sin(a), -X * math.sin(a) + Y * math.cos(a)
        D = np.sqrt(u * u + (v / e) ** 2) / q
        ix = np.ix_(ys % N, xs % N)
        old = d[ix]
        on = D < old
        d[ix] = np.where(on, D, old)
        w[ix] = np.where(on, i, w[ix])
    return d, w


@surface
def Rough():
    """Sawn boards that have been outside for fifteen years. No seams: every board is a piece of its own."""
    g = Noise(3)
    y, x = np.mgrid[0:N, 0:N].astype(np.float32)
    lift, dark = np.zeros((N, N), np.float32), np.zeros((N, N), np.float32)
    for i in range(7):                                       # knots push the grain aside
        cx, cy, q = g.r.uniform(0, N), g.r.uniform(0, N), g.r.uniform(9, 20)
        dx, dy = (x - cx + N / 2) % N - N / 2, (y - cy + N / 2) % N - N / 2
        lift += np.sign(dy) * q * 1.5 * np.exp(-(dx / (q * 4.2)) ** 2 - (np.abs(dy) / (q * 3.2)))
        d = np.sqrt((dx / 1.25) ** 2 + dy ** 2) / q
        dark = np.maximum(dark, step(1.05, .7, d) * (.72 + .28 * np.sin(d * 16)))
    w = y + lift + 26 * g(1.3, 1.2, 1.8) + 3 * g(5, 9)
    rings = .5 + .5 * np.sin(w / N * 2 * math.pi * 26 + 1.5 * g(1.5, 5))
    rings = rings ** 1.7
    fibre, hair = bend(g(4, 190, 1.2), 0, lift), g(14, 480, 1.0)
    crack = step(1.75, 2.5, bend(g(3, 120, 1.25), 0, lift + 6 * g(5, 5))) * step(-.4, .8, g(3, 5))
    saw = .5 + .5 * np.sin(x / N * 2 * math.pi * 46 + 2.2 * g(1, 1.4, 2))
    old = step(-.9, 1.2, g(2.4, 4))
    c = mix(rgb(168, 140, 118) * np.ones((N, N, 1)), rgb(204, 186, 164), step(-1.6, 1.6, fibre + .6 * g(3, 20)))
    c = mix(c, rgb(120, 92, 74), rings * .50)
    c = mix(c, rgb(176, 172, 166), old * .55)                # silver where the rain reached it
    c = c * (1 + .075 * hair + .05 * fibre)[..., None]
    c = mix(c, rgb(66, 48, 40), dark * .8)
    c = mix(c, rgb(34, 27, 24), crack * .9)
    c = mix(c, rgb(96, 84, 74), step(.9, 2.2, g(5, 6)) * .4)
    h = -.55 * rings + .32 * fibre + .22 * hair - 3.0 * crack - .5 * dark + .20 * saw * step(-.5, 1, g(2, 3))
    return c, normal_of(h, 1.5), np.clip(.80 + .05 * fibre + .08 * old - .06 * rings, .55, 1)


@surface
def Bark():
    """Redwood: thick soft ropes that join and part again, with deep furrows between them."""
    g = Noise(11)
    y, x = np.mgrid[0:N, 0:N].astype(np.float32)
    w = y / N * 2 * math.pi * 9 + 2.3 * g(1.6, 5, 1.7) + .8 * g(5, 14, 1.4)
    rope = np.abs(np.sin(w / 2 + .35 * g(3, 8)))
    rope = rope ** .7
    split = step(1.0, 2.0, g(3, 60, 1.35))                    # smaller cracks inside a rope
    strand, hair = g(6, 90, 1.15), g(20, 380, 1.0)
    furrow = step(.50, .06, rope)
    flake = g(16, 46, 1.2)
    up = rope + .16 * strand + .05 * flake
    c = mix(rgb(136, 100, 82) * np.ones((N, N, 1)), rgb(188, 150, 128), step(-1.4, 1.5, strand + .5 * flake))
    c = mix(c, rgb(178, 166, 154), step(.62, 1.25, up + .2 * g(3, 5)) * .75)
    c = c * (1 + .10 * hair + .06 * strand)[..., None]
    c = mix(c, rgb(60, 40, 33), furrow * .88)
    c = mix(c, rgb(44, 30, 26), split * .7)
    c = mix(c, rgb(112, 124, 86), step(.7, 2.0, g(3, 4) + .5 * furrow) * .5)
    h = 5.5 * up - 4.5 * furrow - 1.8 * split + .5 * strand + .25 * hair
    return c, normal_of(h, 1.25), np.clip(.93 - .04 * strand, .8, 1)


@surface
def Tin():
    """Galvanised iron, forty winters old: streaks of rust run down it (along u)."""
    g = Noise(21)
    streak = g(1.6, 46, 1.35)
    patch = g(4, 6, 1.5)
    rust = step(.35, 1.35, .75 * patch + .65 * streak + .25 * g(22, 40, 1.1))
    pit = g(120, 160, .9)
    zinc = mix(rgb(176, 182, 184) * np.ones((N, N, 1)), rgb(138, 146, 150), step(-1, 1.4, g(20, 26, 1.7)))
    zinc = zinc * (1 + .04 * streak + .025 * pit)[..., None]
    red = mix(rgb(142, 86, 56) * np.ones((N, N, 1)), rgb(92, 54, 40), step(-1, 1.3, g(16, 34, 1.3) + .4 * pit))
    c = mix(zinc, red * (1 + .10 * pit)[..., None], rust * .94)
    c = mix(c, rgb(66, 60, 54), step(1.0, 2.3, g(3, 22)) * .5)
    return c, normal_of(.35 * rust * pit + .5 * rust + .10 * g(8, 10), 1.4), np.clip(.50 + .42 * rust + .05 * pit, .35, 1)


@surface
def Paint():
    """Painted steel that worked for a living: scratches, chips down to the primer and rust under them, oil. White: the part's Color is the paint."""
    g = Noise(35)
    big = g(5, 5, 1.5)
    chip = step(1.55, 1.75, big + .55 * g(34, 34, 1.25))
    rim = step(1.30, 1.55, big + .55 * bend(g(34, 34, 1.25), 0, 0)) - chip
    c = mix(rgb(214, 212, 206) * np.ones((N, N, 1)), rgb(186, 182, 172), step(-1, 1.5, g(3, 3)))
    c = c * (1 + .025 * g(150, 150, .8) + .03 * g(2, 60, 1.2))[..., None]
    grime = step(.3, 2.0, g(6, 3, 1.5))
    c = mix(c, rgb(104, 96, 86), grime * .55)
    c = mix(c, rgb(132, 88, 66), np.clip(rim, 0, 1) * .6)
    c = mix(c, rgb(92, 60, 48) * (1 + .2 * g(60, 60, 1))[..., None], chip)
    scratch = step(2.5, 3.0, g(5, 260, 1.05)) * step(.2, 1, g(3, 3))
    c = mix(c, rgb(150, 146, 140), scratch * .7)
    return c, normal_of(-1.3 * chip - .5 * scratch + .12 * g(14, 14) + .2 * chip * g(90, 90, .9), 1.5), np.clip(.52 + .35 * chip + .22 * grime + .04 * g(20, 20), .3, 1)


@surface
def Mud():
    """A road of packed earth after rain: stones, small twigs, darker and smooth where the water stood."""
    g = Noise(47)
    base = g(5, 5, 1.6)
    wet = step(.15, 1.3, -base + .2 * g(24, 24))
    clod, fine = g(36, 36, 1.35), g(190, 190, .95)
    c = mix(rgb(150, 126, 104) * np.ones((N, N, 1)), rgb(112, 92, 76), step(-1.2, 1.3, clod + .5 * base))
    c = c * (1 + .10 * fine)[..., None]
    c = mix(c, rgb(74, 60, 50), wet * .75)
    h = 1.2 * base + .85 * clod * (1 - .75 * wet) + .35 * fine * (1 - .8 * wet)
    d, w = spots(g.r, 420, 19, .22)
    stone = step(1, .86, d)
    tone = g.r.uniform(.7, 1.25, 420)[w][..., None]
    c = c * (1 - .45 * step(1.35, 1.0, d) * (1 - stone))[..., None]
    c = np.where((stone > .5)[..., None], rgb(140, 134, 126) * tone * (1 + .05 * fine)[..., None], c)
    h += stone * (2.6 * np.sqrt(np.clip(1 - d * d, 0, 1)) + .3)
    return c, normal_of(h, 1.25), np.clip(.90 - .52 * wet + .02 * fine - .12 * stone, .25, 1)


def litter(seed, needles, twigs, bits, ground, leaves=(), moss=0.0):
    """The floor of a forest, strewn piece by piece. Everything that leaves the picture on one side comes back on the other."""
    g = Noise(seed)
    r = g.r
    pictures.S, was = N, pictures.S
    l = Leaves.__new__(Leaves)
    l.c, l.a, l.h = np.zeros((N, N, 3), np.float32), np.zeros((N, N), np.float32), np.full((N, N), -9.0, np.float32)
    def put(a, b, w0, w1, color, z, bend_=0.0, belly=0.0, rib=.35):
        lo, hi = np.minimum(a, b) - 26, np.maximum(a, b) + 26
        for ox in (0, -N, N):
            for oy in (0, -N, N):
                if hi[0] + ox > 0 and lo[0] + ox < N and hi[1] + oy > 0 and lo[1] + oy < N:
                    l.blade(a + (ox, oy), b + (ox, oy), w0, w1, color, z, bend_, belly, rib)
    D = lambda a: np.array([math.cos(a), math.sin(a)])
    for n, tones, long, wide in needles:
        for i in range(n):
            p, a = r.uniform(0, N, 2), r.uniform(0, 2 * math.pi)
            q = long * r.uniform(.6, 1.2)
            put(p, p + D(a) * q, wide, wide * .5, np.clip(rgb(*tones[r.integers(len(tones))]) * r.uniform(.75, 1.2), 0, 1), r.uniform(0, 1.6), r.uniform(-3, 3), 0, 0)
    for i in range(leaves[0] if leaves else 0):              # flat sprays: a stem with short needles on both sides
        p, a, q = r.uniform(0, N, 2), r.uniform(0, 2 * math.pi), r.uniform(60, 120)
        tone, z = rgb(*leaves[1][r.integers(len(leaves[1]))]) * r.uniform(.8, 1.15), r.uniform(1.2, 2.2)
        bow = r.uniform(-9, 9)
        put(p, p + D(a) * q, 1.4, .8, tone * .7, z, bow, 0, 0)
        for j in range(int(q / 5)):
            t = (j + .5) / int(q / 5)
            e = -1 if j % 2 else 1
            c = p + D(a) * q * t + D(a + math.pi / 2) * bow * 4 * t * (1 - t)
            put(c, c + D(a + e * 1.0) * 17 * (1 - .6 * abs(2 * t - .9)), 1.2, .7, np.clip(tone * r.uniform(.85, 1.15), 0, 1), z + .1, 0, 1.0, 0)
    for i in range(bits):
        p, a, q = r.uniform(0, N, 2), r.uniform(0, 2 * math.pi), r.uniform(8, 30)
        put(p, p + D(a) * q, q * .16, q * .10, rgb(116, 84, 66) * r.uniform(.6, 1.2), r.uniform(1, 2.6), 0, q * .10)
    for i in range(twigs):
        p, a, q, w = r.uniform(0, N, 2), r.uniform(0, 2 * math.pi), r.uniform(50, 210), r.uniform(1.6, 4.2)
        tone = rgb(122, 104, 90) * r.uniform(.55, 1.05)
        z = r.uniform(2.2, 4)
        put(p, p + D(a) * q, w, w * .45, tone, z, r.uniform(-12, 12), 0, 0)
        for j in range(r.integers(0, 3)):
            c = p + D(a) * q * r.uniform(.3, .85)
            put(c, c + D(a + r.choice([-1, 1]) * r.uniform(.5, 1.0)) * q * r.uniform(.2, .4), w * .55, w * .2, tone, z - .2)
    pictures.S = was
    under = mix(rgb(*ground[0]) * np.ones((N, N, 1)), rgb(*ground[1]), step(-1.4, 1.4, g(30, 30, 1.2))) * (1 + .08 * g(180, 180, .9))[..., None]
    on = l.h > -5
    h = np.where(on, l.h * 1.1, -.6 + .5 * g(40, 40, 1.2))
    c = np.where(on[..., None], l.c, under)
    soft = np.fft.irfft2(np.fft.rfft2(h) * np.exp(-((np.fft.rfftfreq(N, 1 / N)[None, :] ** 2 + np.fft.fftfreq(N, 1 / N)[:, None] ** 2) / 90 ** 2)), (N, N))
    c = c * np.clip(.80 + .17 * (h - soft), .45, 1.12)[..., None]      # what lies low is dark
    if moss:
        k = step(1.35 - moss, 2.1 - moss, g(3, 3, 1.7) + .35 * g(30, 30))
        cushion = g(110, 110, 1.0)
        c = mix(c, rgb(112, 130, 66) * (1 + .22 * cushion + .1 * g(14, 14))[..., None], k * .9)
        h = h * (1 - .6 * k) + k * (2.4 + .8 * cushion + .8 * g(16, 16))
    c = c * (1 + .09 * g(3, 3, 1.8))[..., None]
    return c, normal_of(h, .95), np.clip(.93 + .03 * g(20, 20), .8, 1)


@surface
def Duff():
    """Under redwoods: needles by the million, brown sprays, twigs, some bark."""
    return litter(58, [(5200, ((156, 112, 78), (128, 88, 62), (182, 138, 98), (104, 76, 58)), 26, 1.25)], 46, 110, ((92, 72, 58), (64, 50, 42)), (330, ((150, 100, 66), (126, 84, 58), (170, 124, 82), (108, 104, 62))), .35)


@surface
def Moss():
    g = Noise(66)
    a, b, t = g(9, 9, 1.5), g(46, 46, 1.3), g(170, 170, .95)
    c = mix(rgb(88, 108, 54) * np.ones((N, N, 1)), rgb(150, 164, 88), step(-1.3, 1.6, b + .5 * t))
    c = mix(c, rgb(112, 92, 66), step(.9, 2.0, -a + .3 * b) * .7) * (1 + .16 * t)[..., None]
    return c, normal_of(1.6 * a + 1.3 * b + .8 * t, 1.1), np.clip(.95 + .02 * t, .8, 1)


@surface
def Stone():
    """Boulders and gravel of the creek."""
    g = Noise(73)
    a, b, t = g(4, 4, 1.5), g(26, 26, 1.35), g(170, 170, .95)
    vein = step(.10, .0, np.abs(g(4, 5, 1.7))) * step(-.2, 1, g(3, 3))
    crack = step(.045, .0, np.abs(g(6, 6, 1.45) + .1 * b))
    c = mix(rgb(128, 128, 126) * np.ones((N, N, 1)), rgb(168, 166, 160), step(-1.3, 1.4, b + .5 * a)) * (1 + .09 * t)[..., None]
    c = mix(c, rgb(186, 182, 172), vein * .35)
    c = mix(c, rgb(62, 60, 58), crack * .8)
    c = mix(c, rgb(118, 128, 92), step(.8, 2.0, g(5, 5) + .2 * t) * .55)
    return c, normal_of(1.4 * a + .9 * b + .35 * t - 2.4 * crack, 1.3), np.clip(.82 + .05 * b, .6, 1)


@surface
def Ice():
    """Black ice of a pond: long cracks with frost in them, bubbles, and blown snow that has frozen on."""
    g = Noise(77)
    y, x = np.mgrid[0:N, 0:N].astype(np.float32)
    line = lambda a, w: np.exp(-(a / w) ** 2)
    a, b, c_ = g(2.2, 2.2, 1.35), g(3.4, 3.4, 1.3), g(7, 7, 1.25)
    crack = np.clip(line(a, .020) + .7 * line(b, .022) * step(-.4, .5, a) + .35 * line(c_, .03) * step(.2, 1, b), 0, 1)
    veil = np.clip(.5 * line(a, .16) + .35 * line(b, .14), 0, 1)
    d, _ = spots(g.r, 260, 9, .3)
    bubble = step(1, .75, d) * step(0, .8, g(3, 3))
    frost = step(.35, 1.5, g(4, 4, 1.4) + .35 * g(40, 40, 1.1))
    c = mix(rgb(112, 136, 150) * np.ones((N, N, 1)), rgb(140, 164, 176), step(-1.2, 1.6, g(3, 3)))
    c = mix(c, rgb(206, 220, 230), np.clip(.55 * veil + .8 * crack + .5 * bubble, 0, 1))
    c = mix(c, rgb(226, 232, 240), frost * .75)
    return c, normal_of(.5 * frost + .35 * crack + .1 * g(6, 6), .8), np.clip(.16 + .62 * frost + .35 * crack + .15 * veil, .08, 1)


@surface
def Shake():
    """Split shakes on a roof, eight rows, each of another width: they run down the slope (along v), the rows along u."""
    g = Noise(82)
    r, rows = g.r, 8
    y, x = np.mgrid[0:N, 0:N].astype(np.float32)
    x2 = x + 3 * g(3, 5)
    c, h, rough = np.zeros((N, N, 3), np.float32), np.zeros((N, N), np.float32), np.zeros((N, N), np.float32)
    fibre, hair = g(200, 4, 1.2), g(480, 12, 1.0)
    for k in range(rows):
        cut, q = [0.0], 0.0
        while q < N - 70:
            q += r.uniform(46, 110)
            cut.append(q)
        cut[-1] = N
        cut = np.array(cut)
        i = np.clip(np.searchsorted(cut, x2 % N, side="right") - 1, 0, len(cut) - 2)
        low = r.uniform(-9, 9, len(cut))[i] + 1.6 * g(60, 1)
        top = (y - k * N / rows - low) % N
        on = top < N / rows + 12
        t = top / (N / rows)                                  # 0 = its upper edge, 1 = its lower one
        gap = np.minimum(x2 % N - cut[i], cut[i + 1] - x2 % N)
        one = r.uniform(-1, 1, len(cut))[i]
        cc = mix(rgb(150, 132, 116) * np.ones((N, N, 1)), rgb(184, 174, 162), step(-1.4, 1.4, fibre + one)) * (1 + .15 * one + .07 * hair)[..., None]
        cc = mix(cc, rgb(40, 34, 30), np.clip(step(4, 1, gap) + step(.12, .0, t) * .8 + step(.94, 1.02, t) * .5, 0, 1) * .85)
        hh = 7 * t + .8 * one + .5 * fibre + .25 * hair - 5 * step(4, 1, gap)
        c, h = np.where(on[..., None], cc, c), np.where(on, hh, h)
    green = step(.6, 1.9, g(3, 4) + .25 * g(60, 60))
    c = mix(c, rgb(104, 118, 68), green * .65)
    return c, normal_of(h, .9), np.clip(.86 + .06 * fibre, .6, 1)


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:]
    out, names = args[0], args[1:] or list(SURFACES)
    looks = []
    for n in names:
        c, nrm, rough = SURFACES[n]()
        c = np.clip(c, 0, 1).astype(np.float32)
        for what, a, end in (("color", c, "png"), ("normal", nrm, "png"), ("rough", np.broadcast_to(rough, (N, N)), "png")):
            kit.save(os.path.join(out, f"s_{n}_{what}.{end}"), a)
        d = np.array([-.55, .45, .70])                        # as if lit from the upper left, twice, to see whether it repeats
        lit = np.clip((nrm * 2 - 1) @ d, 0, 1)[..., None] * 1.15 + .12
        p = np.clip(c * lit, 0, 1)
        looks.append(np.tile(p, (2, 2, 1))[::2, ::2][:, :])
        print("SURFACE", n, "mean", np.round(c.mean((0, 1)) * 255))
    while len(looks) % 4:
        looks.append(np.zeros_like(looks[0]))
    kit.save(os.path.join(out, "surfaces.png"), np.concatenate([np.concatenate(looks[i:i + 4], 1) for i in range(0, len(looks), 4)], 0)[::2, ::2])
