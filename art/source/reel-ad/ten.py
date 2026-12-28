"""Ten short reels. python3 ten.py REC OUT NAME|all [check]   Uses the drawing of reel_ad.py. Recordings and times: see REELS."""
import sys, os, subprocess, wave, numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
REC, OUT, WHICH = sys.argv[1:4]; CHECK = "check" in sys.argv; ART = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "ui")
W, H, FPS, SR = 1080, 1920, 30, 44100; rng = np.random.default_rng(4); PALE, RED = (232, 226, 214), (244, 46, 40); B = None
# seg = (recording, from, to, brightness, kind)   kinds, joined by spaces: lunge, push (slowly nearer), hit (a knock), quiet (its own sound off), stutter, x2 (half speed)
# say = (segment, seconds into it, seconds shown (0 = to its end), height, size, lines)      sound = (name, segment, seconds into it, loudness)
P = lambda *t: [(x, PALE) for x in t]; TOP, LOW = 300, 1330
REELS = {
 "silbon-1-count": ([("es_lamp", 1.0, 3.3, 1.25, "quiet stutter"), (B, 0, .3), ("es_lamp", 6.6, 7.9, 1.3, "quiet stutter"), (B, 0, .28), ("es_lamp", 9.9, 11.1, 1.2, "quiet stutter"), (B, 0, .28), ("es_lamp", 13.1, 14.2, 1.15, "quiet stutter"),
     (B, 0, .28), ("es_lamp", 16.2, 17.3, 1.15, "quiet stutter"), (B, 0, .9), ("es_lamp", 19.4, 20.5, 1.35, "quiet push"), ("run2", 10.33, 11.0, 1.15, "quiet hit")],
    [(0, 0, 0, LOW, 84, P("El Silbón", "counts bones.")), (2, .1, 0, LOW, 110, P("One.")), (4, .1, 0, LOW, 110, P("Two.")), (6, .1, 0, LOW, 110, P("Three.")), (8, .1, 0, LOW, 110, P("Four.")), (10, .15, 0, LOW, 110, [("Yours.", RED)])],
    [("bone", 2, .05, 1), ("bone", 4, .05, 1), ("bone", 6, .05, 1.1), ("bone", 8, .05, 1.2), ("bone", 10, .1, 1.4), ("silbon", 11, -.1, 2.6), ("boom", 11, 0, 1.6), ("double", 11, -.25, .9), ("wind", 0, 0, 1)]),
 "silbon-2-whistle": ([("es_turn", .55, 3.7, 1.25, ""), ("es_turn", 3.7, 6.4, 1.25, ""), ("es_turn", 6.5, 8.4, 1.3, ""), ("es_turn", 8.9, 10.5, 1.25, ""), ("es_turn", 10.5, 14.55, 1.25, "push"), ("es_turn", 14.55, 15.9, 1.25, "hit"), ("run2", 10.33, 11.0, 1.15, "quiet hit")],
    [(0, .1, 0, LOW, 80, P("If his whistle", "sounds close,")), (1, .1, 0, LOW, 80, P("he is far away.")), (4, 0, 2.6, LOW, 80, P("If it sounds", "far away...")), (4, 2.9, 0, LOW, 80, [("don't turn around.", RED)])],
    [("silbon", 6, -.1, 2.6), ("boom", 6, 0, 1.6), ("double", 6, -.25, .9), ("boom", 5, .25, 1.2)]),
 "silbon-3-your-turn": ([("hunt2", 1.35, 3.0, 1.25, ""), ("hunt2", 4.6, 7.6, 1.45, "hit"), ("hunt2", 9.6, 11.6, 1.45, "hit"), ("hunt2", 12.3, 14.6, 1.45, "hit"), ("hunt2", 21.3, 25.4, 1.2, "hit")],
    [(0, 0, 0, TOP, 80, P("Tonight", "you are the monster.")), (1, .2, 0, TOP, 80, P("Your friends", "are here somewhere.")), (2, .1, 0, TOP, 80, P("They can run.")), (3, .1, 0, TOP, 80, P("They can hide.")), (4, 1.2, 0, TOP, 80, [("There is always room", RED), ("in the sack.", RED)])],
    [("soft", 1, .2, .8), ("silbon", 4, 3.5, 1.2)]),
 "skinwalker-1-which-one": ([("sw_line", .1, 4.65, 1.25, "quiet x1.35"), (B, 0, 1.5), ("sw_burst", 7.15, 8.9, 1.3, "quiet push"), ("sw_burst", 9.6, 9.95, 1.35, "quiet lunge")],
    [(0, 0, 3.0, TOP, 80, P("One of these people", "is not a person.")), (0, 3.3, 0, TOP, 90, [("Which one?", RED)]), (1, .1, 0, 880, 80, P("You looked", "right at it.")), (2, .25, 0, LOW+90, 80, P("The third one."))],
    [("wind", 0, 0, 1), ("idle", 0, 3.0, 1), ("tell", 2, 0, 1.2), ("double", 3, -.15, 1.5)]),
 "skinwalker-2-grandma": ([("sw_burst", .1, 1.9, 1.15, "quiet"), ("sw_burst", 1.9, 3.22, 1.1, "quiet"), ("sw_burst", 3.22, 3.92, 1.35, "hit x1.5"), (B, 0, .8), ("sw_burst", 7.2, 9.0, 1.3, "quiet push"), ("sw_burst", 10.0, 10.35, 1.35, "quiet lunge")],
    [(0, 0, 0, TOP, 84, P("Grandma came home", "tonight.")), (1, 0, 0, TOP, 84, [("We buried her", RED), ("on Sunday.", RED)])],
    [("wind", 0, 0, 1), ("tell", 1, .5, 1.2), ("unfold", 2, 0, 1.4), ("idle", 4, 0, 1.2), ("double", 5, -.15, 1.5)]),
 "skinwalker-3-empty-skin": ([("sw_skin", .3, 3.3, 2.0, "quiet"), ("sw_skin", 3.3, 6.6, 2.0, "quiet"), ("sw_skin", 6.95, 8.7, .62, "quiet"), ("sw_skin", 9.5, 11.7, .6, "quiet stutter"), (B, 0, 1.0), ("sw_burst", 7.2, 8.3, 1.3, "quiet"), ("sw_burst", 10.0, 10.35, 1.35, "quiet lunge")],
    [(0, 0, 0, TOP, 80, P("We found this", "behind the house.")), (1, .3, 0, TOP, 80, P("It is empty.")), (3, .1, 0, LOW+60, 80, [("So who came back", RED), ("with us?", RED)])],
    [("wind", 0, 0, 1), ("tell", 1, .3, 1), ("tell", 1, 1.8, 1.2), ("idle", 3, 0, 1), ("tell", 5, .1, 1.3), ("double", 6, -.15, 1.5)]),
 "skinwalker-4-wears-you": ([("sw_run", 1.4, 2.1, 1.15, ""), ("sw_run", 5.3, 7.0, 1.15, "hit"), ("sw_run", 8.9, 11.6, 1.35, "hit"), ("sw_run", 11.8, 13.3, 1.0, "hit"), ("sw_run", 15.1, 17.1, 1.0, "hit"), (B, 0, .7), ("sw_lamp", 11.6, 12.3, 1.8, "quiet lunge")],
    [(0, 0, 0, TOP, 84, P("First it", "catches you.")), (1, .1, 0, TOP, 84, P("First it", "catches you.")), (2, .5, 0, TOP, 84, P("Then it learns", "your face.")), (3, .1, 0, LOW, 84, [("Then it is you.", RED)]), (4, .1, 0, TOP, 84, P("Your friends", "won't notice."))],
    [("tell", 3, 0, 1.2), ("double", 6, -.1, 1.5)]),
 "skinwalker-5-all-fours": ([("sw_lamp", .7, 2.3, 1.9, "quiet stutter"), (B, 0, .3), ("sw_lamp", 6.4, 7.6, 1.9, "quiet stutter"), (B, 0, .3), ("sw_lamp", 9.3, 10.3, 1.7, "quiet stutter"), (B, 0, .3), ("sw_lamp", 12.2, 13.2, 1.8, "quiet stutter"), (B, 0, .9),
     ("sw_lamp", 18.75, 19.6, 2.2, "quiet"), ("sw_lamp", 19.6, 21.12, 2.1, "quiet")],
    [(0, 0, 0, LOW, 84, P("It learned to stand")), (2, .05, 0, LOW, 84, P("like we do.")), (4, .05, 0, LOW, 84, P("It learned to look")), (6, .05, 0, LOW, 84, P("like we do.")), (8, .05, 0, LOW, 84, P("It never learned to run")), (9, .1, .75, LOW, 84, [("like we do.", RED)])],
    [("wind", 0, 0, 1.2), ("idle", 4, 0, .9), ("tell", 6, .2, 1.2), ("tell", 8, .5, 1.3), ("double", 9, .15, 1.5)]),
 "wendigo-voices": ([("dark1", 2.4, 5.9, 1.05, "quiet"), ("dark1", 8.0, 9.9, 1.0, "quiet"), ("dark1", 12.2, 13.9, 1.0, "quiet"), ("dark1", 16.0, 17.6, 1.0, "quiet"), (B, 0, 1.1), ("dark1", 18.75, 19.35, 1.25, "quiet lunge")],
    [(0, 0, 1.7, LOW, 80, P("You hear your friend", "in the storm.")), (0, 1.9, 0, LOW, 80, P("They are calling", "for you.")), (1, .1, 0, LOW, 80, P("Your friends", "are inside.")), (3, .1, 0, LOW, 80, [("All of them.", RED)])],
    [("wind", 0, 0, 1.4), ("clara", 0, .7, .9), ("frank", 1, .3, 1.0), ("clara", 2, .4, 1.25), ("edith", 4, .3, 1.3), ("wendigo", 5, 0, 1.4)]),
 "all-three": ([("roll", 2.4, 4.6, 1.05, ""), (B, 0, .15), ("dark", 18.75, 20.55, 1.45, "quiet push"), (B, 0, .15), ("es_lamp", 16.2, 18.0, 1.2, "quiet push"), (B, 0, .15), ("sw_lamp", 11.7, 13.5, 1.8, "quiet push"), (B, 0, .7),
     ("dark", 23.5, 23.85, 1.45, "quiet lunge"), ("run2", 10.36, 10.75, 1.15, "quiet hit"), ("sw_lamp", 20.75, 21.12, 2.1, "quiet hit")],
    [(0, 0, 0, LOW+60, 84, P("One of these", "is your friend.")), (2, .1, 0, LOW+60, 104, P("The Wendigo.")), (4, .1, 0, LOW+60, 104, P("El Silbón.")), (6, .1, 0, LOW+60, 104, P("The Skinwalker."))],
    [("n_wendigo", 2, .05, 1.1), ("n_silbon", 4, .0, 1.1), ("n_double", 6, .0, 1.1), ("wendigo", 8, 0, 1.4), ("boom", 9, 0, 1), ("double", 10, -.3, 1.4)]),
}
CLIPS = {"wendigo": ("a1", .85, 3.7), "double": ("a1", 8.65, 11.6), "unfold": ("a1", 15.15, 16.5), "idle": ("a1", 23.6, 25.2), "silbon": ("a2", 14.5, 15.9), "loud": ("a2", .8, 5.2), "soft": ("a2", 7.2, 11.4),
         "bone": ("a2", 20.55, 21.6), "clara": ("a3", .85, 1.9), "frank": ("a3", 3.9, 5.05), "edith": ("a3", 7.2, 8.1), "n_wendigo": ("a3", 10.3, 12.5), "n_silbon": ("a3", 13.45, 15.8), "n_double": ("a3", 16.55, 19.0)}
