"""The Death Worm's body: a skin wrapped round a line. One unit is one stud.
s = studs from the lip along the skin: 0 the lip, below 0 the pale lining, 27 the far end.
mesh(e, points, line) gives the parts for a mouth e (0 shut .. 1 turned inside out)."""
import numpy as np
R, LIN, OUT, ANCHOR = 2.25, 6.0, 27.0, 8.0      # radius, lining, outside, where the front end starts
AROUND, FANS, HORNS = 48, 16, 12
rng = np.random.default_rng(1925)
def rings():                                     # where the grooves are: never evenly spaced
    q, out = 0.5, []
    while q < OUT - .5:
        out.append(q); q += rng.uniform(.30, .56) * (1 + .25*np.sin(q*.55))
    return np.array(out)
GROOVES = rings()
def smooth(p, n=400):                            # a soft line through points, evenly stepped
    p = np.array(p, float); q = np.vstack([2*p[0]-p[1], p, 2*p[-1]-p[-2]]); o = []
    for i in range(1, len(q)-2):
        t = np.linspace(0, 1, 60, endpoint=False)[:, None]; a, b, c, d = q[i-1:i+3]
        o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t**2+(3*b-a-3*c+d)*t**3))
    o = np.vstack(o+[p[-1:]]); l = np.r_[0, np.cumsum(np.hypot(*np.diff(o, axis=0).T))]
    u = np.linspace(0, l[-1], n); return np.c_[np.interp(u, l, o[:, 0]), np.interp(u, l, o[:, 1])]
dome = [(R*np.cos(a)**.8 if a < 1.57 else .1, 4.55+2.15*np.sin(a)) for a in np.linspace(0, np.pi/2, 9)]
dome[-1] = (.10, 6.62)
SHAPES = {0.: ([(R, 0), (R, 2.3)]+dome, [(.10, 6.62), (.16, 6.1), (.5, 5.2), (.75, 3.8), (.75, 2.2), (.6, .7)]),
 .5: ([(R, 0), (R, 3.6), (2.18, 5.4), (1.95, 6.8), (1.85, 7.2)], [(1.85, 7.2), (2.1, 7.6), (2.0, 8.2), (1.45, 8.5), (.85, 7.9), (.6, 6.4), (.5, 4.4)]),
 1.: ([(R, 0), (R, 3.6), (2.3, 5.2), (2.3, 6.2), (2.2, 6.6)], [(2.2, 6.6), (3.0, 6.25), (3.55, 6.9), (3.4, 7.9), (2.6, 8.6), (1.6, 8.1), (.95, 6.7), (.55, 4.8)])}
SHAPES = {k: (smooth(a), smooth(b)) for k, (a, b) in SHAPES.items()}
def front(e):
    ks = sorted(SHAPES); i = 0 if e <= .5 else 1; t = np.clip((e-ks[i])*2, 0, 1)
    return [SHAPES[ks[i]][j]*(1-t)+SHAPES[ks[i+1]][j]*t for j in (0, 1)]
def outline(s, e):                               # skin place -> (radius, along the body from the anchor)
    s = np.asarray(s, float); o, l = front(e); r, z = np.empty_like(s), np.empty_like(s)
    u = np.linspace(0, 1, 400); m = s < 0
    for k, a in ((0, r), (1, z)): a[m] = np.interp(-s[m]/LIN, u, l[:, k])
    m = (s >= 0) & (s <= ANCHOR)
    for k, a in ((0, r), (1, z)): a[m] = np.interp(1-s[m]/ANCHOR, u, o[:, k])
    m = s > ANCHOR; end = OUT-3.4                # the far end is a blunt dome too
    d = np.clip((s[m]-end)/3.4, 0, 1)*np.pi/2
    r[m] = np.maximum(R*np.cos(d)**.75*(1-.08*np.clip((s[m]-ANCHOR)/15, 0, 1)), .02)
    z[m] = -(np.minimum(s[m], end)-ANCHOR)-2.15*np.sin(d); return r, z
