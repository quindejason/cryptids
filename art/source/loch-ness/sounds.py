# sounds.py : the Loch Ness Monster's sounds and its village's.   ln.sh loch-ness/sounds.py
#   It has no roar. hiss  a goose the size of a bus.   snap-strike  the neck lets go: air, then jaws.   blow  it comes up and breathes out, as a seal does
#   slide    one heave of a wet belly over stones.   stroke  one beat of the flippers, heard under water.   dive  the water closes over it
#   snap     jaws on somebody.   gulp  and down.
#   lapping  small water under planks, a loop.   drip, splash  one drop in the boathouse, and a fish. Perhaps
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import synth
from synth import *

synth.start(1934)
noise = lambda n: synth.rng.standard_normal(n)
u_ = synth.rng.uniform
one = lambda a: a / (np.max(np.abs(a)) + 1e-9)
SHORE = dict(seconds=1.5, wet=.11, dark=1900, early=((.21, .07), (.37, .05)))      # open water, and a hill on the other side


def shore(x, **o):
    return room(x, **{**SHORE, **o})


def near(x, wet=.06):                         # what happens again and again stays short and dry
    return room(x, .5, wet, 2200)


def bubble(f=None, long=.09, up=1.5):
    """Air that leaves water: a small tone that climbs and is gone."""
    f = f or np.exp(u_(np.log(260), np.log(1500)))
    n = T(long * 2.4)
    return np.sin(2 * np.pi * f * (n + (up - 1) * n * n / (2 * long * 2.4))) * np.exp(-n / (long * .45)) * smooth(0, .004, n)


def slosh(long, lo, hi, a=.25, times=1.0):
    """Water that moves: soft noise that swells, with bubbles on its back."""
    n = T(long)
    x = one(band(noise(len(n)), lo, hi)) * smooth(0, long * a, n) * (1 - smooth(long * a, long, n)) ** 1.6
    x *= 1 + .35 * np.sin(2 * np.pi * (5 + 3 * n) * n + u_(0, 6))
    for _ in range(int(16 * long * times)):
        put(x, long * min(.95, a * .6 + abs(synth.rng.normal(0, .3))), bubble(), u_(.04, .22))
    return x


# ------------------------------------------------------------------ its throat
def hiss(long, keys, wide=1.0):
    n = T(long)
    loud = path(keys, n)
    x = .9 * one(band(noise(len(n)), 1500, 4200)) + .55 * one(band(noise(len(n)), 3800, 9000)) + .35 * one(band(noise(len(n)), 350, 1100))
    flutter = 1 + .30 * np.sin(2 * np.pi * (31 - 6 * n) * n) + .18 * np.sin(2 * np.pi * 7.3 * n + 1)
    rattle = np.maximum(0, np.sin(2 * np.pi * (19 + 5 * n) * n)) ** 6                 # loose skin at the back of it
    return (x * flutter * loud + .5 * one(band(noise(len(n)), 500, 1900)) * rattle * loud ** 2) * wide


t = T(2.7)
low = np.sin(2 * np.pi * (41 - 4 * t) * t) * path([(0, 0), (.3, .7), (1.1, 1), (2.6, 0)], t) * (1 + .5 * np.sin(2 * np.pi * 13 * t))
throat = voice(2.7, [(0, 58), (.5, 74), (2.7, 40)], [(0, 480, 900, 2300), (.5, 760, 1240, 2700), (2.7, 420, 820, 2100)], [(0, 0), (.35, .8), (1.2, 1), (2.6, 0)], [(0, .8), (.6, .75), (2.7, .95)], tilt=.9, size=.6, rough=.9)
x = hiss(2.7, [(0, 0), (.10, .35), (.42, 1), (1.3, .85), (1.9, .45), (2.6, 0)]) * .8 + .5 * one(throat) + .55 * low
save("hiss", shore(one(x)), .92, .4)

# the strike: it draws air in, the neck comes, and the jaws close at 0.46
t = T(1.3)
draw = hiss(1.3, [(0, 0), (.06, .3), (.30, .5), (.38, 0), (1.3, 0)]) * .5
whip = sum(one(band(noise(len(t)), 260 * k, 2600 * k)) * np.exp(-((t - .425 - .012 * i) / .042) ** 2) for i, k in enumerate((1.0, 1.4)))


