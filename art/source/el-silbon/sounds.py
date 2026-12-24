# sounds.py : El Silbon's sounds, made from nothing but numbers. No recording and no sample of anybody else's work.
#   b.sh el-silbon/sounds.py            writes everything into out/sounds/*.wav and prints what it measured
#   whistle-loud   far away: open air, echoes over the water (LOUD MEANS FAR)
#   whistle-soft   right behind you: dry, all breath, no echo (SOFT MEANS CLOSE)
#   note-1..7      the hum of each bone, lowest first
#   joropo         the band of the dance: harp, cuatro, maracas. 16 bars, loops without a seam
#   joropo-end     how it dies: takes over from the loop at bar 14 (10.83 s). The maracas stop, then the harp, and the cuatro slows down alone
#   bell, breath-out, chair, night-rain (loops)
import sys, os, wave
import numpy as np

RATE = 44100
rng = np.random.default_rng(1974)
OUT = os.path.join(sys.argv[sys.argv.index("--") + 1], "sounds")
os.makedirs(OUT, exist_ok=True)

# Our seven notes. They climb like the ones in the legend, but in a minor scale whose last step never comes home.
NOTES = [79, 81, 82, 84, 86, 87, 90]                # G5 A5 Bb5 C6 D6 Eb6 F#6
LONG = [0.26, 0.24, 0.28, 0.26, 0.30, 0.42, 1.15]   # he is in no hurry at the end


