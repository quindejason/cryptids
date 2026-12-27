# sounds.py : the sounds of Mercer Landing, all made here, no recording in it.   b.sh mercer/sounds.py [look]
#   mercer-ring    loop, 6 s: a telephone of 1960 rings two seconds and is still for four (that is how it was in America): two brass gongs and a clapper that goes between them
#   mercer-swarm   loop, 6 s: the same, when he is near: it squeals and crackles and does not stop properly
#   mercer-bell    loop, 4 s: the warning bell of the bridge, two strokes a second
#   mercer-motor   loop, 4 s: motor, gears and chains of the bridge
#   mercer-siren   loop, 12 s: the siren on the roof of the town hall, up and down once
#   mercer-town    in one file: handset up, a voice in it nobody can understand, handset down, the power is back, a bridge lands
import os, sys
sys.path[:0] = [os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools")]
import synth
from synth import *

synth.start(1966)
noise = lambda n: synth.rng.standard_normal(n)
u_ = synth.rng.uniform


def ends(x, a, b):
    n, m = int(a * RATE), int(b * RATE)
    x[:n] *= smooth(0, 1, np.linspace(0, 1, n))
    x[-m:] *= smooth(0, 1, np.linspace(0, 1, m))[::-1]
    return x


def unit(x, to=.9):
    return x / np.abs(x).max() * to


def gong(f, long=.9, hard=1.0):
    """One stroke on a small brass gong: the notes of a shallow bowl, not of a string."""
    t = T(long)
    y = sum(a * np.sin(2 * np.pi * f * m * t + p) * np.exp(-t * d) for m, a, d, p in ((1, .8, 6, 0), (1.006, .5, 6.5, 1), (2.71, 1.0, 9, .5), (2.735, .5, 9.5, 2), (5.12, .55, 15, 1.2), (8.03, .25, 26, .3)))
    click = band(noise(len(t)), 2500, 9000) * np.exp(-t * 420)
    return y * .35 + click * .16 * hard


def ringing(on, long, wild=0.0):
    """The bell of a telephone: 20 strokes a second on each gong. wild: how far it has lost its rhythm."""
    y = np.zeros(int(long * RATE))
    a, b = gong(1130), gong(1395)
    i, at = 0, .06
    while at < on:
        put(y, at, (a if i % 2 else b), u_(.75, 1.0))
        at += .025 * (1 + wild * u_(-.5, .9))
        i += 1
    box = band(y, 260, 900) * .5 + y                                  # the plastic body under it hums along
    return box


def loop(x, long):
    """What rings on past the end belongs to the beginning."""
    n = int(long * RATE)
    y = x[:n].copy()
    rest = x[n:]
    y[:len(rest)] += rest
    return y


def ring():
    y = room(ringing(1.95, 7.2), 7.2, .10, 3200, ((.021, .22), (.047, .12)))[:int(7.2 * RATE)]
    return unit(loop(y, 6.0), .8)


def swarm():
    n = int(7.2 * RATE)
    t = np.arange(n) / RATE
    y = unit(ringing(3.1, 7.2, .8), .55)
    f = 2350 + 520 * np.sin(2 * np.pi * .5 * t) + 260 * np.sin(2 * np.pi * 7.5 * t) + 180 * np.sin(2 * np.pi * 1.5 * t + 1)
    howl = np.sin(2 * np.pi * np.cumsum(f) / RATE) + .5 * np.sin(2 * np.pi * np.cumsum(f * 1.503) / RATE)
    gate = smooth(-.1, .5, np.sin(2 * np.pi * (t / 6) * 2 - .6) + .4 * np.sin(2 * np.pi * (t / 6) * 5))
    y += howl * gate * .17
    hiss = band(noise(n), 900, 5200)
    y += unit(hiss) * (.10 + .30 * gate) * (.6 + .4 * np.sign(np.sin(2 * np.pi * 60 * t)))
    for _ in range(90):
        c = T(u_(.002, .012))
        put(y, u_(0, 5.9), band(noise(len(c)), 1200, 8000) * np.hanning(len(c)), u_(.1, .5))
    y = shape(y, lambda f: 1 / (1 + (np.maximum(f, 1) / 6500) ** 4))
    k = int(1.2 * RATE)                                               # the end runs into the beginning
    out = y[:n - k].copy()
    w = np.linspace(0, 1, k)
    out[:k] = out[:k] * np.sqrt(w) + y[n - k:] * np.sqrt(1 - w)
    return unit(np.tanh(out * 1.3), .85)


def bell():
    y = np.zeros(int(6.5 * RATE))
    for i in range(8):
        t = T(2.4)
        f = 612
        s = sum(a * np.sin(2 * np.pi * f * m * t) * np.exp(-t * d) for m, a, d in ((1, .9, 1.9), (1.004, .6, 2.1), (2.0, .5, 3.2), (2.76, .8, 3.0), (4.07, .42, 5), (5.4, .5, 6), (8.9, .2, 14)))
        s += band(noise(len(t)), 1500, 8000) * np.exp(-t * 260) * .5
        put(y, i * .5, s, 1 if i % 2 == 0 else .86)
    return unit(loop(room(y, 6.5, .08, 3500, ((.09, .16), (.17, .09)))[:int(6.5 * RATE)], 4.0), .85)


def motor():
    n = int(4 * RATE)
    t = np.arange(n) / RATE
    y = sum(a * np.sin(2 * np.pi * f * t + p) for f, a, p in ((29.5, .8, 0), (59, 1, 1), (118, .55, .4), (236, .25, 2), (354.5, .16, 0), (708, .07, 1)))
    y *= 1 + .16 * np.sin(2 * np.pi * 7 * t)
    y = unit(y, .5)
    out = np.zeros(int(4.6 * RATE)); out[:n] += y
    for i in range(36):                                               # a tooth of the gear falls into the next, nine a second
        c = T(.13)
        s = sum(a * np.sin(2 * np.pi * f * c) * np.exp(-c * d) for f, a, d in ((410 + 24 * (i % 3), .8, 42), (1130, .4, 60), (2470, .2, 90))) + .5 * band(noise(len(c)), 500, 4500) * np.exp(-c * 90)
        put(out, i / 9, s, u_(.28, .42))
    for at, f in ((.7, 620), (2.4, 540), (3.3, 700)):                 # the hinge complains
        c = T(.55)
        g = f * (1 + .12 * np.sin(2 * np.pi * 2.1 * c)) + 26 * np.sin(2 * np.pi * 23 * c)
        put(out, at, np.sin(2 * np.pi * np.cumsum(g) / RATE) * np.hanning(len(c)) + .5 * np.sin(2 * np.pi * np.cumsum(g * 2.02) / RATE) * np.hanning(len(c)), .10)
    low = band(noise(n), 50, 260, circle=True)
    y = loop(out, 4.0) + unit(low, .16)
    return unit(np.tanh(y * 1.4), .85)


def siren():
    """The civil defence siren on the roof: two notes a third apart that climb and sink. Heard from down the street, never next to it."""
    long, more = 12.0, 1.5
    n = int((long + more) * RATE)
    t = np.arange(n) / RATE
    f = 236 + 214 * (.5 - .5 * np.cos(2 * np.pi * t / long)) ** .62   # up and down once in a round, so the end meets the beginning
    ph = 2 * np.pi * np.cumsum(f) / RATE
    y = np.zeros(n)
    for ratio, a in ((1, 1), (1.2, .8)):
        for k, b in ((1, 1), (2, .55), (3, .42), (4, .2), (5, .16), (7, .07)):
            y += a * b * np.sin(k * ratio * ph + k)
    loud = .22 + .78 * ((f - 236) / 214)
    y = unit(y) * loud
    y = shape(y, lambda q: 1 / (1 + (np.maximum(q, 1) / 1500) ** 3))  # far away
    y = room(y, long + more, .5, 1400, ((.31, .34), (.62, .22), (.97, .13)))[:n]
    k = int(more * RATE)
    out = y[:n - k].copy()
    w = np.linspace(0, 1, k)
    out[:k] = out[:k] * np.sqrt(w) + y[n - k:] * np.sqrt(1 - w)
    return unit(out, .85)


def clack(f=900, d=60, low=170):
    t = T(.22)
    return sum(a * np.sin(2 * np.pi * q * t) * np.exp(-t * k) for q, a, k in ((low, .9, 38), (f, .5, d), (f * 2.3, .3, d * 1.4), (f * 3.9, .15, d * 2))) + .7 * band(noise(len(t)), 900, 7000) * np.exp(-t * 170)


def lift():                                                           # the handset leaves its hook, the hook jumps up, one gong still trembles
    y = np.zeros(int(.9 * RATE))
    put(y, .02, clack(760), .7); put(y, .11, clack(1250, 80, 240), .55); put(y, .115, gong(1130, .7), .22)
    c = T(.10); put(y, .2, band(noise(len(c)), 700, 3600) * np.hanning(len(c)), .16)
    return unit(y, .8)


def down():
    y = np.zeros(int(1.1 * RATE))
    put(y, .02, clack(680), .9); put(y, .08, clack(980, 70, 150), .8); put(y, .085, gong(1395, .95), .34); put(y, .10, gong(1130, .9), .18)
    return unit(y, .85)


def murmur():
    """A woman at the exchange, in a small loudspeaker held to an ear that isn't yours: you hear that somebody is speaking, and that it is urgent."""
    y = np.zeros(int(3.7 * RATE))
    at = .12
    vowels = ((700, 1300, 2600, 3500), (420, 2050, 2750, 3600), (560, 1050, 2500, 3400), (340, 2300, 2950, 3700), (620, 1750, 2600, 3500))
    k = 0
    for words in (5, 4, 6):
        for i in range(words):
            long = u_(.10, .19)
            a, b = vowels[k % 5], vowels[(k * 3 + 1) % 5]
            p = 208 * (1.12 - .05 * i) * u_(.96, 1.05)
            s = voice(long, [(0, p), (long * .5, p * 1.08), (long, p * .95)], [(0, *a), (long, *b)], [(0, .0), (.03, 1), (long - .04, .9), (long, 0)], [(0, .25), (long, .1)], size=1.15)
            put(y, at, s, u_(.7, 1))
            c = T(.05)
            put(y, at + long - .01, band(noise(len(c)), 1800, 5200) * np.hanning(len(c)), u_(.02, .10))
            at += long + u_(.02, .05)
            k += 1
        at += .17
    y = band(y, 430, 2900)                                            # a telephone lets through no more than that
    n = len(y)
    y = np.tanh(unit(y) * 2.2) * .8 + unit(band(noise(n), 500, 3000)) * .05 + .02 * np.sin(2 * np.pi * 120 * np.arange(n) / RATE)
    return ends(unit(y, .7), .02, .2)


def power():
    """The breaker falls, the transformer takes the load, and relays click away down the street."""
    y = np.zeros(int(3.2 * RATE))
    t = T(3.1)
    hum = sum(a * np.sin(2 * np.pi * f * t + p) for f, a, p in ((60, .5, 0), (120, 1, 1), (240, .5, .3), (360, .32, 2), (480, .16, 1), (600, .1, 0)))
    hum *= smooth(.02, .30, t) * (1 + 1.6 * np.exp(-((t - .28) / .16) ** 2)) * (1 - .75 * smooth(.6, 2.9, t))
    put(y, .06, unit(hum), .42)
    c = T(.5)
    put(y, .02, sum(a * np.sin(2 * np.pi * f * c) * np.exp(-c * d) for f, a, d in ((74, 1, 13), (196, .7, 24), (840, .4, 46), (1910, .2, 70))) + .8 * band(noise(len(c)), 500, 6000) * np.exp(-c * 80), .8)
    for i, at in enumerate((.34, .52, .69, .88, 1.10, 1.34, 1.62, 1.95)):
        put(y, at, clack(u_(1500, 2100), 110, 420), .30 * .84 ** i)
    for _ in range(26):
        c = T(u_(.002, .008))
        put(y, .05 + synth.rng.beta(1.2, 4) * .8, band(noise(len(c)), 2000, 9000) * np.hanning(len(c)), u_(.1, .4))
    return ends(unit(np.tanh(y * 1.3), .9), .001, .5)


def lands():
    """A hundred tons of steel lie down on a stone pier."""
    t = T(4.6)
    y = 1.1 * np.sin(2 * np.pi * (41 * t + 1.6 * (1 - np.exp(-t * 18)))) * np.exp(-t * 3.4) + .7 * np.sin(2 * np.pi * (83 * t + 1.0 * (1 - np.exp(-t * 26)))) * np.exp(-t * 6)
    y += unit(band(noise(len(t)), 40, 700)) * np.exp(-t * 9) * .9
    for f, a, d in ((213, .34, 1.7), (347, .30, 2.1), (561, .22, 2.6), (913, .16, 3.2), (1477, .10, 4.5), (2390, .06, 7)):
        y += a * np.sin(2 * np.pi * f * t + u_(0, 6)) * np.exp(-t * d) * (1 + .3 * np.sin(2 * np.pi * u_(4, 9) * t))
    for i in range(16):
        c = T(.16)
        put(y, .09 + .9 * (i / 16) ** 1.4, clack(u_(600, 1700), 60, u_(120, 260)), u_(.08, .3) * (1 - i / 20))
    y = room(y, 4.6, .18, 1800, ((.19, .20), (.34, .13), (.52, .08)))[:len(t)]
    return ends(unit(np.tanh(y * 1.5), .95), .001, .9)


def lay(slots, name):
    y = np.zeros(int(sum(s for _, s, _ in slots) * RATE))
    at = 0
    for what, long, x in slots:
        x = x[:int((long - .06) * RATE)].copy()
        x[-900:] *= np.linspace(1, 0, 900)
        put(y, at, x)
        k = np.abs(x)
        e = np.convolve(k, np.ones(441) / 441, "same")
        print("SOUND %-10s from %.2f  long %.2f  loudest at %.2f  level %.3f" % (what, at, len(x) / RATE, e.argmax() / RATE, np.sqrt((x[e > e.max() * .3] ** 2).mean())))
        at += long
    save(name, y, fade=0)


if __name__ == "__main__":
    for name, x in (("mercer-ring", ring()), ("mercer-swarm", swarm()), ("mercer-bell", bell()), ("mercer-motor", motor()), ("mercer-siren", siren())):
        print("SOUND", name, "%.2f s, the seam jumps by %.4f, level %.3f" % (len(x) / RATE, abs(x[0] - x[-1]), np.sqrt((x ** 2).mean())))
        save(name, x, fade=0)
    lay([("PhoneLift", 1.0, lift()), ("PhoneVoice", 3.9, murmur()), ("PhoneDown", 1.3, down()), ("PowerBack", 3.4, power()), ("BridgeDown", 4.8, lands())], "mercer-town")
    if "look" in sys.argv:
        pictures(["mercer-ring", "mercer-swarm", "mercer-bell", "mercer-motor", "mercer-siren", "mercer-town"], "mercer-sounds")