def clack(hard=1.0):                         # two rows of teeth, bone behind them, and it is wet
    n = T(.45)
    c = sum(a * np.sin(2 * np.pi * f * n + f) * np.exp(-n * d) for f, a, d in ((168, 1.2, 26), (412, .9, 40), (905, .8, 62), (1730, .55, 90), (2890, .4, 130)))
    c += 1.4 * one(band(noise(len(n)), 900, 7000)) * np.exp(-n * 120)
    for i in range(9):
        put(c, .004 + abs(synth.rng.normal(0, .012)), one(band(noise(260), 1500, 8000)) * np.exp(-np.arange(260) / 40), u_(.2, .6))
    return one(c) * hard


x = .35 * one(draw) + .7 * one(whip)
put(x, .455, clack(), 1.0)
put(x, .47, slosh(.5, 500, 3000, .1), .22)
save("snap-strike", near(x, .09), .93, .25)

x = np.zeros(int(1.3 * RATE))
put(x, .02, clack(), 1.0)
n = T(.9)
crush = np.zeros(len(n))
for i in range(22):
    put(crush, .03 + synth.rng.exponential(.12), one(band(noise(500), 500, 3600)) * np.exp(-np.arange(500) / 90), u_(.2, .8))
put(x, .03, one(crush), .45)
put(x, .05, slosh(.7, 250, 1800, .15, 2), .5)
save("snap", near(x, .09), .93, .25)

# down it goes: the throat opens, a wet gulp that falls, a second smaller one, and air that has to get out
x = np.zeros(int(2.2 * RATE))
for at, g, f in ((.05, 1.0, 1.0), (.62, .55, .86)):
    n = T(.42)
    glug = np.sin(2 * np.pi * np.cumsum(path([(0, 420 * f), (.07, 210 * f), (.2, 96 * f), (.42, 70 * f)], n)) / RATE) * path([(0, 0), (.015, 1), (.16, .7), (.42, 0)], n)
    put(x, at, glug, g)
    put(x, at, slosh(.45, 180, 1500, .12, 3), .5 * g)
    put(x, at + .05, one(band(noise(len(n)), 60, 260)) * np.exp(-n * 12), .6 * g)
put(x, 1.15, hiss(.9, [(0, 0), (.15, .5), (.5, .25), (.9, 0)]), .16)
save("gulp", near(x, .10), .9, .3)

# it comes up: water runs off, and it blows
t = T(3.4)
x = np.zeros(len(t))
put(x, 0, slosh(1.0, 200, 1500, .4, 1.5), .4)
blow = one(band(noise(len(t)), 260, 2600)) * path([(0, 0), (.42, 0), (.50, 1), (.72, .62), (1.25, .12), (1.5, 0)], t) * (1 + .25 * np.sin(2 * np.pi * 23 * t))
pull = one(band(noise(len(t)), 500, 3400)) * path([(1.7, 0), (2.0, .3), (2.5, .42), (2.62, 0)], t)
x += blow + pull * .8
for i in range(26):                          # and it drips
    put(x, 1.0 + synth.rng.exponential(.7), bubble(u_(900, 2400), .035, 1.2), u_(.03, .14))
save("blow", shore(x, wet=.16), .85, .4)

# ------------------------------------------------------------------ how it gets about
for k in range(2):
    t = T(1.15)
    drag = one(band(noise(len(t)), 160, 1500)) * path([(0, 0), (.12, .5), (.42, 1), (.75, .35), (1.1, 0)], t)
    drag *= .6 + .4 * np.sin(2 * np.pi * (11 + 6 * t) * t + k)
    stones = np.zeros(len(t))
    for i in range(70):
        p = .12 + .62 * u_(0, 1) ** .8
        f = u_(700, 2600)
        m = T(.05)
        put(stones, p, np.sin(2 * np.pi * f * m) * np.exp(-m * 130) + .5 * one(band(noise(len(m)), 1500, 6000)) * np.exp(-m * 200), u_(.1, 1))
    thud = np.sin(2 * np.pi * (58 - 14 * t) * t) * np.exp(-((t - .10) / .07) ** 2) + .7 * one(band(noise(len(t)), 50, 240)) * np.exp(-((t - .12) / .08) ** 2)
    x = .55 * drag + .38 * one(stones) + .9 * one(thud)
    put(x, .5, slosh(.5, 300, 2400, .3, 2), .22)
    save("slide-%d" % (k + 1), near(x), .88, .15)

t = T(1.5)
x = one(band(noise(len(t)), 90, 620)) * path([(0, 0), (.35, 1), (.7, .4), (1.4, 0)], t)
for i in range(18):
    put(x, .25 + abs(synth.rng.normal(0, .3)), bubble(u_(180, 700), .07), u_(.05, .3))
