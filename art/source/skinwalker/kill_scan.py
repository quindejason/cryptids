"""kill_look.py -- OUT scan [least depth] [step]: every so many seconds of the finisher, how deep a point of him is inside a part of the one he holds, and how deep either is in the ground. Hair apart."""
import sys
import numpy as np
import bpy
from mathutils import Matrix


def main(out, a):
    L = sys.modules["__main__"]
    least, step = float(a[0]) if a else .08, float(a[1]) if len(a) > 1 else .03
    rig, B, obs = L.scene()
    o = bpy.data.objects
    hair = [n for n in ("Scalp", "Mane", "LeftArmHair", "RightArmHair") if n in o]
    skin = [q.name for q in o if q.type == "MESH" and q.vertex_groups and "Hair" not in q.name and q.name not in hair]
    top = {n: np.array([[g.name for g in o[n].vertex_groups][max(v.groups, key=lambda q: q.weight).group] if v.groups else "?" for v in o[n].data.vertices]) for n in skin + hair}
    Ri = np.linalg.inv(np.array([[-1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, L.G], [0, 0, 0, 1.]]))
    worst, far = {}, [0, 0, 0]
    for t in np.arange(0, L.kill.LONG if a[2:] else 2.36, step):
        L.put_all(rig, B.pose(kill=t))
        M = L.place(obs, t)
        dg, P = bpy.context.evaluated_depsgraph_get(), {}
        for n in skin + hair:
            me = o[n].evaluated_get(dg).data
            p = np.empty(len(me.vertices) * 3, np.float32)
            me.vertices.foreach_get("co", p)
            W = np.array(o[n].matrix_world)
            P[n] = p.reshape(-1, 3).astype(float) @ W[:3, :3].T + W[:3, 3]
        says = []

        def note(what, d, who=""):
            says.append("%s %.2f %s" % (what, d, who))
            if d > worst.get(what, (0,))[0]:
                worst[what] = (round(float(d), 2), round(float(t), 2), str(who))
        for kind, names in (("", skin), ("HAIR ", hair)):
            V, T = np.concatenate([P[n] for n in names] or [np.zeros((1, 3)) + 99]), np.concatenate([top[n] for n in names] or [["?"]])
            for part, T4 in M.items():
                key = part if part in L.PARTS else part.replace("Left", "").replace("Right", "")
                q, s = L.PARTS[key], -1 if part.startswith("Left") else 1
                c, half = np.array([q[3] * s, q[4], q[5]]) * L.S * L.K, np.array(q[:3]) / 2 * L.S * L.K
                loc = (V @ (T4_inv := np.linalg.inv(T4) @ Ri)[:3, :3].T + T4_inv[:3, 3]) - c
                deep = (half - abs(loc)).min(1)
                if deep.max() > (least if not kind else .3):
                    i = deep.argmax()
                    note(kind + "his " + ("hand" if "Hand" in T[i] else T[i]) + " in their " + part, deep[i], "%d points" % (deep > least).sum())
            if not kind and V[:, 2].min() < -least:
                note("his %s under the ground" % T[V[:, 2].argmin()], -V[:, 2].min())
        low, who = min((min((ob.matrix_world @ v.co).z for ob in obs[n] for v in ob.data.vertices), n) for n in obs)
        if low < -least:
            note("their %s under the ground" % who, -low)
        away = max((ob.matrix_world @ v.co).y * -1 for n in obs for ob in obs[n] for v in ob.data.vertices)
        side = max(abs((ob.matrix_world @ v.co).x) for n in obs for ob in obs[n] for v in ob.data.vertices)
        far = [max(far[0], away), max(far[1], side), max(far[2], max(abs(P[n][:, 0]).max() for n in skin))]
        if says:
            print("T %.2f " % t + "; ".join(says), flush=True)
    print("WORST")
    for k, v in sorted(worst.items(), key=lambda q: -q[1][0]):
        print("  ", k, v)
    print("ROOM in front of his middle %.1f, to the side they %.1f, he %.1f" % tuple(far))
