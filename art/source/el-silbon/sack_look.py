"""Pictures and numbers of the sack, with the game's own scripts (real.py).
  blender -b -P sack_look.py -- OUT NAME SCENE pictures views t,t,...    OUT has sack.blend. Writes OUT/NAME/view_time.png; ../wendigo/pull_sheet.py lays them out
        views, joined by +: front back left right three three2 rear kill (where Client/KillCam looks from), and with hand- before it a close look at his fist
        grip-palm grip-back grip-thumb grip-little grip-tips grip-wrist: only his hand and the cloth, seen along the hand's own axes
        own (his own view, 16:9), own_tall (an upright phone)
  blender -b -P sack_look.py -- OUT NAME SCENE numbers                   60 pictures a second: how much the loose end and the bag move, how the cloth sits in his fist, how long and wide it is
SCRIPTS=folder in the environment: other scripts than those of the repo, to compare with how it was."""
import math, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy
from mathutils import Matrix, Vector
import act, real
from show import shot

RUN = [(0, "name", "stands"), (1.5, "speed", 9.6), (1.5, "name", "sets off"), (2.5, "name", "walks"), (5, "speed", 17), (5, "name", "walks faster"), (6, "name", "runs"), (8.5, "speed", 0), (8.5, "name", "stops"), (9.5, "name", "stands after it"),
       (11.5, "turn", 180, .5), (11.5, "name", "turns round"), (12.5, "speed", 17), (12.5, "name", "runs again"), (13.5, "turn", 90, .3), (13.5, "name", "turns while he runs"), (15, "speed", 0), (15, "name", "stops again"), (17, "name", "end")]
SCENES = {
    "move": (RUN, 17), "swing": ([(0, "name", "stands"), (1, "play", "Swing"), (1, "name", "swings"), (3.2, "name", "after it")], 4.2),
    "swingrun": ([(0, "speed", 17), (0, "name", "runs"), (1, "play", "Swing"), (1, "name", "swings"), (3.2, "name", "after it")], 4.2),
    "count": ([(0, "name", "stands"), (1, "set", "Counting", True), (1, "name", "counts"), (5, "speed", 5.8), (5, "name", "counts, walking"), (8, "speed", 0), (8, "set", "Counting", None), (8, "name", "back up")], 10),
    "kill": ([(0, "name", "stands"), (.5, "set", "Killing", True), (.5, "name", "finisher"), (4.35, "set", "Killing", None), (4.35, "set", "Sack", 1), (4.35, "name", "after it"), (6, "speed", 9.6), (6, "name", "walks on")], 8),
    "stun": ([(0, "name", "stands"), (1, "set", "Stunned", True), (1, "name", "stunned"), (2.5, "set", "Stunned", None), (2.5, "name", "after it")], 4),
}
BIG = float(os.environ.get("BIG", 1))                                                    # so many times larger pictures
CARRY = act.SPEC["carry"]["Right"]
PALM = act.body().p["RightWrist"] + np.array(CARRY["turn"]).T @ (np.array(act.SPEC["bag"]["fist"]) - np.array(CARRY["at"]))      # the place in his hand where the sack hangs, on the hand at rest


def start(out):
    bpy.ops.wm.open_mainfile(filepath=out + "/" + os.environ.get("BLEND", "bag.blend"))
    act.fast(None, None, None, None)
    bpy.ops.mesh.primitive_plane_add(size=60)
    fl = bpy.data.materials.new("floor")
    fl.diffuse_color = (.10, .10, .11, 1)
    bpy.context.active_object.data.materials.append(fl)
    g = real.Game(os.environ.get("SCRIPTS", real.SCRIPTS))
    return bpy.data.objects["Rig"], g, real.Body(g)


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