def pleat(th): a = th*FANS+.55*np.sin(th*3+1)+.4*np.sin(th*2); return np.cos(a)-.35*np.cos(2*a)
def groove(s): return np.exp(-(np.min(np.abs(np.asarray(s)[..., None]-GROOVES), -1)/.07)**2)
def squeeze(s, beat): return 1+.07*np.sin(s*.62+beat)*np.clip(np.minimum(s-5, OUT-4-s)/3, 0, 1)
class Line:                                      # the body's own bend: points, evenly stepped, with a frame
    def __init__(self, p, up=(0, 0, 1)):
        p = np.array(p, float); xy = np.array([smooth(np.c_[np.linspace(0, 1, len(p))*30, p[:, k]], 900)[:, 1] for k in range(3)]).T if False else self.curve(p)
        l = np.r_[0, np.cumsum(np.linalg.norm(np.diff(xy, axis=0), axis=1))]; self.long = l[-1]
        self.u = np.linspace(0, self.long, 900); self.p = np.c_[[np.interp(self.u, l, xy[:, k]) for k in range(3)]].T
        t = np.gradient(self.p, axis=0); self.t = t/np.linalg.norm(t, axis=1)[:, None]
        n = np.cross(up, self.t[0]); n = n/np.linalg.norm(n) if np.linalg.norm(n) > .1 else np.array([1., 0, 0]); N = []
        for v in self.t: n = n-v*(n@v); n /= np.linalg.norm(n); N.append(n)
        self.n = np.array(N); self.b = np.cross(self.t, self.n)
    @staticmethod
    def curve(p):
        q = np.vstack([2*p[0]-p[1], p, 2*p[-1]-p[-2]]); o = []
        for i in range(1, len(q)-2):
            t = np.linspace(0, 1, 80, endpoint=False)[:, None]; a, b, c, d = q[i-1:i+3]
            o.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t**2+(3*b-a-3*c+d)*t**3))
        return np.vstack(o+[p[-1:]])
    def at(self, x):                             # x = studs from the far end; past the tip it goes straight on
        c = np.clip(x, 0, self.long); g = lambda a: np.c_[[np.interp(c, self.u, a[:, k]) for k in range(3)]].T
        p, t, n = g(self.p), g(self.t), g(self.n); t /= np.linalg.norm(t, axis=1)[:, None]; n /= np.linalg.norm(n, axis=1)[:, None]
        return p+t*(x-c)[:, None], t, n, np.cross(t, n)
BACK = OUT-3.4-ANCHOR+2.15                       # anchor to the far end
LONG = BACK+6.7                                  # shut, end to end
def rows():                                      # rows of points: one in each groove, two on each ring
    g = GROOVES; inside = np.linspace(-LIN, -.12, 26); o = [0., .08, .2, .34]
    for a, b in zip(g[:-1], g[1:]): o += [a, a+(b-a)*.28, a+(b-a)*.72]
    o += [g[-1], OUT-.3, OUT-.12, OUT]; return np.sort(np.r_[inside, o, (OUT-LIN)/2])
