"""What the player who is the monster sees: its own arms, and whatever hangs into its view.
  hands.py CREATURE OUT look shots...   pictures, e.g. rest walk:.25 run:.5 Swing:.45 Stunned Kill:1.2  (OUT/first_person.png)
  hands.py CREATURE OUT lua             writes the same numbers for Cinema/Hands (OUT/<Id>.hands.luau, kept as scripts/.../Cinema/Views/<Id>.luau)
The numbers are VIEW in the creature's view.py.

Places are in studs from the eye: x = right, y = up, z = behind (so -z is ahead), at the size it is modelled.
A hand = { wrist x y z,  way the fingers point x y z,  way the back of the hand looks x y z,  grip 0-1,  spread 0-1 }.
When it grips hard (above .7) the thumb folds over the fingers.
Cam = { up, left, tilt (degrees), right, up, back (studs) }: what the move does to the view itself.
Extra = { Hat = "a piece" }: a hat, or antlers, moved by Hat = { x, y, z } so that they frame the picture, and tipped by Brim.
Keep = pieces that stay on the arms as they are: fur, or something in a hand."""
import sys, os, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ARGS = sys.argv[sys.argv.index("--") + 1:]
sys.path[:0] = [HERE, os.path.join(HERE, "..", ARGS[0])]
from motion import unit, smooth, mix, flow, read, still, thump, ang, mat, slerp
from view import VIEW
import spec


def layers(q):
    """Which numbers hold at one moment of one move."""
    name, _, v = q.partition(":")
    v = float(v or 0)
    now = {k: np.array(VIEW["Rest"][k], float) for k in VIEW["Rest"]}

    def lay(s, w):
        for n in now:
            q = read(s, n, VIEW["Rest"][n])
            if q:
                now[n] = mix(now[n], np.array(q, float), w)
    if name == "gallop":
        ph, g = v * 2 * math.pi, VIEW["Gallop"]
        lay(still({k: q for k, q in g.items() if k in now}), 1)
        for n, o in zip(("Left", "Right"), g["order"]):
            p = (v + o) % 1
            u = 1 - 2 * p / .36 if p < .36 else -1 + 2 * smooth(0, .85, (p - .36) / .64)
            up = 0 if p < .36 else math.sin(math.pi * (p - .36) / .64)
            now[n][1] += g["lift"] * (up - .35 * (1 - u))
            now[n][2] -= g["reach"] * u
            now[n][4] += .9 * up - .5
        now["Cam"][0] += g["pitch"] * math.sin(ph + .6)
        now["Cam"][4] += g["bob"] * math.sin(ph + 1.6)
        now["Cam"][2] += g["roll"] * math.sin(ph + .2)
    elif name in ("walk", "run"):
        ph, run = v * 2 * math.pi, name == "run"
        if name == "run":
            lay(still(VIEW["Run"]), 1)
        w = VIEW["Walk"]
        for n, k in (("Left", 1), ("Right", -1)):
            free = .2 if VIEW.get("Holds") == n else 1
            now[n][2] += w["swing"] * math.cos(ph - .35) * k * free
            now[n][1] += (w["lift"] * abs(math.cos(ph)) - w["lift"] * .5 - .10 * thump(2 * v - .25, run)) * free
        now["Cam"][4] -= 2 * w["bob"] * thump(2 * v, run)
        now["Cam"][0] -= w.get("dip", 1) * thump(2 * v - .15, run)
        now["Cam"][3] += .10 * math.sin(ph)
        now["Cam"][2] += w["roll"] * math.sin(ph)
    elif name in ("Fly", "Fall"):
        lay(still(VIEW[name]), 1)
    elif name == "Stunned":
        lay(still(VIEW["Stunned"]), 1)
    elif name == "Kill":
        lay(flow(VIEW["Kill"], v), 1)
    elif name != "rest":
        d = VIEW["Acts"][name]
        lay(flow(d["keys"], v), smooth(0, d.get("blendIn", .08), v) * (1 - smooth(d["long"] - d.get("blendOut", .2), d["long"], v)))
    return now


def frame(d, n):
    d = unit(np.array(d, float))
    n = np.array(n, float)
    n = unit(n - d * n.dot(d))
    return np.stack([d, n, np.cross(d, n)], 1)


