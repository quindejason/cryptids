"""What Krampus carries: the basket on his back with its straps, rusty chains, six bells, and a bundle of birch. Built from strips of one
painted picture.   gear.py OUT paint   draws Gear_color, _normal, _rough and _metal.   rig.py calls build()."""
import sys, os, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit
from shape import Shape, V, unit, frame
from sculpt import spline

ROWS = {"wicker": 768, "leather": 320, "rope": 192, "iron": 256, "bell": 256, "bark": 160, "cord": 96}


def T():
    out, y = {}, 0
    for n, h in ROWS.items():
        out[n] = (y / 2048, (y + h) / 2048)
        y += h
    return out


# ---------------------------------------------------------------- the picture
def paint(out):
    from pictures import Rows, S, rng, grain, step, mix, rgb, flat
    P = Rows(ROWS)
    u = np.arange(S)[None, :] / S
    v = lambda h: np.arange(h)[:, None] / h
    # wicker: once round the basket is one width. Weavers go over one stake and under the next
    h = ROWS["wicker"]
    lines, stakes = 38, 44
    y = v(h) * lines + .10 * grain(h, 6, 3)
    row, fy = np.floor(y).astype(int), y % 1
    x = u * stakes + .06 * grain(h, 3, 5)
    k, fx = np.floor(x).astype(int), x % 1
    over = ((k + row) % 2 == 0)
    bow = np.cos((fx - .5) * np.pi)
    weave = np.sqrt(np.clip(1 - ((fy - .5) / .47) ** 2, 0, 1))
    hw = weave * np.where(over, .55 + .45 * bow, .52 - .50 * bow)
    stake = np.sqrt(np.clip(1 - ((fx - .5) / .17) ** 2, 0, 1)) * .62
    top = hw >= stake
    height = np.where(top, hw, stake)
    tone = np.random.default_rng(4).normal(1, .20, (lines + 3, 1))[np.clip(row, 0, lines + 2)][..., 0]
    piece = np.random.default_rng(5).normal(1, .10, (lines + 3, 7))[np.clip(row, 0, lines + 2), (k // 7) % 7]
    c = np.where(top[..., None], rgb(92, 67, 48), rgb(66, 47, 34)) * (tone * piece)[..., None]
    c = c * (1 + .16 * grain(h, 90, 260))[..., None] * (.22 + .78 * np.clip(height * 1.25, 0, 1) ** .8)[..., None]
    c = mix(c, rgb(38, 30, 26) * np.ones_like(c), .5 * step(.4, 2.0, grain(h, 5, 5)))
    P.lay("wicker", c, height * 6 + .25 * grain(h, 120, 260), 1.0, .72 - .1 * height)
    # leather, cracked and rubbed bare at the edges; the strip is one strap wide
    h = ROWS["leather"]
    y = v(h)
    edge = np.minimum(y, 1 - y)
    crack = np.clip(1 - np.abs(grain(h, 60, 90)) * 5, 0, 1) * step(-.5, 1.2, grain(h, 8, 8))
    c = flat(h, 80, 54, 38) * (1 + .20 * grain(h, 12, 12) + .10 * grain(h, 200, 200))[..., None]
    c = mix(c, rgb(150, 112, 78) * np.ones_like(c), .55 * step(.10, .015, edge) + .22 * step(.8, 2.2, grain(h, 30, 40)))
    c = c * (1 - .55 * crack)[..., None]
    seam = step(.012, .004, np.abs(edge - .11))
    stitch = seam * step(.25, .35, np.abs((u * 110) % 1 - .5) * 2)
    c = c * (1 - .5 * seam)[..., None]
    c = mix(c, rgb(172, 146, 108) * np.ones_like(c), .8 * stitch)
    P.lay("leather", c, 1.2 * step(0, .05, edge) - 1.2 * crack - .8 * seam + 1.2 * stitch + .2 * grain(h, 200, 200), 1.0, .58 + .2 * crack)
    # rope: strands on a slant
    h = ROWS["rope"]
    w = (u * 26 + v(h) * 3) % 1
    f = np.sqrt(np.clip(1 - ((w - .5) / .5) ** 2, 0, 1))
    hair = grain(h, 60, 300)
    c = flat(h, 102, 78, 56) * (.28 + .72 * f)[..., None] * (1 + .16 * hair + .14 * grain(h, 8, 4))[..., None]
    P.lay("rope", c, f * 7 + .5 * hair, 1.0, .85)
    # iron: rust with a few spots that are still metal
    h = ROWS["iron"]
    rust, pit = grain(h, 30, 30), np.clip(grain(h, 110, 110) - .7, 0, 2)
    c = mix(flat(h, 78, 56, 44), rgb(132, 94, 68) * np.ones((h, S, 1), np.float32), step(-.6, 1.6, rust))
    bare = step(1.0, 1.9, grain(h, 50, 50))
    c = mix(c, rgb(118, 108, 100) * np.ones_like(c), .7 * bare) * (1 - .30 * np.clip(pit, 0, 1) + .08 * grain(h, 250, 250))[..., None]
    P.lay("iron", c, -1.4 * pit + .4 * rust, 1.0, .72 - .28 * bare, .30 + .5 * bare)
    # bells: old bronze, hammered. v runs round the bell and u down its side
    h = ROWS["bell"]
    dent, green = grain(h, 26, 26), step(.7, 2.2, grain(h, 9, 14))
    c = flat(h, 88, 74, 58) * (1 + .16 * dent + .10 * grain(h, 200, 200) + .08 * grain(h, 30, 60))[..., None]
    c = mix(c, rgb(46, 39, 33) * np.ones_like(c), .7 * step(.0, 1.6, grain(h, 14, 20)))
    c = mix(c, rgb(84, 98, 80) * np.ones_like(c), .35 * green)
    P.lay("bell", c, 1.2 * dent - 1.2 * np.clip(grain(h, 100, 100) - 1.1, 0, 2), 1.0, .50 + .10 * dent + .2 * green, .60 - .4 * green)
    # birch twigs: red-brown, with pale marks across
    h = ROWS["bark"]
    c = flat(h, 98, 74, 56) * (1 + .20 * grain(h, 10, 60) + .10 * grain(h, 200, 200))[..., None]
    mark = step(1.1, 1.7, grain(h, 160, 24))
    c = mix(c, rgb(166, 146, 122) * np.ones_like(c), .55 * mark)
    P.lay("bark", c, .8 * grain(h, 12, 80) + mark, 1.0, .75)
    h = ROWS["cord"]
    w = (u * 70 + v(h) * 2) % 1
    f = np.sqrt(np.clip(1 - ((w - .5) / .5) ** 2, 0, 1))
    P.lay("cord", flat(h, 170, 138, 92) * (.35 + .65 * f)[..., None] * (1 + .14 * grain(h, 100, 100))[..., None], f * 4, 1.0, .85)
    half = lambda a: a.reshape(S // 2, 2, S // 2, 2, -1).mean((1, 3)).squeeze()
    n = half(P.normal) * 2 - 1
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    for k, a in (("color", half(P.color)), ("normal", n * .5 + .5), ("rough", half(P.rough)), ("metal", half(P.metal))):
        kit.save(out + "/Gear_%s.png" % k, a)


# ---------------------------------------------------------------- basket. Its axis leans back at the top edge, as on the sheet.
# Wider and deeper than on the sheet: a grown person goes in (Brady, 26 Dec 2026). The side against his back stays where it was.
# Brady, 27 Dec 2026: it "isn't big enough to fit a player so u don't actually see their full body fall in". A blocky avatar is 4 studs
# across the shoulders and, curled up, 3.2 to 3.9 high. 28 Dec 2026: at 4.6 by 3.5 with a narrow foot the knees still came through the wicker. Measured with a blocky
# body and one of 6.7 studs: 5.1 by 3.9 at the rim and 4.1 by 3.2 at the foot leave both of them a hand's breadth all round. Nothing is hidden by a trick any more
TOP, LOW = V(0, 2.32, 8.95), V(0, 3.05, 4.50)
WIDE, DEEP = (2.05, 2.36, 2.55), (1.60, 1.82, 1.95)                            # half its width and half its depth: at the foot, in the middle, at the rim
AX = unit(TOP - LOW)
SIDE = V(1, 0, 0)
BACK = unit(np.cross(AX, SIDE)) * -1
BACK = BACK if BACK[1] > 0 else -BACK


def hoop(t, more=0.0, n=30, rows=None):
    """A ring of points round the basket, t = 0 at the bottom, 1 at the rim."""
    rx, ry = np.interp(t, [0, .5, 1], WIDE) + more, np.interp(t, [0, .5, 1], DEEP) + more
    c = LOW + (TOP - LOW) * t
    a = np.linspace(0, 2 * np.pi, n + 1)
    return c + np.outer(np.cos(a), SIDE) * rx + np.outer(np.sin(a), BACK) * ry


def basket(t):
    s = Shape("Basket")
    lv = [0, .2, .4, .6, .8, 1.0]
    v0, v1 = t["wicker"][0] + .003, t["wicker"][1] - .003
    out = np.array([hoop(q, 0, 24) for q in lv[::-1]])
    mid = lambda p, n: unit(p - (LOW + AX * np.dot(p - LOW, AX)))
    s.sheet(out, (0, v0, 1, v1), lambda p, n: mid(p, n) * (1 if np.dot(n, mid(p, n)) > 0 else -1))
    s.sheet(np.array([hoop(q, -.07, 16)[::-1] for q in (1.0, .5, .04)]), (0, v0, 1, v1))
    e = hoop(0, 0, 24)[:-1]
    s.add(np.concatenate([[LOW], e]), [-AX] * 25, [(0, 1 + (i + 1) % 24, 1 + i) for i in range(24)], [((0, v0 + .1), ((i + 1) / 24, v1), (i / 24, v1)) for i in range(24)])
    e = hoop(.05, -.07, 16)[:-1]
    s.add(np.concatenate([[LOW + AX * .15], e]), [AX] * 17, [(0, 1 + i, 1 + (i + 1) % 16) for i in range(16)], [((0, v0 + .1), (i / 16, v1), ((i + 1) / 16, v1)) for i in range(16)])
    for q, r in ((1.0, .090), (.0, .060)):                                                             # the rope sits on the edge: a hair higher and light comes in under it
        s.tube(hoop(q, .0, 24) + AX * .02, r, t["rope"], 6, caps=False, scale=2.4)
    for q in (.86, .14):                                                                              # two leather bands, each with a buckle at the back
        a, b = hoop(q + .035, .030, 24), hoop(q - .035, .030, 24)
        s.sheet(np.array([a, b]), (0, t["leather"][0] + .004, 1.6, t["leather"][1] - .004), lambda p, n: mid(p, n))
        at = (hoop(q, .055, 24)[6])
        buckle(s, t, at, mid(at, None), SIDE, .20, .30)
    return s


def buckle(s, t, at, out, along, high, wide):
    """A frame with a pin."""
    up = unit(np.cross(out, along))
    c = [at + along * x * wide / 2 + up * y * high / 2 for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))]
    for a, b in zip(c, c[1:]):
        s.tube([a, b], .020, t["iron"], 4, caps=False)
    s.tube([at - along * wide / 2, at + out * .02, at + along * wide / 2], .014, t["iron"], 3, caps=False)


def strap(s, t, pts, out, wide=.20, thick=.030):
    """A flat band through points. out(p) = away from his body."""
    P, _ = spline(pts, [1] * len(pts), 5)
    d = np.gradient(P, axis=0)
    N = np.array([unit(out(p) - unit(q) * np.dot(out(p), unit(q))) for p, q in zip(P, d)])
    B = np.array([np.cross(unit(q), n) for q, n in zip(d, N)])
    long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]) / 2.4
    a, b = t["leather"][0] + .004, t["leather"][1] - .004
    n = len(P)
    for side, lift in ((1, thick), (-1, 0)):
        p = np.concatenate([P + B * wide / 2 + N * lift, P - B * wide / 2 + N * lift])
        f, uv = [], []
        for i in range(n - 1):
            q = (i, i + 1, n + i + 1, n + i)
            w = ((long[i], a), (long[i + 1], a), (long[i + 1], b), (long[i], b))
            turn = np.dot(np.cross(p[q[1]] - p[q[0]], p[q[2]] - p[q[0]]), N[i] * side) > 0
            f.append(q if turn else q[::-1])
            uv.append(w if turn else w[::-1])
        s.add(p, np.concatenate([N, N]) * side, f, uv)
    return P, N, B


