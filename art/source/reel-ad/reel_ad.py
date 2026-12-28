"""The Instagram reel. python3 reel_ad.py REC OUT [check]   REC = folder with the upright recordings (roll, hunt1, run1, hunt2, run2 .mp4,
still lying on their side), OUT = where reel.mp4 goes. check = only a few stills. Times and words are in the tables below."""
import sys, subprocess, numpy as np, cv2, os
from PIL import Image, ImageDraw, ImageFont
REC, OUT = sys.argv[1], sys.argv[2]; CHECK = "check" in sys.argv; ART = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "ui")
W, H, FPS, SR = 1080, 1920, 30, 44100; rng = np.random.default_rng(4)
G = "/usr/share/fonts/truetype/google-fonts/ofl/roboto/Roboto[wdth,wght].ttf"
def font(size, wght=900, wdth=75):
    f = ImageFont.truetype(G, size); f.set_variation_by_axes([wght, wdth] if f.get_variation_axes()[0]["name"] in (b"Weight", "Weight") else [wdth, wght]); return f
RED, PALE = (226, 30, 34), (240, 234, 224)
# ---- the cut: recording, from, to, brightness
CHAT1 = 4.8
CUT = [("roll", 4.2, 9.0, 1.05), ("hunt1", 22.0, 25.8, 1.25), ("run1", 3.9, 5.5, 1.25), ("run1", 8.95, 10.35, 1.3), ("hunt2", 1.45, 2.75, 1.25),
       ("run2", 3.65, 4.5, 1.15), ("run2", 6.3, 7.55, 1.05), ("run2", 10.15, 12.8, 1.2), ("run2", 14.6, 16.05, 1.1)]
CHAT2, TITLE = 3.0, 4.4
at, STARTS = CHAT1, []
for c in CUT: STARTS.append(at); at += c[2]-c[1]
C2 = at; T0 = C2+CHAT2; END = T0+TITLE; N = round(END*FPS)
SLAM = STARTS[0]+7.32-4.2
# words over the pictures: from, to, height, size, lines of (text, colour)
SAY = [(STARTS[0]+.1, SLAM-.05, 1345, 118, [("ONE OF YOU", PALE), ("BECOMES THE MONSTER", RED)]),
       (STARTS[1]+.1, STARTS[2]-.05, 265, 138, [("HUNT", RED), ("YOUR FRIENDS", PALE)]),
       (STARTS[2]+.1, STARTS[4]-.05, 1290, 138, [("OR RUN", PALE), ("FROM THEM", RED)]),
       (STARTS[4]+.05, STARTS[7]-.4, 1330, 138, [("3 TO 8 PLAYERS", PALE)])]
M1 = [(-1, "Mia", "everyone get on"), (.55, "Dre", "im on"), (1.15, None, "whos the monster tonight"), (1.85, "Mia", "not me"), (2.3, "Dre", "not me lol"), (3.75, "Jay", "look behind you")]
M2 = [(.15, None, "JAY WAS THAT YOU"), (.95, "Jay", "hahaha"), (1.6, "Mia", "again. right now"), (2.15, "Dre", "im in")]
DOTS = (2.75, 3.75); FACE = {"Mia": (178, 92, 60), "Dre": (58, 112, 138), "Jay": (150, 32, 36)}
# ---- drawing
def layer(draw, h=H):
    im = Image.new("RGBA", (W, h)); draw(ImageDraw.Draw(im)); a = np.asarray(im).astype(np.uint8); return a
def lay(base, a, x=0, y=0, k=1.):
    h, w = a.shape[:2]; y0, y1, x0, x1 = max(y, 0), min(y+h, H), max(x, 0), min(x+w, W)
    if y1 <= y0 or x1 <= x0 or k <= 0: return
    s = a[y0-y:y1-y, x0-x:x1-x]; m = cv2.merge([s[..., 3]]*3); m = cv2.convertScaleAbs(m, alpha=k)
    r = base[y0:y1, x0:x1]; r[:] = cv2.add(cv2.multiply(s[..., :3], m, scale=1/255), cv2.multiply(r, 255-m, scale=1/255))
