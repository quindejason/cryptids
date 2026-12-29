"""Paints the drowned one. paint.py OUT Face | Skin | Eel. Head, eye, teeth and body begin with the free one's own painting (skinwalker/paint.py) and are then left in the
water. Eel is drawn flat: the skin of the eels that slide (it repeats every body.STEP), water weed, rust. <Sheet>_glow.png: where the picture shines by itself."""
import sys, os
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from body import S, V, along
from sculpt import fbm, noise, ridged, spline
from look import load, save_glow
import project
own = load("skinwalker", "paint")
FREE = {"Face": ["Head", "Eyes", "Teeth"], "Skin": ["Body"]}
RAMP = np.array([[.004, .010, .016], [.006, .060, .110], [.020, .300, .460], [.120, .780, .900], [.760, 1.0, 1.0]])                     # cold light, from its last trace to its middle
def cold(t): t = np.clip(t, 0, 1) * (len(RAMP) - 1); i = np.minimum(t.astype(int), len(RAMP) - 2); return RAMP[i] + (RAMP[i + 1] - RAMP[i]) * (t - i)[:, None]
def over(c, k, d): k = np.reshape(np.clip(k, 0, 1), (-1, 1)); return c * (1 - k) + np.asarray(d) * k
RUST, SLIME, WEED = np.array([.150, .058, .022]), np.array([.030, .052, .018]), np.array([.020, .034, .012])


def skin_of(s, a, o=0):
    """an eel: s along it in steps of body.STEP, a round it (0 = its back, .5 = its belly). Black, with a net of olive, a pale belly and faint spots down either side. The light is behind them, in his chest, so that from
    far away you see eels and not a string of fairy lights (29 Dec 2026)"""
    side = np.abs((a + .5) % 1 - .5) * 2; k = s % 1; c2, s2 = np.cos(k * 2 * np.pi), np.sin(k * 2 * np.pi)                                                             # goes round once a step, so it meets itself
    q = (c2 * .8 + o, s2 * .8, side * 2.2); net = ridged(q[0] * 3.2, q[1] * 3.2, q[2] * 3.2, 801, 2); fine = noise(q[0] * 11, q[1] * 11, q[2] * 11, 802)
    c = np.array([.020, .026, .030]) * (1 + .5 * fine)[:, None]; c = over(c, .55 * S(.62, .86, net) * S(.95, .5, side), (.085, .090, .034)); c = over(c, .80 * S(.68, .92, side), np.array([.200, .215, .170]) * (1 + .3 * fine)[:, None])
    dot = lambda at, h, rx, ry: S(1.05, .55, np.hypot((((k - at + .5) % 1) - .5) / rx, (side - h) / ry))
    lights = np.max([dot(.25, .50, .150, .115), .75 * dot(.75, .50, .085, .075), .45 * dot(.50, .30, .045, .045), .45 * dot(.0, .32, .045, .045)], 0)
    c = over(c, .45 * S(.05, .35, lights), cold(.34 + .10 * lights)); return c, np.clip(.16 + .06 * fine + .1 * net, .08, 1), np.clip(np.maximum(lights * .10, .16 * S(.55, .95, side)), 0, 1)


def eel_face(P, at, M, k, ao, c, r, g):
    """over the pattern of its skin: eyes, teeth, the inside of its mouth"""
    q = (P - at) @ M / k; x, y, z = q.T; front = y < -.05
    eye = np.min([np.linalg.norm(q - (s * .066, -.205, .052), axis=1) for s in (-1, 1)], 0); ball = eye < .036; slit = S(.0075, .004, np.abs(y + .212)) * (np.abs(z - .056) < .024); c = over(c, S(.052, .038, eye) * ~ball, (.004, .006, .008)); c = np.where(ball[:, None], cold(.86 - .25 * S(.0, .03, np.hypot(y + .21, z - .056))), c); c = over(c, ball * slit, (.002, .006, .008)); g = np.where(ball, .95 * (1 - slit), g * np.where(front, .55, 1))
    low = M.T @ np.eye(3); inner = front & (ao < .62) & (z < .012) & (z > -.22); c = np.where(inner[:, None], over(np.array([[.030, .016, .022]]) * np.ones((len(P), 1)), S(-.16, .0, y), cold(.55 + 0 * y)), c); g = np.where(inner, .55 * S(-.22, -.02, y), g); r = np.where(inner | ball, .10, r); return c, r, g


