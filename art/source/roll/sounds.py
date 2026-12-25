"""Everything heard in the monster roll: the ride itself, the hit when it zooms in, and the narrator.
    blender -b -P sounds.py -- OUT [ride] [hit] [voice]      OUT/in holds the spoken lines as Studio made them (tools/voice.py)
Our own sounds. Measured on the reference video: rumble under all of it, a dry tick for every bay, almost nothing right
before the hit, then 55 Hz and a crack together, and a name that starts an octave above the talking voice."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from synth import *
import voice
import synth

start(1955)
ONLY = sys.argv[sys.argv.index("--") + 2:]
IN = os.path.join(sys.argv[sys.argv.index("--") + 1], "in")

# The same as KEYS in Cinema/Reel
KEYS = [(0, -15, 0), (.25, -15, 0), (1.05, -12.5, 6.4), (1.85, -7.3, 6.4), (3.25, -.62, 1.7), (4.30, .72, 0), (4.60, .72, 0), (4.85, -.055, 0), (5.12, 0, 0)]
MOTOR, CREEP, HOLD, PULL, LATCH, ZOOM = .25, 3.25, 4.30, 4.60, 4.85, 5.80
SPOKEN = ((.60, 2.45), (2.80, 4.72))        # the narrator speaks here, so the machine steps back a little
TEETH = 4                                   # notches of the ratchet in one bay


def place(t):
    for (t0, p0, v0), (t1, p1, v1) in zip(KEYS, KEYS[1:]):
        if t < t1:
            h = t1 - t0
            s = (t - t0) / h
            return (2 * s**3 - 3 * s**2 + 1) * p0 + (s**3 - 2 * s**2 + s) * h * v0 + (3 * s**2 - 2 * s**3) * p1 + (s**3 - s**2) * h * v1
    return 0.0


def place_rate(t, times):
    """bays per second, times something: what beats once for every bay that passes"""
    s = t[::441]
    return np.interp(t, s, [abs(place(k + .01) - place(k - .01)) / .02 * times for k in s])


def lay(track, x, at, gain=1.0):
    i = int(at * RATE)
    n = min(len(x), len(track) - i)
    track[i:i + n] += x[:n] * gain


def thump(f0, f1, seconds, curve=6.0):
    t = T(seconds)
    f = f1 + (f0 - f1) * np.exp(-t * 14)
    return np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.exp(-t * curve) * smooth(0, .003, t)


def clack(bright, heavy):
    t = T(.16)
    x = band(noise(len(t)), 900, 2600) * np.exp(-t * 90) * 1.3
    x += band(noise(len(t)), 3000, 8000) * np.exp(-t * 190) * bright
    for f, g in ((1870, .10), (2930, .06), (4410, .035)):  # the glass answers
        x += np.sin(2 * np.pi * f * t) * np.exp(-t * 38) * g * bright
    return x + thump(170, 82, .16, 26) * heavy


def pawl(tone=1.0, heavy=1.0, ring=1.0):
    """The click of one chamber going by: a steel pawl that drops into its notch, and the hollow steel box behind it that answers."""
    t = T(.24)
    x = band(noise(len(t)), 2200, 12000) * np.exp(-t * 420) * 1.5                       # the edge
    x += band(noise(len(t)), 700, 3000) * np.exp(-t * 130) * .9
    for f, d, g in ((1180, 60, .34), (1725, 72, .30), (2590, 85, .26), (3480, 110, .20), (4870, 140, .15), (6630, 190, .10)):
        x += np.sin(2 * np.pi * f * tone * t + f) * np.exp(-t * d) * g * ring           # steel
    for f, d, g in ((236, 26, .42), (389, 30, .36), (612, 36, .26)):
        x += np.sin(2 * np.pi * f * tone * t) * np.exp(-t * d) * g * heavy              # the box
    return x * smooth(0, .0008, t) + thump(150, 70, .24, 24) * heavy * .8


def slam(seconds):
    """An iron door that weighs a ton: crooked overtones, and the plate shivers."""
    t = T(seconds)
    x = np.zeros(len(t))
    for f, d, g in ((91, 2.0, .9), (147, 2.4, .8), (213, 2.9, .75), (287, 3.2, .6), (433, 4.2, .5), (611, 5.5, .36), (911, 7.5, .26), (1493, 10, .16), (2210, 15, .10), (3370, 22, .06)):
        x += np.sin(2 * np.pi * f * (1 + .004 * np.exp(-t * 9)) * t + f) * np.exp(-t * d) * g * (1 + .25 * np.sin(2 * np.pi * (3 + f % 5) * t))
    return x * smooth(0, .002, t) / 2.4


if not ONLY or "ride" in ONLY:
    n = int((ZOOM + .15) * RATE)
    t = np.arange(n) / RATE
    speed = np.array([abs(place(v + .01) - place(v - .01)) / .02 for v in t[::441]])
    v = np.interp(t, t[::441], speed) / 6
    on = smooth(MOTOR - .1, MOTOR + .5, t) * (1 - smooth(HOLD - .25, HOLD + .02, t)) + smooth(PULL, PULL + .04, t) * (1 - smooth(LATCH - .02, LATCH, t))
    ride = np.zeros(n)
    # the cellar: a rumble you feel more than hear. It grows until it stops, and then there is only air
    low = band(noise(n), 24, 75) * 1.4
    ride += low / np.abs(low).max() * (.30 * smooth(0, .4, t) + .5 * smooth(1.5, HOLD, t)) * (1 - .82 * smooth(HOLD - .05, HOLD + .1, t))
    # the motor
    f = 31 + 46 * v
    ph = 2 * np.pi * np.cumsum(f) / RATE
    hum = np.sin(ph) + .6 * np.sin(2 * ph + 1) + .5 * np.sin(3 * ph) + .35 * np.sin(5 * ph) + .22 * np.sin(8 * ph + 2)
    ride += np.tanh(hum * .9) * on * (.09 + .12 * v)
    # the whir of it: teeth running past each other, higher the faster it goes, and the air it drags along
    f = 95 + 560 * v
    ph = 2 * np.pi * np.cumsum(f) / RATE
    whir = np.sin(ph + 1.8 * np.sin(ph * .5)) + .7 * np.sin(2.01 * ph) + .55 * np.sin(3.02 * ph + 1) + .35 * np.sin(5.03 * ph) + .2 * np.sin(7.05 * ph)
    whir *= 1 + .45 * np.sin(ph / 9) * v
    ride += band(np.tanh(whir * .8), 160, 5200) * on * v ** 1.3 * .085
    rush = band(noise(n), 450, 3800) * (1 + .35 * np.sin(2 * np.pi * np.cumsum(place_rate(t, 2.0)) / RATE))
    ride += rush * on * v ** 1.6 * .17
    # a click for every chamber, and between them the small teeth of the ratchet, that you only hear one by one when it slows down
    was, tooth = round(place(0)), int(np.floor(place(0) * TEETH))
    for m in np.arange(MOTOR, LATCH - .08, .002):
        now = int(np.floor(place(m) + .5))
        if now != was:
            was = now
            fast = min(1, abs(place(m + .01) - place(m - .01)) / .02 / 6)
            lay(ride, pawl(1 + .05 * np.sin(now * 2.4), 1.15 - .45 * fast), m, .80 - .22 * fast)
        k = int(np.floor(place(m) * TEETH))
        if k != tooth:
            tooth = k
            fast = min(1, abs(place(m + .01) - place(m - .01)) / .02 / 6)
            if m < HOLD - .06:
                lay(ride, pawl(1.32 + .07 * np.sin(k * 1.7), .12, .55), m, .20 - .07 * fast)
    lay(ride, thump(120, 40, .5, 9), .04, .8)                         # the lights go on
    lay(ride, band(noise(int(.35 * RATE)), 2500, 9000) * np.exp(-T(.35) * 16), .04, .16)
    # it runs past the one it wants: iron dragged over iron, in jerks, lower and lower until it stops
    a, b = HOLD - .95, HOLD + .02
    m = T(b - a)
    k = m / m[-1]
    jerk = np.abs(np.sin(np.pi * np.cumsum(46 - 34 * k) / RATE)) ** 5
    drag = np.zeros(len(m))
    for g, w in ((310, 1.0), (505, .9), (830, .75), (1370, .5), (2240, .3)):
        drag += band(noise(len(m)), g * .93, g * 1.07, .12) / .03 * .1 * w * (1 - .2 * k)
    drag = np.tanh(drag * (.25 + jerk)) * smooth(0, .25, k) * (1 - smooth(.9, 1, k))
    lay(ride, drag / np.abs(drag).max(), a, .34)
    m = T(.5)                                                       # it stands on the wrong one: metal, creaking
    creak = sum(np.sin(2 * np.pi * np.cumsum(g * (1 + .05 * np.sin(2 * np.pi * 3 * m))) / RATE) for g in (212, 351, 587)) * band(noise(len(m)), 20, 60)
    lay(ride, creak / np.abs(creak).max() * smooth(0, .2, m) * (1 - smooth(.35, .5, m)), HOLD - .02, .20)
    m = T(LATCH - PULL)                                               # and is torn back
    whip = band(noise(len(m)), 400, 5000) * smooth(0, 1, m / m[-1]) ** 2
    lay(ride, whip, PULL, .5)
    m = T(LATCH - PULL + .16)                                         # a whoosh that runs backwards: out of nothing, into the lock
    k = m / m[-1]
    whoosh = band(noise(len(m)), 160, 900) * (1 - k) + band(noise(len(m)), 700, 6500) * k
    ph = 2 * np.pi * np.cumsum(70 + 420 * k ** 2.4) / RATE
    whoosh = whoosh / .5 + .55 * np.tanh(1.6 * np.sin(ph) + .8 * np.sin(2.02 * ph))
    lay(ride, whoosh * k ** 3.4, PULL - .16, .62)
    for i in range(7):
        lay(ride, pawl(.9 + .04 * i, .35), PULL + .035 * i + .01, .36)
    for a, b in SPOKEN:
        ride *= 1 - .66 * smooth(a - .12, a + .08, t) * (1 - smooth(b - .15, b, t))
    ride *= 1 - .75 * smooth(LATCH - .045, LATCH - .02, t) * (t < LATCH)   # a breath of nothing, and then
    lay(ride, np.tanh(thump(230, 50, 1.1, 4.6) * 3.4), LATCH, 1.75)  # the bolt falls: this is the one it has picked
    lay(ride, np.tanh(slam(1.5) * 2.2), LATCH + .003, 1.05)
    c = noise(int(.4 * RATE))
    lay(ride, band(c, 1500, 10000) * np.exp(-T(.4) * 42) + band(c, 300, 2000) * np.exp(-T(.4) * 18), LATCH, 1.15)
    lay(ride, pawl(.62, 1.9, 1.3), LATCH + .001, 1.0)
    lay(ride, pawl(.74, 1.5, 1.2), LATCH + .085, .95)                # and the lock behind it: two heavy pieces, not one
    lay(ride, np.tanh(slam(.7) * 1.4), LATCH + .087, .35)
    m = T(1.2)
    lay(ride, np.tanh(np.sin(2 * np.pi * np.cumsum(29 + 52 * np.exp(-m * 2.6)) / RATE) * 2) * np.exp(-m * 2.4), LATCH, .95)
    # it stays there. Only a lamp, a heart, and air being pulled in
    stay = smooth(LATCH + .25, LATCH + .5, t) * (1 - smooth(ZOOM - .05, ZOOM, t))
    ride += band(np.sign(np.sin(2 * np.pi * 120 * t)), 900, 4200) * stay * .012 * (1 + .6 * np.sign(np.sin(2 * np.pi * 7.3 * t)))
    for at in (LATCH + .36,):
        lay(ride, thump(74, 42, .28, 15), at, .8)
        lay(ride, thump(66, 38, .28, 17), at + .17, .55)
    m = T(.62)
    pull = band(noise(len(m)), 300, 6500) * (m / m[-1]) ** 3.2
    lay(ride, pull, ZOOM - .60, .55)
    ride *= 1 - smooth(ZOOM - .02, ZOOM + .1, t)
    save("roll-ride", np.tanh(room(ride, 1.1, .16, 2600) * 1.15), .95)

if not ONLY or "hit" in ONLY:
    # Five things land in the same instant: a crack, a punch in the stomach, an iron door, a sub that falls away under you, and a horn as
    # big as the room. The punch and the iron sit between 90 and 900 Hz, because a phone can't play the sub.
    n = int(4.2 * RATE)
    t = np.arange(n) / RATE
    hit = np.zeros(n)
    for at, g in ((0, 1), (.013, .7), (.034, .5)):                  # it doesn't break in one piece
        c = noise(int(.5 * RATE))
        lay(hit, (band(c, 1800, 11000) * np.exp(-T(.5) * 34) + band(c, 350, 2400) * np.exp(-T(.5) * 15) * .9) * g, at, .62)
    lay(hit, np.tanh(thump(240, 58, .9, 5.2) * 3.2), 0, .95)         # the punch
    lay(hit, np.tanh(slam(2.6) * 2.0), .004, .55)                    # the iron
    f = 27 + 66 * np.exp(-t * 2.1)
    hit += np.tanh(np.sin(2 * np.pi * np.cumsum(f) / RATE) * 2.4) * np.exp(-t * 1.15) * smooth(0, .006, t) * .85
    horn = np.zeros(n)
    for base, g in ((41.2, 1), (58.3, .85), (82.4, .9), (116.5, .55), (123.5, .4), (164.8, .3)):
        for d in (-.007, .0, .006):
            ph = (np.cumsum(np.full(n, base * (1 + d)) * (1 - .035 * smooth(.7, 3, t))) / RATE) % 1
            horn += (2 * ph - 1) * g
    dark, mid, light = band(horn, 30, 240), band(horn, 60, 700), band(horn, 90, 2600)
    k = np.exp(-t * 3.2)
    growl = 1 + .28 * np.sin(2 * np.pi * 23 * t + 2 * np.sin(2 * np.pi * 3.1 * t)) * smooth(.1, .5, t)
    hit += np.tanh((dark * .8 + mid * (.35 + .4 * k) + light * k * .9) * .30 * growl) * smooth(0, .018, t) * np.exp(-t * 1.9) * .42
    hit *= (1 - smooth(1.3, 2.9, t)) * (1 - .42 * smooth(.26, .5, t) * (1 - smooth(1.7, 2.4, t)))   # room for the name
    save("roll-hit", np.tanh(room(hit, 1.9, .30, 2200, ((.07, .30), (.15, .20), (.29, .10))) * 1.8)[:int(3.4 * RATE)], .98, .5)

if not ONLY or "voice" in ONLY:
    # name: which parts of it are held (from, to, how many times as long) and the melody (second, Hz), both in the time of the
    # line as it was spoken. The stressed vowel climbs almost an octave above the talking voice, the last one is held lower.
    NAMES = {
        "Wendigo": ([(.12, .30, 1.25), (.66, .78, 3.4), (1.02, 1.36, 2.3)], [(0, 185), (.5, 235), (.66, 262), (.79, 292), (1.0, 238), (1.2, 226), (1.5, 178)]),
        "Krampus": ([(.30, .50, 2.9), (.74, .86, 3.6)], [(.2, 200), (.34, 240), (.52, 288), (.7, 192), (.8, 184), (.95, 168)]),
        "ElSilbon": ([(.70, .92, 1.5), (1.16, 1.46, 2.5)], [(0, 175), (.35, 195), (.65, 210), (.95, 235), (1.12, 288), (1.3, 262), (1.7, 176)]),
        "LochNess": ([(1.26, 1.44, 1.7), (1.72, 1.92, 2.3)], [(0, 165), (.4, 215), (.9, 185), (1.2, 225), (1.45, 285), (1.7, 205), (2.0, 168)]),
        "Bigfoot": ([(.05, .20, 2.8), (.54, .72, 3.4)], [(0, 200), (.1, 240), (.24, 288), (.5, 205), (.65, 192), (.85, 166)]),
        "Yeti": ([(.24, .44, 1.7), (.64, .86, 3.2)], [(0, 170), (.2, 215), (.5, 286), (.62, 240), (.8, 222), (1.0, 172)]),
        "Mothman": ([(.20, .44, 1.4), (1.14, 1.60, 1.6)], [(0, 185), (.45, 284), (.7, 225), (1.1, 205), (1.5, 214), (1.9, 168)]),
        "Chupacabra": ([(.98, 1.18, 2.4), (1.38, 1.56, 2.8)], [(.2, 200), (.6, 215), (.95, 250), (1.2, 288), (1.36, 220), (1.5, 205), (1.7, 170)]),
    }
    for name, (held, tune) in NAMES.items():
        x = voice.trim(np.load(os.path.join(IN, name + ".npy")))
        long = len(x) / voice.VOICE
        y = voice.sing(x, tune=tune, slow=lambda k: 1 + sum((m - 1) * float(smooth(a - .02, a + .02, k * long) - smooth(b - .02, b + .02, k * long)) for a, b, m in held))
        y = voice.press(shape(voice.full(y), lambda f: bandpass(95, 9500)(f) * (1 + .7 * np.exp(-((np.maximum(f, 1) - 2900) / 1400) ** 2))), 2.2)
        y = np.concatenate([y, np.zeros(int(1.0 * RATE))])
        save("name-" + name.lower(), room(y, 1.9, .20, 3000, ((.13, .26), (.26, .14), (.39, .07))), .95)
        print(name, "%.2f s" % long, "->", "%.2f s" % (len(y) / RATE - 1.0))
    for name, up in (("loose", .92), ("tonight", .92)):
        x = voice.trim(np.load(os.path.join(IN, name + ".npy")))
        y = voice.press(shape(voice.full(voice.sing(x, up=up, slow=1.0)), lambda f: bandpass(80, 9000)(f) * (1 + .5 * np.exp(-((np.maximum(f, 1) - 3000) / 1500) ** 2))), 1.9)
        y = np.concatenate([y, np.zeros(int(.5 * RATE))])
        save("say-" + name, room(y, .7, .10, 3000, ((.07, .1),)), .9)
        print(name, "%.2f s" % (len(y) / RATE - .5))