def link(s, t, at, d, n, long=.275, wide=.170, r=.032):
    """One link of a chain: an oval ring along d that lies flat to n."""
    d = unit(d)
    n = unit(n - d * np.dot(n, d))
    b = np.cross(d, n)
    h = long / 2 - wide / 2
    ring = []
    for i in range(9):
        a = 2 * np.pi * i / 8 + np.pi / 8
        ring.append(at + b * math.cos(a) * wide / 2 + d * (math.sin(a) * wide / 2 + (h if math.sin(a) > 0 else -h)))
    s.tube(ring, r, t["iron"], 4, caps=False, side=n, scale=1.3)


def chain(s, t, pts, out, g, gap=.208, start=0):
    """Links along a curve, each turned a quarter from the last. Returns their middles."""
    P, _ = spline(pts, [1] * len(pts), 14)
    long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
    at = np.arange(gap / 2, long[-1], gap)
    C = np.stack([np.interp(at, long, P[:, k]) for k in range(3)], 1)
    D = np.gradient(C, axis=0) if len(C) > 1 else [P[-1] - P[0]]
    for i, (c, d) in enumerate(zip(C, D)):
        o = unit(out(c))
        q = np.cross(unit(d), o)
        a = (np.pi / 4 if (i + start) % 2 else -np.pi / 4) + g.normal(0, .16)
        link(s, t, c + o * .02, d + g.normal(0, .06, 3), o * math.cos(a) + q * math.sin(a))
    return C


