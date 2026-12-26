"""Does the body go through itself or the floor? selfclip.py OUT [least depth]. Every move, eleven moments a second, every walk and run.
A point of one limb counts when it is inside another part deeper than it was in the resting shape. Hands and forearms against head, trunk and legs, legs against each other, everything against the floor."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import bpy
from mathutils.bvhtree import BVHTree
from pose import body, put_all
from moves import SPEC
a = sys.argv[sys.argv.index("--") + 1:]
LEAST = float(a[1]) if len(a) > 1 else .10
bpy.ops.wm.open_mainfile(filepath=a[0] + "/rigged.blend")
rig, B = bpy.data.objects["Rig"], body()
O = {n: bpy.data.objects[n] for n in ("Head", "Torso", "Shroud", "LeftArm", "RightArm", "LeftLeg", "RightLeg")}
G = {}
for n, o in O.items():                                             # the points that count: not the ones by a joint both parts share
    names = [g.name for g in o.vertex_groups]
    top = [names[max(v.groups, key=lambda q: q.weight).group] for v in o.data.vertices]
    G[n] = np.array(top)
PAIRS = [(s + "Arm", t) for s in ("Left", "Right") for t in ("Head", "Torso", "LeftLeg", "RightLeg")] + [("LeftArm", "RightArm"), ("RightArm", "LeftArm"), ("LeftLeg", "RightLeg"), ("RightLeg", "LeftLeg"), ("Head", "LeftLeg"), ("Head", "RightLeg")]


def shape():
    dg, out = bpy.context.evaluated_depsgraph_get(), {}
    for n, o in O.items():
        me = o.evaluated_get(dg).data
        p = np.empty(len(me.vertices) * 3, np.float32)
        me.vertices.foreach_get("co", p)
        me.calc_loop_triangles()
        out[n] = p.reshape(-1, 3), [t.vertices[:] for t in me.loop_triangles]
    return out


def look():
    s = shape()
    T = {n: BVHTree.FromPolygons(p.tolist(), t) for n, (p, t) in s.items() if n != "Shroud"}
    found = {}
    for x, y in PAIRS:
        p = s[x][0]
        k = ~np.isin(G[x], ["LeftUpperArm", "RightUpperArm", "UpperTorso", "LowerTorso"]) if x.endswith("Arm") else (p[:, 2] < 9) & ~np.isin(G[x], ["LeftUpperLeg", "RightUpperLeg", "LowerTorso"])
        lo, hi = s[y][0].min(0), s[y][0].max(0)
        k &= ((p > lo) & (p < hi)).all(1)
        worst, n = 0, 0
        for q in p[k]:
            at, nor, _, d = T[y].find_nearest(q.tolist())
            if at and d > LEAST and (np.array(at) - q) @ np.array(nor) > 0 and d < 1.2:
                hits, o_, up = 0, q.tolist(), (.031, .017, 1)               # really inside? count the walls on the way out
                for _ in range(12):
                    h = T[y].ray_cast(o_, up)
                    if h[0] is None:
                        break
                    hits, o_ = hits + 1, [h[0][i] + up[i] * 1e-3 for i in range(3)]
                if hits % 2:
                    worst, n = max(worst, d), n + 1
        if n > 2:
            found[x + " in " + y] = (round(worst, 2), n)
    for n, (p, _) in s.items():
        if p[:, 2].min() < -LEAST:
            found[n + " in the floor"] = (round(-float(p[:, 2].min()), 2), int((p[:, 2] < -LEAST).sum()))
    return found


shots = [("walk %d %.2f" % (v, f), dict(speed=v, phase=f)) for v in (4, 9) for f in np.arange(0, 1, .125)] + [("run %.2f" % f, dict(speed=17, phase=f, quad=1)) for f in np.arange(0, 1, .083)]
shots += [("pose " + n, dict(pose=n)) for n in SPEC["Poses"]] + [("stunned", dict(stun=1))]
shots += [("%s %.2f" % (n, t), dict(act=n, t=t)) for n, d in SPEC["Acts"].items() for t in np.arange(0, d["long"], .09)] + [("kill %.2f" % t, dict(kill=t)) for t in np.arange(0, 2, .09)]
bad = 0
for name, do in shots:
    put_all(rig, B.pose(**do))
    f = look()
    if f:
        bad += 1
        print("CLIP", name, f, flush=True)
print("CHECKED", len(shots), "moments,", bad, "with something in something")
