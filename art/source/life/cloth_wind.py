# cloth_wind.py : a cloth with bones in the wind, as Client/Sway works it out (`drape`), frame by frame, before it ever runs in Studio.
#     blender -b -P cloth_wind.py -- <Object.glb from cloth.py> <out folder> <hinge: x, z or none> <sheet: 0 or 1> <wind 0..1.3> <degrees the wind comes from> [frames] [view]
# The numbers below are a copy of `drape` and of the Cloth part of `Sway.begin`: change them there and here together. Blender's axes are used
# throughout (z up); the hinge is the line the cloth is held along in the mesh's own space ("none": tied at one point).
import bpy, math, os, sys
from mathutils import Matrix, Vector as V, noise
a = sys.argv[sys.argv.index("--") + 1:]
src, out, hinge, sheet, wind, deg = a[0], a[1], a[2], a[3] == "1", float(a[4]), float(a[5])
frames = int(a[6]) if len(a) > 6 else 8
view = a[7] if len(a) > 7 else "front"
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
mesh = next(o for o in bpy.data.objects if o.type == "MESH" and o.parent == rig)
for o in bpy.data.objects:                                # the importer adds a ball as the bones' own shape: keep it out of the picture
    if o.type == "MESH" and o != mesh: o.hide_render = True
name = os.path.splitext(os.path.basename(src))[0]
UP = V((0, 0, 1))
DIR = V((math.cos(math.radians(deg)), math.sin(math.radians(deg)), 0))
GIVE = 1.0
flutter = lambda seed, t, fast: max(-1, min(1, 1.6 * noise.noise(V((t * fast, seed * 3.71, seed * .37)))))


def gains(w, damp, dt):
    wd, dw = w * math.sqrt(1 - damp * damp), damp * w
    e, c, s = math.exp(-dw * dt), math.cos(wd * dt), math.sin(wd * dt) / wd
    return e * (c + dw * s), e * s, -e * s * w * w, e * (c - dw * s)


links, rows = [], {}
for pb in rig.pose.bones:
    if not pb.name.startswith("C"): continue
    chain, row = (int(v) for v in pb.name[1:].split("_"))
    b = pb.bone
    kids = [k for k in b.children]
    if kids: d = kids[0].head_local - b.head_local
    elif b.parent and b.parent.name != "Root": d = b.head_local - b.parent.head_local
    else: d = -UP
    d = d.normalized() if d.length > .01 else -UP
    hv = {"x": V((1, 0, 0)), "z": UP}.get(hinge)
    h = hv - d * hv.dot(d) if hv else UP.cross(d)
    h = h.normalized() if h.length > .05 else (V((1, 0, 0)) if abs(d.x) < .9 else V((0, 1, 0))).cross(d).normalized()
    n = h.cross(d)
    rest = b.matrix_local.to_3x3()
    rows[chain] = max(rows.get(chain, 0), row)
    links.append(dict(pb=pb, chain=chain, row=row, h=h, n=n, d=d, rest=rest, q_axis=d if hv else n, p=0.0, q=0.0, vp=0.0, vq=0.0, w=6 + 3.5 * row))
    pb.rotation_mode = "QUATERNION"
for l in links:
    l["share"] = .5 ** l["row"] / sum(.5 ** r for r in range(1, rows[l["chain"]] + 1))
    l["gain"] = .45 + .55 * l["row"] / rows[l["chain"]]
links.sort(key=lambda l: (l["row"], l["chain"]))
seed0 = 13.7


def step(dt, clock, s):
    force = GIVE * 2.4 * s * s
    pull = DIR * force - UP
    quick, wave = 2.5 + 5 * s, GIVE * (.05 + .3 * s)
    for l in links:
        k1, k2, k3, k4 = gains(l["w"], .32, dt)
        lag = l["row"] * .22 + (l["chain"] * .13 if sheet else 0)
        seed = seed0 + (0 if sheet else l["chain"] * 1.7)
        far = pull.dot(l["d"])
        goal = math.atan2(pull.dot(l["n"]), far + .15) * l["share"] + wave * l["gain"] * flutter(seed, clock - lag, quick)
        if hinge != "none":
            side = .3 * force / (1 + force) * DIR.dot(l["h"]) * l["share"] + wave * .6 * l["gain"] * flutter(seed + 31, clock - lag, quick * .7)
        else:
            side = -max(-.7, min(.7, math.atan2(pull.dot(l["h"]), abs(far) + .15))) * l["share"] + wave * .8 * l["gain"] * flutter(seed + 31, clock - lag, quick * .7)
        ap, aq = l["p"] - goal, l["q"] - side
        l["p"], l["vp"] = goal + ap * k1 + l["vp"] * k2, ap * k3 + l["vp"] * k4
        l["q"], l["vq"] = side + aq * k1 + l["vq"] * k2, aq * k3 + l["vq"] * k4
        turn = Matrix.Rotation(l["p"], 3, l["h"]) @ Matrix.Rotation(l["q"], 3, l["q_axis"])
        l["pb"].rotation_quaternion = (l["rest"].inverted() @ turn @ l["rest"]).to_quaternion()


s = bpy.context.scene
mat = bpy.data.materials.new("m"); mat.use_nodes = True
bs = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
vc = mat.node_tree.nodes.new("ShaderNodeVertexColor"); mat.node_tree.links.new(vc.outputs["Color"], bs.inputs["Base Color"])
mesh.data.materials.clear(); mesh.data.materials.append(mat)
co = [mesh.matrix_world @ v.co for v in mesh.data.vertices]
lo, hi = V([min(c[i] for c in co) for i in range(3)]), V([max(c[i] for c in co) for i in range(3)])
mid, size = (lo + hi) / 2, max((hi - lo).length, 1)
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); s.collection.objects.link(cam); s.camera = cam
cam.location = mid + {"front": V((.5, -1, .25)), "side": V((1, -.25, .15)), "top": V((0, -.3, 1)), "near": V((.5, -.3, .05))}[view].normalized() * size * (.45 if view == "near" else 1.25)
cam.rotation_euler = (mid - cam.location).to_track_quat("-Z", "Y").to_euler()
sun = bpy.data.objects.new("l", bpy.data.lights.new("l", "SUN")); s.collection.objects.link(sun); sun.rotation_euler = (.8, .2, .4); sun.data.energy = 3
w = bpy.data.worlds.new("w"); s.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.3, .34, .4, 1)
arrow = bpy.data.objects.new("a", bpy.data.curves.new("a", "CURVE"))       # which way the wind blows, drawn on the ground under it
s.render.resolution_x, s.render.resolution_y = 560, 360
clock = 0.0
for i in range(90):                                       # let it settle into the wind first
    step(1 / 30, clock, wind); clock += 1 / 30
for f in range(frames):
    for _ in range(6):                                    # a picture every fifth of a second
        step(1 / 30, clock, wind); clock += 1 / 30
    bpy.context.view_layer.update()
    s.render.filepath = os.path.join(out, "wind-%s-%02d.png" % (name, f)); bpy.ops.render.render(write_still=True)
print("DONE", name, "p", [round(l["p"], 2) for l in links[:6]], flush=True)
