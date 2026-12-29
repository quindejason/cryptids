"""Paints Moth-eaten. paint.py OUT Skin | Cloth | Moth | Wing      (OUT/free: the folder of the free El Silbón, OUT/moth: what tools/lowpoly.py made of the moth)
Skin and Cloth are the free one's pictures with the holes, the silk and the dust on them; a hole in his clothes is a hole in the picture (alpha). In the sack it is
painted: there is light behind it. <Sheet>_glow.png: where the picture shines by itself."""
import sys, os, time
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from sculpt import fbm, noise, ridged
from project import Canvas, fill
from look import save_glow
S = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
MOON = np.array([.62, .98, .50])                                                                            # the green of a luna moth, and the only colour that shines on him
OF = ["Head", "Chest", "LeftArm", "LeftFoot", "Trousers", "Shirt", "LeftSleeve", "Hat", "Sack"]


def over(c, k, d): k = np.reshape(k, (-1, 1)); return c * (1 - k) + np.asarray(d) * k


def eaten(P, seed, cell, share, r0, r1, herds=1.):
    """how far inside a hole each point is, in studs (below 0: beside it). They lie in groups, as moths feed"""
    k = int(seed * 10); best = np.full(len(P), -9.); base = np.floor(P / cell).astype(int)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dz in (-1, 0, 1):
                c = base + (dx, dy, dz); h = [np.abs(np.modf(np.sin(c @ np.array([12.9898, 78.233, 37.719]) + seed + i * 7.31) * 43758.5453)[0]) for i in range(5)]
                mid = (c + np.stack(h[:3], 1)) * cell; herd = fbm(*(mid.T * .8), k + 3, 2); r = (r0 + (r1 - r0) * h[3] ** 2.2) * (h[4] < share * (1 - herds + herds * 3.6 * np.clip(.35 + 2.4 * herd, 0, 2))); best = np.maximum(best, np.where(r > 0, r - np.linalg.norm(P - mid, axis=1), -9))
    return best + .014 * noise(*(P.T * 30), k + 5) + .010 * noise(*(P.T * 11), k + 6)


def silk(P, N, k):
    """threads spun over the cloth: thin lines that cross, and a veil between them. k: where"""
    x, y, z = P.T; g = np.random.default_rng(4); bend = P + .05 * np.stack([noise(x * 2, y * 2, z * 2, 420 + i) for i in range(3)], 1); lines = 0; veil = np.clip(.5 + .8 * fbm(x * 3, y * 3, z * 3, 425, 3), 0, 1)
    for i in range(46): n = g.normal(0, 1, 3) * (1, 1, .8); n /= np.linalg.norm(n); at = (g.uniform(-1.6, .9), g.uniform(-1.6, 1.2), g.uniform(7, 11) if i > 12 else g.uniform(1, 7)); lines = np.maximum(lines, S(.0085, .003, np.abs((bend - at) @ n)) * S(1.5, .7, np.linalg.norm(P - at, axis=1)) * g.uniform(.5, 1))      # each thread is a cut through him, pulled tight
    return np.clip(k * .42 * veil + (.25 + .75 * k) * .75 * lines, 0, 1)


