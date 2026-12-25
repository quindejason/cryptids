# truck_sounds.py : the crew truck starts, and the engine that runs round and round.   bf.sh bigfoot/truck_sounds.py FX
#   FX = the folder of sounds.py. engine2 is the second take of the prompt "engine1" in the README: another engine than the loader's.
#   truck-start   the starter grinds, it catches, and it goes over into the loop
#   truck-run     3 seconds without a seam, for Sounds.loop
import os, sys, wave
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import synth
from synth import *

synth.start(1951)
FX = sys.argv[sys.argv.index("--") + 2]
with wave.open(os.path.join(FX, "engine2.wav")) as w:
    r, c = w.getframerate(), w.getnchannels()
    x = np.frombuffer(w.readframes(w.getnframes()), "<i2").reshape(-1, c).mean(1) / 32768
LOWER = .86                                            # heavier than the recording
x = np.interp(np.arange(int(len(x) / r * RATE / LOWER)) * LOWER * r / RATE, np.arange(len(x)), x)
x = shape(x, lambda f: (1 + 1.1 * np.exp(-((np.maximum(f, 1) - 80) / 45) ** 2)) / (1 + (np.maximum(f, 1) / 5200) ** 4))
at = lambda s: int(s / LOWER * RATE)                   # seconds of the recording


def even(x):                                           # as loud everywhere
    e = np.sqrt(np.convolve(x * x, np.ones(RATE // 3) / (RATE // 3), "same")) + 1e-4
    return x / e * np.median(e)


run = even(x[at(2.6):at(6.8)])
a, long, over = int(.4 * RATE), int(3 * RATE), int(.25 * RATE)
head = run[a:a + over]                                 # the seam goes where the engine beats the same way again
best = max(range(a + long, len(run) - over), key=lambda k: float(np.dot(run[k:k + over:3], head[::3])) / (1e-6 + np.linalg.norm(run[k:k + over:3])))
u = np.linspace(0, np.pi / 2, over)
loop = run[a:best].copy()
loop[:over] = head * np.sin(u) ** 2 + run[best:best + over] * np.cos(u) ** 2
k = .24 / np.sqrt((loop ** 2).mean())
print("LOOP %.3f s, seam %.2f alike" % (len(loop) / RATE, np.dot(run[best:best + over], head) / np.linalg.norm(run[best:best + over]) / np.linalg.norm(head)))
loop = np.tanh(loop * k)
start = np.tanh(x[at(0):at(3.1)] * k * 1.05)
n = int(.9 * RATE)
start[-n:] *= np.cos(np.linspace(0, np.pi / 2, n))     # the loop comes up under it
save("truck-run", loop, np.abs(loop).max(), 0)
save("truck-start", start, min(.95, np.abs(start).max()), .02)
print("CATCHES at %.2f, ends %.2f" % (1.4 / LOWER, len(start) / RATE))
