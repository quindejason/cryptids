"""El Silbón counts his bones, and the whole map hears it: seven dry clicks and the sack being swung round.
    blender -b -P bones.py -- OUT
Two bones knock together, so both ring: the overtones of a free bar (1, 2.76, 5.40, 8.93), gone within a tenth of a second, and a small
second knock as they bounce. Each click has one of the seven notes of his whistle, so the count climbs the way the whistle does.
Then the night answers: two echoes from the houses and a short tail. Every click starts at a multiple of 1.7 s; the sack is at 11.9 s."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from synth import *

start(1974)
NOTES = [79, 81, 82, 84, 86, 87, 90]                                  # the same as in sounds.py
SLOT = 1.7


def bone(f1, seconds, bright=1.0):
    t = T(seconds)
    x = np.zeros(len(t))
    for k, d, g in ((1, 46, 1), (2.756, 78, .62), (5.404, 130, .36), (8.933, 210, .18)):
        for cents, h in ((0, 1), (rng.uniform(9, 24), .5)):           # a bone is never quite round
            f = f1 * k * 2 ** (cents / 1200)
            if f < 15000:
                x += np.sin(2 * np.pi * f * t + rng.uniform(0, 6)) * np.exp(-t * d * rng.uniform(.9, 1.1)) * g * h * (bright if k > 2 else 1)
    return x * smooth(0, .0007, t)


def knock(f1, seconds=.30):
    t = T(seconds)
    x = bone(f1, seconds) + .7 * bone(f1 * rng.uniform(1.27, 1.40), seconds)
    x += .9 * np.sin(2 * np.pi * 235 * t) * np.exp(-t * 60)             # the hollow inside
    x += .45 * band(noise(len(t)), 1800, 9000) * np.exp(-t * 420)       # and the touch itself
    return x


out = np.zeros(int((7 * SLOT + 2.4) * RATE))
for i, note in enumerate(NOTES):
    f1 = hz(note)
    at = i * SLOT + .02
    put(out, at, knock(f1), 1.0)
    put(out, at + rng.uniform(.036, .055), knock(f1 * 1.03, .2), .30)
    put(out, at + rng.uniform(.085, .11), knock(f1 * .98, .16), .10)
at = 7 * SLOT + .02
m = T(.75)                                                            # the sack: cloth, and everything in it falls to the other side
put(out, at, band(noise(len(m)), 250, 3200) * smooth(0, .18, m) * (1 - smooth(.3, .75, m)), .10)
for k in range(26):
    when = .10 + .75 * (k / 26) ** 1.5 + rng.uniform(0, .02)
    put(out, at + when, knock(hz(NOTES[rng.integers(7)]) * rng.choice([.5, .75, 1]), .2), rng.uniform(.12, .5) * (1 - .6 * when))
wet = room(out, 1.1, .20, 3400, ((.118, .20), (.243, .11)))[:len(out)]
save("bones-count", np.tanh(wet / np.max(np.abs(wet)) * 1.5), .92)
