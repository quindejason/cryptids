# sounds.py : the steamer.   lo.sh lochside/sounds.py FX
#   FX = a folder with what we made in ElevenLabs (Sound Effects v3, not looping, 30 %, prompt help on):
#   far1     "One long deep steam ship horn blast from an old paddle steamer, far across a foggy lake at night, slow echo off the mountains, lonely, no music"
#   horn1    "Big old paddle steamer steam horn, two loud deep blasts close by, brass, hissing steam at the end, night harbour, no music"
#   paddle1  "Paddle steamer going past slowly on a calm lake at night, wooden paddle wheel blades slapping and churning the water in a steady rhythm,
#             soft steam engine beat, no voices, no horn"
#   loch-horns    0: the horn far out in the mist. 11: the same horn, close
#   loch-paddles  her wheels, a loop
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import synth
from synth import *

synth.start(1934)
FX = sys.argv[sys.argv.index("--") + 2]


def rec(name, a, b, by=1.0):
    """a piece of a recording, from second a to b. by: 0.5 = half as fast and an octave lower"""
    with wave.open(os.path.join(FX, name + ".wav")) as w:
        r, c = w.getframerate(), w.getnchannels()
        x = np.frombuffer(w.readframes(w.getnframes()), "<i2").reshape(-1, c).mean(1) / 32768
    n = int((b - a) / by * RATE)
    return np.interp(np.arange(n) * by / RATE + a, np.arange(len(x)) / r, x, right=0)


def fade(x, a, b):
    n, m = int(a * RATE), int(b * RATE)
    x[:n] *= smooth(0, 1, np.linspace(0, 1, n))
    x[-m:] *= smooth(0, 1, np.linspace(1, 0, m))
    return x


def level(x, to):
    n = int(.05 * RATE)
    e = np.sqrt((x[:len(x) // n * n].reshape(-1, n) ** 2).mean(1))
    x = x * to / np.sqrt((e[e > e.max() * .4] ** 2).mean())
    return np.tanh(x * 1.1) / 1.1


chest = lambda f: 1 + 1.6 * np.exp(-((np.maximum(f, 1) - 170) / 120) ** 2)
far = shape(rec("far1", 7.4, 10.7, .36), lambda f: chest(f) / (1 + (f / 900) ** 4))
far = room(level(fade(far, .5, 1.6), .2), 3.2, .3, 900, ((.7, .2), (1.6, .12)))
near = shape(rec("horn1", 1.02, 3.2, .36), lambda f: chest(f) / (1 + (f / 3600) ** 2))
near = room(level(fade(near, .06, 1.2), .3), 2.4, .16, 1800, ((.45, .12), (1.1, .06)))
y = np.zeros(int(18 * RATE))
put(y, 0, fade(far[:int(10.8 * RATE)].copy(), .01, .8))
put(y, 11, fade(near[:int(6.9 * RATE)].copy(), .002, .8))
save("loch-horns", y, min(.95, np.abs(y).max()), 0)

long, over = 10.0, 1.2
x = rec("paddle1", 11.6, 11.6 + long + over)
n, k = int(long * RATE), int(over * RATE)
u = np.linspace(0, 1, k)
loop = x[:n].copy()
loop[:k] = loop[:k] * np.sqrt(u) + x[n:n + k] * np.sqrt(1 - u)
loop = level(shape(loop, lambda f: 1 + .8 * np.exp(-((np.maximum(f, 1) - 120) / 80) ** 2)), .16)
save("loch-paddles", loop, min(.95, np.abs(loop).max()), 0)
