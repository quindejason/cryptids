"""The second workshop for props (26 Dec 2026). Same building words as shape.py, another finish:
  * A piece is split by SURFACE, not painted from one picture: wood, bark, tin, paint ... each repeat (surfaces.py), so they are sharp from close by at any size.
  * The colour, the shade in the corners, dirt at the foot, moss on top and the difference between one board and the next are vertex colours. The surface is multiplied by them.
  * Roblox lays a material over a MeshPart along the axes of the part. So everything whose grain runs along one axis is one mesh, and that mesh is turned
    until its grain runs along X. The part turns it back (attribute Turn, see CinemaBuilders/Forge).
  * Boards are boards. Walls, floors and roofs are laid piece by piece, with gaps, and can be broken.

Use:  import forge                      before anything that imports shape, houses or build
      forge.use({strip: (surface, (r, g, b), spread)})      what each strip of the old picture is now
      forge.main("PineKit", names)      OUT/PineKit.glb and OUT/PineKitPieces.luau;   first name "look": pictures
Cards (…_Leaf) keep their picture with holes."""
import sys, os, math, zlib
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import bpy
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
from mathutils.geometry import tessellate_polygon
import shape
import calm
import twin
from shape import V, unit, frame

Plain = shape.Shape
STRIPS = []                 # (v0, v1, surface, dye, spread)
LONG = 3.2                  # no edge is longer than this, or there is nothing for the shade to hold on to
ALONG = {"Rough", "Bark", "PineBark", "Tin", "Rust", "Shake", "Walnut", "Thatch", "PalmBark"}      # surfaces with a grain
SHADE = {}                  # prop -> dict(ground=, reach=, moss=, dirt=)
PAINT = {}                  # prop -> colours(P) for its Glow: what shines by itself, such as the sky behind a window
LIMIT = 9000                # faces in one mesh
CALM = True                 # no two boards share a surface


def use(table):
    STRIPS[:] = [s for s in STRIPS if s[0] >= 10]
    for strip, (surface, dye, spread) in table.items():
        STRIPS.append((strip[0], strip[1], surface, np.array(dye, float) / 255, spread))


def dye(surface, color, spread=.12):
    """A strip of its own: this surface in this colour. For everything that is built new."""
    v = 10.0 + len(STRIPS)
    STRIPS.append((v, v + .5, surface, np.array(color, float) / 255, spread))
    return (v, v + .5)


def find(v):
    """The strip this v lies in, or the nearest one."""
    return min(STRIPS, key=lambda s: max(s[0] - v, v - s[1], 0))[2:]


