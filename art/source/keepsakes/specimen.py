# specimen.py : "The specimen", a light for 249 Robux (28 Dec 2026). "Don't tap the glass."
#   python specimen.py -- <folder>        Specimen.glb, specimen_color/normal/rough/glow.png, specimen.blend
# A pressure tube out of the archive, and what is in it is awake. One eye, seven arms. It holds on to the glass, it looks at whoever comes near, and it doesn't like to be shaken.
# Pieces: Frame, Glass, Needle (of the gauge; origin: its pin), Eye (origin: its middle), Beast (skinned: Body, Mantle, two lids, seven arms of four bones). Client/Kept moves them.
import math, sys
import numpy as np
import atlas
from atlas import Thing, V, unit, X, Y, Z, L
STEEL, RUBBER, BRASS, DIAL, PLATE, RED, FLESH, SUCK, IRIS, DARK = (0, .5, .5, 1), (.5, .5, .75, .75), (.75, .5, 1, .75), (.5, .75, .75, 1), (.75, .75, 1, 1), (.5, .25, .75, .5), (0, 0, .5, .5), (.5, 0, .625, .125), (.75, 0, 1, .25), (.625, 0, .75, .125)
G = .238                                                                                       # the glass
MID, EYE, RE = V(0, .015, .86), V(0, -.058, .865), .082                                          # its head, its eye
ARMS = 7


def ringof(s, z, r, thick, cell, n=30, m=6): s.tube([(math.cos(a) * r, math.sin(a) * r, z) for a in np.linspace(0, 2 * math.pi, n + 1)], [thick] * (n + 1), cell, m)


