"""Pictures of the finisher, with a whole player in his hands who moves as in the game (Client/Bodies: the act Caught).
  blender -b -P kill_look.py -- OUT sheet NAME views t,t,...        views = left+three+front+back+top+eyes, PER=6 pictures a row, CAM=x/y/z/high/width/height
  blender -b -P kill_look.py -- OUT clip [every part parts]         OUT/kill/0000.png: the whole of it in the game's own time (PACE), seen from the side like the game's camera
  blender -b -P kill_look.py -- OUT scan [least]                    where he goes into them, they into him, and either into the ground
OUT has rigged.blend (BODY says whose: double or skinwalker). SIZE=1.1: another player's body."""
import sys, os, re
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
WHO = os.environ.get("BODY", "double")                                          # double = the one with the long hair, skinwalker = quindejason's
sys.path[:0] = [os.path.join(HERE, "..", WHO), os.path.join(HERE, "..", "tools"), HERE, os.path.join(HERE, "..", "survivor")]
import kit, bpy, bmesh
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
from pose import body, put_all, fast, CI, C, G
from render import shot, light, VIEWS
from motion import flow, read, ang
from moves import SPEC
import kill
from r15 import BODY
A = sys.argv[sys.argv.index("--") + 1:]
OUT, WHAT = A[0], A[1]
K = float(os.environ.get("SIZE", "1"))
VIEWS.update(top=(0, -.25, 1), game=(1, .12, .30), wall=(.9, -.6, .2))
sm = lambda a, b, t: (lambda k: k * k * (3 - 2 * k))(min(1, max(0, (t - a) / (b - a))))


def pace():
    """Seconds of the keys -> real seconds, as in Shared/Moves."""
    s = open(os.path.join(HERE, "../../../scripts/ReplicatedStorage/Shared/Moves.luau"), encoding="utf8").read()
    W = [tuple(float(v) for v in m) for m in re.findall(r"\{ ([\d.]+), ([\d.]+), ([\d.]+) \}", re.search(r"\n\tDouble = \{(.*)\},", s).group(1))]
    c = [0.]
    for n in range(int(round(kill.LONG / .01))):
        at, rate = (n + .5) * .01, 1
        for a, b, r in W:
            k = min(1, max(0, min(at - a, b - at) / .08))
            rate = min(rate, 1 + (r - 1) * k * k * (3 - 2 * k))
        c.append(c[-1] + .01 / rate)
    return np.array(c)


def paint(name, col, tex=None):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*col, 1)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value, b.inputs["Roughness"].default_value = (*col, 1), .8
    return m


PARTS = {"UpperTorso": (2, 1.6, 1, 0, .8, 0, "coat"), "LowerTorso": (2, .4, 1, 0, .2, 0, "coat"), "Head": (1.15, 1.1, 1.15, 0, .55, 0, "skin"), "UpperArm": (1, 1.05, 1, .5, -.2, 0, "coat"), "LowerArm": (1, .95, 1, 0, -.3, 0, "coat"), "Hand": (1, .3, 1, 0, -.12, 0, "skin"),
         "UpperLeg": (1, 1.1, 1, 0, -.36, 0, "jeans"), "LowerLeg": (1, 1.05, 1, 0, -.42, 0, "jeans"), "Foot": (1, .3, 1, 0, -.1, 0, "shoe")}
S = 5.4 / 5.1


def person():
    P = {"coat": paint("coat", (.33, .10, .07)), "skin": paint("skin", (.72, .47, .32)), "jeans": paint("jeans", (.06, .10, .20)), "shoe": paint("shoe", (.05, .04, .035)), "eye": paint("eye", (.02, .02, .02)), "hair": paint("hair", (.10, .05, .03))}
    obs = {}

    def box(name, size, at, mat, bevel=.12):
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1)
        for v in bm.verts:
            v.co = [c * q * S * K for c, q in zip(v.co, size)]
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bevel * S * K, segments=3, affect="EDGES", profile=.5)
        for v in bm.verts:
            v.co = v.co + Vector([q * S * K for q in at])
        me = bpy.data.meshes.new(name)
        bm.to_mesh(me)
        for p in me.polygons:
            p.use_smooth = True
        me.materials.append(P[mat])
        o = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(o)
        return o
    for n, (a, b, c, x, y, z, m) in PARTS.items():
        for s in (("",) if n in ("UpperTorso", "LowerTorso", "Head") else ("Left", "Right")):
            obs[s + n] = [box("P" + s + n, (a, b, c), (x * (-1 if s == "Left" else 1), y, z), m, .28 if n == "Head" else .1)]
    h = obs["Head"]
    h += [box("PEyeL", (.13, .22, .05), (-.24, .66, -.57), "eye", .02), box("PEyeR", (.13, .22, .05), (.24, .66, -.57), "eye", .02), box("PMouth", (.34, .16, .05), (0, .30, -.57), "eye", .02), box("PHair", (1.24, .42, 1.24), (0, .98, .05), "hair", .16)]
    return obs


