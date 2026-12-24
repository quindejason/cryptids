"""What players can call to each other in the woods, and what the Wendigo can call back: 8 lines in 4 voices.
    blender -b -P calls.py -- OUT      OUT/in holds the spoken lines as Studio's own text to speech made them (tools/voice.py)
Read out loud they sound like somebody at a desk, so each one is raised, held on the word that carries, and pressed the way
a shout is. One file for each voice, a line every SLOT seconds: Shared/Voices has the same numbers."""
import os, sys, wave
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from synth import *
import voice

OUT = sys.argv[sys.argv.index("--") + 1]
start(1913)
IN, SLOT = os.path.join(OUT, "in"), 2.4
# how high it starts, tops out and ends; where the top is; how long the end is held
LINES = {
    "Here": (1.18, 1.52, 1.22, .62, 1.35), "Where": (1.2, 1.36, 1.6, .35, 1.3), "Help": (1.45, 1.62, 1.3, .3, 1.25), "Run": (1.5, 1.6, 1.25, .3, 1.35),
    "Wait": (1.35, 1.5, 1.25, .25, 1.15), "Found": (1.15, 1.42, 1.2, .45, 1.05), "Behind": (1.2, 1.55, 1.4, .55, 1.1), "Way": (1.2, 1.5, 1.2, .55, 1.3),
}
WHO = {"ManA": .8, "ManB": .45, "WomanA": .4, "WomanB": .12}  # the livelier the voice already is, the less it is lifted


def call(who, line):
    a, top, end, at, hold = LINES[line]
    k = WHO[who]
    a, top, end = (1 + (v - 1) * k for v in (a, top, end))
    x = voice.trim(np.load(os.path.join(IN, who + line + ".npy")))
    lift = lambda p: float(np.interp(p, [0, at, 1], [a, top, end]))
    y = voice.sing(x, up=lift, slow=lambda p: 1 + (hold - 1) * float(smooth(.45, .8, p)))
    y = shape(voice.full(y), lambda f: bandpass(140, 9000)(f) * (1 + .8 * np.exp(-((np.maximum(f, 1) - 2700) / 1300) ** 2)) * (.6 + .4 * smooth(200, 600, f)))
    y = voice.press(y, 2.0)
    n = int(.012 * RATE)
    y[:n] *= np.linspace(0, 1, n)
    y[-n * 3:] *= np.linspace(1, 0, n * 3)
    return y * .8 / np.abs(y).max()


for who in WHO:
    track = np.zeros(int(SLOT * len(LINES) * RATE))
    for i, line in enumerate(LINES):
        y = call(who, line)
        assert len(y) < (SLOT - .1) * RATE, (who, line, len(y) / RATE)
        o = int(i * SLOT * RATE)
        track[o:o + len(y)] = y
        print(who, line, "at", round(i * SLOT, 2), "long", round(len(y) / RATE, 2))
    save("calls-" + who, track, .8, 0.001)
