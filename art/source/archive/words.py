"""The building words of the lobby, an archive of 1890 in walnut, brass and iron. Colours, mouldings, panels, shelves full of books, letters, bars that follow a curve."""
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), os.path.join(HERE, "..", "timber"), os.path.join(HERE, "..", "fork"), HERE]
import numpy as np
import bpy
import forge
from forge import dye
import carpentry
from carpentry import House, V, unit, frame, X, Y, Z, NOTES, write_notes
import gear
from gear import can, bottle, mug, book, sheet, chain, rope, PAPER, ROPE
from propkit import ring, lathe
from build import loft, oval

R = np.random.default_rng
WAL, WAL2, WALD, WALX = dye("Walnut", (150, 108, 78), .10), dye("Walnut", (122, 86, 62), .10), dye("Walnut", (92, 66, 50), .08), dye("Walnut", (56, 42, 34), .06)
BRASS, BRASSD = dye("Brass", (214, 172, 98), .06), dye("Brass", (150, 116, 66), .08)
IRON, IRONL = dye("Paint", (46, 54, 52), .06), dye("Paint", (76, 84, 80), .06)
STEEL, BLACK, RED = dye("Paint", (132, 134, 134), .06), dye("Paint", (28, 28, 30), .04), dye("Paint", (134, 34, 28), .06)
PLASTER, PLASTERD, CREAM = dye("Plaster", (112, 128, 108), .03), dye("Plaster", (86, 98, 86), .03), dye("Plaster", (176, 170, 150), .04)
SLAB, SLABD, STONE = dye("Slab", (126, 126, 122), .08), dye("Slab", (92, 92, 90), .08), dye("Slab", (146, 142, 132), .09)
PARQ = dye("Parquet", (150, 112, 82), .04)
GREENL, OXL, TANL, BLACKL = dye("Leather", (56, 78, 58), .06), dye("Leather", (112, 50, 40), .08), dye("Leather", (142, 100, 66), .08), dye("Leather", (48, 42, 38), .08)
VELVET, CARPET, CARPETD, GOLD = dye("Cloth", (112, 34, 34), .05), dye("Cloth", (120, 36, 34), .03), dye("Cloth", (62, 24, 26), .03), dye("Cloth", (176, 140, 78), .04)
LINEN, GREY = dye("Cloth", (188, 180, 158), .06), dye("Cloth", (98, 100, 98), .08)
CARD = dye("Rough", (170, 142, 106), .10)
JAR, JARL = dye("Paint", (92, 112, 92), .12), dye("Paint", (138, 142, 96), .14)
BONE = dye("Slab", (206, 194, 162), .06)
GLOW = dye("Glow", (255, 255, 255), 0)
SPINES = [dye("Leather", c, .16) for c in ((122, 52, 42), (60, 82, 64), (60, 70, 92), (156, 116, 76), (102, 72, 52), (56, 50, 46), (164, 130, 74), (178, 160, 128), (92, 44, 48))]
UP, OUT, RIGHT = V(0, 0, 1), V(0, -1, 0), V(1, 0, 0)
PROPS = {}


def prop(f):
    PROPS[f.__name__] = f
    return f


def quad(s, a, b, c, d, n, strip):
    """A flat face. a-b runs along the grain."""
    v = (strip[0] + strip[1]) / 2
    a, b, c, d = V(*a), V(*b), V(*c), V(*d)
    e = np.linalg.norm(b - a)
    s._quad([a, b, c, d], unit(V(*n)), [(0, v), (e, v), (e, v), (0, v)])


