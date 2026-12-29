"""Makes the game-size creature from its sculpted parts. Each creature has a spec.py with SHEETS, PARTS, BUDGET, SCALE and SIZE.
  lowpoly.py CREATURE OUT low | bake SHEET | shade SHEET      (CREATURE = its folder beside this one)
  low   : fewer triangles, unwrapped, two sheets of texture (Skin, Cloth); saves low.blend
  bake S: position and normal maps of sheet S from the sculpt (S = one of SHEETS)
  shade S: how open each spot is, its creases, and which part it belongs to
"""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ARGS = sys.argv[sys.argv.index("--") + 1:]
sys.path[:0] = [HERE, os.path.join(HERE, "..", ARGS[0])]
import kit, bpy
from spec import SHEETS, PARTS, BUDGET, SCALE, SIZE
CALM = getattr(__import__("spec"), "CALM", {})             # parts full of hard edges: smart_project makes an island of every facet and wastes nine tenths of the sheet. How far their directions are evened out before they are cut up

FINE = getattr(__import__("spec"), "FINE", {})             # part: [(middle, radius, how much more picture)]: a small spot people look at up close


def spots(n, P):
    d = np.zeros(len(P))
    for c, r, much in FINE.get(n, []):
        d = np.maximum(d, np.clip((1 - np.linalg.norm(P - np.array(c), axis=1) / r) * 5, 0, 1))
    return d


def low(out):
    kit.fresh()
    for sheet, names in SHEETS.items():
        obs = []
        for n in names:
            o = kit.recall(n, out + "/hi_%s.npz" % n)
            bpy.ops.object.select_all(action="DESELECT")
            kit.only(o)
            bpy.ops.object.mode_set(mode="EDIT")                 # drop crumbs that float free of the part
            bpy.ops.mesh.select_all(action="SELECT")
            bpy.ops.mesh.remove_doubles(threshold=0.0005)
            bpy.ops.object.mode_set(mode="OBJECT")
            crumbs(o, 400)
            kit.reduce(o, BUDGET[n], spots(n, kit.coords(o)) if n in FINE else None)
            o.data.shade_smooth()
            if n in CALM:
                of = charts(o, CALM[n])
            bpy.ops.object.mode_set(mode="EDIT")
            bpy.ops.mesh.select_all(action="SELECT")
            if n in CALM:
                bpy.ops.uv.unwrap(method="MINIMUM_STRETCH", iterations=40, margin=0.0)
            else:
                bpy.ops.uv.smart_project(angle_limit=np.radians(62), island_margin=0.0, area_weight=0.3)
            bpy.ops.object.mode_set(mode="OBJECT")
            if n in CALM:
                mend(o, of)
            obs.append(o)
            print(n, kit.tris(o), flush=True)
        # one shared sheet: even detail everywhere, then more for the face and hands
        bpy.ops.object.select_all(action="DESELECT")
        for o in obs:
            o.select_set(True)
        bpy.context.view_layer.objects.active = obs[0]
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.select_all(action="SELECT")
        if not all(n in CALM for n in names):
            bpy.ops.uv.average_islands_scale()
        bpy.ops.object.mode_set(mode="OBJECT")
        for o in obs:
            uv = o.data.uv_layers.active.data
            a = np.empty(len(uv) * 2, np.float32)
            uv.foreach_get("uv", a)
            k = np.ones(len(uv))
            for c, r, much in FINE.get(o.name, []):
                for f in o.data.polygons:
                    if np.linalg.norm(np.array(f.center) - np.array(c)) < r:
                        k[f.loop_indices] = much
            uv.foreach_set("uv", a * SCALE[o.name] * np.repeat(k, 2).astype(np.float32))
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.uv.select_all(action="SELECT")
        bpy.ops.uv.pack_islands(rotate=True, margin_method="FRACTION", margin=5.0 / SIZE[sheet], shape_method="AABB")
        bpy.ops.object.mode_set(mode="OBJECT")
        for o in obs:
            uv = o.data.uv_layers.active.data
            a = np.empty(len(uv) * 2, np.float32)
            uv.foreach_get("uv", a)
            o.data.calc_loop_triangles()
            f = a.reshape(-1, 2)[[t.loops[:] for t in o.data.loop_triangles]]
            d, e = f[:, 1] - f[:, 0], f[:, 2] - f[:, 0]
            print(o.name, "uv", a.min().round(3), a.max().round(3), "fills %.3f of the sheet" % (np.abs(d[:, 0] * e[:, 1] - d[:, 1] * e[:, 0]).sum() / 2), flush=True)
    bpy.ops.wm.save_as_mainfile(filepath=out + "/low.blend")


