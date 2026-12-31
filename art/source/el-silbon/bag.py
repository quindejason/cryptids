"""His sack since 30 Dec 2026 (Brady: it "looks like a snake rather than an actual sack resting on his shoulder").
  bag.py OUT [IN] [NAME]   IN = the .blend with the old Sack (OUT/sack.blend), NAME = what the files are called (Sack)
Takes the sack of sack.py and builds it anew over the same bones, so that nothing in Client/Sack, Cinema/Hands or a move has to know:
  - the bag: the old one seen from its middle line, every point of it, but fuller, wider across his back and hanging lower
  - the neck: no tube any more. Deep pleats that leave his fist narrow and are as wide as his shoulder half a stud further on
  - in his fist: a rope wound round the neck, and a short ruffle of gathered cloth below his little finger in place of the long tail
  - its own pictures (NAME_color, _normal, _rough, 1024): the old colours, with weave, pleats and wear as fine as his own view needs them
Writes OUT/bag.blend (all of him, for sack_look.py: BLEND=bag.blend) and OUT/NAME.glb (for CinemaBuilders/SackShape)."""
import json, math, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree
import sack as S0
from rig import BAG, FIST, dress

S = S0.S
AROUND, PIC = 44, 2048
NECK = 6                                       # so many rows from the rope down are neck
SPLIT = 2.35                                   # from here on the rows go round the bottom instead of down
KNOT = S0.KNOT
C0 = np.array([KNOT, (-.64, .10, 9.32), (-.86, .50, 8.86), (-1.05, .84, 8.02), (-1.10, .98, 7.4), (-1.10, .98, 6.2)])     # the new middle: it lies ON the shoulder
WIDE = [(0, .215), (.10, .285), (.25, .40), (.45, .52), (.75, .64), (1.1, .74), (1.6, .86), (2.4, .97), (3, .97)]            # how wide the neck gets, by length
PLEATS = 11


def unit(v):
    return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-9)


def noise(x, y, seed, wrap=None):
    """Smooth noise -1..1; wrap = after how many steps x begins again."""
    g = np.random.default_rng(seed).uniform(-1, 1, (256, 256))
    xi, yi = np.floor(x).astype(int), np.floor(y).astype(int)
    fx, fy = x - xi, y - yi
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    w = wrap or 256
    at = lambda i, j: g[(i % w) % 256, j % 256]
    return (at(xi, yi) * (1 - fx) + at(xi + 1, yi) * fx) * (1 - fy) + (at(xi, yi + 1) * (1 - fx) + at(xi + 1, yi + 1) * fx) * fy


def line(P, s):
    """The point at length s of a line through P (rounded corners), and the lengths of its corners."""
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
    f = lambda q: np.stack([np.interp(q, L, P[:, i]) for i in range(3)], -1)
    w = np.linspace(-.22, .22, 9)
    k = np.minimum(1, np.maximum(s, 0) / .22)[..., None]               # the first point stays where it is
    return sum(f(s + d * k[..., 0]) for d in w) / 9


def pleat(a, s):
    """-1..1: folds of gathered cloth. No two are as wide or as deep as each other, some die out, some split on the way down."""
    w = a / (2 * np.pi)
    a = a + .30 * np.sin(a + .8) + .17 * np.sin(2 * a + 2.1) + .10 * np.sin(3 * a + .4)          # wide ones and narrow ones
    a = a + .20 * noise(w * 6, s * 1.6 + 3, 5, 6) * S(.05, .7, s)
    p = np.abs(np.sin(a * PLEATS / 2 + .5 * np.sin(2 * a))) ** .75
    q = np.abs(np.sin(a * 7 / 2 + 1.1 + .4 * np.sin(3 * a))) ** .8
    each = 1 + .32 * noise(w * 9, s * 1.1, 6, 9)
    return (2 * (p * (1 - .55 * S(.5, 1.5, s)) + q * .55 * S(.5, 1.5, s)) - 1.05) * each