def light_in(P, N, reach=.20):
    """what the eels light up round them"""
    best = np.zeros(len(P))
    for p in list(body.PATHS.values()) + [spline(body.LOOK, [1] * len(body.LOOK), 6)[0]]:
        q, _ = spline(p, [1] * len(p), 5)
        for a in q: w = a - P; d = np.linalg.norm(w, axis=1); best = np.maximum(best, np.exp(-np.maximum(d - .09, 0) / reach) * np.clip(.40 + .60 * np.einsum("ij,ij->i", N, w) / (d + 1e-6), .05, 1))
    return best


def soak(name, C):
    m, P, N, ao, edge = C.part(name); c = np.clip(C.col[m], 0, 1).astype(float) ** 2.2; r = C.rough[m].astype(float); x, y, z = P.T; X = np.abs(x); g = np.zeros(len(P)); a, b, v = body.local(P)
    fine, mid, wide = fbm(x * 15, y * 15, z * 15, 811, 3), fbm(X * 4.2, y * 4.2, z * 3.2, 812, 3), fbm(X * 1.4, y * 1.4, z * 1.1, 813, 3); lum = c @ np.array([.3, .6, .1])
    if name == "Eyes":
        off = np.hypot(np.abs(a) - body.EYE[0], v - body.EYE[2]); c = cold(.80 - .45 * S(.0, .10, off) + .12 * fine); c = over(c, .75 * S(.036, .022, off), (.02, .10, .14)); g = .55 * S(.115, .03, off) * (1 - .6 * S(.036, .022, off)); return m, c, np.full(len(P), .06), g
    if name == "Teeth": c = over(c * .75, .5 * S(-.1, .5, mid + fine), SLIME); return m, c, np.full(len(P), .2), g
    c = c * .30 + lum[:, None] * np.array([.62, .74, .60]) * .74; c = over(c, .55 * np.clip(-wide * 1.6 + .1, 0, 1), np.array([.120, .190, .170])); c = over(c, .50 * S(.05, .5, wide + .5 * mid), np.array([.300, .340, .215]))                                 # green and pale, like wax
    vein = np.clip(ridged(X * 2.6, y * 2.6, z * 1.6, 815, 3) - .80, 0, 1) * 5; c = over(c, .62 * vein, (.040, .060, .075)); c = over(c, .75 * np.clip(-edge, 0, 1), (.026, .034, .026))
    ends = np.maximum(S(4.0, 2.4, z + .5 * wide) * S(1.45, 1.75, x), S(1.9, .2, z + .5 * wide) * S(1.5, 1.2, x)) if name == "Body" else 0 * x; c = over(c, .80 * ends, np.array([.040, .046, .064]) * (1 + .6 * fine)[:, None])                                  # the blood sank there
    algae = S(.08, .55, .55 * mid + .35 * fine + .45 * np.clip(N[:, 2], 0, 1) + .40 * np.clip(N[:, 1], 0, 1) - .10 + .25 * np.clip(-edge, 0, 1)); c = over(c, .82 * algae, SLIME * (1.1 + .9 * fine)[:, None])
    run = S(.1, .5, fbm(X * 9, y * 9, z * .9, 816, 3)); wet = np.clip(.45 + .8 * run + .4 * mid, 0, 1); r = .50 - .36 * wet + .22 * algae + .05 * fine
    if name == "Body":
        t = body.torn(x, y, z); hollow = body.inside(x, y, z, .09); within = (hollow < 0) & (z < 7.2) & (z > 5.24); hole = (t > -.02) & (X < .84) & (z > 5.1) & (z < 7.3); rib = hole & ~within | within & (hollow > -.075) & (t > .0)
        c = over(c, .85 * S(-.16, -.01, t) * (X < .9) * (z > 5) * (z < 7.4), (.050, .022, .034))                                                                                              # the edge of the hole: bruised, and thin
        c = np.where(within[:, None], np.array([.016, .018, .024]) * (1 + .7 * fine + .5 * mid)[:, None], c); c = np.where(rib[:, None], over(np.array([.330, .330, .225]) * (1 + .22 * fine + .25 * mid)[:, None], .55 * S(.0, .5, mid + .4 * fine), SLIME), c); r = np.where(within, .14, np.where(rib, .34, r))
        near = (X < .95) & (z > 4.9) & (z < 7.5); lit = np.zeros(len(P)); lit[near] = light_in(P[near] , N[near]) if near.any() else 0
        if near.any(): mir = P[near] * (-1, 1, 1); lit[near] = np.maximum(lit[near], light_in(mir, N[near] * (-1, 1, 1)))                                                                        # one picture for both halves
        lit = lit * np.where(within, 1.0, np.where(rib, .85, .55 * S(-.14, .02, t))) * (.75 + .5 * mid); k = S(.10, .75, lit); c = over(c, .92 * k, cold(.18 + .62 * lit)); g = np.clip(1.25 * lit ** 1.0, 0, 1) * np.where(rib, .45, 1)
    elif name == "Head":
        d = P - body.GONE; e = np.hypot(d[:, 0], d[:, 2]); sock = (y < -.75) & (y > -1.6) & (e < .30); deep = S(.165, .125, e) * sock * S(-1.30, -1.18, y); c = over(c, .85 * S(.24, .14, e) * sock, (.045, .020, .032)); c = over(c, deep, (.008, .012, .016)); q = np.clip(1.10 - np.linalg.norm(P - body.GONE - V(0, .12, -.03), axis=1) / .20, 0, 1) * sock
        c = over(c, .85 * S(.15, .7, q) , cold(.08 + .42 * q)); g = .30 * q ** 1.8; r = np.where(deep > .5, .15, r); drip = S(.030, .010, np.abs(x - body.GONE[0] + .02 - .016 * np.sin(z * 22))) * S(8.10, 8.35, z) * S(8.66, 8.60, z) * (y < -.85); c = over(c, .75 * drip, (.012, .030, .034)); r = np.where(drip > .4, .08, r)
        in_mouth = (np.hypot(a / .125, (v - body.LIP + .03) / .10) < 1) & (ao < .5); gape = S(-.62, -.05, b) * np.clip(1 - np.hypot(a / .115, (v - body.LIP + .055) / .085), 0, 1) ** .8 * (.8 + .5 * mid); c = np.where(in_mouth[:, None], cold(.02 + .40 * gape), c); g = np.where(in_mouth, .30 * gape, g)
    return m, c, r, g


