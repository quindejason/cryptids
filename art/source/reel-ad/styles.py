"""Ten reels, ten kinds of video. python3 styles.py REC OUT NAME[,NAME]|all    REC also holds fonts/ (npm @fontsource). Each function below is one reel:
it gives its length, draw(t, i) for one picture and the sound. Shared pieces (clips, screams, knocks) come from ten.py."""
import sys, os, subprocess, numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
import ten
from ten import W, H, FPS, SR, T, REC, OUT, Clip, push, bright, clean, load, edge, boom, tell, low
rng = np.random.default_rng(11); has = lambda n: os.path.exists(f"{REC}/{n}.mp4")
F = lambda n, s: ImageFont.truetype("/usr/share/fonts/truetype/google-fonts/ofl/anton/Anton-Regular.ttf" if n == "anton" else f"{REC}/fonts/{n}.ttf", s)
black = lambda: np.zeros((H, W, 3), np.uint8)
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
def vig(k=.6, r=.8): return np.clip(1.1-k*(((xx-W/2)/(W*r))**2+((yy-H/2)/(H*r))**2), 0, 1)
def mul(f, m): return cv2.multiply(f, cv2.merge([(m*255).astype(np.uint8)]*3), scale=1/255)
VIG = vig()
def noise(n, sd): return [np.clip(rng.normal(128, sd, (H//2, W//2)), 0, 255).astype(np.uint8) for _ in range(n)]
GR = [cv2.merge([cv2.resize(g, (W, H), interpolation=cv2.INTER_LINEAR)]*3) for g in noise(6, 22)]
def grain(f, i, k=.25): return cv2.addWeighted(f, 1, GR[i % 6], k, -128*k)
class Src:                                                                   # pieces of recordings, read forward, opened when first asked for
    def __init__(s): s.open = {}
    def __call__(s, name, a, b, slow=1., key=None):
        k = (name, a, key)
        if k not in s.open:
            for c in list(s.open.values())[:-3]: c.stop() if c.p.poll() is None else None
            s.open[k] = Clip(name, a, b, slow=slow)
        return s.open[k].next()
def still(name, t, k=1.): c = Clip(name, t, t+.2); f = c.next(); c.stop(); return bright(f, k)
def text(f, s, x, y, font, col=(235, 230, 220), a=1., mid=True, glow=0, line=1.15):
    if a <= 0: return
    L = s.split("\n"); w = int(max(font.getlength(l) for l in L))+40; hs = int(font.size*line); im = Image.new("L", (w, hs*len(L)+40)); d = ImageDraw.Draw(im)
    for i, l in enumerate(L): d.text((20+((w-40-font.getlength(l))/2 if mid else 0), 10+i*hs), l, font=font, fill=255)
    m = np.array(im); x0 = int(x-w/2) if mid else int(x-20); y0 = int(y); mx0, my0 = max(-x0, 0), max(-y0, 0); x1, y1 = min(x0+w, W), min(y0+m.shape[0], H); m = m[my0:y1-y0, mx0:x1-x0]; x0, y0 = max(x0, 0), max(y0, 0)
    if m.size == 0: return
    r = f[y0:y1, x0:x1]; q = m.astype(np.float32)/255*a
    if glow: sh = cv2.GaussianBlur(q, (0, 0), glow)[..., None]; r[:] = (r*(1-np.clip(sh*1.6, 0, .85))).astype(np.uint8)
    r[:] = (r*(1-q[..., None])+np.array(col, np.float32)*q[..., None]).astype(np.uint8)
ease = lambda x: float(1-(1-np.clip(x, 0, 1))**3)
class Mix:
    def __init__(s, sec): s.n = int(sec*SR); s.m = np.zeros((s.n, 2))
    def put(s, x, t, g=1., pan=0.):
        x = np.asarray(x, float); x = x[:, None].repeat(2, 1) if x.ndim == 1 else x
        if pan: x = x*np.array([min(1, 1-pan), min(1, 1+pan)])
        i = int(t*SR)
        if i < 0: x = x[-i:]; i = 0
        e = min(s.n, i+len(x)); s.m[i:e] += x[:max(e-i, 0)]*g
    def clip(s, name, a, b, t, level=.1, pan=0., fade=.1, dull=0):
        x = edge(load(name, a, b-a), .02, fade)
        if dull: x = np.stack([low(x[:, k], dull) for k in (0, 1)], 1)
        s.put(x, t, min(level/(np.sqrt((x**2).mean())+1e-6), 4), pan)
    def drone(s, a, b, g0=.4, g1=1.2, hz=41.2):
        q = T(b-a); h = (np.sin(2*np.pi*hz*q)+.7*np.sin(2*np.pi*hz*1.06*q)+.3*np.sin(2*np.pi*hz*1.5*q))*.08*np.linspace(g0, g1, len(q)); f = int(.05*SR); h[:f] *= np.linspace(0, 1, f); h[-f:] *= np.linspace(1, 0, f); s.put(h, a)
    def hush(s, a, b=None): s.m[int(a*SR):int(b*SR) if b else s.n] = 0
hiss = lambda sec, g=.02: rng.normal(size=int(sec*SR))*g
def shutter(): t = T(.16); x = rng.normal(size=len(t))*(np.exp(-t*160)+.7*np.exp(-np.maximum(t-.07, 0)*150)*(t > .07)); return x*.45
def flashwhine(): t = T(.9); return np.sin(2*np.pi*np.cumsum(5200+2600*t)/SR)*np.exp(-t*3)*.05
def static(s): x = rng.normal(size=int(s*SR)); return x*.22*(1+.5*np.sin(2*np.pi*59*T(s)[:len(x)]))
def heart(): q = T(.7); return np.sin(2*np.pi*50*q)*np.exp(-q*19)+(q > .25)*np.sin(2*np.pi*50*(q-.25))*np.exp(-np.maximum(q-.25, 0)*19)*.65
def riser(s): t = T(s); k = t/s; return low(rng.normal(size=len(t)), 3000)*k**3*.6+np.sin(2*np.pi*np.cumsum(70+320*k**2)/SR)*k**2*.25
def braam(s=2.2, hz=43): t = T(s); x = sum(np.sign(np.sin(2*np.pi*hz*m*t*(1+.002*j)))/(m) for j, m in enumerate((1, 1.003, 2, 2.01, 3))); return np.tanh(low(x, 700+900*0)*1.1)*np.exp(-t*1.3)*np.minimum(1, t/.02)*.5
LOGO = Image.open(f"{ten.ART}/logo.png").convert("RGBA")
def logo(f, y, w=980, a=1.):
    if a <= 0: return
    L = np.array(LOGO.resize((w, int(w*320/1024)), Image.LANCZOS)).astype(np.float32); x = (W-w)//2; r = f[y:y+L.shape[0], x:x+w]; q = L[..., 3:]/255*a; r[:] = (r*(1-q)+L[..., :3]*q).astype(np.uint8)

# 1 ---- an old home movie: small picture, sixteen a second, scratches, and in the end the film burns through
def grandma():
    v = Src(); CARD, TEAR = 7.0, 9.2; END = 14.2; seen = {"f": None, "n": -1}; fell = F("im-fell-english", 92); hand = F("caveat", 78); pw, ph = 940, 1500; x0, y0 = (W-pw)//2, 150
    mask = np.zeros((H, W), np.uint8); cv2.rectangle(mask, (x0+40, y0), (x0+pw-40, y0+ph), 255, -1); cv2.rectangle(mask, (x0, y0+40), (x0+pw, y0+ph-40), 255, -1)
    for cx in (x0+40, x0+pw-40):
        for cy in (y0+40, y0+ph-40): cv2.circle(mask, (cx, cy), 40, 255, -1)
    mask = cv2.GaussianBlur(mask, (0, 0), 3); sep = np.array([[.40, .76, .19], [.33, .62, .15], [.22, .42, .11]], np.float32)
    big = cv2.resize(rng.random((24, 14)).astype(np.float32), (W, H), interpolation=cv2.INTER_CUBIC)*.55+cv2.resize(rng.random((90, 52)).astype(np.float32), (W, H), interpolation=cv2.INTER_CUBIC)*.25; far = np.hypot((xx-W*.52)/W, (yy-H*.40)/W)
    def old(f, i, t):
        g = cv2.transform(f, sep); g = cv2.convertScaleAbs(g, alpha=1.02+.10*np.sin(i*1.7)*rng.random(), beta=10); g = mul(g, VIG); g = grain(g, i, .55); r = np.random.default_rng(i//2)
        for _ in range(r.integers(1, 4)): x = int(r.integers(x0, x0+pw)); cv2.line(g, (x, 0), (x+int(r.integers(-6, 6)), H), (226, 208, 170) if r.random() < .6 else (30, 22, 14), 1, cv2.LINE_AA)
        for _ in range(r.integers(2, 7)): cv2.ellipse(g, (int(r.integers(0, W)), int(r.integers(0, H))), (int(r.integers(2, 9)), int(r.integers(1, 5))), float(r.integers(0, 180)), 0, 360, (28, 20, 12) if r.random() < .7 else (236, 220, 188), -1, cv2.LINE_AA)
        g = push(g, 1, r.normal(0, 2.2), r.normal(0, 4)+(38 if i % 97 == 0 else 0)); return cv2.multiply(g, cv2.merge([mask]*3), scale=1/255)
    def draw(t, i):
        n = int(t*16)
        if n == seen["n"] and t < TEAR+1.1: return seen["f"].copy()
        seen["n"] = n; steps = max(1, round(30/16)); f = black()
        if t < 5.2: f = [v("sw_burst", .1, 3.2, 1.75) for _ in range(steps)][-1]; f = bright(f, .92); f = cv2.resize(f, (pw, int(H*pw/W))); g = black(); g[y0:y0+ph, x0:x0+pw] = f[90:90+ph]; f = old(g, i, t); text(f, "Grandma, home again. Oct. 14, 1962", W/2, 1690, hand, (225, 208, 178), ease(t/.05))
        elif t < CARD: g = np.full((H, W, 3), 20, np.uint8); cv2.rectangle(g, (x0+70, y0+90), (x0+pw-70, y0+ph-90), (190, 190, 190), 3); cv2.rectangle(g, (x0+86, y0+106), (x0+pw-86, y0+ph-106), (150, 150, 150), 1); text(g, "We buried her\non the eleventh.", W/2, 780, fell, (232, 232, 232), line=1.3); f = old(g, i, t)
        elif t < TEAR+1.4:
            if t < TEAR: f = v("sw_burst", 2.55, 3.95, 1.6)
            else: f = seen["last"].copy()
            if t < TEAR: [v("sw_burst", 2.55, 3.95, 1.6) for _ in range(steps-1)]; seen["last"] = f.copy()
            f = bright(f, 1.0); f = cv2.resize(f, (pw, int(H*pw/W))); g = black(); g[y0:y0+ph, x0:x0+pw] = f[90:90+ph]; f = old(g, i, t)
            q = (t-TEAR)/1.25
            if q > 0:                                                        # the lamp eats the picture
                d = far*1.5+big*.7-q*1.75; hole = np.clip(-d*16, 0, 1); rim = np.exp(-(d/.055)**2); brown = np.clip(1-d/.32, 0, 1)*(d > 0); f = f.astype(np.float32); f *= (1-.85*brown[..., None]); f = f*(1-hole[..., None])+np.array([255, 244, 214], np.float32)*hole[..., None]; f += rim[..., None]*np.array([255, 128, 24], np.float32)*.95; f = np.clip(f, 0, 255).astype(np.uint8)
        else:
            q = t-TEAR-1.4; k = np.clip(1.15-q*1.4, 0, 1)*(.9+.1*np.sin(i*2.1)); f = np.full((H, W, 3), 0, np.uint8); f[:] = (np.array([255, 244, 214])*k).astype(np.uint8); text(f, "She is still in the house.", W/2, 700, F("im-fell-english", 76), (232, 226, 212), ease((q-1.0)/.5)*(q > 1)); logo(f, 930, 760, ease((q-1.9)/.4))
        seen["f"] = f.copy(); return f
    def sound(m):
        rattle = lambda s: sum((lambda x: x)(np.pad((rng.normal(size=500)*np.exp(-np.arange(500)/60)*(.5 if k % 2 else .32)), (int(k*SR/32), 0))[:int(s*SR)].tolist() and np.pad(np.pad(rng.normal(size=500)*np.exp(-np.arange(500)/60)*(.5 if k % 2 else .32), (int(k*SR/32), 0)), (0, int(s*SR)))[:int(s*SR)]) for k in range(int(s*32)-1))
        r = rattle(TEAR+1.2); m.put(low(r, 3200), 0, .33); m.put(np.sin(2*np.pi*58*T(TEAR+1.2))*.02, 0)
        notes = [(0, 76), (1, 72), (2, 67), (3, 74), (4, 71), (5, 67), (6, 72), (7, 69), (8, 64), (9, 71), (10, 67), (11, 62), (12, 72), (13, 67), (14, 64), (15, 60), (16, 59), (17, 60)]
        for k, n in notes:                                                   # a tired music box: our own little waltz, slower and lower towards the end
            t0 = k*.40+.004*k*k; bend = 2**(-(max(0, k-11)*.35)/12); q = T(1.5); f = 440*2**((n+12-69)/12)*bend; m.put((np.sin(2*np.pi*f*q)+.35*np.sin(2*np.pi*f*3.01*q)*np.exp(-q*9))*np.exp(-q*3.6), .25+t0, .13)
        m.put(tell(), 7.5, .8); m.put(tell(), 8.3, 1.); m.put(clean("unfold"), 8.35, 1.3); m.put(clean("double"), TEAR-.25, 1.35); m.put(boom(1.4, 130, 30), TEAR, .7); m.hush(TEAR+1.3); m.put(hiss(3.6, .006), TEAR+1.35); m.put(tell(), 12.3, .5)
    return END, draw, sound

# 2 ---- five strips, five numbers, five seconds
def lineup():
    ST = [("sw_line", .45, 628), ("sw_line", 2.25, 572), ("sw_line", 3.05, 664), ("sw_line", 4.1, 620), ("sw_line", 4.7, 880)]; w = W//5; big = F("anton", 150); cap = F("anton", 104); num = F("anton", 84); IN, CD, END0 = 2.7, 2.7, 8.4
    def strip(name, t, cx, k=1.15, z=1.): f = still(name, t, k); f = cv2.resize(f, None, fx=z, fy=z); c = int(cx*z); x = np.clip(c-w//2, 0, f.shape[1]-w); return f[:, x:x+w]
    full = [still(n, t, 1.15) for n, t, _ in ST]; pics = [f[:, np.clip(c-w//2, 0, W-w):np.clip(c-w//2, 0, W-w)+w] for f, (_, _, c) in zip(full, ST)]; full = [push(f, 1.5, (540-c)*1.5*.62, 0, cy=H*.55) for f, (_, _, c) in zip(full, ST)]; v = Src(); order = [1, 0, 4, 3]; OFF = [8.6, 9.1, 9.5, 9.8]
    def wall(f, hide=(), swap=None):
        for k in range(5):
            if k in hide: continue
            f[:, k*w:(k+1)*w] = swap if swap is not None and k == 2 else pics[k]
        for k in range(1, 5): cv2.line(f, (k*w, 0), (k*w, H), (8, 8, 8), 6)
    def draw(t, i):
        f = black()
        if t < IN:                                                           # one flash each
            k = min(4, int(t/(IN/5))); d = t-k*IN/5; f = push(full[k], 1.12+.05*d); f = cv2.convertScaleAbs(f, alpha=1+2.6*np.exp(-d*16), beta=int(150*np.exp(-d*14))); text(f, str(k+1), W/2, 1400, F("anton", 330), (240, 236, 226), glow=20)
        elif t < 8.4:
            wall(f); f = mul(f, vig(.4, .9)); left = 5-int((t-CD)/1.14); q = ((t-CD)/1.14) % 1
            for k in range(5): text(f, str(k+1), k*w+w/2, 1385, num, (240, 236, 226), glow=8)
            text(f, "ONE OF THEM\nIS NOT A PERSON", W/2, 190, cap, (240, 236, 226), glow=18, line=1.2); text(f, str(max(left, 1)), W/2, 1500+int(16*(1-ease(q*4))), F("anton", 190), (232, 32, 32), 1, glow=14)
        elif t < 12.2:
            hide = [k for k, o in zip(order, OFF) if t >= o]; sw = None
            if t >= 10.6: g = bright(v("sw_burst", 7.1, 9.5, 1.2), 1.25); sw = g[:, 420:420+w]; z = 1+.0*t; sw = cv2.resize(g[int(H*.10):int(H*.10)+int(H*.62), 360:360+int(w*1.75*.62*1.0)], (w, H)) if False else sw
            wall(f, hide, sw)
            if t < 10.6 and len(hide) == 4 and int(t*19) % 5 == 0: f[:] = 0
            if t >= 10.6: q = ease((t-10.6)/1.5); x0, x1 = int(2*w*(1-q)), int(3*w+(W-3*w)*q); f = black(); s = g[:, x0:x1]; f[:, x0:x1] = s; f = push(f, 1+.35*q, 0, 120*q, cy=H*.42)
        elif t < 12.55: q = (t-12.2)/.35; f = push(bright(still("sw_burst", 10.1), 1.4) if "z" not in draw.__dict__ else draw.z, 1.5+3.2*q*q, rng.uniform(-40, 40), rng.uniform(-40, 40)+200*q, cy=H*.36)
        elif t > 12.9: text(f, "IT WAS NUMBER 3", W/2, 700, F("anton", 132), (232, 32, 32), ease((t-12.9)/.15)); logo(f, 930, 860, ease((t-13.5)/.3)); text(f, "Did you get it right?", W/2, 1260, F("elite", 58), a=ease((t-14.1)/.3))
        return grain(f, i, .14)
    draw.z = bright(still("sw_burst", 10.1), 1.4)
    def sound(m):
        for k in range(5): m.put(shutter(), k*IN/5, 1.1); m.put(flashwhine(), k*IN/5+.05, .9)
        for k in range(5): q = T(.09); m.put(np.sin(2*np.pi*(980 if k < 4 else 1320)*q)*np.exp(-q*40), CD+k*1.14, .45); m.put(heart(), CD+k*1.14+.1, .35+.1*k)
        m.drone(CD, 8.4, .3, 1.4); m.put(riser(2.2), 6.2, .45)
        for o in [8.4]+OFF: q = T(.25); m.put(low(rng.normal(size=len(q)), 1200)*np.exp(-q*30)+np.sin(2*np.pi*70*q)*np.exp(-q*14), o, .7)
        m.put(clean("idle"), 9.9, 1.2); m.put(tell(), 10.75, 1.1); m.put(tell(), 11.4, 1.3); m.drone(10.6, 12.1, .8, 1.8, 36); m.put(clean("double"), 12.05, 1.5); m.put(boom(1.2, 140, 30), 12.2, .9); m.hush(12.58, 12.9); m.put(boom(1.2, 80, 34), 12.9, .5)
    return 16.2, draw, sound

# 3 ---- a camcorder tape
def tape():
    v = Src(); vf = F("vt323", 74); END = 16.0; fell = {"f": None}; END1, BLUE = 12.1, 13.1
    def vhs(f, i, t, bad=0.):
        f = cv2.resize(cv2.resize(f, (360, 640), interpolation=cv2.INTER_AREA), (W, H), interpolation=cv2.INTER_LINEAR); r, g, b = cv2.split(f); r = np.roll(r, 9, 1); b = np.roll(b, -11, 1); f = cv2.merge([r, g, b]); f = cv2.convertScaleAbs(f, alpha=1.12, beta=12)
        shift = (np.sin(yy[:, 0]/47+t*9)*1.6+rng.normal(0, .8, H)+(rng.random(H) < .004+bad*.25)*rng.normal(0, 40+bad*160, H)); band = int((t*260) % (H+500))-250; q = np.exp(-((yy[:, 0]-band)/46)**2); shift += q*rng.normal(0, 26, H)
        f = cv2.remap(f, (xx+shift[:, None].astype(np.float32)), yy, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT); f = cv2.add(f, cv2.merge([(q[:, None]*rng.integers(0, 90, (H, W))).astype(np.uint8)]*3)); lo = H-46; f[lo:] = cv2.convertScaleAbs(np.roll(f[lo:], 60, 1), alpha=.7, beta=50); f[::4] = cv2.convertScaleAbs(f[::4], alpha=.80); return grain(f, i, .5+bad)
    def osd(f, t):
        if int(t*2) % 2 == 0: cv2.circle(f, (108, 238), 17, (235, 30, 30), -1, cv2.LINE_AA)
        text(f, "REC", 146, 196, vf, mid=False, glow=4); text(f, "SP", 900, 196, vf, mid=False, glow=4); s = int(t)+41; text(f, f"OCT 14 1998\n3:12:{s:02d} AM", 90, 1440, vf, mid=False, glow=4)
    def draw(t, i):
        if t < 4.6: f = bright(v("sw_lamp", .7, 4.8), 1.75); f = push(f, 1.12, 24*np.sin(t*2.1)+10*np.sin(t*5.3), 18*np.sin(t*3.7))
        elif t < 4.75: f = black()
        elif t < 9.0:                                                        # the zoom button
            f = bright(v("sw_lamp", 6.4, 7.55, 3.8), 1.8); q = np.clip((t-5.7)/1.6, 0, 1); z = 1.1+3.1*q; f = push(f, z, 16*np.sin(t*4.1), 12*np.sin(t*5.7)+q*70, cy=H*.44); blur = 9*np.exp(-((t-7.4)/.3)**2)
            if blur > .6: f = cv2.GaussianBlur(f, (0, 0), blur)
        elif t < 11.15:
            f = bright(v("sw_lamp", 19.0, 21.14), 1.95); q = (t-9.0)/2.15; s = 14+60*q**3; f = push(f, 1.15+.2*q, rng.normal(0, s*.5)+20*np.sin(t*9), rng.normal(0, s*.5)); fell["f"] = f
        else: q = ease((t-11.15)/.32); M = cv2.getRotationMatrix2D((W/2, H/2), -82*q, 1.2+1.1*q); f = cv2.warpAffine(fell["f"], M, (W, H), borderMode=cv2.BORDER_REFLECT); f = cv2.convertScaleAbs(f, alpha=1-.5*q)
        if t < END1:
            if not 4.6 < t < 4.75: text(f, "", 0, 0, vf)
            bad = np.exp(-((t-4.68)/.12)**2)+.8*np.exp(-((t-11.3)/.2)**2)+(.9*(t-11.5) if t > 11.5 else 0); osd(f, t)
            if 5.9 < t < 8.8: cv2.rectangle(f, (300, 1320), (780, 1346), (235, 230, 220), 3); q = np.clip((t-5.7)/1.6, 0, 1); cv2.rectangle(f, (300, 1320), (300+int(480*q), 1346), (235, 230, 220), -1); text(f, "W", 250, 1290, vf, mid=False); text(f, "T", 800, 1290, vf, mid=False)
            return vhs(f, i, t, bad)
        if t < BLUE: g = rng.integers(0, 255, (H//6, W//6), np.uint8); return cv2.merge([cv2.resize(g, (W, H), interpolation=cv2.INTER_NEAREST)]*3)
        f = black(); f[:] = (16, 24, 168); text(f, "PLAY", 90, 190, vf, mid=False); q = t-BLUE
        text(f, "WHO'S HUNTING\nYOU TONIGHT?", W/2, 760, F("vt323", 170), (240, 240, 240), q > .35, line=.95); text(f, "HORROR WITH FRIENDS  ROBLOX", W/2, 1160, F("vt323", 78), (240, 240, 240), q > 1.0); return vhs(f, i, t)
    def sound(m):
        m.put(hiss(END1, .018), 0); m.clip("sw_lamp", .7, 11.5, 0, .05, dull=2200)
        for k in range(9): q = T(.55); m.put(low(rng.normal(size=len(q)), 1900)*np.sin(np.pi*q/.55)**2*(.5 if k % 2 else .32), .4+k*(1.05 if k < 5 else .75), .5+.06*k)
        q = T(1.6); m.put(np.sin(2*np.pi*240*q)*.03+np.sin(2*np.pi*480*q)*.015, 5.7); m.put(clean("idle"), 7.0, 1.); m.put(tell(), 8.7, 1.2); m.put(static(.2), 4.58, .7)
        for k in range(9): m.put(boom(.25, 120, 60), 9.55+k*.175, .3+.07*k)
        m.put(clean("double"), 10.2, 1.5); m.put(boom(1., 150, 34), 11.15, .9); m.put(static(.25), 11.2, 1.); m.put(static(1.), END1, .8); m.hush(BLUE, BLUE+.02); m.put(np.sin(2*np.pi*60*T(2.9))*.03+hiss(2.9, .01), BLUE)
    return END, draw, sound

# 4 ---- two screens at once
def split():
    v = Src(); END = 15.6; h = H//2-4; lab = F("anton", 50); mid = F("anton", 58)
    half = lambda f, y: f[int(np.clip(y, 0, H-h)):int(np.clip(y, 0, H-h))+h]
    def draw(t, i):
        f = black()
        if t < 7.0: a = half(bright(v("sw_run", 4.9, 11.9), 1.15), 330 if t < 4 else 420)
        elif t < 9.0: a = black()[:h]; text(a, "YOU WENT MISSING", W/2, 420, F("anton", 96), (226, 30, 34), ease((t-7.3)/.2)*(t > 7.3))
        elif t < 12.6: a = half(bright(v("sw_run", 11.85, 13.35, 2.4), 1.05), 500)
        else: a = black()[:h]
        b = half(bright(v("sw_run", 15.0, 22.4, 1.75), 1.08), 520) if t < 12.6 else black()[:h]
        f[:h] = a; f[H-h:] = b; cv2.rectangle(f, (0, H//2-5), (W, H//2+5), (240, 236, 226), -1)
        def tag(s, y, c): w = int(lab.getlength(s))+48; cv2.rectangle(f, (40, y), (40+w, y+74), c, -1); text(f, s, 64, y-10, lab, (250, 248, 242), mid=False)
        if t < 12.6:
            if t < 7 or t >= 9: tag("YOU" if t < 9 else "NOT YOU", 210, (38, 38, 42) if t < 9 else (190, 22, 26))
            tag("YOUR BEST FRIEND", H//2+34, (38, 38, 42))
            if t > 9.4: cv2.rectangle(f, (90, H-h+590), (W-90, H-h+720), (18, 18, 20), -1); text(f, "THERE YOU ARE! COME HERE!", W/2, H-h+590, F("anton", 76), (250, 248, 242), ease((t-9.4)/.12))
        else:
            f = black(); q = t-12.6
            if q > .5: logo(f, 640, 980, ease((q-.5)/.25)); text(f, "Don't trust the one who came back.", W/2, 1000, F("elite", 54), a=ease((q-1.1)/.3))
        return grain(f, i, .10)
    def sound(m):
        m.clip("sw_run", 4.9, 11.9, 0, .11, -.55); m.clip("sw_run", 15.0, 22.2, 0, .035, .7); m.clip("sw_run", 15.0, 20.0, 7.1, .05, .5); m.hush(7.0, 7.25); m.put(boom(1.2, 80, 34), 7.3, .5); m.drone(8.9, 12.6, .5, 1.9, 38); m.put(tell(), 9.2, 1.1); m.put(tell(), 10.6, 1.2); m.put(clean("idle"), 11.0, 1.1); m.put(clean("double"), 12.35, 1.2); m.hush(12.62, 13.1); m.put(boom(1.5, 70, 30), 13.1, .5)
    return END, draw, sound

# 5 ---- photographs on a table
def evidence():
    hand = F("rock-salt", 44); END = 17.0; wood = cv2.resize(rng.random((H//2, 24)).astype(np.float32), (W, H), interpolation=cv2.INTER_CUBIC)*.35+cv2.resize(rng.random((14, 60)).astype(np.float32), (W, H), interpolation=cv2.INTER_CUBIC)*.35; desk = np.clip(np.stack([52+58*wood, 34+40*wood, 22+28*wood], -1), 0, 255).astype(np.uint8); desk = mul(desk, vig(.95, .75))
    P = [("sw_skin", 1.6, 2.6, .34, "behind the house", -6), ("sw_skin", 4.6, 2.1, .52, "no blood. no bones.", 5), ("sw_skin", 6.4, 2.2, .66, "it was still warm", -3), ("sw_skin", 11.0, .52, .30, "that night", 4)]; TT = [.35, 2.6, 4.9, 7.6]
    def card(n, t, k, cy, s, dev=1.):
        pw, ph = 820, 1000; f = still(n, t, k); y = int(np.clip(cy*H-430, 0, H-960)); p = cv2.resize(f[y:y+int(860*W/740)] if y+int(860*W/740) <= H else f[H-int(860*W/740):], (740, 860)); p = cv2.convertScaleAbs(p, alpha=.95, beta=14); c = np.full((ph, pw, 3), (226, 220, 204), np.uint8); c = cv2.add(c, np.zeros_like(c)); c[40:860+40-60, 40:780] = p[:800]; im = c; w = hand.getlength(s); text_card(im, s, pw/2, 868); return im
    def text_card(c, s, x, y): im = Image.fromarray(c); d = ImageDraw.Draw(im); d.text((x-hand.getlength(s)/2, y), s, font=hand, fill=(30, 30, 62)); c[:] = np.array(im)
    C = [card(*p[:5]) for p in P]; last = C[3].copy(); im = Image.fromarray(last); d = ImageDraw.Draw(im); red = last.copy()
    for k in range(3): cv2.ellipse(red, (585+k*4, 545-k*3), (128+k*5, 205+k*4), 8+k*3, -20, 345, (196, 22, 26), 8, cv2.LINE_AA)
    def place(f, c, cx, cy, ang, z, sh=1.):
        h, w = c.shape[:2]; M = cv2.getRotationMatrix2D((w/2, h/2), ang, z); M[:, 2] += (cx-w/2, cy-h/2); m = cv2.warpAffine(np.full((h, w), 255, np.uint8), M, (W, H), flags=cv2.INTER_LINEAR); s = cv2.GaussianBlur(np.roll(np.roll(m, int(26*sh), 0), int(14*sh), 1), (0, 0), 16+20*sh); f = cv2.multiply(f, cv2.merge([255-(s*.7).astype(np.uint8)]*3), scale=1/255); q = cv2.merge([m]*3); return cv2.add(cv2.multiply(f, 255-q, scale=1/255), cv2.multiply(cv2.warpAffine(c, M, (W, H), flags=cv2.INTER_AREA if z < 1 else cv2.INTER_LINEAR), q, scale=1/255))
    back = np.full((1000, 820, 3), (206, 198, 178), np.uint8); text_card(back, "", 0, 0); bi = Image.fromarray(back); d = ImageDraw.Draw(bi); bh = F("rock-salt", 66)
    for k, l in enumerate(("who's hunting", "you tonight?")): d.text((410-bh.getlength(l)/2, 300+k*140), l, font=bh, fill=(150, 20, 24))
    rs = F("rock-salt", 34); l = "horror with friends, on Roblox"; d.text((410-rs.getlength(l)/2, 720), l, font=rs, fill=(40, 40, 60)); back = np.array(bi); pos = [(500, 700), (610, 1010), (470, 1180), (545, 900)]
    def draw(t, i):
        f = desk.copy(); drift = 1+.05*t/END
        for k in range(4):
            if t < TT[k]: continue
            q = ease((t-TT[k])/.22); c = C[k]
            if k == 3:
                dv = np.clip((t-TT[3]-.3)/2.6, 0, 1); c = C[3].copy(); p = c[40:840, 40:780].astype(np.float32); p = 26+(p-26)*dv; c[40:840, 40:780] = np.clip(p, 0, 255).astype(np.uint8)
                if t > 11.0: c = red if t > 11.45 else np.where((np.abs(red.astype(int)-last).sum(-1) > 40)[..., None] & ((np.arctan2(np.mgrid[0:1000, 0:820][0]-545, np.mgrid[0:1000, 0:820][1]-585)+np.pi) < 2*np.pi*(t-11.0)/.45)[..., None], red, last)
                if t > 13.4: s = abs(np.cos(np.pi*np.clip((t-13.4)/.5, 0, 1))); s = max(s, .02); c2 = c if t < 13.65 else back; g = cv2.resize(c2, (max(4, int(820*s)), 1000)); c = np.zeros_like(c); f = place(f, g, *pos[k], P[k][5]*(1-ease((t-13.4)/.5)), (1.12)*drift); continue
            f = place(f, c, *pos[k], P[k][5]+(1-q)*14, (1.02+(1-q)*.8)*drift, 1+(1-q)*2)
        lamp = 1-.12*(rng.random() < .04); f = cv2.convertScaleAbs(f, alpha=lamp)
        if 0 <= t < .35: f = cv2.convertScaleAbs(f, alpha=t/.35)
        return grain(f, i, .16)
    def sound(m):
        m.put(hiss(END, .004), 0); m.drone(.2, 13.3, .3, 1.5, 37)
        for k in TT: q = T(.2); m.put(low(rng.normal(size=len(q)), 2400)*np.exp(-q*38), k+.16, .9); m.put(boom(.4, 90, 50), k+.16, .35)
        m.put(tell(), 6.3, .7); m.put(clean("idle"), 9.2, 1.1); q = T(.45); m.put(low(rng.normal(size=len(q)), 5200)*(.4+.3*np.sin(2*np.pi*17*q)), 11.0, .5); m.put(clean("double"), 11.35, .55); m.put(tell(), 12.4, 1.2); q = T(.3); m.put(low(rng.normal(size=len(q)), 1800)*np.sin(np.pi*q/.3), 13.4, .6); m.put(boom(1.6, 80, 30), 13.75, .7)
    return END, draw, sound

# 6 ---- one take, no cut
def candles():
    v = Src(); s6 = F("im-fell-english", 88); OUTS = [1.66, 2.21, 3.60, 3.81, 5.75, 6.20, 8.14, 8.26]; END = 17.6; O = .55
    def draw(t, i):
        if t < 12.9: f = bright(v("candles", .55, 13.6), 1.3); f = mul(f, vig(.45, .85)); f = cv2.convertScaleAbs(f, alpha=1-ease((t-11.6)/1.2) if t > 11.6 else 1)
        else: f = black()
        text(f, "Count the candles.", W/2, 270, s6, a=min(ease(t/.02+.6), 1-np.clip((t-3.2)/.6, 0, 1)), glow=10)
        if t > 13.3: text(f, "How many are left?", W/2, 780, s6, a=ease((t-13.3)/.5)); logo(f, 1010, 760, ease((t-14.8)/.6))
        return grain(f, i, .16)
    def sound(m):
        m.clip("candles", .55, 12.4, 0, .03, dull=1600); m.drone(0, 11.9, .2, 2.0, 34); b = clean("bone")
        for o in OUTS: m.put(b, o-.1, .5+o*.06)
        for k in range(16): m.put(boom(.35, 75, 45), 1.4+k*.53, .10+.018*k)
        m.put(clean("soft"), 9.3, .75); m.hush(12.0, 13.2); m.put(b, 13.3, .8); m.put(clean("silbon"), 15.7, .5)
    return END, draw, sound

# 7 ---- close your eyes
def headphones():
    v = Src(); s = F("im-fell-english", 74); LIT = has("lighter"); W0 = 3.0; END = 20.5; loud, soft = clean("loud"), clean("soft"); env = lambda x: np.array([np.abs(x[int(k):int(k)+1470]).max() for k in range(0, len(x)-1470, 1470)])
    A, B = env(loud), env(soft)
    def side(x, p, dull=0):                                                  # p -1 left .. 1 right: the far ear hears it later, softer and duller
        x = x.mean(1) if x.ndim == 2 else x; d = int(abs(p)*.00065*SR); far = low(np.pad(x, (d, 0)), 1500)*(1-.72*abs(p)); near = np.pad(x, (0, d)); near = low(near, dull) if dull else near; return np.stack([near, far] if p < 0 else [far, near], 1)
    def wave(f, e, t, t0, x, col):
        k = int((t-t0)*30)
        if 0 <= k < len(e):
            for j in range(26):
                if k-j >= 0: a = 1-j/26; r = 40+j*15; cv2.ellipse(f, (x, 960), (r, r), 0, 0, 360, tuple(int(c*a*min(1, e[k-j]*2.2)) for c in col), 3, cv2.LINE_AA)
    def draw(t, i):
        f = black()
        if t < W0: q = min(1, ease(t/.02+.6)); c = (235, 230, 220); cv2.ellipse(f, (W//2, 800), (150, 160), 0, 180, 360, c, 16, cv2.LINE_AA); cv2.rectangle(f, (W//2-178, 790), (W//2-118, 910), c, -1); cv2.rectangle(f, (W//2+118, 790), (W//2+178, 910), c, -1); text(f, "Put your headphones on.", W/2, 1010, s); text(f, "Horror sounds better in the dark.", W/2, 1130, F("im-fell-english", 50), (150, 146, 138), ease((t-.8)/.4)); f = cv2.convertScaleAbs(f, alpha=1-ease((t-2.6)/.4) if t > 2.6 else 1)
        elif t < 8.4: wave(f, A, t, 3.3, 860, (235, 200, 120)); text(f, "When he sounds close,\nhe is far away.", W/2, 1330, s, a=ease((t-3.9)/.4)*(1-np.clip((t-7.6)/.6, 0, 1)), line=1.25)
        elif t < 13.6: wave(f, B, t, 9.3, 215, (150, 170, 235)); text(f, "Now he sounds far away.", W/2, 1330, s, (244, 60, 50), a=ease((t-10.2)/.4)*(1-np.clip((t-13.0)/.5, 0, 1)))
        elif t < 17.6: f = bright(v("lighter", 8.95, 13.3, .84) if LIT else v("es_turn", 14.62, 16.9, 1.7), 1.35) if t > 13.95 else f
        elif t > 18.0: logo(f, 800, 980, ease((t-18.0)/.5))
        return f
    def sound(m):
        m.put(hiss(17.4, .0022), 0); m.put(side(loud, .55), 3.3, 1.0); step = lambda: low(rng.normal(size=5000), 420)*np.exp(-np.arange(5000)/900)
        for k in range(9): m.put(side(step(), -.9+.2*k), 7.7+k*.27, 1.5+.1*k)
        m.put(side(soft, -.95), 9.3, .55); q = T(1.5); br = low(rng.normal(size=len(q)), 1700)*np.sin(np.pi*q/1.5)**2
        m.put(side(br, -1), 11.9, .55); m.put(side(br[::-1], -1), 12.75, .5); q = T(.12); m.put(rng.normal(size=len(q))*np.exp(-q*60), 13.85, .5); m.drone(13.95, 17.4, .5, 2.2, 36); m.put(clean("bone"), 15.0, .9); m.put(clean("silbon"), 16.6, 2.0); m.put(boom(1., 140, 30), 17.3, .8); m.hush(17.65, 18.0); m.put(boom(1.6, 70, 28), 18.0, .4)
    return END, draw, sound

# 8 ---- the cameras of the village
def cctv():
    v = Src(); o = F("vt323", 62); END = 21.4; SH = [("cctv", .55, 5.25, "CAM 01  RADIO SHOP", 13, 40), ("cctv", 5.75, 10.7, "CAM 02  CHAPEL ROAD", 14, 22), ("cctv", 11.0, 19.9, "CAM 03  SQUARE", 15, 3)]; ST = [0, 4.7, 9.65]; Z = 18.4; hold = {"f": black(), "n": -1}
    k1 = np.float32([[W*1.05, 0, W/2], [0, W*1.05, H/2], [0, 0, 1]]); mp = cv2.initUndistortRectifyMap(k1, np.float32([.10, .02, 0, 0]), None, np.float32([[W*.93, 0, W/2], [0, W*.93, H/2], [0, 0, 1]]), (W, H), cv2.CV_32FC1)
    def cam(f, t, i, name, hh, mm, s0):
        f = cv2.cvtColor(cv2.cvtColor(f, cv2.COLOR_RGB2GRAY), cv2.COLOR_GRAY2RGB); f = bright(f, 1.45); f = cv2.resize(cv2.resize(f, (432, 768), interpolation=cv2.INTER_AREA), (W, H), interpolation=cv2.INTER_LINEAR); f = cv2.remap(f, *mp, cv2.INTER_LINEAR); f = cv2.multiply(f, np.full_like(f, (214, 244, 222)), scale=1/255); f = mul(f, vig(.55, .82)); f = grain(f, int(t*12), .42); f[::3] = cv2.convertScaleAbs(f[::3], alpha=.86)
        text(f, name, 70, 190, o, (230, 240, 230), mid=False, glow=4); s = int(t)+s0; text(f, f"14-06-1974  0{2}:{mm:02d}:{s % 60:02d}", 70, 250, o, (230, 240, 230), mid=False, glow=4); return f
    def draw(t, i):
        n = int(t*12)                                                        # twelve pictures a second
        if t < Z+.0:
            k = max(j for j in range(3) if t >= ST[j]); c = SH[k]; g = v(c[0], c[1], c[2]); jump = t-ST[k] < .14 and k
            if n != hold["n"] or jump: hold["f"] = cam(g, t, i, c[3], 2, c[4], c[5]); hold["n"] = n
            f = hold["f"]
            if jump: f = np.roll(cv2.convertScaleAbs(f, alpha=1.3, beta=30), int(rng.integers(100, 900)), 0)
            if k == 2 and 16.6 < t < 16.75 or 17.5 < t < 17.62: f = np.roll(f, 300, 0)
            if k == 2 and t > 17.62: q = min(3, int((t-17.62)/.22)); f = push(f, (1.5, 2.3, 3.4, 4.8)[q], -150*(q+1)*.55, 0, cy=H*.37)
            return f.copy()
        f = black()
        if t < Z+1.1: f[:] = (10, 14, 12); text(f, "CAM 03\nSIGNAL LOST", W/2, 820, F("vt323", 120), (230, 240, 230), int(t*4) % 4 != 3); return grain(f, i, .3)
        f[:] = (10, 14, 12); text(f, "WHO'S HUNTING\nYOU TONIGHT?", W/2, 740, F("vt323", 170), (230, 240, 230), line=.95); text(f, "HORROR WITH FRIENDS  ROBLOX", W/2, 1130, F("vt323", 74), (230, 240, 230), t > Z+1.7); return grain(f, i, .3)
    def sound(m):
        q = T(Z); m.put(np.sin(2*np.pi*60*q)*.018+np.sin(2*np.pi*120*q)*.012, 0); m.put(low(hiss(Z, .05), 2400), 0)
        for s in ST[1:]: m.put(static(.13), s, .8)
        for j in range(8): m.put(boom(.2, 130, 70), .45+j*.2, .18); 
        for j in range(5): m.put(boom(.3, 80, 45), 2.4+j*.42, .28); m.put(boom(.3, 80, 45), 7.0+j*.42, .34)
        m.put(clean("soft"), 10.6, .30); m.drone(9.7, 17.5, .1, 1.6, 36)
        for j in range(9): m.put(boom(.3, 80, 45), 11.9+j*.5, .22+.02*j)
        for s in (16.6, 17.5, 17.62, 17.84, 18.06): m.put(static(.1), s, .7)
        m.put(clean("silbon"), 17.75, 1.8); m.put(static(.25), Z-.1, 1.1); m.hush(Z+.16, Z+.2); m.put(np.sin(2*np.pi*1000*T(.9))*.03, Z+.2)
    return END, draw, sound

# 9 ---- a trail camera on a tree
def trail():
    LIVE = has("trail"); ib = F("vt323", 58); mono = lambda f, k: bright(cv2.cvtColor(cv2.cvtColor(f, cv2.COLOR_RGB2GRAY), cv2.COLOR_GRAY2RGB), k)
    S = [("trail", 1.2, "11:42 PM", 1.6, 1), ("trail", 2.9, "11:43 PM", 1.1, 1), ("trail", 5.9, "11:43 PM", 1.7, 1), ("trail", 8.8, "12:17 AM", 1.4, 1), ("trail", 11.2, "12:17 AM", 1.7, 1), ("trail", 13.2, "12:18 AM", 1.7, 1), ("trail", 15.6, "12:18 AM", 1.2, 1), ("trail", 18.2, "03:30 AM", 1.2, 1), ("trail", 18.2, "03:30 AM", .7, 2.7), ("dark", 23.4, "03:30 AM", .5, 1.9)]
    P = [mono(still(n, t), 1.45) for n, t, _, _, _ in S]; at = [0]
    for s in S: at.append(at[-1]+s[3])
    C = at[-1]; END = C+3.4; V9 = vig(.75, .75)
    def bar(f, clock, k):
        f[1500:1610] = (6, 6, 6); text(f, f"{clock}   -31F   MOTION {k:04d}", 60, 1520, ib, (238, 238, 238), mid=False); cv2.circle(f, (985, 1555), 22, (238, 238, 238), -1, cv2.LINE_AA); cv2.circle(f, (995, 1550), 20, (6, 6, 6), -1, cv2.LINE_AA)
    def draw(t, i):
        if t < C:
            k = max(j for j in range(len(S)) if t >= at[j]); d = t-at[k]
            if d < .10: return np.full((H, W, 3), 235 if d < .035 else 0, np.uint8)
            z = S[k][4]; f = mul(push(P[k], 1.05*z, (-.13*W if S[k][0] == "trail" else 0)*(z > 1)*z, 0, cy=H*(.42 if z > 1 else .5)), V9); f = grain(f, k, .45); bar(f, S[k][2], 211+k); return f
        f = black(); q = t-C
        if q > .5: text(f, "CARD FULL" if q < 1.3 else "WHO'S HUNTING\nYOU TONIGHT?", W/2, 850 if q < 1.3 else 740, F("vt323", 130 if q < 1.3 else 170), (238, 238, 238), line=.95)
        if q > 1.9: text(f, "HORROR WITH FRIENDS  ROBLOX", W/2, 1130, F("vt323", 74), (238, 238, 238))
        return f
    def sound(m):
        m.clip("dark", 1.0, 1.0+min(C, 23), 0, .045, dull=1100)
        for k, a in enumerate(at[:-1]): m.put(shutter(), a, .9+.05*k); m.put(np.sin(2*np.pi*3100*T(.03))*.1, a+.06)
        m.put(clean("clara"), at[1]+.3, .45, .5); m.put(clean("frank"), at[3]+.3, .5, -.5); m.put(clean("clara"), at[6]+.2, .75, -.2); m.drone(at[3], C, .1, 1.9, 38); m.put(clean("wendigo"), at[-2]-.1, 1.4); m.put(boom(1., 140, 30), at[-2], .8); m.hush(C+.02, C+.5); m.put(np.sin(2*np.pi*880*T(.12))*.12, C+.5)
    return END, draw, sound

# 10 --- the trailer
def trailer():
    v = Src(); B = .5; big = F("anton", 170)
    SEG = [("roll", 2.2, 4.2, 1.05), ("T", "EVERY NIGHT", 1.), ("hunt1", 16.0, 17.5, 1.3), ("T", "ONE OF YOU", 1.), ("roll", 6.3, 8.8, 1.05), ("T", "BECOMES\nTHE MONSTER", 1.), ("run1", 9.0, 10.5, 1.25), ("hunt2", 5.0, 6.0, 1.5), ("hunt1", 23.4, 24.9, 1.25), ("T", "EVERYONE\nELSE", .75), ("run1", 3.7, 4.7, 1.2), ("run2", 3.6, 4.35, 1.1), ("hunt2", 12.6, 13.35, 1.5), ("T", "RUNS", .75),
           ("run2", 6.35, 6.85, 1.), ("run1", 9.2, 9.7, 1.25), ("hunt1", 24.4, 24.9, 1.25), ("candles", 7.7, 8.2, 1.4), ("dark1", 14.6, 15.1, 1.), ("run2", 10.3, 10.8, 1.1), ("hunt1", 25.4, 25.75, 1.2), ("run2", 7.0, 7.35, 1.), ("dark1", 18.7, 19.05, 1.1), ("run2", 10.75, 11.1, 1.1), ("T", "", .75), ("run2", 11.6, 12.85, 1.2)]
    at, S = 0., []
    for s in SEG: S.append(at); at += s[2] if s[0] == "T" else s[2]-s[1]
    C = at; END = C+4.6; emb = rng.random((90, 5))
    def metal(f, s, y, q, size=170):
        fo = F("anton", size); g = black(); text(g, s, W/2, y, fo, (255, 255, 255), line=1.12); m = g[..., 0].astype(np.float32)/255; sweep = np.exp(-(((xx+yy*.35)-(-200+q*2100))/130)**2); base = 120+90*np.sin(yy/size*3.1); col = np.stack([base+sweep*150, base*.97+sweep*150, base*.92+sweep*140], -1); gl = cv2.GaussianBlur(m, (0, 0), 22); f[:] = np.clip(f*(1-m[..., None])+col*m[..., None]+gl[..., None]*np.array([70, 8, 8]), 0, 255).astype(np.uint8)
    def draw(t, i):
        if t < C:
            k = max(j for j in range(len(SEG)) if S[j] <= t+1e-6); s = SEG[k]; d = t-S[k]
            if s[0] == "T": f = black(); s[1] and metal(f, s[1], 860-95*(s[1].count("\n")), d/s[2]); return push(f, 1+.06*d)
            f = bright(v(*s[:3], key=k), s[3]); q = d/(s[2]-s[1]); f = push(f, 1.03+.08*q); f = cv2.convertScaleAbs(f, alpha=1+1.6*np.exp(-d*22)); f = mul(f, VIG); f[:150] = 0; f[H-150:] = 0
            if k == len(SEG)-1: f = cv2.convertScaleAbs(f, alpha=1-ease((q-.75)/.25) if q > .75 else 1)
            return grain(f, i, .14)
        q = t-C; f = black()
        if q > .4:
            for a, b, c, e, g in emb: x = (a*W+60*np.sin(q*2*c+e*6)) % W; y = (b*H-q*(90+260*c)) % H; cv2.circle(f, (int(x), int(y)), 2+int(3*g), (int(255*(.4+.6*e)), int(90*e), 14), -1, cv2.LINE_AA)
            f = cv2.addWeighted(f, 1, cv2.GaussianBlur(f, (0, 0), 7), 1.4, 0); logo(f, 700, 1010, ease((q-.4)/.12)); f = push(f, 1+.35*np.exp(-(q-.4)*9))
            if q > 1.3: text(f, "3 TO 8 PLAYERS", W/2, 1080, F("anton", 74), (235, 230, 220), ease((q-1.3)/.2))
            if q > 1.8: text(f, "PLAY WITH YOUR FRIENDS ON ROBLOX", W/2, 1190, F("anton", 58), (226, 30, 34), ease((q-1.8)/.2))
        return f
    def sound(m):
        for k, s in enumerate(SEG):
            if s[0] == "T": m.put(braam(1.9, 43 if k < 9 else 46), S[k], .75 if s[1] else 0); m.put(boom(1.3, 110, 30), S[k], .55 if s[1] else 0)
            else: m.clip(*s[:3], S[k], .085, fade=.05); m.put(boom(.8, 120, 38), S[k], .4)
        a = S[14]; b = S[-2]
        for j in range(int((b-a)/.25)): m.put(boom(.3, 160, 60), a+j*.25, .3+.02*j); q = T(.05); m.put(rng.normal(size=len(q))*np.exp(-q*90), a+j*.25+.125, .22)
        m.put(riser(b-a), a, .7); m.hush(b+.03, S[-1]-.05); m.put(clean("silbon"), S[-1]+.1, 1.6); m.put(braam(3.5, 36), C+.4, 1.0); m.put(boom(2.4, 120, 26), C+.4, .9); m.put(clean("soft"), C+1.6, .35)
    return END, draw, sound

ALL = dict(grandma=grandma, lineup=lineup, tape=tape, split=split, evidence=evidence, candles=candles, headphones=headphones, cctv=cctv, trail=trail, trailer=trailer)
NAMES = {"grandma": "01-grandma-home-movie", "lineup": "02-lineup-five-seconds", "tape": "03-camcorder-tape", "split": "04-split-screen", "evidence": "05-evidence-photos", "candles": "06-count-the-candles", "headphones": "07-headphones", "cctv": "08-security-cameras", "trail": "09-trail-camera", "trailer": "10-trailer"}
def render(k):
    END, draw, sound = ALL[k](); name = NAMES[k]
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-vf", "scale=out_color_matrix=bt709:out_range=tv", "-c:v", "libx264", "-preset", "veryfast", "-crf", "19", "-maxrate", "14M", "-bufsize", "24M", "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", f"{OUT}/{name}.tmp.mp4"], stdin=subprocess.PIPE)
    for i in range(round(END*FPS)): p.stdin.write(np.ascontiguousarray(draw(i/FPS+1e-4, i)).tobytes())
    p.stdin.close(); assert p.wait() == 0
    m = Mix(END); sound(m); x = np.tanh(m.m*1.1); f = int(.35*SR); x[-f:] *= np.linspace(1, 0, f)[:, None]; (np.clip(x, -1, 1)*30000).astype("<i2").tofile(f"{OUT}/{name}.raw")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{OUT}/{name}.tmp.mp4", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", f"{OUT}/{name}.raw", "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-af", "volume=2dB,alimiter=limit=0.62:level=false", "-ar", "48000", "-c:a", "aac", "-b:a", "224k", "-shortest", "-movflags", "+faststart", f"{OUT}/{name}.mp4"], check=True)
    os.remove(f"{OUT}/{name}.raw"); os.remove(f"{OUT}/{name}.tmp.mp4"); print(name, "%.1f s" % END, flush=True)
if __name__ == "__main__":
    for k in (list(ALL) if ten.WHICH == "all" else ten.WHICH.split(",")): render(k)