class Shape:
    """The surface: (t, a) -> place. t = length down the middle until SPLIT, then on round the bottom to SPLIT + 1."""
    def __init__(self, ob):
        P = kit.coords(ob)
        g = {x.index: x.name for x in ob.vertex_groups}
        tail = np.array([any(g[q.group] == "SackTail" and q.weight > .5 for q in v.groups) for v in ob.data.vertices])
        ob.data.calc_loop_triangles()
        T = np.array([t.vertices[:] for t in ob.data.loop_triangles])
        Lp = np.array([t.loops[:] for t in ob.data.loop_triangles])
        k = ~tail[T].any(1)
        self.P, self.T = P, T[k]
        self.uv = np.array([q.uv[:] for q in ob.data.uv_layers[0].data])[Lp[k]]
        self.tree = BVHTree.FromPolygons(P.tolist(), self.T.tolist())
        self.d, self.n = S0.frames()
        long = np.linalg.norm(np.diff(S0.PATH, axis=0), axis=1)
        self.L = np.concatenate([[0], np.cumsum(long)])

    def rays(self, t, a):
        """Where each one starts on the old middle line and which way it goes; the axes turn smoothly at the corners."""
        s = np.minimum(t, SPLIT)
        d = sum(self.d[np.clip(np.searchsorted(self.L, np.clip(s + w, 0, 9), side="right") - 1, 0, len(self.d) - 1)] for w in np.linspace(-.35, .35, 9))
        d = unit(d)
        n = sum(self.n[np.clip(np.searchsorted(self.L, np.clip(s + w, 0, 9), side="right") - 1, 0, len(self.d) - 1)] for w in np.linspace(-.35, .35, 9))
        n = unit(n - d * (n * d).sum(-1, keepdims=True))
        out = n * np.cos(a)[..., None] + np.cross(d, n) * np.sin(a)[..., None]
        e = np.clip(t - SPLIT, 0, 1) * np.pi / 2
        way = out * np.cos(e)[..., None] + d * np.sin(e)[..., None]
        return line(S0.PATH, s), way, s

    def old(self, t, a):
        """How far the old cloth is, and which triangle and where on it."""
        o, w, _ = self.rays(t, a)
        shape = t.shape
        r, tri, uv = np.full(t.size, np.nan), np.full(t.size, -1), np.zeros((t.size, 2))
        for i, (p, q) in enumerate(zip(o.reshape(-1, 3), w.reshape(-1, 3))):
            far, v = 0., Vector(q)
            for _ in range(5):                                          # the outermost layer
                h = self.tree.ray_cast(Vector(p) + v * far, v, 1.75 - far)
                if h[0] is None:
                    break
                far += h[3] + 1e-3
                r[i], tri[i] = far, h[2]
                A, B, C = self.P[self.T[h[2]]]
                x = np.array(h[0])
                m = np.linalg.lstsq(np.stack([B - A, C - A], 1), x - A, rcond=None)[0]
                U = self.uv[h[2]]
                uv[i] = U[0] + (U[1] - U[0]) * m[0] + (U[2] - U[0]) * m[1]
        return r.reshape(shape), tri.reshape(shape), uv.reshape(shape + (2,))

    def place(self, t, a, rold):
        _, w, s = self.rays(t, a)
        c = line(C0, s)
        R = np.interp(s, *np.array(WIDE).T)
        deep = np.interp(s, [0, .12, .3, .8, 1.4, 2.1], [.10, .17, .22, .17, .10, 0])
        neck = R * (1 + deep * pleat(a, s))
        k = S(.95, 1.9, t)
        r = neck * (1 - k) + (rold * 1.05 + .02 * pleat(a, s) * (1 - S(1.9, 2.6, t))) * k
        p = c + w * r[..., None]
        # on his back: wider across it and out behind it, and the weight hangs in the bottom. Towards his body it stays as it was
        q = p - (np.array(BAG) + (0, 0, .1))
        m = S(.7, 2.0, t)[..., None]
        low = S(.4, -.7, q[..., 2:3])
        grow = np.concatenate([np.where(q[..., :1] > 0, 1.24, 1.14) + .10 * low, np.where(q[..., 1:2] > 0, 1.20 + .10 * low, 1.0), np.where(q[..., 2:3] < 0, 1.10, 1.0)], -1)
        p = p + q * (grow - 1) * m
        p[..., 1] += .06 * m[..., 0]
        # between the lumps the cloth sags in long folds towards the knot
        fold = .035 * np.sin(3 * a + 2.2 * s + 1.5 * noise(a / (2 * np.pi) * 5, t * 1.5, 9, 5)) * S(1.2, 1.9, t) * (1 - S(SPLIT + .3, SPLIT + .8, t))
        return p + w * fold[..., None]


def smooth_ring(r, n=1):
    for _ in range(n):
        r = (np.roll(r, 1, 1) + 2 * r + np.roll(r, -1, 1)) / 4
        r[1:-1] = (r[:-2] + 2 * r[1:-1] + r[2:]) / 4
    return r


def lie_on(P, names=("Shirt", "RightSleeve"), gap=.03, rounds=6):
    """It lies on his shoulder and back, not in them: whatever of it is inside him comes out to the cloth he wears, and the rest gives way with it."""
    V, T = [], []
    for n in names:
        o = bpy.data.objects[n]
        o.data.calc_loop_triangles()
        T.append(np.array([t.vertices[:] for t in o.data.loop_triangles]) + sum(len(v) for v in V))
        V.append(kit.coords(o))
    tree = BVHTree.FromPolygons(np.concatenate(V).tolist(), np.concatenate(T).tolist())
    was = P.copy()
    for k in range(rounds):
        n = 0
        for i, j in np.ndindex(P.shape[:2]):
            if i == 0:
                continue                                                 # the rope holds the first row
            h = tree.find_nearest(Vector(P[i, j]), .4)
            if h[0] is None:
                continue
            q, nor = np.array(h[0]), np.array(h[1])
            deep = (P[i, j] - q) @ nor
            if deep < gap and (deep > -.4):
                P[i, j] = q + nor * gap
                n += 1
        if k < rounds - 1:
            d = P - was
            e = (np.roll(d, 1, 1) + np.roll(d, -1, 1) + 2 * d) / 4
            e[1:-1] = (e[:-2] + e[2:] + 2 * e[1:-1]) / 4
            P = was + e
    # torn edges of his clothes would peep out where the sack folds under: there the cloth goes over them (bag_sleeve.py measures it while he stands)
    had = os.path.join(HERE, "bag_over.json")
    if os.path.exists(had):
        n = unit(np.cross(np.roll(P, -1, 1) - np.roll(P, 1, 1), np.gradient(P, axis=0)))
        if np.mean(((P - P.mean(1, keepdims=True)) * n).sum(-1)) < 0:
            n = -n
        far = np.zeros(P.shape[0] * P.shape[1])
        for i, x in json.load(open(had)).items():
            far[int(i)] = x
        P = P + n * far.reshape(P.shape[:2])[..., None]
    print("line on him:", n, "points at the end, furthest", np.linalg.norm(P - was, axis=-1).max().round(2))
    return P


