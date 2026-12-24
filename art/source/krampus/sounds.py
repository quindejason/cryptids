# sounds.py : Krampus's sounds and his village's.   kr.sh krampus/sounds.py
#   bells-idle  he rocks from hoof to foot.   bells-walk  he comes down the lane, clack and thud.   bells-stop  the same, and then nothing
#   swat     the birch: a creak, the swing, twigs.   roar  the beast, with every bell he has.   breath  what the caught one hears
#   chain-whirl, chain-hit   his chain: twice round his head, and home.   list  one claw down a page
#   bells-step  one step of his: what the bells do.   hoof     one step on stone.   music-box   the village's tune. It is ours. It runs down, and the last note is wrong
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import synth
from synth import *

synth.start(1987)
noise = lambda n: synth.rng.standard_normal(n)
u_ = synth.rng.uniform
LANE = dict(seconds=1.7, wet=.26, dark=3000, early=((.09, .32), (.17, .20), (.29, .12)))     # stone houses on both sides


def lane(x, **o):
    return room(x, **{**LANE, **o})


# ------------------------------------------------------------------ bells: hammered iron, dull and big. No two agree
SIX = [(178, 1.0), (214, .95), (247, .9), (306, .85), (371, .75), (452, .65)]


def strike(f, hard, damp=1.0):
    t = T(1.5)
    x = np.zeros(len(t))
    for k, a, d in ((1, 1, 5.5), (1.48, .8, 7), (2.09, .75, 9), (2.71, .6, 12), (3.62, .5 * hard, 16), (5.05, .42 * hard, 24), (7.3, .30 * hard, 38)):
        x += a * np.sin(2 * np.pi * f * k * (1 + .002 * np.sin(k)) * t + k * 3) * np.exp(-t * d * damp)
    return x * hard + .5 * hard ** 2 * band(noise(len(t)), 1200, 6000) * np.exp(-t * 150)


def shake(track, at, force, spread=.16, damp=1.0):
    """One jolt goes through all six. Each clapper hits when it likes, some twice."""
    for f, g in SIX:
        for _ in range(1 + (synth.rng.random() < .55 * force) + (synth.rng.random() < .3 * force)):
            h = force * u_(.45, 1)
            put(track, at + abs(synth.rng.normal(0, spread)), strike(f * u_(.995, 1.005), h, damp * u_(.9, 1.3)), g * h)


t = T(4.2)
idle = np.zeros(int(5.4 * RATE))
for at, f in ((.2, .5), (1.35, .32), (2.5, .55), (3.5, .25)):
    shake(idle, at, f, .22)
low = voice(4.2, [(0, 52), (1.4, 60), (2.2, 48), (4.2, 44)], [(0, 380, 800, 2000), (1.4, 520, 950, 2100), (4.2, 360, 760, 1900)], [(0, 0), (.9, .8), (1.5, .4), (1.9, 0), (2.4, .7), (3.6, .3), (4.2, 0)], [(0, .5), (4.2, .5)], tilt=1.2, size=.62, rough=.9)
idle = idle / np.max(np.abs(idle))
put(idle, .3, low / np.max(np.abs(low)), .34)
save("bells-idle", lane(idle), .8, .5)


def hoof(hard=1.0):                                    # clack: two halves of a hoof on stone
    t = T(.35)
    x = np.zeros(len(t))
    for at, g in ((0, 1), (.013, .7)):
        n = T(.3)
        k = band(noise(len(n)), 700, 5200) * np.exp(-n * 95) + .9 * np.sin(2 * np.pi * 1180 * n) * np.exp(-n * 70) + .8 * np.sin(2 * np.pi * 640 * n) * np.exp(-n * 48) + 1.1 * np.sin(2 * np.pi * 115 * n) * np.exp(-n * 30)
        put(x, at, k, g)
    return x * hard


def paw(hard=1.0):                                     # thud: the soft foot, and claws that touch after it
    t = T(.5)
    x = 1.6 * np.sin(2 * np.pi * (62 + 26 * np.exp(-t * 30)) * t) * np.exp(-t * 15) + .5 * band(noise(len(t)), 120, 900) * np.exp(-t * 26)
    for i in range(4):
        put(x, .045 + i * .016, band(noise(900), 2200, 6500) * np.exp(-np.arange(900) / 130), .16)
    return x * hard


save("hoof", room(hoof(), .5, .10, 4200), .85, .1)


