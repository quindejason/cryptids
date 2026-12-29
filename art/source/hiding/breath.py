"""The breath of somebody who hides and is scared (Brady, 28 Dec 2026: "THE BREATHING WHEN U HIDE SOUNDS ALL WRONG"). One person for all of it, made from numbers, no recording.
    python3 hiding/breath.py -- OUT      -> OUT/sounds/hide-breath.wav (everything in one file, silence in between) and the lines for Shared/Audio
  In      short, through the nose, in one or two little pulls: whoever is scared doesn't fill their lungs
  Out     through a mouth nearly shut, long, thin, trembling, and stopped before it is empty
  Hold    one quick deeper pull, then the lips close
  Go      let go after holding it: the first of it bursts out, the rest shakes
  Gasp    out of air: a burst and at once a pull with an open throat
  Air is noise shaped by the mouth. Real breath has no hum, few lows (below 250 Hz sounds like wind) and a soft top; the tremble is 5 to 8 a second and never even."""
import os, sys, wave
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import synth
from synth import RATE, T, band, path, smooth, noise, shape


def mouth(peaks, lo, hi):
    def curve(f):
        f = np.maximum(f, 1)
        g = .16 + sum(a / (1 + ((f - c) / w) ** 2) for c, w, a in peaks)
        return g / np.sqrt(1 + (lo / f) ** 6) / np.sqrt(1 + (f / hi) ** 5)
    return curve


NOSE = mouth([(900, 260, .5), (2300, 500, 1), (4300, 900, .7)], 420, 6200)
LIPS = mouth([(520, 160, .6), (1500, 320, 1), (2700, 480, .5)], 300, 4800)
THROAT = mouth([(700, 220, 1), (1250, 260, .9), (2650, 420, .6), (3900, 700, .3)], 260, 5600)


def air(long, a, b, turn, loud, shake=0.0, pace=6.5):
    """noise through mouth a that becomes mouth b at `turn` (0 to 1), as loud as the keys say, trembling by `shake`"""
    t = T(long)
    n = len(t)
    x = noise(n + 4096)[:n]
    k = smooth(turn - .25, turn + .25, t / long)
    y = shape(x, a) / np.std(shape(x, a)) * (1 - k) + shape(x, b) / np.std(shape(x, b)) * k
    w = np.interp(t, np.arange(80) * .05, np.cumsum(synth.rng.normal(0, .16, 80)))    # the tremble wanders
    s = 1 - shake * (.5 + .5 * np.sin(2 * np.pi * pace * t + 2.2 * w)) * smooth(.06, .3, t / long)
    grain = 1 + .22 * band(noise(n), 12, 45) / .045 * .5                                                         # turbulence: never quite even
    return y * path(loud, t) * s * np.clip(grain, .4, 1.8)


def join(*parts):
    end = max(int(at * RATE) + len(x) for at, x in parts)
    y = np.zeros(end)
    for at, x in parts:
        i = int(at * RATE)
        y[i:i + len(x)] += x
    return y


def ins(k):
    a = air(.42 + .05 * k, NOSE, NOSE, .5, [(0, 0), (.09, .5), (.26 + .04 * k, .8), (.42 + .05 * k, 0)])
    return a if k == 0 else join((0, a * .75), (.36 + .03 * k, air(.36, NOSE, LIPS, .8, [(0, 0), (.1, .8), (.22, .7), (.36, 0)])))


def outs(k):
    n = 1.0 + .17 * k
    return air(n, THROAT, LIPS, .22, [(0, 0), (.07, .6), (.22, .5), (n * .62, .3), (n - .12, .12), (n, 0)], .5 + .06 * k, 5.6 + .8 * k)


SET = {
    "HideIn": [ins(0), ins(1), ins(2)],
    "HideOut": [outs(0), outs(1), outs(2), outs(3)],
    "HideHold": [air(.62, THROAT, NOSE, .35, [(0, 0), (.12, .7), (.4, 1), (.56, .25), (.62, 0)])],
    "HideGo": [air(1.5, THROAT, LIPS, .3, [(0, 0), (.04, 1), (.2, .75), (.7, .4), (1.3, .12), (1.5, 0)], .55, 6.2 + .7 * k) for k in range(2)],
    "HideGasp": [join((0, air(.5, THROAT, THROAT, .5, [(0, 0), (.03, 1), (.2, .6), (.5, 0)], .2)), (.52, air(.7, THROAT, THROAT, .5, [(0, 0), (.16, .9), (.5, 1), (.7, 0)])),
                      (1.28, air(.9, THROAT, LIPS, .4, [(0, 0), (.06, .7), (.4, .4), (.9, 0)], .5))) for _ in range(2)],
}

if __name__ == "__main__":
    synth.start(77)
    out, at, lines = [], 0.0, []
    for name, takes in SET.items():
        row = []
        for x in takes:
            x = x / np.sqrt(np.mean(x ** 2))                   # as loud as each other, over all of their length
            x = np.tanh(x * .105 / .8) * .8
            e = np.convolve(x ** 2, np.ones(1764) / 1764, "same")
            row.append("{ ID, 1, %.2f, %.2f, %.2f }" % (at, np.argmax(e) / RATE, len(x) / RATE + .02))
            out += [x, np.zeros(int((np.ceil((at + len(x) / RATE + .35) * 10) / 10 - at) * RATE) - len(x))]
            at += (len(out[-1]) + len(x)) / RATE
        lines.append("\t%s = { %s }," % (name, ", ".join(row)))
    y = np.concatenate(out)
    with wave.open(os.path.join(synth.OUT, "hide-breath.wav"), "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes((y * 32767).astype("<i2").tobytes())
    print("%.2f s, peak %.2f, rms of a breath about .105" % (len(y) / RATE, np.max(np.abs(y))))
    print("\n".join(lines))