def heal(r):
    """Rays that found nothing take what their neighbours have."""
    r = r.copy()
    for _ in range(60):
        bad = np.isnan(r)
        if not bad.any():
            break
        near = np.stack([np.roll(r, 1, 1), np.roll(r, -1, 1), np.vstack([r[:1], r[:-1]]), np.vstack([r[1:], r[-1:]])])
        with np.errstate(all="ignore"):
            import warnings
            warnings.simplefilter("ignore")
            r[bad] = np.nanmean(near, 0)[bad]
    return r


T_ROWS = np.concatenate([np.linspace(0, .3, 7)[:-1], np.linspace(.3, 1.2, 14)[:-1], np.linspace(1.2, SPLIT, 13)[:-1], np.linspace(SPLIT, SPLIT + .97, 12)])
BODY, TAIL_V, TAIL_H, ROPE_V = .73, .755, .16, .965                                  # the picture from below: the sack, the end he holds, the rope
V_AT = lambda t: .01 + BODY * np.interp(t, [0, .3, 1.2, SPLIT, SPLIT + 1], [0, .11, .42, .70, 1])        # more of the picture for what he sees himself
T_AT = lambda v: np.interp((v - .01) / BODY, [0, .11, .42, .70, 1], [0, .3, 1.2, SPLIT, SPLIT + 1])

# what his fist holds, from inside the neck down and out below his little finger
TAIL = np.array([(-.62, .02, 9.31), KNOT, (-.582, -.35, 9.235), (-.582, -.43, 9.20), FIST, (-.565, -.72, 8.80), (-.55, -.78, 8.62), (-.54, -.82, 8.42)])
TAIL_R = [.13, .20, .14, .125, .125, .15, .20, .27]
HEM = 12


def folds(a, u):
    """-1..1: how the gathered end falls. Crumpled cloth: big folds, small ones in them, none like the next."""
    b = a + .28 * np.sin(a + 1.3) + .16 * np.sin(2 * a + .4) + .22 * noise(a / (2 * np.pi) * 7, u * 3.1 + 2, 71, 7)
    w = np.cos(HEM / 3 * b + .7) * .42 + np.cos(HEM * .75 * b + 1 + 1.3 * np.sin(a)) * .34 + np.cos(17 * b + 2 * np.sin(2 * a)) * .16
    return w + .22 * noise(a / (2 * np.pi) * 13, u * 5.3, 72, 13)


def tail_at(u, a):
    """u 0..1 along it, 1..1.25 back in at the hem."""
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(TAIL, axis=0), axis=1))])
    s = np.minimum(u, 1) * L[-1]
    f = lambda q: np.stack([np.interp(q, L, TAIL[:, i]) for i in range(3)], -1)
    c = (f(np.maximum(s - .06, 0)) + f(s) + f(np.minimum(s + .06, L[-1]))) / 3
    d = unit(f(np.minimum(s + .05, L[-1])) - f(np.maximum(s - .05, 0)))
    x = np.broadcast_to(np.array([1., 0, 0]), d.shape)
    n = unit(x - d * (x * d).sum(-1, keepdims=True))
    r = np.interp(s, L, TAIL_R)
    late = S(.62, 1, np.minimum(u, 1))
    wave = folds(a, np.minimum(u, 1))
    r = r * (1 + (.10 + .30 * late) * wave + .10 * late * noise(a / (2 * np.pi) * 5, u * 4, 73, 5))
    c = c + (np.stack([.05 * np.sin(2 * a + 1), .04 * np.cos(3 * a), .03 * np.sin(a + 2)], -1) * late[..., None])
    back = np.maximum(u - 1, 0) * 4
    r = r * (1 - .30 * back)
    p = c + n * (np.cos(a) * r)[..., None] + np.cross(d, n) * (np.sin(a) * r)[..., None]
    p = p - d * ((.36 * back) + (.05 + .05 * np.cos(5 * a + 1) + .03 * np.cos(11 * a) + .05 * noise(a / (2 * np.pi) * 31, u * 0, 74, 31)) * late * (u <= 1))[..., None]
    return p