def walk(long, beat, stop=None, near=(0.5, 1.0)):
    x, i, at = np.zeros(int((long + 1.6) * RATE)), 0, .25
    while at < (stop or long):
        g = near[0] + (near[1] - near[0]) * at / long
        put(x, at, hoof() if i % 2 == 0 else paw(), .30 * g)
        shake(x, at + .03, (.75 if i % 2 == 0 else .5) * (.7 + .3 * g), .07)
        at += beat * (.92 if i % 2 == 0 else 1.08)     # the limp: hoof, foot. hoof, foot
        i += 1
    return x


save("bells-walk", lane(walk(7.0, .78, near=(.35, 1.0)), wet=.34), .85, .9)
x = walk(4.4, .78, 4.2)
cut = int(4.42 * RATE)
x[cut:] *= np.exp(-np.arange(len(x) - cut) / (RATE * .035))   # a hand closes round every clapper
save("bells-stop", lane(x, wet=.16, seconds=.9), .85, .5)

# ------------------------------------------------------------------ the birch
t = T(1.25)
creak = np.zeros(len(t))
for i in range(26):
    put(creak, .02 + .36 * (i / 26) ** .8, band(noise(700), 900, 3600) * np.exp(-np.arange(700) / 90), u_(.3, 1))
swing = sum(band(noise(len(t)), 600 * k, 5200 * k) * np.exp(-((t - .60 - .02 * i) / .055) ** 2) for i, k in enumerate((1.0, 1.25, .85)))
twigs = np.zeros(len(t))
for i in range(60):
    put(twigs, .62 + synth.rng.exponential(.09), band(noise(420), 1800, 9000) * np.exp(-np.arange(420) / 45), u_(.2, 1))
grunt = voice(.7, [(0, 70), (.25, 104), (.7, 58)], [(0, 420, 800, 2000), (.25, 640, 1050, 2300), (.7, 400, 760, 2000)], [(0, 0), (.12, .5), (.26, 1), (.7, 0)], [(0, .2), (.7, .3)], tilt=.95, size=.62, rough=.9)
one = lambda a: a / np.max(np.abs(a))
x = .22 * one(creak) + .75 * one(swing) + .55 * one(twigs)
put(x, .36, one(grunt), .75)
b = np.zeros(int(2.2 * RATE))
put(b, 0, x)
shake(b, .58, .5, .06)
save("swat", room(b, .6, .14), .92, .3)

# ------------------------------------------------------------------ his voice, with all his bells
FO = [(0, 380, 760, 2000), (.45, 700, 1080, 2350), (1.5, 640, 960, 2250), (2.4, 380, 740, 1950)]
a = voice(2.4, [(0, 62), (.35, 116), (1.2, 98), (2.4, 46)], FO, [(0, 0), (.18, .8), (.5, 1), (1.5, .85), (2.4, 0)], [(0, .25), (1.2, .2), (2.4, .6)], tilt=.82, size=.58, rough=.95)
c = voice(2.4, [(0, 93), (.35, 171), (1.2, 150), (2.4, 70)], FO, [(0, 0), (.25, .5), (.7, 1), (1.4, .6), (2.2, 0)], [(0, .1), (2.4, .1)], tilt=1.0, size=.74, rough=.8)
roar = np.zeros(int(4.0 * RATE))
put(roar, .12, one(a), 1)
put(roar, .12, one(c), .45)
bells = np.zeros(len(roar))
for i in range(11):
    shake(bells, .05 + i * .17, .95 - .03 * i, .045)
save("roar", lane(roar + .5 * one(bells), wet=.30, seconds=2.2), .95, .6)

t = T(3.2)
br = band(noise(len(t)), 180, 1300) * (smooth(0, .8, t) * (1 - smooth(1.0, 1.4, t))) + .9 * band(noise(len(t)), 120, 800) * (smooth(1.6, 1.9, t) * (1 - smooth(2.0, 3.1, t)))
br *= 1 + .55 * np.sin(2 * np.pi * 27 * t)
wet = np.zeros(len(t))
for i in range(12):                                    # a tongue that is too long for its mouth
    n = T(.05)
    put(wet, 1.35 + i * .028 + u_(0, .012), np.sin(2 * np.pi * (380 + 900 * n / .05) * n) * np.exp(-n * 90), u_(.3, 1))
save("breath", room(one(br) + .5 * one(wet), .5, .12, 3000), .8, .3)