def mould(s, a, b, prof, strip, out=OUT, up=UP, ends=(True, True), mitre=0):
    """A moulding from a to b. prof = [(how far out, how high)], from its foot upwards. mitre = 1: its ends meet the next one round an outside corner."""
    a, b, out, up = V(*a), V(*b), unit(out), unit(up)
    d = unit(b - a)
    def work():
        for (o0, u0), (o1, u1) in zip(prof, prof[1:]):
            n = out * (u1 - u0) - up * (o1 - o0)
            if np.linalg.norm(n) < 1e-6:
                continue
            p, q = out * o0 + up * u0, out * o1 + up * u1
            e0, e1 = d * o0 * mitre, d * o1 * mitre
            quad(s, a + p - e0, b + p + e0, b + q + e1, a + q - e1, n, strip)
        v = (strip[0] + strip[1]) / 2
        for e, at, way in ((ends[0], a, -1), (ends[1], b, 1)):
            if e:
                pts = [at + out * o + up * u for o, u in prof]
                f = tuple(range(len(pts)))
                n = np.cross(pts[1] - pts[0], pts[-1] - pts[0])
                k = sum(np.cross(pts[i] - pts[0], pts[i + 1] - pts[0]) for i in range(1, len(pts) - 1))
                if k @ d * way < 0:
                    f = f[::-1]
                s.add(pts, [d * way] * len(pts), [f], [tuple((prof[i][0], v) for i in f)])
    s._one(work)


def strap(s, pts, nrm, side, wide, thick, strip, ends=False, faces=(1, 1, 1, 1)):
    """A flat bar that follows a curve. nrm = which way is outside at every point, side = across the curve. faces: out, in, side+, side-"""
    P, N, S = [V(*p) for p in pts], [unit(n) for n in nrm], unit(side)
    v = (strip[0] + strip[1]) / 2
    run = np.concatenate([[0], np.cumsum([np.linalg.norm(q - p) for p, q in zip(P, P[1:])])])
    def work():
        for i in range(len(P) - 1):
            j = i + 1
            c = lambda k, a, b: P[k] + S * a * wide / 2 + N[k] * b * thick / 2
            uv = [(run[i], v), (run[j], v), (run[j], v), (run[i], v)]
            for on, way, q in ((faces[0], 1, 0), (faces[1], -1, 0), (faces[2], 1, 1), (faces[3], -1, 1)):
                if not on:
                    continue
                if q == 0:
                    pp = [c(i, -1, way), c(j, -1, way), c(j, 1, way), c(i, 1, way)]
                    nn = [N[i] * way, N[j] * way, N[j] * way, N[i] * way]
                else:
                    pp = [c(i, way, -1), c(j, way, -1), c(j, way, 1), c(i, way, 1)]
                    nn = [S * way] * 4
                o = (0, 1, 2, 3)
                if np.cross(pp[1] - pp[0], pp[2] - pp[0]) @ sum(nn) < 0:
                    o = (3, 2, 1, 0)
                s.add(pp, nn, [o], [tuple(uv[k] for k in o)])
        if ends:
            for i, way in ((0, -1), (len(P) - 1, 1)):
                d = unit(P[1] - P[0]) if i == 0 else unit(P[-1] - P[-2])
                c = lambda a, b: P[i] + S * a * wide / 2 + N[i] * b * thick / 2
                s._quad([c(-1, -1), c(1, -1), c(1, 1), c(-1, 1)], d * way, [(0, v)] * 4)
    s._one(work)


def panel(s, x0, x1, z0, z1, y, strip=WAL, frame_=WAL2, rail=.42, deep=.16):
    """A field of panelling: a frame with a raised board in it. y = the wall behind."""
    w, hh = x1 - x0, z1 - z0
    cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
    for e in (-1, 1):
        s.box((rail, deep, hh), (cx + e * (w - rail) / 2, y - deep / 2, cz), frame_, hide=((1, 1),), cut=.03)
        s.box((w - 2 * rail, deep, rail), (cx, y - deep / 2, cz + e * (hh - rail) / 2), frame_, hide=((1, 1), (0, 1), (0, -1)), cut=.03)
    a, b, c, d = x0 + rail, x1 - rail, z0 + rail, z1 - rail
    k = .28
    def work():
        g = y - deep * .15
        f = y - deep * .72
        o, i = [(a, c), (b, c), (b, d), (a, d)], [(a + k, c + k), (b - k, c + k), (b - k, d - k), (a + k, d - k)]
        up = hh > w
        P = lambda q, yy: V(q[0], yy, q[1])
        if up:
            quad(s, P(i[0], f), P(i[3], f), P(i[2], f), P(i[1], f), OUT, strip)
        else:
            quad(s, P(i[0], f), P(i[1], f), P(i[2], f), P(i[3], f), OUT, strip)
        for q in range(4):
            r = (q + 1) % 4
            n = unit(V(*{0: (0, -k, -(g - f) * 1.0), 1: ((g - f), -k, 0), 2: (0, -k, (g - f)), 3: (-(g - f), -k, 0)}[q]))
            quad(s, P(o[q], g), P(o[r], g), P(i[r], f), P(i[q], f), n, strip)
    s._one(work)


