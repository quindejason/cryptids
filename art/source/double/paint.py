"""Paints the Skinwalker without a sheet: a sallow human face on something grey, and its hair. Colours are linear light. paint.py OUT Face | Skin | Fur
The skin (folds full of dirt, pale over the bones, hands that die off to black) is done as in ../skinwalker/paint.py."""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from sculpt import fbm, noise, ridged, V
from project import Canvas
from fur import draw

S, G = body.S, body.G
C3 = lambda *c: np.array(c)
ASH, CLAY, PINK, BLUE = C3(.330, .300, .270), C3(.250, .205, .160), C3(.330, .200, .175), C3(.170, .185, .215)            # the thing itself
WAX, TALLOW = C3(.600, .520, .420), C3(.430, .330, .215)                                                                  # the face that isn't its own
BRUISE, VEIN, DIRT, SOOT = C3(.110, .075, .090), C3(.125, .130, .185), C3(.050, .038, .029), C3(.020, .017, .016)
RAW, FRESH, OLD = C3(.200, .045, .036), C3(.110, .008, .006), C3(.070, .013, .009)
TOOTH, GUM, SHINE = C3(.430, .310, .140), C3(.120, .032, .028), C3(.93, .90, .66)


def over(c, new, k):
    k = np.reshape(np.clip(k, 0, 1), (-1, 1))
    return c * (1 - k) + new * k


def skin(P, N, ao, edge):
    x, y, z = P.T
    pore = fbm(x * 34, y * 34, z * 34, 201, 2)
    fine, wide = fbm(x * 11, y * 11, z * 11, 203, 4), fbm(x * 1.3, y * 1.3, z * 1.1, 205, 3)
    streak = fbm(x * 8, y * 8, z * 1.1, 221, 4)
    blot = np.clip(fbm(x * 2.6, y * 2.6, z * 2.2, 207, 4) * 2.4, 0, 1)
    pink = np.clip(fbm(x * 1.9 + 7, y * 1.9, z * 1.7, 209, 3) * 2.2, 0, 1)
    livid = np.clip(fbm(x * 1.5 + 20, y * 1.5, z * 1.2, 217, 4) * 3.0 - .25, 0, 1)
    speck = np.clip(noise(x * 23, y * 23, z * 23, 213) - .55, 0, 1) * 2.3
    a, b = np.clip(ridged(x * 2.2, y * 2.2, z * 1.3, 31, 3) - .80, 0, 1) * 5, np.clip(ridged(x * 4.6, y * 4.6, z * 2.4, 35, 2) - .84, 0, 1) * 6
    c = ASH * (1 + .36 * wide + .18 * fine + .10 * pore)[:, None]
    c = over(c, CLAY * .8, .70 * blot)
    c = over(c, PINK * .62, .40 * pink)
    c = over(c, BRUISE * 1.25, .78 * livid)
    c = over(c, BLUE * .8, .46 * np.clip(-wide * 1.8, 0, 1))
    c = over(c, VEIN * .8, .60 * a + .50 * b)
    c = over(c, BRUISE * .9, .34 * speck)
    crease = np.clip(-edge, 0, 1)
    c = over(c, DIRT * .55, .92 * crease ** .8)
    c = over(c, DIRT * 1.1, .70 * np.clip(streak * 2.3 - .10, 0, 1))
    c = over(c, ASH * 1.6, .60 * np.clip(edge - .12, 0, 1))
    r = .60 + .08 * wide + .09 * fine + .06 * pore
    h = .0022 * fine + .0020 * pore - .0026 * np.clip(ridged(x * 9, y * 9, z * 9, 211, 2) - .78, 0, 1) * 4
    return c, r, h, dict(fine=fine, wide=wide, blot=blot, pore=pore, crease=crease, streak=streak, livid=livid)