def charts(o, times):
    """seams for a faceted part: pieces that look much the same way once the facets are evened out, none of them tiny"""
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bm.faces.ensure_lookup_table()
    bm.faces.index_update()
    near = [[(l.edge.link_faces[0] if l.edge.link_faces[0] is not f else l.edge.link_faces[1]).index for l in f.loops if len(l.edge.link_faces) == 2] for f in bm.faces]
    size = np.array([f.calc_area() for f in bm.faces])
    N = np.array([f.normal[:] for f in bm.faces]) * size[:, None]
    e = np.array([(i, j) for i, js in enumerate(near) for j in js])
    for i in range(times):
        M = N.copy()
        np.add.at(M, e[:, 0], N[e[:, 1]] * .7)
        N = M / (1 + .7 * np.bincount(e[:, 0], minlength=len(N)))[:, None]
    N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12
    of = np.full(len(N), -1)
    mid = np.array([f.calc_center_median()[:] for f in bm.faces])
    fine = np.zeros(len(N), bool)                                # a fine spot has pieces of its own, and flatter ones
    for c, r, much in FINE.get(o.name, []):
        fine |= np.linalg.norm(mid - np.array(c), axis=1) < r
    mean = []
    for s in np.argsort(-size):                                  # grow from the largest facet that has no piece yet
        if of[s] >= 0:
            continue
        k, m, edge = len(mean), N[s] * size[s], [s]
        of[s] = k
        while edge:
            i = edge.pop(0)
            for j in near[i]:
                if of[j] < 0 and fine[j] == fine[s] and N[j] @ m > (.80 if fine[s] else .58) * np.linalg.norm(m):
                    of[j] = k
                    m = m + N[j] * size[j]
                    edge.append(j)
        mean.append(m)
    for turn in range(6):                                        # the small ones go to the neighbour they share most with
        many = np.bincount(of, minlength=len(mean))
        small = [i for i in range(len(of)) if many[of[i]] < 14]
        if not small:
            break
        for i in small:
            around = [of[j] for j in near[i] if fine[j] == fine[i] and of[j] != of[i] and many[of[j]] > many[of[i]] and N[i] @ mean[of[j]] > 0]
            if around:
                of[i] = max(set(around), key=around.count)
    for d in bm.edges:
        d.seam = len(d.link_faces) != 2 or bool(of[d.link_faces[0].index] != of[d.link_faces[1].index])
    bm.to_mesh(o.data)
    bm.free()
    print(o.name, "pieces", len(set(of)), flush=True)
    return of



