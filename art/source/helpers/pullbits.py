"""The second half of the pull-downs (Brady, 29 Dec 2026: "the smash needs to look clean", "make it clear to the survivor what is and isn't a pulldown",
"we have a very open map so there needs to be quite a few things").
  CYCLES=16 python3 pullbits.py -- OUT look [names]     pictures
  python3 pullbits.py -- OUT                            PullKit2.glb and its two lists
  PullLogs, PullHay        two that stand in the open, by themselves: poles on end, and a hay man (Tyrol's Heumandl, the hay pole of the plains). They fall over any side
  PullBand, PullRag        the sign for a tree: a rope round the trunk (radius 1, made to fit), and the same rag as on everything else
  <Kind>Bit1..n            the same thing broken. Every long board is sawn at its own height with a slanted, splintered end, so that no two of a bundle break alike. Each piece
                           stays exactly where it was in the whole, with the tone it had: Client/Topples puts them in its place and nobody sees the change
  TreeBit1..5              a trunk 17 high, 2.6 through, in five. Its Bark takes the bark of the tree that fell"""
import sys, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import numpy as np
import pulldowns as D
from pulldowns import *
import calm
import wood
forge.CALM = False                           # the whole is calmed before it is sawn; the new ones do it themselves
WHOLE = dict(D.PROPS)
PROPS = {}
HAY, HAY2 = dye("Thatch", (176, 148, 92), .10), dye("Thatch", (208, 178, 112), .16)
CORE = dye("Rough", (206, 160, 112), .10)    # what a board is inside
forge.SHADE.clear()
FLY = dict(moss=0, dirt=.35, reach=4.0, deep=1.1)


def prop(f):
    def made():
        got = f()
        calm.calm([s for s in got if not s.leaf and s.p], f.__name__, lambda v: False)
        return got
    PROPS[f.__name__] = made
    forge.SHADE[f.__name__] = FLY
    return f


def round_about(h, c, turn, what):
    """What `what` adds, turned round the upright through c: the sign is seen from every side."""
    k = len(h.s.p)
    what()
    m = Z(turn)
    for i in range(k, len(h.s.p)):
        h.s.p[i] = (h.s.p[i] - c) @ m.T + c
        h.s.n[i] = h.s.n[i] @ m.T


# ---------------------------------------------------------------- new ones for open ground
@prop
def PullLogs():                              # nine poles on end round a stake, roped twice: 2.5 x 2.5, 8.6 high
    h = House("PullLogs", 61); s, r = h.s, h.r
    c = V(0, 1.2, 0)
    spots = [(0, 0)] + [(.8 * math.cos(a), .8 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 9)[:-1] + .2]
    for i, (x, y) in enumerate(spots):
        q = r.uniform(.35, .41)
        tall = r.uniform(7.5, 8.7) if i else 9.0
        foot, top = c + V(x, y, 0), c + V(x * .93, y * .93, tall)
        P = wood.rings(70 + i, q, [0, tall * .3, tall * .7, tall], 9, 9, flutes=3, flare=.05, deep=.05)
        P = np.array([[p + foot + (top - foot) * V(1, 1, 0) * (row[0][2] / tall) for p in row] for row in P])
        P[-1][:, 2] += r.uniform(-.05, .05, 9) + (P[-1][:, 0] - top[0]) * r.uniform(-.4, .4)
        wood.grid(s, P, (wood.BARK, WOOD2, GREY)[i % 3])
        wood.end(s, P[-1], (0, 0, 1), wood.CUT, 3, seed=i); wood.end(s, P[0], (0, 0, -1), wood.CUT, 2, seed=i + 20)
        if i % 3 == 1:                       # the stub of a branch
            a = math.atan2(y, x)
            z = r.uniform(2.6, 5.4)
            p = foot + (top - foot) * V(1, 1, 0) * (z / tall) + V(0, 0, z)
            s.tube([p, p + V(math.cos(a), math.sin(a), .35) * q * .9, p + V(math.cos(a), math.sin(a), .5) * (q + .16)], [.13, .11, .09], wood.BARK2, 6)
    for z in (1.9, 6.1):
        for i in range(3):
            Q = [c + V(1.21 * math.cos(a), 1.21 * math.sin(a), z + i * .16 + .03 * math.sin(3 * a)) for a in np.linspace(0, 2 * math.pi, 19)]
            s.tube(Q, .075, ROPE, 6, caps=False)
        lathe(s, c + V(.5, -1.18, z - .05), (0, 0, 1), [(0, .06), (.05, .17), (.34, .18), (.42, .07)], ROPE, 8)
    grip(h, -.1, -.02, 5.4, 13)
    round_about(h, c, 180, lambda: grip(h, .1, -.02, 5.3, 14))
    h.solid((0, 1.2, 4.2), (2.5, 2.4, 8.4))
    return h.shapes()