def face(P, N, ao, edge, c, r, h, q):
    a, b, v = body._local(*P.T)
    m, fine, wide = np.abs(a), q["fine"], q["wide"]
    front = S(.02, -.16, b)
    human = S(1.03, .985, body.edge(a, v) + .05 * noise(a * 7, b * 7, v * 7, 12)) * S(.17, .05, b)          # where the human face ends
    c = over(c, SOOT * 1.2, .92)                                                                            # under it: the thing itself, and hair grows on that
    f = WAX * (1 + .26 * wide + .16 * fine + .08 * q["pore"])[:, None]
    f = over(f, TALLOW, .72 * q["blot"])
    f = over(f, BRUISE * 1.5, .40 * q["livid"])
    f = over(f, VEIN * 1.2, .34 * np.clip(ridged(a * 4.6, b * 4.6, v * 4.6, 37, 2) - .84, 0, 1) * 6)
    f = over(f, DIRT * .7, .90 * q["crease"] ** .8)
    f = over(f, DIRT * 1.6, .40 * np.clip(q["streak"] * 1.9 - .05, 0, 1))
    f = over(f, WAX * 1.15, .40 * np.clip(edge - .15, 0, 1))
    c = over(c, f, human)
    rim = G(body.edge(a, v) + .05 * noise(a * 7, b * 7, v * 7, 12) - 1.0, .020) * S(.17, .05, b)               # dried at the edge, like the edge of a cut
    c = over(c, OLD * 1.1, .80 * rim)
    c = over(c, DIRT, .45 * human * S(.80, 1.0, body.edge(a, v)))
    ev = v - body.EYE[2] + body.SLIP * (a > 0)
    near = np.hypot((m - .146) / 1.10, ev - .004)
    c = over(c, BRUISE * .75, .85 * np.exp(-(near / .185) ** 4) * front)
    c = over(c, SOOT * .5, .98 * np.exp(-(near / .118) ** 6) * front)                                      # two holes
    c = over(c, BRUISE * .40, .85 * G(np.hypot((m - .27) / .75, (v + .30) / 1.3), .105) * S(.12, -.08, b))     # hollow cheeks
    c = over(c, SOOT * .5, .95 * np.exp(-(np.hypot(m - .024, v + .160) / .017) ** 4) * front)                 # nostrils
    # the mouth
    qq = body.around(a, b)
    d = np.abs(v - body.lipline(qq, a)) - body.gap(qq)
    on = S(.14, .02, b)
    n1, n2 = fbm(a * 9, b * 9, v * 9, 301, 4), fbm(a * 22, b * 22, v * 15, 303, 3)
    lips = S(.034, .012, d) * S(1.08, .95, qq) * on
    c = over(c, C3(.105, .045, .038) * (1 + .4 * fine)[:, None], .88 * lips)
    torn = S(.060, .004, d) * S(.92, 1.04, qq) * S(1.50, 1.30, qq) * on
    c = over(c, RAW * (.7 + .8 * n2)[:, None], .95 * torn)
    smear = S(.16, .02, d) * S(-.05, .22, n1 + .30 * n2 + .10 * (v < body.lipline(qq, a)) + .16 * S(.6, 1.1, qq)) * on * S(1.6, 1.2, qq)
    c = over(c, OLD * (1.2 + .5 * n2)[:, None], .72 * smear)
    runs = 0 * a
    for at, long, w in ((-.105, .24, .0075), (.060, .17, .0060), (.150, .29, .0080), (-.020, .11, .005)):
        way = at + .006 * np.sin(v * 31 + at * 90) + .018 * noise(v * 9, 0 * v + at * 50, 0 * v, 307)
        lip = body.lipline(qq, a) - .03
        runs = np.maximum(runs, S(w * 1.4, w * .5, np.abs(a - way)) * S(lip - long, lip - long + .03, v) * (v < lip) * S(-.10, -.18, b) * S(-.42, .05, fbm(a * 30, b * 30, v * 13, 309, 3)))
    c = over(c, OLD, .80 * runs)
    r = np.where(human > .5, r - .14, .75)
    r = r - .24 * np.maximum(smear, runs) - .22 * lips
    inside = (np.hypot(a / .182, (b + .06) / .240) < .99) & (np.abs(v + .345) < .135) & (d < .030)
    c = over(c, GUM * .30, inside)
    r = np.where(inside, .35, r)
    return c, r, h * (1 - .4 * human)


