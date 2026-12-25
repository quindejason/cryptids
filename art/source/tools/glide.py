"""Changes the melody and the length of a voice without changing the voice: the shape of every push of his voice stays as it is,
only the time between them changes, so a higher end is still the same man (Brady, 24 Dec 2026: "never switch vocal registers")."""
import numpy as np
R = 44100

def f0(x, low=55, high=190):
    """Hz every 10 ms, followed along the whole name, with the creaky places filled in from around them"""
    y = np.convolve(x, np.hanning(41) / np.hanning(41).sum(), "same")[::4]; r = R / 4
    hop, w = int(r * .01), int(r * .045)
    lags = np.arange(int(r / high), int(r / low) + 1); C = []
    for i in range(0, len(x) // 4, hop):
        a = max(0, i - w // 2); s = y[a:a + w + lags[-1]]
        if len(s) < w + lags[-1]: s = np.pad(s, (0, w + lags[-1] - len(s)))
        b = s[:w]; e = np.sqrt((b * b).sum()) + 1e-6
        C.append([(b * s[l:l + w]).sum() / (e * (np.sqrt((s[l:l + w] ** 2).sum()) + 1e-6)) for l in lags])
    C = np.array(C); L = np.log(lags); n = len(C)                      # the smoothest path through the likeliest lags
    jump = 14 * np.abs(L[:, None] - L[None]); cost = -C[0]; back = []
    for c in C[1:]:
        t = cost[:, None] + jump; k = t.argmin(0); back.append(k); cost = t[k, np.arange(len(lags))] - c
    k = int(cost.argmin()); path = [k]
    for b in back[::-1]: k = int(b[k]); path.append(k)
    p = np.array(path[::-1]); f = r / lags[p]; sure = C[np.arange(n), p]
    return f, sure

def shaped(x, ratio, slow):
    """ratio(second), slow(second): how much higher and how much longer the voice is there"""
    f, sure = f0(x); T = np.arange(len(f)) * .01
    marks, i = [], 0
    while i < len(x):
        p = int(R / np.interp(i / R, T, f)); a, b = max(0, i - p // 4), min(len(x), i + p // 4 + 1)
        v = np.interp(i / R, T, sure) > .25
        j = a + int(np.argmax(np.abs(x[a:b]))) if v and marks else i
        if marks and j <= marks[-1]: j = marks[-1] + p
        marks.append(j); i = j + p
    marks = np.array(marks); gaps = np.diff(marks, append=marks[-1] + (marks[-1] - marks[-2]))
    t = np.arange(len(f) + 1) * .01; long = np.concatenate([[0], np.cumsum([slow(v) * .01 for v in t[:-1]])])
    total = int(long[-1] * R); out = np.zeros(total + R); weight = np.zeros(total + R); at = 0.
    while at < total:
        src = np.interp(at / R, long, t); m = int(np.argmin(np.abs(marks - src * R))); g = int(np.clip(gaps[m], 150, 900))
        w = np.hanning(2 * g + 1); a = marks[m] - g; s = np.zeros(2 * g + 1); lo, hi = max(0, a), min(len(x), a + 2 * g + 1)
        if hi > lo: s[lo - a:hi - a] = x[lo:hi]
        o = int(at) - g; k = max(0, -o); out[o + k:o + 2 * g + 1] += (s * w)[k:]; weight[o + k:o + 2 * g + 1] += w[k:]
        voiced = np.interp(src, T, sure) > .25
        at += g / ratio(src) if voiced else g
    return out[:total] / np.maximum(weight[:total], .5)
