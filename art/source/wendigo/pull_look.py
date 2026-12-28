"""Pictures and numbers of the moves in pulls.py, here and in ../el-silbon, with somebody of 5 studs where the game has them (reach.hider) and the body going where the game takes it.
  blender -b -P pull_look.py -- CREATURE OUT ACT views t,t,...     CREATURE = wendigo or el-silbon, OUT has its rigged.blend (el-silbon: sack.blend), views = right+three+front.
                                                             writes OUT/ACT/view_time.png; pull_sheet.py lays them out
  blender -b -P pull_look.py -- CREATURE OUT ACT own t,t,...  the same through its own eyes, aimed and moved as in the game (own_view.py); own_tall = on an upright phone
  blender -b -P pull_look.py -- CREATURE OUT ACT numbers      goes through it at 60 pictures a second: is the hand on them, what is lowest, how fast every joint turns"""
import importlib.util, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
A = sys.argv[sys.argv.index("--") + 1:]
WHO, OUT, ACT = A[0], A[1], A[2]
sys.path[:0] = [os.path.join(HERE, "..", WHO), os.path.join(HERE, "..", "tools"), HERE]
import bpy, kit
from mathutils import Matrix, Vector
from reach import hider, gone, STEP, PULL
SILBON = WHO == "el-silbon"
if SILBON:
    import act as look
    from show import shot
else:
    import pose as look
    from render import shot
from motion import mat
SPEC = look.SPEC
SIDE = -1 if SILBON else 1                                      # the hand that takes them


def start():
    bpy.ops.wm.open_mainfile(filepath=OUT + ("/sack.blend" if SILBON else "/rigged.blend"))
    if SILBON:
        import rig as R, sack
        was = R.skeleton
        R.skeleton = look.skeleton = lambda: dict(was(), **{n: (up, tuple(at)) for n, (up, at, _) in sack.rings().items()})
    B = look.body()
    if SILBON:
        look.B0 = B
        start.bones = look.bones(os.environ.get("BONES", OUT + "/../bf/BoneKit.glb"))
    return B


def person():
    m = bpy.data.materials.new("person")
    m.diffuse_color = (.42, .47, .55, 1)
    obs = []
    for c, s in (((0, 1.6, 0), (1.15, 1.15, 1.15)), ((0, 0, 0), (2, 2, 1)), ((-1.5, 0, 0), (.96, 2, .96)), ((1.5, 0, 0), (.96, 2, .96)), ((-.5, -2, 0), (.94, 2, .96)), ((.5, -2, 0), (.94, 2, .96))):
        bpy.ops.mesh.primitive_cube_add(size=1)
        o = bpy.context.active_object
        o.data.materials.append(m)
        obs.append((o, np.array(c, float), s))
    return obs


def put(obs, M):
    for o, c, s in obs:
        T = M @ np.block([[np.diag(s), c[:, None]], [np.zeros((1, 3)), np.ones((1, 1))]])
        o.matrix_world = Matrix((look.CI @ T @ look.C).tolist())
        o.matrix_world = Matrix((look.CI @ M @ mat(p=c) @ look.C).tolist()) @ Matrix.Translation((0, 0, look.G)) @ Matrix.Diagonal((s[0], s[2], s[1], 1))


def play(B, dt=1 / 60, lead=.6, tail=.5):
    """Every picture: (time, places of its bones in the world, where they are). It stands for a moment before and after."""
    d = SPEC["Acts"][ACT]
    drag = ACT.startswith("Pull")
    i = -round(lead / dt)
    while i * dt <= d["long"] + tail:
        t = i * dt
        back = mat(p=np.array([0, 0, STEP * gone(t)[0] if drag else 0.]))
        q = dict(act=ACT, t=t) if 0 <= t <= d["long"] else {}
        if SILBON:
            q.update(dt=dt, world=back, full=0)
        D = B.pose(time=2 + t, **q)
        yield round(t, 4), D, back, hider(t, ACT == "PullLow", look.G) if drag else None
        i += 1


