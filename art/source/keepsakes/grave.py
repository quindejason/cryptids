# grave.py : the "Grave lantern", a light for 199 Robux (28 Dec 2026). "It was lit when they dug it up."
#   python grave.py -- <folder>        GraveLantern.glb, grave_color/normal/rough/glow.png, grave.blend
# A lantern of wrought iron in the shape of a coffin, still full of the earth it lay in. A hand still holds on to it. What burns inside is no flame: it has a face.
# Pieces: Frame (iron, wax, earth, roots, the hand), Glass, Wisp (skinned, lies where it floats at rest: its face at FACE; Client/Kept lets it swim).
import math, sys
import numpy as np
import atlas
from atlas import Thing, V, unit, X, Y, Z, L
IRON, EARTH, ROOT, BONE, WAX, CLOTH, GHOST, FACE_ = (0, .5, .5, 1), (.5, .5, 1, 1), (0, 0, .25, .5), (.25, 0, .5, .25), (.25, .25, .375, .5), (.375, .25, .5, .5), (.5, 0, .75, .5), (.75, 0, 1, .5)
R = np.random.default_rng(11)
OUT = [(.175, .10), (.325, .80), (.185, 1.12)]                                                  # half the coffin: x, z
D = .185                                                                                       # half its depth
RING = [(-.175, .10), (.175, .10), (.325, .80), (.185, 1.12), (-.185, 1.12), (-.325, .80)]


def frame():
    s = Thing()
    for y in (-D, D):                                                                         # the two hexagons, bent out of one bar each
        for (a, b), (c, d) in zip(RING, RING[1:] + RING[:1]):
            s.bar([(a, y, b), (c, y, d)], .024, .017, Y, IRON)
        for x, z in RING: s.bead((x, y + math.copysign(.02, y), z), .026, IRON, (0, y, 0), .6, 8)
    for (a, b), (c, d) in zip(RING, RING[1:] + RING[:1]):                                       # nails, as in a lid
        n = 6 if abs(b - d) > .5 else 3
        for i in range(1, n):
            t = i / n
            for y in (-D, D): s.bead((a + (c - a) * t, y + math.copysign(.016, y), b + (d - b) * t), .0125, IRON, (0, y, 0), .7, 6)
    for x, z in RING: s.bar([(x, y, z) for y in np.linspace(-D, D, 5)], .017, .017, X, IRON)     # and what ties them together
    for e in (-1, 1):                                                                         # a twisted rod down the middle of each long side
        a, b = V(e * .175, 0, .10), V(e * .325, 0, .80); s.bar([a + (b - a) * t for t in np.linspace(0, 1, 26)], .013, .013, Y, IRON, .1, 3)
    # the cross on its lid, over its face, never in front of it
    y = -D - .012; s.bar([(0, y, .80), (0, y, .95), (0, y, 1.12)], .013, .009, X, IRON); s.bar([(-.245, y, .982), (0, y, .982), (.245, y, .982)], .010, .008, Z, IRON); s.bar([(-.31, y, .80), (0, y, .80), (.31, y, .80)], .013, .009, Z, IRON)
    s.lathe_ = None
    for k in range(4):
        a = k * math.pi / 2 + math.pi / 4; s.tube([(math.cos(a) * r, y - .004, .982 + math.sin(a) * r) for r in (0, .03, .055, .075)], [.010, .008, .009, .003], IRON, 6)
        for e in (-1, 1): s.tube([(math.cos(a) * .045, y - .004, .982 + math.sin(a) * .045), (math.cos(a + e * .35) * .062, y - .004, .982 + math.sin(a + e * .35) * .062), (math.cos(a + e * .7) * .058, y - .004, .982 + math.sin(a + e * .7) * .058)], [.007, .006, .002], IRON, 5)
    s.bead((0, y - .012, .982), .026, IRON, (0, -1, 0), .7, 10)
    s.bar([(-.25, D + .01, .45), (0, D + .01, .45), (.25, D + .01, .45)], .011, .008, Z, IRON); s.bar([(0, D + .01, .10), (0, D + .01, 1.12)], .011, .008, X, IRON)
    # floor, roof, the chimney with its holes, and the ring
    s.bar([(0, -D - .03, .075), (0, D + .03, .075)], .215, .022, X, IRON, .4); s.bar([(0, -D - .03, 1.135), (0, D + .03, 1.135)], .215, .020, X, IRON, .4)
    s.lathe([(1.150, .13), (1.165, .135), (1.175, .105), (1.215, .100), (1.222, .125), (1.232, .125), (1.262, .085), (1.300, .040), (1.318, .034), (1.326, .044), (1.340, .044), (1.350, .030), (1.375, .022)], 14, IRON)
    for k in range(7): a = k * 2 * math.pi / 7 + .2; s.bead((math.cos(a) * .101, math.sin(a) * .101, 1.195), .016, WAX, (math.cos(a), math.sin(a), 0), .1, 8)
    s.tube([(math.sin(t) * .095, 0, 1.455 - math.cos(t) * .095) for t in np.linspace(0, 2 * math.pi, 23)], [.013 + .004 * abs(math.cos(t / 2)) for t in np.linspace(0, 2 * math.pi, 23)], IRON, 8)
    # what's left of the candle. It went out long ago
    s.lathe([(.095, .105), (.105, .125), (.115, .118), (.125, .088), (.140, .068), (.165, .062), (.180, .058), (.186, .046), (.176, .028), (.170, .002)], 16, WAX, lambda a, i: 1 + .10 * math.sin(3 * a + i) * (i > 1) + .05 * math.sin(7 * a))
    for a, z in ((.4, .10), (2.2, .12), (3.9, .09), (5.1, .13)): s.tube([(math.cos(a) * .05, math.sin(a) * .05, .182), (math.cos(a) * .064, math.sin(a) * .064, .168), (math.cos(a) * .070, math.sin(a) * .070, (z + .17) / 2), (math.cos(a) * .073, math.sin(a) * .073, z)], [.008, .010, .009, .013], WAX, 6)
    s.tube([(0, 0, .17), (.004, 0, .200), (.016, .004, .218)], [.005, .005, .003], EARTH, 5)
    earth(s); hand(s); return s


