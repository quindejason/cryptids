# blender -b --factory-startup --python view.py -- out.jpg scene from step count view [width]   : the simulated body, one picture beside the other
import bpy, sys, json, math, os
from mathutils import Matrix, Vector
a = sys.argv[sys.argv.index('--') + 1:]; out, scene, t0, st, n, view = a[0], a[1], float(a[2]), float(a[3]), int(a[4]), a[5]; W = int(a[6]) if len(a) > 6 else 1600
here = os.path.dirname(os.path.abspath(__file__)); D = json.load(open(f'{here}/out/{scene}.json')); F = D['frames']
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete()
T = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))  # Roblox (x, y, z) -> Blender (x, -z, y)
def mat(name, c):
    m = bpy.data.materials.new(name); m.diffuse_color = (*c, 1); return m
C = {'Left': mat('l', (.12, .3, .75)), 'Right': mat('r', (.7, .16, .12)), 'body': mat('b', (.35, .36, .36)), 'head': mat('h', (.6, .52, .42)), 'ground': mat('g', (.22, .24, .22)), 'eye': mat('e', (.02, .02, .02))}
def box(size, p, m, material, bevel=.06):
    bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object; o.scale = (size[0], size[1], size[2]); bpy.ops.object.transform_apply(scale=True)
    M = T @ Matrix((m[0:3], m[3:6], m[6:9])); o.matrix_world = Matrix.Translation(T @ Vector(p)) @ M.to_4x4()
    if bevel: b = o.modifiers.new('b', 'BEVEL'); b.width = bevel; b.segments = 2
    o.data.materials.append(material); return o
gap = 5.6 if view in ('side', 'left') else 5.2; yaw = {'side': 90, 'left': -90, 'front': 180, 'back': 0, 'three': 140}[view]
for i in range(n):
    f = min(F, key=lambda f: abs(f['t'] - (t0 + i * st))); P = f['parts']; tx, ty, tz = P['LowerTorso'][:3]; ang = math.radians(yaw)
    ca, sa = math.cos(ang), math.sin(ang); R = Matrix(((ca, 0, sa), (0, 1, 0), (-sa, 0, ca)))
    def put(size, p, m, material, bevel=.06):
        q = R @ Vector((p[0] - tx, p[1] - base, p[2] - tz)); M = R @ Matrix((m[0:3], m[3:6], m[6:9])); q.x += i * gap
        box(size, q, [M[r][c] for r in range(3) for c in range(3)], material, bevel)
    base = min(P['LeftFoot'][1], P['RightFoot'][1]) if scene in ('stairs', 'slope', 'lowstairs', 'lowslope') else 0
    for k, v in P.items():
        put(D['sizes'][k], v[:3], v[3:], C['Left'] if 'Left' in k else C['Right'] if 'Right' in k else C['head'] if k == 'Head' else C['body'])
        if k == 'Head':
            m = v[3:]; e = [v[r] + .62 * -m[r * 3 + 2] + .1 * m[r * 3 + 1] for r in range(3)]; put((.7, .16, .1), e, m, C['eye'], 0)
    for b in D['boxes']:  # only the part of the ground near them
        s, p, m = b[:3], b[3:6], b[6:]; flat = abs(m[4]) > .999
        if flat:
            lo = [max(p[0] - s[0] / 2, tx - 2.4), max(p[2] - s[2] / 2, tz - 2.5)]; hi = [min(p[0] + s[0] / 2, tx + 2.4), min(p[2] + s[2] / 2, tz + 2.5)]
            if lo[0] >= hi[0] or lo[1] >= hi[1]: continue
            top = p[1] + s[1] / 2; h = min(s[1], top - base + .4)
            if h > .01: put((hi[0] - lo[0], h, hi[1] - lo[1]), ((lo[0] + hi[0]) / 2, top - h / 2, (lo[1] + hi[1]) / 2), m, C['ground'], 0)
        else:
            q = R @ Vector((0, 0, 0)); u = Matrix((m[0:3], m[3:6], m[6:9])); loc = u.transposed() @ Vector((tx - p[0], ty - p[1], tz - p[2])); mid = Vector(p) + u @ Vector((loc.x, s[1] / 2 - .1, loc.z)); put((4.8, .2, 5.2), mid, m, C['ground'], 0)
cam = bpy.data.cameras.new('c'); cam.type = 'ORTHO'; H = 7.2; cam.ortho_scale = n * gap; co = bpy.data.objects.new('c', cam); bpy.context.collection.objects.link(co)
el = math.radians(6); co.location = ((n - 1) * gap / 2, -40 * math.cos(el), 2.9 + 40 * math.sin(el)); co.rotation_euler = (math.radians(90) - el, 0, 0)
S = bpy.context.scene; S.camera = co; S.render.engine = 'BLENDER_WORKBENCH'; S.display.shading.light = 'STUDIO'; S.display.shading.color_type = 'MATERIAL'; S.display.shading.show_shadows = True; S.display.shading.show_cavity = True
S.display.render_aa = '8'; S.world = S.world or bpy.data.worlds.new('w'); S.world.color = (.55, .57, .6); S.render.resolution_x = W; S.render.resolution_y = int(W * H / (n * gap)); S.render.image_settings.file_format = 'JPEG'; S.render.filepath = os.path.join(here, 'out', out); bpy.ops.render.render(write_still=True)