def books(s, r, x0, x1, z, clear, back, depth=1.1, full=.92):
    """Books between x0 and x1 on a shelf at height z, `clear` high. back = where they stand against."""
    x = x0 + .04
    v = lambda q: (q[0] + q[1]) / 2
    while x < x1 - .16:
        k = r.random()
        if k > full:                                     # a gap, or two lying on their side
            w = min(r.uniform(.5, 1.3), x1 - x - .02)
            if w > .8 and clear > 1.0:
                zz = z
                for i in range(int(r.integers(1, 4))):
                    t, l = r.uniform(.14, .26), r.uniform(.75, .95) * min(w, 1.25)
                    s.box((l, depth * .85, t), (x + w / 2 + r.uniform(-.04, .04), back - depth * .46, zz + t / 2), SPINES[int(r.integers(len(SPINES)))], hide=((1, 1),), cut=0)
                    zz += t + .004
            x += w
            continue
        row = r.random() < .45                           # a set: all alike
        n, c = int(r.integers(4, 11)), int(r.integers(len(SPINES)))
        w0, h0, d0 = r.uniform(.17, .32), clear * r.uniform(.68, .92), depth * r.uniform(.74, .96)
        for i in range(n):
            w = w0 if row else r.uniform(.13, .34)
            hh = h0 if row else clear * r.uniform(.6, .93)
            d = d0 if row else depth * r.uniform(.7, .98)
            if x + w > x1 - .02:
                x = x1
                break
            q = SPINES[c if row else int(r.integers(len(SPINES)))]
            s.box((w - .012, d, hh), (x + w / 2, back - d / 2, z + hh / 2), q, hide=((1, 1), (2, -1)), cut=0)
            if row or r.random() < .2:
                for t in (.2, .74):
                    zz, yy = z + hh * t, back - d - .03
                    s._one(quad, s, (x + .02, yy, zz), (x + w - .03, yy, zz), (x + w - .03, yy, zz + .055), (x + .02, yy, zz + .055), OUT, BRASSD)
            x += w


def boxes(s, r, x0, x1, z, clear, back, depth=1.2):
    """Archive boxes with a label."""
    x = x0 + .06
    while x < x1 - .7:
        w = min(r.uniform(.8, 1.25), x1 - x - .04)
        hh = clear * r.uniform(.62, .9)
        c = [CARD, GREY, SPINES[4], SPINES[1]][int(r.integers(4))]
        s.box((w - .04, depth, hh), (x + w / 2, back - depth / 2, z + hh / 2), c, hide=((1, 1), (2, -1)), cut=.02)
        yy = back - depth - .026
        s._one(quad, s, (x + w * .24, yy, z + hh * .45), (x + w * .76, yy, z + hh * .45), (x + w * .76, yy, z + hh * .75), (x + w * .24, yy, z + hh * .75), OUT, LINEN)
        x += w


def jars(s, r, x0, x1, z, clear, back):
    x = x0 + .4
    while x < x1 - .35:
        q, hh = r.uniform(.24, .36), clear * r.uniform(.55, .85)
        at = (x, back - .6 + r.uniform(-.12, .12), z)
        lathe(s, at, UP, [(0, q * .9), (.04, q), (hh * .74, q), (hh * .84, q * .7), (hh * .86, q * .7)], JARL if r.random() < .5 else JAR, 10)
        lathe(s, V(*at) + V(0, 0, hh * .84), UP, [(0, q * .76), (hh * .12, q * .76), (hh * .14, .03)], WALX, 10)
        x += q * 2 + r.uniform(.1, .3)