def earth(s):
    """it stands in the clod it came out of: earth, roots that grew round it, a few weeds"""
    n = 40; rows = ((-.12, .02), (-.115, .09), (-.10, .15), (-.075, .195), (-.045, .225), (-.01, .245), (.025, .252), (.055, .24), (.075, .21), (.085, .17), (.088, .05))
    lump = lambda a, i: 1 + .13 * math.sin(2 * a + 1 + .4 * i) + .09 * math.sin(5 * a + 2 * i) + .05 * math.sin(11 * a - 3 * i) + .035 * math.sin(17 * a + 5 * i)
    s.lathe(rows, n, EARTH, lump, 2)
    for i in range(46):
        a, z = R.uniform(0, 6.283), R.uniform(-.055, .075); r = .235 * (1 - abs(z / .16) ** 3) * lump(a, 3); q = R.uniform(.008, .024); s.bead((math.cos(a) * (r - q * .5), math.sin(a) * (r - q * .5), z), q, EARTH if i % 3 else BONE, (math.cos(a), math.sin(a), .4), R.uniform(.5, .9), 7)
    def climb(pts, r0, r1, seed, many=5):                                                       # a root: it wanders, and has finer ones on it
        g = np.random.default_rng(seed); P = [V(*p) for p in pts]; T = np.linspace(0, len(P) - 1.001, len(P) * 4); Q = []
        for t in T:
            i = int(t); f = t - i; a, b, c, d = P[max(i - 1, 0)], P[i], P[min(i + 1, len(P) - 1)], P[min(i + 2, len(P) - 1)]
            Q.append(.5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f * f + (3 * b - a - 3 * c + d) * f ** 3) + g.normal(0, .004, 3))
        n = len(Q); s.tube(Q, [(r0 + (r1 - r0) * i / n) * g.uniform(.82, 1.2) for i in range(n)], ROOT, 7)
        for _ in range(many):
            i = g.integers(2, n - 1); a = Q[i]; d = unit(g.normal(size=3) * (1, .6, 1) + (0, 0, -.5)); l = g.uniform(.05, .13)
            s.tube([a, a + d * l * .4 + g.normal(0, .008, 3), a + d * l * .75 + (0, 0, -.02) + g.normal(0, .012, 3), a + d * l + (0, 0, -.05)], [r1 * .7, r1 * .5, r1 * .35, .001], ROOT, 4)
    y = -D
    climb([(-.12, y - .06, .02), (-.20, y - .04, .12), (-.235, y - .02, .28), (-.215, y + .03, .42), (-.285, .05, .52), (-.330, .10, .66), (-.345, .02, .78), (-.325, y - .03, .86), (-.245, y - .035, .98), (-.15, y - .03, 1.05)], .022, .006, 1, 9)
    climb([(-.20, .10, .02), (-.225, .12, .16), (-.235, .06, .28), (-.265, -.04, .40), (-.272, y - .02, .50), (-.20, y - .035, .60), (-.10, y - .03, .66), (-.015, y - .035, .62)], .016, .004, 2, 8)
    climb([(.10, .20, .02), (.12, .215, .14), (.20, .21, .34), (.24, .20, .55), (.32, .16, .78), (.27, .10, .98), (.20, .06, 1.13), (.10, -.02, 1.17)], .017, .004, 3, 7)
    climb([(.05, y - .06, .03), (.09, y - .045, .12), (.05, y - .035, .22), (.012, y - .04, .33), (-.035, y - .03, .42)], .012, .003, 4, 4)
    for i in range(40):
        a = R.uniform(0, 6.283); r = R.uniform(.20, .25); l = R.uniform(.06, .16); p = V(math.cos(a) * r, math.sin(a) * r, .07); o = V(math.cos(a), math.sin(a), 0); s.leaf(p, p + o * l * .55 + V(0, 0, l), .0055, o, WAX, .012)


