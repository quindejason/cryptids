"""Paints Coal sack: cast iron, soot and rust, and the fire wherever one can look inside. paint.py OUT Face | Hide | Fur (Fur also makes the sheet of what he carries)
<Sheet>_glow.png: where the colour picture shines by itself."""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from body import S, arch, bowed, FRONT, LOW, INN, OUT, SPRING, MID
from sculpt import fbm, noise, ridged, Along
from project import Canvas
from fur import draw
from look import save_glow, load
own, ember = load("krampus", "paint"), load("wendigo-ember", "paint"); fire, cells = ember.fire, ember.cells


def iron(P, N, ao, edge):
    """black cast iron: bright where hands and chains have rubbed it, rust in the hollows, ash on top"""
    x, y, z = P.T; fine, mid, wide = fbm(x * 17, y * 17, z * 17, 201, 4), fbm(x * 5, y * 5, z * 5, 203, 3), fbm(x * 1.8, y * 1.8, z * 1.4, 205, 3)
    c = np.array([.128, .126, .134]) * (1 + .22 * fine + .28 * mid)[:, None]; rub = np.clip(edge * 1.1 - .12 + .25 * mid, 0, 1)[:, None]; c = c * (1 - rub) + np.array([.42, .41, .42]) * rub
    rust = np.clip(1.5 * (.30 * wide + .55 * mid + .40 * fine) - .9 * np.clip(edge, 0, 1) + .25 * S(.8, .3, ao) - .05, 0, 1)[:, None]; c = c * (1 - .80 * rust) + np.array([.300, .128, .052]) * (1 + .5 * fine)[:, None] * .80 * rust
    ash = (np.clip(.8 * N[:, 2] + .4 * mid - .35, 0, 1) * .55)[:, None]; c = c * (1 - ash) + np.array([.40, .385, .37]) * ash
    return c, np.clip(.60 - .16 * rub[:, 0] + .36 * rust[:, 0] + .3 * ash[:, 0] + .06 * fine, .2, 1), .0028 * fine + .003 * mid - .003 * rust[:, 0]


