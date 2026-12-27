# cloth.py : gives a piece of cloth bones, so that Client/Sway can let the wind move it (27 Dec 2026).
#     blender -b -P cloth.py -- <in.glb> <out folder> <Object>=<kind> [...] [look]
# in.glb is what the prop's own script made (art/source/<kit>/things.py -- <folder> <Prop>), so the cloth is the very same mesh, vertex for vertex, and a
# piece with bones lies exactly where the one without lay. Out: <Object>.glb, the mesh with its skeleton. "look" also writes <Object>.png, bent by a wind.
# A kind is a function: vertex -> None (not cloth: stays with Root) or [(chain, share, t)], t = 0 where the cloth is held .. 1 at its free end.
# Bones: Root holds what doesn't move (the string, the knot). C<chain>_<row> is one link of a chain, row 1 where the cloth is held. A wide sheet has
# several chains side by side, and every vertex hangs on the two nearest. Never more than four bones on a vertex (Roblox's limit).
# kinds: flags (prayer flags on a string), wand (one flag on a cane, held along the cane), mast (a long cloth down a mast), rag (wool tied to a rope), sheets:<width,width,..> (washing on a line, the widths as in its script)
import bpy, bmesh, math, os, sys
from mathutils import Vector as V, Matrix

a = sys.argv[sys.argv.index("--") + 1:]
src, out, jobs, look = a[0], a[1], [x for x in a[2:] if "=" in x], "look" in a


def flags(p):                                    # art/source/khangri/things.py, FlagSpan: the string is P(t), 17 flags hang from it
    t = (p.x + 13) / 26
    below = -10.4 * t * (1 - t) - p.z
    return [((min(16, max(0, int(t * 17))), 0), 1.0, 0 if below < .07 else min(1, below / 1.37))]


def edge(x0, wide, z0, z1, cols):               # held along an upright edge at x = x0, from z0 to z1, and free at x0 + wide: the cloth down a mast, the flag on a cane
    def f(p):
        t = (p.x - x0) / wide
        t = 0 if t < .02 else min(1, t)
        c = min(cols - 1, max(0, (p.z - z0) / (z1 - z0) * (cols - 1)))
        i = min(cols - 2, int(c)); g = c - i
        return [((i, 0), 1 - g, t), ((i + 1, 0), g, t)]
    return f


def rag_points():                                # art/source/siding9/things.py, Rag: two strips of 8 x 4 points
    P = []
    for k, long, drop in ((-1, 2.1, .30), (1, 1.6, .85)):
        P.append([[V((long * i / 7, k * .06 + .15 * math.sin(i * 1.15 + k) * i / 7, -drop * (i / 7) ** 1.4 + (j / 3 - .5) * (.2 + .44 * i / 7))) for j in range(4)] for i in range(8)])
    return P
RAG = rag_points()


def rag(p):
    best = None
    for s, strip in enumerate(RAG):
        for i, row in enumerate(strip):
            for q in row:
                d = (q - p).length
                if best is None or d < best[0]: best = (d, s, i)
    if best[0] > .09: return None
    return [((best[1], 0), 1.0, best[2] / 7)]


def sheets(widths):                                   # art/source/pueblo/outside.py, laundry: cloths side by side on a line that sags between two posts at x = -8 and 8
    line = lambda x: 7.8 - 1.0 * (1 - (x / 8) ** 2)
    runs = []                                    # [from x, to x, length] of each cloth, found in the mesh itself
    def prepare(points):
        cloth = sorted((p.x, line(p.x) + .02 - p.z) for p in points if abs(p.x) < 7.7 and line(p.x) - p.z > .06)
        x = cloth[0][0]                          # the widths are the generator's; the gaps between the cloths are random there, so those are looked for
        for w in widths:
            x = min(v for v, b in cloth if v > x - .05)
            runs.append([x, x + w, max(b for v, b in cloth if x - .05 < v < x + w + .05)])
            x += w + .2
        print("CLOTHS", [[round(v, 2) for v in r] for r in runs], flush=True)
    def f(p):
        for k, (x0, x1, l) in enumerate(runs):
            if x0 - .06 <= p.x <= x1 + .06 and line(p.x) - p.z > -.03:
                w = x1 - x0
                cols = max(2, round(w / 1.4))
                c = min(cols - 1, max(0, (p.x - x0) / w * (cols - 1)))
                i = min(cols - 2, int(c)); g = c - i
                t = (line(p.x) + .02 - p.z) / l
                t = 0 if t * l < .05 else min(1, t)
                return [((k, i), 1 - g, t), ((k, i + 1), g, t)]
        return None
    f.prepare = prepare
    return f