def bone(s, a, b, r, cell=BONE):
    """thick at both ends, thin between"""
    a, b = V(*a), V(*b); d = b - a; s.tube([a - d * .02, a + d * .06, a + d * .2, a + d * .5, a + d * .8, a + d * .94, a + d * 1.02], [r * .55, r * 1.15, r * .8, r * .62, r * .78, r * 1.1, r * .5], cell, 7)


def hand(s):
    """somebody held on to it. The palm lies outside on its left side, the fingers reach round the bar to the glass"""
    a, b = V(.175, -D, .10), V(.325, -D, .80); up = unit(b - a); out = unit(V(1, 0, 0) - up * up[0]); mid = a + (b - a) * .50
    at = lambda o, y, z: mid + out * o + V(0, y, 0) + up * z
    wrist = at(.085, .150, -.13)
    for i in range(7): s.bead(wrist + V(*R.normal(0, .011, 3)) + up * .012 * (i % 3), .017, BONE, tuple(R.normal(size=3)), .9, 7)
    for i, (z, l) in enumerate(((.085, .92), (.040, 1.), (-.006, .97), (-.048, .78))):
        k = at(.055, .028, z + .01)                                                            # knuckle, outside
        bone(s, wrist + up * (.02 + .010 * (1.5 - i)) + out * .006, k, .0125)
        p1 = at(.030 + .004 * i, -.050 * l, z + .012 - .006 * i); p2 = at(-.022 * l, -.048 - .010 * l, z + .004 - .008 * i); p3 = at(-.062 * l, -.030, z - .004 - .010 * i)
        bone(s, k, p1, .0115); bone(s, p1, p2, .0100); bone(s, p2, p3, .0085)
        s.leaf(p3, p3 + (p3 - p2) * .28 + V(0, -.004, 0), .006, (0, -1, 0), WAX)                      # a nail
    t1 = at(.050, .085, .015); t2 = at(.012, .062, .080); t3 = at(-.030, .030, .118); bone(s, wrist + up * .02, t1, .013); bone(s, t1, t2, .0115); bone(s, t2, t3, .009)
    e1, e2 = at(.150, .185, -.285), at(.125, .215, -.275); bone(s, wrist + out * .008, e1, .017); bone(s, wrist + V(0, .014, 0), e2, .013)
    n = 15; c0, c1 = wrist * .55 + e1 * .45, e1 + (e1 - wrist) * .10; d = unit(c1 - c0); r1 = unit(np.cross(d, Y)); r2 = np.cross(d, r1); last = None        # the cuff, in rags
    for i in range(5):
        t = i / 4; row = []
        for k in range(n + 1):
            g = 2 * math.pi * k / n; rag = (.75 + .35 * math.sin(k % n * 2.4) + .2 * math.sin(k % n * 5.1)) if i == 0 else 1; q = c0 + (c1 - c0) * (t if i else -.22 * rag) + (r1 * math.cos(g) + r2 * math.sin(g)) * (.034 + .010 * t) * (1 + .13 * math.sin(3 * g + i) + (.1 if i == 0 else 0)); row.append(s.put(q, (k / n, t), CLOTH, {}))
        if last: s.f += [(last[k], last[k + 1], row[k + 1], row[k]) for k in range(n)]
        last = row
    m = s.put(c1 + d * .004, (.5, .5), EARTH, {}); s.f += [(last[k], last[k + 1], m) for k in range(n)]