def frame():
    s = Thing(); n = 36
    for z, w in ((0, 1), (1.5, -1)):                                                             # the caps
        rows = [(z + w * a, r) for a, r in ((.0, .002), (.002, .21), (.012, .235), (.030, .245), (.050, .245), (.056, .272), (.075, .285), (.150, .285), (.165, .275), (.172, .250), (.200, .250), (.206, .292), (.216, .300), (.250, .300), (.262, .292), (.266, .246), (.262, .20), (.250, .10), (.248, .002))]
        s.lathe(rows[::w], n, STEEL, u=3)
        for k in range(24): a = k * math.pi / 12; s.bar([(math.cos(a) * .284, math.sin(a) * .284, z + w * .082), (math.cos(a) * .284, math.sin(a) * .284, z + w * .145)], .012, .010, (-math.sin(a), math.cos(a), 0), STEEL)
        for k in range(9):                                                                      # bolts with washers through the flange
            a = k * 2 * math.pi / 9 + .17; p = (math.cos(a) * .292, math.sin(a) * .292, z + w * .264); s.bead(p, .020, BRASS, (0, 0, w), .25, 10); s.bead((p[0], p[1], p[2] + w * .004), .014, STEEL, (0, 0, w), .9, 6)
        ringof(s, z + w * .268, .243, .011, RUBBER)
    for k in range(4):                                                                          # rods, with springs on them
        a = k * math.pi / 2 + math.pi / 4; c, d = math.cos(a) * .282, math.sin(a) * .282; s.tube([(c, d, .24), (c, d, .75), (c, d, 1.26)], [.011] * 3, STEEL, 8)
        for z0 in (.27, 1.13): s.tube([(c + math.cos(q) * .018, d + math.sin(q) * .018, z0 + q * .0042) for q in np.linspace(0, 24, 49)], [.0045] * 49, BRASS, 4)
        for z0 in (.375, 1.125): s.bead((c, d, z0), .017, RUBBER, Z, 1, 8)
    # on top: a valve with its wheel, the gauge, a hose that runs down the outside
    s.lathe([(1.498, .075), (1.515, .078), (1.522, .050), (1.560, .042), (1.566, .054), (1.580, .054), (1.586, .030), (1.615, .018), (1.640, .016)], 12, BRASS)
    s.tube([(math.cos(a) * .078, math.sin(a) * .078, 1.628) for a in np.linspace(0, 2 * math.pi, 25)], [.011] * 25, RED, 7)
    for k in range(5): a = k * 1.2566; s.tube([(0, 0, 1.632), (math.cos(a) * .04, math.sin(a) * .04, 1.626), (math.cos(a) * .078, math.sin(a) * .078, 1.628)], [.010, .007, .008], RED, 6)
    s.bead((0, 0, 1.630), .018, BRASS, Z, .9, 8)
    dial(s, V(0, -.312, 1.385)); plate(s)
    s.tube([(.10, .06, 1.50), (.14, .09, 1.545), (.21, .15, 1.555), (.275, .20, 1.50), (.300, .215, 1.38), (.305, .205, 1.20), (.315, .180, .95), (.310, .200, .70), (.318, .205, .45), (.300, .205, .22), (.255, .185, .12)], [.019] * 11, RUBBER, 10)
    for p, q in (((.10, .06, 1.49), (.11, .068, 1.525)), ((.292, .208, .14), (.25, .18, .11))): s.tube([p, q], [.026, .026], BRASS, 8)
    for z in (1.05, .58): s.bar([(.300, .150, z), (.340, .180, z), (.330, .222, z), (.295, .235, z), (.262, .205, z)], .010, .003, Z, STEEL)
    # the grip at its back, wound with tape
    s.tube([(-.05, .285, 1.36), (-.05, .37, 1.33), (-.05, .400, 1.25), (-.05, .402, .75), (-.05, .400, .27), (-.05, .37, .17), (-.05, .285, .14)], [.018, .019, .019, .019, .019, .019, .018], STEEL, 8)
    s.tube([(-.05 + math.cos(q) * .004, .402 + math.sin(q) * .004, .50 + q * .0067) for q in np.linspace(0, 75, 90)], [.026 + .003 * math.sin(q * 2) for q in np.linspace(0, 75, 90)], RUBBER, 9)
    # where it once hit the glass from inside, somebody put tape over it
    for a0, a1, z0, z1 in ((-.62, -.05, .53, .73), (-.60, -.08, .73, .55)):
        pts = [(a0 + (a1 - a0) * t, z0 + (z1 - z0) * t) for t in np.linspace(0, 1, 9)]; last = None
        for i, (a, z) in enumerate(pts):
            row = [s.put((math.cos(a) * (G + .0035), math.sin(a) * (G + .0035), z + e * .021 * (1 if i % 8 else .8 + .2 * e)), ((e + 1) / 2, i / 8), RUBBER, {}) for e in (-1, 1)]
            if last: s.f.append((last[0], row[0], row[1], last[1]))
            last = row
    g = np.random.default_rng(5)
    for k in range(9):
        a, z = -.34, .635; d = k * .698 + g.uniform(-.2, .2); pts = [(a, z)]
        for _ in range(4): d += g.uniform(-.5, .5); l = g.uniform(.02, .045); pts.append((pts[-1][0] + math.cos(d) * l / G, pts[-1][1] + math.sin(d) * l))
        s.tube([(math.cos(a) * (G + .001), math.sin(a) * (G + .001), z) for a, z in pts], [.0022, .0018, .0014, .001, .0004], PLATE, 3)
    return s


def dial(s, c):
    rows = [(.040, .058), (.012, .062), (-.004, .066), (-.012, .066), (-.014, .058), (-.006, .055)]; last = None
    for i, (y, r) in enumerate(rows):
        row = [s.put(c + V(math.cos(a) * r, y, math.sin(a) * r), (k / 20, i / 5), BRASS, {}) for k, a in enumerate(np.linspace(0, 2 * math.pi, 21))]
        if last: s.f += [(last[k], row[k], row[k + 1], last[k + 1]) for k in range(20)]
        last = row
    m = s.put(c + V(0, -.006, 0), (.5, .5), DIAL, {}); ids = [s.put(c + V(math.cos(a) * .056, -.006, math.sin(a) * .056), (.5 + .48 * math.cos(a), .5 + .48 * math.sin(a)), DIAL, {}) for a in np.linspace(0, 2 * math.pi, 21)]; s.f += [(m, ids[k], ids[k + 1]) for k in range(20)]


