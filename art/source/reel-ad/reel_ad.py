"""The Instagram reel. python3 reel_ad.py REC OUT [check]   REC = folder with the upright recordings (dark, roll, hunt1, run1, hunt2, run2 .mp4,
still lying on their side, and elite.ttf: Special Elite from npm @fontsource/special-elite), OUT = where reel.mp4 goes. check = only a few stills. Times and words are in the tables below."""
import sys, subprocess, numpy as np, cv2, os
from PIL import Image, ImageDraw, ImageFont
REC, OUT = sys.argv[1], sys.argv[2]; CHECK = "check" in sys.argv; ART = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "ui")
W, H, FPS, SR = 1080, 1920, 30, 44100; rng = np.random.default_rng(4)
RED, PALE = (244, 46, 40), (232, 226, 214)
BLACK = None
# ---- the cut: recording, from, to, brightness, kind.  lunge = the picture flies at you, slow = this many times slower
CUT = [("dark", 2.9, 5.0, 1.25, ""), (BLACK, 0, .28, 0, ""), ("dark", 8.3, 9.5, 1.3, "on"), (BLACK, 0, .30, 0, ""), ("dark", 12.0, 12.85, 1.3, "on"), (BLACK, 0, .32, 0, ""),
       ("dark", 15.6, 16.35, 1.3, "on"), (BLACK, 0, .85, 0, ""), ("dark", 22.9, 23.42, 1.45, "lunge"), (BLACK, 0, .2, 0, ""),
       ("roll", 5.0, 8.7, 1.05, ""), ("hunt1", 22.0, 25.8, 1.2, "hit"), ("run1", 3.9, 5.5, 1.2, "hit"), ("run1", 8.95, 10.35, 1.25, "hit"), ("hunt2", 1.45, 2.75, 1.2, "hit"),
       ("run2", 3.65, 4.5, 1.1, "hit"), ("run2", 6.3, 7.55, 1.0, "hit"), ("run2", 10.15, 12.8, 1.15, "hit"), ("run2", 14.6, 16.05, 1.1, ""),
       (BLACK, 0, .55, 0, ""), ("dark", 21.66, 22.32, 2.1, "slow"), ("dark", 23.5, 24.02, 1.45, "lunge"), (BLACK, 0, .3, 0, "")]
SLOW = 6.0
long = lambda c: (c[2]-c[1])*(SLOW if c[4] == "slow" else 1)
at, STARTS = 0., []
for c in CUT: STARTS.append(at); at += long(c)
END = at; N = round(END*FPS); LAST = len(CUT)-1
find = lambda n, a: STARTS[[i for i, c in enumerate(CUT) if c[0] == n and c[1] == a][0]]
ROLL, HUNT, RUN, SIL, MISS, NIGHT = find("roll", 5.0), find("hunt1", 22.0), find("run1", 3.9), find("hunt2", 1.45), find("run2", 10.15), find("dark", 21.66)
SLAM = ROLL+7.32-5.0; JUMPS = [STARTS[i] for i, c in enumerate(CUT) if c[4] == "lunge"]; ONS = [STARTS[i] for i, c in enumerate(CUT) if c[4] == "on"]; HITS = [SLAM]+[STARTS[i] for i, c in enumerate(CUT) if c[4] == "hit"]
# words over the pictures: from, to, height, size, lines, soft (fades in slowly)
SAY = [(-1, 2.1, 1250, 76, [("You came here", PALE), ("with your friends.", PALE)], 0),
       (ONS[0], ONS[0]+1.2, 1330, 76, [("One of them", PALE), ("is hunting you.", RED)], 0),
       (ROLL+.1, SLAM-.05, 1370, 76, [("One of you", PALE), ("becomes the monster.", RED)], 0),
       (HUNT+.15, RUN-.05, 285, 88, [("Hunt your friends.", PALE)], 0),
       (RUN+.1, SIL-.05, 1370, 88, [("Or run from them.", PALE)], 0),
       (SIL+.05, MISS-.3, 1400, 88, [("3 to 8 players.", PALE)], 0),
       (NIGHT+1.5, JUMPS[1], 1440, 60, [("Multiplayer horror.", RED), ("Play it with your friends.", PALE), ("On Roblox.", PALE)], 1)]
