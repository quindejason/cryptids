# sounds.py : the Yeti's voice, and the sounds of his mountain.   yt.sh yeti/sounds.py FX
#   FX = the folder with the recordings we made in ElevenLabs for Bigfoot (see the README of ../bigfoot). He is Bigfoot's bigger cousin: the takes that Bigfoot doesn't use, a third
#   slower and much deeper, two throats at once, with ice in the breath and the wind of his mountain under it.
#   yeti-voice     three roars, the whiteout (the long breath, the roar, the wind that comes with it), a far roar with its echo off the other side of the valley, three breaths, a sniff, his blow, a squeeze
#   yeti-mountain  one charge, five charges down the ridge, the avalanche, four steps in deep snow, a slab that cracks, a crate of dynamite, the plunger, a fuse
import os, sys
sys.path[:0] = [os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools")]
import synth
from synth import *

synth.start(1951)
FX = sys.argv[sys.argv.index("--") + 2]
u_ = synth.rng.uniform
noise = lambda n: synth.rng.standard_normal(n)


def rec(name, a, b, to=None, fade=(.02, .12), even=0.0):
    with wave.open(os.path.join(FX, name + ".wav")) as w:
        r, c = w.getframerate(), w.getnchannels()
        x = np.frombuffer(w.readframes(w.getnframes()), "<i2").reshape(-1, c).mean(1) / 32768
    x = np.interp(np.arange(int((b - a) * RATE)) / RATE + a, np.arange(len(x)) / r, x, right=0)
    if even:
        e = np.sqrt(np.convolve(x * x, np.ones(2400) / 2400, "same")) + 1e-4
        x = x * (e / e.max() + .004) ** -even
    ends(x, *fade)
    if to:
        n = int(.05 * RATE)
        e = np.sqrt((x[:len(x) // n * n].reshape(-1, n) ** 2).mean(1))
        x = x * to / np.sqrt((e[e > e.max() * .4] ** 2).mean())
    return np.tanh(x * 1.1) / 1.1


def ends(x, a, b):
    n, m = int(a * RATE), int(b * RATE)
    x[:n] *= smooth(0, 1, np.linspace(0, 1, n))
    x[-m:] *= smooth(0, 1, np.linspace(0, 1, m))[::-1]
    return x


def deep(x, by, more=0.0, low=80):
    y = np.interp(np.arange(int(len(x) / by)) * by, np.arange(len(x)), x)
    return shape(y, lambda f: 1 + more * np.exp(-((np.maximum(f, 1) - low) / 50) ** 2))


def two(x, by, more):
    """two throats: the same roar twice, one of them slower and lower, and a rattle over both"""
    a, b = deep(x, by, more), deep(x, by * .80, more)
    n = min(len(a), len(b))
    t = np.arange(n) / RATE
    rattle = 1 + .28 * np.sin(2 * np.pi * (21 * t + .8 * np.sin(2 * np.pi * 1.7 * t)))
    y = (a[:n] + .62 * b[:n]) * rattle
    return ends(y / np.abs(y).max(), .004, .35)


def wind(long, lo=180, hi=900, howl=.5, rise=None):
    n = int(long * RATE)
    t = np.arange(n) / RATE
    y = band(noise(n), lo, hi) * (1 + .4 * np.sin(2 * np.pi * .31 * t + 1))
    f = 430 + 130 * np.sin(2 * np.pi * .23 * t) + 60 * np.sin(2 * np.pi * .71 * t + 2)
    y = y / np.abs(y).max() + howl * .35 * np.sin(2 * np.pi * np.cumsum(f) / RATE) * band(np.abs(noise(n)), .1, 6)[:n]
    return y / np.abs(y).max() * (rise(t) if rise else 1)


def lay(slots, name):
    y = np.zeros(int(sum(s for _, s, _ in slots) * RATE))
    at = 0
    for what, long, x in slots:
        x = x[:int((long - .06) * RATE)].copy()
        x[-900:] *= np.linspace(1, 0, 900)
        put(y, at, x)
        e = np.convolve(x ** 2, np.ones(2205) / 2205, "same")
        print("SLOT %-14s %-9s from %5.2f, stop after %.2f, loudest at %.2f, peak %.2f" % (name, what, at, len(x) / RATE, np.argmax(e) / RATE, np.abs(x).max()))
        at += long
    save(name, y, np.abs(y).max() if np.abs(y).max() < .95 else .95, 0)


# ------------------------------------------------------------------ his voice
def whiteout():                                        # 0.0 breathes in, 0.95 roars (the frame on which he comes down, moves.py), and then the wind is there
    y = np.zeros(int(6.4 * RATE))
    t = T(.9)
    air = band(noise(len(t)), 260, 2400) * smooth(0, .82, t) ** 1.6 * smooth(.9, .84, t)
    put(y, 0, air / np.abs(air).max(), .34)
    put(y, .93, two(rec("roar3", .3, 4.9, .24), .76, .8), .74)
    put(y, .95, thump(1.6, 31, 3.0), .62)
    put(y, .9, wind(5.4, 200, 1500, .6, lambda t: smooth(0, .7, t) * smooth(5.4, 3.2, t)), .42)
    return y


def thump(long, f, k):
    t = T(long)
    return np.sin(2 * np.pi * (f * t + k * (1 - np.exp(-t * 13)))) * np.exp(-t * 3.4 / long * 1.4) * smooth(0, .004, t)


def breath(a, b):                                      # with ice in it: the air whistles past two tusks
    x = deep(rec("breath1", a, b, .2, (.1, .25), .5), .80, .4)
    t = np.arange(len(x)) / RATE
    e = np.sqrt(np.convolve(x * x, np.ones(2205) / 2205, "same"))
    whistle = band(noise(len(x)), 1900, 2500)
    return x + whistle / np.abs(whistle).max() * e * .55 * (1 + .5 * np.sin(2 * np.pi * 9 * t))


def sniff():
    y = np.zeros(int(1.5 * RATE))
    for at, k, long in ((0, .6, .16), (.24, .75, .16), (.50, 1, .42)):
        t = T(long)
        x = band(noise(len(t)), 500, 3600) * smooth(0, .03, t) * smooth(long, long * .5, t) * (1 + .6 * np.sin(2 * np.pi * 34 * t))
        put(y, at, x / np.abs(x).max(), .42 * k)
    return y


def squeeze():                                         # the hug: ice that cracks, then ribs
    y = np.zeros(int(1.5 * RATE))
    for i in range(26):
        n = T(u_(.004, .022))
        at = abs(synth.rng.normal(.10, .16)) if i < 18 else .22 + abs(synth.rng.normal(0, .10))
        put(y, at, band(noise(len(n)), 900 if i < 18 else 260, 6000 if i < 18 else 1900) * np.exp(-n * 160), u_(.10, .42))
    put(y, 0, thump(.7, 52, 1.0), .5)
    return np.tanh(y * 1.3)


blow = rec("strike1", 0, .62, .3, (.004, .2), .1)
t = T(.5)
air = band(noise(len(t)), 80, 700) * np.exp(-((t - .29) / .085) ** 2)
hit = np.zeros(int(1.35 * RATE))
put(hit, 0, air / np.abs(air).max(), .46)
put(hit, .29, deep(blow, .86, .5))
put(hit, .02, two(rec("roar4", .55, 1.05, .2, (.03, .25)), .84, .4), .32)

far = two(rec("roar4", .35, 4.4, .24), .70, .5)
far = band(np.concatenate([far, np.zeros(int(4.5 * RATE))]), 60, 900)
echo = far.copy()
for at, k in ((.85, .55), (1.9, .34), (3.1, .20)):     # the other side of the valley answers
    put(echo, at, band(far, 60, 600), k)
echo = ends(echo / np.abs(echo).max() * .62, .06, 2.0)


# ------------------------------------------------------------------ his mountain
def bang(seed_=0, far_=0.0):                           # dynamite in rock and snow: a crack you feel, a dull boom, and stones that come down
    t = T(3.2)
    y = 1.1 * np.sin(2 * np.pi * (29 * t + 4.2 * (1 - np.exp(-t * 11)))) * np.exp(-t * 2.4) * smooth(0, .003, t)
    y += .75 * band(noise(len(t)), 30, 260) * np.exp(-t * 4.5) + .55 * band(noise(len(t)), 300, 5000) * np.exp(-t * 30) * (1 - far_)
    y += .20 * band(noise(len(t)), 120, 900) * np.exp(-t * 1.6)
    for _ in range(60):
        n = T(u_(.01, .05))
        put(y, .35 + abs(synth.rng.normal(.3, .55)), band(noise(len(n)), 300, 3200) * np.hanning(len(n)), u_(.02, .13) * (1 - far_))
    y = np.tanh(y * 1.6)
    y = room(y / np.abs(y).max(), 2.2, .2, 1300, ((.42, .24), (.95, .16), (1.7, .09)))
    return ends(y / np.abs(y).max() * .86, .001, .4)


def chain():                                           # five of them, along the ridge, one after another
    y = np.zeros(int(6.8 * RATE))
    for i, at in enumerate((0, .55, 1.05, 1.65, 2.1)):
        put(y, at, bang(i, .1 * i), (1, .8, .9, .75, 1)[i])
    return np.tanh(y * 1.1) * .88


def slide():                                           # an avalanche: it cracks, for a second nothing, then it comes. Nearest at 8 s, gone at 15
    n = int(16 * RATE)
    t = np.arange(n) / RATE
    up, down = smooth(1.2, 7.6, t) ** 1.5, smooth(15.8, 9.5, t)
    y = 1.1 * band(noise(n), 22, 95) + .75 * band(noise(n), 90, 380) * (.4 + .6 * up) + .42 * band(noise(n), 380, 2600) * up ** 2
    y = y / np.abs(y).max() * up * down * (1 + .22 * np.sin(2 * np.pi * 3.1 * t) * np.sin(2 * np.pi * .7 * t))
    put(y, 0, crack(), .85)
    for _ in range(46):                                # blocks as big as cars
        put(y, 3.5 + synth.rng.beta(3, 2.4) * 9, thump(u_(.3, .7), u_(38, 70), 1.4), u_(.10, .42))
    return np.tanh(y * 1.7) * .92


def crack():                                           # a slab lets go: a rifle shot under your feet, and it runs away over the slope
    t = T(1.8)
    y = band(noise(len(t)), 200, 7000) * np.exp(-t * 70) + 1.0 * np.sin(2 * np.pi * (64 * t + 2 * (1 - np.exp(-t * 30)))) * np.exp(-t * 7)
    for i in range(24):
        n = T(u_(.004, .02))
        put(y, .03 + 1.1 * (i / 24) ** 1.5, band(noise(len(n)), 700, 6000) * np.exp(-n * 190), .7 * (1 - i / 26))
    return ends(np.tanh(y / np.abs(y).max() * 1.6), .0005, .3)


def step(i):                                           # a great bare foot in deep snow: it breaks the crust, packs it, and it squeaks
    t = T(.72)
    y = .85 * np.sin(2 * np.pi * (u_(40, 47) * t + 1.3 * (1 - np.exp(-t * 24)))) * np.exp(-t * 9) * smooth(0, .008, t)
    press = band(noise(len(t)), 320, 2300) * np.exp(-((t - .13) / .09) ** 2)
    y += press / np.abs(press).max() * .5 * (1 + .7 * np.sin(2 * np.pi * u_(52, 66) * t))
    for _ in range(34):
        n = T(u_(.002, .009))
        put(y, abs(synth.rng.normal(.10, .08)), band(noise(len(n)), 1200, 7500) * np.hanning(len(n)), u_(.03, .16))
    return y / np.abs(y).max() * .74


def crate():                                           # sticks out of a wooden box, and the box shut again
    y = np.zeros(int(1.3 * RATE))
    for at, f, k in ((0, 320, .6), (.16, 610, .3), (.30, 540, .3), (.42, 580, .28), (.80, 240, .8)):
        n = T(.16)
        put(y, at, sum(a * np.sin(2 * np.pi * f * m * n) * np.exp(-n * d) for m, a, d in ((1, 1, 38), (2.3, .5, 60), (4.1, .3, 90))) + .4 * band(noise(len(n)), 800, 5000) * np.exp(-n * 90), k * .5)
    return y


def plunger():                                         # the T-bar goes down: a long ratchet and a clack
    y = np.zeros(int(1.2 * RATE))
    for i in range(17):
        n = T(.018)
        put(y, .02 + .40 * (i / 17) ** .8, band(noise(len(n)), 1300, 6500) * np.exp(-n * 260), .28 + .015 * i)
    n = T(.4)
    put(y, .46, sum(a * np.sin(2 * np.pi * f * n) * np.exp(-n * d) for f, a, d in ((182, .7, 26), (930, .4, 34), (2260, .22, 28))) + .6 * band(noise(len(n)), 200, 4000) * np.exp(-n * 90), .8)
    return y


def fuse():                                            # wire pushed into a cap, twisted, and a tap in the snow
    y = np.zeros(int(1.6 * RATE))
    for i in range(9):
        n = T(.05)
        put(y, .05 + i * .09, band(noise(len(n)), 1600, 5200) * np.hanning(len(n)), .20 + .10 * (i % 2))
    put(y, 1.02, step(9)[:int(.4 * RATE)], .6)
    return y


one = sys.argv[-1] if sys.argv[-1] in ("voice", "mountain") else None
if one != "mountain":
    lay([
        ("RoarA", 5.8, two(rec("roar3", .35, 4.9, .24), .84, .7) * .86),
        ("RoarB", 5.8, two(rec("roar1", .45, 4.9, .24), .80, .7) * .86),
        ("RoarC", 5.2, two(rec("roar4", .35, 4.2, .24), .78, .6) * .86),
        ("Whiteout", 6.6, whiteout()),
        ("Far", 9.4, echo),
        ("BreathA", 3.8, breath(.15, 3.1)), ("BreathB", 4.4, breath(5.2, 8.6)), ("BreathC", 3.8, breath(11.8, 14.8)),
        ("Sniff", 1.6, sniff()), ("Attack", 1.5, hit), ("Squeeze", 1.6, squeeze()),
    ], "yeti-voice")
if one != "voice":
    lay([
        ("Bang", 5.4, bang()), ("Chain", 6.9, chain()), ("Avalanche", 16.1, slide()), ("Crack", 1.9, crack()),
        ("StepA", .8, step(0)), ("StepB", .8, step(1)), ("StepC", .8, step(2)), ("StepD", .8, step(3)),
        ("Crate", 1.4, crate()), ("Plunger", 1.3, plunger()), ("Fuse", 1.7, fuse()),
    ], "yeti-mountain")
