"""The throw through the thrower's own eyes:  python (with bpy) flare_view.py -- rows.json OUT.jpg [n=12] [step=0.0334] [frames=DIR]
rows.json comes from tools/flare_test.py: the real Client/FlareThrow. The arm is put together here as in Client/Arms (size 0.62), 70 degrees high, as the game's camera.
frames=DIR writes one picture for each row instead, for a clip."""
import bpy, sys, json, math, os
from mathutils import Matrix, Vector
A = sys.argv[sys.argv.index("--") + 1:]
OPT = dict(a.split("=", 1) for a in A if "=" in a)
rows = json.load(open(A[0])); N, STEP = int(OPT.get("n", 12)), float(OPT.get("step", .0334))
EYE = Vector((0, 5, 0)); K = .62
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene
T = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))


def mat(name, c):
    m = bpy.data.materials.new(name); m.diffuse_color = (*c, 1); return m


SLEEVE, SKIN, RED, BAND, DARK, FIRE, WALL, HIM = [mat(*q) for q in (("sleeve", (.16, .24, .18)), ("skin", (.55, .38, .28)), ("red", (.6, .08, .05)), ("band", (.7, .63, .45)), ("dark", (.05, .05, .05)), ("fire", (1, .55, .3)), ("ground", (.10, .12, .11)), ("him", (.03, .03, .04)))]


def box(size, M, m, bevel=.05, round_=False):
    if round_: bpy.ops.mesh.primitive_cylinder_add(radius=size[0] / 2, depth=size[1], rotation=(math.pi / 2, 0, 0)); o = bpy.context.object; bpy.ops.object.transform_apply(rotation=True)
    else: bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object; o.scale = size; bpy.ops.object.transform_apply(scale=True)
    if bevel and not round_: b = o.modifiers.new("b", "BEVEL"); b.width = bevel; b.segments = 3
    o.data.materials.append(m); o.matrix_world = T.to_4x4() @ M; o["moves"] = 1
    return o


def axes(x, y, z, p):
    M = Matrix((x, y, z)).transposed().to_4x4(); M.translation = p; return M


def draw(row):
    for o in [o for o in S.objects if o.get("moves")]: bpy.data.objects.remove(o)
    if row["at"]:
        at, frm = Vector(row["at"]), Vector(row["from"])
        up = (frm - at).normalized(); z = Vector((0, -1, 0)); x = up.cross(z).normalized(); palm = axes(x, up, x.cross(up), at)
        low = palm @ Matrix.Translation(Vector((0, (.125 + .501) * K, 0)))
        elbow = low @ Matrix.Translation(Vector((0, .259 * K, 0))) @ Matrix.Rotation(math.radians(-row["bend"]), 4, "X") @ Matrix.Translation(Vector((0, .334 * K, 0)))
        box((K, .3 * K, K), palm, SKIN); box((K, 1.05 * K, K), low, SLEEVE); box((K, 1.17 * K, K), elbow, SLEEVE)
    if row["flare"]:
        p, x, y, z = [Vector(q) for q in row["flare"]]; F = axes(x, y, z, p); k = K
        for long, wide, h, m in ((1.3, .3, .3, RED), (.42, .31, .2, BAND), (.08, .34, -.36, DARK), (.34, .34, 1.02, FIRE) if row["t"] > .04 else (.24, .36, .98, DARK)):
            box((wide * k, long * k, wide * k), F @ Matrix.Translation(Vector((0, h * k, 0))), m, 0, True)


g = box((200, .1, 200), Matrix.Translation(Vector((0, -.05, 0))), WALL, 0); del g["moves"]
for s, p in (((2.2, 3.4, 1.2), (0, 5.2, -20)), ((.8, 3.4, .8), (-.7, 1.7, -20)), ((.8, 3.4, .8), (.7, 1.7, -20)), ((1.2, 1.3, 1.2), (0, 7.4, -20))):
    b = box(s, Matrix.Translation(Vector(p)), HIM, .2); del b["moves"]
cam = bpy.data.cameras.new("c"); cam.sensor_fit = "VERTICAL"; cam.angle = math.radians(70); cam.clip_start = .05; co = bpy.data.objects.new("c", cam); S.collection.objects.link(co); S.camera = co
co.matrix_world = T.to_4x4() @ Matrix.Translation(EYE)
w = bpy.data.worlds.new("w"); S.world = w; w.color = (.20, .24, .30); sh = S.display.shading
S.render.engine = "BLENDER_WORKBENCH"; sh.light, sh.color_type, sh.show_shadows, sh.show_cavity, sh.background_type = "STUDIO", "MATERIAL", False, True, "WORLD"; S.display.render_aa = "8"
S.render.image_settings.file_format = "JPEG"; S.render.image_settings.quality = 90
if "frames" in OPT:
    S.render.resolution_x, S.render.resolution_y = 1280, 720; os.makedirs(OPT["frames"], exist_ok=True)
    for i, row in enumerate(rows): draw(row); S.render.filepath = os.path.abspath("%s/%04d.jpg" % (OPT["frames"], i)); bpy.ops.render.render(write_still=True)
else:
    import numpy as np
    S.render.resolution_x, S.render.resolution_y = 480, 270; big = []
    for i in range(N):
        draw(min(rows, key=lambda r: abs(r["t"] - (i + .5) * STEP))); S.render.filepath = os.path.abspath(A[1] + ".part.jpg"); bpy.ops.render.render(write_still=True)
        im = bpy.data.images.load(S.render.filepath, check_existing=False); a = np.empty(480 * 270 * 4, "f"); im.pixels.foreach_get(a); big.append(a.reshape(270, 480, 4)); bpy.data.images.remove(im)
    os.remove(A[1] + ".part.jpg"); wide = 4; rows_ = [np.concatenate(big[q:q + wide], 1) for q in range(0, N, wide)]; out = np.concatenate(rows_[::-1], 0)
    im = bpy.data.images.new("o", out.shape[1], out.shape[0]); im.pixels.foreach_set(out.ravel()); im.filepath_raw = os.path.abspath(A[1]); im.file_format = "JPEG"; im.save()
