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
LIMB = {"Head": "Head", "Jaw": "Head", "UpperTorso": "Torso", "LowerTorso": "Torso"}
o = bpy.data.objects
MESH = ["Body", "Head"]                                            # the body is one skin: every point and wall belongs to the limb of its strongest bone
limb = lambda bone: LIMB.get(bone) or ("Left" if bone.startswith("Left") else "Right") + ("Arm" if any(w in bone for w in ("Arm", "Hand", "Finger", "Thumb", "Claw", "Index", "Middle", "Ring", "Pinky")) else "Leg")
TOP, TRI, at0 = [], [], 0
for n in MESH:
    names = [g.name for g in o[n].vertex_groups]
    TOP += [names[max(v.groups, key=lambda q: q.weight).group] for v in o[n].data.vertices]
    o[n].data.calc_loop_triangles()
    TRI += [[i + at0 for i in t.vertices] for t in o[n].data.loop_triangles]
    at0 += len(o[n].data.vertices)
TOP, TRI = np.array(TOP), np.array(TRI)
OF = np.array([limb(t) for t in TOP])
NEAR = np.isin(TOP, ["LeftUpperArm", "RightUpperArm", "LeftUpperLeg", "RightUpperLeg", "UpperTorso", "LowerTorso", "Head", "Jaw"])   # beside a joint both share
WALL = {n: TRI[(OF[TRI] == n).all(1)] for n in ("Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg")}
PAIRS = [(s + "Arm", t) for s in ("Left", "Right") for t in ("Head", "Torso", "LeftLeg", "RightLeg")] + [("LeftArm", "RightArm"), ("RightArm", "LeftArm"), ("LeftLeg", "RightLeg"), ("RightLeg", "LeftLeg"), ("LeftLeg", "Torso"), ("RightLeg", "Torso")]


def points(names):
    dg, out = bpy.context.evaluated_depsgraph_get(), []
    for n in names:
        me = o[n].evaluated_get(dg).data
        p = np.empty(len(me.vertices) * 3, np.float32)
        me.vertices.foreach_get("co", p)
        out.append(p.reshape(-1, 3))
    return np.concatenate(out).astype(float)


def round_it(q, T):
    """How often the walls T go round the point q: 1 inside, 0 outside. Works for a limb that is open where it was cut off."""
    a, b, c = (T - q).transpose(1, 0, 2)
    la, lb, lc = (np.linalg.norm(x, axis=1) for x in (a, b, c))
    return np.arctan2((a * np.cross(b, c)).sum(1), la * lb * lc + (a * b).sum(1) * lc + (b * c).sum(1) * la + (a * c).sum(1) * lb).sum() / (2 * np.pi)


def look():
    P, found = points(MESH), {}
    for x, y in PAIRS:
        T = P[WALL[y]]
        k = P[(OF == x) & ~NEAR]
        k = k[((k > T.min((0, 1))) & (k < T.max((0, 1)))).all(1)]
        if len(k):
            tree, deep = BVHTree.FromPolygons(P.tolist(), WALL[y].tolist()), []
            for q in k:
                d = tree.find_nearest(q.tolist())[3]
                if d and d > LEAST and abs(round_it(q, T)) > .6:
                    deep.append(d)
            if len(deep) > 1:
                found[x + " in " + y] = (round(max(deep), 2), len(deep))
    low = P[:, 2]
    if low.min() < -LEAST:
        found["floor"] = (round(-low.min(), 2), int((low < -LEAST).sum()), str(TOP[low.argmin()]))
    hair = [n for n in ("Scalp", "Mane", "LeftArmHair", "RightArmHair", "LeftLegHair", "RightLegHair") if n in o]
    if hair and (h := -points(hair)[:, 2].min()) > .35:
        found["hair under the floor"] = round(float(h), 2)
    return found


shots = [("walk %d %.2f" % (v, f), dict(speed=v, phase=f)) for v in (4, 9) for f in np.arange(0, 1, .125)] + [("run %.2f" % f, dict(speed=17, phase=f, quad=1)) for f in np.arange(0, 1, .083)]
shots += [("pose " + n, dict(pose=n)) for n in SPEC["Poses"]] + [("stunned", dict(stun=1))]
shots += [("%s %.2f" % (n, t), dict(act=n, t=t)) for n, d in SPEC["Acts"].items() for t in np.arange(0, d["long"], .09)] + [("kill %.2f" % t, dict(kill=t)) for t in np.arange(0, 2.2, .04)]
shots = [s for s in shots if s[0].startswith(os.environ.get("ONLY", ""))]
bad = 0
for name, do in shots:
    put_all(rig, B.pose(**do))
    bpy.context.view_layer.update()
    f = look()
    if f:
        bad += 1
        print("CLIP", name, f, flush=True)
print("CHECKED", len(shots), "moments,", bad, "with something in something")