def plate(s):                                                                                   # a number plate nobody has filled in, bent round the lower cap
    A = np.linspace(-.42, .42, 9) - math.pi / 2; last = None
    for i, a in enumerate(A):
        row = [s.put((math.cos(a) * r, math.sin(a) * r, z), (i / 8, v), PLATE, {}) for r, z, v in ((.294, .075, 0), (.300, .080, .04), (.300, .146, .96), (.294, .151, 1))]
        if last: s.f += [(last[k], row[k], row[k + 1], last[k + 1]) for k in range(3)]
        last = row
    for a in (A[0] + .05, A[-1] - .05): s.bead((math.cos(a) * .300, math.sin(a) * .300, .113), .009, BRASS, (math.cos(a), math.sin(a), 0), .7, 7)


def glass():
    s = Thing(); s.lathe([(.25, G), (.5, G), (.75, G), (1., G), (1.25, G)], 40, PLATE); return s


def needle():
    s = Thing(); s.bar([(0, 0, -.014), (0, 0, .010), (0, 0, .044)], .0035, .0015, X, DARK); s.bead((0, -.001, 0), .007, BRASS, (0, -1, 0), .6, 8); return s


def eye():
    """looks along -y; its picture lies flat on its front"""
    s = Thing(); last = None; n = 28
    for i, t in enumerate(np.linspace(0, math.pi, 15)):
        row = []
        for k in range(n + 1):
            a = 2 * math.pi * k / n; r = math.sin(t) * RE; y = -math.cos(t) * RE - .010 * math.exp(-(t / .42) ** 2)                # with a cornea on it
            row.append(s.put((math.cos(a) * r, y, math.sin(a) * r), (.5 + math.cos(a) * min(t / 1.9, .49), .5 + math.sin(a) * min(t / 1.9, .49)), IRIS, {}))
        if last: s.f += [(last[k], last[k + 1], row[k + 1], row[k]) for k in range(n)]
        last = row
    return s


def arm(i):
    """the middle line of an arm at rest: out to the glass, down along it, and its tip rolled up"""
    a = -math.pi / 2 + (i + .5) * 2 * math.pi / ARMS; o, t = V(math.cos(a), math.sin(a), 0), V(-math.sin(a), math.cos(a), 0); long = 1 + .16 * math.sin(i * 2.3); P = []
    for u in np.linspace(0, 1, 25):
        if u < .72: q = u / .72; r = .060 + .118 * math.sin(min(1, q * 1.25) * math.pi / 2) - .02 * q; z = .765 - .36 * long * q ** 1.15 + .025 * math.sin(q * math.pi); side = .05 * math.sin(q * 3.1 + i) * q
        else: q = (u - .72) / .28; c = q * 4.6; k = .052 * (1 - .62 * q); r = .158 - .052 + k * math.cos(c) - (.052 - .052) + 0; z = .765 - .36 * long - k * math.sin(c); side = .05 * math.sin(3.1 + i) + .02 * q
        P.append(MID * (1, 1, 0) * .4 + o * r + t * side + V(0, 0, z))
    return P, o


BONES = {"Body": (None, (0, .015, .80), (0, .015, .92)), "Mantle": ("Body", (0, .03, .94), (0, .06, 1.12)), "LidU": ("Body", tuple(EYE), tuple(EYE + V(0, -.05, .07))), "LidD": ("Body", tuple(EYE), tuple(EYE + V(0, -.05, -.07)))}
CUT = (0, 6, 12, 18, 24)
for i in range(ARMS):
    P = arm(i)[0]
    for k in range(4): BONES["A%d%d" % (i + 1, k + 1)] = ("Body" if k == 0 else "A%d%d" % (i + 1, k), tuple(P[CUT[k]]), tuple(P[CUT[k + 1]]))