def words(lines, size, sub=None):
    f = font(size); hs = int(size*1.04); im = Image.new("RGBA", (W, hs*len(lines)+60)); d = ImageDraw.Draw(im); y = 20
    for t, c in lines:
        ff = f; k = size
        while ff.getlength(t) > W-110: k -= 4; ff = font(k)
        d.text(((W-ff.getlength(t))/2, y), t, font=ff, fill=c+(255,)); y += int(k*1.04)
    a = np.array(im); sh = cv2.GaussianBlur(a[..., 3], (0, 0), 16); sh = np.clip(sh.astype(int)*2, 0, 215).astype(np.uint8); o = np.zeros_like(a); o[..., 3] = np.maximum(sh, a[..., 3])
    m = a[..., 3:]/255.; o[..., :3] = (a[..., :3]*m).astype(np.uint8); return o
SAYS = [words(l, s) for _, _, _, s, l in SAY]
HOOK = words([("ONE OF YOUR FRIENDS", PALE), ("IS HUNTING YOU", RED)], 128)
def bubble(who, text):
    f, n = font(50, 430, 100), font(32, 500, 100); w = int(f.getlength(text)) if text else 104; h = 96; im = Image.new("RGBA", (W, 160)); d = ImageDraw.Draw(im)
    if who is None: x = W-70-w-68; d.rounded_rectangle((x, 44, W-70, 44+h), 46, fill=(150, 26, 30, 255)); d.text((x+34, 62), text, font=f, fill=(255, 244, 238, 255))
    else:
        d.ellipse((60, 52, 140, 132), fill=FACE[who]+(255,)); g = font(40, 700, 100); d.text((100-g.getlength(who[0])/2, 67), who[0], font=g, fill=(255, 255, 255, 255))
        d.text((178, 0), who, font=n, fill=(170, 164, 158, 255)); d.rounded_rectangle((160, 44, 160+w+68, 44+h), 46, fill=(44, 43, 46, 255))
        if text: d.text((194, 62), text, font=f, fill=(238, 234, 228, 255))
    return np.asarray(im)
B1, B2 = [bubble(w, t) for _, w, t in M1], [bubble(w, t) for _, w, t in M2]; TYPING = bubble("Jay", "")
def bar(d):
    f = font(46, 650, 100); t = "horror night"; d.text(((W-f.getlength(t))/2, 0), t, font=f, fill=(236, 230, 222, 255)); f = font(32, 400, 100); t = "Mia, Dre, Jay, You"
    d.text(((W-f.getlength(t))/2, 58), t, font=f, fill=(150, 145, 140, 255)); d.line((60, 122, W-60, 122), fill=(255, 255, 255, 38), width=2)
BAR = layer(bar, 130)
def art(name, zoom, fx, fy):                                                 # a picture of ours, cut upright
    a = cv2.cvtColor(cv2.imread(f"{ART}/{name}"), cv2.COLOR_BGR2RGB); k = max(W/a.shape[1], H/a.shape[0])*zoom; a = cv2.resize(a, None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC)
    x, y = int((a.shape[1]-W)*fx), int((a.shape[0]-H)*fy); return a[y:y+H, x:x+W].copy()
