"""Paints the skin straight into its texture: python3 skin.py OUT. No baking: the picture is laid out in studs."""
import sys, numpy as np, cv2, worm
W, H = 2048, 4096; OUT = sys.argv[1]; rng = np.random.default_rng(7)
s = (np.arange(H)+.5)/H*(worm.LIN+worm.OUT)-worm.LIN; th = (np.arange(W)+.5)/W*2*np.pi
fy, fx = np.fft.fftfreq(H, (worm.LIN+worm.OUT)/H)[:, None], np.fft.rfftfreq(W, 2*np.pi*worm.R/W)[None]
def noise(along, around, soft=1.6):              # sizes in studs
    f = np.fft.rfft2(rng.standard_normal((H, W)).astype(np.float32)); k = np.hypot(fy*along, fx*around)
    n = np.fft.irfft2(f*np.exp(-k**2)*(k > 0)/(.35+k)**soft, s=(H, W)); return (n/n.std()).astype(np.float32)
step = lambda x, a, b: (lambda t: t*t*(3-2*t))(np.clip((x-a)/(b-a), 0, 1))
S = s[:, None]+noise(1.2, 1.6)*.035+noise(.3, .6)*.012; S = S.astype(np.float32)
g = worm.GROOVES; i = np.clip(np.searchsorted(g, S), 1, len(g)-1); a, b = g[i-1], g[i]; mid = np.clip((S-a)/(b-a), 0, 1)
ring = np.sqrt(np.clip(1-(2*mid-1)**2, 0, 1)).astype(np.float32); cut = np.exp(-(np.minimum(abs(S-a), abs(S-b))/.035)**2).astype(np.float32)
cord = noise(.55, .045); fine = noise(.05, .16); pore = noise(.035, .035); big = noise(3.2, 2.4); mott = noise(.7, .6); cross = noise(.045, .5)
T = th[None]; pale = step(-s[:, None]+noise(.3, .25)*.05, -.02, .22).astype(np.float32)
pl = worm.pleat(T+noise(1.6, 1.4)*.018)/1.35
slack = step(noise(.9, 1.6), -.4, 1.4); wr = noise(.07, .8)
h_skin = ring*.085-cut*.05+cord*.0012*ring+wr*.0030*slack+fine*.0022+pore*.0011+mott*.006
lip = np.exp(-(np.clip(s, 0, None)/1.1)**2)[:, None]; h_skin = h_skin*(1-lip*.6)+lip*(.05*pl+.012*noise(.5, .05))
soft = noise(.35, .22); h_in = .035*pl+.014*soft+.006*noise(.13, .10)+.0012*pore
high = (h_skin*(1-pale)+h_in*pale).astype(np.float32)
px, py = 2*np.pi*worm.R/W, (worm.LIN+worm.OUT)/H
occ = np.clip((cv2.GaussianBlur(high, (0, 0), 14)-high)*(20-12*pale), 0, 1)
gx = (np.roll(high, -1, 1)-np.roll(high, 1, 1))/(2*px); gy = np.gradient(high, axis=0)/py
c = lambda *v: np.array(v, np.float32)[None, None]/255
blot = step(big+mott*.35, .95, 1.35)[..., None]; streak = step(cord, .3, 2.2)[..., None]
col = c(104, 16, 20)*(1+.13*mott[..., None]+.02*cord[..., None]); col = col*(1-streak*.13)+c(140, 40, 40)*streak*.13
col = col*(1-blot*.80)+c(30, 9, 13)*blot*.80
col *= 1-.62*occ[..., None]*(1-pale[..., None]*.3)
sand = np.clip(cut*step(mott+noise(.12, .5)*.6, -.5, 1.2)*1.1+step(noise(1.5, 1.2)+pore*.25, 1.5, 2.4)*(1-ring)*.7, 0, 1)*(s[:, None] > .9)
col = col*(1-.72*sand[..., None])+c(196, 166, 128)*(1+.06*pore[..., None])*.72*sand[..., None]
inn = c(206, 184, 168)*(1+.05*mott[..., None]+.03*soft[..., None]); deep = np.clip(-pl*.5+.25+occ*.6, 0, 1)[..., None]
inn = inn*(1-deep*.7)+c(142, 62, 64)*deep*.7; vein = step(abs(noise(.9, .3)), .10, .0)[..., None]; inn = inn*(1-.42*vein)+c(112, 40, 62)*.42*vein
throat = step(-s, 3.6, 5.6)[:, None, None]; inn *= 1-.85*throat
col = col*(1-pale[..., None])+inn*pale[..., None]
rough = np.clip((.50+.10*occ+.05*mott-.05*ring)*(1-pale)+.27*pale+.4*sand, .2, 1)
n = np.stack([-gx, -gy, np.ones_like(gx)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
big8 = lambda x: (np.clip(x, 0, 1)*255+.5).astype(np.uint8)
for name, cut_ in (("Front", slice(0, 2048)), ("Back", slice(2048, 4096))):   # row 0 is the throat, so v grows upwards: flip
    cv2.imwrite(f"{OUT}/{name}_color.png", big8(col[cut_][::-1, :, ::-1])); cv2.imwrite(f"{OUT}/{name}_rough.png", big8(rough[cut_][::-1]))
    cv2.imwrite(f"{OUT}/{name}_normal.png", big8(n[cut_][::-1, :, ::-1]*.5+.5))
