# ice.py : the sounds of its kill, and the frost.   w.sh wendigo/ice.py
#   ice-slam   antlers driven into frozen ground: a blow, bone, and the ice that answers (lake ice chirps: high notes travel through it faster than low ones)
#   ice-over   frost that runs over a window. The kill plays it fast, the film slowly and softly
#   scream     its own voice, close by, with everything it has
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import synth
from synth import *

synth.start(77)
R = synth.rng
noise = lambda n: R.standard_normal(n)
one = lambda x: x / np.max(np.abs(x))


def chirp(long, hi, lo, bend=5.0):
    u = T(long)
    f = lo + (hi - lo) * np.exp(-u / long * bend)
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-u / long * 4.2) * smooth(0, .002, u)


def crack(long, lo, hi):
    u = T(long)
    return one(band(noise(len(u)), lo, hi) * np.exp(-u * 5 / long) * (1 + 2 * (R.random(len(u)) > .996)))


def tick(f, long=.22):
    u = T(long)
    return sum(a * np.sin(2 * np.pi * f * k * u + k) * np.exp(-u * d) for k, a, d in ((1, 1, 34), (2.71, .5, 52), (5.2, .25, 80)))


t = T(2.0)
x = np.zeros(len(t))
u = T(.8)
put(x, .0, np.sin(2 * np.pi * np.cumsum(36 + 60 * np.exp(-u * 16)) / RATE) * np.exp(-u * 6.5), 1.0)
put(x, .0, crack(.16, 180, 2600), .85)
for at, f in ((.004, 410), (.017, 545), (.031, 368)):                       # bone, several points one after the other
    v = T(.18)
    put(x, at, sum(a * np.sin(2 * np.pi * f * k * v) * np.exp(-v * d) for k, a, d in ((1, 1, 38), (2.76, .6, 55), (5.4, .35, 80))), .40)
for at, hi, lo, g in ((.02, 5200, 240, .20), (.09, 3900, 180, .13), (.21, 4600, 300, .09), (.38, 3000, 150, .06)):
    put(x, at, chirp(.5, hi, lo), g)
for i in range(26):
    put(x, .05 + R.exponential(.22), crack(R.uniform(.012, .05), 1500, 9000), R.uniform(.05, .28))
save("ice-slam", room(x, 1.3, .20, dark=3800, early=((.07, .12), (.19, .07))), .95, .3)

n = 1.9
x = np.zeros(int((n + .3) * RATE))
for i in range(620):                                                         # more and more of it, and higher
    at = n * R.random() ** .62
    k = at / n
    if R.random() < .72:
        put(x, at, crack(R.uniform(.004, .022), 1400 + 1600 * k, 9000), R.uniform(.05, .35) * (.35 + .65 * k))
    else:
        put(x, at, tick(R.uniform(2200, 3400) * (1 + .7 * k)), R.uniform(.02, .10) * (.4 + .6 * k))
for at, hi, lo, g in ((.25, 3600, 420, .03), (.8, 4400, 500, .035), (1.3, 5000, 380, .05), (1.7, 4200, 200, .09)):
    put(x, at, chirp(.4, hi, lo), g)
t = np.arange(len(x)) / RATE
x += .10 * band(noise(len(x)), 2600, 9000) * smooth(0, n, t) ** 2 * (1 - smooth(n - .05, n + .25, t))
save("ice-over", room(x, .7, .12, dark=6000), .9, .12)

AH, AW, EH = (800, 1250, 2500), (640, 980, 2400), (700, 1700, 2600)
a = voice(1.15, [(0, 260), (.10, 520), (.35, 640), (.75, 560), (1.15, 240)], [(0, *AW), (.12, *EH), (.6, *AH), (1.15, *AW)], [(0, .0), (.05, .8), (.2, 1), (.85, .85), (1.15, 0)], [(0, .30), (.3, .12), (1.15, .3)], tilt=.80, size=.72, rough=.32)
b = voice(1.15, [(0, 96), (.12, 150), (.5, 168), (1.15, 78)], [(0, *AW), (.2, *AH), (1.15, *AW)], [(0, 0), (.06, 1), (.8, .9), (1.15, 0)], [(0, .1), (1.15, .1)], tilt=.85, size=.55, rough=.5)
c = voice(1.15, [(0, 401), (.12, 760), (.4, 905), (.8, 742), (1.15, 330)], [(0, *AH), (1.15, *AH)], [(0, 0), (.1, .7), (.5, 1), (1.15, 0)], [(0, .1), (1.15, .1)], tilt=1.0, size=.8, rough=.2)
x = np.tanh(1.1 * (one(a) + .85 * one(b) + .35 * one(c)))
save("scream", room(band(x, 70, 7000), 1.3, .16, dark=4200, early=((.05, .15), (.23, .07))), .95, .35)
pictures(["ice-slam", "ice-over", "scream"], "ice.png")
