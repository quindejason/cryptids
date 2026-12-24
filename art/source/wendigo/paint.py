"""Paints the Wendigo from Brady's sheet, and draws its fur. paint.py OUT Bone | Skin | Fur"""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from sculpt import fbm, noise, ridged, Along
from project import Sheet, Canvas, cover, tone, blur, fill


def S(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def calm(c, k):
    """Fresh blood on the sheet turns dark and dry: the red goes down, not away."""
    l = c.mean(1, keepdims=True)
    red = np.clip((c[:, :1] - 1.22 * c[:, 1:2]) * 9, 0, 1) * np.reshape(k, (-1, 1))
    return c * (1 - red) + (l * np.array([1.12, .80, .74]) * .72) * red


def run(out, sheet):
    t0 = time.time()
    sh = Sheet(spec, out, os.path.join(HERE, "../../our-four/" + spec.PICTURE), 3)
    C = Canvas(spec, out, sheet)
    print("sheet cut %.1fs" % (time.time() - t0), flush=True)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name)
        x, y, z = P.T
        fine, wide = fbm(x * 13, y * 13, z * 13, 201, 4), fbm(x * 1.8, y * 1.8, z * 1.4, 205, 3)
        if name == "Head":
            c, d, t = cover(sh, name, P, N, 1, 2.5)
            a, u, v = body.local(x, y, z)
            c = c * 1.12
            eye = np.min([np.linalg.norm(P - body.W(s * .245, .535, .165), axis=1) for s in (-1, 1)], 0)
            hole = np.min([np.linalg.norm(P - body.W(s * .300, .548, .176), axis=1) for s in (-1, 1)], 0)
            ear = (np.abs(x) > .30) & (y > -1.36) & (z > 9.02)
            spots = np.clip(noise(x * 30, y * 30, z * 30, 71) - .55, 0, 1) * 2
            c = tone(c, 1 + .10 * fine + .10 * wide - .45 * spots * (~ear))
            c = calm(c, .62 * S(1.0, 1.4, u))
            wet = S(1.18, 1.62, u + .10 * noise(x * 9, y * 9, z * 9, 73)) * .55
            c = c * (1 - wet)[:, None] + np.array([.250, .105, .092]) * (wet * (1 + .5 * fine))[:, None]
            c[ear] = c[ear] * .35 + np.array([.200, .172, .158]) * .65 * (1 + .5 * fine[ear])[:, None] * (1 - .5 * S(.0, .8, -N[ear][:, 1]))[:, None]
            nose = S(1.12, 1.26, u) * (1 - S(.078, .098, np.abs(a))) * (1 - S(.085, .135, v)) * (u < 1.62)
            c = tone(c, 1 - .86 * nose)
            sock = (1 - S(.100, .150, hole)) * (~ear)
            c = tone(c, 1 - .90 * sock)
            e = 1 - S(.095, .099, eye)
            c = c * (1 - e)[:, None] + np.array([.012, .011, .012]) * e[:, None]
            tooth = (u > .66) * (u < 1.16) * S(-.095, -.115, v) * (np.abs(a) > .09)
            c = c * (1 - .6 * tooth)[:, None] + np.array([.62, .54, .42]) * (.6 * tooth * (1 + .25 * fine))[:, None]
            r = (.62 + .10 * wide) * (1 - e) + .10 * e
            C.H[m] = (.010 * d + .0015 * fine - .003 * spots) * (1 - e) * (1 - sock)
            deep = .55
        elif name == "Jaw":
            a, u, v = body.local(x, y, z)
            c = np.array([.390, .345, .300]) * (1 + .18 * fine + .16 * wide)[:, None]
            c = c * (1 - .45 * S(.55, .15, u))[:, None]
            line = -.222 + .20 * np.clip(u - .70, 0, .5) + .012 * fine
            tooth = (S(line - .006, line + .010, v) * S(.64, .67, u) * S(1.13, 1.09, u) + S(1.605, 1.625, u)) * .8
            c = c * (1 - tooth)[:, None] + np.array([.50, .42, .32]) * (tooth * (1 + .25 * fine))[:, None]
            k = S(1.1, 1.5, u)[:, None]
            c = c * (1 - .55 * k) + np.array([.205, .120, .105]) * .55 * k
            r, C.H[m], deep = .62, .002 * fine, .6
        elif name == "Antlers":
            c, d, t = cover(sh, name, P, N, 1, 2.0)
            A = Along([p for side in (body.LEFT, body.RIGHT) for p, _ in side])
            g = A.grain(x, y, z, 5.0, 2.0, 77, 4)
            root = S(.9, .3, np.abs(x)) * S(9.95, 9.5, z)
            tip = np.array([.62, .56, .48])
            pale = np.clip((edge + .15) * .5, 0, 1) * .35 + .35 * S(10.55, 11.15, z)
            c = c * 1.08 * (1 - pale[:, None]) + tip * pale[:, None]
            c = tone(c, 1 + .26 * g + .10 * wide - .22 * root)
            frost = np.clip(N[:, 2] * 1.2 - .25 + .55 * noise(x * 6, y * 6, z * 6, 81), 0, 1) * .32
            c = c * (1 - frost[:, None]) + np.array([.66, .70, .75]) * frost[:, None]
            r, C.H[m], deep = .74 - .2 * frost, .006 * g + .010 * d, .6
        else:
            c, d, t = cover(sh, name, P, N, 3 if name == "Torso" else 2, 3.0)
            c = c * 1.10
            vein = np.clip(ridged(x * 2.6, y * 2.6, z * 1.9, 91, 3) - .80, 0, 1) * 5
            blot = np.clip(fbm(x * 3.1, y * 3.1, z * 3.1, 93, 3) * 1.8, 0, 1)
            c = tone(c, 1 + .15 * fine + .10 * wide)
            c = c * (1 - .16 * vein[:, None]) + np.array([.17, .15, .18]) * .16 * vein[:, None]
            c = c * (1 - .20 * blot[:, None]) + np.array([.36, .27, .25]) * .20 * blot[:, None]                    # raw, cold skin
            r, deep = .60 + .06 * wide, .42
            C.H[m] = .016 * d + .0025 * fine + .002 * vein
            if name == "Torso":
                bone = S(.13, .07, np.abs(x)) * S(.50, .60, y) * S(.25, .55, N[:, 1])
                c = c * (1 - .55 * bone[:, None]) + np.array([.56, .49, .40]) * .55 * (bone * (1 + .2 * fine))[:, None]
            elif name == "LeftArm":
                c = calm(c, .55)
                dark = S(4.7, 3.3, z)                                                                              # frostbite climbs from the fingertips
                c = c * (1 - .50 * dark[:, None]) + np.array([.215, .098, .088]) * .50 * dark[:, None]
                q = [np.array(p[2]) for p, _ in body.FINGERS.values()]
                e2 = [np.array(p[3]) for p, _ in body.FINGERS.values()]
                claw = np.zeros(len(P))
                for a0, b0, thumb in zip(q, e2, (0, 0, 0, 1)):
                    ax = (b0 - a0) / np.linalg.norm(b0 - a0)
                    s, L = (P - a0) @ ax, np.linalg.norm(b0 - a0)
                    off = np.linalg.norm(P - a0 - np.outer(s, ax), axis=1)
                    claw = np.maximum(claw, S(.045, .085, s) * (off < .16) * (s < L * 1.2))
                streak = .5 + .5 * noise(x * 40, y * 40, z * 6, 95)
                c = c * (1 - claw)[:, None] + (np.array([.070, .062, .060]) * (.7 + .8 * streak)[:, None]) * claw[:, None]
                r = r * (1 - claw) + .32 * claw
                C.H[m] *= 1 - .7 * claw
            else:
                hoof = S(.47, .43, z - .30 * (y + .40) * (y > -.40) + .03 * noise(x * 8, y * 8, 0 * z, 97)) * (y < .16)
                ring_ = .5 + .5 * np.sin((z + .5 * y) * 60 + 2.5 * noise(x * 4, y * 4, z * 4, 98))
                c = c * (1 - hoof)[:, None] + (np.array([.105, .098, .096]) * (.75 + .35 * ring_ + .30 * fine)[:, None]) * hoof[:, None]
                r = r * (1 - hoof) + .42 * hoof
                C.H[m] = C.H[m] * (1 - hoof) + (.0025 * ring_ + .002 * fine) * hoof
                snow = S(.30, .02, z) * .25 * (.5 + .5 * wide)
                c = c * (1 - snow[:, None]) + np.array([.6, .62, .66]) * snow[:, None]
        shade = .22 + .78 * np.clip(ao, 0, 1) ** .8
        c = c * (1 - deep + deep * shade)[:, None] * (1 + .15 * edge)[:, None]
        C.col[m], C.rough[m] = c, r - .05 * edge + .04 * fine
        print(name, m.sum(), c.mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    if sheet == "Bone":
        C.patch("ice", (.60, .625, .645), .14, 34, .2)
    C.save()
    print("done %.1fs" % (time.time() - t0))


# ---------------------------------------------------------------- fur: eight tufts side by side, root at the top. The last four have frost on them
def fur(out, W=1024, Hh=512, k=2):
    g = np.random.default_rng(7)
    w, h = W * k, Hh * k
    col, al = np.zeros((h, w, 3), np.float32), np.zeros((h, w), np.float32)
    cw = w // 8
    for q in range(8):
        frost = q >= 4
        locks = [(g.uniform(.18, .82), g.uniform(.55, .98), g.uniform(-.10, .10)) for _ in range(5 + q % 2)]          # each lock: where it points, how long, its curl
        locks[0] = (g.uniform(.42, .58), .985, locks[0][2])
        hairs = []
        for j, (b0, l0, curl) in enumerate(locks):
            for _ in range(15):
                a = np.clip(.5 + (b0 - .5) * .55 + g.normal(0, .085), .18, .82)
                hairs.append((a, np.clip(b0 + g.normal(0, .016), .04, .96), l0 * (1 - abs(g.normal(0, .10))), curl + g.normal(0, .012), g.uniform(1.3, 2.7)))
        for _ in range(16):                                                    # strays
            a = g.uniform(.24, .76)
            hairs.append((a, np.clip(a + g.normal(0, .20), .03, .97), g.uniform(.30, .92), g.normal(0, .06), g.uniform(.9, 1.5)))
        for a, b, ln, curl, thick in [hairs[i] for i in g.permutation(len(hairs))]:
            ph, tone_ = g.uniform(0, 6), g.uniform(.55, 1.35)
            root, tip = np.array([.115, .096, .083]), np.array([.350, .300, .258])
            spots = g.uniform(8, 26), g.uniform(0, 6)
            for y in range(int(ln * h)):
                t = y / h / ln
                x0 = (a + (b - a) * t ** 1.25 + curl * np.sin(t * np.pi) + .010 * np.sin(t * 9 + ph) * t) * cw + q * cw
                r = (thick * (1 - t) ** .6 + .28) * k / 2
                X = np.arange(max(int(x0 - r - 1), q * cw), min(int(x0 + r + 1), (q + 1) * cw - 1) + 1)
                if not len(X):
                    continue
                cv = np.clip(r + .5 - np.abs(X + .5 - x0), 0, 1)
                s = 1 - .45 * ((X + .5 - x0) / (r + .5)) ** 2
                c = (root + (tip - root) * t ** .9) * tone_
                if frost:
                    f = np.clip((t - .30) / .55, 0, 1) ** 1.2 * np.clip(.5 + .8 * np.sin(t * spots[0] + spots[1]), 0, 1) * .85
                    c = c * (1 - f) + np.array([.80, .81, .82]) * f * (.75 + .25 * tone_)
                col[y, X] = col[y, X] * (1 - cv[:, None]) + (c * s[:, None]) * cv[:, None]
                al[y, X] = np.maximum(al[y, X], cv)
    al[-3 * k:] = 0
    down = lambda a: a.reshape(Hh, k, W, k, -1).mean((1, 3))
    A = down(al)[..., 0]
    c = down(col * al[..., None]) / np.maximum(A, 1e-3)[..., None]
    c = fill(c, A > .35)
    kit.save(out + "/Fur_color.png", np.concatenate([np.clip(c, 0, 1), np.clip(A * 1.35, 0, 1)[..., None]], 2))
    lum = blur(c.mean(2), 1)
    gx = np.zeros_like(lum)
    gx[:, 1:-1] = lum[:, 2:] - lum[:, :-2]
    n = np.stack([-np.clip(gx * 4, -.5, .5), 0 * lum, np.ones_like(lum)], 2)
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    kit.save(out + "/Fur_normal.png", n * .5 + .5)
    kit.save(out + "/Fur_rough.png", np.clip(.86 - .8 * np.clip(c.mean(2) - .38, 0, 1), .40, 1))
    bg = np.array([.36, .36, .38])
    kit.save(out + "/fur_look.png", np.clip(c * A[..., None] + bg * (1 - A[..., None]), 0, 1))


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    fur(a[0]) if a[1] == "Fur" else run(a[0], a[1])
