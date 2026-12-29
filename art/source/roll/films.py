"""The narrator in the opening films: cuts his takes into lines and puts each line in its own slot.
    blender -b -P films.py -- OUT TAKES [film ..]
The same voice as in the roll ("Monster Narrator", README.md). TAKES has <film>-1.mp3 and <film>-2.mp3, two readings of one script;
USE says which reading a line comes from. Writes OUT/sounds/told-<film>.wav: line n starts at n * SLOT seconds (Shared/Audio, Told)."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from synth import *
import voice, aud

start(5)
OUT, TAKES = sys.argv[sys.argv.index("--") + 1:][:2]
ONLY = sys.argv[sys.argv.index("--") + 3:]
SLOT = 4.0
# every line, and about how many seconds he needs for it
FILMS = {
    "wendigo": {"Stopped": 1.7, "Some": 1.9, "None": 1.5, "Call": .8, "Listen": 2.2, "Dig": .8, "Rope": 1.6, "Voice": 3.0, "Enough": 2.85},
    "elsilbon": {"Midnight": 1.4, "Heard": 1.0, "Loud": 2.6, "Faint": 1.1, "Behind": 1.7, "Bone": 1.9, "Find": .7, "Bury": 2.4},
    "krampus": {"Village": 2.4, "Same": 1.3, "Seven": 1.4, "Bells": 1.3, "Stop": 1.0, "Count": .9, "Gifts": 1.5, "Boots": 2.2, "Midnight": 1.8, "Room": 1.6},
    "lochness": {"Bridge": 3.0, "Mist": 2.0, "Shore": 1.6, "Lamps": 2.2, "Else": 2.1, "Water": 2.0, "Land": 1.7, "Horn": 2.5},
    # the place and the year of every film, read out (Brady, 25 Dec). The two that are still to come are in it already
    "places": {"Bigfoot": 3.5, "ElSilbon": 3.5, "Wendigo": 3.3, "Krampus": 3.1, "LochNess": 3.2, "Yeti": 3.4, "Mothman": 3.9, "Chupacabra": 3.0},
    "yeti": {"Tunnels": 3.4, "Blast": 2.1, "Plant": 3.0, "Hears": 1.6, "Prints": 1.8, "Handle": 2.4, "Run": 1.6},
    "double": {"Place": 3.85, "Buried": 2.2, "Supper": 2.45, "Asked": 2.6, "Plate": 1.46, "Empty": 2.3, "Blue": 1.24, "Nests": 1.1, "Friend": 1.4, "Hand": 2.4},
    "bigfoot": {"August": 2.4, "Barefoot": 2.0, "Rocks": 1.7, "Barrel": 1.6, "Truck": 2.4, "Parts": 1.8, "Drive": 1.3, "Engine": 2.3, "Crickets": 2.6},
    # the second jobs of 26 Dec: two or three new lines for each of four films, all in one file (Shared/Audio puts them with their film)
    "second": {"BigfootCreek": 1.6, "BigfootWinch": 1.4, "KrampusRing": 1.7, "KrampusGo": 1.2, "ElSilbonHere": 1.0, "ElSilbonWhistle": 1.9, "ElSilbonRest": 2.2, "WendigoBoiler": 1.9, "WendigoWood": 2.2},
    # the Wendigo's two jobs as they are since 27 Dec, recorded that evening: fires-1.mp3 and fires-2.mp3 are the two takes
    "fires": {"WendigoFires": 1.8, "WendigoEngine": 2.7},
    # 28 Dec, the five that were only text in Bigfoot's, Krampus's and the Yeti's films, and all ten of the Skinwalker's (Brady: "jason doesnt have elevenlabs he cant record them")
    "missing": {"BigfootFlood": 2.1, "BigfootPumps": 1.5, "BigfootBridge": 2.0, "KrampusShrines": 1.6, "YetiWires": 1.3},
    "crowd": {"DoublePlaceTwo": 3.5, "DoubleTaking": 2.4, "DoubleRan": 2.4, "DoubleLeft": 1.5, "DoubleArrived": 1.4, "DoubleCounted": 1.0, "DoubleBoard": 2.6, "DoubleGraves": 3.5, "DoubleAnyone": 2.2, "DoubleHandTwo": 2.7},
    # 29 Dec, how you get out (Brady: "it should say lik eget out with the rope bridge or the truck"): ways-1.mp3 and ways-2.mp3, 202 credits
    "ways": {"BigfootOutBridge": 2.0, "BigfootOutTruck": 1.06, "WendigoTrain": 1.5, "WendigoCart": 1.14, "DoubleTruck": 2.25},
}
# Lines he read again: <name>-1.mp3 and <name>-2.mp3, the newest last. They go into the slot of the line they replace
LATER = {
    "later": [("bigfoot", "Truck", 2.4), ("bigfoot", "Parts", 2.4), ("bigfoot", "Drive", 2.5), ("krampus", "Boots", 2.6), ("krampus", "Midnight", 2.2)],
    # Brady, 25 Dec: "why does it say he hears every engine in the valley, and why does it say if the crickets stop dont run?" Plain rules only
    "plain": [("bigfoot", "Drive", 3.35), ("bigfoot", "Engine", 3.4), ("bigfoot", "Crickets", 2.95), ("krampus", "Midnight", 3.4), ("wendigo", "Enough", 2.85)],
    "plainloch": [("lochness", "Else", 2.0), (None, None, 3.0)],
}
USE = {("missing", "KrampusShrines"): 2, ("crowd", "DoublePlaceTwo"): 2}
WHOLE = {"crowd": "DoublePlaceTwo"}                             # longer than a slot: cut off in its own, and once more whole behind the last one
# USE                                                        # {("wendigo", "Voice"): 2}: otherwise the calmer one, see below


def read(path):
    s = aud.Sound(path)
    d = s.data()
    d = d.mean(1) if d.ndim > 1 else d
    return np.interp(np.arange(int(len(d) * RATE / s.specs[0])) * s.specs[0] / RATE, np.arange(len(d)), d)


def heard(x, least=.14, floor=.03):
    w = int(RATE * .01)
    n = len(x) // w
    e = np.sqrt((x[:n * w].reshape(n, w) ** 2).mean(1))
    on = np.flatnonzero(e > e.max() * floor)
    cut = np.flatnonzero(np.diff(on) > least / .01)
    a, b = np.r_[on[0], on[cut + 1]] * .01, (np.r_[on[cut], on[-1]] + 1) * .01
    return [[p, q] for p, q in zip(a, b) if q - p > .1]


def lines(x, long):
    """which pieces belong to which line: a line may have a pause inside, but two lines always have a longer one between them"""
    p = heard(x)
    best = {(0, 0): (0, None)}
    for k in range(1, len(long) + 1):
        for b in range(k, len(p) + 1):
            tries = [(best[(k - 1, a)][0] + np.log((p[b - 1][1] - p[a][0]) / long[k - 1]) ** 2 - (.25 * min(1.2, p[a][0] - p[a - 1][1]) if a else 0), a)
                     for a in range(k - 1, b) if (k - 1, a) in best]
            if tries:
                best[(k, b)] = min(tries)
    out, b = [], len(p)
    for k in range(len(long), 0, -1):
        a = best[(k, b)][1]
        out.append((p[a][0], p[b - 1][1]))
        b = a
    return out[::-1]


def level(x, to):
    w = int(.05 * RATE)
    e = np.sqrt((x[:len(x) // w * w].reshape(-1, w) ** 2).mean(1))
    return x * to / np.sqrt((e[e > e.max() * .25] ** 2).mean())


def cuts(name, long):
    out = []
    for n in 1, 2:
        x = read(os.path.join(TAKES, "%s-%d.mp3" % (name, n)))
        out.append([(x[max(0, int((a - .03) * RATE)):int((b + .14) * RATE)], b - a) for a, b in lines(x, long)])
    return out


LATER = {name: these for name, these in LATER.items() if not ONLY or any(of in ONLY for of, _, _ in these)}   # one film alone needs only its own takes
later = {name: cuts(name, [s for _, _, s in these]) for name, these in LATER.items()}
for film, script in FILMS.items():
    if ONLY and film not in ONLY:
        continue
    first = [line for line in script if (film, line) != ("wendigo", "Enough")]   # this one was only read later
    takes = [t + [None] * (len(script) - len(first)) for t in cuts(film, [script[line] for line in first])]
    for name, these in LATER.items():
        for i, (of, line, _) in enumerate(these):
            if of == film:
                for n in 0, 1:
                    takes[n][list(script).index(line)] = later[name][n][i]
    y = np.zeros(int(SLOT * (len(script) + 2 * (film in WHOLE)) * RATE))
    for i, line in enumerate(script):
        told = []
        for z, long in (t[i] for t in takes):
            f = voice.pitch(np.interp(np.arange(int(len(z) * 24000 / RATE)) * RATE / 24000, np.arange(len(z)), z), low=50)
            f = f[f > 0]
            told.append((long, float(np.median(f)), float(np.percentile(f, 90) / np.percentile(f, 10))))
        calm = min((0, 1), key=lambda n: told[n][1] / 100 + told[n][2] / 2)   # low, and little melody: "the narrator should never sound excited"
        n = USE.get((film, line), calm + 1) - 1
        for slot, room_for in [(i, SLOT)] + [(len(script), 2 * SLOT)] * (WHOLE.get(film) == line):
            z = level(takes[n][i][0], .13)[:int((room_for - .1) * RATE)].copy()
            e = int(.03 * RATE)
            z[:e // 2] *= np.linspace(0, 1, e // 2)
            z[-3 * e:] *= np.linspace(1, 0, 3 * e)
            at = int((slot * SLOT + .04) * RATE)
            y[at:at + len(z)] += z
        print("TOLD %-9s %-9s take %d | " % (film, line, n + 1) + " | ".join("%.2f s %.0f Hz %.2f" % t for t in told))
    # the same place as in the roll: close to the microphone, chest and breath kept, and the smallest room behind him
    y = shape(y, lambda f: bandpass(48, 15000)(f) * (1 + .22 * np.exp(-((np.maximum(f, 1) - 130) / 70) ** 2) + .25 * np.exp(-((np.maximum(f, 1) - 3200) / 1500) ** 2)))
    save("told-" + film, room(voice.press(y, 1.6), .55, .05, 2600, ((.05, .05),)), .93)