def put(obs, b):
    """Where the finisher holds them, and what of them is hidden: everything whose middle is past the mouth, as Client/Bodies does it."""
    spec = b.Moves["ElSilbon"]["Victim"]
    mouth, way = spec["mouth"][1], spec["mouth"][2]
    for o, c, s in obs:
        o.hide_render = b.victim is None
        if b.victim is None:
            continue
        M, t = b.victim
        p = (M @ np.append(c, 1))[:3]
        if t > spec["inside"] and (t > spec["within"] or (p - (mouth.X, mouth.Y, mouth.Z)) @ (way.X, way.Y, way.Z) < 0):
            o.hide_render = True
        T = np.eye(4)
        T[:3, 3] = c
        o.matrix_world = Matrix((act.CI @ M @ T @ act.C).tolist()) @ Matrix.Translation((0, 0, act.G)) @ Matrix.Diagonal((s[0], s[2], s[1], 1))


def inside(b, D):
    """The bones in the sack hang on it (Motion:sack)."""
    s = b.m["bag"]
    T = np.eye(4)
    T[:3, 3] = -np.array(b.J["Open"][1])
    return dict(D, Open=real.m4(s["inside"]) @ T)


CAM = {"front": ((0, -.2, 5.4), 12.6, (330, 400)), "side": ((0, -.4, 5.2), 12.2, (400, 380)), "kill": ((0, -2.2, 3.2), 9.4, (460, 360)), "hand": ((0, 0, 0), 2.6, (360, 360)), "grip": ((0, 0, 0), 1.7, (360, 360))}
GRIP = {"palm": (-1, 0, -.15), "back": (1, 0, 0), "thumb": (-.1, 0, -1), "little": (-.1, 0, 1), "tips": (-.15, -1, 0), "wrist": (0, 1, 0)}      # from his right hand as it hangs at rest
WAY = {"kill": (-math.sin(math.radians(58)), -math.cos(math.radians(58)), .32), "kill2": (math.sin(math.radians(58)), -math.cos(math.radians(58)), .32)}


def pictures(out, name, scene, views, times):
    rig, g, b = start(out)
    man = person()
    hand, bones = act.bones(os.environ.get("BONES", out + "/../bf/BoneKit.glb"))
    act.B0 = act.body()
    folder = out + "/" + name
    os.makedirs(folder, exist_ok=True)
    for f in os.listdir(folder):
        if f.split("_")[0] in [v.replace("_", "") for v in views]:
            os.remove(folder + "/" + f)
    chain, long = SCENES[scene]
    want = {round(x * 60): x for x in times}
    own = {v: real.Own(b, 16 / 9 if v == "own" else 9 / 16) for v in views if v.startswith("own")}
    speed = [0.]

    def before(t, dt, goes):
        speed[0] = abs(goes)

    def each(t, D, what):
        n = round(t * 60)
        for v, o in own.items():
            o.D, o.W, o.E = o.step(1 / 60, speed[0])
        if n not in want:
            return
        for v in views:
            if v in own:
                continue
            act.put_all(rig, inside(b, D))
            act.put_bones(inside(b, D), hand, bones, -1, b.m["bag"]["k"] > .8)
            put(man, b)
            base = v.split("-")[-1]
            at, high, size = CAM["hand" if v.startswith("hand") else "grip" if v.startswith("grip") else "kill" if scene == "kill" else "front" if base in ("front", "back") else "side"]
            if v.startswith(("hand", "grip")):
                p = (D["RightHand"] @ np.append(PALM, 1))[:3]
                p = (act.CI @ np.append(p, 1))[:3]
                at = tuple(p)
            away = [q for q in bpy.data.objects if q.type == "MESH" and q.parent == rig and q.name not in ("RightArm", "Sack", "SackInside")] if v.startswith("grip") else []
            for q in away:
                q.hide_render = True
            way = tuple(act.CI[:3, :3] @ D["RightHand"][:3, :3] @ np.array(GRIP[base], float)) if v.startswith("grip") else WAY.get(base, base)
            shot(folder + "/%s_%04d.png" % (v.replace("_", ""), round(want[n] * 1000)), way, at, high, tuple(round(q * BIG) for q in size))
            for q in away:
                q.hide_render = False
        for v, o in own.items():
            own_shot(rig, b, o, folder + "/%s_%04d.png" % (v.replace("_", ""), round(want[n] * 1000)), tuple(round(q * BIG) for q in ((640, 360) if v == "own" else (220, 390))), man, hand, bones)
    try:
        b.play(chain, each, long=min(long, max(times) + .05), before=before)
    except Exception as e:
        print(real.L.where(e))
        raise