KINDS = dict(flags=(flags, 2), wand=(edge(.1, 1.3, 5.4, 6.9, 2), 2), mast=(edge(.3, 1.8, 5, 20, 6), 2), rag=(rag, 4))

for job in jobs:
    name, kind = job.split("=")
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    ob = bpy.data.objects[name]
    for o in list(bpy.data.objects):
        if o != ob: bpy.data.objects.remove(o, do_unlink=True)
    ob.parent = None
    bpy.context.view_layer.objects.active = ob; ob.select_set(True)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    if kind.startswith("sheets:"):
        fn, rows = sheets([float(v) for v in kind[7:].split(",")]), 3
    else:
        fn, rows = KINDS[kind]
    pts = [v.co.copy() for v in ob.data.vertices]
    print("BOX", name, [round(min(p[i] for p in pts), 2) for i in range(3)], [round(max(p[i] for p in pts), 2) for i in range(3)], flush=True)
    if hasattr(fn, "prepare"): fn.prepare(pts)
    said = [fn(p) for p in pts]

    # where each link begins: the middle of the cloth that hangs on it there
    heads = {}
    for p, links in zip(pts, said):
        for chain, w, t in links or ():
            for r in range(rows + 1):
                near = 1 - abs(t * rows - r)
                if near > .45:
                    e = heads.setdefault((chain, r), [V((0, 0, 0)), 0.0])
                    e[0] += p * (w * near); e[1] += w * near
    chains = sorted({c for c, r in heads})
    number = {c: i + 1 for i, c in enumerate(chains)}
    arm = bpy.data.armatures.new(name + "Bones"); rig = bpy.data.objects.new(name + "Bones", arm)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    root = arm.edit_bones.new("Root"); root.head, root.tail = (0, 0, 0), (0, 0, .3)
    hold = arm.edit_bones.new("Hold"); hold.head, hold.tail, hold.parent = (0, 0, .3), (0, 0, .6), root   # what never moves hangs on this one: Roblox wants no weight on the root bone
    for c in chains:
        last = root
        at = [heads[(c, r)][0] / heads[(c, r)][1] if (c, r) in heads else None for r in range(rows + 1)]
        for r in range(rows):
            if at[r] is None: break
            b = arm.edit_bones.new("C%d_%d" % (number[c], r + 1))
            end = at[r + 1] if at[r + 1] is not None else at[r] + (at[r] - at[r - 1])
            b.head, b.tail = at[r], end if (end - at[r]).length > .02 else at[r] + V((0, 0, -.1))
            b.parent = last; last = b
    names = {b.name for b in arm.edit_bones}
    bpy.ops.object.mode_set(mode="OBJECT")

    groups = {n: ob.vertex_groups.new(name=n) for n in names}
    for i, links in enumerate(said):
        w = {}
        for chain, wc, t in links or ():
            if t <= 0: continue
            has = lambda r: "C%d_%d" % (number[chain], r + 1) in names
            r = min(rows - 1, int(t * rows)); f = t * rows - r
            while r > 0 and not has(r): r, f = r - 1, 1
            if not has(r): continue
            if r > 0 and f < .5:                       # half a link either side of a joint is shared by both: no fold line
                w[(chain, r)] = w.get((chain, r), 0) + wc * (.5 + f); w[(chain, r - 1)] = w.get((chain, r - 1), 0) + wc * (.5 - f)
            elif f > .5 and has(r + 1):
                w[(chain, r)] = w.get((chain, r), 0) + wc * (1.5 - f); w[(chain, r + 1)] = w.get((chain, r + 1), 0) + wc * (f - .5)
            else:
                w[(chain, r)] = w.get((chain, r), 0) + wc
        w = {k: v for k, v in w.items() if v > .01}
        total = sum(w.values())
        if not w: groups["Hold"].add([i], 1.0, "REPLACE")
        for (chain, r), v in w.items(): groups["C%d_%d" % (number[chain], r + 1)].add([i], v / total, "REPLACE")
    ob.parent = rig
    m = ob.modifiers.new("Armature", "ARMATURE"); m.object = rig
    print("BONES", name, len(names), "chains", len(chains), "verts", len(pts), "held", sum(1 for q in said if not q or all(t <= 0 for c, w, t in q)))

    # The bones as Studio needs them if the upload brings none (CinemaBuilders/Life, Life.kit): name, the bone it hangs on, and where it is,
    # seen from the middle of the mesh's box, in Roblox's axes (x y z there = -x z y here)
    lo = V([min(p[i] for p in pts) for i in range(3)]); hi = V([max(p[i] for p in pts) for i in range(3)])
    mid, order = (lo + hi) / 2, []
    def walk(b):
        q = b.head_local - mid
        order.append('\t{ "%s", "%s", Vector3.new(%.3f, %.3f, %.3f) },' % (b.name, b.parent.name if b.parent else "", -q.x, q.z, q.y))
        for k in b.children: walk(k)
    for b in arm.bones:
        if not b.parent: walk(b)
    with open(os.path.join(out, name + "Bones.luau"), "w", newline="\n") as f:
        f.write("-- %s: its bones, written by art/source/life/cloth.py\nreturn {\n\tsize = Vector3.new(%.3f, %.3f, %.3f),\n%s\n}\n" % (name, hi.x - lo.x, hi.z - lo.z, hi.y - lo.y, "\n".join(order)))

    if look:
        # a wind from +y: every chain swings round the line it hangs from, each link a little further, none alike
        bpy.context.view_layer.objects.active = rig
        bpy.ops.object.mode_set(mode="POSE")
        for pb in rig.pose.bones:
            if pb.name in ("Root", "Hold"): continue
            c, r = (int(v) for v in pb.name[1:].split("_"))
            pb.rotation_mode = "XYZ"
            k = .5 + .3 * math.sin(c * 1.7)
            pb.rotation_euler = (k * (.7 if r == 1 else .35), 0, .12 * math.sin(c * 2.3 + r))
        bpy.ops.object.mode_set(mode="OBJECT")
        s = bpy.context.scene
        lo = V([min(p[i] for p in pts) for i in range(3)]); hi = V([max(p[i] for p in pts) for i in range(3)])
        mid, size = (lo + hi) / 2, max((hi - lo).length, 1)
        cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); s.collection.objects.link(cam); s.camera = cam
        cam.location = mid + V((.35, -1, .25)).normalized() * size * 1.5; cam.rotation_euler = (mid - cam.location).to_track_quat("-Z", "Y").to_euler()
        sun = bpy.data.objects.new("l", bpy.data.lights.new("l", "SUN")); s.collection.objects.link(sun); sun.rotation_euler = (.8, .2, .4); sun.data.energy = 3
        mat = bpy.data.materials.new("m"); mat.use_nodes = True
        bs = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        col = mat.node_tree.nodes.new("ShaderNodeVertexColor"); mat.node_tree.links.new(col.outputs["Color"], bs.inputs["Base Color"])
        ob.data.materials.clear(); ob.data.materials.append(mat)
        w = bpy.data.worlds.new("w"); s.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.5, .55, .6, 1)
        s.render.resolution_x, s.render.resolution_y = 1100, 620
        s.render.filepath = os.path.join(out, name + ".png"); bpy.ops.render.render(write_still=True)
        bpy.context.view_layer.objects.active = rig
        bpy.ops.object.mode_set(mode="POSE"); bpy.ops.pose.select_all(action="SELECT"); bpy.ops.pose.transforms_clear(); bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, name + ".glb"), export_format="GLB", export_yup=True, export_materials="NONE", export_vertex_color="ACTIVE", export_all_vertex_colors=True, export_skins=True, export_animations=False)