def line(P, path, wide):
    """a crack along places on his face, seen from the front"""
    q = P[:, [0, 2]] + .010 * np.stack([noise(P[:, 0] * 21, P[:, 1], P[:, 2] * 21, 65), noise(P[:, 0] * 21, P[:, 1], P[:, 2] * 21, 66)], 1); d = np.full(len(q), 9.)
    for a, b in zip(path, path[1:]): a, b = np.array(a), np.array(b); h = np.clip((q - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1); d = np.minimum(d, np.linalg.norm(q - a - np.outer(h, b - a), axis=1))
    return S(wide, wide * .25, d)


def claws(P, seg, t, c, r):
    """like iron out of the forge: the points are the hottest"""
    x, y, z = P.T
    for a, b in seg:
        a, b = np.array(a, float), np.array(b, float); L = np.linalg.norm(b - a); ax = (b - a) / L; s = (P - a) @ ax; off = np.linalg.norm(P - a - np.outer(s, ax), axis=1); on = (off < .16) * (s < L * 1.2) * S(.05, .10, s); hot = S(.12, L * .97, s)
        c = c * (1 - .5 * on)[:, None]; t = np.maximum(t, on * (.05 + .74 * hot ** 1.4) * (.88 + .2 * noise(x * 30, y * 30, z * 9, 95))); r = r * (1 - on) + .4 * on
    return t, c, r


def run(out, sheet):
    t0 = time.time(); C = Canvas(spec, out, sheet); G = np.zeros((C.n, C.n), np.float32)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name); x, y, z = P.T; fine = fbm(x * 15, y * 15, z * 15, 211, 4); t = np.zeros(len(P)); c, r, H = iron(P, N, ao, edge); a = np.abs(x)
        lick = np.clip(.5 + .75 * fbm(x * 5, y * 5, z * 1.7 - 1.2 * a, 47, 3), 0, 1)                                    # flames as they stand on the wall behind them
        if name == "Head":
            q = P - (0, -2.62, 8.52); within = ((q[:, 0] / .37) ** 2 + (q[:, 1] / .52) ** 2 + (q[:, 2] / .46) ** 2 < 1) & (np.einsum("ij,ij->i", N, q) < .02); eye = np.min([np.linalg.norm((P - body.EYE * (s, 1, 1)) / (1.25, 1, .85), axis=1) for s in (-1, 1)], 0); back = np.min([np.hypot((x - s * .235) / 1.3, z - 8.785) for s in (-1, 1)], 0) * 1. + 9 * (y < -2.95)
            t = within * (.34 + .34 * lick + .46 * S(.12, .02, back)); t = np.maximum(t, S(.185, .095, eye) * .24 * (~within)); lips = S(.10, .0, np.abs(np.hypot(x / .27, (z - 8.24) / .20) - 1) * .22) * (y < -2.75); t = np.maximum(t, .20 * lips * (~within))
            on, at = own.rods(P, body.UPPER); c = c * (1 - on[:, None]) + np.array([.16, .15, .15]) * on[:, None]; t = t * (1 - on) + on * .42 * S(.55, .0, at)
            nose = S(.62, .34, ao) * (z > 8.50) * (z < 8.70) * (a < .15) * (y < -3.0); t = np.maximum(t, .40 * nose); soot = S(.36, .12, eye) * (z > 8.80) * (~within); c = c * (1 - .7 * soot)[:, None]
            crack = line(P, [(-.26, 8.88), (-.19, 8.95), (-.23, 9.03), (-.12, 9.11), (-.15, 9.22)], .013) + line(P, [(.30, 8.70), (.37, 8.61), (.32, 8.52), (.39, 8.43), (.36, 8.33)], .012) + line(P, [(.34, 8.57), (.42, 8.55)], .007); crack = np.clip(crack, 0, 1) * (y < -2.4) * (~within); t = np.maximum(t, .52 * crack); H = H - .006 * crack
        elif name == "Jaw":
            within = (a < .21) * (y > -2.95) * (N[:, 2] > .1) * S(.85, .6, ao); t = within * (.30 + .30 * lick); on, at = own.rods(P, body.LOWER); t = t * (1 - on) + on * .42 * S(.55, 0, at); c = c * (1 - .3 * on)[:, None]
        elif name == "Tongue":
            A = Along([body.TONGUE]); s, co, si, rr, _ = A.at(x, y, z); e, w = cells(P * (1, 1, .38), .085, 71); crust = S(.001, .012, e) * S(.50, .72, w + .35 * fine)                 # a bar out of the fire, with scale on it
            heat = .26 + .30 * S(.45, .0, s) + .52 * S(.5, 1.75, s) - .16 * S(.03, .0, rr)  + .12 * noise(x * 5, y * 5, z * 3, 72); t = heat * (1 - .62 * crust); c = np.array([.10, .055, .045]) * (1 + .4 * fine)[:, None]; H = .005 * crust; r = .8 + 0 * r
        elif name == "Horns":
            A = Along([body.RIGHT[0], body.LEFT[0]]); s, _, _, off, i = A.at(x, y, z); L = np.where(i < .5, *[A.S[A.I == k].max() for k in (0, 1)]); u = s / L; k = S(.62, .90, u); c = c * (1 - .55 * k)[:, None]
            blue = S(.0, .06, u - .02) * S(.30, .10, u); c = c * (1 - .35 * blue[:, None]) + np.array([.15, .13, .24]) * .35 * blue[:, None]                                             # steel turns blue and straw-coloured where it has been hot
            t = .30 * S(.84, .905, u) + .34 * S(.10, .0, u) * S(.6, .3, ao); hole = np.max([S(.11, .07, np.linalg.norm(P - body.pipe_end(j)[0], axis=1)) * (np.einsum("ij,ij->i", N, P - body.pipe_end(j)[0]) < .01) for j in (0, 1)], 0); t = np.maximum(t, .62 * hole)
        elif name == "Stove":
            yy = y - bowed(x) - FRONT; i = arch(x, z, INN, LOW + .46, SPRING); box = (i < .10) & (yy > .11) & (yy < 1.03) & ~((i > .045) & (N[:, 0] * (x - MID) + N[:, 2] * np.where(z > SPRING, z - SPRING, np.where(z < LOW + .5, -1, 0)) > .02)); up = np.clip((z - LOW - .45) / 1.9, 0, 1)
            t = box * (.72 - .52 * up + .40 * (lick - .5) * (1 - .4 * up)); coal = box & (i < .035) & (yy < .96) & (z < LOW + 1.12); e, w = cells(P, .15, 73)
            hot = np.clip(.95 - 1.0 * ao + .45 * S(.018, .002, e) + .30 * noise(x * 4, y * 4, z * 4, 74), 0, 1); t = np.where(coal, np.clip(.16 + .78 * hot, 0, .96), t); lump = np.array([.055, .050, .050]) * (1 + .5 * fine)[:, None]; top = np.clip(1.2 * N[:, 2] - .4 + .3 * fine, 0, 1)[:, None]; c = np.where(coal[:, None], lump * (1 - .7 * top) + np.array([.42, .40, .385]) * .7 * top, c)
            bars = (i < -.02) & (yy <= .11); t = np.where(bars, .10 + .30 * np.clip(N[:, 1], 0, 1) + .14 * S(6.5, 5.6, z) + .08 * fine, t); near = (i >= -.02) & (yy < .20); t = np.maximum(t, near * .26 * S(.11, .0, i) * (.6 + .4 * np.clip(N[:, 1] + .6, 0, 1)))
            vent = (np.abs(z - LOW - .235) < .05) & (a < .52) & (yy > .015) & (yy < .19); t = np.maximum(t, .52 * vent); soot = S(.0, .20, i) * S(.55, .15, i) * S(6.3, 7.1, z) * (yy < .2); c = c * (1 - .6 * soot)[:, None]
            coil = (x > .60) & (yy < -.10) & (z < 5.96); c = np.where(coil[:, None], np.array([.42, .36, .27]) * (1 + .3 * fine + .5 * edge)[:, None], c); r = np.where(coil, .34, r)
        elif name == "Grip":
            e, w = cells(P, .060, 81); lit = np.clip(N[:, 1], 0, 1); c = np.array([.050, .043, .042]) * (1 + .6 * fine + .8 * np.clip(edge, 0, 1))[:, None]; t = np.maximum(S(.0075, .001, e) * S(.0, .35, noise(x * 5, y * 5, z * 5, 83) + .25 * S(6.0, 5.6, z)) * .62, .24 * lit); H = -.004 * S(.008, 0, e); r = .8 + 0 * r
            nail = np.zeros(len(P))
        else:
            A = {"Torso": lambda: Along([[(0, -2.2, 8.9), (0, -1.0, 9.2), (0, .3, 8.7), (0, .9, 7.2), (0, 1.0, 5.2)]])}.get(name, lambda: Along([[body.SHOULDER, (1.75, -.1, 7.1), body.ELBOW, (2.1, 0, 5.6), body.WRIST]] if name == "LeftArm" else [[body.HIP, (.95, -.2, 4.0), body.KNEE, (1.24, .1, 2.3), body.ANKLE, (1.4, .1, .6)]]))()
            h = own.hair(P * (-1, 1, 1) if name == "HoofLeg" else P, A, 60 + len(name)); coat = np.array([.105, .097, .097]) * np.clip(1 + .75 * h, .25, 2.2)[:, None]
            if name == "Torso": c, r, H = coat, .9 + 0 * r, .012 * h
            else:
                skin = 1 - S(*((4.86, 5.10) if name == "LeftArm" else (.92, 1.12)), z + .06 * noise(x * 5, y * 5, z * 5, 12)); e, w = cells(P, .30, 63); split = S(.010, .001, e) * S(.05, .4, noise(x * 2.2, y * 2.2, z * 2.2, 64)); t = .46 * split * skin; H = H * skin + .012 * h * (1 - skin) - .006 * split
                c = coat * (1 - skin[:, None]) + c * skin[:, None]; r = r * skin + .9 * (1 - skin); t = np.maximum(t, .30 * skin * S(.42, .22, ao) * (z > .15))
                if name == "HoofLeg": hoof = S(.60, .40, z) * (y < .45); c = c * (1 - .45 * hoof)[:, None]; t = np.maximum(t, hoof * S(.16, .0, z) * .55)
                else: t, c, r = claws(P, [(np.array(p[2]) + (np.array(p[3]) - np.array(p[2])) * .15, p[3]) for p, _ in (body.FINGERS.values() if name == "LeftArm" else body.TOES)], t, c, r)
        shade = .30 + .70 * np.clip(ao, 0, 1) ** .8; c = c * shade[:, None]; t = np.clip(t, 0, 1); on = S(.03, .22, t)[:, None]
        C.col[m] = c * (1 - on) + fire(t) * on; C.H[m], C.rough[m] = H * (1 - .4 * on[:, 0]), np.clip(r, .2, 1); G[m] = S(.02, .5, t) * (.35 + .65 * t); print(name, m.sum(), "burning %.1f%%" % (100 * (t > .3).mean()), "%.1fs" % (time.time() - t0), flush=True)
    C.save(); save_glow(out, sheet, C, G)


