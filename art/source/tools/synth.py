"""Sounds made from nothing but numbers, shared by the monsters' sounds.py. No recording and no sample of anybody else's work.
    from synth import *;  start("wendigo")  -> then save(name, x) writes OUT/sounds/<name>.wav"""
import sys, os, wave
import numpy as np

RATE = 44100
rng = np.random.default_rng(1)
OUT = "."


def start(seed, argv=None):
    global OUT, rng
    OUT = os.path.join(sys.argv[sys.argv.index("--") + 1], "sounds")
    os.makedirs(OUT, exist_ok=True)
    rng = np.random.default_rng(seed)


def hz(midi):
    return 440.0 * 2 ** ((np.asarray(midi, float) - 69) / 12)


def T(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def smooth(a, b, x):
    k = np.clip((x - a) / (b - a), 0, 1)
    return k * k * (3 - 2 * k)


def noise(n):
    return rng.standard_normal(n)


def shape(x, curve, circle=False):
    """Filter by a drawn curve: curve(f) = gain at each frequency. circle: the end runs into the beginning, for loops."""
    n = len(x)
    size = n if circle else 1 << int(np.ceil(np.log2(n * 2)))
    f = np.fft.rfftfreq(size, 1 / RATE)
    return np.fft.irfft(np.fft.rfft(x, size) * curve(f), size)[:n]


def bandpass(lo, hi, soft=.35):
    def curve(f):
        f = np.maximum(f, 1)
        return 1 / np.sqrt(1 + (lo / f) ** (2 / soft)) / np.sqrt(1 + (f / hi) ** (2 / soft))
    return curve


def band(x, lo, hi, soft=.35, circle=False):
    return shape(x, bandpass(lo, hi, soft), circle)


def room(x, seconds, wet, dark=3500, early=()):
    """A place around a sound. early = echoes as (delay, gain)."""
    n = int(seconds * RATE)
    ir = band(noise(n), 180, dark) * np.exp(-np.arange(n) / RATE * 6.9 / seconds)
    ir /= np.sqrt(np.sum(ir ** 2))
    long = len(x) + n
    size = 1 << int(np.ceil(np.log2(long)))
    w = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size)[:long]
    out = np.concatenate([x, np.zeros(n)]) + w * wet
    for delay, gain in early:                      # an echo comes back duller than it went
        k = int(delay * RATE)
        e = band(x, 200, dark * .8)[:long - k]
        out[k:k + len(e)] += e * gain
    return out


def save(name, x, peak=.89, fade=.02):
    x = np.asarray(x, float).copy()
    if fade:
        n = int(fade * RATE)
        x[-n:] *= np.linspace(1, 0, n)
    x = x / np.max(np.abs(x)) * peak
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    e = np.convolve(x ** 2, np.ones(4410) / 4410, "same")
    print(f"{name}: {len(x) / RATE:.2f} s, rms {20 * np.log10(np.sqrt(np.mean(x ** 2))):.1f} dB, loudest at {np.argmax(e) / RATE:.2f} s, ends {abs(x[0]):.3f} {abs(x[-1]):.3f}")
    return x


def path(keys, t):
    """keys = [(seconds, value), ..] -> a soft line through them."""
    k = np.array(keys, float)
    i = np.clip(np.searchsorted(k[:, 0], t, side="right") - 1, 0, len(k) - 2)
    a, b = k[i], k[i + 1]
    return a[:, 1] + (b[:, 1] - a[:, 1]) * smooth(0, 1, (t - a[:, 0]) / np.maximum(b[:, 0] - a[:, 0], 1e-6))


def voice(long, pitch, formants, loud, breath, tilt=1.25, size=1.0, rough=0.0, wide=(80, 100, 140, 220), top=6500):
    """A throat: a buzz (pitch) through a mouth (formants) that both change.
    formants = [(seconds, F1, F2, F3), ..], loud and breath = keys for path(). size > 1: a smaller head. rough: how torn it is, 0-1."""
    t = T(long)
    n = len(t)
    f0 = path(pitch, t)
    f0 = f0 * (1 + .006 * band(noise(n), 1, 9) / .02 * .5 + .008 * np.sin(2 * np.pi * 5.2 * t) * smooth(.15, .6, t))
    phase = 2 * np.pi * np.cumsum(f0) / RATE
    F = [path([(k[0], k[i]) for k in formants], t) * size for i in (1, 2, 3)] + [np.full(n, 3600.0 * size)]

    def mouth(f):
        g = np.zeros(n)
        for i, (c, w) in enumerate(zip(F, wide)):
            g += (1, .72, .40, .22)[i] / np.sqrt(1 + ((f - c) / (w * size * .9)) ** 2)
        return g

    out = np.zeros(n)
    for h in range(1, int(top / np.min(f0)) + 1):
        f = f0 * h
        out += np.sin(phase * h + h * h * .7) * h ** -tilt * mouth(f) * (f < top)
    if rough:                                      # every other beat of the folds is weaker, and the air tears
        out *= 1 + rough * (.7 * np.sin(phase / 2) + .5 * np.sin(phase / 3 + 1)) + rough * .6 * band(noise(n), 20, 90) / .05 * .2
    out *= path(loud, t)
    air, step = np.zeros(n + 4096), 1024
    w = np.hanning(2048)
    x = noise(n + 4096)
    fr = np.fft.rfftfreq(2048, 1 / RATE)
    for s in range(0, n, step):
        j = min(s + 1024, n - 1)
        g = sum((.5, 1, .9, .7)[i] / np.sqrt(1 + ((fr - F[i][j]) / (w2 * 2)) ** 2) for i, w2 in enumerate(wide))
        air[s:s + 2048] += np.fft.irfft(np.fft.rfft(x[s:s + 2048] * w) * g, 2048)
    out = out / np.max(np.abs(out)) + air[:n] / np.max(np.abs(air)) * path(breath, t)
    return out * (1 - smooth(long - .22, long, t))


def put(track, at, x, gain=1.0):
    i = int(at * RATE)
    m = min(len(x), len(track) - i)
    track[i:i + m] += x[:m] * gain


def pictures(names, file):
    """What cannot be heard here can be seen: loudness and pitch over time, one row for each sound."""
    import bpy
    rows = []
    for name in names:
        with wave.open(os.path.join(OUT, name + ".wav")) as w:
            x = np.frombuffer(w.readframes(w.getnframes()), "<i2") / 32768
        size, W, H = 2048, 1100, 150
        cols = np.linspace(0, max(1, len(x) - size), W).astype(int)
        S = np.array([np.abs(np.fft.rfft(np.pad(x[c:c + size], (0, size - len(x[c:c + size]))) * np.hanning(size))) for c in cols]).T
        f = np.geomspace(60, 8000, H) / RATE * size
        S = S[np.clip(f, 0, len(S) - 1).astype(int)]
        S = np.clip((20 * np.log10(S + 1e-5) + 50) / 70, 0, 1)
        rows.append(S), rows.append(np.ones((6, W)))
    p = np.concatenate(rows[::-1])
    im = bpy.data.images.new("s", p.shape[1], p.shape[0])
    im.pixels.foreach_set(np.stack([p, p, p, np.ones_like(p)], -1).astype("f").ravel())
    im.filepath_raw, im.file_format = os.path.join(OUT, file), "PNG"
    im.save()
