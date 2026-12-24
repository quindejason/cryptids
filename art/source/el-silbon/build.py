"""Makes the game-size El Silbón from the sculpted parts.
  low   : fewer triangles, unwrapped, two sheets of texture (Skin, Cloth); saves low.blend
  bake S: position and normal maps of sheet S from the sculpt (S = Skin or Cloth)
  shade S: how open each spot is, its creases, and which part it belongs to
"""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy

SHEETS = {"Skin": ["Head", "Chest", "LeftArm", "LeftFoot"], "Cloth": ["Trousers", "Shirt", "LeftSleeve", "Hat", "Sack"]}
BUDGET = {"Head": 2800, "Chest": 900, "LeftArm": 1900, "LeftFoot": 1000, "Trousers": 3000, "Shirt": 3200, "LeftSleeve": 750, "Hat": 2600, "Sack": 2600}
SCALE = {"Head": 1.9, "LeftArm": 1.35, "LeftFoot": 1.0, "Chest": 0.9, "Hat": 1.15, "Sack": 1.0, "Trousers": 0.95, "Shirt": 1.0, "LeftSleeve": 1.0}
SIZE = {"Skin": 1024, "Cloth": 2048}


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
            kit.reduce(o, BUDGET[n])
            o.data.shade_smooth()
            bpy.ops.object.mode_set(mode="EDIT")
            bpy.ops.mesh.select_all(action="SELECT")
            bpy.ops.uv.smart_project(angle_limit=np.radians(62), island_margin=0.0, area_weight=0.3)
            bpy.ops.object.mode_set(mode="OBJECT")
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
        bpy.ops.uv.average_islands_scale()
        bpy.ops.object.mode_set(mode="OBJECT")
        for o in obs:
            uv = o.data.uv_layers.active.data
            a = np.empty(len(uv) * 2, np.float32)
            uv.foreach_get("uv", a)
            uv.foreach_set("uv", a * SCALE[o.name])
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.uv.select_all(action="SELECT")
        bpy.ops.uv.pack_islands(rotate=True, margin_method="FRACTION", margin=5.0 / SIZE[sheet], shape_method="AABB")
        bpy.ops.object.mode_set(mode="OBJECT")
        for o in obs:
            uv = o.data.uv_layers.active.data
            a = np.empty(len(uv) * 2, np.float32)
            uv.foreach_get("uv", a)
            print(o.name, "uv", a.min().round(3), a.max().round(3))
    bpy.ops.wm.save_as_mainfile(filepath=out + "/low.blend")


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


PARTS = ["Head", "Chest", "LeftArm", "LeftFoot", "Trousers", "Shirt", "LeftSleeve", "Hat", "Sack"]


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
    a = sys.argv[sys.argv.index("--") + 1:]
    {"low": low, "bake": bake, "shade": shade}[a[1]](a[0], *a[2:])