def glass():
    s = Thing(); P = [(x * .96, .10 + (z - .10) * 1) for x, z in RING]
    for y, f in ((-D + .004, 1), (D - .004, -1)): ids = [s.put((x, y, z), (.5, .5), WAX, {}) for x, z in P]; s.f.append(tuple(ids[::f]))
    for (a, b), (c, d) in zip(P[1:], P[2:] + P[:1]):
        if abs(b - d) > .01: s.f.append(tuple(s.put(q, (.5, .5), WAX, {}) for q in ((a, -D, b), (a, D, b), (c, D, d), (c, -D, d))))
    return s


H0 = V(0, -.02, .64)                                                                           # the middle of its head
WISP = {"Head": (None, (0, -.02, .64), (0, -.02, .74)), "Jaw": ("Head", (0, -.015, .620), (0, -.075, .555))}
TAIL = [(0, -.015, .565), (0, 0, .505), (0, .012, .445), (0, .018, .385), (0, .014, .325), (0, .006, .265)]
for i in range(5): WISP["T%d" % (i + 1)] = ("Head" if i == 0 else "T%d" % i, TAIL[i], TAIL[i + 1])
for e, S in ((1, "L"), (-1, "R")): WISP["Arm" + S] = ("T1", (e * .035, -.01, .535), (e * .100, -.03, .485)); WISP["Hand" + S] = ("Arm" + S, (e * .100, -.03, .485), (e * .115, -.075, .545))