ROWS = rows()
def mesh(e=0., raise_=0., line=None, beat=0.):
    line = line or Line([(0, y, 0) for y in np.linspace(0, LONG, 6)])
    th = np.linspace(0, 2*np.pi, AROUND+1); s = ROWS; r, z = outline(s, e)
    r = r*squeeze(s, beat); r = r-np.where(s > 0, groove(s)*.085*np.minimum(1, r/1.2), 0)
    rr = np.repeat(r[:, None], AROUND+1, 1)
    deep = np.clip(-s/.8, 0, 1)*np.minimum(1, r/1.2)*(.06+.16*e)       # the pleats of the lining
    pucker = np.where(s >= 0, np.exp(-(s/.8)**2)*.05*(1-e), 0)
    rr = rr+(deep+pucker)[:, None]*np.cos(th*FANS)[None]
    # no two pleats alike, and the open mouth sags: a perfect flower looks like a shell
    wild = 1+.45*np.sin(th*3+.7)+.35*np.sin(th*5+2.1); rr = r[:, None]+(deep+pucker)[:, None]*pleat(th)[None]*wild
    rr = rr*(1+e*np.clip(-s/1.5, 0, 1)[:, None]*(.07*np.cos(2*th+.4)+.05*np.sin(3*th+1)))
    p, t, n, b = line.at(BACK+z); lean = e*np.clip(-s/1.2, 0, 1)*np.clip(r-1, 0, 2); push = (lean[:, None]*(.16*np.sin(th*2+1.1)+.13*np.sin(th*5+.3)))[..., None]*t[:, None]
    P = push+p[:, None]+rr[..., None]*(np.cos(th)[None, :, None]*n[:, None]+np.sin(th)[None, :, None]*b[:, None])
    uv = np.stack(np.broadcast_arrays(th[None]/(2*np.pi), ((s+LIN)/(LIN+OUT))[:, None]), -1)
    i = np.arange(len(s)-1)[:, None]*(AROUND+1)+np.arange(AROUND)[None]; F = np.stack([i, i+1, i+AROUND+2, i+AROUND+1], -1).reshape(-1, 4)
    split = np.searchsorted(s, (OUT-LIN)/2); row = np.repeat(np.arange(len(s)-1), AROUND)
    skin = dict(P=P.reshape(-1, 3), F=F, uv=uv.reshape(-1, 2), back=row >= split)
    # the points: lie flat towards the tail, stand up like a fence
    HP, HF = [], []; rs, zs = outline(np.array([3.5]), e); hp, ht, hn, hb = [v[0] for v in line.at(BACK+zs)]
    for k in range(HORNS):
        a = 2*np.pi*(k+.5)/HORNS; out = np.cos(a)*hn+np.sin(a)*hb; side = np.cross(ht, out); long = 1.75*(1+.12*np.sin(k*2.4))
        up = np.clip(raise_*1.5-k%3*.12, 0, 1); base = hp+out*(rs[0]-.02); ang0 = .20+1.75*up; o = len(HP)
        q = base.copy(); steps = 7
        for j in range(steps+1):
            f = j/steps; ang = ang0-(.17+.5*up)*f; d = -ht*np.cos(ang)+out*np.sin(ang); nn = ht*np.sin(ang)+out*np.cos(ang)
            w = .30*(1-f)**.62+.035; h = .17*(1-f)**.7+.03
            sink = -.38*(out*.8-ht*.6*(1-up)) if j == 0 else 0  # the root goes into the skin
            for m in range(8):
                c = 2*np.pi*m/8; HP.append(q+sink+side*np.cos(c)*w+nn*np.sin(c)*h)
            q = q+d*long/steps
        for j in range(steps):
            for m in range(8): HF.append([o+j*8+m, o+j*8+(m+1)%8, o+j*8+8+(m+1)%8, o+j*8+8+m])
        HF.append([o+steps*8+m for m in range(8)])
    # small hooks on the pleats, bent back towards the throat
    G = P; KP, KF = [], []; hs = np.array([-.9, -1.5, -2.1, -2.7, -3.3, -3.9]); r0, z0 = outline(hs, e); r1, z1 = outline(hs-.12, e)
    for j in range(len(hs)):
        for k in range(FANS):
            if (k+j) % 2: continue
            c = int(np.argmin(np.abs((th[:-1]*FANS+.55*np.sin(th[:-1]*3+1)+.4*np.sin(th[:-1]*2))-2*np.pi*(k+.1)))); i = int(np.argmin(abs(s-hs[j])))
            q = G[i, c]; down = G[i-2, c]-q; down /= np.linalg.norm(down); side = G[i, (c+1) % AROUND]-G[i, c-1]; side /= np.linalg.norm(side)
            nn = np.cross(side, down); nn /= np.linalg.norm(nn)
            c0 = q-nn*.04; o = len(KP); g = .52*(.3+.7*e)
            for f, w in ((0, .10), (.55, .062), (1, .008)):
                c = c0+nn*g*(f-.25*f*f)+down*g*.75*f*f
                for m in range(5): KP.append(c+side*np.cos(m*1.2566)*w+down*np.sin(m*1.2566)*w)
            for q in range(2):
                for m in range(5): KF.append([o+q*5+m, o+q*5+(m+1)%5, o+q*5+5+(m+1)%5, o+q*5+5+m])
    return skin, dict(P=np.array(HP), F=HF), dict(P=np.array(KP), F=KF)
if __name__ == "__main__":
    k, h, c = mesh(1, 1); print("long", LONG, "triangles", len(k["F"])*2, len(h["F"])*2, len(c["F"])*2)
