"""Paints the Skinwalker's second body: pale, thin skin with the blood showing through, raw lids, milky eyes, a little old blood at the mouth.
Colours are linear light. paint.py -- OUT Face | Skin"""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from sculpt import fbm, noise, ridged, V
from project import Canvas

S, G = body.S, body.G
PALE, BEIGE, PINK, BLUE = [np.array(c) for c in ((.470, .440, .405), (.420, .350, .275), (.440, .285, .250), (.270, .290, .330))]
BRUISE, VEIN, DIRT = [np.array(c) for c in ((.120, .080, .100), (.200, .215, .300), (.060, .046, .034))]
RAW, FRESH, OLD = [np.array(c) for c in ((.215, .052, .044), (.120, .006, .005), (.075, .012, .008))]
TOOTH, GUM, MILK, NAIL = [np.array(c) for c in ((.480, .360, .170), (.150, .040, .036), (.700, .690, .640), (.230, .175, .105))]


def over(c, new, k):
    k = np.reshape(np.clip(k, 0, 1), (-1, 1))
    return c * (1 - k) + new * k


def skin(P, N, ao, edge):
    """The same for head and body, by place alone, so that nothing shows where they meet."""
    x, y, z = P.T
    m = np.abs(x)
    pore = fbm(x * 34, y * 34, z * 34, 201, 2)
    fine, wide = fbm(x * 11, y * 11, z * 11, 203, 4), fbm(x * 1.3, y * 1.3, z * 1.1, 205, 3)
    blot = np.clip(fbm(x * 2.6, y * 2.6, z * 2.2, 207, 4) * 2.2, 0, 1)
    pink = np.clip(fbm(x * 1.9 + 7, y * 1.9, z * 1.7, 209, 3) * 2.0, 0, 1)
    speck = np.clip(noise(x * 23, y * 23, z * 23, 213) - .58, 0, 1) * 2.3
    a, b = np.clip(ridged(x * 2.2, y * 2.2, z * 1.3, 31, 3) - .80, 0, 1) * 5, np.clip(ridged(x * 4.4, y * 4.4, z * 2.9, 37, 3) - .83, 0, 1) * 5
    c = PALE * (1 + .34 * wide + .11 * fine + .07 * pore)[:, None]
    c = over(c, BEIGE * .80, .74 * blot)
    c = over(c, PINK * .85, .50 * pink)
    livid = np.clip(fbm(x * 1.5 + 20, y * 1.5, z * 1.2, 217, 4) * 2.4 - .25, 0, 1)
    c = over(c, BRUISE * 1.9, .60 * livid)
    c = over(c, BLUE, .45 * np.clip(-wide * 1.8, 0, 1))
    c = over(c, VEIN, .62 * a + .42 * b)
    c = over(c, BRUISE * 1.4, .26 * speck)
    crease = np.clip(-edge, 0, 1)
    c = over(c, BRUISE * .85, .78 * crease)
    c = over(c, PINK * 1.05, .30 * np.clip(edge, 0, 1))                              # blood under the skin where bone pushes
    r = .62 + .07 * wide + .07 * fine + .05 * pore
    h = .0016 * fine + .0014 * pore - .0016 * np.clip(ridged(x * 9, y * 9, z * 9, 211, 2) - .78, 0, 1) * 4
    return c, r, h, dict(x=x, y=y, z=z, m=m, fine=fine, wide=wide, blot=blot, pore=pore, crease=crease)


