"""The sack in motion, picture after picture, before anything runs in Studio.
  play.py OUT NAME scene view fps      scenes: swing walk count kill (SCENES below). Writes OUT/play_NAME/0001.png and OUT/play_NAME.csv: how far and how much every
                                       piece of the sack moves from one picture to the next at 60 a second, so that a jump shows as a number."""
import sys, os, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy
from motion import mat, ry, smooth
import act


def swing(t):
    return dict(act="Swing", t=t - .4) if .4 < t < 2.5 else {}


def swings(t):                                       # running, with three in the sack
    q = dict(speed=9, full=3)
    return dict(q, act="Swing", t=t - .4) if .4 < t < 2.5 else q


def walk(t):
    v = 16 * smooth(.3, .8, t) * (1 - smooth(2.6, 2.9, t))
    return dict(speed=v, yaw=110 * (smooth(1.5, 1.9, t) - smooth(3.6, 4.0, t)))


def count(t):
    told = smooth(0, .7, t - .3) * (1 - smooth(0, .6, t - 5.0))
    return dict(count=(t - .9) % 4.8, told=told, kneel=1) if told > 0 else {}


def kill(t):
    return dict(kill=t - .3) if .3 < t < 3.2 else (dict(full=1) if t >= 3.2 else {})


def walks(t):                                        # sets off, walks, runs, stops: no turn
    return dict(speed=9 * smooth(.3, .7, t) + 9 * smooth(2.0, 2.4, t) - 18 * smooth(3.6, 3.8, t))


SCENES = {"walks": (walks, 5.0), "swing": (swing, 3.4), "swings": (swings, 3.4), "walk": (walk, 5.0), "count": (count, 6.4), "kill": (kill, 4.2)}