def place(obs, t):
    """Their limbs as the game draws them. Gives every part's 4 x 4 in studs, from his root."""
    T = kill.frame(t)
    q = flow(SPEC["Acts"]["Caught"]["keys"], t)
    told = read(q, "Told", (0, 0, 0))[0]
    r = lambda n: ang(*[v * told for v in read(q, n, (0, 0, 0))])
    M = {}

    def go(name, up, at, turn=None):
        L = np.eye(4)
        L[:3, 3] = np.array(at) * K
        if turn is not None:
            L[:3, :3] = turn
        M[name] = up @ L
        return M[name]
    m = lambda n, s: BODY[n] * (s, 1, 1)
    hips = go("LowerTorso", T, BODY["hips"])
    chest = go("UpperTorso", hips, BODY["waist"], r("Waist"))
    go("Head", chest, BODY["neck"], r("Neck"))
    for n, s in (("Left", -1), ("Right", 1)):
        a = go(n + "UpperArm", chest, m("shoulder", s), r(n + "Shoulder"))
        b = go(n + "LowerArm", a, m("elbow", s), r(n + "Elbow"))
        go(n + "Hand", b, m("wrist", s))
        a = go(n + "UpperLeg", hips, m("hip", s), r(n + "Hip"))
        b = go(n + "LowerLeg", a, m("knee", s), r(n + "Knee"))
        go(n + "Foot", b, m("ankle", s), r(n + "Ankle"))
    R = np.array([[-1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, G], [0, 0, 0, 1.]])
    for n, os_ in obs.items():
        for o in os_:
            o.matrix_world = Matrix((R @ M[n]).tolist())
    return M


def scene(night=False):
    bpy.ops.wm.open_mainfile(filepath=OUT + "/rigged.blend")
    if night:
        light("night", 4, 16)
    else:
        fast(None, None, None, None)
    bpy.ops.mesh.primitive_plane_add(size=300)
    fl = paint("floor", (.05, .043, .034) if night else (.10, .10, .11))
    bpy.context.active_object.data.materials.append(fl)
    for n in ("Scalp", "Mane", "LeftArmHair", "RightArmHair") if os.environ.get("BALD") else ():      # to see the hands and the face
        if n in bpy.data.objects:
            bpy.data.objects[n].hide_render = True
    return bpy.data.objects["Rig"], body(), person()


def sheet():
    rig, B, obs = scene()
    name, views, ts = A[2], A[3].split("+"), [float(v) for v in A[4].split(",")]
    v = [float(x) for x in os.environ.get("CAM", "0/-2/4.9/11.6/330/330").split("/")]
    pics = []
    for t in ts:
        put_all(rig, B.pose(kill=t))
        M = place(obs, t)
        for w in views:
            if w == "eyes":
                H = np.array([[-1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, G], [0, 0, 0, 1.]]) @ M["Head"] @ np.array([[1, 0, 0, 0], [0, 1, 0, .65 * S], [0, 0, 1, -.62 * S], [0, 0, 0, 1]])
                sc = bpy.context.scene
                cam = bpy.data.objects.get("Eye") or bpy.data.objects.new("Eye", bpy.data.cameras.new("Eye"))
                if cam.name not in sc.collection.objects:
                    sc.collection.objects.link(cam)
                cam.data.sensor_fit, cam.data.angle, cam.data.clip_start = "VERTICAL", np.radians(75), .03
                if np.linalg.det(H[:3, :3]) < 0:
                    H[:3, 0] *= -1
                cam.matrix_world = Matrix(H.tolist())
                sc.camera, sc.render.resolution_x, sc.render.resolution_y, sc.render.filepath = cam, int(v[4]), int(v[5]), OUT + "/_k_%s.png" % name
                bpy.ops.render.render(write_still=True)
                pics.append(kit.load(OUT + "/_k_%s.png" % name))
            else:
                pics.append(shot(OUT + "/_k_%s.png" % name, w, tuple(v[:3]), v[3], (int(v[4]), int(v[5]))))
    per, rows = int(os.environ.get("PER", "6")), []
    for i in range(0, len(pics), per):
        r = pics[i:i + per]
        r += [np.zeros_like(r[0])] * (per - len(r)) if len(pics) > per else []
        rows.append(np.concatenate([p[:, :, :3] for p in r], 1))
    kit.save(OUT + "/kill_%s.png" % name, np.concatenate(rows, 0))


{"sheet": sheet, "clip": lambda: __import__("kill_clip").main(OUT, A[2:]), "scan": lambda: __import__("kill_scan").main(OUT, A[2:])}[WHAT]()