def pictures(B, views, times):
    look.fast(None, None, None, None)
    bpy.ops.mesh.primitive_plane_add(size=60)
    fl = bpy.data.materials.new("floor")
    fl.diffuse_color = (.10, .10, .11, 1)
    bpy.context.active_object.data.materials.append(fl)
    drag = ACT.startswith("Pull")
    man = person() if drag else []
    rig = bpy.data.objects["Rig"]
    folder = OUT + "/" + ACT
    os.makedirs(folder, exist_ok=True)
    for f in os.listdir(folder):
        if f.split("_")[0] in views:
            os.remove(folder + "/" + f)
    want = {round(x * 60): x for x in times}
    for t, D, back, M in play(B):
        n = round(t * 60)
        if n not in want:
            continue
        look.put_all(rig, {k: back @ v for k, v in D.items()})
        if SILBON:
            look.put_bones({k: back @ v for k, v in D.items()}, *start.bones, -1, B.open > .45)
        if man:
            put(man, back @ M)
        for v in views:
            at, high, size = {"right": ((0, -1.6, 4.3), 10.2, (400, 340)), "left": ((0, -1.6, 4.3), 10.2, (400, 340)), "three": ((0, -1.4, 4.3), 10.6, (360, 380)), "three2": ((0, -1.4, 4.3), 10.6, (360, 380)),
                              "front": ((0, -1, 4.3), 10.2, (300, 380)), "back": ((0, -1, 4.3), 10.2, (300, 380)), "top": ((0, -1.6, 4.3), 10.2, (300, 380))}[v]
            if not drag:
                at, high, size = (0, -.2, 5.4), 12.6, (330, 400)
            shot(folder + "/%s_%04d.png" % (v, round(want[n] * 1000)), {"top": (0, -.01, 1)}.get(v, v), at, high, size)


def silbon(B, now, E0, narrow):
    """His hat over the eye and the sack in his fist, turned over his shoulder (Cinema/Hands). Without the sack's own swing."""
    import hands as H
    from motion import ang
    p = E0 + (0, .3, .4)
    for n in ("Hat", "HatFront", "HatBack", "HatLeft", "HatRight"):
        B.D[n] = mat(p=H.VIEW["Hat"]) @ mat(p=p) @ mat(ang(now["Brim"][0])) @ mat(p=-p)
    at, o = E0 + now["Right"][:3], H.VIEW["Sack"]
    g = at + (-.2, .18, -.06)
    T = mat(p=g) @ mat(ang(*o[3:])) @ mat(p=-g) @ mat(p=at - np.array((.83, 2.50, -.80)) + o[:3])
    for n in list(B.D):
        if n.startswith("Sack"):
            B.D[n] = T
    for o in bpy.data.objects:
        if o.name in ("SackOpen", "SackInside"):
            o.hide_render = True