ICON = art("chatgpt/game-icon.png", 1.12, .62, .5); TUBES = art("chatgpt/thumbnail-tubes.png", 1.12, .5, .6)
def push(a, z, dx=0, dy=0): return cv2.warpAffine(a, np.float32([[z, 0, W/2*(1-z)+dx], [0, z, H/2*(1-z)+dy]]), (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
dim = lambda a, k: cv2.convertScaleAbs(a, alpha=k)
yy, xx = np.mgrid[0:H, 0:W]; VIG = np.clip(1.12-.62*(((xx-W/2)/(W*.78))**2+((yy-H/2)/(H*.72))**2), 0, 1); VIG = cv2.merge([(VIG*255).astype(np.uint8)]*3)
GRAIN = [np.clip(rng.normal(12, 5.5, (H//2, W//2)), 0, 40).astype(np.uint8) for _ in range(6)]; GRAIN = [cv2.merge([cv2.resize(g, (W, H), interpolation=cv2.INTER_NEAREST)]*3) for g in GRAIN]
BAND = cv2.merge([np.repeat((255*(1-.55*np.exp(-((np.arange(H)-640)/300.)**4)))[:, None], W, 1).astype(np.uint8)]*3)
ease = lambda x: 1-(1-np.clip(x, 0, 1))**3
def chat(t, msgs, pics, long, first):
    tt = t/long; ghost = .05+.20*max(0, tt-.25)
    if first and t > 3.75: ghost = [.75, .12, .85, .3, .95][int((t-3.75)*11) % 5] if t < 4.2 else .95
    if first and t > 4.3:                                                    # it comes at you
        if t > CHAT1-.12: return np.zeros((H, W, 3), np.uint8)
        k = (t-4.3)/.38; z = 1.1+1.1*k*k; return push(cv2.convertScaleAbs(ICON, alpha=1.25), z, rng.uniform(-26, 26)+190*k*k, rng.uniform(-26, 26)+330*k*k)
    f = dim(push(ICON, 1.0+.10*tt), ghost) if first else dim(push(TUBES, 1.05), .10); f = cv2.multiply(f, VIG, scale=1/255)
    lay(f, BAR, 0, 530 if first else 420)
    if first: lay(f, HOOK, 0, 205+int(4*np.sin(t*2)))
    shown = [i for i, m in enumerate(msgs) if t >= m[0]]; rows = len(shown)-sum(1-ease((t-msgs[i][0])/.18) for i in shown)
    typing = first and DOTS[0] <= t < DOTS[1]; y0 = 700 if first else 590; up = max(0, rows+typing-5.0)*152
    for i in shown:
        k = ease((t-msgs[i][0])/.18); y = int(y0+i*152-up+(1-k)*50)
        if y > y0-130: lay(f, pics[i], 0, y, k*np.clip((y-y0+130)/110, 0, 1))
    if typing:
        y = int(y0+len(shown)*152-up); lay(f, TYPING, 0, y)
        for j in range(3): cv2.circle(f, (212+j*32, y+92+int(-9*max(0, np.sin(t*9-j*.8)))), 10, (175, 170, 165), -1, cv2.LINE_AA)
    return f
LOGO = np.array(Image.open(f"{ART}/logo.png").convert("RGBA").resize((1000, 312), Image.LANCZOS)); LOGO[..., :3] = (LOGO[..., :3]*(LOGO[..., 3:]/255.)).astype(np.uint8)
TAG = words([("MULTIPLAYER HORROR", RED)], 112); CALL = words([("PLAY WITH YOUR FRIENDS", PALE)], 92); ON = words([("ON ROBLOX", PALE)], 92)
def straight(a): return a                                                    # colours are already multiplied by their alpha
def title(t):
    f = dim(push(TUBES, 1.0+.035*t), min(.62, .2+t*1.4)*(1 if t > .5 or int(t*24) % 3 else .3)); f = cv2.multiply(f, VIG, scale=1/255); f = cv2.multiply(f, BAND, scale=1/255)
    sh = np.zeros((460, W, 4), np.uint8); sh[60:372, 40:1040, 3] = LOGO[..., 3]; sh[..., 3] = cv2.convertScaleAbs(cv2.GaussianBlur(sh[..., 3], (0, 0), 22), alpha=2.2)
    if t > .12: lay(f, sh, 0, 340); lay(f, LOGO, 40, 400+int(14*(1-ease((t-.12)/.2))))
    for a, y, s in ((TAG, 735, .75), (CALL, 1180, 1.35), (ON, 1282, 1.35)):
        if t > s: lay(f, a, 0, y+int(40*(1-ease((t-s)/.22))), ease((t-s)/.22))
    return f
# the layers above are premultiplied for words(), plain for bubbles: make all premultiplied, lay() then only adds
def pre(a): o = a.copy(); o[..., :3] = (a[..., :3]*(a[..., 3:]/255.)).astype(np.uint8); return o
B1, B2, TYPING, BAR = [pre(b) for b in B1], [pre(b) for b in B2], pre(TYPING), pre(BAR)
def lay(base, a, x=0, y=0, k=1.):
    h, w = a.shape[:2]; y0, y1, x0, x1 = max(y, 0), min(y+h, H), max(x, 0), min(x+w, W)
    if y1 <= y0 or x1 <= x0 or k <= 0: return
    s = a[y0-y:y1-y, x0-x:x1-x]; s = cv2.convertScaleAbs(s, alpha=float(k)) if k < 1 else s; m = cv2.merge([s[..., 3]]*3); r = base[y0:y1, x0:x1]
    r[:] = cv2.add(s[..., :3], cv2.multiply(r, 255-m, scale=1/255))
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
HITS = [SLAM]+STARTS[1:8]
def finish(f, t, i):
    for h in HITS:                                                           # a knock at every cut
        d = t-h
        if 0 <= d < .28:
            k = (1-d/.28)**2; f = push(f, 1+.07*k, rng.uniform(-22, 22)*k, rng.uniform(-22, 22)*k)
            if d < .07 and h != SLAM: f = cv2.add(f, np.full_like(f, int(70*(1-d/.07))))
    for n, (a, b, y, _, _) in enumerate(SAY):
        if a <= t < b: k = ease((t-a)/.14); lay(f, SAYS[n], 0, y+int(30*(1-k)), k)
    return cv2.add(cv2.subtract(f, (12, 12, 12, 0)), GRAIN[i % 6])
def frame(t, i, clip):
    if t < CHAT1: f = chat(t, M1, B1, CHAT1, True)
    elif t < C2: f = bright(clip.next(), clip.k)
    elif t < T0: f = chat(t-C2, M2, B2, CHAT2, False)
    else: f = title(t-T0)
    return finish(f, t, i)
def where(t):
    for n in range(len(CUT)-1, -1, -1):
        if STARTS[n] <= t < C2: return n
    return -1
def pictures():
    if CHECK:
        for t in (0, 2.0, 3.5, 4.4, STARTS[0]+1, SLAM+.6, STARTS[1]+2.5, STARTS[2]+.9, STARTS[3]+.5, STARTS[4]+.8, STARTS[6]+.5, STARTS[7]+.5, STARTS[8]+.9, C2+2.7, T0+1.1, T0+3.5):
            n = where(t); c = None
            if n >= 0: c = Clip(*CUT[n][:3], skip=t-STARTS[n]); c.k = CUT[n][3]
            cv2.imwrite(f"{OUT}/still_{t:05.2f}.jpg", cv2.cvtColor(frame(t, 0, c), cv2.COLOR_RGB2BGR), [1, 88])
        return
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-vf", "scale=out_color_matrix=bt709:out_range=tv", "-c:v", "libx264", "-preset", "veryfast", "-crf", "20", "-maxrate", "12M", "-bufsize", "20M", "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", f"{OUT}/picture.tmp.mp4"], stdin=subprocess.PIPE)
    on, clip = -1, None
    for i in range(N):
        t = i/FPS+1e-4; n = where(t)
        if n != on: on = n; clip = Clip(*CUT[n][:3]) if n >= 0 else None
        if clip: clip.k = CUT[n][3]
        p.stdin.write(frame(t, i, clip).tobytes())
    p.stdin.close(); assert p.wait() == 0; os.replace(f"{OUT}/picture.tmp.mp4", f"{OUT}/picture.mp4")
# ---- sound: the game's own from the recordings, and a few knocks made of numbers
def sound():
    n = int(END*SR); mix = np.zeros((n, 2)); T = lambda s: np.arange(int(s*SR))/SR
    def put(x, t, g=1.):
        i = int(t*SR); x = np.asarray(x); x = x[:, None].repeat(2, 1) if x.ndim == 1 else x; e = min(n, i+len(x)); mix[i:e] += x[:e-i]*g
    for (name, a, b, _), s in zip(CUT, STARTS):
        r = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(a), "-i", f"{REC}/{name}.mp4", "-t", str(b-a+.12), "-vn", "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True).stdout
        x = np.frombuffer(r, np.float32).reshape(-1, 2).astype(float).copy(); f = int(.02*SR); x[:f] *= np.linspace(0, 1, f)[:, None]; f = int(.12*SR); x[-f:] *= np.linspace(1, 0, f)[:, None]
        rms = np.sqrt((x**2).mean())+1e-6; print(name, a, "loudness %.4f peak %.2f" % (rms, abs(x).max())); put(x, s, np.clip(.13/rms, .5, 5))
    def low(x, hz): return np.fft.irfft(np.fft.rfft(x)/(1+(np.fft.rfftfreq(len(x), 1/SR)/hz)**4), len(x))
    def boom(s=1.5, f0=95, f1=34): t = T(s); f = f1+(f0-f1)*np.exp(-t*9); return np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t*3.2)+low(rng.normal(size=len(t)), 900)*np.exp(-t*22)*.9
    def pop(f): t = T(.12); return np.sin(2*np.pi*(f*t+f*1.6*t*t))*np.exp(-t*38)
    def rise(s): t = T(s); k = t/s; return low(rng.normal(size=len(t)), 2600)*k**3*.5+np.sin(2*np.pi*np.cumsum(60+240*k**2)/SR)*k**3*.3
    def heart(): b = lambda: np.sin(2*np.pi*52*T(.22))*np.exp(-T(.22)*20); x = np.zeros(int(.6*SR)); a = b(); x[:len(a)] += a; i = int(.24*SR); x[i:i+len(a)] += a*.7; return x
    t = T(END); drone = (np.sin(2*np.pi*43.6*t)+.6*np.sin(2*np.pi*46.2*t)+.35*np.sin(2*np.pi*87.8*t+np.sin(t*.7)))*.055; env = np.interp(t, [0, .3, CHAT1-.13, CHAT1-.11, CHAT1, C2, C2+.3, T0, T0+.2, END-.6, END], [.6, .8, 1.5, 0, .5, .5, .9, .9, 1.4, 1.2, 0]); put(drone*env, 0)
    for m, who, _ in M1:
        if m > 0: put(pop(620 if who else 880), m, .28)
    for m, who, _ in M2: put(pop(620 if who else 880), C2+m, .28)
    for k in (.2, 1.1, 2.0, 2.75, 3.3): put(heart(), k, .30+.12*k/3.3)
    put(boom(1.0, 70), 3.75, .5); put(rise(.95), 3.36, .5)
    q = T(.42); put(np.tanh(3*sum(np.sin(2*np.pi*f*q*(1+.25*q)+3*np.sin(2*np.pi*31*q)) for f in (311, 466, 739, 1108)))*.33*np.exp(-q*1.2), 4.27); put(boom(.5, 130), 4.27, .6)
    for h in HITS: put(boom(), h, .42)
    put(boom(2.6, 120, 28), T0+.05, .75)
    i = int((CHAT1-.12)*SR), int((CHAT1-.005)*SR); mix[i[0]:i[1]] = 0
    mix = np.tanh(mix*1.15); mix[-int(.4*SR):] *= np.linspace(1, 0, int(.4*SR))[:, None]
    (np.clip(mix, -1, 1)*32000).astype("<i2").tofile(f"{OUT}/mix.raw")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", f"{OUT}/mix.raw", "-af", "loudnorm=I=-14:TP=-1.2:LRA=9", "-ar", "48000", f"{OUT}/mix.wav"], check=True)
print("length %.2f s, title at %.2f" % (END, T0)); pictures()
if not CHECK:
    sound(); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{OUT}/picture.mp4", "-i", f"{OUT}/mix.wav", "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", f"{OUT}/reel.mp4"], check=True)