def lay(base, a, x=0, y=0, k=1.):                                            # a is already multiplied by its own alpha
    h, w = a.shape[:2]; y0, y1, x0, x1 = max(y, 0), min(y+h, H), max(x, 0), min(x+w, W)
    if y1 <= y0 or x1 <= x0 or k <= 0: return
    s = a[y0-y:y1-y, x0-x:x1-x]; s = cv2.convertScaleAbs(s, alpha=float(k)) if k < 1 else s; m = cv2.merge([s[..., 3]]*3); r = base[y0:y1, x0:x1]
    r[:] = cv2.add(s[..., :3], cv2.multiply(r, 255-m, scale=1/255))
def shaded(a, soft=15, much=3.2):                                            # letters with a dark breath round them
    m = a[..., 3:]/255.; o = np.zeros_like(a); o[..., :3] = (a[..., :3]*m).astype(np.uint8); o[..., 3] = np.maximum(cv2.convertScaleAbs(cv2.GaussianBlur(a[..., 3], (0, 0), soft), alpha=much*.9).clip(0, 225), a[..., 3]); return o
def words(lines, size):
    f = ImageFont.truetype(f"{REC}/elite.ttf", size); hs = int(size*1.32); im = Image.new("RGBA", (W, hs*len(lines)+80)); d = ImageDraw.Draw(im)
    for i, (t, c) in enumerate(lines): d.text(((W-f.getlength(t))/2, 40+i*hs), t, font=f, fill=c+(255,), stroke_width=1, stroke_fill=c+(255,))
    return shaded(np.array(im))
