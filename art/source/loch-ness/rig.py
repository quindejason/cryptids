"""The Loch Ness Monster's skeleton, its weed, and the pieces the game needs.
  rig.py OUT        : OUT/rigged.blend (for posing) and OUT/LochNess.glb (three pieces that share one skeleton, textures inside)"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, body, spec
from body import at_px, ARC, MID_, RV, RATIO, FRONT, HIND, W, HINGE, step as S
from paint import along, WEED
from sculpt import V
from rigging import add, dress, both_sides, armature, bind, check, export
from render import paint, material

NECK, TAIL = 9, 6
JOINTS = np.concatenate([np.linspace(at_px(142), at_px(612), NECK + 1), [at_px(742), at_px(860)], np.linspace(at_px(978), at_px(1492), TAIL + 1)])       # where one bone ends and the next begins
CHAIN = ["Neck%d" % (NECK - i) for i in range(NECK)] + ["Chest", "Spine", "Rear"] + ["Tail%d" % (i + 1) for i in range(TAIL)]
MIDS = (JOINTS[:-1] + JOINTS[1:]) / 2


def spot(s):
    return np.array([np.interp(s, ARC, MID_[:, i]) for i in range(3)])


def skeleton():
    """name -> (parent, place). The neck grows forward from the chest, the tail back from the hips."""
    J = {"Spine": (None, spot(at_px(800)))}
    J["Chest"] = ("Spine", spot(at_px(742)))
    J["Rear"] = ("Spine", spot(at_px(860)))
    for i in range(NECK):
        J["Neck%d" % (i + 1)] = ("Neck%d" % i if i else "Chest", spot(JOINTS[NECK - i]))
    J["Head"] = ("Neck%d" % NECK, spot(JOINTS[0]))
    J["Jaw"] = ("Head", W(0, *HINGE))
    for i in range(TAIL):
        J["Tail%d" % (i + 1)] = ("Tail%d" % i if i else "Rear", spot(JOINTS[NECK + 3 + i]))
    for n, fin, on, ts in (("LeftFlipper", FRONT, "Chest", (0, .34, .68)), ("LeftFin", HIND, "Rear", (0, .45))):
        for i, t in enumerate(ts):
            J["%s%d" % (n, i + 1)] = ("%s%d" % (n, i) if i else on, fin.point(t))
    return both_sides({n: (p, tuple(float(q) for q in h)) for n, (p, h) in J.items()})


def line_weights(s):
    """Every ring of skin belongs to the two bones whose middles it lies between: so the neck bends like a hose and never like an elbow."""
    w = {}
    k = np.clip(np.interp(s, MIDS, np.arange(len(MIDS))), 0, len(MIDS) - 1)
    for i, n in enumerate(CHAIN):
        q = np.clip(1 - np.abs(k - i), 0, 1)
        add(w, n, q * q * (3 - 2 * q))
    return w


def body_weights(P):
    s, ang, v = along(P)
    w = line_weights(s)
    x, y, z = P.T
    for side, k in (("Left", 1), ("Right", -1)):
        for n, fin, c in (("Flipper", FRONT, [.17, .51, .84]), ("Fin", HIND, [.22, .72])):
            t, a, h, wide, thick = fin.local(x * k, y, z)
            f = S(-.03, .17, t) * S(1.9, 1.15, np.abs(a) / wide) * S(4.5, 2.2, np.abs(h) / thick) * (x * k > .3)
            for b in list(w):
                w[b] = w[b] * (1 - f)
            q = np.interp(t, c, np.arange(len(c)))
            for i in range(len(c)):
                e = np.clip(1 - np.abs(q - i), 0, 1)
                add(w, "%s%s%d" % (side, n, i + 1), f * e * e * (3 - 2 * e))
    return w


def head_weights(P):
    u = body.local(*P.T)[1]
    k = S(-.10, -.75, u)
    return {"Head": 1 - k, "Neck%d" % NECK: k}


def jaw_weights(P):
    u = body.jlocal(*P.T)[1]
    k = S(.10, -.45, u) * .7
    return {"Jaw": 1 - k, "Head": k}


# ---------------------------------------------------------------- weed: bunches that lie over its back and hang down from its sides
def ring(s, ang, side, off):
    m = spot(s)
    t = spot(s + .05) - spot(s - .05)
    t /= np.linalg.norm(t)
    up = V(0, -t[2], t[1])
    rv, rw = np.interp(s, ARC, RV), np.interp(s, ARC, RV * RATIO)
    n = up * np.cos(ang) / rv + V(side, 0, 0) * np.sin(ang) / rw
    n /= np.linalg.norm(n)
    return m + up * np.cos(ang) * rv + V(side, 0, 0) * np.sin(ang) * rw + n * off, n, t


def weed(mat):
    g = np.random.default_rng(4)
    pts, faces, uvs, nrm, arc = [], [], [], [], []

    def card(s, ang, side, long, wide):
        rows, cols, tile, first = 7, 3, g.integers(0, 4), len(pts)
        r = np.interp(s, ARC, RV)
        lean = g.normal(0, .12)
        edge = 1.72 + g.normal(0, .08)                                       # past the widest place it hangs free
        way, last = ang, None
        for i in range(rows):
            d = long * i / (rows - 1)
            for j in range(cols):
                q = s + (j / (cols - 1) - .5) * wide * (1 - .25 * i / rows) + lean * d
                a = ang + d / r
                off = .035 + .03 * np.sin(i * 1.7 + j) * (i > 0) - .05 * (i == 0)
                p, n, t = ring(q, min(a, edge), side, off)
                if a > edge:
                    p = p + V(side * .05, 0, -(a - edge) * r)
                pts.append(p)
                nrm.append(n)
                arc.append(q)
                uvs.append(((tile + .03 + .94 * j / (cols - 1)) / 4, 1 - .985 * i / (rows - 1)))
        for i in range(rows - 1):
            for j in range(cols - 1):
                a = first + i * cols + j
                faces.append((a, a + 1, a + cols + 1, a + cols) if side < 0 else (a, a + cols, a + cols + 1, a + 1))
    for px, ang in WEED:
        for side in (1, -1):
            r = np.interp(at_px(px), ARC, RV)
            if side < 0 and g.random() < .3:
                continue
            for _ in range(4 if r > .9 else 3):
                s0 = at_px(px) + g.normal(0, .22) + (g.normal(0, .5) if side < 0 else 0)
                card(s0, max(.12, ang + g.normal(0, .16) - .15), side, g.uniform(.7, 1.25) * (.75 + .5 * min(r, 1.6)) * (1.4 if r < .9 else 1), g.uniform(.40, .70) * (.7 + .25 * min(r, 1.8)))
    o = kit.mesh_from("Weed", np.array(pts), np.array(faces))
    uv = o.data.uv_layers.new(name="UVMap").data
    for l in o.data.loops:
        uv[l.index].uv = uvs[l.vertex_index]
    o.data.normals_split_custom_set_from_vertices([tuple(n) for n in nrm])
    o.data.materials.append(mat)
    dress(o, line_weights(np.array(arc)))
    return o


def needles(out, teeth, name, bone, like):
    """The teeth again as clean cones: the small ones are lost when the sculpt is made light."""
    u, v, r = np.load(out + "/spot_Needle.npy")
    pts, faces, uv = [], [], []
    for a, b, ra, rb in teeth:
        a, b = np.asarray(a), np.asarray(b)
        d = (b - a) / np.linalg.norm(b - a)
        s = np.cross(d, V(0, 0, 1) if abs(d[2]) < .9 else V(0, 1, 0))
        s /= np.linalg.norm(s)
        t = np.cross(d, s)
        first = len(pts)
        for i in range(5):
            q = i * 2 * np.pi / 5
            pts.append(a + (s * np.cos(q) + t * np.sin(q)) * ra * 1.45)
            uv.append((u - r, v + r * np.sin(q) * .8))
        pts.append(b + d * .012)
        uv.append((u + r, v))
        faces += [(first + i, first + (i + 1) % 5, first + 5) for i in range(5)]
    o = kit.mesh_from(name, np.array(pts), np.array(faces))
    q = o.data.uv_layers.new(name="UVMap").data
    for l in o.data.loops:
        q[l.index].uv = uv[l.vertex_index]
    o.data.materials.append(like.data.materials[0])
    dress(o, {bone: np.ones(len(pts))})
    return o


def main(out):
    bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
    paint(out, spec.SHEETS)
    parts = {"Weed": weed(material(out, "Weed", True))}
    for n, f in (("Body", body_weights), ("Head", head_weights), ("Jaw", jaw_weights)):
        o = bpy.data.objects[n]
        o.data.uv_layers.active.name = "UVMap"
        dress(o, f(kit.coords(o)))
        parts[n] = o
    parts["Face"] = kit.join("Face", [parts.pop("Head"), parts.pop("Jaw"), needles(out, body.UPPER, "Up", "Head", bpy.data.objects["Head"]), needles(out, body.LOWER, "Low", "Jaw", bpy.data.objects["Head"])])
    parts["Hide"] = parts.pop("Body")
    parts["Hide"].name = "Hide"
    rig = armature(skeleton())
    for o in parts.values():
        bind(o, rig)
    check(parts)
    bpy.ops.wm.save_as_mainfile(filepath=out + "/rigged.blend")
    export(out + "/LochNess.glb", list(parts.values()), rig)
    for n, (p, h) in skeleton().items():
        if not n.startswith("Right"):
            print(n, p, np.round(h, 3).tolist())


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
