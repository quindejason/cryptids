# sounds.py : the Wendigo's sounds and the siding's.   w.sh wendigo/sounds.py
#   call-here, call-hello   somebody you know, out there in the trees. It isn't. The echo and the last word give it away
#   wail       its own voice.   rake  the attack.   breath  what you hear when it is near: slow ribs, icicles that tick
#   harmonica  one of the crew plays for the hungry ones and loses heart
#   triangle   the dinner bell.   still-cold (loop) the night of the siding.   steam (loop) the engine, waiting
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import synth
from synth import *

synth.start(1913)
noise = lambda n: synth.rng.standard_normal(n)
OPEN = dict(seconds=2.4, wet=.34, dark=2600, early=((.31, .30), (.66, .17), (1.05, .09)))


def far(x, **o):
    return room(x, **{**OPEN, **o})


# ------------------------------------------------------------------ the call. (seconds, F1, F2, F3) of each sound of the mouth
# Checked with the speech recognizer that is in Windows: it understands "hello" and "I am here", also from far away.
AI, IH, M_, HH, EE, ER = (740, 1280, 2450), (420, 1900, 2500), (270, 1050, 2200), (380, 2050, 2700), (370, 2080, 2700), (470, 1330, 1680)
H_, EH, L_, OH, OO = (560, 1750, 2500), (580, 1720, 2480), (390, 1050, 2700), (540, 900, 2400), (400, 780, 2350)


def call(name, long, slow, tilt, size, wrong, mouth, pitch, loud, breath):
    s = lambda keys: [(k[0] * slow, *k[1:]) for k in keys]
    long, wrong, mouth, pitch, loud, breath = long * slow, wrong * slow, s(mouth), s(pitch), s(loud), s(breath)
    x = voice(long, pitch, mouth, loud, breath, tilt=tilt, size=size)
    # what is wrong with it: a second throat under the last word, too low and a little too late
    low = voice(long, [(t, p * .56) for t, p in pitch], mouth, [(t, v * (t > wrong)) for t, v in loud], [(0, 0), (long, 0)], tilt=1.1, size=size * .8, rough=.5)
    y = np.zeros(len(x) + 2600)
    y[:len(x)] = x
    y[2600:2600 + len(low)] += low * .22
    save(name, room(band(y, 240, 4200), 2.4, .3, 2600, ((.42, .22), (.86, .10))), .9, .5)


call("call-here", 1.6, 1.3, .95, 1.0, .7, [(0, *AI), (.13, *AI), (.27, *IH), (.32, *M_), (.41, *M_), (.45, *HH), (.55, *HH), (.78, *EE), (1.0, *ER), (1.6, *ER)],
     [(0, 215), (.15, 232), (.35, 205), (.5, 252), (.72, 272), (1.05, 218), (1.6, 156)],
     [(0, 0), (.04, .9), (.24, .9), (.31, .4), (.40, .4), (.44, .03), (.49, .03), (.55, 1), (.95, .95), (1.25, .5), (1.6, 0)],
     [(0, .02), (.3, .03), (.42, .06), (.45, .4), (.49, .4), (.56, .06), (1.2, .06), (1.6, .12)])
call("call-hello", 1.55, 1.15, 1.2, 1.12, .6, [(0, *H_), (.09, *EH), (.19, *EH), (.26, *L_), (.33, *L_), (.42, *OH), (.8, *OH), (1.2, *OO), (1.55, *OO)],
     [(0, 260), (.15, 272), (.28, 250), (.45, 330), (.8, 318), (1.55, 236)],
     [(0, 0), (.05, .04), (.09, .8), (.2, .8), (.26, .5), (.33, .5), (.42, 1), (.9, .9), (1.2, .5), (1.55, 0)],
     [(0, .4), (.05, .4), (.11, .05), (.9, .05), (1.55, .1)])

# ------------------------------------------------------------------ its own voice: hunger with a very long throat
AH, AW, UH = (700, 1150, 2300), (560, 860, 2200), (420, 760, 2100)
w1 = voice(3.3, [(0, 210), (.5, 300), (1.2, 455), (1.9, 420), (2.6, 270), (3.3, 150)], [(0, *UH), (.6, *AW), (1.3, *AH), (2.2, *AW), (3.3, *UH)],
           [(0, 0), (.35, .5), (1.1, 1), (2.0, .85), (2.8, .4), (3.3, 0)], [(0, .25), (1.2, .2), (3.3, .5)], tilt=.95, size=.72, rough=.42)
w2 = voice(3.3, [(0, 158), (.6, 224), (1.3, 338), (2.0, 312), (2.7, 202), (3.3, 112)], [(0, *UH), (.6, *AW), (1.3, *AH), (2.2, *AW), (3.3, *UH)],
           [(0, 0), (.45, .5), (1.2, 1), (2.1, .8), (2.9, .4), (3.3, 0)], [(0, .1), (3.3, .1)], tilt=1.0, size=.6, rough=.7)
save("wail", far(band(w1 + .6 * w2, 90, 5200), seconds=3.2, wet=.42), .95, .8)

t = T(.95)
hiss = band(noise(len(t)), 700, 6500) * smooth(0, .42, t) * (1 - smooth(.5, .75, t))
growl = voice(.95, [(0, 92), (.45, 138), (.95, 70)], [(0, *UH), (.45, *AH), (.95, *UH)], [(0, 0), (.3, .5), (.5, 1), (.95, 0)], [(0, .1), (.95, .1)], tilt=.8, size=.7, rough=.9)
snap = np.zeros(len(t))
for at, g in ((.56, 1), (.575, .7)):               # teeth that meet
    put(snap, at, band(noise(3000), 900, 5200) * np.exp(-np.arange(3000) / 240), g)
