"""One sack that really opens: the shut one and the open one used to be two models that were swapped in one frame.
  sack.py OUT        : takes the Sack out of OUT/rigged.blend, cuts its mouth open where it is tied up, gives it a rim of sixteen bones and a dark inside,
                       writes OUT/sack.blend (all of him, for posing) and OUT/Sack.glb (Sack and SackInside alone, for the game: CinemaBuilders/NewSack)
Bones: Sack0 (his fist) > Sack1 > Sack2 > Sack3 as before. New on them: RimA0..7 (the edge of the mouth, on Sack0) and RimB0..7 (where the bag gets wide, on Sack1).
Where they go when it opens: rim() here and Motion:rim in the game, the same sums."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
try:
    import kit, bpy, bmesh
    from mathutils import Vector
except ImportError:                                  # moves.py only wants the numbers, without Blender
    pass

N = 8
KNOT = np.array((-.58, -.24, 9.27))                  # where it is tied up: behind that comes the end he holds
PATH = np.array([KNOT, (-.66, .12, 9.26), (-.92, .52, 8.62), (-1.10, .86, 7.80), (-1.16, .97, 7.2), (-1.16, .97, 6.3)])   # its middle, from the mouth to the bottom
AT = (.0, 1.25)                                      # how far down the two rings of bones sit
OPEN = (1.05, .56)                                   # and how wide they are when it is open


def S(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def unit(v):
    return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-9)


def frames():
    """Along the path: a direction down it and one across, turned as little as possible from piece to piece."""
    d = unit(np.diff(PATH, axis=0))
    n = [unit(np.array([1., 0, 0]) - d[0] * d[0][0])]
    for i in range(1, len(d)):
        a, b = d[i - 1], d[i]
        v, c = np.cross(a, b), a @ b
        K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
        n.append((np.eye(3) + K + K @ K / (1 + c)) @ n[-1])
    return d, np.array(n)


def follow(P):
    """For every point: how far down the sack it is, how far from its middle, and on which side of it."""
    d, n = frames()
    long = np.linalg.norm(np.diff(PATH, axis=0), axis=1)
    start = np.concatenate([[0], np.cumsum(long)])
    best, s, a = np.full(len(P), 9e9), np.zeros(len(P)), np.zeros(len(P))
    for i in range(len(d)):
        lo, hi = (-9 if i == 0 else 0), (long[i] if i < len(d) - 1 else 99)
        h = np.clip((P - PATH[i]) @ d[i], lo, hi)
        off = P - PATH[i] - h[:, None] * d[i]
        r = np.linalg.norm(off, axis=1)
        m = r < best
        best[m], s[m] = r[m], start[i] + h[m]
        a[m] = np.arctan2(off[m] @ np.cross(d[i], n[i]), off[m] @ n[i])
    return s, best, a


def rings():
    """bone -> (parent, place, which way it opens)."""
    d, n = frames()
    long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(PATH, axis=0), axis=1))])
    out = {}
    for k, (name, up) in enumerate((("RimA", "Sack0"), ("RimB", "Sack1"))):
        i = int(np.searchsorted(long, AT[k], side="right") - 1)
        c = PATH[i] + d[i] * (AT[k] - long[i])
        for j in range(N):
            w = 2 * np.pi * j / N
            o = n[i] * np.cos(w) + np.cross(d[i], n[i]) * np.sin(w)
            out["%s%d" % (name, j)] = (up, c, o)
    return out


def axes():
    """ring -> which way the sack runs there, from the mouth down."""
    d, n = frames()
    long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(PATH, axis=0), axis=1))])
    return {name: d[int(np.searchsorted(long, AT[k], side="right") - 1)] for k, name in enumerate(("RimA", "RimB"))}


def cut(o):
    """The end he holds comes off the bag, where it is tied, and the bag has a hole there. Then the cloth around it gets finer."""
    b = bmesh.new()
    b.from_mesh(o.data)
    flag = b.verts.layers.int.new("tail")
    c, n = Vector(KNOT), Vector((.10, -1, -.18)).normalized()
    near = lambda v: (v.co - c).length < .55
    g = [f for f in b.faces if all(near(v) for v in f.verts)]
    geom = g + list({e for f in g for e in f.edges}) + list({v for f in g for v in f.verts})
    r = bmesh.ops.bisect_plane(b, geom=geom, plane_co=c, plane_no=n, dist=1e-4)
    edge = [e for e in r["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
    bmesh.ops.split_edges(b, edges=edge)
    print("cut", len(edge), "edges")
    b.verts.ensure_lookup_table()
    # which islands are the end he holds: everything on the far side of the cut
    seen, tail = set(), set()
    for v in b.verts:
        if v in seen:
            continue
        st, isle = [v], {v}
        while st:
            for e in st.pop().link_edges:
                for q in e.verts:
                    if q not in isle:
                        isle.add(q)
                        st.append(q)
        seen |= isle
        co = np.array([q.co[:] for q in isle])
        if co[:, 1].mean() < -.35:
            tail |= isle
        if len(isle) > 30:
            print("island", len(isle), co.min(0).round(2), co.max(0).round(2), "end" if co[:, 1].mean() < -.35 else "bag")
    for v in b.verts:
        v[flag] = int(v in tail)
    for _ in range(2):
        P = np.array([v.co[:] for v in b.verts])
        s, _, _ = follow(P)
        far = {v: q for v, q in zip(b.verts, s)}
        es = [e for e in b.edges if all(not v[flag] and far[v] < 1.0 for v in e.verts) and e.calc_length() > .13]
        bmesh.ops.subdivide_edges(b, edges=es, cuts=1, use_grid_fill=True, smooth=.3)
    bmesh.ops.triangulate(b, faces=[f for f in b.faces if len(f.verts) > 3])
    b.verts.index_update()
    b.to_mesh(o.data)
    b.free()
    return np.array([q.value for q in o.data.attributes["tail"].data], bool)


def weights(P, tail):
    """Down the sack by length, not by height: over the shoulder it goes up and down again."""
    from rig import BAG
    s, r, a = follow(P)
    w, left = {}, np.ones(len(P))
    for b, low, soft in (("Sack0", .32, .22), ("Sack1", 1.18, .42), ("Sack2", 2.40, .50), ("Sack3", None, 0)):
        k = 1 - S(low - soft, low + soft, s) if low else np.ones(len(P))
        w[b] = left * k
        left = left * (1 - k)
    x, y, z = P.T
    r2, a2 = np.hypot(x - BAG[0], y - BAG[1]), np.arctan2(y - BAG[1], x - BAG[0])
    fat = S(6.35, 7.2, z) * (1 - S(7.9, 8.8, z)) * S(.25, .8, r2) * .85
    w = {b: v * (1 - fat) for b, v in w.items()}
    for b, c in {"SackFatLeft": np.cos(a2), "SackFatRight": -np.cos(a2), "SackFatBack": np.sin(a2), "SackFatFront": -np.sin(a2)}.items():
        w[b] = fat * np.clip(c, 0, 1) ** 2
    # the rim: the edge follows RimA, where the bag gets wide it follows RimB, and from there on the bag itself
    down = S(AT[0], AT[1], s)
    k = 1 - S(AT[1], AT[1] + .75, s)
    w = {b: v * (1 - k) for b, v in w.items()}
    t = (a / (2 * np.pi) * N) % N
    for j in range(N):
        f = np.clip(1 - np.abs((t - j + N / 2) % N - N / 2), 0, 1)
        w["RimA%d" % j] = k * (1 - down) * f
        w["RimB%d" % j] = k * down * f
    w = {b: v * ~tail for b, v in w.items()}
    w["SackTail"] = tail * 1.                          # the end he holds is one piece: open, it is the bunch of rim in his hand
    return w


def inside(o, tail):
    """The dark inside: the same cloth from within, a little smaller."""
    i = kit.copy(o, "SackInside")
    s, _, _ = follow(kit.coords(i))
    b = bmesh.new()
    b.from_mesh(i.data)
    b.verts.ensure_lookup_table()
    bmesh.ops.delete(b, geom=[v for v, t in zip(list(b.verts), tail) if t], context="VERTS")
    b.normal_update()
    for v in b.verts:
        v.co -= v.normal * .035
    b.to_mesh(i.data)
    b.free()
    i.data.flip_normals()
    m = bpy.data.materials.get("SackInside") or bpy.data.materials.new("SackInside")
    i.data.materials.clear()
    i.data.materials.append(m)
    return i


def export(out, rig, pieces):
    """Sack.glb for the game: the two pieces and only their own bones. No bone hangs on another one: Client/Sack sets every one of them by itself."""
    keep = {g.name for o in pieces for g in o.vertex_groups} | {"Sack0"}  # nothing hangs on Sack0 any more, but it says where his fist is
    arm = rig.copy()
    arm.data = rig.data.copy()
    arm.name = "SackRig"
    bpy.context.scene.collection.objects.link(arm)
    made = []
    for o in pieces:
        c = o.copy()
        c.data = o.data.copy()
        bpy.context.scene.collection.objects.link(c)
        c.parent = arm
        for m in c.modifiers:
            if m.type == "ARMATURE":
                m.object = arm
        made.append(c)
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    for b in list(arm.data.edit_bones):
        if b.name in keep:
            b.parent = None
        else:
            arm.data.edit_bones.remove(b)
    bpy.ops.object.mode_set(mode="OBJECT")
    names = [o.name for o in pieces]
    for o in pieces:
        o.name = o.data.name = o.name + "_whole"
    for c, n in zip(made, names):                                         # a mesh comes into Roblox under its own name
        c.name = c.data.name = n
        c.select_set(True)
    bpy.ops.export_scene.gltf(filepath=out + "/Sack.glb", export_format="GLB", use_selection=True, export_yup=True, export_skins=True, export_all_influences=False,
                              export_animations=False, export_tangents=False, export_materials="PLACEHOLDER", export_apply=False)
    print("Sack.glb %.2f MB, bones %d: %s" % (os.path.getsize(out + "/Sack.glb") / 1e6, len(arm.data.bones), " ".join(sorted(b.name for b in arm.data.bones))))
    for b in ("Sack0", "Sack3"):
        h = arm.data.bones[b].head_local
        print("mark", b, "in the game:", (round(-h.x, 3), round(h.z - 6.05, 3), round(h.y, 3)))
    for c, n in zip(made, names):
        bpy.data.objects.remove(c)
    for o, n in zip(pieces, names):
        o.name = o.data.name = n
    bpy.data.objects.remove(arm)


def main(out):
    from rig import dress
    bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
    rig, o = bpy.data.objects["Rig"], bpy.data.objects["Sack"]
    for n in ("SackOpen", "SackInside"):
        bpy.data.objects.remove(bpy.data.objects[n])
    tail = cut(o)
    P = kit.coords(o)
    print("end", tail.sum(), "of", len(tail))
    i = inside(o, tail)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    ref = rig.data.edit_bones["Sack0"]
    for n, (up, at, _) in rings().items():
        b = rig.data.edit_bones.new(n)
        b.head, b.tail, b.parent = Vector(at), Vector(at) + (ref.tail - ref.head), rig.data.edit_bones[up]
        b.roll = ref.roll
    bpy.ops.object.mode_set(mode="OBJECT")
    for q, t in ((o, tail), (i, np.zeros(len(i.data.vertices), bool))):
        q.vertex_groups.clear()
        dress(q, weights(kit.coords(q), t))
        if not any(m.type == "ARMATURE" for m in q.modifiers):
            q.modifiers.new("Rig", "ARMATURE").object = rig
        q.parent = rig
        most = max(len(v.groups) for v in q.data.vertices)
        print(q.name, len(q.data.vertices), "points", kit.tris(q), "triangles, most bones", most, "free", sum(1 for v in q.data.vertices if not v.groups))
    bpy.ops.wm.save_as_mainfile(filepath=out + "/sack.blend")
    export(out, rig, [o, i])


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
