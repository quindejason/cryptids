# sounds.py : Bigfoot's voice, and the sounds of his forest.   bf.sh bigfoot/sounds.py FX
#   FX = a folder with the recordings we made in ElevenLabs (Sound Effects): roar1..4, howl1, breath1, strike1, knock1, drum1, drum2,
#   roof1, roof2, engine1. The prompts are in the README of this folder.
#   Two files, each with many sounds in it, every one in its own slot (Shared/Audio says where each begins and ends):
#   bigfoot-voice   three roars, the far howl, three times breath and a grunt, his blow, his fists on his chest
#   bigfoot-fork    three knocks on a tree, a barrel through a door, rocks on a roof, the loader that starts and dies, four steps of a bare foot, the slam
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import synth
from synth import *

synth.start(1958)
FX = sys.argv[sys.argv.index("--") + 2]
u_ = synth.rng.uniform
noise = lambda n: synth.rng.standard_normal(n)


def rec(name, a, b, to=None, fade=(.02, .12), even=0.0):
    """a piece of a recording, from second a to b. to: how loud its loud part is. even: brings the quiet parts up"""
    with wave.open(os.path.join(FX, name + ".wav")) as w:
        r, c = w.getframerate(), w.getnchannels()
        x = np.frombuffer(w.readframes(w.getnframes()), "<i2").reshape(-1, c).mean(1) / 32768
    x = np.interp(np.arange(int((b - a) * RATE)) / RATE + a, np.arange(len(x)) / r, x, right=0)
    if even:
        e = np.sqrt(np.convolve(x * x, np.ones(2400) / 2400, "same")) + 1e-4
        x = x * (e / e.max() + .004) ** -even
    for n, k in zip((int(f * RATE) for f in fade), (0, 1)):
        ramp = smooth(0, 1, np.linspace(0, 1, n))
        if k:
            x[-n:] *= ramp[::-1]
        else:
            x[:n] *= ramp
    if to:
        n = int(.05 * RATE)
        e = np.sqrt((x[:len(x) // n * n].reshape(-1, n) ** 2).mean(1))
        x = x * to / np.sqrt((e[e > e.max() * .4] ** 2).mean())
    return np.tanh(x * 1.1) / 1.1


def deep(x, by, more=0.0, low=95):
    """slower and lower, and more chest"""
    y = np.interp(np.arange(int(len(x) / by)) * by, np.arange(len(x)), x)
    return shape(y, lambda f: 1 + more * np.exp(-((np.maximum(f, 1) - low) / 55) ** 2))


def lay(slots, name):
    y = np.zeros(int(sum(s for _, s, _ in slots) * RATE))
    at = 0
    for what, long, x in slots:
        x = x[:int((long - .06) * RATE)].copy()
        x[-900:] *= np.linspace(1, 0, 900)
        put(y, at, x)
        e = np.convolve(x ** 2, np.ones(2205) / 2205, "same")
        print("SLOT %-10s %-9s from %5.2f, stop after %.2f, loudest at %.2f, peak %.2f" % (name, what, at, len(x) / RATE, np.argmax(e) / RATE, np.abs(x).max()))
        at += long
    save(name, y, np.abs(y).max() if np.abs(y).max() < .95 else .95, 0)


# ------------------------------------------------------------------ made from numbers
def beat():                                            # flat hands on a great chest: hollow, right left right left, nine in a second
    y = np.zeros(int(1.75 * RATE))
    for i in range(10):                                # on the very frames of the move Beat (moves.py)
        k = np.sin(np.pi * (i + 1.4) / 12) ** .7 * u_(.85, 1)
        t = T(.22)
        lift = 1 + .5 * np.exp(-t * 60)
        x = sum(a * np.sin(2 * np.pi * f * np.cumsum(lift) / RATE + f) * np.exp(-t * d) for f, a, d in ((92, .8, 17), (178, 1, 24), (305 + 14 * (i % 2), .7, 34), (470, .35, 52)))
        x += .5 * band(noise(len(t)), 500, 2600) * np.exp(-t * 150)
        put(y, .26 + i * .115, x, k)
    return room(y / np.abs(y).max() * .8, 1.2, .14, 2200, ((.13, .12), (.31, .08)))


def step(i):                                           # a bare foot, sixteen inches long, on needles and wet earth. No claws, no shoe: he is quiet for his size
    t = T(.62)
    y = np.zeros(len(t))
    f = u_(47, 55)
    heel = np.sin(2 * np.pi * (f * t + 1.4 * (1 - np.exp(-t * 26)))) * np.exp(-t * 11) * smooth(0, .006, t)
    skin = band(noise(len(t)), 130, 720) * np.exp(-t * 34)
    y += heel * 1.0 + skin * .22
    toes = T(.4)
    put(y, u_(.07, .1), band(noise(len(toes)), 90, 420) * np.exp(-toes * 24) * .16 + .5 * np.sin(2 * np.pi * 61 * toes) * np.exp(-toes * 18))
    for _ in range(26):                                # needles and one or two twigs under it
        n = T(u_(.004, .013))
        put(y, abs(synth.rng.normal(.03, .09)), band(noise(len(n)), 1500, 6500) * np.hanning(len(n)), u_(.02, .11))
    return y / np.abs(y).max() * .72


def slam():                                            # both fists into the road
    t = T(2.4)
    y = 1.0 * np.sin(2 * np.pi * (34 * t + 3.1 * (1 - np.exp(-t * 14)))) * np.exp(-t * 3.6) * smooth(0, .004, t)
    y += .55 * band(noise(len(t)), 40, 300) * np.exp(-t * 9) + .3 * band(noise(len(t)), 300, 3000) * np.exp(-t * 38)
    for _ in range(90):                                # stones and earth come down again
        n = T(u_(.01, .04))
        put(y, .12 + abs(synth.rng.normal(.25, .38)), band(noise(len(n)), 350, 3800) * np.hanning(len(n)) * np.exp(-n * 40), u_(.03, .2))
    y = np.tanh(y * 1.5)
    return room(y / np.abs(y).max() * .85, 1.6, .16, 1500, ((.19, .14), (.42, .09)))


blow = rec("strike1", 0, .62, .3, (.004, .2), .1)
t = T(.5)
air = band(noise(len(t)), 90, 900) * np.exp(-((t - .27) / .075) ** 2)
hit = np.zeros(int(1.25 * RATE))
put(hit, 0, air / np.abs(air).max(), .4)
put(hit, .27, blow)
put(hit, .02, rec("roar4", .55, 1.05, .2, (.03, .25)), .8)

lay([
    ("RoarA", 5, deep(rec("roar1", .45, 5, .24), .9, .6)),                  # in somebody's face: there at once
    ("RoarB", 5.4, deep(rec("roar2", .2, 4.95, .24), .92, .3)),             # begins in the belly and opens
    ("RoarC", 4.6, deep(rec("roar4", .35, 4.2, .24), .88)),                 # the lowest
    ("Howl", 13, deep(rec("howl1", .85, 11.6, .2, (.1, 2.5)), .87, .5, 150)),
    ("BreathA", 3.2, rec("breath1", .15, 3.1, .2, (.1, .2), .5)),
    ("BreathB", 3.6, rec("breath1", 5.2, 8.6, .2, (.1, .2), .5)),
    ("BreathC", 3.2, rec("breath1", 11.8, 14.8, .2, (.1, .2), .5)),
    ("Attack", 1.3, hit),
    ("Beat", 3, beat()),
], "bigfoot-voice")

door = np.zeros(int(7 * RATE))                         # through the door, across the floor, and it rolls until the wall stops it
put(door, 0, rec("drum1", .32, 4.5, .4, (.004, .8)))
put(door, 1.15, rec("drum2", 1.15, 5.7, .11, (.3, .5)))
lay([
    ("Knocks", 4.2, rec("knock1", 3.02, 7, .3, (.03, .5))),                 # three, a second apart
    ("Barrel", 7, door),
    ("RoofA", 1.3, rec("roof2", .16, 1.4, .3, (.01, .3))),
    ("RoofB", 1.3, rec("roof1", .5, 1.7, .3, (.02, .3))),
    ("RoofC", 1.4, rec("roof2", 4.2, 5.5, .3, (.02, .2))),                  # two bounces
    ("RoofD", 3.4, rec("roof2", 6.2, 9.4, .3, (.02, .3))),                  # lands, rolls down and drops off
    ("Engine", 11, rec("engine1", .1, 10.9, .26, (.05, 1.5))),              # grinds, catches, runs, and dies
    ("StepA", .7, step(0)), ("StepB", .7, step(1)), ("StepC", .7, step(2)), ("StepD", .7, step(3)),
    ("Slam", 4.1, slam()),
], "bigfoot-fork")