def run(out, sheet):
    kept = {}
    class Kept(project.Canvas):
        def save(self): kept["C"] = self
    class Only: SHEETS = FREE
    own.spec, own.Canvas = Only, lambda s, o, sh: Kept(spec, o, sh); own.run(out, sheet); C = kept["C"]; G = np.zeros((C.n, C.n), np.float32)
    for name in FREE[sheet]: m, c, r, g = soak(name, C); C.col[m], C.rough[m], G[m] = np.clip(c, 0, 1) ** (1 / 2.2), np.clip(r, .05, 1), np.clip(g, 0, 1)
    for name in [n for n in spec.SHEETS[sheet] if n not in FREE[sheet]]:
        m, P, N, ao, edge = C.part(name); x, y, z = P.T; fine = fbm(x * 24, y * 24, z * 24, 821, 3); g = np.zeros(len(P)); h = .0015 * fine
        if name in ("Looker", "Peeper"):
            at, M, k, pts = (V(*body.LOOK[-1]), body.LOOKAT, 1.12, body.LOOK) if name == "Looker" else (body.PEEP, body.PEEPAT, .66, [body.PEEP + (.03, .34, -.02), body.PEEP + (.015, .17, -.01), body.PEEP]); s, d, a = along(P, pts); c, r, g = skin_of(s / body.STEP / (1 if name == "Looker" else .5), a); c, r, g = eel_face(P, at, M, k, ao, c, r, g)
            fang = (N[:, 2] ** 2 < .35) & (ao > .3) & False
        elif name == "Lock": c = RUST * (1 + .9 * fine + .6 * noise(x * 14, y * 14, z * 14, 822))[:, None]; c = over(c, .5 * S(.1, .6, edge), (.24, .13, .07)); c = over(c, .6 * S(.1, .5, noise(x * 11, y * 11, z * 11, 823)), SLIME); hole = np.hypot(x, z + .05) < .024; c = np.where((hole & (y < 0))[:, None], (.004, .004, .004), c); r = .75 + .1 * fine
        else: band = np.sin((np.hypot(x * 1.6, z - .02) + .25 * (y + .3)) * 62 + 3 * noise(x * 9, y * 9, z * 9, 824)); c = np.array([.014, .022, .046]) * (1 + .4 * fine)[:, None]; c = over(c, .55 * S(.1, .6, band), (.050, .066, .092)); c = over(c, .8 * S(.10, .30, y), (.105, .080, .046)); c = over(c, .6 * S(.1, .5, edge), (.30, .32, .34)); r = .20 + .1 * fine
        c = c * (.35 + .65 * np.clip(ao, 0, 1) ** .9)[:, None] * 1. + 0; C.col[m], C.rough[m], C.H[m], G[m] = np.clip(c, 0, 1) ** (1 / 2.2), np.clip(r, .05, 1), h, np.clip(g, 0, 1)
    project.Canvas.save(C); save_glow(out, sheet, C, G)