def rope_line():
    """Three turns round the neck, and the two ends."""
    c, d = np.array((-.582, -.385, 9.22)), unit(np.array((.0, -.90, -.42)))
    n = unit(np.array([1., 0, 0]) - d * d[0])
    b = np.cross(d, n)
    w = np.linspace(0, 6 * np.pi, 127)
    coil = c + d * ((w / (6 * np.pi) - .5) * .15)[:, None] + (n * np.cos(w)[:, None] + b * np.sin(w)[:, None]) * (.158 + .012 * np.sin(2.3 * w))[:, None]
    ends = []
    k = c - n * .21 + np.array((0, 0, .02))
    for x, y, z in ((-.10, -.05, -.42), (-.16, .10, -.30)):
        t = np.linspace(0, 1, 15)[:, None]
        ends.append(k + np.array((x, y, 0)) * np.sin(t * 1.5) + np.array((0, 0, z)) * t ** 1.4 + np.array((0, 0, .05)) * np.sin(np.pi * t))
    knot = k + .055 * np.array([(np.cos(q) * .9, np.sin(2 * q), np.sin(q)) for q in np.linspace(0, 2 * np.pi, 25)])
    return [coil, knot] + ends


def loose():
    """Lines and thickness of what has come undone."""
    rng = np.random.default_rng(4)
    ropes, out = rope_line(), []
    for i, many in ((0, 30), (1, 6), (2, 7), (3, 7)):
        L = ropes[i]
        d = unit(np.gradient(L, axis=0))
        mid = L.mean(0)
        for _ in range(many):
            j = rng.integers(2, len(L) - 1)
            o = unit((L[j] - mid) * (1 if i == 0 else 0) + rng.normal(0, .12 if i == 0 else 1, 3))
            o = unit(o - d[j] * (o @ d[j]))
            long, w = rng.uniform(.02, .06) * rng.choice((.7, 1, 1.5)), np.linspace(0, 1, 4)[:, None]
            out.append((L[j] + o * .030 + (d[j] * rng.choice((-1, 1)) * .8 * w + o * (.55 * w + .25 * w * w)) * long + np.array((0, 0, -.35)) * long * w * w, rng.uniform(.002, .0036)))
    for i in (2, 3):                                                     # the ends of the rope come apart
        L = ropes[i]
        e = unit(L[-1] - L[-2])
        for _ in range(11):
            w = np.linspace(0, 1, 4)[:, None]
            side = rng.normal(0, 1, 3)
            side = unit(side - e * (side @ e))
            out.append((L[-1] - e * .03 + side * .016 + (e * w + side * .45 * w * w) * rng.uniform(.04, .10), rng.uniform(.004, .006)))
    a = rng.uniform(0, 2 * np.pi, 34)
    hem, up = tail_at(np.ones(34), a), tail_at(np.full(34, .93), a)
    for p, q in zip(hem, up):
        e, w = unit(p - q), np.linspace(0, 1, 4)[:, None]
        side = rng.normal(0, .35, 3)
        out.append((p - e * .03 + (e * w + side * w * w + np.array((0, 0, -.4)) * w * w) * rng.uniform(.02, .055) * rng.choice((.6, 1, 1, 2)), rng.uniform(.002, .0038)))
    return out


LAY = 36                                       # turns of the rope's strands in 5 studs
SIDES = 9


def tube(P, r, sides=SIDES):
    d = unit(np.gradient(P, axis=0))
    n = np.zeros_like(d)
    x = np.array([.3, .5, .81])
    for i in range(len(P)):
        x = unit(x - d[i] * (x @ d[i]))
        n[i] = x
    w = np.linspace(0, 2 * np.pi, sides, endpoint=False)
    if np.ndim(r) == 0:                             # three strands, laid round each other, never quite even
        far = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
        r = r * (1 + .13 * np.cos(3 * w[None] + 2 * np.pi * LAY / 5 * far[:, None]) + .06 * np.sin(far * 9)[:, None])[..., None]
    V = P[:, None] + r * (n[:, None] * np.cos(w)[None, :, None] + np.cross(d, n)[:, None] * np.sin(w)[None, :, None])
    return V


def grid(rows, cols, start, flip=False):
    F, K = [], []
    for i in range(rows - 1):
        for j in range(cols):
            q = (i * cols + j, i * cols + (j + 1) % cols, (i + 1) * cols + (j + 1) % cols, (i + 1) * cols + j)
            k = ((i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j))
            F.append([start + v for v in (q[::-1] if flip else q)])
            K.append(k[::-1] if flip else k)
    return F, K


def make(name, V, F, UV, mat):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(map(float, v)) for v in V], [], F)
    lay = me.uv_layers.new(name="UVMap")
    flat = np.array([c for f in UV for c in f], np.float32)
    lay.data.foreach_set("uv", flat.ravel())
    me.materials.append(mat)
    me.shade_smooth()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    return o