def bell(s, t, top, size, turn=0.0):
    """Hangs from `top`: a loop, the bell and its clapper. size = how high it is."""
    h, r = size, size * .44
    top = V(*top)
    a = np.linspace(0, 2 * np.pi, 7)
    s.tube([top + V(math.cos(q) * .045, 0, math.sin(q) * .06 - .05) for q in a], .017, t["iron"], 4, caps=False)
    z = top[2] - .10
    prof = [(0, .05), (.03, .30), (.08, .52), (.22, .62), (.50, .70), (.72, .80), (.86, .95), (.93, 1.06), (1.0, 1.05), (.98, .92), (.80, .72), (.40, .55)]
    s.tube([V(top[0], top[1], z - h * q) for q, _ in prof], [r * w for _, w in prof], t["bell"], 12, caps=False, scale=9, side=(math.cos(turn), math.sin(turn), 0))
    s.tube([V(top[0], top[1], z - h * .5), V(top[0], top[1], z - h * .95)], .016, t["iron"], 3, caps=False)
    s.tube([V(top[0], top[1], z - h * q) for q in (.88, .95, 1.06, 1.10)], [.01, .055, .055, .01], t["iron"], 6, caps=False)


# ---------------------------------------------------------------- birch, as it lies in the right hand of the resting body: thick ends behind, twigs in front
GRIP = V(-2.06, -.24, 4.02)


