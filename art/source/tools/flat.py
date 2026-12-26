"""Where a model lies in itself: two drawn faces that look the same way in the same place flicker in the game. Roblox needs .02 studs between them.
blender -b -P tools/flat.py -- <folder with the .glb files> Kit [Kit2 ...]      prints every piece with the place (model's own x, y, z in Blender) and the size of the patch
calm.py keeps boards apart; this looks at everything else too: tubes, lathes, bark, rocks."""
import sys, os, re
import numpy as np
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import forge                             # TURN: a mesh lies in its own axes, with the grain along the picture

a = sys.argv[sys.argv.index("--") + 1:]
NEAR, STEP, LEAST = .018, .22, .12       # studs apart, studs between two looks, smallest patch in square studs
for kit in a[1:]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(a[0], kit + ".glb"))
    props = {}
    for o in bpy.data.objects:
        if o.type == "MESH":
            m = re.fullmatch(r"([A-Za-z0-9]+)_([A-Za-z0-9]+?)(?:\.\d+)?", o.name)
            name, kind = m.groups() if m else (o.name, "")
            if kind.startswith("Leaf"):
                continue
            props.setdefault(name, []).append(o)
    total = 0
    for name in sorted(props):
        P, F, W = [], [], []
        n = 0
        for o in props[name]:
            me = o.data; me.calc_loop_triangles()
            axis = next((int(ch) for ch in o.name.split("_")[1] if ch.isdigit()), 0) if "_" in o.name else 0
            v = np.array([o.matrix_world @ x.co for x in me.vertices]).reshape(-1, 3) @ forge.TURN[axis]
            t = np.array([q.vertices[:] for q in me.loop_triangles]).reshape(-1, 3)
            P.append(v); F.append(t + n); n += len(v); W += [o.name] * len(t)
        P, F = np.concatenate(P), np.concatenate(F)
        T = P[F]
        N = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); A = np.linalg.norm(N, axis=1) / 2
        keep = A > 1e-5
        F, T, N, A = F[keep], T[keep], N[keep], A[keep]; W = [w for w, k in zip(W, keep) if k]
        N = N / (2 * A[:, None])
        tree = BVHTree.FromPolygons([tuple(p) for p in P], [tuple(int(x) for x in f) for f in F])
        spots = []
        r = np.random.default_rng(1)
        for i in range(len(F)):
            k = max(1, int(A[i] / STEP ** 2 + r.random()))
            if A[i] < .004:
                continue
            u = r.random((min(k, 400), 2)); flip = u.sum(1) > 1; u[flip] = 1 - u[flip]
            for x, y in u:
                p = T[i, 0] + (T[i, 1] - T[i, 0]) * x + (T[i, 2] - T[i, 0]) * y
                for co, no, j, d in tree.find_nearest_range(Vector(p), NEAR):
                    if j == i or N[i] @ N[j] < .9995:
                        continue
                    e = [T[j, (c + 1) % 3] - T[j, c] for c in range(3)]            # well inside the other one, not on the seam between two neighbours
                    if min(np.cross(e[c], p - T[j, c]) @ N[j] / (np.linalg.norm(e[c]) + 1e-9) for c in range(3)) < .012:
                        continue
                    spots.append((p, A[i] / len(u) / 2, N[i], abs((p - T[j, 0]) @ N[j]), W[i], W[j]))
                    break
        while spots:                             # patches: everything within a stud of each other
            p0 = spots[0][0]; n0 = spots[0][2]
            near = [s for s in spots if np.linalg.norm(s[0] - p0) < 2.2 and s[2] @ n0 > .97]
            ids = {id(s) for s in near}; spots = [s for s in spots if id(s) not in ids]
            area = sum(s[1] for s in near)
            if area >= LEAST:
                c = np.mean([s[0] for s in near], 0); total += 1
                print("%s  %.1f sq at (%.2f, %.2f, %.2f) facing (%.2f, %.2f, %.2f), %.3f apart, %s / %s" % (name, area, *c, *n0, np.mean([s[3] for s in near]), near[0][4], near[0][5]), flush=True)
    print("KIT", kit, len(props), "pieces,", total, "places", flush=True)