def mend(o, of):
    """the unwrapping gives up on a piece now and then, or folds it: that one is pressed flat from the side it looks at. And all pieces the same scale"""
    m = o.data
    m.calc_loop_triangles()
    P = np.array([v.co[:] for v in m.vertices])
    L, V, F = (np.array([getattr(t, k)[:] if k != "polygon_index" else t.polygon_index for t in m.loop_triangles]) for k in ("loops", "vertices", "polygon_index"))
    data = m.uv_layers.active.data
    uv = np.empty(len(data) * 2, np.float32)
    data.foreach_get("uv", uv)
    uv = uv.reshape(-1, 2).astype(float)
    area = lambda T: ((T[:, 1, 0] - T[:, 0, 0]) * (T[:, 2, 1] - T[:, 0, 1]) - (T[:, 1, 1] - T[:, 0, 1]) * (T[:, 2, 0] - T[:, 0, 0])) / 2
    X = np.cross(P[V[:, 1]] - P[V[:, 0]], P[V[:, 2]] - P[V[:, 0]]) / 2
    A, flat = np.linalg.norm(X, axis=1), 0
    for k in set(of):
        t = of[F] == k
        q = np.unique(L[t])
        if A[t].sum() < 1e-9:                                    # a sliver without any surface
            uv[q] = 0
            continue
        a = area(uv[L[t]])
        sides = np.sqrt(np.abs(a) / (A[t] + 1e-12))
        i = np.argsort(sides)
        c = np.cumsum(A[t][i]) / A[t].sum()
        low_, high = sides[i][min(np.searchsorted(c, .04), len(i) - 1)], sides[i][min(np.searchsorted(c, .96), len(i) - 1)]
        if not np.isfinite(uv[q]).all() or low_ * 4 < high or high < 1e-9 or min(A[t][a < 0].sum(), A[t][a > 0].sum()) > .02 * A[t].sum():
            n = X[t].sum(0)
            n = n if np.linalg.norm(n) > .1 * A[t].sum() else X[t][A[t].argmax()]
            n /= np.linalg.norm(n) + 1e-12
            u = np.cross(n, (0, 0, 1) if abs(n[2]) < .9 else (0, 1, 0))
            u /= np.linalg.norm(u)
            at = np.zeros(len(uv), int)
            at[L[t]] = V[t]
            uv[q] = P[at[q]] @ np.stack([u, np.cross(n, u)], 1)
            flat += 1
        uv[q] = (uv[q] - uv[q].min(0)) * np.sqrt(A[t].sum() / (np.abs(area(uv[L[t]])).sum() + 1e-12))
    data.foreach_set("uv", uv.astype(np.float32).ravel())
    print(o.name, "pressed flat", flat, flush=True)


def crumbs(o, least):
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(o.data)
    seen, gone = set(), []
    for v in bm.verts:
        if v in seen:
            continue
        pile, stack = [v], [v]
        seen.add(v)
        while stack:
            for e in stack.pop().link_edges:
                for w in e.verts:
                    if w not in seen:
                        seen.add(w)
                        pile.append(w)
                        stack.append(w)
        if len(pile) < least:
            gone += pile
    bmesh.ops.delete(bm, geom=gone, context="VERTS")
    bm.to_mesh(o.data)
    bm.free()


def bake(out, sheet):
    bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.use_denoising = False
    n = SIZE[sheet]
    mat = bpy.data.materials.new("bake")
    mat.use_nodes = True
    node = mat.node_tree.nodes.new("ShaderNodeTexImage")
    mat.node_tree.nodes.active = node
    lows = [bpy.data.objects[x] for x in SHEETS[sheet]]
    for o in bpy.data.objects:
        o.hide_render = o not in lows
    for o in lows:
        o.data.materials.clear()
        o.data.materials.append(mat)
    his = {x: kit.recall("hi_" + x, out + "/hi_%s.npz" % x) for x in SHEETS[sheet]}
    for kind, samples, opts in (("POSITION", 1, {}), ("NORMAL", 2, {"normal_space": "TANGENT"}), ("OBJ", 1, {"normal_space": "OBJECT"})):
        t = time.time()
        img = bpy.data.images.new(kind, n, n, float_buffer=True, alpha=True)
        img.colorspace_settings.name = "Non-Color"
        img.generated_color = (0, 0, 0, 0)
        node.image = img
        sc.cycles.samples = samples
        for i, o in enumerate(lows):
            hi = his[o.name]
            for h in his.values():
                h.hide_render = h is not hi
            for q in lows:
                q.hide_render = q is not o
            bpy.ops.object.select_all(action="DESELECT")
            hi.select_set(True)
            o.select_set(True)
            bpy.context.view_layer.objects.active = o
            bpy.ops.object.bake(type="NORMAL" if kind == "OBJ" else kind, use_selected_to_active=True, cage_extrusion=0.035, max_ray_distance=0.09,
                                margin=0 if kind == "POSITION" else 6, use_clear=False, **opts)
        a = np.empty(n * n * 4, np.float32)
        img.pixels.foreach_get(a)
        np.save(out + "/bake_%s_%s.npy" % (sheet, kind), a.reshape(n, n, 4)[::-1].astype(np.float32))
        print(sheet, kind, "%.1fs" % (time.time() - t), flush=True)