def clothes(out, sheet):
    free = out + "/free/"; L = lambda k: np.load(free + "bake_%s_%s.npy" % (sheet, k)); pos, obj, sh = L("POSITION"), L("OBJ"), L("SHADE"); own = np.round(sh[..., 2] * 16).astype(int); good = own > 0
    pic = lambda k: np.asarray(Image.open(free + "%s_%s.png" % (sheet, k)).convert("RGB"), float) / 255
    col, rough = pic("color"), pic("rough")[..., 0]; A, G = np.ones(good.shape), np.zeros(good.shape)
    for i, name in enumerate(OF):
        m = own == i + 1
        if not m.any(): continue
        P = pos[m][:, :3].astype(float); N = obj[m][:, :3] * 2 - 1; x, y, z = P.T; c, r = col[m], rough[m]; fine, wide = fbm(x * 14, y * 14, z * 14, 431, 3), fbm(x * 1.7, y * 1.7, z * 1.7, 433, 3); g = np.zeros(len(P)); a = np.ones(len(P))
        grey = c.mean(1, keepdims=True)
        if sheet == "Skin":
            c = (c * .45 + grey * np.array([.60, .60, .56])) * (.80 + .25 * wide)[:, None]; dust = S(.0, .5, wide + .6 * fine + .5 * np.clip(N[:, 2], 0, 1)); c = over(c, .30 * dust, (.44, .42, .34)); r = np.clip(r + .2 * dust, 0, 1)
            if name in ("LeftArm", "Chest"): d = eaten(P, 5.1, .34, .20, .02, .055); k = S(-.012, .006, d); c = over(c * (1 - .6 * S(-.05, -.01, d))[:, None], k, MOON); g = .9 * S(0, .03, d) + .22 * S(-.05, .0, d) * (1 - k)        # there is not much left of him either
        else:
            c = (c * .50 + grey * np.array([.50, .49, .47])) * (.74 + .20 * wide)[:, None]
            web = {"Hat": S(.2, .75, wide + .55 * S(10.35, 10.9, z)), "Shirt": S(7.9, 8.9, z + .5 * wide), "LeftSleeve": S(7.9, 8.7, z + .5 * wide), "Sack": S(-.25, .5, wide + .5 * S(8.0, 9.2, z)), "Trousers": S(.15, .6, wide)}[name]; w = silk(P, N, web); c = over(c, .80 * w, (.60, .61, .54)); r = r * (1 - .35 * w)
            if name == "Sack":
                far = y > -.35; d = np.maximum(eaten(P, 9.7, .52, .62, .06, .20, .25), eaten(P, 3.3, .27, .34, .015, .06, .6)); k = S(-.004, .012, d) * far; deep = S(0, .11, d); c = over(c * (1 - .55 * S(-.05, -.005, d) * far)[:, None], k, MOON * .9 + .1); warp = P + .012 * np.stack([noise(x * 9, y * 9, z * 9, 445 + i) for i in range(3)], 1); left = np.maximum(S(.26, .10, np.abs((warp[:, 2] / .046) % 1 - .5)) * (noise(x * 5, y * 5, np.floor(z / .046), 448) > .12), S(.26, .10, np.abs(((warp[:, 0] + .7 * warp[:, 1]) / .050) % 1 - .5)) * (noise(np.floor((x + .7 * y) / .050), z * 5, 0 * x, 449) > .16)) * S(.11, .04, d)
                c = c * (1 - k * (.62 * (1 - deep)))[:, None]; c = over(c, k * left * .92, (.055, .050, .040)); k = k * (1 - .95 * left)                                    # a few threads of the sacking are still across it
                g = k * (.22 + .78 * deep) * (.8 + .3 * noise(x * 7, y * 7, z * 7, 441)); g = np.maximum(g, far * (1 - k) * .20 * S(-.13, .0, d) ** 2); fray = far * S(-.030, -.012, d) * (1 - k); c = over(c, .5 * fray, (.50, .47, .38))
            else:
                many = {"Hat": (.40, .20, .02, .080), "Shirt": (.36, .55, .025, .14), "LeftSleeve": (.30, .55, .02, .09), "Trousers": (.42, .50, .025, .15)}[name]; d = np.maximum(eaten(P, 2.7 + i, *many), eaten(P, 6.9 + i, .22, .22, .008, .03))
                a = 1 - S(-.002, .004, d); fray = S(-.045, -.008, d); c = over(c, .55 * fray * a, (.50, .47, .38))
        col[m], rough[m], A[m], G[m] = np.clip(c, 0, 1), r, a, np.clip(g, 0, 1); print(name, "holes %.3f shining %.3f" % (1 - a.mean(), (g > .3).mean()), flush=True)
    C = type("C", (), {"good": good}); final = fill(np.float32(col), good); a = A if sheet == "Cloth" else np.ones_like(A)
    if sheet == "Skin": u, v, _ = np.load(free + "hair_spot.npy"); n = len(col); X, Y = int(u * n), int((1 - v) * n); final[Y - 20:Y + 20, X - 20:X + 20] = pic("color")[Y - 20:Y + 20, X - 20:X + 20]      # his hair takes its colour here
    img = np.dstack([final, a]); Image.fromarray((np.clip(img, 0, 1) * 255 + .5).astype("u1")).save(out + "/%s_color.png" % sheet)
    kit.save(out + "/%s_rough.png" % sheet, fill(np.repeat(np.float32(np.clip(rough, .2, 1))[..., None], 3, 2), good)[..., 0]); Image.open(free + "%s_normal.png" % sheet).save(out + "/%s_normal.png" % sheet); save_glow(out, sheet, C, np.float32(G))


