"""Look at moves in Blender, many moments side by side in one picture:
  blender -b --factory-startup --python look.py -- OUT.png name[:from:to] ... [n=10] [views=side,front,back] [w=1800]
Red = their right, blue = their left. A clip may bring boxes to stand on or climb over (set) and a way through the world (root)."""
import sys, os, math
import numpy as np
import bpy
from mathutils import Matrix
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import r15
from r15 import BODY, S, rot, solve, curve
ARGS = sys.argv[sys.argv.index("--") + 1:]
OPT = dict(a.split("=", 1) for a in ARGS if "=" in a)
NAMES = [a for a in ARGS[1:] if "=" not in a]
N, VIEWS, WIDE = int(OPT.get("n", 10)), OPT.get("views", "side,front").split(","), int(OPT.get("w", 1800))
B = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], float)  # Roblox to Blender
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
SIZE = {"UpperTorso": (2, 1.6, 1), "LowerTorso": (2, .4, 1), "Head": (1.15, 1.1, 1.15), "Arm": (1, 1.05, 1), "Fore": (1, .95, 1), "Hand": (1, .3, 1), "Thigh": (1, 1.1, 1), "Shin": (1, 1.05, 1), "Foot": (1, .3, 1)}
RED, BLUE, GREY, SKIN = (.75, .22, .18, 1), (.18, .34, .75, 1), (.42, .42, .40, 1), (.80, .62, .48, 1)
meshes = {}


def box(size, bevel=.12, col=GREY):
    key = (tuple(np.round(size, 3)), bevel, col)
    if key not in meshes:
        import bmesh
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1)
        for v in bm.verts:
            v.co = [c * q for c, q in zip(v.co, (size[0], size[2], size[1]))]
        if bevel:
            bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bevel, segments=3, affect="EDGES", profile=.5)
        me = bpy.data.meshes.new("b"); bm.to_mesh(me); bm.free()
        for p in me.polygons:
            p.use_smooth = bool(bevel)
        meshes[key] = me
    return meshes[key]


def put(me, R, p, col, world):
    o = bpy.data.objects.new("o", me)
    M = np.eye(4); M[:3, :3] = B @ R @ B.T; M[:3, 3] = B @ p
    o.matrix_world = Matrix((world @ M).tolist())
    o.color = col
    scene.collection.objects.link(o)


def person(P, world):
    k = lambda n: tuple(q * S for q in SIZE[n])
    b = .13 * S
    down = lambda q: np.array([0, q * S, 0])
    put(box(k("LowerTorso"), b), P.H, P.hips + P.H @ down(.2), GREY, world)
    put(box(k("UpperTorso"), b), P.C, P.waist + P.C @ down(.8), GREY, world)
    put(box(k("Head"), .3 * S), P.HD, P.neck + P.HD @ down(.55), SKIN, world)
    put(box((.5 * S, .12 * S, .1 * S), 0), P.HD, P.neck + P.HD @ (np.array([0, .62, -.58]) * S), (.05, .05, .05, 1), world)
    for n, c in (("Left", BLUE), ("Right", RED)):
        s = -1 if n == "Left" else 1
        sh, U, el, L, wr, HA = P.arm[n]
        put(box(k("Arm"), b), U, sh + U @ (np.array([.5 * s, -.2, 0]) * S), c, world)
        put(box(k("Fore"), b), L, el + L @ down(-.3), c, world)
        put(box(k("Hand"), b * .8), HA, wr + HA @ down(-.12), SKIN, world)
        hip, T, knee, C, ank, F = P.leg[n]
        put(box(k("Thigh"), b), T, hip + T @ down(-.36), c, world)
        put(box(k("Shin"), b), C, knee + C @ down(-.42), c, world)
        put(box(k("Foot"), b * .8), F, ank + F @ down(-.1), (c[0] * .5, c[1] * .5, c[2] * .5, 1), world)


def main():
    import clips
    TURN = {"side": -90, "left": 90, "front": 180, "back": 0, "three": 215, "backthree": -35, "top": 0}
    row, gap = 0, float(OPT.get("gap", 6.2))
    high = float(OPT.get("high", 6.6))
    for q in NAMES:
        name, *span = q.split(":")
        clip = clips.ALL[name]
        a, b = (float(span[0]), float(span[1])) if len(span) == 2 else (0, clip["long"])
        for view in VIEWS:
            for i in range(N):
                t = a + (b - a) * i / (N if clip.get("loop") and len(span) < 2 else max(N - 1, 1))
                P = solve(clip, t)
                W = np.eye(4)
                yaw = math.radians(TURN[view])
                W[:3, :3] = [[math.cos(yaw), -math.sin(yaw), 0], [math.sin(yaw), math.cos(yaw), 0], [0, 0, 1]]
                W[:3, 3] = [i * gap, 0, -row * high]
                at = curve(clip["root"], t) if "root" in clip else np.zeros(3)
                M = np.eye(4); M[:3, 3] = B @ at
                mid = np.eye(4); mid[:3, 3] = -(B @ np.array([at[0], 0, at[2]])) if not clip.get("still") else 0
                if "lie" in clip:      # the root lies on its face, so far above the ground
                    M[:3, :3] = B @ rot(-90, 0, 0) @ B.T
                    M[:3, 3] = B @ (np.array([0, clip["lie"], 0]) - rot(-90, 0, 0) @ BODY["root"])
                person(P, W @ mid @ M)
                for s in clip.get("set", ()):
                    put(box(s[1], 0), np.eye(3), np.array(s[0], float), (.55, .5, .4, 1), W @ mid)
                put(box((gap * .96, .04, 2.6) if view in ("front", "back") else (2.6, .04, gap * .96), 0), np.eye(3), np.array([0, -.02, 0]), (.3, .32, .3, 1), W)
            row += 1
    cam = bpy.data.cameras.new("c"); cam.type = "ORTHO"
    co = bpy.data.objects.new("c", cam); scene.collection.objects.link(co)
    W, H = N * gap, row * high
    cam.ortho_scale = max(W, H)
    pitch = math.radians(float(OPT.get("pitch", 6)))
    mid = np.array([(N - 1) * gap / 2, 0, -(row - 1) * high / 2 + 2.6])
    co.location = mid + 200 * np.array([0, -math.cos(pitch), math.sin(pitch)])
    co.rotation_euler = (math.pi / 2 - pitch, 0, 0)
    cam.clip_end = 1000
    scene.camera = co
    r = scene.render
    r.engine = "BLENDER_WORKBENCH"
    r.resolution_x, r.resolution_y = WIDE, int(WIDE * H / W)
    sh = scene.display.shading
    sh.light, sh.color_type, sh.show_cavity, sh.show_shadows, sh.show_object_outline = "STUDIO", "OBJECT", True, True, True
    scene.display.render_aa = "8"
    w = bpy.data.worlds.new("w"); scene.world = w; w.color = (.75, .77, .8)
    sh.background_type = "WORLD"
    r.filepath = os.path.abspath(ARGS[0])
    r.image_settings.file_format = "JPEG" if ARGS[0].endswith("jpg") else "PNG"
    bpy.ops.render.render(write_still=True)


main()