def shelves(h, x0, x1, z0, z1, deep, rows, fill, back=0.0, wood=WAL2):
    """A case of shelves, open to the front. fill = list of what stands on each shelf, from below: b(ooks) x (boxes) j(ars) or - (nothing)."""
    s, r = h.s, h.r
    w = .26
    quad(s, (x0, back - .06, z0), (x0, back - .06, z1), (x1, back - .06, z1), (x1, back - .06, z0), OUT, WALX)
    for x in (x0 + w / 2, x1 - w / 2):
        s.box((w, deep, z1 - z0), (x, back - deep / 2 - .06, (z0 + z1) / 2), wood, hide=((1, 1),), cut=.03)
    step = (z1 - z0 - .2) / rows
    for i in range(rows):
        z = z0 + i * step
        s.box((x1 - x0 - 2 * w, deep - .1, .2), ((x0 + x1) / 2, back - deep / 2 - .06 + .05, z + .1), wood, hide=((1, 1), (0, 1), (0, -1)), cut=.03)
        k, a = fill[(i + h.k) % len(fill)] if hasattr(h, "k") else fill[i % len(fill)], (x0 + w, x1 - w, z + .2, step - .22, back - .08)
        if k == "b":
            books(s, r, *a, depth=min(1.15, deep - .2))
        elif k == "x":
            boxes(s, r, *a, depth=min(1.2, deep - .15))
        elif k == "j":
            jars(s, r, *a)
    s.box((x1 - x0 - 2 * w, deep - .1, .2), ((x0 + x1) / 2, back - deep / 2 - .01, z1 - .1), wood, hide=((1, 1), (0, 1), (0, -1)), cut=.03)


FONT = {}


def letters(s, text, at, size, strip, m=None, thick=.12, font="georgiab.ttf", wide=1.0, space=1.0):
    """Raised letters. They read from the front (-y) of m; at = the middle of the line, on the wall."""
    m = np.eye(3) if m is None else np.asarray(m, float)
    c = bpy.data.curves.new("T", "FONT")
    if font not in FONT:
        p = os.path.join("C:/Windows/Fonts", font)
        FONT[font] = bpy.data.fonts.load(p) if os.path.exists(p) else None
    if FONT[font]:
        c.font = FONT[font]
    c.body, c.size, c.extrude, c.resolution_u, c.align_x, c.align_y, c.space_character = text, size, thick / 2, 2, "CENTER", "CENTER", space
    c.fill_mode = "FRONT"
    o = bpy.data.objects.new("T", c)
    bpy.context.scene.collection.objects.link(o)
    bpy.context.view_layer.update()
    me = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    v = (strip[0] + strip[1]) / 2
    B = np.stack([RIGHT, UP, OUT], 1)                    # the text's x, y, z
    P = np.array([q.co[:] for q in me.vertices]) * (wide, 1, 1) + (0, 0, thick / 2)
    P = (B @ P.T).T
    def work():
        for f in me.polygons:
            i = list(f.vertices)
            p = P[i]
            n = np.cross(p[1] - p[0], p[2] - p[0])
            if np.linalg.norm(n) < 1e-9:
                continue
            n = unit(n)
            if n @ OUT < -.5:                            # its back
                continue
            s.add([V(*at) + m @ q for q in p], [m @ n] * len(i), [tuple(range(len(i)))], [tuple((float(q[0]), v) for q in p)])
    s._one(work)
    o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh_clear()
    bpy.data.objects.remove(o); bpy.data.curves.remove(c)


def ell(a, b, t, z0=0.0):
    """A point on a half ellipse and which way is out."""
    return V(a * math.cos(t), 0, z0 + b * math.sin(t)), unit(V(math.cos(t) / a, 0, math.sin(t) / b))


