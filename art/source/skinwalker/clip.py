"""A short film of it: it stands, goes down, runs at you, rears up and strikes. clip.py -- OUT first last (frames, 24 a second) ; then ffmpeg"""
import sys, os, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import bpy, kit
from mathutils import Vector
from pose import body, put_all
from motion import smooth
from render import light, shot
out, first, last = sys.argv[sys.argv.index("--") + 1:][:3]
bpy.ops.wm.open_mainfile(filepath=out + "/game/rigged.blend")
rig, B = bpy.data.objects["Rig"], body()
import poses
poses.stage()
bpy.context.scene.cycles.samples = 10
bpy.ops.mesh.primitive_plane_add(size=120)
f = bpy.context.active_object
m = bpy.data.materials.new("dirt"); m.use_nodes = True
T = m.node_tree
b = next(n for n in T.nodes if n.type == "BSDF_PRINCIPLED")
tc, mp, ns, rp = [T.nodes.new(k) for k in ("ShaderNodeTexCoord", "ShaderNodeMapping", "ShaderNodeTexNoise", "ShaderNodeValToRGB")]
ns.inputs["Scale"].default_value, ns.inputs["Detail"].default_value = 1.1, 9
rp.color_ramp.elements[0].position, rp.color_ramp.elements[1].position = .42, .62
rp.color_ramp.elements[0].color, rp.color_ramp.elements[1].color = (.010, .009, .008, 1), (.075, .066, .055, 1)
T.links.new(tc.outputs["Object"], mp.inputs[0]); T.links.new(mp.outputs[0], ns.inputs["Vector"]); T.links.new(ns.outputs[0], rp.inputs[0]); T.links.new(rp.outputs[0], b.inputs["Base Color"])
b.inputs["Roughness"].default_value = .9
f.data.materials.append(m)
go, phase, quad = 0.0, 0.0, 0.0
DOWN, STOP, HIT, END = 1.0, 3.2, 3.25, 4.75
os.makedirs(out + "/clip", exist_ok=True)
for i in range(int(END * 24)):
    t = i / 24
    speed = 17 * smooth(DOWN, DOWN + .7, t) * (1 - smooth(STOP - .15, STOP + .1, t))
    quad = smooth(DOWN, DOWN + .45, t) * (1 - smooth(HIT - .05, HIT + .20, t))
    if speed > .2:
        stride = 2.6 + .30 * speed
        phase = (phase + 1 / 24 / min(max(stride / speed, .26), 1.5)) % 1
    go += speed / 24
    if not int(first) <= i < int(last):
        continue
    mp.inputs["Location"].default_value = (0, -go, 0)
    o = dict(speed=speed, phase=phase, quad=quad, time=t * 2, look=(0, 0, 30 * smooth(.25, .5, t) * (1 - smooth(DOWN - .1, DOWN + .1, t))))
    if t > HIT:
        o.update(act="Swing", t=t - HIT)
    put_all(rig, B.pose(**o))
    k = smooth(DOWN - .2, DOWN + .8, t) * (1 - smooth(HIT - .3, HIT + .15, t))
    a = shot(out + "/clip/%04d.png" % i, (.95, -1, .22), (.1, -1.0 * k, 4.3 - 1.7 * k), 11.6 - 2.6 * k, (640, 480), lens=40)