SAYS = [words(q[4], q[3]) for q in SAY]
L = Image.open(f"{ART}/logo.png").convert("RGBA").resize((980, 306), Image.LANCZOS); a = Image.new("RGBA", (W, 460)); a.paste(L, (50, 77)); LOGO = shaded(np.array(a), 24, 1.6)
def push(a, z, dx=0, dy=0, cy=H/2): return cv2.warpAffine(a, np.float32([[z, 0, W/2*(1-z)+dx], [0, z, cy*(1-z)+dy]]), (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
GRAIN = [np.clip(rng.normal(9, 5, (H//2, W//2)), 0, 30).astype(np.uint8) for _ in range(6)]; GRAIN = [cv2.merge([cv2.resize(g, (W, H), interpolation=cv2.INTER_NEAREST)]*3) for g in GRAIN]
ease = lambda x: 1-(1-np.clip(x, 0, 1))**3
class Clip:
    def __init__(s, name, a, b, skip=0.):
        s.p = subprocess.Popen(["ffmpeg", "-v", "error", "-ss", f"{a+skip:.4f}", "-i", f"{REC}/{name}.mp4", "-t", f"{b-a-skip+.3:.4f}", "-vf", f"transpose=1,fps={FPS},scale={W}:-2,crop={W}:{H}", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL); s.last = None
    def next(s):
        b = s.p.stdout.read(W*H*3)
        if len(b) == W*H*3: s.last = np.frombuffer(b, np.uint8).reshape(H, W, 3)
        return s.last.copy()
LUT = {}
def bright(a, k):
    if k not in LUT: v = np.linspace(0, 1, 256)**(1/k); v = v+.05*np.sin(2*np.pi*(v-.5))*.6; LUT[k] = (np.clip(v, 0, 1)*255).astype(np.uint8)
    return cv2.LUT(a, LUT[k])
def where(t): return max(i for i in range(len(CUT)) if STARTS[i] <= t+1e-6)
HOLD = {}
def frame(t, i, clip, n):
    name, a, b, k, kind = CUT[n]; d = t-STARTS[n]; left = long(CUT[n])-d
    if name is BLACK: f = np.zeros((H, W, 3), np.uint8)
    elif kind == "slow":                                                     # between two frames of the recording, softly
        if n not in HOLD: HOLD[n] = [bright(clip.next(), k) for _ in range(int((b-a)*FPS))]
        q = min(d/SLOW*FPS, len(HOLD[n])-1.001); j = int(q); f = cv2.addWeighted(HOLD[n][j], 1-(q-j), HOLD[n][j+1], q-j, 0); f = push(f, 1+.05*d/long(CUT[n]), cy=900)
        f = cv2.convertScaleAbs(f, alpha=float(np.clip(d/1.1, 0, 1)))
        if d > .5: lay(f, LOGO, 0, 170, np.clip((d-.5)/1.0, 0, 1)*(.45 if int(d*30) in (52, 53, 71, 72, 73) else 1))
    else:
        f = bright(clip.next(), k)
        if n == 0 or kind == "on": f = push(f, 1.11, 58)                     # your own lamp hangs in the right edge
        if kind == "lunge": q = d/(b-a); z = 1.25+2.9*q**1.7; f = push(f, z, rng.uniform(-30, 30), rng.uniform(-30, 30)+(H*.46-H*.51)*min(q*2, 1), cy=H*.51); f = cv2.convertScaleAbs(f, alpha=1.15)
        if kind == "on" and d < .10 and int(d*30) == 1: f = cv2.convertScaleAbs(f, alpha=.08)      # the lamp stutters
        if (n == 0 or kind == "on") and .10 < left < .17: f = cv2.convertScaleAbs(f, alpha=.08)
    for h in HITS:
        q = t-h
        if 0 <= q < .25: z = (1-q/.25)**2; f = push(f, 1+.06*z, rng.uniform(-18, 18)*z, rng.uniform(-18, 18)*z)
    for m, (a0, b0, y, _, _, soft) in enumerate(SAY):
        if a0 <= t < b0: lay(f, SAYS[m], 0, y, np.clip((t-a0)/(.8 if soft else .12), 0, 1))
    if name is not BLACK: f = cv2.add(cv2.subtract(f, (9, 9, 9, 0)), GRAIN[i % 6])
    return f
def pictures():
    if CHECK:
        for t in [0, 1.5]+[STARTS[i]+.5 for i in (2, 4, 6)]+[STARTS[8]+.02, STARTS[8]+.25, STARTS[8]+.48, ROLL+1, SLAM+.6, HUNT+2.6, RUN+1, SIL+.9, NIGHT+1.2, NIGHT+3.4, JUMPS[1]+.3]:
            n = where(t); c = None
            if CUT[n][0]: c = Clip(*CUT[n][:3], skip=0 if CUT[n][4] == "slow" else t-STARTS[n]); c.k = CUT[n][3]
            cv2.imwrite(f"{OUT}/still_{t:05.2f}.jpg", cv2.cvtColor(frame(t, 0, c, n), cv2.COLOR_RGB2BGR), [1, 88])
        return
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-vf", "scale=out_color_matrix=bt709:out_range=tv", "-c:v", "libx264", "-preset", "veryfast", "-crf", "20", "-maxrate", "12M", "-bufsize", "20M", "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", f"{OUT}/picture.tmp.mp4"], stdin=subprocess.PIPE)
    on, clip = -1, None
    for i in range(N):
        t = i/FPS+1e-4; n = where(t)
        if n != on: on = n; clip = Clip(*CUT[n][:3]) if CUT[n][0] else None
        if clip: clip.k = CUT[n][3]
        p.stdin.write(frame(t, i, clip, n).tobytes())
    p.stdin.close(); assert p.wait() == 0; os.replace(f"{OUT}/picture.tmp.mp4", f"{OUT}/picture.mp4")
# ---- sound: the game's own from the recordings, and knocks, a lamp, a heart and a scream made of numbers
def sound():
    n = int(END*SR); mix = np.zeros((n, 2)); T = lambda s: np.arange(int(s*SR))/SR
    def put(x, t, g=1.):
        i = int(t*SR); x = np.asarray(x); x = x[:, None].repeat(2, 1) if x.ndim == 1 else x; e = min(n, i+len(x)); mix[i:e] += x[:e-i]*g
    def get(name, a, s, fade=.12):
        r = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(a), "-i", f"{REC}/{name}.mp4", "-t", str(s), "-vn", "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True).stdout
        x = np.frombuffer(r, np.float32).reshape(-1, 2).astype(float).copy(); f = int(.02*SR); x[:f] *= np.linspace(0, 1, f)[:, None]; f = int(fade*SR); x[-f:] *= np.linspace(1, 0, f)[:, None]; return x, np.sqrt((x**2).mean())+1e-6
    def low(x, hz): return np.fft.irfft(np.fft.rfft(x)/(1+(np.fft.rfftfreq(len(x), 1/SR)/hz)**4), len(x))
    def band(x, a, b): f = np.fft.rfftfreq(len(x), 1/SR); return np.fft.irfft(np.fft.rfft(x)*np.exp(-(np.log(np.maximum(f, 1)/np.sqrt(a*b))/np.log(b/a)*1.6)**2), len(x))
    for (name, a, b, _, kind), s in zip(CUT, STARTS):
        if name in (BLACK, "dark"): continue
        x, rms = get(name, a, b-a+.12); put(x, s, np.clip(.12/rms, .4, 5))
    wind, rms = get("dark", 1.0, STARTS[8], .4); wind = np.stack([low(wind[:, k], 1500) for k in (0, 1)], 1); e = np.interp(np.arange(len(wind))/SR, [0, .2, STARTS[7], STARTS[7]+.12, STARTS[8]], [1, 1, 1, .05, 0]); put(wind*e[:, None], 0, min(.045/rms, 3))
    wind, rms = get("dark", 6.0, JUMPS[1]-NIGHT-.35, .1); wind = np.stack([low(wind[:, k], 1200) for k in (0, 1)], 1); put(wind*np.interp(np.arange(len(wind))/SR, [0, 1.5], [0, 1])[:, None], NIGHT, min(.04/rms, 3))
    def boom(s=1.5, f0=95, f1=34): t = T(s); f = f1+(f0-f1)*np.exp(-t*9); return np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t*3.2)+low(rng.normal(size=len(t)), 900)*np.exp(-t*22)*.9
    def click(): t = T(.05); return band(rng.normal(size=len(t)), 1800, 5200)*np.exp(-t*170)*2.2
    def heart(): x = np.zeros(int(.7*SR)); q = T(.24); a = np.sin(2*np.pi*50*q)*np.exp(-q*19); x[:len(a)] += a; i = int(.25*SR); x[i:i+len(a)] += a*.65; return x
    def scream(s):                                                           # breath through a narrow throat, with torn voices under it
        t = T(s); w = 1+.03*np.sin(2*np.pi*27*t)+.05*low(rng.normal(size=len(t)), 60)/.05*.1; v = sum(((np.cumsum(f*w*(1.12-.22*t/s))/SR) % 1)*2-1 for f in (292, 437, 611, 870, 1244))/5
        x = band(v, 700, 3400)*2.2+band(rng.normal(size=len(t)), 1500, 6500)*1.1+low(v, 420)*.9; return np.tanh(x*3.2)*np.minimum(1, t/.012)*np.minimum(1, (s-t)/.02)
    t = T(END); drone = (np.sin(2*np.pi*41.2*t)+.7*np.sin(2*np.pi*43.7*t)+.3*np.sin(2*np.pi*61.7*t+np.sin(t*.6)))*.075; J = JUMPS
    put(drone*np.interp(t, [0, STARTS[7], STARTS[7]+.1, STARTS[8], STARTS[8]+.01, ROLL, ROLL+.2, MISS+4, NIGHT, NIGHT+2.5, J[1]-.42, J[1]-.34, END], [.45, 1.25, 0, 0, 0, 0, .45, .45, .3, 1.2, 1.4, 0, 0]), 0)
    for i, c in enumerate(CUT):
        if c[4] == "on": put(click(), STARTS[i], .5); put(boom(.9, 60, 36), STARTS[i], .22+.1*i/2)
        if c[0] is BLACK and i in (1, 3, 5, 7): put(click(), STARTS[i], .45)
    for k, g in ((.5, .2), (1.5, .25), (2.45, .3), (3.3, .38), (4.1, .46), (4.75, .55), (5.35, .62)):
        if k < STARTS[7]-.3: put(heart(), k, g)
    for j in J: s = .72; put(scream(s), j, .62); put(boom(1.1, 140, 30), j, .8)
    for h in HITS: put(boom(), h, .38)
    put(boom(2.4, 80, 27), NIGHT+.5, .35); put(click(), J[1], .5)
    mix = np.tanh(mix*1.1); e = int((J[1]+.70)*SR); mix[e:] *= np.maximum(0, 1-np.arange(n-e)/(.1*SR))[:, None]
    (np.clip(mix, -1, 1)*30000).astype("<i2").tofile(f"{OUT}/mix.raw")
    # quiet has to stay quiet: one gain for everything, only the tips are held
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", f"{OUT}/mix.raw", "-af", "volume=1dB,alimiter=limit=0.8:level=false", "-ar", "48000", f"{OUT}/mix.wav"], check=True)
print("length %.2f s, roll %.2f, title %.2f, jumps %s" % (END, ROLL, NIGHT, JUMPS)); pictures()
if not CHECK:
    sound(); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{OUT}/picture.mp4", "-i", f"{OUT}/mix.wav", "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", f"{OUT}/reel.mp4"], check=True)