QUIET = {"a1": (18.6, 19.2), "a2": (12.0, 13.6), "a3": (8.6, 10.0)}
# ---- drawing
def lay(base, a, x=0, y=0, k=1.):
    h, w = a.shape[:2]; y0, y1 = max(y, 0), min(y+h, H)
    if y1 <= y0 or k <= 0: return
    s = a[y0-y:y1-y]; s = cv2.convertScaleAbs(s, alpha=float(k)) if k < 1 else s; m = cv2.merge([s[..., 3]]*3); r = base[y0:y1]; r[:] = cv2.add(s[..., :3], cv2.multiply(r, 255-m, scale=1/255))
def shaded(a, soft=15, much=3.2):
    m = a[..., 3:]/255.; o = np.zeros_like(a); o[..., :3] = (a[..., :3]*m).astype(np.uint8); o[..., 3] = np.maximum(np.clip(cv2.GaussianBlur(a[..., 3], (0, 0), soft).astype(float)*much*.9, 0, 225).astype(np.uint8), a[..., 3]); return o
def words(lines, size):
    f = ImageFont.truetype(f"{REC}/elite.ttf", size)
    while max(f.getlength(t) for t, _ in lines) > W-110: size -= 2; f = ImageFont.truetype(f"{REC}/elite.ttf", size)
    hs = int(size*1.32); im = Image.new("RGBA", (W, hs*len(lines)+80)); d = ImageDraw.Draw(im)
    for i, (t, c) in enumerate(lines): d.text(((W-f.getlength(t))/2, 40+i*hs), t, font=f, fill=c+(255,), stroke_width=1, stroke_fill=c+(255,))
    return shaded(np.array(im))