def flat(out):
    """rows, from the top: the eel (half the height, repeats sideways), weed (eight pieces), rust"""
    w = 1024; n = 1024; Y, X = np.mgrid[0:n, 0:w] + .5; u, v = (X / w), 1 - Y / n; col, A, G, R = np.zeros((n, w, 3)), np.ones((n, w)), np.zeros((n, w)), np.full((n, w), .5)
    m = v >= .5; c, r, g = skin_of(u[m], (v[m] - .5) * 2); col[m], R[m], G[m] = c, r, g
    m = v < .25; x, z = u[m], v[m] * 4; f = fbm(np.cos(x * 6.283) * 3, np.sin(x * 6.283) * 3, z * 6, 831, 4); c = RUST * .72 * (1 + 1.3 * f)[:, None]; c = over(c, S(.15, .5, noise(np.cos(x * 6.283) * 2, np.sin(x * 6.283) * 2, z * 4, 832)), SLIME); c = over(c, .7 * S(.25, .6, f), (.26, .12, .05)); col[m], R[m] = c, .8
    m = (v >= .25) & (v < .5); c = np.zeros((m.sum(), 3)) + WEED; a = np.zeros(m.sum()); t = 1 - (v[m] - .25) * 4; tile = np.floor(u[m] * 8).astype(int); x = u[m] * 8 % 1; g = np.random.default_rng(12)                         # t = 0 at the root
    for q in range(8):
        for j in range(5 + q % 3):
            at, long, lean, ph, wave, wide = g.uniform(.25, .75), g.uniform(.55, 1.0), g.uniform(-.22, .22), g.uniform(0, 6), g.uniform(.02, .06), g.uniform(.016, .034); mid = at + lean * t + wave * np.sin(t * g.uniform(7, 13) + ph) * t; s = (t - (g.uniform(0, .30) if j else 0)) / long; half = wide * np.clip(np.maximum(s, 0) / .16, 0, 1) ** .6 * np.clip(1 - np.maximum(s, 0) ** 3, 0, 1) * (.55 + .45 * np.abs(np.sin(s * g.uniform(16, 30) + ph)) if j % 2 else 1.) + .0025
            on = (tile == q) & (np.abs(x - mid) < half) & (s > 0) & (s < 1); rim = np.abs(x - mid) / half; tone = g.uniform(.6, 1.6); c = np.where(on[:, None], np.array([.030, .050, .014]) * tone * (1.35 - .8 * rim[:, None]) + (rim < .15)[:, None] * np.array([.03, .035, .01]), c); a = np.where(on, 1, a)
    col[m], A[m], R[m] = c, a, .34
    img = np.dstack([np.clip(col, 0, 1) ** (1 / 2.2), A]); Image.fromarray((img * 255 + .5).astype("u1")).save(out + "/Eel_color.png"); h = col.mean(2) * .8; q = np.dstack([-(np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 2, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 2, np.ones((n, w))]); q /= np.linalg.norm(q, axis=2, keepdims=True)
    kit.save(out + "/Eel_normal.png", np.float32(q * .5 + .5)); kit.save(out + "/Eel_rough.png", np.float32(R)); kit.save(out + "/Eel_glow.png", np.float32(G))


def kelp(out):
    """The curtain of waterweed over head, back and limbs: eight hanks side by side as in the hair sheet of the Skinwalker everybody has (double/), because it hangs on those same cards.
    Blades with a frilled edge and a pale rib, thin strings between them, and here and there the bladders that kept it afloat."""
    w, n = 1024, 512; Y, X = np.mgrid[0:n, 0:w] + .5; C, A, R, H = np.zeros((n, w, 3)), np.zeros((n, w)), np.full((n, w), .34), np.zeros((n, w)); g = np.random.default_rng(21); t = Y / n
    grain = noise(X.ravel() / 9, Y.ravel() / 34, 0 * X.ravel(), 841).reshape(n, w); blot = noise(X.ravel() / 38, Y.ravel() / 46, 0 * X.ravel(), 842).reshape(n, w)
    for q in range(8):
        for j in range(34):
            blade = j % 34 > 24; at = g.uniform(.14, .86); long = g.uniform(.53, .88) if blade else g.uniform(.42, .90); draw_in = (at - .5) * g.uniform(-.35, .05); ph = g.uniform(0, 6); mid = at + draw_in * t + (.030 if blade else .020) * np.sin(t * g.uniform(5, 11) + ph) * t; s = t / long
            wide = g.uniform(.040, .064) if blade else g.uniform(.008, .015); frill = 1 + .22 * np.sin(s * g.uniform(60, 95) + ph) * (blade) + .10 * np.sin(s * 33 + ph * 2); half = wide * np.clip(1 - s ** 4, 0, 1) ** .7 * frill
            if j % 34 in (20, 23):                                                                # a string with bladders
                k = g.uniform(6, 9); half = half + .020 * np.clip(np.sin(s * k * 6.283 + ph), 0, 1) ** 6 * (s < .85)
            d = np.abs(X / w * 8 - q - mid); on = (d < half) & (s < 1); rim = np.clip(d / np.maximum(half, 1e-4), 0, 1); tone = g.uniform(.55, 1.5); hue = np.array([[.040, .052, .014], [.028, .050, .018], [.055, .044, .014]][int(g.integers(0, 3))])
            c = hue * (tone * (1 + .5 * grain + .4 * blot) * (1.25 - .75 * rim ** 2) * (.45 + .75 * np.clip(s * 2.2, 0, 1)))[..., None] + (blade * .035 * (rim < .16) * (1 - s))[..., None] * np.array([1., 1.05, .5]); h = (j / 34) * .5 + .5 * np.sqrt(np.clip(1 - rim ** 2, 0, 1)) + .10 * grain
            C[on], A[on], H[on] = c[on], 1, h[on]; R[on] = (.26 + .14 * rim + .10 * np.clip(blot, 0, 1))[on]
    near = C.copy(); full = A > 0
    for _ in range(24):                                                                          # the colour runs on under the clear parts, so that no pale edge shows
        for a, b in ((0, 1), (0, -1), (1, 1), (1, -1)): m = ~full & np.roll(full, b, a); near[m] = np.roll(near, b, a)[m]; full |= m
    near[~full] = WEED; Image.fromarray((np.dstack([np.clip(near, 0, 1) ** (1 / 2.2), A]) * 255 + .5).astype("u1")).save(out + "/Weed_color.png")
    q = np.dstack([-(np.roll(H, -1, 1) - np.roll(H, 1, 1)) * 1.6, (np.roll(H, -1, 0) - np.roll(H, 1, 0)) * 1.6, np.ones((n, w))]); q /= np.linalg.norm(q, axis=2, keepdims=True); kit.save(out + "/Weed_normal.png", np.float32(q * .5 + .5)); kit.save(out + "/Weed_rough.png", np.float32(R))


if __name__ == "__main__":
    out, what = sys.argv[sys.argv.index("--") + 1:][:2]; {"Eel": flat, "Weed": kelp}.get(what, lambda o: run(o, what))(out)