def beast():
    s = Thing(); g = np.random.default_rng(9)
    # head and mantle: a sack that leans back, thick brows over the eye, warts
    rows = [(.715, .045, .055, .02), (.730, .080, .085, .02), (.765, .100, .100, .015), (.805, .118, .110, .015), (.850, .128, .114, .018), (.900, .126, .114, .024), (.945, .112, .108, .034), (.985, .098, .100, .046), (1.030, .096, .098, .058), (1.075, .092, .094, .068), (1.115, .076, .080, .076), (1.145, .050, .054, .082), (1.160, .018, .020, .084)]
    Zs = [r[0] for r in rows]; n = 40; j0 = len(s.v)
    fine = np.linspace(.715, 1.160, 30); R_ = [np.interp(fine, Zs, [r[k] for r in rows]) for k in (1, 2, 3)]; last = None
    for i, z in enumerate(fine):
        row = []
        for k in range(n + 1):
            a = 2 * math.pi * k / n - math.pi / 2; w = 1 + .035 * math.sin(5 * a + z * 24) * (z > .93) + .02 * math.sin(9 * a - z * 40); p = V(math.cos(a) * R_[0][i] * w, R_[2][i] + math.sin(a) * R_[1][i] * w, z)
            d = p - EYE; q = math.hypot(d[0], d[2])
            if p[1] < .02:                                                                        # a hollow for the eye, swollen all round
                p[1] += .05 * math.exp(-(q / .070) ** 4); p[1] -= .020 * math.exp(-((q - .096) / .020) ** 2) * (1.3 if d[2] > 0 else .8)
            m = min(1, max(0, (z - .93) / .09)); row.append(s.put(p, (abs(k / n * 2 - 1), i / 29 * .55 + .45), FLESH, {"Mantle": m, "Body": 1 - m} if m > .01 else {"Body": 1.}))
        if last: s.f += [(last[k], last[k + 1], row[k + 1], row[k]) for k in range(n)]
        last = row
    for _ in range(34):
        a, z = g.uniform(-.2, math.pi + .2), g.uniform(.80, 1.12); r = np.interp(z, fine, R_[0]); p = V(math.cos(a) * r, np.interp(z, fine, R_[2]) + math.sin(a) * r, z); m = min(1, max(0, (z - .93) / .09)); j = len(s.v); s.bead(p, g.uniform(.006, .016), SUCK, (math.cos(a), math.sin(a), .2), .8, 7)
        for i in range(j, len(s.v)): s.w[i] = {"Mantle": m, "Body": 1 - m}
    for e in (-1, 1):                                                                            # fins on the mantle, thin and torn
        last = None
        for i in range(17):
            t = i / 16; z = .965 + .165 * t; y = np.interp(z, fine, R_[2]) + .01; r0 = np.interp(z, fine, R_[0]) * .95; w = .085 * math.sin(math.pi * (.12 + .85 * t)) * (1 - .22 * abs(math.sin(i * .8))); row = [s.put((e * (r0 + w * u), y + .03 * u + .014 * math.sin(i * .95) * u, z + .035 * u), (.1 + .3 * u, .8 + .15 * t), FLESH, {"Mantle": 1.}) for u in (0, .5, 1)]
            if last: s.f += [(last[k], last[k + 1], row[k + 1], row[k]) for k in (0, 1)]
            last = row
    for name, up in (("LidU", 1), ("LidD", -1)):                                                  # the lids: shells round the eyeball, wide open at rest
        last = None; r = RE + .0085
        for i in range(8):
            t = math.radians(34 + 9.5 * i) if up > 0 else math.radians(44 + 8.5 * i); row = []
            for k in range(17):
                b = math.pi * (k / 16) - math.pi / 2; c = V(math.sin(b) * math.cos(t * .35 * 0), 0, 0); lift = t * math.cos(b) ** .55 if abs(math.cos(b)) > 1e-3 else 0; th = .006 * math.sin(math.pi * min(1, i / 2)) if i < 2 else .003
                d = V(math.sin(b), -math.cos(b) * math.cos(lift), up * math.cos(b) * math.sin(lift)); row.append(s.put(EYE + d * (r + (.006 if i == 0 else 0)) + V(0, 0, up * .004), (.12 + .5 * i / 7, .46 + .05 * abs(k - 8) / 8), FLESH, {name: 1.}))
            if last: s.f += [(last[k], row[k], row[k + 1], last[k + 1]) if up > 0 else (last[k], last[k + 1], row[k + 1], row[k]) for k in range(16)]
            last = row
    for i in range(ARMS):
        P, o = arm(i); n = len(P); rad = [.034 * (1 - .90 * (k / (n - 1)) ** .85) + .0025 for k in range(n)]; j = len(s.v)
        rows = []; prev = o
        for k, p in enumerate(P):
            d = unit(P[min(k + 1, n - 1)] - P[max(k - 1, 0)]); u = unit(prev - d * np.dot(prev, d)); prev = u; rows.append((tuple(p), tuple(np.cross(d, u)), tuple(u), rad[k], rad[k] * .92, d))
        def wt(k):
            q = k / 6; b = min(3, int(q)); f = q - b; N = "A%d" % (i + 1)
            if f < .3 and b > 0: h = .5 - f / .6; return {N + str(b): h, N + str(b + 1): 1 - h}
            if f > .7 and b < 3: h = (f - .7) / .6; return {N + str(b + 2): h, N + str(b + 1): 1 - h}
            if b == 0 and f < .3: h = .5 - f / .6; return {"Body": h, N + "1": 1 - h}
            return {N + str(b + 1): 1.}
        last = None
        for k, (c, r, u, a, b, d) in enumerate(rows):
            row = [s.put(V(*c) + V(*r) * a * math.cos(q) + V(*u) * b * math.sin(q), (abs(m / 10 * 2 - 1), .44 * (1 - k / (n - 1))), FLESH, wt(k)) for m, q in enumerate(np.linspace(-math.pi / 2, 1.5 * math.pi, 11))]
            if last: s.f += [(last[m], last[m + 1], row[m + 1], row[m]) for m in range(10)]
            last = row
        m = s.put(P[-1], (.5, 0), FLESH, wt(n - 1)); s.f += [(last[q], last[q + 1], m) for q in range(10)]
        for k in range(3, n - 2):                                                                # suckers in two rows, on the side to the glass
            c, r, u, a, b, d = rows[k]
            for e in (-1, 1):
                w = unit(V(*u) + V(*r) * e * .55); j = len(s.v); p = V(*c) + w * rad[k] * .92; q = rad[k] * .44; a1 = unit(np.cross(w, d)); b1 = np.cross(w, a1); s.loft([(tuple(p + w * h * q), tuple(a1), tuple(b1), q * f, q * f) for h, f in ((-.4, .9), (.45, 1), (.2, .45))], 6, SUCK, lambda c: {}, cap=False)
                for x in range(j, len(s.v)): s.w[x] = wt(k)
    return s, BONES


