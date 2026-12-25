"""The voices of the Wendigo's night: cuts every person's take into its lines and puts each line in its own slot.
    blender -b -P people.py -- OUT TAKES lost|call|crew [person ..]
lost: the people out in the storm. call: what players shout to each other with a button, and what the Wendigo copies.
crew: the conductor, who counts the people who made it to the train.
TAKES has one mp3 for each person (ElevenLabs Voice Design; the descriptions and the scripts are in VOICES.md next to this).
Writes OUT/sounds/<lost, call or crew>-<person>.wav: line n starts at n * SLOT seconds. Shared/Voices has the same order.
Dry on purpose: the snow over somebody, the distance and the Wendigo's wrong copy are made in the game (Shared/Voices)."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from synth import *
import aud

start(3)
OUT = sys.argv[sys.argv.index("--") + 1]
TAKES = sys.argv[sys.argv.index("--") + 2]
KIND = sys.argv[sys.argv.index("--") + 3]
ONLY = sys.argv[sys.argv.index("--") + 4:]
SLOT = 3.0
# every line and about how many seconds it takes to say
LINES = {
    "lost": {"Help": .55, "HelpMe": .85, "Here": 1.1, "OverHere": 1.05, "Snow": 1.5, "Hello": 2.1, "Hands": 1.5, "Leave": 1.15, "Way": .6, "Light": 1.05, "Thanks": 2.3},
    "call": {"Here": 1.0, "Where": 1.0, "Help": .85, "Run": .5, "Wait": .95, "Found": 1.3, "Behind": .9, "Way": .8, "Anybody": 1.35, "Dig": .9, "Rope": 1.0, "Train": 1.05},
    "crew": {"Back": 1.4, "Warm": 1.7, "One": .95, "Two": .95, "Three": .95, "Four": .95, "Last": 1.0, "Board": 2.4, "NotOurs": 1.3, "Worse": 1.3},
}[KIND]
LOUD = {"Hello": .75, "Hands": .6, "Way": .75, "Thanks": .7, "Light": .85} if KIND == "lost" else {"NotOurs": .6, "Worse": .75, "Warm": .85}           # what isn't shouted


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
    """which pieces belong to which line: a pause inside "Hello? Is somebody there?" can be longer than one between two lines"""
    p, long = heard(x), list(LINES.values())
    best = {(0, 0): (0, None)}
    for k in range(1, len(LINES) + 1):
        for b in range(k, len(p) + 1):
            tries = [(best[(k - 1, a)][0] + np.log((p[b - 1][1] - p[a][0]) / long[k - 1]) ** 2, a) for a in range(k - 1, b) if (k - 1, a) in best]
            if tries:
                best[(k, b)] = min(tries)
    out, b = [], len(p)
    for k in range(len(LINES), 0, -1):
        a = best[(k, b)][1]
        out.append([p[a][0], p[b - 1][1]])
        b = a
    return out[::-1]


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
    aud.Sound.buffer(np.stack([y, y], 1).astype("f"), RATE).write(os.path.join(OUT, "sounds", "%s-%s.wav" % (KIND, who)), RATE, 2, aud.FORMAT_S16, aud.CONTAINER_WAV, aud.CODEC_PCM)
    print("VOICE", KIND, who, "peak %.2f" % np.abs(y).max(), " ".join(tight), "| next to tell apart %.2f" % min(p[k + 1][0] - p[k][1] for k in range(len(p) - 1)))
