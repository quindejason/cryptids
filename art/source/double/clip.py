"""A short film of him with the game's own movement maths: stands, the head falls over, he cracks, drops on all fours, runs at us and springs. clip.py -- OUT [every]
Pictures go to OUT/clip/; every = 10 makes only each tenth one, to look at."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import bpy
from mathutils import Vector
from pose import body, put_all
from render import light
from moves import SPEC
a = sys.argv[sys.argv.index("--") + 1:]
out, every = a[0], int(a[1]) if len(a) > 1 else 1
part, parts = (int(a[2]), int(a[3])) if len(a) > 3 else (0, 1)
bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
light("night", 4, 16)
rig, B, sc = bpy.data.objects["Rig"], body(), bpy.context.scene
sm = lambda a, b, t: (lambda k: k * k * (3 - 2 * k))(min(1, max(0, (t - a) / (b - a))))
bpy.ops.mesh.primitive_plane_add(size=300)
m = bpy.data.materials.new("floor"); m.use_nodes = True
nt = m.node_tree; pr = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
no, ramp, tc = nt.nodes.new("ShaderNodeTexNoise"), nt.nodes.new("ShaderNodeValToRGB"), nt.nodes.new("ShaderNodeTexCoord")
no.inputs["Scale"].default_value, no.inputs["Detail"].default_value = .9, 12
ramp.color_ramp.elements[0].color, ramp.color_ramp.elements[1].color = (.012, .010, .008, 1), (.055, .046, .034, 1)
nt.links.new(tc.outputs["Object"], no.inputs["Vector"]); nt.links.new(no.outputs["Fac"], ramp.inputs["Fac"]); nt.links.new(ramp.outputs["Color"], pr.inputs["Base Color"])
pr.inputs["Roughness"].default_value = .95
bpy.context.active_object.data.materials.append(m)
lamp = bpy.data.objects.new("t", bpy.data.lights.new("t", "SPOT"))
lamp.data.spot_size, lamp.data.spot_blend, lamp.data.color = .75, .9, (1, .90, .74)
sc.collection.objects.link(lamp)
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
sc.collection.objects.link(cam)
sc.camera, cam.data.type, cam.data.sensor_fit = cam, "PERSP", "VERTICAL"
sc.render.resolution_x, sc.render.resolution_y = 1280, 720
for e in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):                  # Cycles took half a minute a picture on the processor
    try:
        sc.render.engine = e
        break
    except TypeError:
        pass
sc.eevee.taa_render_samples = 24
FPS, LONG = 30, 8.6
os.makedirs(out + "/clip", exist_ok=True)
aim = lambda ob, at, to: (setattr(ob, "location", at), setattr(ob, "rotation_euler", (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler()))
stride = lambda v: SPEC["stride"][0] + SPEC["stride"][1] * v
phase, y = 0., 0.
RUN, SPRING = 5.4, 6.45
for f in range(int(LONG * FPS)):
    t, dt = f / FPS, 1 / FPS
    v = 22 * sm(RUN, RUN + .35, t) * (1 - sm(SPRING, SPRING + .1, t))
    if t < RUN - .1:
        y = 0.
    elif f and t - dt < RUN - .1 <= t:
        y = 28.                                                         # the cut: far away now
    air = SPRING + .35 <= t < SPRING + .85
    y -= v * dt + (30 * dt if air else 0)
    phase += dt / (stride(v) / v) if v > .5 else 0
    q = dict(speed=v, phase=phase % 1, quad=sm(RUN - .05, RUN + .15, t) * (1 - sm(SPRING, SPRING + .15, t)) if t > RUN - .1 else 0, time=t,
             look=(4 * np.sin(t * .7), 0, 30 * sm(1.5, 1.75, t) * (1 - sm(2.9, 3.0, t))))
    if 3.0 <= t < 5.2:
        q.update(act="Crack", t=t - 3.0)
    if t >= SPRING:
        q.update(act="Lunge", t=min(t - SPRING, .80))
    if t > SPRING + .35 + 10.5 / 30:                                        # he is upon us
        break
    if f % every or (f // every) % parts != part:
        continue
    put_all(rig, B.pose(**q))
    rig.location = (0, y, 1.0 * np.sin(np.pi * min(1, max(0, (t - SPRING - .35) / .5))) if air else 0)
    if t < 3.0:                                                         # the face, coming nearer
        k = sm(0, 3.0, t)
        aim(cam, (1.5 - .7 * k, -8.2 + 2.4 * k, 8.1), (-.12, -1.0, 8.25 + .1 * k)); cam.data.angle = np.radians(34)
        aim(lamp, (2.4, -10, 7.2), (0, 0, 7.6)); lamp.data.energy = 1500
    elif t < RUN - .1:                                                  # all of him
        k = sm(3.0, 5.3, t)
        aim(cam, (-5.8 + 1.2 * k, -12.4, 2.6), (0, -.3, 4.7)); cam.data.angle = np.radians(46)
        aim(lamp, (-3, -16, 5.5), (0, 0, 5)); lamp.data.energy = 6500
    else:                                                               # he comes
        aim(cam, (1.0, -11.0, 3.3), (0, max(y, -4) * .5 + 1.0, 3.0 + 2.9 * sm(SPRING + .28, SPRING + .55, t))); cam.data.angle = np.radians(52)
        aim(lamp, (1.6, -11.5, 3.0 + 2.5 * sm(SPRING + .28, SPRING + .5, t)), (0, y, 2.6 + 2.6 * sm(SPRING + .28, SPRING + .5, t))); lamp.data.energy = 17000 * min(1, max(.06, (y + 9) / 26) ** 1.4) + 700
    sc.render.filepath = out + "/clip/%04d.png" % f
    bpy.ops.render.render(write_still=True)
    print("frame", f, "y %.1f" % y)