def picture():
    s = atlas.Sheet(1024, 21); big, mid, fine = s.big, s.mid, s.fine
    m, a, b = s.cell(STEEL); wear = np.clip(mid * .5 + big * .5 - .35, 0, 1); s.fill(STEEL, L((.085, .095, .098), (.30, .32, .32), .30 + .10 * fine) * (1 - .5 * wear)[..., None] + (wear * .5)[..., None] * V(.12, .055, .025), .34 + .35 * wear + .04 * fine, np.sin(b * 700) * .10 + wear * .7 - np.clip(fine - 1.9, 0, 1) * 2)
    m, a, b = s.cell(RUBBER); s.fill(RUBBER, L((.012, .012, .013), (.045, .043, .040), .4 + .2 * fine + .2 * mid), .8, np.sin(b * 160) * .5 + fine * .3)
    m, a, b = s.cell(BRASS); s.fill(BRASS, L((.30, .20, .075), (.09, .11, .07), np.clip(.35 + .35 * mid + .2 * big, 0, 1)), .38, mid * .4)
    m, a, b = s.cell(RED); chip = np.clip(mid + .5 * fine - 1.3, 0, 1); s.fill(RED, L((.33, .022, .014), (.10, .09, .085), chip * 2), .45, -chip * 2)
    m, a, b = s.cell(PLATE); edge = np.clip(np.maximum(abs(a - .5), abs(b - .5)) * 9 - 3.6, 0, 1); s.fill(PLATE, L((.36, .35, .30), (.16, .13, .09), .25 * mid + .2 + edge * .6), .5, edge)
    m, a, b = s.cell(DIAL); r, t = np.hypot(a - .5, b - .5), np.degrees(np.arctan2(a - .5, b - .5)); tick = ((np.abs((t + 180) % 12 - 6) > 5.0) & (r > .37) | (np.abs((t + 180) % 60 - 30) > 28.4) & (r > .30)) & (np.abs(t) < 135) & (r < .43); red = (t > 78) & (t < 135) & (r > .43) & (r < .47)
    col = np.where(tick[..., None], V(.02, .02, .02), L((.62, .58, .46), (.36, .28, .17), .3 + .25 * mid)); s.fill(DIAL, np.where(red[..., None], V(.45, .03, .02), col), .4, 0)
    # flesh: u 0 = the inside of an arm or its front, 1 = its back. v below .44 the arms (0 = the tip), above that the head
    m, a, b = s.cell(FLESH); spots = np.clip(mid * .9 + fine * .3 - .9, 0, 1); back = np.clip(a * 1.4 - .25, 0, 1); vein = np.exp(-(np.abs(big + .45 * mid) / .10) ** 2); dots = np.clip(np.cos((b * 23) * 2 * math.pi) * 1.6 - .9, 0, 1) * np.exp(-((a - .60) / .045) ** 2) * (b < .43); rim = np.clip(np.cos(b * 46 * math.pi) * 1.5 - .8, 0, 1) * np.exp(-((a - .52) / .05) ** 2) * (b > .60)
    base = L((.42, .30, .29), (.060, .070, .095), back * .9 + .15 * spots); base = base * (1 - .45 * vein * (1 - back))[..., None] + (vein * (1 - back) * .3)[..., None] * V(.18, .03, .07); g = np.clip(dots + rim, 0, 1); s.fill(FLESH, base * (1 + .10 * fine)[..., None] * (1 - g)[..., None] + g[..., None] * V(.30, 1., .72), .28 + .1 * spots, spots * .9 + fine * .3 + vein * .6, g * .9)
    m, a, b = s.cell(SUCK); s.fill(SUCK, L((.55, .40, .37), (.22, .11, .13), b * .9 + .1 * mid), .3, fine * .2)
    s.fill(DARK, V(.015, .015, .015), .5)
    m, a, b = s.cell(IRIS); x, y = (a - .5) * 1.9, (b - .5) * 1.9; r, t = np.hypot(x, y), np.arctan2(y, x); ray = .5 + .5 * np.sin(t * 46 + 5 * np.sin(t * 7) + 8 * r); slit = np.exp(-((x / (.075 * np.sqrt(np.clip(1 - (y / .40) ** 2, 0, 1)) + .006)) ** 2) ** 2) * (np.abs(y) < .41); on = r < .50
    iris = L((.75, 1., .40), (.04, .30, .20), np.clip((r - .10) / .36, 0, 1) ** .8 + .35 * (ray - .5)); white = L((.52, .47, .36), (.35, .06, .04), np.clip(np.exp(-(np.abs(big + .5 * mid) / .07) ** 2) + np.clip(r - .75, 0, 1) * 1.6, 0, 1) * .8)
    c = np.where(on[..., None], iris * (1 - .8 * np.exp(-((r - .50) / .05) ** 2))[..., None], white) * (1 - .99 * slit)[..., None]; s.fill(IRIS, c, .08, 0, np.where(on, (1 - slit) * np.clip(1.15 - r * 1.7, 0, 1) * (.65 + .35 * ray), 0) * .8); return s


if __name__ == "__main__":
    atlas.make(sys.argv[sys.argv.index("--") + 1], "specimen", "Specimen.glb", {"Frame": frame(), "Glass": glass(), "Needle": needle(), "Eye": eye(), "Beast": beast()}, picture())
