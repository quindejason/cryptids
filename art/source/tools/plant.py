"""Works out an arm for a hand that has to lie flat on something. plant.py CREATURE OUT time:x/y/z[:out[:push]] ...
For each time of the kill: where the wrist goes (studs from the middle of the body, its left side, y counted from the ground), and how far the
fingers turn outwards (20). push = the palm faces forward and the fingers point up, for a shove. PALM=-1 if the palm comes out the wrong way round. Prints shoulder, elbow, wrist for moves.py. The turn of the hand is shared between forearm and wrist, as in a real arm:
a wrist on its own can only bend. The hand's own directions are read from the model: from the wrist to the fingertips, and the flat of the palm."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", sys.argv[sys.argv.index("--") + 1])]
import bpy
import pose
from motion import ang, unit

C, G = pose.C, pose.G


def hand(rig):
    """Rest directions of the left hand in Roblox axes: fingers, palm."""
    B = pose.body()
    wrist = B.p["LeftWrist"]
    pts, tips = [], []
    for o in bpy.data.objects:
        if o.type != "MESH" or not o.vertex_groups:
            continue
        ids = {g.index for g in o.vertex_groups if g.name.startswith("Left") and any(k in g.name for k in ("Hand", "Index", "Middle", "Ring", "Little", "Thumb", "Finger"))}
        no = {g.index for g in o.vertex_groups if "Thumb" in g.name}
        if not ids or "Fur" in o.name:
            continue
        M = np.array(o.matrix_world)
        for v in o.data.vertices:
            g = max(v.groups, key=lambda g: g.weight, default=None)
            if g and g.group in ids:
                p = (C @ M @ np.array([*v.co, 1]))[:3]
                pts.append((p, g.group in no))
    P = np.array([p for p, t in pts if not t])
    far = np.linalg.norm(P - wrist, axis=1)
    f = unit(P[far > np.quantile(far, .9)].mean(0) - wrist)
    Q = P - P.mean(0)
    n = np.linalg.svd(Q[::max(1, len(Q) // 4000)], full_matrices=False)[2][2]
    n = unit(n - f * n.dot(f))
    thumb = np.array([p for p, t in pts if t])
    return f, n, unit(thumb.mean(0) - P.mean(0)) if len(thumb) else None, far.max()


def euler(R):
    """ang(x, y, z) backwards."""
    y = np.arcsin(np.clip(R[0, 2], -1, 1))
    return np.degrees([np.arctan2(-R[1, 2], R[2, 2]), y, np.arctan2(-R[0, 1], R[0, 0])])


def main(a):
    bpy.ops.wm.open_mainfile(filepath=a[1] + "/rigged.blend")
    f, n, th, long = hand(None)
    print("HAND fingers", f.round(2), "flat", n.round(2), "thumb", None if th is None else th.round(2), "long %.2f" % long)
    flip = float(os.environ.get("PALM", "1"))
    n = n * flip
    B = pose.body()
    for q in a[2:]:
        q = q.split(":")
        t, at, out = float(q[0]), [float(v) for v in q[1].split("/")], float(q[2]) if len(q) > 2 else 20
        B.pose(kill=t)
        goal = np.array([-at[0], at[1] - G, at[2]])
        r1, r2, low = B.solve(("LeftShoulder", "LeftElbow", "LeftWrist"), "UpperTorso", goal, np.array([-.7, .35, .8]))
        w = np.radians(out)
        fw, pw = np.array([-np.sin(w), -.06, -np.cos(w)]), np.array([0, -1., 0])
        if len(q) > 3:
            fw, pw = np.array([-np.sin(w), np.cos(w), 0]), np.array([0, 0, -1.])
        fw = unit(fw - pw * fw.dot(pw))
        rest, want = np.stack([f, n, np.cross(f, n)], 1), np.stack([fw, pw, np.cross(fw, pw)], 1)
        R = want @ rest.T                                                       # the hand's turn in the world
        rel = low.T @ R                                                         # and against the forearm
        turn = np.degrees(2 * np.arctan2(*(lambda m: (m[0, 2] - m[2, 0], 1 + np.trace(m)))(rel)))   # its twist along the forearm (y)
        turn = (turn + 180) % 360 - 180
        half = ang(0, turn * .6, 0)
        e = euler(r2 @ half)
        r3 = half.T @ rel
        H = B.at("UpperTorso", B.p["LeftShoulder"])
        print("PLANT %.2f reach %.2f of %.2f twist %.0f  down((%.0f, %.0f, %.0f), (%.0f, %.0f, %.0f), (%.0f, %.0f, %.0f))" % ((t, np.linalg.norm(goal - H), np.linalg.norm(B.p["LeftElbow"] - B.p["LeftShoulder"]) + np.linalg.norm(B.p["LeftWrist"] - B.p["LeftElbow"]), turn)
              + tuple(v * s for r in (euler(r1), e, euler(r3)) for v, s in zip(r, (1, -1, -1)))))


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1:])