def main(a):
    from show import shot
    out, name, scene, view, fps = a[0], a[1], a[2], a[3], int(a[4]) if len(a) > 4 else 15
    draw = "nodraw" not in a
    cam = next(([float(x) for x in q[4:].split("/")] for q in a if q.startswith("cam=")), [0, -.2, 5.4, 13.2])          # x/y/z/height of the picture
    only = next(([round(float(x) * 60) for x in q[5:].split(",")] for q in a if q.startswith("only=")), None)          # only these moments
    tell = next(([round(float(x) * 60) for x in q[5:].split(",")] for q in a if q.startswith("tell=")), [])           # print the state at these moments
    trace = next(([float(x) for x in q[6:].split(",")] for q in a if q.startswith("trace=")), None)                  # every picture between these two moments: the move against the sack
    size = next((tuple(int(x) for x in q[5:].split("x")) for q in a if q.startswith("size=")), (400, 460))
    bpy.ops.wm.open_mainfile(filepath=out + "/sack.blend")
    rig = bpy.data.objects["Rig"]
    import rig as R, sack
    was = R.skeleton
    R.skeleton = act.skeleton = lambda: dict(was(), **{n: (up, tuple(at)) for n, (up, at, _) in sack.rings().items()})
    B = act.B0 = act.body()
    hand, inside = act.bones(os.environ.get("BONES", out + "/../bf/BoneKit.glb"))
    act.fast(None, None, None, None)
    bpy.ops.mesh.primitive_plane_add(size=60)
    fl = bpy.data.materials.new("floor")
    fl.diffuse_color = (.10, .10, .11, 1)
    bpy.context.active_object.data.materials.append(fl)
    f, long = SCENES[scene]
    folder = out + "/play_" + name
    os.makedirs(folder, exist_ok=True)
    for q in os.listdir(folder):
        os.remove(folder + "/" + q)
    at, phase, rows, dt = np.zeros(3), 0., [], 1 / 60
    last, steps, bag = None, [], []
    PARTS = [n for n in B.bones if n.startswith(("Sack", "Rim")) or n == "Open"]
    for i in range(int(long * 60)):
        t = i * dt
        q = f(t)
        yaw, v = q.pop("yaw", 0), q.get("speed", 0)
        s = act.SPEC["stride"]
        phase += v * dt / (s[0] + s[1] * v) if v > .1 else 0
        at = at + ry(yaw) @ np.array([0, 0, -v * dt])
        D = B.pose(dt=dt, world=mat(ry(yaw), at), time=t, phase=phase, **q)
        X, Q = B.heft.x.copy(), [r.copy() for r in B.heft.R]
        every = np.array([(B.world @ D[n] @ np.append(B.p_bone(n), 1))[:3] for n in PARTS])       # every bone of the sack, where it is in the world
        steps.append(every)
        bag.append((B.chest @ np.append(X[3], 1))[:3])
        if i in tell:
            print("AT %.2f lead %.2f exact %.2f open %.2f short %.2f  off its goal" % ((t,) + B.wanted[1:]), np.linalg.norm(X - B.wanted[0], axis=1).round(2), " heights", (X[:, 1] - B.world[1, 3] + B.G).round(2), " wanted", (B.wanted[0][:, 1] - B.world[1, 3] + B.G).round(2), " rings turned", {k: round(v) for k, v in B.ringTurn.items()}, " spin", np.round(B.heft.spin, 2))
        if i in tell:
            inv = np.linalg.inv(B.world)
            print("FROM HIS MIDDLE %.3f hand %s  far end %s  the move's far end %s" % (t, (inv @ np.append(X[0], 1))[:3].round(1), (inv @ np.append(X[4], 1))[:3].round(1), (inv @ np.append(B.wanted[0][4], 1))[:3].round(1)))
        if trace and trace[0] <= t <= trace[1]:
            w = B.wanted[0]
            print("TRACE %.3f lead %.2f exact %.2f  move goes %s  sack goes %s  off %s" % (t, B.wanted[1], B.wanted[2], np.linalg.norm(w - wold, axis=1).round(2), np.linalg.norm(X - last[0], axis=1).round(2), np.linalg.norm(X - w, axis=1).round(2)))
        wold = B.wanted[0].copy()
        if last is not None:
            go = X[0] - last[0][0]
            turn = [math.degrees(math.acos(min(max((np.trace(a.T @ b) - 1) / 2, -1), 1))) for a, b in zip(last[1], Q)]
            rows.append([t] + [np.linalg.norm(b - a) for a, b in zip(last[0], X)] + turn + [B.open])
        last = X, Q
        if draw and (i in only if only else i % (60 // fps) == 0):
            act.put_all(rig, D)
            act.put_bones(D, hand, inside, int(q["count"] / 1.6) % 3 if "count" in q and .3 < q["count"] % 1.6 < 1.6 and q["told"] > .9 else -1, B.open > .45)
            shot(folder + "/%04d.png" % (only.index(i) + 1 if only else i * fps // 60 + 1), view, tuple(cam[:3]), cam[3], size)
    A = np.array(rows)
    np.savetxt(out + "/play_%s.csv" % name, A, fmt="%.3f", delimiter=",", header="t,x0,x1,x2,x3,x4,r0,r1,r2,r3,open")
    print("WORST studs a picture", A[:, 1:6].max(0).round(2), "at", A[A[:, 1:6].argmax(0), 0].round(2), " degrees", A[:, 6:10].max(0).round(0), "at", A[A[:, 6:10].argmax(0), 0].round(2))
    E, bag = np.array(steps), np.array(bag)
    print("THE BAG against his chest moves (side, up, back)", (bag.max(0) - bag.min(0)).round(2), "studs")
    go = np.linalg.norm(np.diff(E, axis=0), axis=2)                                        # studs a picture, every bone
    jolt = np.linalg.norm(np.diff(E, 2, axis=0), axis=2)                                   # how much that changes from one picture to the next
    i, j = np.unravel_index(go.argmax(), go.shape)
    print("EVERY BONE fastest %.2f studs a picture (%s at %.2f s)" % (go.max(), PARTS[j], i / 60))
    i, j = np.unravel_index(jolt.argmax(), jolt.shape)
    print("EVERY BONE hardest jolt %.2f studs (%s at %.2f s)" % (jolt.max(), PARTS[j], i / 60), " rim alone %.2f, tail %.2f" % (max(jolt[:, q].max() for q, n in enumerate(PARTS) if n.startswith("Rim")), jolt[:, PARTS.index("SackTail")].max()))
    acc = np.abs(np.diff(A[:, 1:6], axis=0))
    print("WORST change of speed, studs a picture", acc.max(0).round(2), "at", A[1:][acc.argmax(0), 0].round(2))


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1:])
