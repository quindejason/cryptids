# blender -b --factory-startup --python film.py -- outdir scene t0 t1 fps angle [W H] : films the simulated body, one jpg a picture. angle: camera seen from above, 0 = from behind, 90 = their right side, 180 = front
import bpy, sys, json, math, os, time
from mathutils import Matrix, Vector
a = sys.argv[sys.argv.index('--') + 1:]; out, scene, t0, t1, fps, ang = a[0], a[1], float(a[2]), float(a[3]), int(a[4]), [float(x) for x in a[5].split(',')]; W, H = (int(a[6]), int(a[7])) if len(a) > 7 else (720, 1000)
here = os.path.dirname(os.path.abspath(__file__)); D = json.load(open(f'{here}/out/{scene}.json')); F = [f for f in D['frames'] if t0 <= f['t'] <= t1][::max(1, 60 // fps)]
out = os.path.abspath(out)
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(); T = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
def mat(name, c, rough=.7, checker=None):
    m = bpy.data.materials.new(name); m.use_nodes = True; n = m.node_tree; p = next(x for x in n.nodes if x.type == 'BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value = (*c, 1); p.inputs['Roughness'].default_value = rough
    if checker:
        k = n.nodes.new('ShaderNodeTexChecker'); k.inputs['Scale'].default_value = .5; k.inputs['Color1'].default_value = (*c, 1); k.inputs['Color2'].default_value = (*checker, 1); g = n.nodes.new('ShaderNodeNewGeometry')
        s = n.nodes.new('ShaderNodeVectorMath'); s.operation = 'ADD'; s.inputs[1].default_value = (.013, .017, .011); n.links.new(g.outputs['Position'], s.inputs[0]); n.links.new(s.outputs[0], k.inputs['Vector']); n.links.new(k.outputs['Color'], p.inputs['Base Color'])
    return m
skin, coat, shirt, jeans, boot, hair, black, white = mat('skin', (.62, .40, .27)), mat('coat', (.10, .17, .12)), mat('strap', (.30, .17, .07)), mat('jeans', (.06, .09, .17)), mat('boot', (.12, .065, .035), .5), mat('hair', (.05, .03, .02)), mat('black', (.01, .01, .01), .3), mat('white', (.8, .8, .8))
def cube(size, m, bevel=.08, parent=None, at=(0, 0, 0), seg=4):
    bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object; o.scale = size; bpy.ops.object.transform_apply(scale=True); o.data.materials.append(m)
    if bevel: b = o.modifiers.new('b', 'BEVEL'); b.width = bevel; b.segments = seg
    bpy.ops.object.shade_smooth()
    if parent: o.parent = parent; o.location = at
    return o
O = {}
for k, z in D['sizes'].items():
    if k == 'HumanoidRootPart': continue
    m = skin if k == 'Head' or 'Hand' in k else coat if k == 'UpperTorso' or 'Arm' in k else boot if 'Foot' in k else jeans
    r = .3 if k == 'Head' else .16 if 'Torso' not in k else .14
    z2 = [x * (.96 if i != 1 else 1.0) for i, x in enumerate(z)]; O[k] = cube(z2, m, min(r, min(z2) * .45))
    if k == 'Head':
        h = z[0]
        cube((h * 1.06, h * .42, h * 1.06), hair, .2, O[k], (0, h * .34, h * .03)); cube((h * 1.05, h * .55, h * .5), hair, .15, O[k], (0, h * .12, h * .30))
        for s in (-1, 1): cube((h * .12, h * .2, .05), black, .02, O[k], (s * h * .2, h * .03, -h * .485))
        cube((h * .28, h * .045, .05), black, .015, O[k], (0, -h * .23, -h * .485))
    if k == 'UpperTorso': cube((z[0] * .7, z[1] * .8, z[2] * .42), shirt, .12, O[k], (0, .02, z[2] * .62))
    if 'Lower' in k and 'Leg' in k: cube((z[0] * .99, z[1] * .34, z[2] * .99), boot, .1, O[k], (0, -z[1] * .36, 0))
ground, wood = mat('ground', (.16, .19, .15), .9, (.22, .25, .20)), mat('wood', (.23, .13, .065), .8)
for b in D['boxes']:
    s, p, m = b[:3], b[3:6], b[6:]; o = cube(s, wood if .5 < s[2] < 1.1 and s[1] < 5 else ground, .03 if s[2] < 2 else 0, seg=2); o.matrix_world = Matrix.Translation(T @ Vector(p)) @ (T @ Matrix((m[0:3], m[3:6], m[6:9]))).to_4x4()
S = bpy.context.scene; S.world = S.world or bpy.data.worlds.new('w'); S.world.use_nodes = True; bg = next(x for x in S.world.node_tree.nodes if x.type == 'BACKGROUND'); bg.inputs[0].default_value = (.30, .36, .42, 1); bg.inputs[1].default_value = .9
sun = bpy.data.lights.new('sun', 'SUN'); sun.energy = 3.4; sun.angle = .12; sun.color = (1, .93, .82); so = bpy.data.objects.new('sun', sun); bpy.context.collection.objects.link(so); so.rotation_euler = (math.radians(48), math.radians(12), math.radians(35))
cam = bpy.data.cameras.new('c'); cam.lens = 50; co = bpy.data.objects.new('c', cam); bpy.context.collection.objects.link(co); S.camera = co
for e in ('BLENDER_EEVEE', 'BLENDER_EEVEE_NEXT'):
    try: S.render.engine = e; break
    except TypeError: pass
try: S.eevee.taa_render_samples = 8
except Exception: pass
S.view_settings.view_transform = 'AgX' if 'AgX' in [i.identifier for i in S.view_settings.bl_rna.properties['view_transform'].enum_items] else S.view_settings.view_transform; S.view_settings.exposure = .35
S.render.resolution_x, S.render.resolution_y = W, H; S.render.image_settings.file_format = 'JPEG'; S.render.image_settings.quality = 93; os.makedirs(out, exist_ok=True); at = None; t = time.time()
for i, f in enumerate(F):
    P = f['parts']
    for k, v in P.items():
        if k in O: m = v[3:]; O[k].matrix_world = Matrix.Translation(T @ Vector(v[:3])) @ (T @ Matrix((m[0:3], m[3:6], m[6:9]))).to_4x4()
    lt = Vector(P['LowerTorso'][:3]); want = Vector((lt.x, lt.y + .05 if scene in ('stairs', 'drop') else lt.y * .85 + .35, lt.z)); k = 1 - math.exp(-1 / fps * (16 if scene in ('stairs', 'drop') else 7))
    at = want if at is None else Vector((at.x + (want.x - at.x) * .75, at.y + (want.y - at.y) * k, at.z + (want.z - at.z) * .75))
    u = i / max(1, len(F) - 1); q = math.radians(ang[0] + (ang[-1] - ang[0]) * u); d = 13.5; c = at + Vector((math.sin(q) * d, 2.2, math.cos(q) * d)); co.location = T @ c; look = (T @ at) - co.location; co.rotation_euler = look.to_track_quat('-Z', 'Y').to_euler()
    S.render.filepath = f'{out}/{i:04d}.jpg'; bpy.ops.render.render(write_still=True)
print('DONE', len(F), 'pictures', round((time.time() - t) / max(1, len(F)), 3), 's each')