def fur(out):
    """Singed: soot, a little ash, and the last bit of a few hairs still glows"""
    draw(out, [dict(root=(.036, .033, .034), tip=(.165 + .05 * (q % 3), .152 + .045 * (q % 3), .150 + .042 * (q % 3)) if q < 7 else (.56, .115, .016)) for q in range(8)], locks=8, hairs_each=12, strays=14, gather=.030, point=.010, wild=.12, thick=(1.4, 2.7), wave=.034, seed=12, short=.50, spread=.92)
    c = kit.load(out + "/Fur_color.png"); h, w = c.shape[:2]; red = np.clip((c[..., 0] - 2.2 * c[..., 1]) * 4.0, 0, 1) * (c[..., 3] > .1); down = np.linspace(0, 1, h)[:, None]; few = S(.0, .35, noise(np.arange(w) / w * 90, np.zeros(w), np.zeros(w), 6))[None]; g = red * S(.74, .99, down) * .8 * few; k = g[..., None] ** .7
    c[..., :3] = c[..., :3] * (1 - k) + np.array([1.0, .34, .035]) * k; c[..., :3] = c[..., :3] * (1 - .62 * (1 - k) * np.clip(red, 0, 1)[..., None]); kit.save(out + "/Fur_color.png", c); kit.save(out + "/Fur_glow.png", g)


