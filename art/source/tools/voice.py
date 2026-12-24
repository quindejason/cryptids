"""Spoken lines, made with Roblox's own text to speech and shaped here: the narrator of the roll and the calls players make.
    from voice import *;  x = read("Wendigo")          a line as it came out of Studio (24 kHz)
    pitch(x)                                            how high it is every 10 ms, 0 = not voiced
    x = sing(x, up=1.3, slow=1.2)                       higher and longer, without a chipmunk: the periods are laid out again
    up and slow may be functions of the place in the line, 0 to 1. tune = [(second, Hz), ..] sings that melody instead of up."""
import base64, os, re, sys
import numpy as np
from synth import RATE, band, shape, bandpass

VOICE = 24000


def store(folder, target):
    """Takes the lines out of what Studio printed (name:base64 of 8-bit mu-law) and keeps them as .npy"""
    os.makedirs(target, exist_ok=True)
    for f in sorted(os.listdir(folder)):
        text = open(os.path.join(folder, f), encoding="utf8", errors="ignore").read()
        for name, data in re.findall(r"^(\w+):([A-Za-z0-9+/]{2000,}=*)", text, re.M):
            data = data[:len(data) // 4 * 4]
            u = (np.frombuffer(base64.b64decode(data), np.uint8).astype(float) - 128) / 127
            x = np.sign(u) * (np.exp(np.abs(u) * np.log(256)) - 1) / 255
            np.save(os.path.join(target, name + ".npy"), x.astype(np.float32))


def trim(x, floor=.012, before=.02, after=.12):
    e = np.convolve(np.abs(x), np.ones(240) / 240, "same")
    on = np.where(e > floor)[0]
    return x[max(0, on[0] - int(before * VOICE)):on[-1] + int(after * VOICE)] if len(on) else x


def pitch(x, low=70, high=420, hop=240):
    n, out = 720, []
    y = np.concatenate([np.zeros(n), x, np.zeros(n * 2)])
    lags = np.arange(int(VOICE / high), int(VOICE / low))
    for i in range(0, len(x), hop):
        a = y[n + i - n // 2:n + i + n // 2]
        e = np.sum(a * a)
        if e < n * .012 ** 2:
            out.append(0)
            continue
        seg = y[n + i - n // 2:n + i + n // 2 + lags[-1]]
        r = np.correlate(seg, a, "valid")[lags]
        c = np.concatenate([[0], np.cumsum(seg * seg)])
        r = r / np.sqrt(e * (c[lags + n] - c[lags]) + 1e-9)
        best = r.max()
        peak = [k for k in range(1, len(r) - 1) if r[k] >= r[k - 1] and r[k] >= r[k + 1] and r[k] > best * .9]
        out.append(VOICE / lags[peak[0]] if best > .55 and peak else 0)
    f = np.array(out, float)
    for k in range(2, len(f) - 2):  # one odd frame between two that agree
        near = [v for v in f[k - 2:k + 3] if v]
        if len(near) >= 3 and f[k] and abs(np.log(f[k] / np.median(near))) > .25:
            f[k] = np.median(near)
    return f


def sing(x, up=1.0, slow=1.0, tune=None, hop=240):
    f = pitch(x, hop=hop)
    U = up if callable(up) else (lambda k: up)
    S = slow if callable(slow) else (lambda k: slow)
    marks, voiced, i = [], [], int(VOICE * .005)
    while i < len(x):  # one mark on every push of the voice
        v = f[min(len(f) - 1, i // hop)]
        if v:
            p = int(VOICE / v)
            a, b = max(0, i - p // 3), min(len(x), i + p // 3 + 1)
            i = a + int(np.argmax(x[a:b]))
            marks.append(i), voiced.append(True)
            i += p
        else:
            marks.append(i), voiced.append(False)
            i += int(VOICE * .006)
    marks = np.array(marks)
    if len(marks) < 4:
        return x
    # where every moment of the line ends up
    k = np.linspace(0, 1, 1200)
    places = np.concatenate([[0], np.cumsum([S(v) for v in k[:-1]])]) / 1199 * len(x)
    total = int(places[-1])
    out, weight = np.zeros(total + VOICE), np.zeros(total + VOICE)
    t = 0.0
    while t < total:
        src = np.interp(t, places, k) * len(x)
        m = int(np.argmin(np.abs(marks - src)))
        gap = (marks[m + 1] - marks[m]) if m + 1 < len(marks) else (marks[m] - marks[m - 1])
        gap = int(np.clip(gap, 40, 400))
        w = np.hanning(2 * gap + 1)
        a = marks[m] - gap
        piece = np.zeros(2 * gap + 1)
        lo, hi = max(0, a), min(len(x), a + 2 * gap + 1)
        piece[lo - a:hi - a] = x[lo:hi]
        at = int(t) - gap
        lo = max(0, -at)
        out[at + lo:at + 2 * gap + 1] += (piece * w)[lo:]
        weight[at + lo:at + 2 * gap + 1] += w[lo:]
        if voiced[m] and tune:
            sway = 1 + .011 * np.sin(2 * np.pi * 5.3 * t / VOICE)  # nobody holds a note dead still
            t += VOICE / (np.exp(np.interp(src / VOICE, [a for a, _ in tune], [np.log(b) for _, b in tune])) * sway)
        else:
            t += gap / U(src / len(x)) if voiced[m] else gap
    return out[:total] / np.maximum(weight[:total], .35)


def full(x):
    """to 44.1 kHz, like everything else"""
    t = np.arange(int(len(x) * RATE / VOICE)) * VOICE / RATE
    return np.interp(t, np.arange(len(x)), x)


def press(x, amount=4.0):
    """as loud all the way as an announcer: quiet parts come up, the top is rounded"""
    e = np.sqrt(np.convolve(x * x, np.ones(1200) / 1200, "same")) + .02
    y = x / e ** .55
    y /= np.abs(y).max()
    return np.tanh(y * amount) / np.tanh(amount)
