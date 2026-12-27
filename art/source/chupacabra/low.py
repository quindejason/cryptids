"""One skin becomes parts. Every part keeps the same corners at its edges, so nothing shows where they meet.
  low.py OUT split : hi_Body.npz -> hi_Head, hi_Torso, hi_LeftArm, hi_LeftLeg (each a little larger than its part)
  low.py OUT low   : the game-size left half, unwrapped, cut into the parts of spec.py -> low.blend. Then tools/lowpoly.py bakes and shades it"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, bmesh, spec, body
from sculpt import V


def _seg(P, rows):
    """Distance to a chain of (place, radius)."""
    best = np.full(len(P), 9.0)
    for (a, ra), (b, rb) in zip(rows[:-1], rows[1:]):
        a, b = np.array(a, float), np.array(b, float)
        h = np.clip((P - a) @ (b - a) / ((b - a) @ (b - a)), 0, 1)
        best = np.minimum(best, np.linalg.norm(P - a - np.outer(h, b - a), axis=1) - (ra + (rb - ra) * h))
    return best


ARM = [((1.02, -1.36, 5.30), .30), ((1.10, -1.12, 4.98), .26), (body.ELBOW, .18), ((1.6, -1.1, 3.7), .24), (body.WRIST, .16), ((1.88, -1.80, 2.64), .20), ((1.9, -1.9, 2.4), .15), ((1.7, -1.75, 1.9), .25)]
LEG = [((.62, .42, 3.55), .46), ((.90, -.18, 3.02), .36), (body.KNEE, .22), (body.ANKLE, .16), ((1.18, .20, .36), .22), ((1.4, -.5, .2), .25)]
BODY = [(r[0], (r[1] + r[2]) / 2) for r in body.TRUNK]


def scores(P):
    """How far a place lies outside each part. The head begins at a slanted line behind the ears."""
    Q = P * (np.sign(P[:, :1]) + (P[:, :1] == 0))
    x, y, z = Q.T
    neck = np.maximum(-2.63 - y + .10 * (z - 5.6), np.minimum(np.minimum(x - .60, z - 5.62), -2.2 - y))              # > 0 on the head
    return np.stack([-neck, np.where(neck > 0, 9, _seg(Q, BODY)), np.where(neck > 0, 9, _seg(Q, ARM)), np.where(neck > 0, 9, _seg(Q, LEG))], 1)


NAMES = ["Head", "Torso", "LeftArm", "LeftLeg"]


def owner(P):
    s = scores(P)
    s[:, 0] = np.where(s[:, 0] < 0, -9, 9)
    return s.argmin(1)


def middles(o):
    p = kit.coords(o)
    n = len(o.data.polygons)
    a = np.empty(n * 3, np.float32)
    o.data.polygons.foreach_get("center", a)
    return a.reshape(-1, 3)


def keep_faces(o, mask):
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bm.faces.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[f for f, k in zip(bm.faces, mask) if not k], context="FACES")
    bm.to_mesh(o.data)
    bm.free()


def split(out):
    kit.fresh()
    whole = kit.recall("Body", out + "/hi_Body.npz")
    m = middles(whole)
    s = scores(m)
    head = s[:, 0] < 0
    rest = s[:, 1:].min(1)
    for i, n in enumerate(NAMES):
        ok = s[:, 0] < .16 if i == 0 else (s[:, i] < np.maximum(rest, 0) + .20) | (s[:, i] <= rest + .20)
        if i:
            near = s[:, 0] < .16                                                            # a strip of the head too
            t = {1: BODY, 2: ARM, 3: LEG}[i]
            ok |= near & (i == 1) & (s[:, 0] > -.16)
            ok &= ~(head & (s[:, 0] < -.16))
        if n.startswith("Left"):
            ok &= m[:, 0] > 0
        c = kit.copy(whole, n)
        keep_faces(c, ok)
        kit.keep(c, out + "/hi_%s.npz" % n)
        print("hi", n, kit.tris(c), flush=True)
        bpy.data.objects.remove(c)


def half(o):
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], dist=1e-5, plane_co=(0, 0, 0), plane_no=(-1, 0, 0), clear_outer=True)
    bm.to_mesh(o.data)
    bm.free()
    return o


def thin(o, own, i, to):
    """Fewer triangles in one part only; its edge stays as it is."""
    me = o.data
    sel = own == i
    n = int(sel.sum())
    if n <= to:
        return
    kit.only(o)
    me.polygons.foreach_set("select", sel)
    v = np.zeros(len(me.vertices), bool)
    loops = np.empty(len(me.loops), np.int32); me.loops.foreach_get("vertex_index", loops)
    v[loops.reshape(-1, 3)[sel].ravel()] = True
    me.vertices.foreach_set("select", v)
    e = np.empty(len(me.edges) * 2, np.int32); me.edges.foreach_get("vertices", e)
    fe = np.empty(len(me.loops), np.int32); me.loops.foreach_get("edge_index", fe)
    k = np.zeros(len(me.edges), bool); k[fe.reshape(-1, 3)[sel].ravel()] = True
    me.edges.foreach_set("select", k)
    me.update()
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_mode(type="FACE")
    bpy.ops.mesh.decimate(ratio=to / n)
    bpy.ops.object.mode_set(mode="OBJECT")


def triangles(o):
    kit.only(o)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.quads_convert_to_tris()
    bpy.ops.object.mode_set(mode="OBJECT")


def low(out):
    import lowpoly
    kit.fresh()
    o = kit.recall("Body", out + "/hi_Body.npz")
    kit.only(o)
    lowpoly.crumbs(o, 400)
    half(o)
    triangles(o)
    kit.reduce(o, 90000)
    triangles(o)
    print({n: int((owner(middles(o)) == i).sum()) for i, n in enumerate(NAMES)}, flush=True)
    for i, n in enumerate(NAMES):
        thin(o, owner(middles(o)), i, spec.BUDGET[n])
        triangles(o)
    p = kit.coords(o)                                                                      # the edge in the middle lies exactly in the middle
    bm = bmesh.new(); bm.from_mesh(o.data)
    rim = [v.index for v in bm.verts if any(e.is_boundary for e in v.link_edges) and abs(v.co.x) < .03]
    bm.free()
    p[rim, 0] = 0
    p[:, 0] = np.maximum(p[:, 0], 0)
    kit.set_coords(o, p)
    o.data.shade_smooth()
    own = owner(middles(o))
    # single faces that ended up on an island go to their neighbours
    bm = bmesh.new(); bm.from_mesh(o.data); bm.faces.ensure_lookup_table()
    for _ in range(4):
        for f in bm.faces:
            near = [own[g.index] for e in f.edges for g in e.link_faces if g is not f]
            if near and near.count(own[f.index]) < 2 and near.count(max(set(near), key=near.count)) >= 2:
                own[f.index] = max(set(near), key=near.count)
    bm.free()
    obs = {}
    for i, n in enumerate(NAMES):
        c = kit.copy(o, n)
        keep_faces(c, own == i)
        obs[n] = c
    bpy.data.objects.remove(o)
    for n in ("Eyes", "Mouth"):
        c = kit.recall(n, out + "/hi_%s.npz" % n)
        if n == "Eyes":
            keep_faces(c, middles(c)[:, 0] > 0)
        else:
            half(c)
        triangles(c)
        kit.reduce(c, spec.BUDGET[n])
        if n == "Mouth":
            p = kit.coords(c); p[np.abs(p[:, 0]) < .004, 0] = 0; kit.set_coords(c, p)
        c.data.shade_smooth()
        obs[n] = c
    for sheet, names in spec.SHEETS.items():
        for n in names:
            kit.only(obs[n])
            bpy.ops.object.mode_set(mode="EDIT")
            bpy.ops.mesh.select_all(action="SELECT")
            bpy.ops.uv.smart_project(angle_limit=np.radians(66), island_margin=0.0, area_weight=0.3)
            bpy.ops.object.mode_set(mode="OBJECT")
            print(n, kit.tris(obs[n]), flush=True)
        bpy.ops.object.select_all(action="DESELECT")
        for n in names:
            obs[n].select_set(True)
        bpy.context.view_layer.objects.active = obs[names[0]]
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT"); bpy.ops.uv.average_islands_scale()
        bpy.ops.object.mode_set(mode="OBJECT")
        for n in names:
            uv = obs[n].data.uv_layers.active.data
            a = np.empty(len(uv) * 2, np.float32); uv.foreach_get("uv", a); uv.foreach_set("uv", a * spec.SCALE[n])
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.uv.select_all(action="SELECT")
        bpy.ops.uv.pack_islands(rotate=True, margin_method="FRACTION", margin=5.0 / spec.SIZE[sheet], shape_method="AABB")
        bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.wm.save_as_mainfile(filepath=out + "/low.blend")
    kit.look(out + "/low.png", (1500, 1000), at=(0, -1.2, 3.5), high=7.4, view=(.7, -1, .15))


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    {"split": split, "low": low}[a[1]](a[0])