def hz(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def T(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def smooth(a, b, x):
    k = np.clip((x - a) / (b - a), 0, 1)
    return k * k * (3 - 2 * k)


def shape(x, curve):
    """Filter by a drawn curve: curve(f) = gain at each frequency."""
    n = len(x)
    size = 1 << int(np.ceil(np.log2(n * 2)))
    f = np.fft.rfftfreq(size, 1 / RATE)
    return np.fft.irfft(np.fft.rfft(x, size) * curve(f), size)[:n]


def noise(n):
    return rng.standard_normal(n)


def band(x, lo, hi, soft=0.35):
    def curve(f):
        f = np.maximum(f, 1)
        return 1 / np.sqrt(1 + (lo / f) ** (2 / soft)) / np.sqrt(1 + (f / hi) ** (2 / soft))
    return shape(x, curve)


def room(x, seconds, wet, dark=3500, early=(), tail=1.0):
    """A place around a sound. early = echoes as (delay, gain)."""
    n = int(seconds * RATE)
    t = np.arange(n) / RATE
    ir = band(noise(n), 180, dark) * np.exp(-t * 6.9 / seconds) * tail
    ir /= np.sqrt(np.sum(ir ** 2))
    for delay, gain in early:
        k = int(delay * RATE)
        ir[k:k + 220] += gain * np.hanning(220) / 14
    long = len(x) + n
    size = 1 << int(np.ceil(np.log2(long)))
    w = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size)[:long]
    return np.concatenate([x, np.zeros(n)]) + w * wet


def save(name, x, peak=0.89, fade=0.02):
    x = np.asarray(x, dtype=float)
    if fade:
        n = int(fade * RATE)
        x[-n:] *= np.linspace(1, 0, n)
    x = x / np.max(np.abs(x)) * peak
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    rms = 20 * np.log10(np.sqrt(np.mean(x ** 2)))
    print(f"{name}: {len(x) / RATE:.2f} s, loudness {rms:.1f} dB, first {abs(x[0]):.3f}, last {abs(x[-1]):.3f}")
    return x


def pitch_of(x, at, seconds=0.12):
    """What is really in there: the strongest frequency at a moment."""
    n = int(seconds * RATE)
    s = x[int(at * RATE):int(at * RATE) + n] * np.hanning(n)
    size = 1 << 17
    return np.fft.rfftfreq(size, 1 / RATE)[np.argmax(np.abs(np.fft.rfft(s, size)))]


# ------------------------------------------------------------------ the whistle
def whistle(breath, gap, vibrato, slide, down=0, slow=1.0):
    """One pair of lips. breath = how much air is heard beside the tone."""
    total = sum(LONG) * slow + gap * len(LONG) + 0.5
    t = T(total)
    f, a = np.zeros_like(t), np.zeros_like(t)
    marks, start = [], 0.05
    last = hz(NOTES[0] - down) * 0.93
    for i, (note, long) in enumerate(zip(NOTES, LONG)):
        long *= slow
        end = start + long
        on = (t >= start) & (t < end + gap)
        u = t[on] - start
        goal = hz(note - down)
        # the pitch comes from the last note and overshoots a little, as lips do
        path = last + (goal - last) * smooth(0, slide, u) * (1 + 0.012 * np.exp(-((u - slide) / 0.03) ** 2))
        path *= 2 ** (vibrato * smooth(0.18, 0.6, u) * np.sin(2 * np.pi * 5.1 * u) / 1200)
        if i == 6:  # the last one hangs, and sinks as the air runs out
            path *= 2 ** (-70 * smooth(long * 0.62, long + gap, u) / 1200)
        f[on] = path
        swell = smooth(0, 0.045, u) * (1 - smooth(long - 0.05, long + gap * 0.7, u))
        if i == 6:
            swell = smooth(0, 0.07, u) * (1 - 0.35 * smooth(0.1, 0.7, u)) * (1 - smooth(long * 0.55, long + gap * 0.9, u))
        a[on] = swell * (0.72 + 0.045 * i)
        marks.append((start + long * 0.55, goal))
        start, last = end + gap, goal
    f[f == 0] = last
    # air is never steady
    a *= 1 + 0.06 * band(noise(len(t)), 1, 9)[:len(t)] / 0.02 * 0.02
    phase = 2 * np.pi * np.cumsum(f) / RATE
    tone = np.sin(phase) + 0.05 * np.sin(2 * phase + 0.4) + 0.014 * np.sin(3 * phase)
    # the air that sings along with the tone: noise carried at the pitch, plus a plain hiss of lips
    slowly = band(noise(len(t)), 5, 90)
    slowly /= np.std(slowly)
    halo = slowly * np.sin(phase + 1.1)
    hiss = band(noise(len(t)), 1800, 9000)
    hiss /= np.std(hiss)
    air = np.sqrt(np.maximum(a, 0))
    return a * tone + breath * (0.45 * a * halo + 0.16 * air * hiss), marks


def check(name, x, marks):
    off = [1200 * np.log2(pitch_of(x, at) / goal) for at, goal in marks]
    print("   notes off by (cents):", " ".join(f"{o:+.0f}" for o in off))


loud, marks = whistle(0.10, 0.045, 16, 0.075)
far = band(loud, 350, 5200)
far = room(far, 3.4, 0.55, dark=2600, early=((0.31, 2.2), (0.52, 1.3), (0.83, 0.8)))
check("loud", save("whistle-loud", far, 0.92, 0.6), marks)

near, marks = whistle(0.62, 0.075, 9, 0.095, slow=1.12)
near = near + 0.05 * band(noise(len(near)), 250, 1400) * smooth(0, 0.3, T(len(near) / RATE)[:len(near)])
near = room(near, 0.16, 0.10, dark=5000)
check("soft", save("whistle-soft", near, 0.60, 0.15), marks)

# ------------------------------------------------------------------ the bones hum
for i, note in enumerate(NOTES):
    t = T(2.4)
    f = hz(note - 12) * 2 ** (5 * np.sin(2 * np.pi * 4.3 * t) * smooth(0.3, 1, t) / 1200)
    p = 2 * np.pi * np.cumsum(f) / RATE
    env = smooth(0, 0.16, t) * np.exp(-t * 1.5)
    body = np.sin(p) + 0.22 * np.sin(2 * p) * np.exp(-t * 3) + 0.10 * np.sin(3 * p + 1) + 0.05 * np.sin(5.4 * p)
    air = band(noise(len(t)), hz(note - 12) * 0.8, hz(note - 12) * 1.6)
    knock = band(noise(len(t)), 900, 3800) * np.exp(-t * 90)
    x = env * (body + 0.35 * air / np.std(air) * 0.3) + 0.5 * knock / np.std(knock[:400]) * 0.25
    save(f"note-{i + 1}", room(x, 1.1, 0.30, dark=2400), 0.7, 0.3)

# ------------------------------------------------------------------ the band
BAR = 2 / 2.4            # the film's beat: 2.4 stamps a second, two in a bar, six quavers
Q = BAR / 6


def pluck(midi, long, bright, decay, where=0.18, stiff=0.00006):
    t = T(long)
    f0, x = hz(midi), np.zeros(int(long * RATE))
    for n in range(1, 26):
        f = f0 * n * np.sqrt(1 + stiff * n * n)
        if f > 9500:
            break
        x += abs(np.sin(np.pi * n * where)) / n ** bright * np.exp(-t * decay * (1 + 0.32 * n) * (f0 / 220) ** 0.35) * np.sin(2 * np.pi * f * t + n * 0.7)
    click = band(noise(len(t)), 1200, 6000) * np.exp(-t * 240)
    return (x + 0.05 * click) * smooth(0, 0.0016, t)


def put(track, at, x, gain):
    k = max(0, int(round(at * RATE)))
    n = min(len(x), len(track) - k)
    if n > 0:
        track[k:k + n] += x[:n] * gain


D, G, A = (50, 57, 62), (43, 50, 55), (45, 52, 57)     # bass notes of the three chords
CHORD = {"D": (57, 62, 66, 69), "G": (55, 62, 67, 71), "A": (57, 61, 64, 67)}
ORDER = ["D", "G", "A", "A"] * 4
_ = None
TUNE = [  # six quavers a bar. Written for this film
    [86, 81, 78, 81, 86, 90], [91, 86, 83, 86, 91, 88], [88, 85, 81, 85, 88, 91], [90, 88, 85, 88, 85, 81],
    [78, _, 81, _, 86, _], [83, 86, _, 91, 90, 88], [85, _, 88, _, 91, _], [90, 91, 90, 88, 85, 81],
    [86, 86, _, 90, 90, _], [91, 91, _, 95, 93, 91], [93, _, 91, 88, _, 85], [88, 85, 81, 79, 76, 73],
    [74, 78, 81, 86, 90, 93], [95, 91, 86, 91, 86, 83], [81, 85, 88, 91, 88, 85], [88, _, 85, _, 81, 85],
]
BASS = {"D": D, "G": G, "A": A}


def play():
    """Once round. What still rings after the last bar is folded back onto the first one."""
    bars = len(TUNE)
    n = int(round(BAR * bars * RATE))
    harp, cuatro, shake = np.zeros(n + RATE * 3), np.zeros(n + RATE * 3), np.zeros(n + RATE * 3)
    for b in range(bars):
        t0 = b * BAR
        chord = ORDER[b]
        low = BASS[chord]
        # the left hand of the harp: against the beat in every other bar
        for q, k in (((0, 0), (4, 1)) if b % 2 == 0 else ((0, 0), (2, 1), (4, 2))):
            put(harp, t0 + q * Q + rng.normal(0, 0.003), pluck(low[k], 1.1, 1.25, 1.9), 0.62)
        for q, note in enumerate(TUNE[b]):
            if note:
                hard = 0.42 if q in (0, 3) else 0.32
                at = t0 + q * Q + rng.normal(0, 0.004)
                put(harp, at, pluck(note, 0.9, 1.05, 3.4), hard * rng.uniform(0.9, 1.05))
                if b % 4 in (0, 1) and q in (0, 3):    # a second string below, as a harpist does
                    put(harp, at + 0.006, pluck(note - (4 if chord == "G" else 5), 0.8, 1.15, 3.8), hard * 0.55)
        # the cuatro: open, open, choked
        for q in range(6):
            choke = q % 3 == 2
            notes = CHORD[chord] if q % 2 == 0 else CHORD[chord][::-1]
            for s, note in enumerate(notes):
                at = t0 + q * Q + s * 0.0065 + rng.normal(0, 0.002)
                if choke:
                    put(cuatro, at, pluck(note, 0.09, 0.8, 34), 0.24)
                else:
                    put(cuatro, at, pluck(note, 0.34, 0.95, 9, where=0.27), (0.23 if q in (0, 3) else 0.15))
            if choke:
                m = T(0.05)
                put(cuatro, t0 + q * Q, band(noise(len(m)), 900, 5200) * np.exp(-m * 95), 0.55)
        # the maracas: twelve a bar, the wrist snaps on one and four
        for s in range(12):
            m = T(0.075)
            snap = {0: 1.0, 6: 0.9, 4: 0.55, 10: 0.55}.get(s, 0.24)
            grain = band(noise(len(m)), 3800, 11000) * (np.exp(-m * 60) if snap > 0.5 else np.exp(-((m - 0.02) / 0.016) ** 2))
            put(shake, t0 + s * Q / 2 + rng.normal(0, 0.0025), grain, 0.20 * snap)
    body = shape(cuatro, lambda f: 0.5 + 1.3 * np.exp(-((f - 330) / 160) ** 2) + 0.8 * np.exp(-((f - 1100) / 600) ** 2))
    chest = shape(harp, lambda f: 0.7 + 0.8 * np.exp(-((f - 190) / 110) ** 2) + 0.4 * np.exp(-((f - 900) / 500) ** 2))
    mix = 0.95 * chest + 0.8 * body + 0.9 * shake
    mix = room(mix, 0.9, 0.16, dark=4200, early=((0.043, 0.5), (0.071, 0.35)))
    ring = mix[:n].copy()
    for k in range(n, len(mix), n):
        piece = mix[k:k + n]
        ring[:len(piece)] += piece
    f = np.maximum(np.fft.rfftfreq(n, 1 / RATE), 1)     # filtered in a circle too
    ring = np.fft.irfft(np.fft.rfft(ring) / np.sqrt(1 + (85 / f) ** 6) / np.sqrt(1 + (f / 8500) ** 6), n)
    LEVEL.append(np.max(np.abs(ring)))
    return np.tanh(ring / LEVEL[0] * 1.9)


def ending():
    """Nobody stops at once: one after another they notice that they are playing alone."""
    n = int(5.2 * RATE)
    harp, cuatro, shake = np.zeros(n), np.zeros(n), np.zeros(n)
    # the first bar is the loop's own bar 14, in time. After that every quaver takes longer than the one before
    when, step = [q * Q for q in range(6)], Q
    while len(when) < 18:
        when.append(when[-1] + step)
        step *= 1.0 if len(when) < 9 else 1.115
    for q in range(6):
        for note, late in ((TUNE[13][q], 0), (TUNE[13][q] - 5 if q in (0, 3) else None, 0.006)):
            if note:
                put(harp, when[q] + late + rng.normal(0, 0.004), pluck(note, 0.9, 1.05, 3.4), 0.38 if not late else 0.22)
    for q, note, hard in ((0, 57, 0.62), (0, 81, 0.36), (1, 85, 0.3), (2, 88, 0.26), (3, 85, 0.2), (4, 81, 0.13)):    # its hands come down
        put(harp, when[6 + q], pluck(note, 1.3, 1.1, 2.6), hard)
    for q, k in ((0, 0), (4, 1)):
        put(harp, when[q], pluck(G[k], 1.1, 1.25, 1.9), 0.62)
    for s in range(8):                                                          # the maracas miss their next bar
        m = T(0.075)
        snap = {0: 1.0, 6: 0.7, 4: 0.55}.get(s, 0.24) * (1 if s < 6 else 0.6)
        put(shake, s * Q / 2, band(noise(len(m)), 3800, 11000) * (np.exp(-m * 60) if snap > 0.5 else np.exp(-((m - 0.02) / 0.016) ** 2)), 0.20 * snap)
    for q in range(13):
        chord = CHORD["G"] if q < 6 else CHORD["A"]
        last, choke = q == 12, q % 3 == 2 and q < 9
        soft = 1 if q < 6 else 1 - 0.055 * (q - 5)
        for i, note in enumerate(chord if q % 2 == 0 or last else chord[::-1]):
            gap = 0.0065 if q < 9 else 0.0065 + 0.0035 * (q - 8)                # the thumb goes slower too
            put(cuatro, when[q] + i * gap, pluck(note, 0.09, 0.8, 34) if choke else pluck(note, 1.9 if last else 0.4, 0.95, 3.2 if last else 8, where=0.27), (0.24 if choke else 0.21 if last else 0.18) * soft)
        if choke:
            m = T(0.05)
            put(cuatro, when[q], band(noise(len(m)), 900, 5200) * np.exp(-m * 95), 0.55 * soft)
    print("   the last strum is", f"{when[12]:.2f} s after the first")
    body = shape(cuatro, lambda f: 0.5 + 1.3 * np.exp(-((f - 330) / 160) ** 2) + 0.8 * np.exp(-((f - 1100) / 600) ** 2))
    chest = shape(harp, lambda f: 0.7 + 0.8 * np.exp(-((f - 190) / 110) ** 2) + 0.4 * np.exp(-((f - 900) / 500) ** 2))
    mix = room(0.95 * chest + 0.8 * body + 0.9 * shake, 0.9, 0.16, dark=4200, early=((0.043, 0.5), (0.071, 0.35)))
    f = np.maximum(np.fft.rfftfreq(len(mix), 1 / RATE), 1)
    return np.tanh(np.fft.irfft(np.fft.rfft(mix) / np.sqrt(1 + (85 / f) ** 6) / np.sqrt(1 + (f / 8500) ** 6), len(mix)) / LEVEL[0] * 1.9)


LEVEL = []
band_ = play()
gain = 0.8 / np.max(np.abs(band_))
save("joropo", band_, 0.8, 0)
keep, rng = rng, np.random.default_rng(14)     # so that the sounds below stay what they were
end_ = ending()[:int(4.9 * RATE)]
save("joropo-end", end_, gain * np.max(np.abs(end_)), 0.6)
rng = keep
step = np.abs(np.diff(np.concatenate([band_[-2000:], band_[:2000]])))
print("   seam: the jump at the loop is", f"{step[1999] / (np.mean(step) + 1e-9):.1f}", "times an ordinary step")

# ------------------------------------------------------------------ small ones
t = T(4.5)
parts = ((0.5, 0.5, 0.9), (1.0, 1.0, 1.3), (1.19, 0.85, 1.7), (1.5, 0.5, 2.2), (2.03, 0.6, 2.4), (2.74, 0.35, 3.6), (3.76, 0.22, 5), (5.1, 0.12, 8))
bell = sum(g * np.exp(-t * d) * np.sin(2 * np.pi * 415 * r * t + r) * (1 + 0.12 * np.sin(2 * np.pi * (1.3 + r) * t)) for r, g, d in parts)
bell = bell + 0.3 * band(noise(len(t)), 800, 5000) * np.exp(-t * 70)
save("bell", room(bell * smooth(0, 0.001, t), 2.6, 0.3, dark=2200), 0.8, 0.5)

t = T(1.5)
air = band(noise(len(t)), 300, 2600)
voice = shape(air, lambda f: 0.25 + np.exp(-((f - 620) / 200) ** 2) + 0.7 * np.exp(-((f - 1250) / 260) ** 2))
save("breath-out", voice * smooth(0, 0.10, t) * np.exp(-np.maximum(t - 0.12, 0) * 3.1) * (1 + 0.12 * np.sin(2 * np.pi * 7 * t)), 0.55, 0.2)

t = T(0.9)
chair = np.zeros(len(t))
for at, g in ((0.0, 1.0), (0.085, 0.5), (0.21, 0.72), (0.262, 0.3), (0.40, 0.2)):
    m = T(0.3)
    hit = sum(a * np.exp(-m * d) * np.sin(2 * np.pi * f * m) for f, a, d in ((168, 1, 26), (402, 0.6, 38), (735, 0.35, 55), (1310, 0.2, 80)))
    put(chair, at, hit + 0.4 * band(noise(len(m)), 500, 4000) * np.exp(-m * 130), g)
save("chair", room(chair, 0.5, 0.2, dark=3000), 0.75, 0.1)

# the wet season: rain on mud, water and leaves, and the frogs that like it. Loops
n = int(12 * RATE)
f = np.maximum(np.fft.rfftfreq(n, 1 / RATE), 1)


def circle(curve):
    """Noise that has no beginning and no end."""
    x = np.fft.irfft(np.fft.rfft(noise(n)) * curve, n)
    return x / np.std(x)


night = 0.10 * circle(1 / np.sqrt(1 + (500 / f) ** 4) / np.sqrt(1 + (f / 5200) ** 4) / f ** 0.35)
night += 0.05 * circle(1 / np.sqrt(1 + (90 / f) ** 4) / np.sqrt(1 + (f / 420) ** 4))
for _i in range(1500):                                   # single drops, near
    m = T(0.03)
    drop = np.sin(2 * np.pi * rng.uniform(900, 3800) * (m + 6 * m * m)) * np.exp(-m * rng.uniform(160, 420))
    np.add.at(night, (rng.integers(n) + np.arange(len(m))) % n, drop * rng.uniform(0.01, 0.12) ** 1.3)
for frog in range(7):
    tone, every, gain = rng.uniform(1500, 2900), rng.uniform(0.55, 1.5), rng.uniform(0.012, 0.035)
    calls = max(1, round(12 / every))
    for c in range(calls):
        if rng.random() < 0.8:
            m = T(0.16)
            call = np.sin(2 * np.pi * tone * (m + 0.35 * m * m)) * np.hanning(len(m)) * (0.55 + 0.45 * np.sign(np.sin(2 * np.pi * 34 * m)))
            np.add.at(night, (int((c + rng.uniform(-0.05, 0.05)) * n / calls) + np.arange(len(m))) % n, call * gain)
save("night-rain", night, 0.6, 0)