def moth(out):
    C = Canvas(spec, out + "/moth", "Moth"); G = np.zeros((C.n, C.n), np.float32)
    for name in spec.PARTS:
        m, P, N, ao, edge = C.part(name); P = P - body.DOWN * (name == "Moth"); x, y, z = P.T; fine, hair = fbm(x * 40, y * 40, z * 40, 451, 3), ridged(x * 34, y * 20, z * 8, 452, 3); g = np.zeros(len(P))
        if name == "Moth":
            c = np.array([.050, .036, .028]) * (1 + .9 * hair + .4 * fine)[:, None]; c = over(c, .55 * S(.35, .8, hair) * S(.05, .16, np.abs(x)) * (z > 9.75), (.36, .22, .085))                      # black fur with ochre in it
            low = S(9.80, 9.76, z) * (np.hypot(x, y + 1.22) < .19); ring = .5 + .5 * np.cos((z - 9.78) / .066 * 2 * np.pi); c = over(c, low, np.array([.42, .27, .085]) * (.35 + .75 * ring + .3 * fine)[:, None]); c = over(c, low * S(.62, .35, ring), (.035, .026, .022)); c = over(c, low * S(.052, .032, np.abs(x) * (1 + .5 * ring)), (.085, .095, .110))
            q = (P - body.SKULL) / body.K; bone = np.maximum(S(1.02, .93, np.sqrt((q[:, 0] / .100) ** 2 + ((q[:, 2] - .035) / .094) ** 2)), S(1.02, .90, np.sqrt((q[:, 0] / .062) ** 2 + ((q[:, 2] + .075) / .052) ** 2))) * (y < -1.30); hole = np.max([S(1.05, .85, np.sqrt(((q[:, 0] - s * .043) / .031) ** 2 + ((q[:, 2] - .015) / .035) ** 2)) for s in (-1, 1)] + [S(1.1, .8, np.sqrt((q[:, 0] / .012) ** 2 + ((q[:, 2] + .035) / .022) ** 2))], 0)
            tooth = S(.0042, .0068, np.min([np.abs(q[:, 0] - t) for t in np.linspace(-.036, .036, 5)], 0)); hole = np.maximum(hole, (1 - tooth) * S(-.068, -.074, q[:, 2]) * S(-.116, -.110, q[:, 2]))
            bone = bone * (1 - .95 * S(.55, .8, hair + .5 * np.sqrt((q[:, 0] / .100) ** 2 + ((q[:, 2] - .010) / .125) ** 2) - .38)); crack = S(.0050, .0016, np.abs(q[:, 0] - .022 - .010 * np.sin(q[:, 2] * 95) - .006 * noise(q[:, 2] * 160, 0 * x, 0 * x, 456))) * S(.050, .062, q[:, 2]); pit = np.clip(1 - np.sqrt((q[:, 0] / .100) ** 2 + ((q[:, 2] - .010) / .13) ** 2), 0, 1)
            under = np.max([S(.052, .030, np.hypot((q[:, 0] - s * .043), (q[:, 2] - .012))) for s in (-1, 1)], 0); cheek = np.max([S(.030, .008, np.hypot((q[:, 0] - s * .062) / 1.0, (q[:, 2] + .047) / 1.3)) for s in (-1, 1)], 0); worn = np.clip(1.05 - .55 * under - .75 * cheek - .8 * crack + .35 * fine + .3 * edge, .12, 1.3) * (.45 + .75 * S(0, .5, pit))
            c = over(c, bone, np.array([.70, .71, .50]) * worn[:, None]); c = over(c, bone * hole, (.010, .014, .010)); g = bone * (1 - hole) * np.clip(.50 * worn ** 1.5, .02, .7)
            eye = np.max([S(.048, .040, np.linalg.norm(P - (s * .066, -1.275, 10.222), axis=1)) for s in (-1, 1)], 0); c = over(c, eye, (.03, .05, .03)); glint = np.max([S(.030, .010, np.linalg.norm(P - (s * .070, -1.312, 10.232), axis=1)) for s in (-1, 1)], 0); c = over(c, glint, MOON); g = np.maximum(g, .95 * glint)
            feel = (z > 10.285) & (y < -1.2) | (np.abs(x) > .20) & (z > 10.3); c = np.where(feel[:, None], np.array([.40, .33, .20]) * (1 + .5 * fine)[:, None], c); r = .82 - .35 * eye - .25 * bone
        else:
            q = z - body.COCOON[2]; c = np.array([.50, .49, .40]) * (.75 + .5 * hair + .3 * fine)[:, None]; core = np.exp(-(q / .085) ** 2) * S(.35, .75, .5 + .5 * noise(x * 16, y * 16, z * 16, 455) + .1); pupa = S(1.1, .8, np.sqrt((x - body.COCOON[0]) ** 2 / .042 ** 2 + (y - body.COCOON[1]) ** 2 / .5 + ((q + .03) / .085) ** 2)); core = core * (1 - .85 * pupa); c = over(c, .8 * core, MOON); c = over(c, .7 * pupa, (.06, .05, .03)); g = .45 * core; r = np.full(len(P), .6)
        C.col[m] = np.clip(c * (.45 + .55 * np.clip(ao, 0, 1) ** .8)[:, None], 0, 1); C.rough[m] = np.clip(r, .1, 1); C.H[m] = .002 * hair; G[m] = np.clip(g, 0, 1)
    C.out = out; C.save(); save_glow(out, "Moth", C, G)