SHOWN = {"LeftArm", "RightArm", "LeftSleeve", "RightSleeve", "Hat", "Sack", "SackInside"}


def own_shot(rig, b, o, path, size, man, hand, bones):
    hidden = [q for q in bpy.data.objects if q.type == "MESH" and q.parent == rig and q.name not in SHOWN]
    for q in hidden:
        q.hide_render = True
    s = o.h["sack"]["sim"]
    T = np.eye(4)
    T[:3, 3] = -np.array(b.J["Open"][1])
    D = {**{q.name: np.eye(4) for q in rig.pose.bones}, **o.D, "Open": real.m4(s["inside"]) @ T}
    act.put_all(rig, D)
    act.put_bones(D, hand, bones, -1, s["k"] > .8)
    for q, _, _ in man:
        q.hide_render = True
    sc = bpy.context.scene
    cam = bpy.data.objects.get("Own")
    if not cam:
        cam = bpy.data.objects.new("Own", bpy.data.cameras.new("Own"))
        sc.collection.objects.link(cam)
        cam.data.sensor_fit, cam.data.clip_start, cam.data.angle = "VERTICAL", .1, math.radians(70)
    E = np.linalg.inv(o.W) @ o.E                             # the camera, from his root part. It looks along -z, y is up: as in Blender
    cam.matrix_world = Matrix((act.CI @ E).tolist())
    fl = next(q for q in bpy.data.objects if q.name.startswith("Plane"))
    F = np.eye(4)
    F[:3, 3] = (0, -act.G, 0)
    ground = np.eye(4)
    ground[:3, 3] = (o.W[0, 3], 0, o.W[2, 3])
    was = fl.matrix_world.copy()
    N = np.linalg.inv(o.W) @ ground                          # the ground, seen from there
    fl.matrix_world = Matrix((act.CI @ N @ np.linalg.inv(np.block([[np.array([[-1., 0, 0], [0, 0, 1], [0, 1, 0]]).T, np.zeros((3, 1))], [np.zeros((1, 3)), np.ones((1, 1))]]).T)).tolist())
    keep, sc.camera = sc.camera, cam
    sc.render.resolution_x, sc.render.resolution_y, sc.render.filepath = *size, path
    bpy.ops.render.render(write_still=True)
    fl.matrix_world = was
    for q in hidden:
        q.hide_render = False


def points(ob):
    """The mesh as it is posed now, in the axes of Blender, and its triangles."""
    e = ob.evaluated_get(bpy.context.evaluated_depsgraph_get())
    m = e.to_mesh()
    P = np.empty(len(m.vertices) * 3, np.float32)
    m.vertices.foreach_get("co", P)
    m.calc_loop_triangles()
    T = np.empty(len(m.loop_triangles) * 3, np.int32)
    m.loop_triangles.foreach_get("vertices", T)
    e.to_mesh_clear()
    M = np.array(ob.matrix_world)
    return P.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3], T.reshape(-1, 3)


def winding(q, P, T):
    """How often the triangles go around each point q: over a half is inside the cloth."""
    a, b, c = (P[T[:, i]][None] - q[:, None] for i in range(3))
    la, lb, lc = (np.linalg.norm(x, axis=2) for x in (a, b, c))
    up = np.einsum("ijk,ijk->ij", a, np.cross(b, c))
    down = la * lb * lc + np.einsum("ijk,ijk->ij", a, b) * lc + np.einsum("ijk,ijk->ij", b, c) * la + np.einsum("ijk,ijk->ij", c, a) * lb
    return np.abs(np.arctan2(up, down).sum(1) / (2 * math.pi))


def groups(ob):
    """vertex -> the bone that moves it most"""
    name = {g.index: g.name for g in ob.vertex_groups}
    return np.array([name[max(v.groups, key=lambda g: g.weight).group] if v.groups else "" for v in ob.data.vertices])


def deg(A, B):
    return math.degrees(math.acos(max(-1, min(1, (np.trace(A[:3, :3].T @ B[:3, :3]) - 1) / 2))))


