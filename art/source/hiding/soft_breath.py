"""The breath of somebody who hides, from a real person (Brady, 29 Dec 2026, about the first one: "the breath noises r a bit harsh could u make them more soft breathing like real breathing
rather than animal breathing?"). The first one (breath.py) was noise shaped by numbers: twice as bright as a person, and it came on too suddenly.
    python3 hiding/soft_breath.py -- OUT RECORDING.wav      -> OUT/sounds/hide-breath-soft.wav and the lines for Shared/Audio
  RECORDING  "Man breathing regularly then faster" by exe2be, freesound.org/s/512741, CC0. Only its calm part is used, the fast part sounds like a dog
  In, Out    his own breaths, one by one, each with a soft beginning
  Hold       a quick quiet breath in, then nothing
  Go         a long one out after holding it, trembling a little
  Gasp       a quick breath in, one out, and two smaller ones: quiet, whoever hides doesn't want to be heard
  Quicker or slower keeps his voice (ffmpeg atempo): played faster he would sound like something small"""
import os, sys, wave, subprocess
import numpy as np
R = 44100
OUT, SRC = sys.argv[sys.argv.index("--") + 1:][:2]
raw = subprocess.run(["ffmpeg", "-v", "0", "-i", SRC, "-ac", "1", "-ar", str(R), "-af", "highpass=f=140,lowpass=f=5200:p=1", "-f", "f32le", "-"], capture_output=True).stdout
y = np.frombuffer(raw, "f4").astype(float)
rng = np.random.default_rng(29)
INS = [(.17, 1.10), (2.55, 3.55), (4.88, 5.82), (7.14, 8.15), (9.50, 10.45)]
OUTS = [(1.20, 2.25), (3.58, 4.60), (5.95, 6.80), (8.34, 9.38), (10.66, 11.52)]


def soft(x, a, b):                                     # a: seconds to come, b: to go
    x = x.copy()
    n, m = int(a * R), int(b * R)
    x[:n] *= .5 - .5 * np.cos(np.pi * np.arange(n) / n)
    x[-m:] *= .5 + .5 * np.cos(np.pi * np.arange(m) / m)
    return x


def level(x):                                          # as loud as each other, by the loudest quarter second
    e = np.convolve(x ** 2, np.ones(R // 4) / (R // 4), "same")
    return x / np.sqrt(e.max())


def take(at, tempo=1.0, a=.12, b=.2):
    x = y[int(at[0] * R):int(at[1] * R)]
    if tempo != 1:
        x = np.frombuffer(subprocess.run(["ffmpeg", "-v", "0", "-f", "f32le", "-ar", str(R), "-ac", "1", "-i", "-", "-af", "atempo=%.3f" % tempo, "-f", "f32le", "-"], input=x.astype("f4").tobytes(), capture_output=True).stdout, "f4").astype(float)
    return level(soft(x, a, b))


def shiver(x, much, pace):
    t = np.arange(len(x)) / R
    w = np.interp(t, np.arange(60) * .06, np.cumsum(rng.normal(0, .2, 60)))
    return x * (1 - much * (.5 + .5 * np.sin(2 * np.pi * pace * t + 2.5 * w)))


def join(*parts):
    z = np.zeros(max(int(at * R) + len(x) for at, x in parts))
    for at, x in parts:
        z[int(at * R):int(at * R) + len(x)] += x
    return z


SET = {
    "HideIn": [take(a) for a in INS],
    "HideOut": [shiver(take(a, a=.14), .22, 4.6 + .3 * i) for i, a in enumerate(OUTS)],
    "HideHold": [take(INS[0], 1.55, .07, .12), take(INS[2], 1.5, .07, .12)],
    "HideGo": [shiver(take(OUTS[0], .74, .09, .4), .42, 5), shiver(take(OUTS[3], .74, .09, .4), .42, 5.6)],
    "HideGasp": [join((0, take(INS[i], 1.8, .05, .1)), (.62, .8 * shiver(take(OUTS[j], 1.25, .09), .35, 5.4)), (1.52, .6 * take(INS[k], 1.4, .08)), (2.22, .6 * shiver(take(OUTS[l], 1.1, .1), .3, 5))) for i, j, k, l in ((1, 0, 4, 2), (3, 3, 0, 4))],
}
if __name__ == "__main__":
    out, at, lines = [], 0.0, []
    for name, takes in SET.items():
        row = []
        for x in takes:
            x = x * .13
            e = np.convolve(x ** 2, np.ones(1764) / 1764, "same")
            row.append("{ ID, 1, %.2f, %.2f, %.2f }" % (at, np.argmax(e) / R, len(x) / R + .02))
            out += [x, np.zeros(int((np.ceil((at + len(x) / R + .35) * 10) / 10 - at) * R) - len(x))]
            at += (len(out[-1]) + len(x)) / R
        lines.append("\t%s = { %s }," % (name, ", ".join(row)))
    z = np.concatenate(out)
    os.makedirs(os.path.join(OUT, "sounds"), exist_ok=True)
    with wave.open(os.path.join(OUT, "sounds", "hide-breath-soft.wav"), "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(R)
        w.writeframes((np.clip(z, -1, 1) * 32767).astype("<i2").tobytes())
    print("%.2f s, peak %.2f" % (len(z) / R, np.abs(z).max()))
    print("\n".join(lines))
