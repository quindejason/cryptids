"""The narrator of the roll, cut out of one long take and put on Brady's clock.
    blender -b -P narrator.py -- OUT TAKES [name ..]
The voice is "Monster Narrator" (ElevenLabs Voice Design, chosen by Brady on 24 Dec 2026). README.md has the description he was
made from and the script he read. Writes OUT/sounds/roll-open.wav and one name-<monster>.wav for each monster in the take."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from synth import *
import voice, aud, glide

start(7)
TAKES = sys.argv[sys.argv.index("--") + 2]
ONLY = sys.argv[sys.argv.index("--") + 3:]
# Every name is one take without a cut: file, where it starts, how long it is, then inside it the long first vowel and the last
# vowel, and how far his voice glides up between them in semitones (Brady: 2 to 4). How to say them, with sources, is in README.md
NAMES = {
    "Krampus": ("names-2.mp3", .06, 2.59, (.12, .98), (1.14, 2.00), 3.0),
    "Wendigo": ("names-1.mp3", 3.38, 1.63, (.10, .62), (.90, 1.55), 3.0),
    "ElSilbon": ("names-1.mp3", 6.12, 1.87, (.50, 1.02), (1.10, 1.75), 2.6),
    "ElSilbon-seebon": ("names-1.mp3", 9.08, 1.80, (.45, 1.00), (1.10, 1.70), 2.6),
    "LochNess": ("names-1.mp3", 12.02, 2.52, (.50, 1.05), (2.02, 2.45), 3.0),
    "Bigfoot": ("names-2.mp3", 9.14, 1.88, (.20, .72), (1.00, 1.55), 3.0),
    "Yeti": ("names-2.mp3", 6.77, 1.64, (.08, .72), (.90, 1.50), 3.0),
    "Mothman": ("names-1.mp3", 19.26, 1.50, (.05, .63), (.80, 1.42), 3.0),
    "Double": ("skin-1.mp3", .12, 2.42, (.60, 1.50), (1.80, 2.36), 2.8),      # "The Skinwalker"
    "Chupacabra": ("names-1.mp3", 21.61, 1.71, (.55, 1.05), (1.14, 1.60), 2.6),
}
# Brady heard the first ones 40% longer than he had said them: "a bit slightly too dragged out and slow". Now nearly as he said them
PACE = {"Krampus": .88, "Wendigo": .98}
LOW = 90.                                                       # Hz, his chest voice
AFTER_NAME, AFTER_DATE, AFTER_TIME = .58, .36, .46              # Brady's pauses (.8, .4, .5); a drawn-out name rings into its own


HAVE = {}


def load(path):
    if path not in HAVE:
        HAVE[path] = read(path)
    return HAVE[path]


def read(path):
    s = aud.Sound(path)
    d = s.data()
    d = d.mean(1) if d.ndim > 1 else d
    return np.interp(np.arange(int(len(d) * RATE / s.specs[0])) * s.specs[0] / RATE, np.arange(len(d)), d)


def stretches(x, gap=.25, floor=.035):
    w = int(RATE * .01)
    n = len(x) // w
    e = np.sqrt((x[:n * w].reshape(n, w) ** 2).mean(1))
    on = np.flatnonzero(e > e.max() * floor)
    cut = np.flatnonzero(np.diff(on) > gap / .01)
    a, b = np.r_[on[0], on[cut + 1]], np.r_[on[cut], on[-1]] + 1
    return [x[max(0, int((p - 3) * w)):int((q + 5) * w)] for p, q in zip(a, b) if q - p > 6]


def faster(x, by):
    """the same voice, a little quicker: pieces of it laid over each other where they fit best"""
    if by <= 1.005:
        return x
    w, hop, seek = int(.03 * RATE), int(.015 * RATE), int(.008 * RATE)
    win = np.hanning(w)
    n = int((len(x) / by - w) / hop)
    y, sums = np.zeros(n * hop + w), np.zeros(n * hop + w)
    at = 0
    x = np.r_[x, np.zeros(w + 2 * seek + hop)]
    for i in range(n):
        want = int(i * hop * by)
        if i:
            ref = x[at + hop:at + hop + w]
            best = max(range(max(0, want - seek), want + seek, 4), key=lambda k: float(np.dot(ref[::3], x[k:k + w][::3])))
        else:
            best = 0
        y[i * hop:i * hop + w] += x[best:best + w] * win
        sums[i * hop:i * hop + w] += win
        at = best
    return y / np.maximum(sums, .1)


def level(x, to):
    w = int(.05 * RATE)
    e = np.sqrt((x[:len(x) // w * w].reshape(-1, w) ** 2).mean(1))
    return x * to / np.sqrt((e[e > e.max() * .25] ** 2).mean())


def savored(name):
    """the name as he is to say it: low and held, then a small smooth glide up on the last part, which sinks a little as it dies"""
    take, start, long, first, last, up = NAMES[name]
    x = load(os.path.join(TAKES, take))
    y = x[max(0, int((start - .02) * RATE)):int((start + long + .12) * RATE)]
    f, _ = glide.f0(y)
    t = np.arange(len(f)) * .01
    k = np.hanning(13) / np.hanning(13).sum()
    own = np.convolve(np.pad(np.log2(f), 6, "edge"), k, "valid")
    a, b = first[1] - .12, last[0] + .45 * (last[1] - last[0])
    s = np.clip((t - a) / (b - a), 0, 1)
    s = s * s * (3 - 2 * s)
    goal = np.log2(LOW) - .5 / 12 * np.clip((t - first[0]) / max(.1, a - first[0]), 0, 1) + (up + .5) / 12 * s
    goal -= .8 / 12 * np.clip((t - last[1] + .1) / .35, 0, 1)
    goal += .18 * (own - goal)                                  # a little of his own melody stays in it
    ratio = 2 ** np.clip(goal - own, -.75, .6)
    z = glide.shaped(y, lambda v: float(np.interp(v, t, ratio)),
                     lambda v: PACE.get(name, 1.02))
    e = int((.7 if name == "LochNess" else .3) * RATE)
    z[-e:] *= np.cos(np.linspace(0, np.pi / 2, e))
    return z


def finish(name, pieces, press=1.35):
    n = int(max(at * RATE + len(x) for at, x in pieces)) + int(.7 * RATE)
    y = np.zeros(n)
    for at, x in pieces:
        s = np.arange(len(x)) / RATE
        x = x * smooth(0, .012, s) * smooth(0, .03, s[::-1])
        y[int(at * RATE):int(at * RATE) + len(x)] += x
    # close to the microphone: chest and breath kept, a little steadier, and the smallest room behind him
    y = shape(y, lambda f: bandpass(48, 15000)(f) * (1 + .22 * np.exp(-((np.maximum(f, 1) - 130) / 70) ** 2) + .25 * np.exp(-((np.maximum(f, 1) - 3200) / 1500) ** 2)))
    y = voice.press(y, press)
    save(name, room(y, .55, .05, 2600, ((.05, .05),)), .93)


LINES = {"lines-1.mp3": ["open", "Krampus", "Wendigo", "ElSilbon", "LochNess"], "lines-2.mp3": ["Bigfoot", "Yeti", "Mothman", "Chupacabra"]}
for file, order in LINES.items():
    bits = stretches(load(os.path.join(TAKES, file)))
    if order[0] == "open":
        one, two, tonight = bits[:3]
        order, bits = order[1:], bits[3:]
        if not ONLY or "open" in ONLY:
            one = level(faster(one, 1.12), .13)
            two, tonight = level(faster(two, 1.06), .12), level(tonight, .115)
            finish("roll-open", [(0, one), (2.2, two), (2.2 + len(two) / RATE + .14, tonight)], 2.6)     # it has a machine to talk over
    assert len(bits) == 4 * len(order), (file, len(bits), order)
    for i, name in enumerate(order):
        if ONLY and name not in ONLY:
            continue
        _, day, hour, where = bits[4 * i:4 * i + 4]
        who = level(savored(name), .15)
        a = len(who) / RATE + AFTER_NAME
        b = a + len(day) / RATE + AFTER_DATE - .08
        c = b + len(hour) / RATE + AFTER_TIME - .08
        finish("name-" + name.lower(), [(0, who)], 1.6)                 # all the roll needs: it ends on the name (Brady, 25 Dec 2026)
        finish("case-" + name.lower(), [(0, level(day, .125)), (b - a, level(hour, .125)), (c - a, level(where, .125))], 1.6)   # kept, unused
        print(name, "name %.2f  date %.2f  time %.2f  place %.2f  end %.2f" % (len(who) / RATE, a, b, c, c + len(where) / RATE))
if not ONLY or "Double" in ONLY:
    finish("name-double", [(0, level(savored("Double"), .15))], 1.6)
if not ONLY or "ElSilbon" in ONLY:                                       # the same name without its l, for Brady to compare
    finish("only-elsilbon-seebon", [(0, level(savored("ElSilbon-seebon"), .15))], 1.6)