def wings(out):
    """Fore: bark, bands and veins. Hind: ochre with two black bands and the eye"""
    n = spec.SIZE["Wing"]; Y, X = np.mgrid[0:n, 0:n] + .5; X, Y = X.ravel() / n, 1 - Y.ravel() / n; col, A, G, H = np.zeros((n * n, 3)), np.ones(n * n), np.zeros(n * n), np.zeros(n * n)
    for kind, y0 in (("Fore", .505), ("Hind", .005)):
        m = (Y >= y0 - .005) & (Y < y0 + .495); s, t = np.clip((X[m] - .01) / .98, 0, 1), np.clip(1 - (Y[m] - y0) / .49, 0, 1); e = body.edges(kind, s); p = e[0] * (1 - t[:, None]) + e[1] * t[:, None]; x, z = p.T; o = 0 * x + (3 if kind == "Hind" else 0)
        rad, ang = np.hypot(x + .02, z), np.arctan2(z, x + .05); scale = noise(ang * 60, rad * 14, o, 461) * .5 + noise(ang * 150, rad * 40, o, 462) * .5; wide = fbm(x * 7, z * 7, o, 463, 3)
        vein = S(.10, .02, np.abs((t * 7 + .25 * np.sin(s * 5)) % 1 - .5) / (.55 + .45 * s)) * S(.02, .12, s); w = s + .055 * np.sin(t * 9 + 1) + .02 * np.sin(t * 25) + .03 * wide
        line = lambda at, th: S(th, th * .3, np.abs(w - at))
        if kind == "Fore":
            c = np.array([.085, .062, .046]) * (1 + .55 * scale + .7 * wide)[:, None]; c = over(c, .75 * S(.05, .0, np.abs(w - .30) - .035), (.028, .021, .018)); c = over(c, .75 * S(.05, .0, np.abs(w - .70) - .05), (.030, .022, .019))
            for at, th in ((.23, .016), (.375, .013), (.60, .016), (.79, .018)): c = over(c, .70 * line(at, th), np.array([.46, .37, .22]) * (1 + .4 * scale)[:, None])
            spot = S(.030, .020, np.hypot(x - .47, z + .02)); c = over(c, spot, (.66, .64, .48)); c = over(c, S(.013, .006, np.hypot(x - .47, z + .02)), (.02, .02, .02)); c = over(c, .35 * S(.86, 1, w), (.30, .24, .16)); g = 0 * x
        else:
            c = np.array([.40, .245, .075]) * (.80 + .40 * scale + .5 * wide)[:, None]; c = over(c, .92 * S(.05, .0, np.abs(w - .84) - .035), (.030, .022, .018)); c = over(c, .35 * S(.25, .0, s), (.10, .07, .04))
            d = np.hypot(x - .315, (z + .17) * 1.02) * (1 + .03 * np.sin(np.arctan2(z + .17, x - .315) * 9)); beam = .5 + .5 * noise(np.arctan2(z + .17, x - .315) * 16, d * 6, o, 465)
            c = over(c, S(.190, .176, d), (.018, .014, .012)); c = over(c, S(.150, .142, d), MOON * (.55 + .45 * beam)[:, None]); c = over(c, S(.150, .120, d) * 0 + S(.012, .004, np.abs(d - .118)), (.10, .22, .08)); c = over(c, S(.076, .068, d), (.008, .010, .008))
            glint = S(.022, .014, np.hypot(x - .285, z + .135)); c = over(c, glint, (.95, 1, .90)); g = S(.150, .142, d) * S(.068, .078, d) * (.45 + .55 * beam); g = np.maximum(g, glint)
        c = over(c, .45 * vein * (1 - (g > .1)), (.040, .030, .024)); torn = .035 * noise(t * 26, s * 26, o, 466) + .05 * np.clip(noise(t * 7, s * 7, o, 467) - .25, 0, 1); fringe = .012 * np.abs(np.sin(ang * 190)); lim = np.minimum((1 - t) * .4, (1 - s) * .5) + .0; a = S(-.002, .003, lim - np.clip(torn, 0, 1) * 1.1 - fringe); a = np.where(s < .12, 1, a)
        hole = S(.0, .006, eaten(np.stack([x, 0 * x + o * 2, z], 1), 8.8, .20, .16, .008, .024)) * (g < .05); A[m] = a * (1 - hole); c = over(c, .5 * S(.05, .0, lim), (.34, .27, .18)); col[m], G[m], H[m] = np.clip(c, 0, 1), g, .4 * scale + vein
    I = lambda a: a.reshape(n, n, *a.shape[1:]); Image.fromarray((np.dstack([I(col), I(A)]) * 255 + .5).astype("u1")).save(out + "/Wing_color.png"); h = I(H); q = np.dstack([-(np.roll(h, -1, 1) - np.roll(h, 1, 1)) * .5, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * .5, np.ones((n, n))]); q /= np.linalg.norm(q, axis=2, keepdims=True)
    kit.save(out + "/Wing_normal.png", np.float32(q * .5 + .5)); kit.save(out + "/Wing_rough.png", np.full((n, n), .78, np.float32)); kit.save(out + "/Wing_glow.png", np.float32(I(G)))


if __name__ == "__main__":
    out, what = sys.argv[sys.argv.index("--") + 1:][:2]
    clothes(out, what) if what in spec.FREE else moth(out) if what == "Moth" else wings(out)