def run(out, sheet):
    t0 = time.time()
    C = Canvas(spec, out, sheet)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name)
        x, y, z = P.T
        if name == "Body":
            edge = np.clip(edge * 1.8, -1, 1)
        c, r, h, q = skin(P, N, ao, edge)
        fine, wide, deep = q["fine"], q["wide"], .94
        if name == "Head":
            c, r, h = face(P, N, ao, edge, c, r, h, q)
        elif name == "Eyes":
            a, b, v = body._local(x, y, z)
            off = np.hypot(np.abs(a) - body.EYE[0], v - body.EYE[2] + body.SLIP * (a > 0))
            c = SOOT * np.ones((len(P), 1))
            lid = S(.020, .004, v - body.EYE[2] + body.SLIP * (a > 0) - .35 * (np.abs(a) - body.EYE[0]))      # the upper lid hangs over them, lowest on the outside
            c = over(c, C3(.34, .24, .075), .9 * S(.040, .022, off) * lid)                                  # the light comes back out of them, like out of a dog's
            c = over(c, SHINE, S(.025, .012, off) * lid)
            r, h, deep = np.full(len(P), .08), h * 0, .0
        elif name == "Teeth":
            a, b, v = body._local(x, y, z)
            row = v - body.lipline(body.around(a, b), a)
            up = np.hypot(a / .204, (b + .05) / .288) > .80
            c = TOOTH * (1 + .34 * fine + .14 * wide)[:, None]
            root = np.abs(row)
            c = over(c, C3(.105, .052, .018), .75 * S(.018, .050, root) + .45 * np.clip(noise(a * 38, b * 20, v * 9, 71), 0, 1))
            c = over(c, GUM * (.8 + .4 * fine[:, None]), np.maximum(S(.052, .062, root), ~up))
            c = over(c, FRESH * 1.2, .60 * S(.10, .4, fbm(a * 16, b * 16, v * 16, 73, 3) + .25 * S(.03, .055, root)))
            r = np.full(len(P), .24)
        else:
            import rig
            wool = np.clip(rig.wool(P, N) * 1.25, 0, 1)
            for j, rad, k in ((body.ELBOW, .22, .50), (body.WRIST, .17, .42), (body.KNEE, .24, .52), (body.ANKLE, .20, .45)):
                c = over(c, BRUISE * 1.6, k * np.exp(-(np.linalg.norm(P - j, axis=1) / rad) ** 2) * (.6 + .5 * q["blot"]))
            c = over(c, BLUE * .7, .40 * S(5.0, 4.6, z) * S(3.9, 4.2, z) * S(.75, .5, y) * (x < .75))         # nothing in the belly
            arm = rig.is_arm(P)
            rot_ = np.where(arm, S(2.9, .95, z + .55 * wide + .25 * q["streak"]), S(1.75, .25, z + .45 * wide + .2 * q["streak"]))
            c = over(c, C3(.036, .026, .024) * (1 + .7 * fine)[:, None], .93 * rot_ ** 1.2)                  # hands and feet die off to black
            c = over(c, PINK * .36, .45 * rot_ * (1 - rot_) * 2.2)
            c = over(c, SOOT * 1.3, .93 * wool)                                                            # dark under the hair, so that no bald patch shows
            patch = S(-.30, .35, fbm(x * 5, y * 5, z * 3.5, 401, 4) + .4 * rot_ - .30)
            c = over(c, DIRT * (1 + .4 * fine)[:, None], .70 * rot_ ** .7 * patch)
            r = r - .10 * rot_ + .10 * rot_ * patch
            nail = np.zeros(len(P))
            for p, _ in body.FINGERS.values():
                a0, b0 = np.array(p[2]), np.array(p[3])
                L = np.linalg.norm(b0 - a0)
                s = (P - a0) @ ((b0 - a0) / L)
                nail = np.maximum(nail, S(.62, .72, s / L) * (np.linalg.norm(P - b0, axis=1) < .2))
            for tx, l, _ in body.TOES:
                nail = np.maximum(nail, S(.10 - l * 1.08 + .05, .10 - l * 1.08 + .02, y) * (np.abs(x - tx) < .06) * (z < .2) * ~arm)
            c = over(c, C3(.085, .060, .038) * (1 + .4 * fine)[:, None], .92 * nail)
            r = np.where(nail > .5, .30, r)
        shade = .02 + .98 * np.clip(ao, 0, 1) ** 2.0
        c = c * (1 - deep + deep * shade)[:, None]
        C.col[m], C.rough[m], C.H[m] = np.clip(c, 0, 1) ** (1 / 2.2), np.clip(r, .06, 1), h
        print(name, m.sum(), c.mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    C.save()


def hair(out):
    """Lank and greasy: long thin locks that stick together, black with a little rust at the tips."""
    draw(out, [dict(root=(.060, .050, .046), tip=t) for t in ((.150, .115, .090), (.120, .098, .086), (.190, .130, .090), (.105, .090, .084)) * 2], locks=9, hairs_each=12, strays=9, gather=.030, point=.012, wild=.10,
         thick=(1.2, 2.5), wave=.030, seed=33, short=.50, spread=.94)
    p = out + "/Fur_rough.png"
    a = kit.load(p)
    kit.save(p, np.clip(.50 + .25 * (a[..., 0] - .8), .38, .70))


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    hair(a[0]) if a[1] == "Fur" else run(a[0], a[1])