def wisp():
    """It has a face because it had one. Hollow eyes, a mouth that never closes, hair and body that burn away upwards and down"""
    s = Thing(); W = lambda c: {"Head": 1.}
    face = ((.107, .004, .010), (.100, .030, .034), (.085, .052, .058), (.062, .067, .073), (.036, .073, .079), (.010, .070, .077), (-.012, .066, .072), (-.034, .061, .067), (-.056, .049, .058), (-.080, .042, .050), (-.106, .035, .040), (-.128, .020, .022))
    n0 = len(s.v); s.loft([((0, H0[1] + .004 - (.006 if z < -.05 else 0), H0[2] + z), X, Y, a, b) for z, a, b in face], 28, FACE_, W, cap=False)
    for i in range(n0, len(s.v)):
        x, y, z = V(*s.v[i]) - H0
        if y < .01:
            for e in (-1, 1):                                                                 # sockets that droop at the outside, cheeks, a nose that isn't there any more
                q = ((x - e * .030) / .021) ** 2 + ((z - .010 + abs(x) * .3 - .008) / .026) ** 2; y += .032 * math.exp(-q * 1.1); y -= .010 * math.exp(-((x - e * .033) / .016) ** 2 - ((z - .044) / .010) ** 2); y -= .006 * math.exp(-((x - e * .042) / .014) ** 2 - ((z + .022) / .014) ** 2)
            y += .012 * math.exp(-(x / .009) ** 2 - ((z + .020) / .013) ** 2); y += .034 * math.exp(-(x / .019) ** 2 - ((z + .076) / .032) ** 2)
        s.v[i] = tuple(V(x, y, z) + H0); low = min(1, max(0, (-z - .050) / .03)) * min(1, max(0, (.02 - y) / .03)); s.w[i] = {"Jaw": low, "Head": 1 - low} if low > .01 else {"Head": 1.}
    g = np.random.default_rng(6)
    for i in range(17):                                                                       # what burns off its head
        a = i * 2.4; r = .062 * math.sqrt((i + 1) / 17); b = H0 + V(math.cos(a) * r, .012 + math.sin(a) * r, .065 + .035 * (1 - (r / .062) ** 2)); l = g.uniform(.07, .13) * (1.35 - r * 8); o = V(math.cos(a) * .3, .55, 1)
        s.tube([b - V(0, 0, .02), b + o * l * .3, b + V(math.cos(a) * .1, .40, 1) * l * .65 + g.normal(0, .005, 3), b + V(-math.cos(a) * .15, .62, 1.05) * l], [.017, .014, .008, .001], GHOST, 6, {"Head": 1.})
    def tail(c):                                                                              # weights along it
        t = (.565 - c[2]) / .060; i = int(max(0, min(4, t))); f = min(1, max(0, t - i)); names = ["T%d" % (k + 1) for k in range(5)]
        if t < 0: return {"Head": min(1, -t * 1.5 + .3), "T1": max(0, .7 + t * 1.5)}
        return {names[i]: 1 - f * .5 if f > .5 else 1 - (.5 - f) * .5, names[min(4, i + 1)] if f > .5 else names[max(0, i - 1)]: f * .5 if f > .5 else (.5 - f) * .5} if 0 < i < 4 else {names[i]: 1.}
    rows = 15; n = 44; last = None                                                            # a shroud: thin at the neck, wide, in deep folds, torn at its hem
    for k in range(rows):
        t = k / (rows - 1); row = []; w = np.interp(t, (0, .08, .18, .35, .6, 1), (.026, .030, .050, .054, .066, .082)); dd = np.interp(t, (0, .1, .3, 1), (.026, .032, .038, .056))
        for q in range(n + 1):
            a = 2 * math.pi * q / n; f = 1 + (.10 + .16 * t) * min(1, t / .2) * (.6 * math.cos(9 * a + 1.5 * t) + .4 * math.cos(5 * a - 2 * t + 1)); hem = .30 + .10 * math.sin(3 * a + .5) * t + .09 * abs(math.sin(7.0 * a + 1)) ** 2 * t
            z = .583 - hem * t; row.append(s.put((math.cos(a) * w * f, -.012 + .026 * min(1, t * 2) + math.sin(a) * dd * f, z), (abs(q / n * 4 % 2 - 1), t), GHOST, tail((0, 0, z))))
        if last: s.f += [(last[q], last[q + 1], row[q + 1], row[q]) for q in range(n)]
        last = row
    for e, S in ((1, "L"), (-1, "R")):
        A, B, C = V(e * .035, -.01, .535), V(e * .100, -.03, .485), V(e * .115, -.075, .545)
        s.tube([A, A + (B - A) * .5 + V(0, 0, -.004), B], [.015, .010, .0085], GHOST, 7, {"Arm" + S: 1.}); s.tube([B, B + (C - B) * .5, C], [.0085, .007, .0085], GHOST, 7, {"Hand" + S: 1.})
        for f in range(4): d = V(e * (-.016 + .011 * f), -.012, .040 - abs(f - 1.4) * .006); p = C + V(e * (-.010 + .0065 * f), 0, .004); s.tube([p, p + d * .5 + V(0, -.006, 0), p + d], [.0045, .0038, .001], GHOST, 5, {"Hand" + S: 1.})
    return s, WISP