def pose(B, now):
    """The body's joints, with its eye in the place where it rests: D for every part and bone."""
    B.D = {}
    B.set("Root", np.eye(3))
    B.set("Waist", np.eye(3))
    B.set("Neck", np.eye(3))
    for s in ("Left", "Right"):
        for j in ("Hip", "Knee", "Ankle"):
            B.set(s + j, np.eye(3))
    eye = np.array(VIEW["Eye"])
    for s, k in (("Left", -1), ("Right", 1)):
        h = now[s]
        pole = np.array(VIEW["Pole"]) * (k, 1, 1)
        r1, r2, low = B.solve((s + "Shoulder", s + "Elbow", s + "Wrist"), "UpperTorso", eye + h[:3], pole)
        B.set(s + "Shoulder", r1)
        B.set(s + "Elbow", r2)
        tip, root = np.array(B.bones[s + "HandMiddle3"][1]), np.array(B.bones[s + "HandMiddle1"][1])
        rest = frame(tip - root, (k, 0, 0))
        want = frame(h[3:6], h[6:9])
        B.set(s + "Wrist", low.T @ (want @ rest.T))
    turns = {}
    for s in ("Left", "Right"):
        side = 1 if s == "Left" else -1
        grip, fan = now[s][9], now[s][10]
        for n, c, w in (("Thumb", ((6, 45), (4, 35), (0, 30)), 0), ("Index", ((8 - 14 * fan, 62), (12, 58), (8, 40)), 13 * fan), ("Middle", ((10 - 16 * fan, 66), (14, 60), (8, 42)), 0), ("Ring", ((12 - 14 * fan, 70), (16, 62), (8, 42)), -13 * fan)):
            for i in range(3):
                turns["%sHand%s%d" % (s, n, i + 1)] = ang(w if i == 0 else 0, 0, mix(*c[i], grip) * side * (-.7 if n == "Thumb" else 1))
            if n == "Thumb":
                fold = smooth(.7, 1, grip)
                for i, (x, y) in enumerate(((-34, 62), (-26, 26), (-12, 34))):
                    turns["%sHandThumb%d" % (s, i + 1)] = turns["%sHandThumb%d" % (s, i + 1)] @ slerp(np.eye(3), ang(x, -y * side, 0), fold)
    for n in B.bones:
        B.bone(n, turns.get(n), None)


def lua():
    from moves import WHO
    def v(x):
        if isinstance(x, dict):
            return "{ " + ", ".join("%s = %s" % (k, v(q)) for k, q in x.items()) + " }"
        if isinstance(x, bool):
            return "true" if x else "false"
        if isinstance(x, str):
            return '"%s"' % x
        if isinstance(x, (tuple, list)):
            return "{ " + ", ".join(v(q) for q in x) + " }"
        return ("%.3f" % x).rstrip("0").rstrip(".")

    def key(k):
        d = [v(k[0]), v(k[1]) if k[1] else "{}"]
        return "{ " + ", ".join(d) + (", snap = true" if len(k) > 2 else "") + " }"
    out = []
    for k, x in VIEW.items():
        if k in ("Shots", "Ground"):
            continue
        if k == "Kill":
            out.append("\tKill = {\n" + "".join("\t\t%s,\n" % key(q) for q in x) + "\t},")
        elif k == "Acts":
            out.append("\tActs = {")
            for n, a in x.items():
                out.append("\t\t%s = { long = %s, blendIn = %s, blendOut = %s, keys = {\n" % (n, v(a["long"]), v(a.get("blendIn", .08)), v(a.get("blendOut", .2))) + "".join("\t\t\t%s,\n" % key(q) for q in a["keys"]) + "\t\t} },")
            out.append("\t},")
        elif isinstance(x, dict) and k in ("Rest", "Run", "Stunned", "Fly", "Fall"):
            out.append("\t%s = {\n" % k + "".join("\t\t%s = %s,\n" % (n, v(q)) for n, q in x.items()) + "\t},")
        else:
            out.append("\t%s = %s," % (k, v(x)))
    return "-- What " + WHO + "'s hands do in its own view. Written by art/source/tools/hands.py, which also explains the numbers.\nreturn {\n" + "\n".join(out) + "\n}\n"