@prop
def PullHay():                               # hay hung to dry on a pole with cross sticks: 2.7 x 2.4, 8.7 high
    h = House("PullHay", 62); s, r = h.s, h.r
    s.along = 2
    c = V(0, 1.2, 0)
    s.tube([c, c + V(.03, 0, 4.5), c + V(0, .02, 8.8)], [.2, .17, .12], WOOD2, 8)
    for i, z in enumerate((1.4, 3.2, 5.0, 6.7)):
        a = i * 1.2
        d = V(math.cos(a), math.sin(a), 0) * 1.28
        s.tube([c + V(0, 0, z) - d, c + V(0, 0, z) + d], .075, DARK, 6)
    n, m = 34, 22                            # one shaggy heap, wider below, with folds where it hangs over the sticks
    def out_(a, t):
        w = np.interp(t, (0, .06, .3, .62, .85, .96, 1), (.98, 1.06, 1.02, .93, .74, .42, .10))
        fold = .07 * math.sin(t * 25 + .9 * math.sin(a * 2 + 1)) * (t < .9)
        return w * (1 + fold + .045 * math.sin(a * 5 + t * 7) + .05 * math.sin(a * 11 - t * 5) + .03 * math.sin(a * 17 + t * 19))
    at = lambda a, t: c + V(1.17 * out_(a, t) * math.cos(a), 1.07 * out_(a, t) * math.sin(a), max(.05, .12 + 8.0 * t + .10 * math.sin(a * 9) * (t < .1)))
    loft(s, [[at(a, t) for a in np.linspace(0, 2 * math.pi, n + 1)[:-1]] for t in np.linspace(0, 1, m)], HAY, 4)
    for i in range(210):                     # stalks that hang out of it, in rows over the folds
        a, t = r.uniform(0, 6.283), r.uniform(.07, .99)
        p = at(a, t) - V(math.cos(a), math.sin(a), 0) * .05
        q = at(a + r.uniform(-.12, .12), max(.01, t - r.uniform(.06, .15))) + V(math.cos(a), math.sin(a), 0) * r.uniform(.03, .16)
        q[2] = max(q[2], .04)
        s.tube([p, (p + q) / 2 + V(math.cos(a), math.sin(a), 0) * r.uniform(.06, .12), q], [.05, .06, .012], (HAY, HAY2)[i % 2], 4, caps=False)
    for z in (4.7,):
        s.tube([c + V(1.2 * math.cos(a), 1.1 * math.sin(a), z + .05 * math.sin(2 * a)) for a in np.linspace(0, 2 * math.pi, 21)], .07, ROPE, 6, caps=False)
    grip(h, -.05, .02, 4.12, 15)
    round_about(h, c, 180, lambda: grip(h, .05, .02, 4.12, 16))
    h.solid((0, 1.2, 4.3), (2.5, 2.4, 8.6))
    return h.shapes()


@prop
def PullBand():                              # three turns of rope round a trunk of radius 1, the middle of the lowest at 0
    h = House("PullBand", 63); s = h.s
    for i in range(3):
        s.tube([V(1.05 * math.cos(a), 1.05 * math.sin(a), i * .17 + .04 * math.sin(2 * a + i)) for a in np.linspace(0, 2 * math.pi, 21)], .085, ROPE, 6, caps=False)
    return h.shapes()


@prop
def PullRag():                               # hangs from the band, in front of (0, 0, 0)
    h = House("PullRag", 64)
    grip(h, 0, 0, 0, 3)
    for i, (x, y) in enumerate(((-.05, -.1), (.1, -.14))):          # longer on a tree, it is seen from further away
        h.s.tube([V(x, y - .14, -.5), V(x * 3, y - .1, -1.0), V(x * 4.4, y - .06, -1.45 + i * .25)], [.05, .05, .03], ROPE, 5)
    return h.shapes()