def picture(name, a, data=False):
    im = bpy.data.images.new(name, a.shape[1], a.shape[0], alpha=False)
    if data:
        im.colorspace_settings.name = "Non-Color"
    q = np.ones(a.shape[:2] + (4,), np.float32)
    q[..., :3] = a if a.ndim == 3 else a[..., None]
    im.pixels.foreach_set(np.clip(q, 0, 1).ravel())
    return im


def soft(a, px):
    """Blurred by px points; goes round at the sides."""
    f = lambda n: np.exp(-2 * (np.pi * np.fft.fftfreq(n) * px) ** 2)
    g = np.fft.fft2(a, axes=(0, 1)) * (f(a.shape[0])[:, None] * f(a.shape[1])[None]).reshape(a.shape[:2] + (1,) * (a.ndim - 2))
    return np.fft.ifft2(g, axes=(0, 1)).real


def look(im, y, x):
    """im at y, x (points), soft; x goes round."""
    H, W = im.shape[:2]
    y = np.clip(y, 0, H - 1.001)
    i, j = np.floor(y).astype(int), np.floor(x).astype(int)
    fy, fx = (y - i)[..., None], (x - j)[..., None]
    at = lambda p, q: im[np.minimum(p, H - 1), q % W]
    return (at(i, j) * (1 - fx) + at(i, j + 1) * fx) * (1 - fy) + (at(i + 1, j) * (1 - fx) + at(i + 1, j + 1) * fx) * fy


CLOSE, FAR = 60, 42                                                             # threads in a stud: near his eyes, and on the bag
S_AT = np.linspace(0, 8, 801)
SO_FAR = np.concatenate([[0], np.cumsum(np.interp(S_AT[1:], [1.1, 2.1, 4.0, 4.2], [CLOSE, FAR, FAR, CLOSE])) * .01])


def weave_at(U, s, girth, seed):
    """Coarse sackcloth, thread over thread. Fine where he has it half a stud from his eyes (34 a stud looked like a chequered towel there, 30 Dec, Studio).
    Where the girth shrinks another number of threads takes over."""
    many = np.interp(s, [1.1, 2.1, 4.0, 4.2], [CLOSE, FAR, FAR, CLOSE])
    counts = np.array([42, 60, 82, 110, 145, 190, 256])
    want = np.interp(np.log(np.clip(girth * many, 42, 256)), np.log(counts), np.arange(len(counts))) + .45 * noise(U * 9, s * 7, seed, 9)
    pick = np.clip(np.round(want), 0, len(counts) - 1).astype(int)
    nu = counts[pick] * U + .5 * noise(U * 24, s * 9, seed + 1, 24) + .25 * noise(U * 90, s * 30, seed + 6, 90)
    nv = np.interp(s, S_AT, SO_FAR) + .5 * noise(U * 18, s * 7, seed + 2, 18) + 1.6 * noise(U * 4, s * 2, seed + 3, 4) + .25 * noise(U * 80, s * 25, seed + 7, 80)
    over = (np.floor(nu) + np.floor(nv)) % 2
    h1, h2 = np.abs(np.sin(np.pi * (nu % 1))) ** .55, np.abs(np.sin(np.pi * (nv % 1))) ** .55
    thread = np.where(over > .5, h1 * (.80 + .20 * h2), h2 * (.80 + .20 * h1))
    return thread * (1 + .34 * noise(np.floor(nu) * .9, s * 5, seed + 4) + .34 * noise(np.floor(nv) * .9, U * 12, seed + 5))