def birch(t):
    s = Shape("Birch")
    g = np.random.default_rng(23)
    d = unit(V(-.02, -1, .02))
    a, b = frame(d)
    tie = GRIP + d * .95                                                        # where the cord holds it together, in front of the fist
    for i in range(17):
        q = 2 * np.pi * i / 17 * 2.4
        rr = .135 * math.sqrt((i + .5) / 17)
        c = (a * math.cos(q) + b * math.sin(q))
        tail = GRIP - d * (.95 + g.uniform(-.12, .28)) + c * (rr + .05 + g.uniform(0, .05))
        fan = (.10 + .62 * math.sqrt((i + .5) / 17)) * g.uniform(.75, 1.15)
        long = g.uniform(2.5, 3.6)
        bend = a * g.normal(0, .10) + b * g.normal(0, .10)
        tip = tie + d * long + c * fan + bend * 2
        mid1, mid2 = tie + d * long * .33 + c * fan * .26 + bend, tie + d * long * .68 + c * fan * .62 - bend * .6
        r0 = g.uniform(.034, .046)
        s.tube([tail, GRIP + c * rr, tie + c * rr * .92, mid1, mid2, tip], [r0 * 1.1, r0 * 1.05, r0, r0 * .82, r0 * .55, .006], t["bark"], 4, scale=3.0)
        for w in range(4):                                                      # side twigs
            k = g.uniform(.10, .92)
            p0 = mid1 + (mid2 - mid1) * k / .5 if k < .5 else mid2 + (tip - mid2) * (k - .5) / .5
            e = unit(d + c * g.uniform(.1, .5) + a * g.normal(0, .34) + b * g.normal(0, .34))
            l = g.uniform(.45, 1.15) * (1.15 - .5 * k)
            kink = a * g.normal(0, .05) + b * g.normal(0, .05)
            s.tube([p0, p0 + e * l * .5 + kink, p0 + e * l], [r0 * .48, r0 * .34, .005], t["bark"], 3, caps=False, scale=3.0)
    for at, r in ((tie, .165), (tie - d * .05, .168), (tie + d * .05, .160), (tie + d * .10, .158), (GRIP - d * .62, .165), (GRIP - d * .67, .168), (GRIP - d * .57, .163)):
        q = [at + (a * math.cos(w) + b * math.sin(w)) * r + d * .012 * math.sin(w) for w in np.linspace(0, 2 * np.pi, 13)]
        s.tube(q, .024, t["cord"], 4, caps=False, scale=1.5)
    for sg in (-1, 1):                                                           # loose ends of the cord
        p = GRIP - d * .62 - b * .15 * 1
        s.tube([p, p + a * .10 * sg - V(0, 0, .12), p + a * .16 * sg - V(0, 0, .30)], .014, t["cord"], 3, caps=False, scale=1.5)
    return s


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    if a[1] == "paint":
        paint(a[0])