# ---------------------------------------------------------------- broken
def boards(s):
    """One entry a board: its faces as (points, normals, uv), and its number."""
    P, N = np.concatenate(s.p), np.concatenate(s.n)
    owner = np.repeat(s.ids, [len(p) for p in s.p])
    out = {}
    for f, uv in zip(s.f, s.uv):
        out.setdefault(int(owner[f[0]]), []).append((P[list(f)], N[list(f)], np.array(uv, float)))
    return out


def saw(faces, at, n):
    """Cuts closed faces at a plane: what lies below, what lies above, and the outline of the cut."""
    low, high, line = [], [], []
    for p, q, t in faces:
        d = (p - at) @ n
        if d.max() <= 1e-6:
            low.append((p, q, t)); continue
        if d.min() >= -1e-6:
            high.append((p, q, t)); continue
        a, b = [], []
        for i in range(len(p)):
            j = (i + 1) % len(p)
            (b if d[i] > 0 else a).append((p[i], q[i], t[i]))
            if (d[i] > 0) != (d[j] > 0):
                k = d[i] / (d[i] - d[j])
                m = tuple(u[i] + (u[j] - u[i]) * k for u in (p, q, t))
                a.append(m); b.append(m); line.append(m[0])
        for side, rows in ((low, a), (high, b)):
            if len(rows) > 2:
                side.append(tuple(np.array([r[k] for r in rows]) for k in range(3)))
    return low, high, line


def end_of(line, n, r, deep, core=CORE):
    """The torn end: a fan over the outline whose middle stands out, and splinters. For the lower and for the upper half."""
    L = np.unique(np.round(np.array(line), 4), axis=0)
    if len(L) < 3:
        return [], []
    c = L.mean(0)
    a, b = forge.frame(n)
    L = L[np.argsort(np.arctan2((L - c) @ b, (L - c) @ a))]
    m = c + n * deep * r.uniform(-1, 1)
    low, high = [], []
    uv = np.full((3, 2), (core[0] + core[1]) / 2); uv[:, 0] = 0, .1, .2
    for i in range(len(L)):
        p = np.array([L[i], L[(i + 1) % len(L)], m])
        k = unit(np.cross(p[1] - p[0], p[2] - p[0]))
        if k @ n < 0:
            p, k = p[::-1], -k
        low.append((p, np.array([k] * 3), uv)); high.append((p[::-1], np.array([-k] * 3), uv))
    wide = np.linalg.norm(L - c, axis=1).max()
    for side, way in ((low, 1), (high, -1)):         # splinters: long thin wedges
        for _ in range(3 if wide > .25 else 1):
            q = L[r.integers(len(L))] * .72 + c * .28 + (c - L[0]) * r.uniform(-.2, .2)
            w = a * r.uniform(.05, .12) * min(1, wide * 2.4); e = b * .05
            tip = q + n * way * r.uniform(.25, .75) * min(1, wide * 1.8) + a * r.uniform(-.08, .08)
            base = [q - w - e, q + w - e, q + w + e, q - w + e]
            for i in range(4):
                p = np.array([base[i], base[(i + 1) % 4], tip])
                k = unit(np.cross(p[1] - p[0], p[2] - p[0]))
                if k @ (p.mean(0) - q) < 0:
                    p, k = p[::-1], -k
                side.append((p, np.array([k] * 3), uv))
    return low, high


def put(s, faces, board, dyes):
    s.id = board
    if board in dyes:
        s.dyes[board] = dyes[board]
    for p, q, t in faces:
        s.p.append(np.asarray(p, float)); s.n.append(np.asarray(q, float)); s.ids.append(board)
        s.f.append(tuple(range(s.count, s.count + len(p)))); s.uv.append([tuple(x) for x in t])
        s.count += len(p)