def paint(shape, src, out, name):
    """Own pictures: rows of the picture = v from below, columns = round the sack.
    The neck and the end in his fist are made of the bag's own painted cloth (30 Dec, Brady: "starts out too cartoonish and gets realistic rlly fast"):
    pieces of it, as large as on the bag, laid over each other with soft ragged edges, so stains, dirt and wear go on up to the rope."""
    H, W = src.shape[:2]
    n = 512
    vv, uu = np.meshgrid((np.arange(n) + .5) / n, (np.arange(n) + .5) / n, indexing="ij")
    keep = vv[:, 0] < .01 + BODY
    t, a = np.clip(T_AT(vv[keep]), 0, SPLIT + .97), uu[keep] * 2 * np.pi
    had = out + "/" + name + "_old.npy"                                         # the slow part: kept
    if os.path.exists(had):
        col = np.load(had)
    else:
        r, tri, uv = shape.old(t, a)
        x, y = np.clip((uv[..., 0] * W).astype(int), 0, W - 1), np.clip((uv[..., 1] * H).astype(int), 0, H - 1)
        col = src[y, x].copy()
        col[tri < 0] = np.nan
        for i in range(3):
            col[..., i] = heal(col[..., i])
        np.save(had, col)
    rows = keep.sum()
    v = (np.arange(PIC) + .5) / PIC
    V, U = np.meshgrid(v, v, indexing="ij")
    T, an = T_AT(V), U * 2 * np.pi
    body, rope = V < .01 + BODY + .012, V > ROPE_V - .005
    tail_u = np.clip((V - TAIL_V) / TAIL_H, 0, 1.25)
    A = look(col, np.clip(V * n - .5, 0, rows - 1), U * n - .5)
    s = np.where(body, np.where(T > SPLIT, SPLIT + (T - SPLIT) * 1.4, T), 5 + 1.3 * tail_u)              # studs along it
    ring = np.interp(T, [0, .3, .75, 1.2, SPLIT, SPLIT + 1], [1.75, 3.2, 4.6, 5.3, 6.4, 3.4])           # studs round it, folds and all
    girth = np.where(body, ring, np.interp(tail_u, [0, .3, .6, 1], [1.1, 1.0, 1.1, 2.0]))

    # --- the bag's cloth, carried on
    lum = col.mean(-1)
    good = (t[:, 0] > 1.30) & (t[:, 0] < 2.75)
    mid = np.median(lum[good])
    calm = col * np.minimum(1, (mid * 1.75) / np.maximum(lum, 1e-4))[..., None]                          # bones and stitches stay on the bag
    C, total = np.zeros(V.shape + (3,)), np.zeros(V.shape)
    rng = np.random.default_rng(12)
    lo, hi = 1.38, 2.62
    for i in range(12):
        c = (i % 6) / 6 + rng.uniform(-.04, .04)
        d = (U - c + .5) % 1 - .5
        win = np.clip(1 - np.abs(d) / .32, 0, 1) ** 1.6
        turn = rng.uniform(-.35, .35)
        x, y = d * girth, s + rng.uniform(0, 9)
        x, y = x * np.cos(turn) - (y % 50) * np.sin(turn) * .2, y + x * np.sin(turn)
        y = np.abs((y / (hi - lo)) % 2 - 1) * (hi - lo) + lo                                              # there and back again
        px = (rng.uniform(0, 1) + x / 6.2) * n
        w = win * np.exp(5.5 * (noise(U * 7, s * 2.6, 60 + i, 7) + .45 * noise(U * 19, s * 7, 80 + i, 19)))
        C += look(calm, V_AT(y) * n - .5, px) * w[..., None]
        total += w
    C /= total[..., None]
    k = S(.55, 1.75, T + .42 * noise(U * 5, T * 2.2, 41, 5) + .16 * noise(U * 17, T * 7, 42, 17)) * body              # a long, ragged change
    near = soft(np.where(body[..., None], A, C), 60)
    C = C * (1 - .5 * k[..., None]) + C / np.maximum(soft(C, 60), .01) * near * .5 * k[..., None]
    C = C * (1 - k[..., None]) + A * k[..., None]

    # --- folds: dark and dirty deep down, worn pale along the top, with creases running along them
    wave = folds(an, np.clip(tail_u, 0, 1))
    pl = np.clip(np.where(body, pleat(an, np.minimum(T, SPLIT)), wave * (.45 + .55 * S(.3, 1, tail_u))), -1.2, 1.2)
    far = np.where(body, 1 - S(.9, 2.2, T), 1)
    lean = .5 * noise(U * 8, s * 1.5, 44, 8)
    crease = np.zeros_like(U)
    for q, (cu, cs, amp) in enumerate(((22, 1.3, .5), (41, 2.4, .32), (77, 4.0, .22))):
        r = 1 - np.abs(noise((U * cu + lean) % cu, s * cs, 45 + q, cu)) * 2
        crease += amp * np.clip(r, 0, 1) ** 5
    wrinkle = np.clip(1 - np.abs(noise(U * 9 , s * 9 + 1.6 * noise(U * 6, s * 2, 49, 6), 48, 9)) * 2.4, 0, 1) ** 4      # across them, a few
    wrinkle *= S(-.1, .5, noise(U * 6, s * 2.2, 50, 6))
    deep = np.clip(-pl - .15 + .25 * noise(U * 13, s * 3, 51, 13), 0, 1) ** 1.3
    top = np.clip(pl - .35 + .35 * noise(U * 15, s * 6, 52, 15), 0, 1)
    shade = 1 + far * (.10 * pl - .50 * deep + .20 * top) - (.12 + .24 * far) * crease - .16 * far * wrinkle
    shade *= np.where(body, .64 + .36 * S(0, .16, T + .05 * noise(U * 12, T * 9, 53, 12)), 1)            # dark where the rope pulls it in
    C = C * np.clip(shade, .2, 1.5)[..., None]
    # his hand's grease and dirt round the grip, dust higher up
    grip = np.where(body, 1 - S(.0, .55, T), 1 - .7 * S(.55, .95, tail_u)) * np.clip(.55 + .8 * noise(U * 6, s * 4, 54, 6) + .4 * noise(U * 21, s * 13, 55, 21), 0, 1)
    C = C * (1 - .34 * grip[..., None] * np.array((.85, .97, 1.08)))
    spots = np.clip(noise(U * 34, s * 13, 56, 34) + .5 * noise(U * 90, s * 33, 57, 90) - .62, 0, 1) * far
    C = C * (1 - 1.1 * np.clip(spots, 0, .6))[..., None]
    weave = weave_at(U, s, girth, 31)
    worn = np.clip(.85 + .5 * noise(U * 11, s * 4, 58, 11), .5, 1.2)                                       # here you see the threads, there they are matted
    C = C * (1 + worn * .46 * (weave - .72))[..., None]
    grain = noise(U * 512, V * 700, 59) * .5 + noise(U * 256, V * 256, 60) * .5
    C = C * (1 + .07 * grain)[..., None]

    # --- rope: three strands of straw, dirty in the grooves, with loose fibres and the bag's colours
    rv = (V - ROPE_V) / (1 - ROPE_V)
    turn = U * LAY + rv * 3 + .5
    st = turn % 1
    strand = np.sin(np.pi * st) ** .55
    fibre = noise(turn * 9 % 256, (U * LAY - rv * 1.5) * 3.1, 62) * .55 + noise(turn * 21 % 256, U * LAY * 5, 63) * .45
    base = np.median(col[good].reshape(-1, 3), 0) * np.array((1.02, .97, .90))
    Rp = base * ((.30 + .78 * strand) * (1 + .38 * fibre) * (1 + .30 * noise(U * 23, rv * 2, 64, 23) + .2 * noise(np.floor(turn) * 1.7, rv * 0, 65)))[..., None]
    C = np.where(rope[..., None], Rp, C)

    # --- heights for the normal map, in studs
    fine = C.mean(-1)
    fine = np.clip((fine - soft(fine, 7)) / max(fine.mean(), .01), -.6, .6)
    h = .0045 * weave * worn - .020 * far * crease - .012 * far * wrinkle + .010 * fine * (1 - .5 * k)
    h = np.where(rope, .016 * strand + .005 * fibre, h)
    size_v = np.where(body, np.gradient(T_AT(v))[:, None] * PIC * np.where(T > SPLIT, 1.4, 1), np.where(rope, .23 / (1 - ROPE_V), 1.3 / TAIL_H))
    size_u = np.where(rope, 5., girth)
    hu = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / 2 * PIC / size_u
    hv = np.gradient(h, axis=0) * PIC / np.maximum(size_v, .5)
    N = np.stack([-hu * .8, -hv * .8, np.ones_like(h)], -1)
    N = unit(N) * .5 + .5
    R = np.clip(.97 - .05 * weave - .16 * np.where(rope, 0, grip), 0, 1)                                      # greasy where he holds it
    ims = []
    for n_, q, data in (("color", C, False), ("normal", N, True), ("rough", R, True)):
        q = q.reshape(PIC // 2, 2, PIC // 2, 2, -1).mean((1, 3)).squeeze()         # Roblox makes 1024 of anything larger: better our way
        im = picture(name + "_" + n_ + ".png", q, data)
        im.filepath_raw, im.file_format = out + "/" + name + "_" + n_ + ".png", "PNG"
        im.save()
        ims.append(im)
    return ims


def material(name, ims):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    t = m.node_tree
    p = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED")
    tex = []
    for im in ims:
        n = t.nodes.new("ShaderNodeTexImage")
        n.image = im
        tex.append(n)
    t.links.new(tex[0].outputs[0], p.inputs["Base Color"])
    t.links.new(tex[2].outputs[0], p.inputs["Roughness"])
    b = t.nodes.new("ShaderNodeNormalMap")
    t.links.new(tex[1].outputs[0], b.inputs["Color"])
    t.links.new(b.outputs[0], p.inputs["Normal"])
    t.nodes.active = tex[0]
    return m


def weights(P, t, a, tail):
    """As in sack.py, only that length and side are known here and needn't be found."""
    s = np.where(t > SPLIT, SPLIT + (t - SPLIT) * 1.4, t)
    keep = S0.follow
    S0.follow = lambda _: (s, None, a)
    try:
        return S0.weights(P, tail)
    finally:
        S0.follow = keep


def main(out, src=None, name="Sack"):
    bpy.ops.wm.open_mainfile(filepath=src or out + "/sack.blend")
    rig, o = bpy.data.objects["Rig"], bpy.data.objects["Sack"]
    im = next(n.image for n in o.data.materials[0].node_tree.nodes if n.type == "TEX_IMAGE" and "color" in n.image.name)
    px = np.empty(im.size[0] * im.size[1] * 4, np.float32)
    im.pixels.foreach_get(px)
    shape = Shape(o)
    ims = paint(shape, px.reshape(im.size[1], im.size[0], 4)[..., :3].astype(float), out, name)
    cloth = material("SackCloth", ims)
    w = np.linspace(0, 2 * np.pi, AROUND, endpoint=False)
    t, a = np.meshgrid(T_ROWS, w, indexing="ij")
    r = smooth_ring(heal(shape.old(t, a)[0]), 1)
    P = lie_on(shape.place(t, a, r))
    end = P[-1].mean(0)
    V, F, UV = [P.reshape(-1, 3)], *grid(len(T_ROWS), AROUND, 0)
    uv = lambda K, vs, cols, wide=1.: [[(c / cols * wide, vs[i]) for i, c in k] for k in K]
    UV = uv(UV, V_AT(T_ROWS), AROUND)
    n = P.size // 3
    V.append(end[None])
    for j in range(AROUND):                                              # the last hole
        F.append([n, n - AROUND + (j + 1) % AROUND, n - AROUND + j])
        UV.append([((j + q) / AROUND, V_AT(T_ROWS[-1] + b)) for q, b in ((.5, .03), (1, 0), (0, 0))])
    tt, aa = [t.ravel(), [SPLIT + 1]], [a.ravel(), [0]]
    n += 1
    # the end he holds
    u = np.concatenate([np.linspace(0, .6, 9)[:-1], np.linspace(.6, 1, 10), [1.08, 1.25]])
    cols = 92
    ut, at = np.meshgrid(u, np.linspace(0, 2 * np.pi, cols, endpoint=False), indexing="ij")
    Q = tail_at(ut, at).reshape(-1, 3)
    f, k = grid(len(u), cols, n)
    V.append(Q); F += f; UV += uv(k, TAIL_V + TAIL_H * u, cols)
    n += len(Q)
    more = len(Q)
    ropes = n                                                            # closed all round, needs no back
    for i, L in enumerate(rope_line()):
        q = tube(L, .036 if i != 1 else .042)
        f, k = grid(len(L), SIDES, n)
        V.append(q.reshape(-1, 3)); F += f
        long = np.linalg.norm(np.diff(L, axis=0), axis=1).sum()
        UV += [[(b * long / 5 / (len(L) - 1), ROPE_V + (1 - ROPE_V) * c / SIDES) for b, c in e] for e in k]
        n += q.size // 3
        more += q.size // 3
    for L, r in loose():                                                 # frayed: fibres out of the rope, threads out of the hem
        q = tube(L, np.linspace(r, r * .35, len(L))[:, None, None], 3)
        f, k = grid(len(L), 3, n)
        V.append(q.reshape(-1, 3)); F += f
        UV += [[(.004 * b + .137 * n % 1, ROPE_V + (1 - ROPE_V) * (.45 + .01 * c)) for b, c in e] for e in k]
        n += q.size // 3
        more += q.size // 3
    V = np.concatenate(V)
    tail = np.r_[np.zeros(len(V) - more, bool), np.ones(more, bool)]
    tt, aa = np.r_[np.concatenate(tt), np.zeros(more)], np.r_[np.concatenate(aa), np.zeros(more)]
    lined = ~tail & (tt > T_ROWS[NECK - 1] - 1e-6)                      # the neck has cloth on both sides, the dark begins below it
    # One-sided cloth: seen from inside, the bag would come through its lining when he opens it (30 Dec, Studio).
    # Only what has no lining gets a back of its own: the end he holds and the neck.
    hem = (tail | (tt < T_ROWS[NECK] + 1e-6)) & (np.arange(len(V)) < ropes)
    back = [i for i, q in enumerate(F) if all(hem[x] for x in q)]
    twin = {x: len(V) + i for i, x in enumerate(sorted({x for i in back for x in F[i]}))}
    front = len(F)
    F += [[twin[x] for x in F[i][::-1]] for i in back]
    UV += [UV[i][::-1] for i in back]
    old = list(twin)
    V, tail, tt, aa, lined = np.r_[V, V[old]], np.r_[tail, tail[old]], np.r_[tt, tt[old]], np.r_[aa, aa[old]], np.r_[lined, np.zeros(len(old), bool)]
    for q in ("Sack", "SackInside"):
        bpy.data.objects.remove(bpy.data.objects[q])
    new = make("Sack", V, F, UV, cloth)
    # the dark inside: the bag alone, a little smaller, looking in
    m = lined
    keep = {int(x): i for i, x in enumerate(np.nonzero(m)[0])}
    fi = [[keep[x] for x in q[::-1]] for q in F[:front] if all(x in keep for x in q)]
    nor = np.array([v.normal[:] for v in new.data.vertices])
    dark = bpy.data.materials.get("SackInside") or bpy.data.materials.new("SackInside")
    ins = make("SackInside", V[m] - nor[m] * .035, fi, [[(.5, .5)] * len(q) for q in fi], dark)
    for q, e, tq, aq in ((new, tail, tt, aa), (ins, np.zeros(m.sum(), bool), tt[m], aa[m])):
        dress(q, weights(kit.coords(q), tq, aq, e))
        q.modifiers.new("Rig", "ARMATURE").object = rig
        q.parent = rig
        print(q.name, len(q.data.vertices), "points", kit.tris(q), "triangles, free", sum(1 for v in q.data.vertices if not v.groups), kit.coords(q).min(0).round(2), kit.coords(q).max(0).round(2))
    bpy.ops.wm.save_as_mainfile(filepath=out + "/bag.blend")
    S0.export(out, rig, [new, ins])


if __name__ == "__main__":
    main(*sys.argv[sys.argv.index("--") + 1:])