def shade(out, sheet):
    """One picture per sheet: red = how open to the light, green = ridge or crease, blue = which part (PARTS index + 1, in sixteenths)."""
    bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.use_denoising = False
    n = SIZE[sheet]
    img = bpy.data.images.new("SHADE", n, n, float_buffer=True, alpha=True)
    img.colorspace_settings.name = "Non-Color"
    img.generated_color = (0, 0, 0, 0)
    mat = bpy.data.materials.new("bake")
    mat.use_nodes = True
    node = mat.node_tree.nodes.new("ShaderNodeTexImage")
    node.image = img
    mat.node_tree.nodes.active = node
    for o in bpy.data.objects:
        o.hide_render = True
    for x in SHEETS[sheet]:
        t = time.time()
        hi = kit.recall("hi_" + x, out + "/hi_%s.npz" % x)
        at = hi.data.color_attributes.new("ao", "FLOAT_COLOR", "POINT")
        hi.data.color_attributes.active_color = at
        m = bpy.data.materials.new("hi_" + x)
        m.use_nodes = True
        hi.data.materials.append(m)
        kit.only(hi)
        sc.cycles.samples = 20
        sc.world = sc.world or bpy.data.worlds.new("w")
        sc.world.light_settings.distance = 1.4
        bpy.ops.object.bake(type="AO", target="VERTEX_COLORS")
        T = m.node_tree
        T.nodes.clear()
        a, g, sep, com, em, o = [T.nodes.new(k) for k in ("ShaderNodeVertexColor", "ShaderNodeNewGeometry", "ShaderNodeSeparateColor", "ShaderNodeCombineColor", "ShaderNodeEmission", "ShaderNodeOutputMaterial")]
        a.layer_name = "ao"
        T.links.new(a.outputs["Color"], sep.inputs[0])
        T.links.new(sep.outputs[0], com.inputs[0])
        T.links.new(g.outputs["Pointiness"], com.inputs[1])
        com.inputs[2].default_value = (PARTS.index(x) + 1) / 16
        T.links.new(com.outputs[0], em.inputs[0])
        T.links.new(em.outputs[0], o.inputs[0])
        lo = bpy.data.objects[x]
        lo.data.materials.clear()
        lo.data.materials.append(mat)
        lo.hide_render = False
        bpy.ops.object.select_all(action="DESELECT")
        hi.select_set(True)
        lo.select_set(True)
        bpy.context.view_layer.objects.active = lo
        sc.cycles.samples = 1
        bpy.ops.object.bake(type="EMIT", use_selected_to_active=True, cage_extrusion=0.035, max_ray_distance=0.09, margin=0, use_clear=False)
        lo.hide_render = True
        bpy.data.objects.remove(hi)
        print(x, "%.1fs" % (time.time() - t), flush=True)
    a = np.empty(n * n * 4, np.float32)
    img.pixels.foreach_get(a)
    np.save(out + "/bake_%s_SHADE.npy" % sheet, a.reshape(n, n, 4)[::-1].astype(np.float32))


if __name__ == "__main__":
    {"low": low, "bake": bake, "shade": shade}[ARGS[2]](ARGS[1], *ARGS[3:])