def gear(out):
    """what he carries: scorched, and the basket has the last load of embers in its foot"""
    g = load("krampus", "gear"); g.paint(out); c = kit.load(out + "/Gear_color.png")[..., :3]; n = c.shape[0]; T = g.T(); lum = c @ np.array([.3, .59, .11]); G = np.zeros((n, n), np.float32); X, Y = np.meshgrid(np.arange(n) / n, np.arange(n) / n); wide = fbm(X * 9, Y * 9, 0 * X, 5, 4)
    for k, v in T.items():
        s = slice(int(v[0] * n), int(v[1] * n)); q = c[s]; l = lum[s][..., None]; f = {"wicker": .62, "rope": .55, "leather": .60, "iron": .85, "bell": .95, "bark": .5, "cord": .5}[k]; soot = np.clip(.5 + wide[s], .1, 1)[..., None]; q = (q * .45 + l * .55 * np.array([1.0, .95, .92])) * (f * (1.15 - .5 * soot)); c[s] = q
        if k == "wicker":
            u = np.linspace(0, 1, q.shape[0])[:, None]; gap = S(np.quantile(l, .30), np.quantile(l, .06), l[..., 0]); t = gap * S(.62, 1.0, u + .22 * wide[s]) * .85; k_ = S(.04, .3, t)[..., None]; c[s] = c[s] * (1 - k_) + fire(t.ravel()).reshape(q.shape) * k_; G[s] = t
        if k == "bark": t = S(.35, 1.4, wide[s] + .25) * .0; G[s] = t
    kit.save(out + "/Gear_color.png", c); kit.save(out + "/Gear_glow.png", G)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    (fur(a[0]), gear(a[0])) if a[1] == "Fur" else run(a[0], a[1])