def own(B, times, size, tag):
    """Cinema/Hands in Blender: only what stays in sight of itself, the camera in its eye, and them where they are. An arm that is too short comes out of the shoulder, as there."""
    import hands as H
    from own_view import eye
    VIEW, G = H.VIEW, look.G
    rig = bpy.data.objects["Rig"]
    keep = {"LeftArm", "RightArm", "LeftSleeve", "RightSleeve"} | set(VIEW.get("Extra", {}).values()) | set(VIEW.get("Keep", ()))
    for o in list(bpy.data.objects):
        if o.type == "MESH" and o.name not in keep and o.parent == rig or o.type == "LIGHT":
            o.hide_render = True
    look.fast(None, None, None, None)
    sc = bpy.context.scene
    fl = bpy.data.materials.new("floor")
    fl.diffuse_color = (.20, .20, .21, 1)
    bpy.ops.mesh.primitive_plane_add(size=60)
    ground = bpy.context.active_object
    ground.data.materials.append(fl)
    drag = ACT.startswith("Pull")
    man = person() if drag else []
    cam = bpy.data.objects.new("C", bpy.data.cameras.new("C"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.sensor_fit, cam.data.clip_start, cam.data.angle = "VERTICAL", .1, math.radians(70)
    E0 = np.array(VIEW["Eye"], float)
    cam.location = (look.CI @ np.append(E0, 1))[:3]
    cam.rotation_euler = (math.radians(90), 0, math.radians(180))
    folder = OUT + "/" + ACT
    os.makedirs(folder, exist_ok=True)
    for f in os.listdir(folder):
        if f.startswith(tag + "_"):
            os.remove(folder + "/" + f)
    narrow = min(1, max(.52, size[0] / size[1] / 1.25))
    for t in times:
        now = H.layers("%s:%s" % (ACT, t))
        for s in ("Left", "Right"):
            now[s][0] *= narrow
            now[s][1] -= (1 - narrow) * .4
        H.pose(B, now)
        for s, k in (("Left", -1), ("Right", 1)):                             # the hand is further away than the arm is long
            p = B.p[s + "Shoulder"]
            l = np.linalg.norm(B.p[s + "Elbow"] - p) + np.linalg.norm(B.p[s + "Wrist"] - B.p[s + "Elbow"])
            to = E0 + now[s][:3] - p
            far = np.linalg.norm(to) - l * .985
            if far > 0:
                T = mat(p=to / np.linalg.norm(to) * far)
                for n in list(B.D):
                    if n.startswith((s + "UpperArm", s + "LowerArm", s + "Hand")):
                        B.D[n] = T @ B.D[n]
        if "Hat" in VIEW.get("Extra", {}) and SILBON:
            silbon(B, now, E0, narrow)
        elif "Hat" in VIEW.get("Extra", {}):                                     # Cinema/Hands, Tilt
            up, back, deg, x, y, z = VIEW["Tilt"]
            from motion import ang
            B.D["Head"] = mat(p=E0 + (0, up, back)) @ mat(ang(deg + now["Brim"][0] * .2)) @ mat(p=-np.array([x, y, z])) @ mat(p=-E0)
        look.put_all(rig, B.D)
        E = eye(VIEW, t, now["Cam"], ACT.endswith("Low"), G, drag)
        W = mat(p=E0) @ np.linalg.inv(E)                                         # everything else, seen from an eye that stays where it is
        if man:
            put(man, W @ hider(t, ACT.endswith("Low"), G))
        ground.matrix_world = Matrix((look.CI @ W @ look.C).tolist())
        sc.render.resolution_x, sc.render.resolution_y = size
        sc.render.filepath = folder + "/%s_%04d.png" % (tag, round(t * 1000))
        bpy.ops.render.render(write_still=True)


def inside(name, dg, what="Sack"):
    """How deep the points of one mesh go into another one."""
    from mathutils.bvhtree import BVHTree
    o, w = bpy.data.objects[name], bpy.data.objects[what]
    tree = BVHTree.FromObject(w, dg)
    to = w.matrix_world.inverted() @ o.matrix_world
    deep = 0
    for v in o.evaluated_get(dg).to_mesh().vertices[:][::3]:
        p = to @ v.co
        near, n, _, d = tree.find_nearest(p, .8)
        if near and (p - near).dot(n) < 0 and d > deep:
            hits, q, way = 0, p.copy(), Vector((.31, .52, .80)).normalized()
            for _ in range(12):
                q, _, _, _ = tree.ray_cast(q, way)
                if q is None:
                    break
                hits, q = hits + 1, q + way * 1e-4
            if hits % 2:
                deep = d
    return round(deep, 2)


def numbers(B):
    from pulls import BODY
    s = "Left" if SIDE < 0 else "Right"
    names = [n for n in ("LowerTorso", "UpperTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg") if n in B.D or True]
    rig = bpy.data.objects["Rig"]
    was, worst, low, off, was2, jolt = None, {}, [], [], None, {}
    skin = [o for o in bpy.data.objects if o.type == "MESH" and o.name not in ("Sack", "SackOpen", "SackInside", "SackNeck") and not o.hide_render]
    m, miss, sack = np.array([SIDE, 1, 1.]), {}, []
    for t, D, back, M in play(B):
        now = {n: D[n] for n in names if n in D}
        if was:
            for n in now:
                a = math.degrees(math.acos(min(1, max(-1, (np.trace(was[n][:3, :3].T @ now[n][:3, :3]) - 1) / 2))))
                if a > worst.get(n, (0, 0))[0]:
                    worst[n] = a, t
                if n in was2:
                    j = abs(a - was2[n])
                    if j > jolt.get(n, (0, 0))[0]:
                        jolt[n] = j, t
                was2[n] = a
        else:
            was2 = {}
        was = {n: v.copy() for n, v in now.items()}
        if M is not None and round(t * 60) % 3 == 0 and .3 < t < 1.1:
            wrist = (D[s + "Hand"] @ np.append(BODY.p["Wrist"] * m, 1))[:3]
            palm = (D[s + "Hand"] @ np.append((BODY.p["Wrist"] + BODY.palm) * m, 1))[:3]
            tip = (D[s + "Hand"] @ np.append((BODY.p["Wrist"] + BODY.palm / .85) * m, 1))[:3]
            on = (np.linalg.inv(M) @ np.append(palm, 1))[:3]
            off.append("%.2f %s" % (t, on.round(2)))
        for (name, side), (a, b, path, point, _) in BODY.paths.items():                        # is every hand where its path says, between the keys too
            if name == ACT and a + .02 < t < b - .02:
                k = np.array([-1 if side == "Left" else 1, 1, 1.])
                H = D[side + "Hand"]
                palm = (H @ np.append((BODY.p["Wrist"] + BODY.palm) * k, 1))[:3]
                turned = math.degrees(math.acos(np.clip((H[:3, :3] @ (BODY.palm * k / np.linalg.norm(BODY.palm))) @ point(t), -1, 1)))
                miss.setdefault(side, []).append((round(float(np.linalg.norm(palm - path(t))), 2), round(turned), round(t, 2)))
        if round(t * 60) % 3 == 0:
            look.put_all(rig, D)
            dg = bpy.context.evaluated_depsgraph_get()
            best = []
            for o in skin:
                e = o.evaluated_get(dg).to_mesh()
                a = np.empty(len(e.vertices) * 3)
                e.vertices.foreach_get("co", a)
                z = (np.array(o.matrix_world) @ np.c_[a.reshape(-1, 3), np.ones(len(a) // 3)].T)[2]
                best.append((round(float(z.min()), 2), o.name))
            low.append((t, sorted(best)[:3]))
            if SILBON and -.1 < t < SPEC["Acts"][ACT]["long"] + .1:
                sack.append((t, inside("Head", dg), inside("Hat", dg), inside("Trousers", dg)))
    if sack:
        print("SACK: how deep the head, the hat and the trousers are in it (studs)", *["%.2f %s" % (q[0], q[1:]) for q in sack], sep="\n  ")
    print("PALM as they see it (their right.. = its right, up, towards it):\n  " + "\n  ".join(off))
    for side, q in miss.items():
        print("OFF ITS PATH", side, "worst (studs, degrees, when)", sorted(q)[-5:], "most turned", max(q, key=lambda v: v[1]))
    print("LOWEST", *["%.2f %s" % q for q in low if q[1][0][0] < -.05 or any(v < .3 and "Leg" not in n for v, n in q[1])], sep="\n  ")
    print("FASTEST degrees a picture", {n: "%.0f at %.2f" % v for n, v in worst.items()})
    print("HARDEST change", {n: "%.0f at %.2f" % v for n, v in jolt.items()})


if __name__ == "__main__":
    B = start()
    if A[3] == "numbers":
        B.D = {}
        numbers(B)
    elif A[3] in ("own", "own_tall"):
        own(B, [float(x) for x in A[4].split(",")], (560, 315) if A[3] == "own" else (200, 360), A[3].replace("_", ""))
    else:
        pictures(B, A[3].split("+"), [float(x) for x in A[4].split(",")])