# ------------------------------------------------------------------ the chain
def link(f=None):
    f = f or u_(1500, 3600)
    n = T(.22)
    return sum(a * np.sin(2 * np.pi * f * k * n + k) * np.exp(-n * d) for k, a, d in ((1, 1, 42), (1.73, .7, 55), (2.6, .5, 70))) + .6 * band(noise(len(n)), 2500, 9000) * np.exp(-n * 180)


whirl = np.zeros(int(1.5 * RATE))
for i in range(90):
    p = u_(0, 1.15)
    put(whirl, p, link(), u_(.1, .5) * (.4 + .6 * (np.sin(2 * np.pi * p / .30) > .1)) * (.4 + p))
t = T(1.5)
air = band(noise(len(t)), 260, 2100) * (.5 + .5 * np.sin(2 * np.pi * t / .30 - 1.2)) ** 3 * smooth(0, .3, t) * (1 - smooth(1.05, 1.3, t))
save("chain-whirl", room(one(whirl) * .6 + one(air) * .8, .7, .16), .9, .15)
hit = np.zeros(int(1.6 * RATE))
for i in range(46):
    put(hit, abs(synth.rng.exponential(.10)), link(), u_(.3, 1) * np.exp(-i / 40))
t = T(1.6)
save("chain-hit", lane(one(hit) + .8 * np.sin(2 * np.pi * 74 * t) * np.exp(-t * 14) + .5 * band(noise(len(t)), 300, 2400) * np.exp(-t * 32), wet=.18), .92, .3)

t = T(1.7)                                             # one claw, down a page, and a tap at the bottom
rub = band(noise(len(t)), 1700, 5200) * smooth(.05, .2, t) * (1 - smooth(1.0, 1.12, t)) * (.65 + .35 * np.sign(np.sin(2 * np.pi * (34 + 10 * t) * t)))
for at in (1.3, 1.42):
    put(rub, at, band(noise(1500), 700, 4200) * np.exp(-np.arange(1500) / 170), 2.4)
save("list", room(one(rub), .5, .14), .7, .15)

# ------------------------------------------------------------------ the music box. A small waltz in A minor, wound up for eighteen seconds
TUNE = [(76, 2), (81, 1), (79, 2), (76, 1), (77, 1), (76, 1), (74, 1), (76, 3), (72, 2), (76, 1), (74, 2), (71, 1), (72, 1), (74, 1), (71, 1), (69, 3),
        (76, 2), (81, 1), (83, 2), (79, 1), (81, 1), (79, 1), (77, 1), (76, 3), (74, 1), (72, 1), (71, 1), (70, 3)]
BASS = [57, 52, 50, 52, 57, 55, 52, 57, 57, 52, 53, 48, 50, 46]


def comb(midi, long=2.2):
    t = T(long)
    f = hz(midi) * (1 + synth.rng.normal(0, .0012))
    x = sum(a * np.sin(2 * np.pi * f * k * t) * np.exp(-t * d) for k, a, d in ((1, 1, 2.4), (2.002, .32, 4.5), (3.01, .16, 8), (6.27, .22, 13), (9.8, .08, 26)))
    return x + .10 * band(noise(len(t)), 2500, 8000) * np.exp(-t * 260)


beat, at, count, track = .36, .1, 0, np.zeros(int(26 * RATE))
for m, b in TUNE:
    if count % 3 == 0:
        k = BASS[count // 3]
        put(track, at, comb(k + 12), .5)
        put(track, at + beat, comb(k + 19, 1.2), .20)
        put(track, at + 2 * beat, comb(k + 19, 1.2), .18)
    put(track, at + u_(0, .012), comb(m), .9)
    for i in range(b):
        at += beat
        count += 1
        beat *= 1 + .034 * max(0, (count - 26) / 16) ** 1.6          # the spring runs down
print("the music box stops at", round(at, 2))
save("music-box", room(track[:int((at + 1.4) * RATE)], 1.5, .24, dark=5200, early=((.05, .2),)), .7, 1.0)
pictures(["bells-idle", "bells-walk", "bells-stop", "swat", "roar", "breath", "chain-whirl", "chain-hit", "list", "music-box"], "sounds.png")

# one step's worth of bells, for every step he takes in the game
for i in (1, 2, 3):
    x = np.zeros(int(1.5 * RATE))
    shake(x, .02, .7, .05, 1.35)
    save("bells-step-%d" % i, room(x, .7, .16), .7, .3)
