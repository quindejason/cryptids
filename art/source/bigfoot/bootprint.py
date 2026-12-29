# A boot print as Bigfoot sees it (Client/Scent): the lugs of a work boot, sole and heel, one flat mesh, toes to -Z in Roblox.
#   blender -b -P bootprint.py -- out.fbx [picture.png]
# Every lug is cut to the outline of the sole, so the print reads as a boot from far away and as tread from close by.
import bpy, sys, math
from mathutils import Vector
out = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)

def smooth(points, n=10):  # closed Catmull-Rom
    r, k = [], len(points)
    for i in range(k):
        a, b, c, d = (Vector(points[(i + j) % k]) for j in (-1, 0, 1, 2))
        for s in range(n):
            t = s / n
            r.append(0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t))
    return r

# a right boot in units of its length, x to the outside, y to the toes. The ball is widest, the waist is narrow on the inside
SOLE = smooth([(-0.02, 1.0), (0.10, 0.955), (0.165, 0.86), (0.185, 0.73), (0.168, 0.60), (0.125, 0.46), (0.105, 0.375), (-0.06, 0.375), (-0.085, 0.47), (-0.135, 0.60), (-0.165, 0.73), (-0.158, 0.86), (-0.105, 0.955)])
HEEL = smooth([(0.10, 0.30), (0.122, 0.22), (0.118, 0.11), (0.075, 0.02), (0.01, 0.0), (-0.055, 0.02), (-0.098, 0.11), (-0.10, 0.22), (-0.08, 0.30)])

def clip(poly, n, d):  # what lies on the side n.p <= d
    r = []
    for i, p in enumerate(poly):
        q = poly[(i + 1) % len(poly)]
        a, b = n.dot(p) - d, n.dot(q) - d
        if a <= 0:
            r.append(p)
        if a * b < 0:
            r.append(p + (q - p) * (a / (a - b)))
    return r
def band(poly, n, lo, hi):
    n = Vector(n).normalized()
    return clip(clip(poly, n, hi), -n, -lo)
def shrink(poly, k):
    m = sum(poly, Vector((0, 0))) / len(poly)
    return [m + (p - m) * k for p in poly]

faces = []
def lugs(outline, first, last, n, gap, chevron):
    step = (last - first) / n
    for i in range(n):
        for side in (1, -1):
            half = clip(outline, Vector((-side, 0)), -gap * 0.45)  # left and right of the groove in the middle
            tilt = Vector((side * chevron, 1))
            piece = band(half, tilt, (first + step * i + gap / 2) / tilt.length, (first + step * (i + 1) - gap / 2) / tilt.length)
            if len(piece) > 2:
                faces.append(piece)
inner = shrink(SOLE, 0.985)
lugs(inner, 0.33, 1.05, 7, 0.036, -0.34)
lugs(shrink(HEEL, 0.98), -0.02, 0.31, 3, 0.032, 0)

me = bpy.data.meshes.new("BootPrint")
verts, polys = [], []
for f in faces:
    area = sum(f[i].x * f[(i + 1) % len(f)].y - f[(i + 1) % len(f)].x * f[i].y for i in range(len(f))) / 2
    if abs(area) < 0.0006:
        continue
    if area < 0:
        f = f[::-1]
    # fewer points along the curves
    g = []
    for i, p in enumerate(f):
        a, b = p - f[i - 1], f[(i + 1) % len(f)] - p
        turn = abs(a.angle_signed(b)) if a.length > 1e-6 and b.length > 1e-6 else 0
        if not g or turn > 0.5 or (p - g[-1]).length > 0.03:
            g.append(p)
    polys.append(list(range(len(verts), len(verts) + len(g))))
    verts += [(p.x, p.y - 0.5, 0) for p in g]
me.from_pydata(verts, [], polys)
me.update()
ob = bpy.data.objects.new("BootPrint", me)
bpy.context.collection.objects.link(ob)
bpy.context.view_layer.objects.active = ob
ob.select_set(True)
# a little thick, or nothing is left of it seen from the side
m = ob.modifiers.new("t", "SOLIDIFY"); m.thickness = 0.012; m.offset = 0
bpy.ops.object.modifier_apply(modifier="t")
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode="OBJECT")
ob.scale = (1.9, 1.9, 1.9)
bpy.ops.object.transform_apply(scale=True)
print("TRIANGLES", len(ob.data.polygons), "size", tuple(round(x, 3) for x in ob.dimensions))
bpy.ops.export_scene.fbx(filepath=out[0], use_selection=True, axis_forward="-Z", axis_up="Y", apply_scale_options="FBX_SCALE_ALL", bake_space_transform=True)
if len(out) > 1:
    s = bpy.context.scene
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); bpy.context.collection.objects.link(cam)
    cam.data.type = "ORTHO"; cam.data.ortho_scale = 2.2; cam.location = (0, 0, 5); s.camera = cam
    mat = bpy.data.materials.new("m"); mat.use_nodes = True
    n = next(x for x in mat.node_tree.nodes if x.type == "BSDF_PRINCIPLED"); n.inputs["Emission Color"].default_value = (0.4, 0.5, 0.6, 1); n.inputs["Emission Strength"].default_value = 1
    ob.data.materials.append(mat)
    s.render.resolution_x, s.render.resolution_y = 400, 700
    s.render.filepath = out[1]; bpy.ops.render.render(write_still=True)