def picture():
    s = atlas.Sheet(1024, 8); big, mid, fine = s.big, s.mid, s.fine
    rust = np.clip(big * .5 + mid * .4 - .25, 0, 1); s.fill(IRON, L((.045, .045, .050), (.150, .058, .026), rust * 1.1) * (1 + .10 * fine[..., None]) * (1 + .25 * np.clip(mid, 0, 1))[..., None], .42 + .45 * rust + .04 * fine, mid * .5 + rust * 1.6 + fine * .25)
    s.fill(EARTH, L((.018, .012, .008), (.085, .056, .034), .35 + .22 * mid + .16 * fine + .12 * big), .97, mid * 1.4 + fine * .9)
    m, a, b = s.cell(ROOT); g = np.sin(a * 44 + 3 * np.sin(b * 9) + mid); s.fill(ROOT, L((.050, .032, .020), (.185, .125, .075), .4 + .22 * g + .18 * mid), .85, g * .8 + fine * .3)
    m, a, b = s.cell(BONE); s.fill(BONE, L((.46, .38, .25), (.13, .085, .045), .30 + .26 * big + .18 * mid + .12 * fine), .62, mid * .5 - np.clip(fine - 1.5, 0, 1) * 2)
    m, a, b = s.cell(WAX); s.fill(WAX, L((.42, .36, .25), (.17, .12, .07), .28 + .25 * mid), .45, mid * .3)
    m, a, b = s.cell(CLOTH); q = np.sin(a * 190) * np.sin(b * 190); s.fill(CLOTH, L((.050, .044, .046), (.12, .10, .090), .4 + .2 * q + .25 * mid), .95, q * .7)
    m, a, b = s.cell(GHOST); st = .5 + .5 * np.sin(a * 24 + 2.4 * np.sin(b * 7 + mid * .5)); glow = np.clip(.42 + .30 * st + .10 * mid, 0, 1); s.fill(GHOST, L((.10, .34, .62), (.62, .92, 1.), glow ** 1.6), .6, st * .3, glow ** 1.4 * .42)
    m, a, b = s.cell(FACE_); x = 1 - a; z = (b * 11); zz = np.interp(z, range(12), (.107, .100, .085, .062, .036, .010, -.012, -.034, -.056, -.080, -.106, -.128)); xx = np.sin(np.clip(x, 0, .5) * math.pi) * .074 # where on the face
    eye = np.exp(-(((xx - .030) / .0205) ** 2 + ((zz - .010 + xx * .3 - .008) / .0245) ** 2) ** 3); mouth = np.exp(-((xx / .0165) ** 2 + ((zz + .076) / .032) ** 2) ** 3); nose = np.exp(-((xx - .0045) / .004) ** 2 - ((zz + .020) / .009) ** 2) * .8
    tear = np.exp(-((xx - .034 - .1 * (zz + .03)) / .0045) ** 2) * np.clip((.0 - zz) / .02, 0, 1) * np.clip((zz + .085) / .05, 0, 1) * .55; dark = np.clip(eye + mouth + nose + tear, 0, 1) * (x < .5)
    lit = np.clip(.78 + .035 * mid - .9 * np.clip(x - .22, 0, 1) - .35 * np.exp(-((xx - .050) / .012) ** 2 - ((zz + .045) / .030) ** 2), 0, 1); pup = np.exp(-(((xx - .030) / .0042) ** 2 + ((zz - .010) / .0042) ** 2) ** 1.2)
    s.fill(FACE_, L((.05, .22, .50), (.55, .90, 1.), lit * 1.15) * (1 - .985 * dark)[..., None] + pup[..., None] * V(.7, .95, 1.), .6, -dark * 2, np.clip(lit * (1 - dark) * .46 + pup, 0, 1)); return s


if __name__ == "__main__":
    atlas.make(sys.argv[sys.argv.index("--") + 1], "grave", "GraveLantern.glb", {"Frame": frame(), "Glass": glass(), "Wisp": wisp()}, picture())