def grip(rig, parts):
    """How the cloth lies in his right hand: studs from the palm to the cloth (below 0: the palm is in it), and how many of the hand's corners are in it and how deep."""
    from mathutils.bvhtree import BVHTree
    arm, cloth, at, palm = parts
    H, _ = points(arm)
    C, T = points(cloth)
    tree = BVHTree.FromPolygons(C.tolist(), T.tolist())
    out = {}
    for what, m in at.items():
        q = H[m]
        d = np.array([tree.find_nearest(Vector(x))[3] or 9 for x in q])
        near = d < 1
        w = np.zeros(len(q))
        if near.any():
            w[near] = winding(q[near], C, T)
        out[what] = np.where(w > .5, -d, d)
    return out


def hand_parts(rig):
    arm = bpy.data.objects["RightArm"]
    g = groups(arm)
    P = np.array([v.co[:] for v in arm.data.vertices])
    N = np.array([v.normal[:] for v in arm.data.vertices])
    hand = g == "RightHand"
    inner = hand & (N[:, 0] > .35)                           # his right hand hangs with the palm towards his leg: +x in Blender
    at = {"palm": inner, "fingers": np.array(["Index" in x or "Middle" in x or "Ring" in x for x in g]), "thumb": np.array(["Thumb" in x for x in g]), "wrist": g == "RightLowerArm"}
    return arm, bpy.data.objects["Sack"], at, None


TIP = np.array((.48, 2.2, -.67, 1))                          # the lower end of what hangs out of his fist, at rest


def numbers(out, scene, every=6):
    rig, g, b = start(out)
    act.B0 = act.body()
    parts = hand_parts(rig)
    chain, long = SCENES[scene]
    rows, n = {}, [0]
    knot = np.append(np.array(b.J["Sack0"][1]), 1)

    def each(t, D, what):
        n[0] += 1
        r = rows.setdefault(what, [])
        ch, hand, tail = D["UpperTorso"], D["RightHand"], D["SackTail"]
        ic, ih = np.linalg.inv(ch), np.linalg.inv(hand)
        x = {"t": t, "chest": ic @ tail, "hand": ih @ tail, "tipc": (ic @ tail @ TIP)[:3], "tiph": (ih @ tail @ TIP)[:3], "bag": (ic @ D["Sack3"] @ np.append(np.array(b.J["Sack3"][1]), 1))[:3], "fist": (ih @ D["Sack0"] @ knot)[:3]}
        if n[0] % every == 0:
            act.put_all(rig, D)
            bpy.context.view_layer.update()
            x["grip"] = grip(rig, parts)
        r.append(x)
    b.play(chain, each, long=long)
    print("%-20s %s" % ("", "loose end: turns in the fist / on his chest (degrees, whole range) | its tip on the chest: range, studs a second, fastest | bag on his back: range, studs a second | cloth from the palm: least, most; corners in it over .03: fingers, thumb, wrist, deepest"))
    for k, r in rows.items():
        def span(key):
            mid = r[len(r) // 2][key]
            return max(deg(q[key], p[key]) for q in r[::3] for p in r[::3])
        def go(key):
            p = np.array([q[key] for q in r])
            v = np.linalg.norm(np.diff(p, axis=0), axis=1) * 60 if len(p) > 1 else np.zeros(1)
            return np.linalg.norm(p.max(0) - p.min(0)), v.mean(), v.max()
        G = [q["grip"] for q in r if "grip" in q]
        tip, bag = go("tipc"), go("bag")
        line = "%-20s %5.1f %5.1f | %.2f %.2f %5.1f | %.2f %.2f" % (k, span("hand"), span("chest"), *tip, *bag[:2])
        if G:
            pal = [np.sort(q["palm"])[:max(3, len(q["palm"]) // 4)].mean() for q in G]
            line += " | palm %.2f %.2f; %s" % (min(pal), max(pal), " ".join("%s %d %.2f" % (w, max((q[w] < -.03).sum() for q in G), -min(q[w].min() for q in G)) for w in ("fingers", "thumb", "wrist")))
        print("NUM", line)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    if a[3] == "pictures":
        pictures(a[0], a[1], a[2], a[4].split("+"), [float(x) for x in a[5].split(",")])
    else:
        numbers(a[0], a[2])