class Forge(Plain):
    """Remembers which faces belong to one board. ids runs next to p: one entry for every add."""
    def __init__(self, name, scale=5.0):
        super().__init__(name, scale)
        self.ids, self.deep, self.id = [], 0, 0
        self.dyes = {}                   # board -> its own colour
        self.dye = None                  # a colour for everything that follows, instead of the strip's
        self.long = LONG                 # no edge is longer than this
        self.kind = None                 # a name of its own for these meshes: Foot = the part of a tree people bump into
        self.along = None                # 0, 1 or 2: all grain runs this way, so that a tree with its branches is one mesh

    @property
    def leaf(self):
        return self.name.endswith(("_Leaf", "_Rime"))              # Rime = the snow on a bough: cards too, seen from above only

    def add(self, pts, nrm, faces, uvs):
        if self.deep == 0:
            self.id += 1
        if self.dye is not None:
            self.dyes[self.id] = np.array(self.dye, float) / 255
        self.ids.append(self.id)
        super().add(pts, nrm, faces, uvs)

    def _one(self, fn, *a, **k):
        if self.deep == 0:
            self.id += 1
        self.deep += 1
        try:
            return fn(*a, **k)
        finally:
            self.deep -= 1

    def tube(self, *a, **k):
        return self._one(super().tube, *a, **k)

    def slab(self, *a, **k):
        return self._one(super().slab, *a, **k)

    def box(self, size, at, strip, m=None, bevel=0.0, grain=None, scale=None, hide=(), cut=None):
        """Corners are broken along the grain, so that they catch the light. hide = sides nobody sees, as (axis, way). cut = how wide the broken edge is."""
        return self._one(self._box, size, at, strip, m, grain, hide, cut)

    def _box(self, size, at, strip, m, grain, hide, cut):
        size, at = np.asarray(size, float), np.asarray(at, float)
        m = np.eye(3) if m is None else np.asarray(m, float)
        g = int(np.argmax(size)) if grain is None else grain
        a, b = [i for i in range(3) if i != g]
        h = size / 2
        thin = min(h[a], h[b])
        c = cut if cut is not None else (0 if thin < .07 or size[g] < .5 else min(.11, thin * .42))
        v = (strip[0] + strip[1]) / 2
        if c:
            ring = [(h[a] - c, -h[b]), (h[a], -h[b] + c), (h[a], h[b] - c), (h[a] - c, h[b]), (-h[a] + c, h[b]), (-h[a], h[b] - c), (-h[a], -h[b] + c), (-h[a] + c, -h[b])]
            side = [None, (a, 1), None, (b, 1), None, (a, -1), None, (b, -1)]       # which side edge i -> i+1 is; None = the broken corner
        else:
            ring = [(h[a], -h[b]), (h[a], h[b]), (-h[a], h[b]), (-h[a], -h[b])]
            side = [(a, 1), (b, 1), (a, -1), (b, -1)]
        def P(q, t):
            x = np.zeros(3)
            x[a], x[b], x[g] = q[0], q[1], t
            return at + m @ x
        n = len(ring)
        for i in range(n):
            q, r = np.array(ring[i]), np.array(ring[(i + 1) % n])
            if side[i] in hide:
                continue
            if side[i] is None and any(k in hide for k in (side[i - 1], side[(i + 1) % n])):
                pass
            d = r - q
            out = np.zeros(3)
            out[a], out[b] = d[1], -d[0]
            out = m @ unit(out)
            pts = [P(q, -h[g]), P(r, -h[g]), P(r, h[g]), P(q, h[g])]
            self._quad(pts, out, [(-h[g], v), (-h[g], v), (h[g], v), (h[g], v)])
        for way in (-1, 1):
            if (g, way) in hide:
                continue
            pts = [P(q, way * h[g]) for q in ring]
            out = np.zeros(3)
            out[g] = way
            out = m @ out
            o = list(range(n))
            if np.dot(np.cross(pts[1] - pts[0], pts[2] - pts[1]), out) < 0:
                o = o[::-1]
            uv = [(ring[i][0], v) for i in o]
            self.add(pts, [out] * n, [tuple(o)], [tuple(uv)])
        return self

    def _quad(self, pts, out, uv):
        o = (0, 1, 2, 3)
        if np.dot(np.cross(pts[1] - pts[0], pts[2] - pts[0]), out) < 0:
            o = (3, 2, 1, 0)
        self.add(pts, [out] * 4, [o], [tuple(uv[i] for i in o)])


shape.Shape = Forge


# ---------------------------------------------------------------- noise in space, cheap
def _hash(i, j, k, seed):
    n = (i * 73856093) ^ (j * 19349663) ^ (k * 83492791) ^ (seed * 2654435)
    n = (n ^ (n >> 13)) * 1274126177 & 0x7fffffff
    return ((n ^ (n >> 16)) & 0xffff) / 65535.0


def noise(P, size, seed=0):
    """-1..1, smooth, about `size` studs from hill to hill."""
    q = np.asarray(P, float) / size + 100
    i = np.floor(q).astype(np.int64)
    f = q - i
    f = f * f * (3 - 2 * f)
    out = 0
    for x in (0, 1):
        for y in (0, 1):
            for z in (0, 1):
                w = (f[:, 0] if x else 1 - f[:, 0]) * (f[:, 1] if y else 1 - f[:, 1]) * (f[:, 2] if z else 1 - f[:, 2])
                out = out + w * _hash(i[:, 0] + x, i[:, 1] + y, i[:, 2] + z, seed)
    return out * 2 - 1