L = Image.open(f"{ART}/logo.png").convert("RGBA").resize((980, 306), Image.LANCZOS); a = Image.new("RGBA", (W, 460)); a.paste(L, (50, 77)); LOGO = shaded(np.array(a), 24, 1.6); UNDER = words([("Horror with your friends. On Roblox.", PALE)], 50)
def push(a, z, dx=0, dy=0, cy=H/2): return cv2.warpAffine(a, np.float32([[z, 0, W/2*(1-z)+dx], [0, z, cy*(1-z)+dy]]), (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
GRAIN = [np.clip(rng.normal(9, 5, (H//2, W//2)), 0, 30).astype(np.uint8) for _ in range(6)]; GRAIN = [cv2.merge([cv2.resize(g, (W, H), interpolation=cv2.INTER_NEAREST)]*3) for g in GRAIN]
LUT = {}
def bright(a, k):
    if k not in LUT: v = np.linspace(0, 1, 256)**(1/k); v = v-.03*np.sin(2*np.pi*v); LUT[k] = (np.clip(v, 0, 1)*255).astype(np.uint8)
    return cv2.LUT(a, LUT[k])
class Clip:
    def __init__(s, name, a, b, slow=1., skip=0.):
        s.last = np.zeros((H, W, 3), np.uint8); s.p = subprocess.Popen(["ffmpeg", "-v", "error", "-ss", f"{a+skip/slow:.4f}", "-i", f"{REC}/{name}.mp4", "-t", f"{b-a+.2:.4f}", "-vf", f"transpose=1,setpts={slow}*PTS,fps={FPS},scale={W}:-2,crop={W}:{H}", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    def stop(s): s.p.kill(); s.p.stdout.close(); s.p.wait()
    def next(s):
        b = s.p.stdout.read(W*H*3)
        if len(b) == W*H*3: s.last = np.frombuffer(b, np.uint8).reshape(H, W, 3)
        return s.last.copy()
def slow(c): return next((float(k[1:]) for k in c[4].split() if k[0] == "x"), 1.) if c[0] else 1.
# ---- sound
def load(name, a, s):
    r = subprocess.run(["ffmpeg", "-v", "error", "-ss", f"{a:.4f}", "-i", f"{REC}/{name}.mp4", "-t", f"{s:.4f}", "-vn", "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True).stdout; return np.frombuffer(r, np.float32).reshape(-1, 2).astype(float).copy()
def edge(x, i=.01, o=.12): x = x.copy(); f = int(i*SR); x[:f] *= np.linspace(0, 1, f)[:, None]; f = int(min(o*SR, len(x)/2)); x[-f:] *= np.linspace(1, 0, f)[:, None]; return x
def clean(name):                                                             # crickets lie under the recording: take away what the pause holds
    f, a, b = CLIPS[name]; x = load(f, a, b-a); q = load(f, QUIET[f][0], QUIET[f][1]-QUIET[f][0]); n, hop = 2048, 512; w = np.hanning(n); out = np.zeros_like(x)
    for c in (0, 1):
        F = lambda y: np.array([np.fft.rfft(np.pad(y, (0, n))[i:i+n]*w) for i in range(0, len(y), hop)]); Q = np.abs(F(q[:, c])).mean(0); S = F(x[:, c]); m = np.abs(S); g = np.clip(1-2.2*Q/np.maximum(m, 1e-9), .02, 1); y = np.zeros(len(x)+n)
        for j, s in enumerate(S*g): y[j*hop:j*hop+n] += np.fft.irfft(s)*w
        out[:, c] = y[:len(x)]/1.5
    return edge(out, .008, .15)*(.55/np.abs(out).max())
def low(x, hz): return np.fft.irfft(np.fft.rfft(x)/(1+(np.fft.rfftfreq(len(x), 1/SR)/hz)**4), len(x))
T = lambda s: np.arange(int(s*SR))/SR
def boom(s=1.4, f0=110, f1=32): t = T(s); f = f1+(f0-f1)*np.exp(-t*9); return np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t*3.2)+low(rng.normal(size=len(t)), 900)*np.exp(-t*22)*.8
def tell(): t = T(.5); x = np.zeros(len(t)); [x.__setitem__(slice(int(p*SR), int(p*SR)+2000), rng.normal(size=2000)*np.exp(-np.arange(2000)/220)*g) for p, g in ((0, .8), (.07, .5), (.13, 1), (.31, .7))]; return x*.5
def click(): t = T(.04); return rng.normal(size=len(t))*np.exp(-t*190)*.6
def make(name):
    segs, says, sounds = REELS[name]; segs = [(c+(1., "") if c[0] is B else c) for c in segs]; at, S = 0., []
    for c in segs: S.append(at); at += (c[2]-c[1])*slow(c)
    CUT = at; END = at+.35+2.1; SAYS = [(S[n]+d, S[n]+d+s if s else (S[n+1] if n+1 < len(S) else CUT), y, words(l, z)) for n, d, s, y, z, l in says]
    HITS = [S[i] for i, c in enumerate(segs) if "hit" in c[4]]; where = lambda t: max(i for i in range(len(segs)) if S[i] <= t+1e-6)
    def frame(t, i, clip, n):
        f = np.zeros((H, W, 3), np.uint8)
        if t >= CUT:
            d = t-CUT-.35
            if d > 0: lay(f, LOGO, 0, 700, min(1, d/.35)*(.4 if int(d*30) in (14, 15, 19) else 1)); lay(f, UNDER, 0, 1090, np.clip((d-.5)/.4, 0, 1))
            return f
        name_, a, b, k, kind = segs[n]; d = t-S[n]; dur = (b-a)*slow(segs[n]); left = dur-d
        if name_:
            f = bright(clip.next(), k)
            if "lunge" in kind: q = d/dur; f = push(f, 1.2+2.4*q**1.6, rng.uniform(-30, 30), rng.uniform(-30, 30), cy=H*.36); f = cv2.convertScaleAbs(f, alpha=1.15)
            if "push" in kind: f = push(f, 1+.13*d/dur, cy=H*.4)
            if name_ in ("dark", "dark1") and "lunge" not in kind and "push" not in kind: f = push(f, 1.11, 58)
            if "stutter" in kind and (int(d*30) == 1 and n or .10 < left < .17): f = cv2.convertScaleAbs(f, alpha=.08)
        for h in HITS:
            q = t-h
            if 0 <= q < .25: z = (1-q/.25)**2; f = push(f, 1+.06*z, rng.uniform(-18, 18)*z, rng.uniform(-18, 18)*z)
        for a0, b0, y, im in SAYS:
            if a0 <= t < b0: lay(f, im, 0, y, 1. if t < .05 else np.clip((t-a0)/.12, 0, 1))
        return cv2.add(cv2.subtract(f, (9, 9, 9, 0)), GRAIN[i % 6]) if name_ else f
    if CHECK:
        row = []
        for n, c in enumerate(segs):
            if c[0] is B and not any(s[0] == n for s in says): continue
            d = (c[2]-c[1])*slow(c)*.6; cl = None
            if c[0]: cl = Clip(*c[:3], slow=slow(c), skip=d)
            row.append(cv2.resize(cv2.cvtColor(frame(S[n]+d, 0, cl, n), cv2.COLOR_RGB2BGR), (180, 320), interpolation=cv2.INTER_AREA)); cl and cl.stop()
        row += [row[0]*0]*(11-len(row)); r = np.hstack(row[:11]); cv2.putText(r, f"{name} {END:.1f}s", (6, 16), 0, .5, (0, 255, 255), 1); return r
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-vf", "scale=out_color_matrix=bt709:out_range=tv", "-c:v", "libx264", "-preset", "veryfast", "-crf", "21", "-maxrate", "10M", "-bufsize", "16M", "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", f"{OUT}/{name}.tmp.mp4"], stdin=subprocess.PIPE)
    on, clip = -1, None
    for i in range(round(END*FPS)):
        t = i/FPS+1e-4; n = where(t) if t < CUT else -2
        if n != on: clip and clip.stop(); on = n; clip = Clip(*segs[n][:3], slow=slow(segs[n])) if n >= 0 and segs[n][0] else None
        p.stdin.write(frame(t, i, clip, n).tobytes())
    p.stdin.close(); assert p.wait() == 0
    N = int(END*SR); mix = np.zeros((N, 2))
    def put(x, t, g=1.):
        x = np.asarray(x); x = x[:, None].repeat(2, 1) if x.ndim == 1 else x; i = int(t*SR)
        if i < 0: x = x[-i:]; i = 0
        e = min(N, i+len(x)); mix[i:e] += x[:e-i]*g
    for c, s in zip(segs, S):
        if c[0] and "quiet" not in c[4] and slow(c) == 1: x = edge(load(c[0], c[1], c[2]-c[1]+.1), .02, .1); put(x, s, np.clip(.10/(np.sqrt((x**2).mean())+1e-6), .3, 3))
    jump = [i for i, c in enumerate(segs) if "lunge" in c[4]]; still = [(S[i], S[i]+(c[2]-c[1])) for i, c in enumerate(segs) if c[0] is B and c[2]-c[1] >= .7]
    for nm, n, d, g in sounds:
        t = S[n]+d
        if nm == "wind":                                                     # the storm of the dark wood, made dull, and a hum that grows
            to = still[-1][0] if still else CUT; x = load("dark", 1.0, min(to-t, 22)); x = np.stack([low(x[:, k], 1300) for k in (0, 1)], 1); q = T(to-t); x = x[:len(q)]; put(edge(x, .1, .06), t, g*.05/(np.sqrt((x**2).mean())+1e-6))
            h = (np.sin(2*np.pi*41.2*q)+.7*np.sin(2*np.pi*43.7*q)+.3*np.sin(2*np.pi*61.7*q))*.085*np.linspace(.35, 1.3, len(q)); f = int(.05*SR); h[-f:] *= np.linspace(1, 0, f); put(h, t)
        elif nm == "boom": put(boom(), t, .5*g)
        elif nm == "tell": put(tell(), t, .6*g)
        else: x = clean(nm); room = CUT-t; put(edge(x[:int(max(room, .3)*SR)], .008, .05) if nm in ("double", "wendigo", "silbon") else x, t, g)
    for i in jump: put(boom(1., 140, 30), S[i], .7)
    for h in HITS: put(boom(), h, .32)
    for i, c in enumerate(segs):
        if "stutter" in c[4]:
            if i: put(click(), S[i], .5); put(boom(.9, 62, 36), S[i], .25)
            put(click(), S[i]+(c[2]-c[1])*slow(c), .5)
    e = int((CUT+.02)*SR); mix[e:] = 0; put(boom(2., 70, 27), CUT+.4, .22); mix = np.tanh(mix*1.1); f = int(.4*SR); mix[-f:] *= np.linspace(1, 0, f)[:, None]
    (np.clip(mix, -1, 1)*30000).astype("<i2").tofile(f"{OUT}/{name}.raw")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{OUT}/{name}.tmp.mp4", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", f"{OUT}/{name}.raw", "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-af", "volume=2dB,alimiter=limit=0.75:level=false", "-ar", "48000", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", f"{OUT}/{name}.mp4"], check=True)
    os.remove(f"{OUT}/{name}.raw"); os.remove(f"{OUT}/{name}.tmp.mp4"); print(name, "%.1f s" % END, flush=True)
if __name__ == "__main__":
    names = list(REELS) if WHICH == "all" else WHICH.split(",")
    if CHECK: r = [make(n) for n in names]; cv2.imwrite(f"{OUT}/check.jpg", np.vstack(r), [1, 85])
    else: [make(n) for n in names]