save("stroke", near(x), .8, .2)

x = np.zeros(int(3.6 * RATE))
put(x, 0, slosh(1.3, 180, 2600, .35, 3), 1.0)
put(x, .55, slosh(1.5, 90, 700, .3, 2), .9)
n = T(.9)
put(x, .75, np.sin(2 * np.pi * np.cumsum(path([(0, 130), (.25, 62), (.9, 44)], n)) / RATE) * path([(0, 0), (.05, 1), (.9, 0)], n), .8)   # a hole in the water that shuts
for i in range(34):
    put(x, 1.0 + 1.8 * u_(0, 1) ** 1.5, bubble(u_(220, 900), .08), u_(.05, .3) * (1 - i / 40))
save("dive", shore(x, wet=.2), .88, .5)

# ------------------------------------------------------------------ the village
long = 20.0
x = np.zeros(int(long * RATE))


def around(at, y, g):                        # what runs over the end comes in again at the start
    i = (int(at * RATE) + np.arange(len(y))) % len(x)
    np.add.at(x, i, y * g)


x += .10 * one(shape(noise(len(x)), lambda f: 1 / (1 + (f / 240) ** 2) * (f > 40), circle=True)) * (1 + .4 * np.sin(2 * np.pi * np.arange(len(x)) / RATE * 3 / long))
at = 0
while at < long - .3:
    g = u_(.3, 1)
    around(at, slosh(u_(.5, 1.1), u_(150, 260), u_(700, 1500), .3, .5), .42 * g)
    n = T(.16)                               # it slaps wood
    around(at + .16, np.sin(2 * np.pi * u_(150, 240) * n) * np.exp(-n * 30) + .5 * one(band(noise(len(n)), 200, 900)) * np.exp(-n * 34), .22 * g)
    if u_(0, 1) < .4:
        for j in range(int(u_(2, 6))):
            around(at + .25 + j * u_(.05, .11), bubble(u_(300, 900)), .10 * g)
    at += u_(.75, 2.1)
save("lapping", x, .62, 0)

x = np.zeros(int(2.4 * RATE))
put(x, .02, bubble(980, .05, 1.35), 1)
put(x, .035, bubble(1760, .03, 1.2), .4)
put(x, .02, one(band(noise(600), 1500, 7000)) * np.exp(-np.arange(600) / 60), .25)
save("drip", room(x, 1.7, .22, 3200, ((.06, .3), (.11, .2))), .7, .4)

x = np.zeros(int(2.6 * RATE))
put(x, .02, one(band(noise(int(.3 * RATE)), 300, 5000)) * np.exp(-T(.3) * 20), 1)
n = T(.3)
put(x, .05, np.sin(2 * np.pi * np.cumsum(path([(0, 240), (.1, 110), (.3, 80)], n)) / RATE) * np.exp(-n * 12), .9)
put(x, .12, slosh(1.1, 300, 3400, .15, 3), .6)
save("splash", shore(x, seconds=2.4, wet=.24, dark=1500), .8, .4)

# a flash bulb of 1934: the shutter, a dull pop, magnesium that fizzles out, and the glass that cracks as it cools
x = np.zeros(int(1.7 * RATE))
for at, f in ((.02, 2600), (.05, 1700)):
    n = T(.03)
    put(x, at, one(band(noise(len(n)), f * .6, f * 1.8)) * np.exp(-n * 260), .4)
n = T(.4)
put(x, .06, one(band(noise(len(n)), 120, 1500)) * np.exp(-n * 34) + .8 * np.sin(2 * np.pi * np.cumsum(path([(0, 210), (.06, 95), (.4, 70)], n)) / RATE) * np.exp(-n * 24), 1)
n = T(.9)
put(x, .07, one(band(noise(len(n)), 2600, 11000)) * path([(0, 1), (.07, .42), (.9, 0)], n), .4)
for i in range(9):
    n = T(.05)
    f = u_(3400, 7200)
    put(x, .3 + 1.1 * u_(0, 1) ** 1.6, np.sin(2 * np.pi * f * n) * np.exp(-n * 150), u_(.03, .12))
save("flash", near(x), .85, .2)

if "pictures" in sys.argv:
    pictures(["hiss", "snap-strike", "snap", "gulp", "blow", "slide-1", "stroke", "dive", "drip", "splash"], "ln-sounds.png")