def ease(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# ---------------------------------------------------------------- from faces to meshes
def split(s, long=LONG):
    """Faces -> {(surface, axis): [corners (n, 4 or 3, 3), normals, board ids, dyes]}, cut up until no edge is too long."""
    out = {}
    starts = np.cumsum([0] + [len(p) for p in s.p])
    P, N = np.concatenate(s.p), np.concatenate(s.n)
    owner = np.repeat(np.arange(len(s.p)), [len(p) for p in s.p])
    for f, uv in zip(s.f, s.uv):
        p, n = P[list(f)], N[list(f)]
        surface, tone, spread = find(sum(t[1] for t in uv) / len(uv))
        board = s.ids[owner[f[0]]] if len(s.ids) == len(s.p) else owner[f[0]]
        tone = s.dyes.get(board, tone)
        axis = 0
        if surface in ALONG:                             # the way u grows
            e = p[1:] - p[0]
            du = np.array([t[0] - uv[0][0] for t in uv[1:]])
            d, *_ = np.linalg.lstsq(e, du, rcond=None)
            axis = int(np.argmax(np.abs(d) * (1.0, 1.0, 1.02))) if np.abs(d).max() > 1e-9 else 0
            axis = s.along if s.along is not None else axis
        box = out.setdefault((surface, axis), [])
        row = (zlib.crc32(b"%d %d" % (board, len(s.name))), tone, spread)
        if len(f) == 4:
            a = max(np.linalg.norm(p[1] - p[0]), np.linalg.norm(p[2] - p[3]))
            b = max(np.linalg.norm(p[3] - p[0]), np.linalg.norm(p[2] - p[1]))
            i, j = max(1, math.ceil(a / long - .15)), max(1, math.ceil(b / long - .15))
            if i * j > 1:
                U, W = np.linspace(0, 1, i + 1), np.linspace(0, 1, j + 1)
                grid = lambda q: q[0] * (1 - U[:, None, None]) * (1 - W[None, :, None]) + q[1] * U[:, None, None] * (1 - W[None, :, None]) + q[2] * U[:, None, None] * W[None, :, None] + q[3] * (1 - U[:, None, None]) * W[None, :, None]
                G, H = grid(p[:, None, None].reshape(4, 1, 1, 3)), grid(n.reshape(4, 1, 1, 3))
                for x in range(i):
                    for y in range(j):
                        k = [(x, y), (x + 1, y), (x + 1, y + 1), (x, y + 1)]
                        box.append((np.array([G[q] for q in k]), np.array([H[q] for q in k]), row))
                continue
        if len(f) > 4:                                   # a many-sided end: a fan, unless its outline has notches (a saw): there a fan would lie over itself
            face = sum(np.cross(p[i] - p[0], p[i + 1] - p[0]) for i in range(1, len(f) - 1))
            three = [(0, i, i + 1) for i in range(1, len(f) - 1)]
            if any(np.cross(p[i] - p[0], p[j] - p[0]) @ face < -1e-9 for _, i, j in three):
                three = [t if np.cross(p[t[1]] - p[t[0]], p[t[2]] - p[t[0]]) @ face > 0 else t[::-1] for t in tessellate_polygon([[Vector(q) for q in p]])]
            for t in three:
                box.extend((*q, row) for q in small(p[list(t)], n[list(t)], long * 1.3))
            continue
        if len(f) == 3:
            box.extend((*q, row) for q in small(p, n, long * 1.3))
            continue
        box.append((p, n, row))
    return out


def small(p, n, long):
    """A triangle, halved across its longest edge until none is too long: a corner that lies in the dark must not darken a whole wall."""
    e = [np.linalg.norm(p[(i + 1) % 3] - p[i]) for i in range(3)]
    i = int(np.argmax(e))
    if e[i] <= long:
        return [(p, n)]
    a, b, c = i, (i + 1) % 3, (i + 2) % 3
    m, k = (p[a] + p[b]) / 2, unit(n[a] + n[b])
    return small(np.array([p[a], m, p[c]]), np.array([n[a], k, n[c]]), long) + small(np.array([m, p[b], p[c]]), np.array([k, n[b], n[c]]), long)


LOOK = False
_R = np.random.default_rng(5)
_u = (np.arange(28) + .5) / 28
_DIRS = np.stack([np.sqrt(_u) * np.cos(np.arange(28) * 2.39996), np.sqrt(_u) * np.sin(np.arange(28) * 2.39996), np.sqrt(1 - _u)], 1)


def shade(P, N, tree, reach):
    """How open the sky is over each point: 1 = open, 0 = buried."""
    key = np.round(np.concatenate([P * 24, N * 6], 1)).astype(np.int64)
    _, first, back = np.unique(key, axis=0, return_index=True, return_inverse=True)
    out = np.empty(len(first))
    for c, i in enumerate(first):
        n = N[i]
        a, b = frame(n)
        m = np.stack([a, b, n], 1)
        o = Vector(P[i] + n * (.04 if abs(n[2]) > .3 else .16))   # from a wall we look out past its battens: a board's corners lie under them
        hit = 0.0
        for d in _DIRS @ m.T:
            r = tree.ray_cast(o, d, reach)
            if r[0] is not None:
                hit += 1 - (r[3] / reach) ** .7
        out[c] = 1 - hit / len(_DIRS)
    return out[back.reshape(-1)]


def rain(P, N, k, tree):
    """1 where rain falls, 0 under a roof: nothing grows on the floor of a room."""
    out, seen = np.zeros(len(P)), {}
    for i in np.nonzero(k > .02)[0]:
        q = tuple(np.round(P[i] * 1.5).astype(int))
        if q not in seen:
            seen[q] = float(tree.ray_cast(Vector(P[i] + N[i] * .1 + np.array([0, 0, .3])), Vector((.05, .03, 1)), 80)[0] is None)
        out[i] = seen[q]
    return out


TURN = {                                                 # world -> the mesh's own axes, in Blender's x right, y back, z up
    0: np.eye(3),
    # Roblox sees (-x, z, y). Grain along Blender z = Roblox Y: x' = y, y' = -x, z' = z there
    2: np.array([[0, 0, -1.0], [0, 1, 0], [1, 0, 0]]),
    # grain along Blender y = Roblox Z: x' = z, y' = y, z' = -x there
    1: np.array([[0, -1.0, 0], [1, 0, 0], [0, 0, 1]]),
}


def finish(prop, shapes, ground=True, reach=5.0, moss=0.0, dirt=.6, deep=1.25, low=0.0, mud=(.20, .155, .12), wet=0.0):
    """Shapes of one prop -> meshes {key: object}. low = the height of the ground it stands on, mud = the colour of that ground, wet = how much rain has run down lime walls."""
    solid = [s for s in shapes if not s.leaf and s.p]
    if CALM:
        calm.calm(solid, prop, lambda v: find(v)[0] == "Green")
    if twin.ON:
        twin.look(prop, [x for x in solid if x.kind != "Green"])
    groups = {}
    for s in solid:
        for k, v in split(s, s.long).items():
            groups.setdefault((s.kind or "",) + k, []).extend(v)
    every, polys = [], []
    for rows in groups.values():
        for p, *_ in rows:
            i = len(every)
            every.extend(p.tolist())
            polys.append(tuple(range(i, i + len(p))))
    if not every:
        print("EMPTY", prop)                                # nothing but leaves, or nothing at all
    if ground and every:
        q = np.array(every)
        lo, hi = q.min(0) - 30, q.max(0) + 30
        i = len(every)
        every += [(lo[0], lo[1], low), (hi[0], lo[1], low), (hi[0], hi[1], low), (lo[0], hi[1], low)]
        polys.append((i, i + 1, i + 2, i + 3))
    tree = BVHTree.FromPolygons(every, polys) if polys else None
    made = {}
    for (kind, surface, axis), rows in sorted(groups.items()):
        for part in range(0, len(rows), LIMIT):
            some = rows[part:part + LIMIT]
            P, N = np.concatenate([r[0] for r in some]), np.concatenate([r[1] for r in some])
            count = np.array([len(r[0]) for r in some])
            ids = np.repeat([r[2][0] for r in some], count)
            dye = np.repeat(np.array([r[2][1] for r in some]), count, 0)
            spread = np.repeat([r[2][2] for r in some], count)
            open_ = shade(P, N, tree, reach)
            one = ((ids % 1009) / 504.5 - 1)
            two = ((ids // 1009 % 1013) / 506.5 - 1)
            c = dye * (1 + spread * one)[:, None] * (1 + (spread * .35 * two)[:, None] * np.array([1, .1, -.9]))
            c = c * (.16 + .84 * np.clip(open_, 0, 1) ** deep)[:, None]
            c = c * (1 + .07 * noise(P, 1.7, 3) + .07 * noise(P, 6, 4))[:, None]
            if surface == "Green":                       # leaves: lighter where they are young, no dirt
                c = np.clip(c * (.75 + .5 * ease(-.2, 1, N[:, 2]))[:, None], 0, 1)
            elif surface in ("Snow", "Ice"):             # light goes through it: its shade is pale and blue
                k = np.clip(open_, 0, 1)[:, None]
                c = dye * (np.array([.50, .58, .74]) * (1 - k) + k) * (1 + .03 * noise(P, 2.6, 3))[:, None]
            elif dirt:                                     # rain throws the ground against the lowest two studs
                k = ease(2.6, 0, P[:, 2] - low + 1.1 * noise(P, 1.6, 9)) * dirt
                c = c * (1 - k)[:, None] + np.array(mud) * (.35 + .65 * open_[:, None]) * k[:, None]
            if wet and surface == "Plaster":               # rain has run down the walls, and left them grey and green where they never dry
                run = noise(P * np.array([1, 1, .1]), 1.5, 14) * .6 + noise(P * np.array([1, 1, .16]), 4.5, 15)
                k = ease(.05, .75, run) * (np.abs(N[:, 2]) < .5) * wet
                old = ease(.1, .8, noise(P, 7.5, 16) + .5 * noise(P, 2.2, 17)) * wet
                c = c * (1 - .42 * k)[:, None] * (1 - old[:, None] * np.array([.30, .22, .30]))
            if moss and surface in ("Rough", "Bark", "Stone", "Shake", "Tin"):
                k = ease(.1, .75, N[:, 2]) * ease(.05, .5, noise(P, 4.2, 12) + .45 * noise(P, 1.3, 13) + moss - .5) * ease(.2, .6, open_)
                k = k * rain(P, N, k, tree)
                c = c * (1 - .85 * k)[:, None] + np.array([.33, .42, .20]) * (.85 * k)[:, None]
            if surface == "Glow":                        # light has no shade on it
                c = PAINT[prop](P) if prop in PAINT else dye
            c = np.clip(c, 0, 1)
            Q = P @ TURN[axis].T
            M = N @ TURN[axis].T
            key = kind + surface + str(axis) + ("" if part == 0 else "bcdefgh"[part // LIMIT - 1])
            made[key] = mesh(prop + "_" + key, Q, M, count, c)
    for s in shapes:
        if s.leaf and s.p:
            card = s.name[-4:]
            made[card] = Plain.mesh(s)
            made[card].name = prop + "_" + card
    return made


def mesh(name, P, N, count, c):
    """Corners that agree on place, direction and colour become one."""
    key = np.round(np.concatenate([P * 200, N * 40, c * 90], 1)).astype(np.int64)
    _, first, back = np.unique(key, axis=0, return_index=True, return_inverse=True)
    back = back.reshape(-1)
    ends = np.cumsum(count)
    faces = [tuple(int(k) for k in back[e - n:e]) for e, n in zip(ends, count)]
    good = [len(set(f)) == len(f) for f in faces]
    me = bpy.data.meshes.new(name)
    me.from_pydata(P[first].tolist(), [], [f for f, g in zip(faces, good) if g])
    col = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
    lin = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4) if LOOK else c       # Roblox takes the numbers as they are, Blender wants light
    col.data.foreach_set("color", np.concatenate([lin[first], np.ones((len(first), 1))], 1).astype(np.float32).ravel())
    me.shade_smooth()
    loops = np.empty(len(me.loops), np.int32)
    me.loops.foreach_get("vertex_index", loops)
    n = N[first]
    me.normals_split_custom_set([tuple(n[i]) for i in loops])
    uv = me.uv_layers.new(name="UVMap")                 # only for the pictures made here: laid on along the axes, as Roblox does
    p, q = P[first][loops], n[loops]
    big = np.argmax(np.abs(q), 1)
    u = np.where(big == 0, p[:, 1], p[:, 0])
    v = np.where(big == 2, p[:, 1], p[:, 2])
    uv.data.foreach_set("uv", np.stack([u, v], 1).astype(np.float32).ravel())
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


# ---------------------------------------------------------------- pictures and the file for Roblox
def look_of(surface, folder):
    """A Blender material that shows a mesh as Roblox will: the repeating surface times the vertex colour."""
    surface = surface.replace("Foot", "").replace("Lid", "")
    m = bpy.data.materials.get("Look" + surface)
    if m:
        return m
    m = bpy.data.materials.new("Look" + surface)
    m.use_nodes = True
    t = m.node_tree
    b = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED")
    uv = t.nodes.new("ShaderNodeUVMap")
    uv.uv_map = "UVMap"
    size = t.nodes.new("ShaderNodeVectorMath")
    size.operation = "SCALE"
    size.inputs["Scale"].default_value = 1 / STUDS.get(surface, 8)
    t.links.new(uv.outputs[0], size.inputs[0])

    def pic(what, data):
        n = t.nodes.new("ShaderNodeTexImage")
        n.image = bpy.data.images.load(os.path.join(folder, "s_%s_%s.png" % (surface, what)), check_existing=True)
        if data:
            n.image.colorspace_settings.name = "Non-Color"
        t.links.new(size.outputs[0], n.inputs[0])
        return n
    col = t.nodes.new("ShaderNodeVertexColor")
    col.layer_name = "Col"
    mul = t.nodes.new("ShaderNodeMix")
    mul.data_type, mul.blend_type = "RGBA", "MULTIPLY"
    mul.inputs[0].default_value = 1
    ins = [i for i in mul.inputs if i.type == "RGBA"]
    if not os.path.exists(os.path.join(folder, "s_%s_color.png" % surface)):      # one of Roblox's own materials
        t.links.new(col.outputs[0], b.inputs["Base Color"])
        b.inputs["Roughness"].default_value = .85
        if surface == "Glow":
            t.links.new(col.outputs[0], b.inputs["Emission Color"])
            b.inputs["Emission Strength"].default_value = 1
        return m
    t.links.new(pic("color", False).outputs[0], ins[0])
    t.links.new(col.outputs[0], ins[1])
    t.links.new(next(o for o in mul.outputs if o.type == "RGBA"), b.inputs["Base Color"])
    nm = t.nodes.new("ShaderNodeNormalMap")
    t.links.new(pic("normal", True).outputs[0], nm.inputs["Color"])
    t.links.new(nm.outputs[0], b.inputs["Normal"])
    t.links.new(pic("rough", True).outputs[0], b.inputs["Roughness"])
    b.inputs["Metallic"].default_value = .25 if surface in ("Tin", "Iron") else .55 if surface == "Brass" else 0
    return m


STUDS = {"Rough": 5, "Bark": 9, "PineBark": 9, "Tin": 8, "Rust": 8, "Paint": 7, "Shake": 12, "Stone": 9, "Rock": 11, "Moss": 8, "Mud": 9, "Duff": 9, "Iron": 9, "Cloth": 4,
         "Walnut": 6, "Parquet": 9, "Leather": 3, "Plaster": 10, "Slab": 9, "Brass": 6,
         "Thatch": 6, "PalmBark": 7, "RedMud": 10, "Pasture": 10, "OldBrick": 9, "Snow": 12, "SnowTrod": 9, "Ice": 14}      # how many studs one picture covers


def build(props, names):
    import kit
    kit.fresh()
    made = {}
    for n in names:
        got = props[n]()
        made[n] = finish(n, got, **SHADE.get(n, SHADE.get("", {})))
    return made


def main(file, props, args, out, skin=None, views={}, note=""):
    """args: [look] [names]. skin = name of the leaf picture (<skin>_leaf_color.png)."""
    import kit
    global LOOK
    look = LOOK = bool(args) and args[0] == "look"
    names = args[1:] if look else args
    names = names or list(props)
    made = build(props, names)
    if look:
        return shoot(file, made, out, skin, views)
    rows = []
    for n, obs in made.items():
        for key, o in obs.items():
            a = kit.coords(o)
            lo, hi = a.min(0), a.max(0)
            q = [-(lo[0] + hi[0]) / 2, (lo[2] + hi[2]) / 2, (lo[1] + hi[1]) / 2, hi[0] - lo[0], hi[2] - lo[2], hi[1] - lo[1]]
            rows.append("\t%s = { %s }," % (o.name, ", ".join("%.3f" % v for v in q)))
        print("PROP", n, {k: kit.tris(o) for k, o in obs.items()})
    open(os.path.join(out, file + "Pieces.luau"), "w", newline="\n").write("-- The pieces of %s.glb: middle x y z, size x y z, in the mesh's own axes (see tools/forge.py). %s\nreturn {\n%s\n}\n" % (file, note, "\n".join(rows)))
    glb = os.path.join(out, file + ".glb")
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", export_yup=True, export_apply=True, export_materials="NONE", export_vertex_color="ACTIVE", export_all_vertex_colors=True)
    print("GLB", round(os.path.getsize(glb) / 1e6, 2), "MB")


def shoot(file, made, out, skin, views, size=700):
    import kit
    sc = bpy.context.scene
    try:
        sc.render.engine = os.environ.get("ENGINE") or "BLENDER_EEVEE"      # ENGINE=CYCLES on a computer without a screen
        if sc.render.engine == "CYCLES":
            sc.cycles.samples, sc.cycles.device = 24, "CPU"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    if os.environ.get("CYCLES"):                 # a machine without a screen (our cloud): pip install bpy, no window needed
        sc.render.engine, sc.cycles.samples, sc.cycles.use_denoising = "CYCLES", int(os.environ["CYCLES"]), False
    w = sc.world = bpy.data.worlds.new("W")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value, bg.inputs[1].default_value = (.36, .40, .46, 1), .7
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
    sun.data.energy, sun.rotation_euler = 3.4, (math.radians(50), 0, math.radians(-38))
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    for o in (sun, cam):
        sc.collection.objects.link(o)
    sc.camera = cam
    cam.data.lens, cam.data.clip_end = 50, 1500
    sc.render.resolution_x, sc.render.resolution_y = size, size
    sc.view_settings.view_transform = "Standard"
    pics = []
    if os.environ.get("FLOOR"):
        bpy.ops.mesh.primitive_plane_add(size=400, location=(0, 0, 0))
        fm = bpy.data.materials.new("Floor")
        fm.use_nodes = True
        next(x for x in fm.node_tree.nodes if x.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (.10, .085, .06, 1)
        bpy.context.object.data.materials.append(fm)
    for n, obs in made.items():
        lo, hi = np.full(3, 1e9), np.full(3, -1e9)
        for key, o in obs.items():
            axis = next((int(ch) for ch in key if ch.isdigit()), 0)
            if key not in ("Leaf", "Rime"):
                o.data.materials.clear()
                o.data.materials.append(look_of(key.rstrip("bcdefgh").rstrip("012"), out))
                o.matrix_world = Matrix(TURN[axis].T.tolist()).to_4x4()
            elif skin:
                import propkit
                if not o.data.materials:
                    propkit.OUT = out
                    o.data.materials.append(bpy.data.materials.get(skin.title() + key) or propkit.picture(skin, key.lower(), None))
            a = kit.coords(o) @ (TURN[axis] if key not in ("Leaf", "Rime") else np.eye(3))
            lo, hi = np.minimum(lo, a.min(0)), np.maximum(hi, a.max(0))
        for m, o2 in made.items():
            for o in o2.values():
                o.hide_render = m != n
        big = np.linalg.norm(hi - lo)
        for v in views.get(n, ((-.55, -1, .32), (.8, .75, .45))):
            if len(v) == 3:
                d = Vector(v).normalized()
                cam.location = Vector((lo + hi) / 2) + d * big * 1.18
                cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
            else:                                      # eye and target, in studs
                cam.location = Vector(v[:3])
                cam.rotation_euler = (Vector(v[3:]) - Vector(v[:3])).to_track_quat("-Z", "Y").to_euler()
            sc.render.filepath = os.path.join(out, "tmp_look%d.png" % os.getpid())
            bpy.ops.render.render(write_still=True)
            pics.append(kit.load(sc.render.filepath)[:, :, :3])
        os.remove(sc.render.filepath)
        print("PROP", n, "size", np.round(hi - lo, 2), {k: kit.tris(o) for k, o in obs.items()})
    cols = min(4, len(pics))
    while len(pics) % cols:
        pics.append(np.zeros_like(pics[0]))
    kit.save(os.path.join(out, file + "_look.png"), np.concatenate([np.concatenate(pics[i:i + cols], 1) for i in range(0, len(pics), cols)], 0))