def go(kit, args_views, shade):
    a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")
    for n in PROPS:
        forge.SHADE.setdefault(n, dict(moss=0, dirt=.05, reach=4.0, deep=1.0))
    forge.SHADE.update(shade)
    forge.main(kit + tag, PROPS, a[1:], a[0], "timber", args_views)
    if not (a[1:] and a[1] == "look"):
        write_notes(os.path.join(a[0], kit + tag + "Notes.luau"), None, "art/source/archive")


def poly(s, pts, n, strip):
    """Any flat face, turned so that it looks along n."""
    P = [V(*p) for p in pts]
    n = unit(V(*n))
    k = sum(np.cross(P[i] - P[0], P[i + 1] - P[0]) for i in range(1, len(P) - 1))
    v = (strip[0] + strip[1]) / 2
    f = tuple(range(len(P)))
    s.add(P, [n] * len(P), [f if k @ n > 0 else f[::-1]], [tuple((float(p @ RIGHT), v) for p in (P if k @ n > 0 else P[::-1]))])


def sector(s, at, r0, r1, a0, a1, z0, z1, strip, sx=1, n=3, under=True):
    """A piece of a round: a tread, a stone of an arch lying down. Angles in degrees, sx = -1 mirrors it."""
    at = V(*at)
    P = lambda r, a, z: at + V(sx * r * math.cos(math.radians(a)), r * math.sin(math.radians(a)), z)
    A = np.linspace(a0, a1, n + 1)
    def work():
        poly(s, [P(r0, a, z1) for a in A] + [P(r1, a, z1) for a in A[::-1]], (0, 0, 1), strip)
        if under:
            poly(s, [P(r0, a, z0) for a in A] + [P(r1, a, z0) for a in A[::-1]], (0, 0, -1), strip)
        for a, w in ((a0, -1), (a1, 1)):
            t = math.radians(a)
            poly(s, [P(r0, a, z0), P(r1, a, z0), P(r1, a, z1), P(r0, a, z1)], (w * -sx * math.sin(t), w * math.cos(t), 0), strip)
        for i in range(n):
            m = math.radians((A[i] + A[i + 1]) / 2)
            poly(s, [P(r1, A[i], z0), P(r1, A[i + 1], z0), P(r1, A[i + 1], z1), P(r1, A[i], z1)], (sx * math.cos(m), math.sin(m), 0), strip)
    s._one(work)


def arch(s, w, z0, spring, y0, y1, top, half, strip, n=14, side=None):
    """The wall around an arched opening: w wide, from z0, its round part starts at `spring`; the wall reaches from -half to half and up to top.
    y0 = its face, y1 = its back: the inside of the opening is lined down to there (with `side`)."""
    r = w / 2
    A = np.linspace(0, math.pi, n + 1)
    C = [V(r * math.cos(a), 0, spring + r * math.sin(a)) for a in A]
    side = side or strip
    f = lambda p, y: V(p[0], y, p[2])
    def work():
        for e in (-1, 1):
            quad(s, (e * r, y0, z0), (e * r, y0, spring), (e * half, y0, spring), (e * half, y0, z0), OUT, strip)
            quad(s, (e * r, y0, z0), (e * r, y0, spring), (e * r, y1, spring), (e * r, y1, z0), (-e, 0, 0), side)
        for a, b in zip(C, C[1:]):
            q = lambda p: V(max(-half, min(half, p[0] * half / r)), 0, top) if abs(p[0]) < r * .999 else V(math.copysign(half, p[0]), 0, p[2])
            pa, pb = V(a[0] * half / r, 0, top), V(b[0] * half / r, 0, top)
            if a is C[0]:
                poly(s, [f(a, y0), V(half, y0, spring), V(half, y0, top), f(pb, y0), f(b, y0)], OUT, strip)
            elif b is C[-1]:
                poly(s, [f(a, y0), f(pa, y0), V(-half, y0, top), V(-half, y0, spring), f(b, y0)], OUT, strip)
            else:
                poly(s, [f(a, y0), f(pa, y0), f(pb, y0), f(b, y0)], OUT, strip)
            m = (a + b) / 2 - V(0, 0, spring)
            poly(s, [f(a, y0), f(b, y0), f(b, y1), f(a, y1)], -m, side)
    s._one(work)
