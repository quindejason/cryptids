"""The lost people of the Wendigo's night: cuts every person's take into its lines and puts each line in its own slot.
    blender -b -P lost.py -- OUT TAKES [person ..]
TAKES has one mp3 for each person (ElevenLabs Voice Design; the descriptions and the script are in README.md next to this).
Writes OUT/sounds/lost-<person>.wav: line n starts at n * SLOT seconds. Shared/Voices knows which line is which.
Dry on purpose: the snow over somebody, the distance and the Wendigo's wrong copy are made in the game (Shared/Voices)."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from synth import *
import aud

start(3)
TAKES = sys.argv[sys.argv.index("--") + 2]
ONLY = sys.argv[sys.argv.index("--") + 3:]
SLOT = 3.0
LINES = ["Help", "HelpMe", "Here", "OverHere", "Snow", "Hello", "Hands", "Leave", "Way", "Light", "Thanks"]
LOUD = {"Hello": .75, "Hands": .6, "Way": .75, "Thanks": .7, "Light": .85}           # what isn't shouted


def read(path):
    s = aud.Sound(path)
    d = s.data()
    d = d.mean(1) if d.ndim > 1 else d
    return np.interp(np.arange(int(len(d) * RATE / s.specs[0])) * s.specs[0] / RATE, np.arange(len(d)), d)


def heard(x, least=.12, floor=.022):
    w = int(RATE * .01)
    n = len(x) // w
    e = np.sqrt((x[:n * w].reshape(n, w) ** 2).mean(1))
    on = np.flatnonzero(e > e.max() * floor)
    cut = np.flatnonzero(np.diff(on) > least / .01)
    a, b = np.r_[on[0], on[cut + 1]] * .01, (np.r_[on[cut], on[-1]] + 1) * .01
    return [[p, q] for p, q in zip(a, b) if q - p > .1]


def lines(x):
    """the longest silences are the ones between the lines"""
    p = heard(x)
    while len(p) > len(LINES):
        i = min(range(len(p) - 1), key=lambda k: p[k + 1][0] - p[k][1])
        p[i][1] = p.pop(i + 1)[1]
    return p


for file in sorted(os.listdir(TAKES)):
    who = file[:-4]
    if not file.endswith(".mp3") or ONLY and who not in ONLY:
        continue
    x = read(os.path.join(TAKES, file))
    p = lines(x)
    assert len(p) == len(LINES), (who, len(p))
    y = np.zeros(int(SLOT * len(LINES) * RATE))
    tight = []
    for i, ((a, b), line) in enumerate(zip(p, LINES)):
        z = x[max(0, int((a - .03) * RATE)):int((b + .12) * RATE)].copy()
        z = z[:int((SLOT - .12) * RATE)]
        e = int(.02 * RATE)
        z[:e] *= np.linspace(0, 1, e)
        z[-3 * e:] *= np.linspace(1, 0, 3 * e)
        w = int(.05 * RATE)
        r = np.sqrt((z[:len(z) // w * w].reshape(-1, w) ** 2).mean(1))
        z *= .16 * LOUD.get(line, 1) / np.sqrt((r[r > r.max() * .3] ** 2).mean())
        z = np.tanh(z * 1.4) / 1.4                                              # a shout has no single loudest moment
        at = int((i * SLOT + .04) * RATE)
        y[at:at + len(z)] += z
        tight.append("%s %.2f" % (line, len(z) / RATE))
    aud.Sound.buffer(np.stack([y, y], 1).astype("f"), RATE).write(os.path.join(OUT, "sounds", "lost-%s.wav" % who), RATE, 2, aud.FORMAT_S16, aud.CONTAINER_WAV, aud.CODEC_PCM)
    print("LOST", who, "peak %.2f" % np.abs(y).max(), " ".join(tight), "| next to tell apart %.2f" % min(p[k + 1][0] - p[k][1] for k in range(len(p) - 1)))