save("rake", room(hiss / np.max(np.abs(hiss)) * .55 + growl * .8 + snap / np.max(np.abs(snap)) * .8, .5, .12), .92, .1)


def tick(f, long=.5):
    u = T(long)
    return sum(a * np.sin(2 * np.pi * f * k * u + k) * np.exp(-u * d) for k, a, d in ((1, 1, 16), (2.71, .5, 26), (5.2, .25, 44)))


t = T(4.6)
ribs = band(noise(len(t)), 260, 1500) * (smooth(0, 1.3, t) * (1 - smooth(1.5, 1.95, t))) + .8 * band(noise(len(t)), 170, 900) * (smooth(2.2, 2.7, t) * (1 - smooth(2.9, 4.5, t)))
ribs *= 1 + .5 * np.sin(2 * np.pi * 23 * t) * smooth(2.2, 2.6, t)
ribs /= np.max(np.abs(ribs))
for i in range(9):
    put(ribs, synth.rng.uniform(.2, 4.0), tick(synth.rng.uniform(2300, 4300)), synth.rng.uniform(.05, .17))
save("breath", room(ribs, .9, .2, dark=3000), .75, .4)

# ------------------------------------------------------------------ the crew
BEAT = .64
TUNE = [(69, 1), (72, 1), (76, 2), (74, 1), (72, 1), (71, 2), (69, 1), (71, .5), (72, .5), (71, 1), (69, 1), (67, 2), (69, 1), (72, 1.1), (76, 1.7), (74, 1.4), (72, 1.7), (71, 3.4)]


def reed(midi, long, bend=0.0, gone=0.0):
    u = T(long + .12)
    f = hz(midi) * 2 ** ((-28 * np.exp(-u / .05) - bend * smooth(long * .35, long, u)) / 1200)
    out = np.zeros(len(u))
    for cents, g in ((-3, 1), (4, .8)):             # two reeds that don't quite agree
        ph = 2 * np.pi * np.cumsum(f * 2 ** (cents / 1200)) / RATE
        for h in range(1, 16):
            if hz(midi) * h < 7500:
                out += g * np.sin(ph * h + h) * h ** -.85 * (1.35 if h % 2 == 0 else 1)
    hand = 1 - .30 * (.5 + .5 * np.sin(2 * np.pi * 5.3 * u)) * smooth(.3, .8, u)       # the hand that opens and shuts
    env = smooth(0, .07, u) * (1 - smooth(long - .05, long + .1, u)) * (1 - gone * smooth(.1, long, u))
    air = band(noise(len(u)), 1500, 7000) * .5
    return (out * hand + air) * env


track, at = np.zeros(int(20 * RATE)), .1
for i, (m, b) in enumerate(TUNE):
    long = b * BEAT
    last = i == len(TUNE) - 1
    put(track, at, reed(m, long, 95 if last else 0, .92 if last else 0), .9 if b < 2 else 1)
    if b >= 1.7:
        put(track, at + .03, reed(m - (4 if m in (76, 72) else 3), long - .03, 95 if last else 0, .95 if last else 0), .45)
    at += long
print("the harmonica gives up at", round(at, 2))
save("harmonica", room(shape(track[:int((at + .3) * RATE)], lambda f: bandpass(330, 4200)(f) * (1 + 1.4 * np.exp(-((f - 1500) / 600) ** 2))), 1.6, .22, dark=2600, early=((.24, .10),)), .8, .8)

ring = np.zeros(int(3.4 * RATE))
hits = list(np.arange(0, .95, .105)) + [1.12, 1.42]
for i, s in enumerate(hits):
    u = T(2.2)
    f = 1730 * (1 + .012 * (i % 3))
    x = sum(a * np.sin(2 * np.pi * f * k * u + k * i) * np.exp(-u * d) for k, a, d in ((1, .55, 3.2), (2.78, 1, 3.8), (5.21, .7, 6), (8.4, .35, 11)))
    put(ring, s + .02, x + .4 * band(noise(len(u)), 3000, 9000) * np.exp(-u * 160), .6 + .4 * (i >= len(hits) - 2))
save("triangle", far(ring, seconds=1.8, wet=.16), .85, .6)

# ------------------------------------------------------------------ loops
n = int(16 * RATE)
t = np.arange(n) / RATE
wave_ = lambda k, p: .5 + .5 * np.sin(2 * np.pi * k * t / 16 + p)
cold = band(noise(n), 50, 210, circle=True) * (.5 + .5 * wave_(2, 0)) + .10 * band(noise(n), 500, 1300, circle=True) * wave_(3, 2) ** 2 + .018 * band(noise(n), 3500, 8000, circle=True)
save("still-cold", cold, .5, 0)
n = int(6 * RATE)
t = np.arange(n) / RATE
beat = t * 5 / 6 % 1                                # the air pump, five strokes to the loop
pump = np.exp(-beat * 9) + .55 * np.exp(-((beat - .5) % 1) * 11)
steam = .35 * band(noise(n), 900, 6000, circle=True) + band(noise(n), 180, 1500, circle=True) * pump + 1.2 * band(noise(n), 40, 110, circle=True)
save("steam", steam, .6, 0)
pictures(["call-here", "call-hello", "wail", "rake", "breath", "harmonica", "triangle"], "sounds.png")