def run(out, sheet):
    t0 = time.time()
    C = Canvas(spec, out, sheet)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name)
        c, r, h, q = skin(P, N, ao, edge)
        x, y, z, fine, wide = q["x"], q["y"], q["z"], q["fine"], q["wide"]
        a, b, v = body.local(P)
        qa = np.abs(a)
        EY = body.EYE
        near = np.hypot(qa - EY[0], v - EY[2])
        inward = S(.05, .115, EY[0] - qa) * G(v - EY[2] + .01, .035)                 # towards the corner by the nose
        deep = .82
        if name == "Head":
            front = S(-.02, -.18, b)
            ring = np.exp(-(np.hypot((qa - EY[0]) / 1.10, v - EY[2] + .022) / .190) ** 4) * front
            c = over(c, BRUISE * (1 + .5 * fine[:, None]), .80 * ring)
            c = over(c, BRUISE * 1.5, .34 * np.exp(-(np.hypot((qa - EY[0]) / 1.4, v - EY[2] + .05) / .27) ** 2) * front)
            lid = np.exp(-(np.maximum(np.hypot((qa - EY[0]) / .118, (v - EY[2]) / .092) - 1, 0) / .075) ** 2) * front                   # raw all round the eye
            c = over(c, PINK * .55, .62 * np.exp(-(np.maximum(np.hypot((qa - EY[0]) / .118, (v - EY[2]) / .092) - 1, 0) / .26) ** 2) * front)
            c = over(c, RAW * (.75 + .45 * fine[:, None]), .90 * lid)
            c = over(c, RAW * 1.5 + .03, .85 * inward * S(.16, .12, near) * front)
            r = np.where(lid > .4, .20, r)
            c = over(c, BRUISE, .45 * G(np.hypot((qa - .30) / .8, v + .24), .12) * S(.1, -.1, b))                                        # hollow cheeks
            c = over(c, BRUISE * .28, .95 * np.exp(-(np.hypot(qa - .028, v + .122) / .020) ** 4) * front)                                 # nostrils
            c = over(c, PINK * .75, .40 * G(np.hypot(a, v + .08), .09) * front)
            # mouth
            lip = body.LIP
            wide_ = np.clip(1 - (a / (body.MW + .006)) ** 2, 0, 1)
            top, low = lip + .044 * wide_ ** .8 - .022 * (1 - wide_), lip - .066 * wide_ ** .8 - .022 * (1 - wide_)
            gap = np.maximum(v - top, low - v)                                       # above 0 = outside the opening
            on = S(.155, .110, qa) * S(-.22, -.28, b)
            lips = S(.046, .022, gap) * on
            c = over(c, np.array([.300, .165, .145]) * (1 + .25 * fine)[:, None], .80 * lips)
            crack = np.clip(np.sin(a * 130 + 9 * noise(a * 9, 0 * a, v * 6, 5)), 0, 1) ** 4
            c = over(c, OLD, .65 * lips * crack)
            inside = (gap < .002) & (b < .16) & (qa < body.MW + .012) & (v > -.60)
            hollow = inside | ((b > -.255) & (np.abs(v - lip) < .112) & (qa < .150) & (b < .06) & (ao < .55))
            # blood: dry and smeared below, fresh right at the opening, a few runs down the chin
            n1, n2 = fbm(a * 9, b * 9, v * 9, 301, 4), fbm(a * 22, b * 22, v * 15, 303, 3)
            smear = S(.13, .015, gap) * S(-.02, .22, n1 + .30 * n2 + .16 * S(.0, -.06, v - lip) + .10 * G(qa - .10, .04) - .02) * S(.21, .12, qa) * S(-.16, -.24, b)
            c = over(c, OLD * (1.2 + .5 * n2)[:, None], .78 * smear)
            runs = 0 * a
            for at, long, w in ((-.050, .165, .0060), (.070, .190, .0065), (.030, .105, .0045)):
                way = at + .005 * np.sin(v * 31 + at * 90) + .016 * noise(v * 9, 0 * v + at * 50, 0 * v, 307)
                runs = np.maximum(runs, S(w * 1.4, w * .5, np.abs(a - way)) * S(lip - long, lip - long + .03, v) * (v < lip) * S(-.12, -.2, b) * S(-.42, .05, fbm(a * 30, b * 30, v * 13, 309, 3)))
            c = over(c, OLD * 1.1, .74 * runs)
            fresh = S(.020, .004, gap) * on * S(-.12, .10, n1 + .5 * n2 + .05 * (v < lip))
            c = over(c, FRESH, .88 * fresh)
            r = np.where(fresh > .4, .16, r - .22 * smear)
            r = np.where(lips > .5, np.minimum(r, .42), r)
            c = over(c, GUM * .55, 1.0 * hollow)
            r = np.where(hollow, .24, r)
        elif name == "Eyes":
            E = np.stack([qa - EY[0], b - EY[1], v - EY[2]], 1)
            off = np.hypot(E[:, 0], E[:, 2])
            c = MILK * (1 + .05 * fine)[:, None] * (1 - .42 * S(.02, .105, E[:, 2]) - .10 * S(.05, .11, off))[:, None]
            c = over(c, np.array([.500, .520, .540]), .42 * S(.075, .030, off))                                                          # the ghost of what looked out of it
            th = np.arctan2(E[:, 2], E[:, 0])
            net = np.clip(np.sin(th * 13 + 5 * noise(th * 2, off * 22, 0 * off, 61)) - .80 + .35 * noise(th * 7, off * 30, 0 * off, 63), 0, 1) * 3
            c = over(c, RAW * 1.1, .70 * net * S(.050, .100, off))
            c = over(c, RAW * 1.1, .62 * S(.086, .114, off))
            r, h, deep = np.full(len(P), .055), h * 0, .35
        elif name == "Teeth":
            row = v - body.LIP + .010
            up = row > 0
            tip = np.where(up, .072 - row, .072 + row)
            c = TOOTH * (1 + .22 * fine + .12 * wide)[:, None]
            c = over(c, np.array([.155, .085, .030]), .60 * S(.030, .006, tip) + .35 * np.clip(noise(a * 38, b * 20, v * 9, 71), 0, 1))
            gum = S(.012, .000, tip)
            tongue = (b > -.30) & ~up
            c = over(c, GUM * (.9 + .4 * fine[:, None]), np.maximum(gum, tongue))
            c = over(c, FRESH * 1.4, .55 * S(.12, .4, fbm(a * 16, b * 16, v * 16, 73, 3) + .2 * gum))
            r = np.full(len(P), .22)
        else:
            sh, el, wr = body.SHOULDER, body.ELBOW, body.WRIST
            kn, an = body.KNEE, body.ANKLE
            for j, rad, k in ((el, .22, .50), (wr, .17, .42), (kn, .25, .52), (an, .20, .45)):
                c = over(c, BRUISE * 1.7, k * np.exp(-(np.linalg.norm(P - j, axis=1) / rad) ** 2) * (.6 + .5 * q["blot"]))
            c = over(c, BRUISE * 1.5, .34 * S(.18, .02, q["m"]) * S(.30, .55, y) * S(4.6, 5.0, z))                                       # along the spine
            c = over(c, BLUE * .8, .36 * S(6.0, 5.4, z) * S(4.7, 5.1, z) * S(.35, .0, y))                                              # nothing in the belly
            hand, foot = S(3.6, 2.3, z) * S(1.5, 1.75, x), S(1.3, .15, z) * S(1.5, 1.2, x)
            c = over(c, PINK * .62, .34 * np.maximum(S(2.75, 2.2, z) * S(1.5, 1.75, x), foot))
            mud = np.maximum(S(3.2, 1.7, z) * S(1.5, 1.75, x), S(1.1, .0, z) * S(1.5, 1.2, x))
            mud = np.maximum(mud, .75 * G(np.linalg.norm(P - kn - V(0, -.12, 0), axis=1), .22))
            patch = S(-.30, .35, fbm(x * 5, y * 5, z * 3.5, 401, 4) + .75 * mud - .30)
            c = over(c, DIRT * (1 + .4 * fine)[:, None], .88 * mud ** .7 * patch + .45 * q["crease"] * mud)
            r = r + .14 * mud * patch
            nail = np.zeros(len(P))
            for p, rr in body.FINGERS.values():
                a0, b0 = np.array(p[2]), np.array(p[3])
                d = (b0 - a0) / np.linalg.norm(b0 - a0)
                s = (P - b0) @ d
                nail = np.maximum(nail, S(-.105, -.090, s) * (np.linalg.norm(P - b0, axis=1) < .17) * np.where(s > .02, 1, S(.10, .45, -N[:, 1])) * (np.hypot(x - b0[0], 0) < rr * .62))
            for tx, ty, tr in body.TOES:
                nail = np.maximum(nail, S(ty + .070, ty + .055, y) * S(.4, .6, N[:, 2] - .3 * N[:, 1]) * (np.abs(x - tx) < tr * .72) * (z < .2) * (x < 1.2))
            c = over(c, NAIL * (1 + .35 * fine)[:, None], .92 * nail)
            c = over(c, DIRT * .7, .75 * nail * S(.1, .5, fbm(x * 20, y * 20, z * 20, 403, 3) + .25))
            r = np.where(nail > .5, .36, r)
        shade = .04 + .96 * np.clip(ao, 0, 1) ** 1.35
        c = c * (1 - deep + deep * shade)[:, None]
        C.col[m], C.rough[m], C.H[m] = np.clip(c, 0, 1) ** (1 / 2.2), np.clip(r, .04, 1), h
        print(name, m.sum(), c.mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    C.save()


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    run(a[0], a[1])