def broken(name, seed, cuts, halves):
    """cuts = the heights it breaks at, halves = the layers that also part left and right. -> [faces by board] for each piece"""
    r = np.random.default_rng(seed)
    whole = [s for s in (WHOLE.get(name) or PROPS[name])() if not s.leaf and s.p]
    if name in WHOLE:
        calm.calm(whole, name, lambda v: False)
    bins, dyes = {}, {}
    n = len(cuts)
    for s in whole:
        dyes.update({(s.name, k): v for k, v in s.dyes.items()})
        for board, faces in boards(s).items():
            pts = np.concatenate([f[0] for f in faces])
            lo, hi = pts.min(0), pts.max(0)
            woody = forge.find(faces[0][2][:, 1].mean())[0] in ("Rough", "Bark", "Thatch")
            core = HAY2 if forge.find(faces[0][2][:, 1].mean())[0] == "Thatch" else CORE
            rest, layer0 = faces, 0
            parts = []
            if woody and hi[2] - lo[2] > 1.7:
                last = lo[2]
                for k, z in enumerate(cuts):
                    z = z + r.uniform(-.5, .5)
                    if z < last + .55 or z > hi[2] - .55:
                        continue
                    n_ = unit(V(r.uniform(-.55, .55), r.uniform(-.55, .55), 1))
                    low, high, line = saw(rest, V((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, z), n_)
                    if not line or not low or not high:
                        continue
                    a, b = end_of(line, n_, r, .14, core)
                    parts.append((k, low + a)); rest = high + b; last = z
                parts.append((None, rest))
            else:
                parts.append((None, rest))
            for k, some in parts:
                q = np.concatenate([f[0] for f in some])
                mid = (q.min(0) + q.max(0)) / 2
                layer = int(np.searchsorted(cuts, mid[2]))
                if layer in halves:
                    wide = q[:, 0].max() - q[:, 0].min()
                    if woody and wide > 1.3 and q[:, 0].min() < -.5 and q[:, 0].max() > .5:      # a shelf, the side of a crate: through the middle
                        n_ = unit(V(1, r.uniform(-.4, .4), r.uniform(-.5, .5)))
                        low, high, line = saw(some, V(r.uniform(-.35, .35), mid[1], mid[2]), n_)
                        a, b = end_of(line, n_, r, .1, core)
                        bins.setdefault((layer, 0), []).append((s.name, board, low + a)); bins.setdefault((layer, 1), []).append((s.name, board, high + b))
                        continue
                    bins.setdefault((layer, int(mid[0] > 0)), []).append((s.name, board, some))
                else:
                    bins.setdefault((layer, 0), []).append((s.name, board, some))
    out = []
    for key in sorted(bins):
        s = forge.Forge("x" * len(name + "_Solid"), 10)
        s.along = 2                             # one mesh for all its wood
        for sn, board, faces in bins[key]:
            put(s, faces, board, {b: v for (m, b), v in dyes.items() if m == sn})
        out.append([s])
    return out


BREAKS = {                                   # heights, and which layers part in two
    "PullShelf": ((1.5, 3.5, 5.4), (0, 1, 2, 3)), "PullCart": ((1.7, 4.4, 6.3), (0, 1, 2)), "PullBoards": ((1.8, 3.9, 5.9), (0, 1, 2, 3)),
    "PullCrates": ((2.4, 4.4, 6.5), (0, 1, 2)), "PullSledge": ((1.8, 4.6, 6.6), (0, 2)), "PullLogs": ((1.9, 4.0, 6.0), (0, 1, 2, 3)), "PullHay": ((2.3, 4.3, 6.1), (0, 1, 2)),
}
_made = {}


def bits(name):
    if name not in _made:
        _made[name] = broken(name, len(name) * 7 + ord(name[4]), *BREAKS[name])
    return _made[name]


COUNT = {}
for _n in BREAKS:
    layers = len(BREAKS[_n][0]) + 1
    COUNT[_n] = layers + len(BREAKS[_n][1])
    for _i in range(COUNT[_n]):
        k = "%sBit%d" % (_n[4:], _i + 1)
        PROPS[k] = (lambda n=_n, i=_i: bits(n)[i] if i < len(bits(n)) else [])
        forge.SHADE[k] = dict(ground=False, moss=0, dirt=0, reach=2.2, deep=1.0)


def trunk(i):
    zs = [0, 3.6, 7.0, 10.3, 13.7, 17]
    s = forge.Forge("TreeBit_Solid", 16); s.along = 2
    k = 16
    def edge(j):                             # the same torn line for both that meet there
        r = R(300 + j)
        return zs[j] + (r.uniform(-.2, .2, k) if j in (0, 5) else r.uniform(-.75, .75, k) + .5 * np.sin(np.arange(k) * 2 * math.pi / k + j))
    a, b = edge(i), edge(i + 1)
    ang = np.arange(k) * 2 * math.pi / k
    rad = lambda z: (1.22 - .012 * z) * (1 + .05 * np.sin(ang * 6 + 1) + .03 * np.sin(ang * 11))
    row = lambda z: np.stack([rad(z) * np.cos(ang), rad(z) * np.sin(ang), z], 1)
    P = np.array([row(a), row(a * .5 + b * .5), row(b)])
    wood.grid(s, P, wood.BARK)
    r = R(320 + i)
    for ring_, way in ((P[0], -1), (P[2], 1)):
        c = ring_.mean(0) + V(0, 0, r.uniform(-.3, .3))
        core = forge.Forge("TreeBit_Solid", 16) if False else s
        inner = ring_ * V(.55, .55, 1) + V(0, 0, 1) * (r.uniform(-.45, .45, k) + way * .1)[:, None]
        uv = (CORE[0] + CORE[1]) / 2
        for j in range(k):
            m = (j + 1) % k
            for p in ([ring_[j], ring_[m], inner[m], inner[j]], [inner[j], inner[m], c]):
                p = np.array(p)
                q = unit(np.cross(p[1] - p[0], p[2] - p[0]))
                if q[2] * way < 0:
                    p, q = p[::-1], -q
                s.add(p, [q] * len(p), [tuple(range(len(p)))], [tuple((0, uv) for _ in p)])
        for _ in range(7):                   # long splinters
            q = c + V(r.uniform(-.8, .8), r.uniform(-.8, .8), 0)
            s.tube([q - V(0, 0, way * .3), q + V(r.uniform(-.15, .15), r.uniform(-.15, .15), way * r.uniform(.4, 1.1))], [r.uniform(.07, .15), .015], CORE, 4, caps=False)
    return [s]


for _i in range(5):
    PROPS["TreeBit%d" % (_i + 1)] = (lambda i=_i: trunk(i))
    forge.SHADE["TreeBit%d" % (_i + 1)] = dict(ground=False, moss=0, dirt=0, reach=1.5, deep=.8)

VIEWS = {n: ((-6, -14, 6.5, 0, 1, 4.3), (9, -11, 10, 0, 1, 4.2), (9, 13, 8, 0, 1, 4.3)) for n in ("PullLogs", "PullHay")}


def exploded(name, far=.35):
    """For a look: all pieces of one thing, pulled apart a little."""
    out = []
    for some in bits(name) if name != "Tree" else [trunk(i) for i in range(5)]:
        s = some[0]
        c = np.concatenate(s.p).mean(0)
        push = (c - V(0, 1.1, 4.2)) * V(far, far, far * .8)
        s.p = [p + push for p in s.p]
        out.append(s)
    _made.pop(name, None)
    return out


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    names = a[1:]
    if names and names[0] == "apart":           # OUT apart PullShelf Tree ...: pictures of the pieces next to the whole
        P2 = {}
        for n in names[1:]:
            P2[n + "W"] = (WHOLE.get(n) or PROPS.get(n) or (lambda: sum([trunk(i) for i in range(5)], [])))
            P2[n + "0"] = lambda n=n: exploded(n, 0)
            P2[n + "1"] = lambda n=n: exploded(n)
        for k in P2:
            forge.SHADE[k] = FLY
            VIEWS[k] = ((-7, -15, 6.5, 0, 1, 4.3),) if not k.startswith("Tree") else ((-14, -28, 12, 0, 0, 8.5),)
        forge.main("PullKit2" + os.environ.get("TAG", ""), P2, ["look"], a[0], None, VIEWS)
    else:
        if not names:
            for n in BREAKS:
                assert len(bits(n)) == COUNT[n], (n, len(bits(n)), COUNT[n])
        forge.main("PullKit2" + os.environ.get("TAG", ""), PROPS, names, a[0], None, VIEWS)
        if not (names and names[0] == "look"):
            write_notes(os.path.join(a[0], "PullKit2Notes.luau"), [n for n in PROPS if n in ("PullLogs", "PullHay")], "art/source/helpers/pullbits.py")