def look(out, shots, wide=(960, 540)):
    import bpy, kit
    from mathutils import Matrix, Vector, Euler
    from pose import body, put_all, C, CI
    bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
    rig = bpy.data.objects["Rig"]
    B = body()
    keep = {"LeftArm", "RightArm"} | set(VIEW.get("Extra", {}).values()) | set(VIEW.get("Keep", ()))
    for o in list(bpy.data.objects):
        if o.type == "MESH" and o.name not in keep and o.parent == rig:
            o.hide_render = True
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    w = sc.world = bpy.data.worlds.new("w")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value, bg.inputs[1].default_value = (.045, .065, .10, 1), 1
    sc.view_settings.view_transform = "Standard"
    for kind, at, power, color in (("AREA", (-5, 3, 19), 2600, (.62, .75, 1)), ("POINT", (5, -7, 10.5), 1100, (1, .66, .36))):
        l = bpy.data.lights.new("l", kind)
        l.energy, l.color = power, color
        if kind == "AREA":
            l.size = 5
        o = bpy.data.objects.new("l", l)
        o.location = at
        o.rotation_euler = (Vector((0, -3, 7)) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
        sc.collection.objects.link(o)

    def thing(kind, size, at, color):
        getattr(bpy.ops.mesh, "primitive_%s_add" % kind)(location=at)
        o = bpy.context.object
        o.scale = size
        m = bpy.data.materials.new("m")
        m.use_nodes = True
        b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        b.inputs["Base Color"].default_value = (*color, 1)
        b.inputs["Roughness"].default_value = .9
        o.data.materials.append(m)
        return o
    ground = VIEW["Eye"][1] + spec.TALL - VIEW["Height"]
    thing("plane", (90, 90, 1), (0, 0, ground), VIEW.get("Ground", (.05, .035, .025)))
    man = [thing("cube", s, (x, 0, ground + z), (.12, .17, .28)) for s, x, z in (((.6, .6, .6), 0, 4.6), ((1, .5, 1), 0, 3), ((.45, .5, 1), -1.5, 3), ((.45, .5, 1), 1.5, 3), ((.48, .5, 1), -.5, 1), ((.48, .5, 1), .5, 1))]
    cam = bpy.data.objects.new("C", bpy.data.cameras.new("C"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.sensor_fit, cam.data.clip_start = "VERTICAL", .1
    cam.data.angle = math.radians(70)
    pics = []
    for q in shots:
        size = wide
        if q.startswith("tall-"):
            q, size = q[5:], (300, 540)
        now = layers(q)
        narrow = min(1, max(.52, size[0] / size[1] / 1.25))              # on an upright phone the hands come closer together
        for s in ("Left", "Right"):
            now[s][0] *= narrow
            now[s][1] -= (1 - narrow) * .4
        pose(B, now)
        if "Hat" in VIEW.get("Extra", {}):
            p = np.array(VIEW["Eye"]) + (0, .3, .4)
            B.D["Head"] = mat(None, VIEW["Hat"]) @ mat(p=p) @ mat(ang(now["Brim"][0])) @ mat(p=-p)
        put_all(rig, B.D)
        e = np.array(VIEW["Eye"])
        b = (CI @ np.append(e, 1))[:3]
        cam.location = b
        cam.rotation_euler = Euler((math.radians(90), 0, math.radians(180)))
        # the man stands 5 studs away, or in the grip; the view's own tilt moves him instead of the hands
        c = now["Cam"]
        far = 2.9 if q.startswith("Kill") else 6.5
        for o, (s, x, z) in zip(man, (((.6, .6, .6), 0, 4.6), ((1, .5, 1), 0, 3), ((.45, .5, 1), -1.5, 3), ((.45, .5, 1), 1.5, 3), ((.48, .5, 1), -.5, 1), ((.48, .5, 1), .5, 1))):
            o.matrix_world = Matrix.Translation(b) @ Euler((math.radians(c[0]), 0, 0)).to_matrix().to_4x4() @ Matrix.Rotation(math.radians(-c[1]), 4, "Z") @ Matrix.Rotation(math.radians(c[2]), 4, "Y") @ Matrix.Translation((x + c[3], -far - c[5], ground + z - b[2] - c[4])) @ Matrix.Diagonal((*s, 1))
        sc.render.resolution_x, sc.render.resolution_y = size
        sc.render.filepath = out + "/_h.png"
        bpy.ops.render.render(write_still=True)
        pics.append(kit.load(out + "/_h.png")[:, :, :3])
    cols, rows, row, used = 3, [], [], 0
    for p in pics:
        if used + p.shape[1] > cols * wide[0]:
            rows.append(row)
            row, used = [], 0
        row.append(p)
        used += p.shape[1]
    rows.append(row)
    full = []
    for r in rows:
        a = np.concatenate(r, 1)
        full.append(np.pad(a, ((0, 0), (0, cols * wide[0] - a.shape[1]), (0, 0))))
    kit.save(out + "/first_person.png", np.concatenate(full, 0))


if __name__ == "__main__":
    if ARGS[2] == "lua":
        open(ARGS[1] + "/%s.hands.luau" % spec.NAME, "w", newline="\n", encoding="utf-8").write(lua())
    else:
        look(ARGS[1], ARGS[3:] or ["rest", "walk:0", "run:.5"] + VIEW["Shots"] + ["Stunned", "Kill:.3", "Kill:.95", "Kill:1.7", "tall-rest", "tall-Swing:.6"])
