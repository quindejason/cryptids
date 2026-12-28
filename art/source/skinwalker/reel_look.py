"""The end picture of the roller, seen as the roller's camera sees it (Cinema/Reel, after REVEAL). reel_look.py -- OUT NAME k shot shot ...   k = 0 as it stops, 1 at the cut.
The grey band is where the name stands. Whatever matters has to be above it."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import bpy, kit
from mathutils import Vector
from pose import body, put_all, read
from render import light, shot
out, name, k, shots = (lambda a: (a[0], a[1], float(a[2]), a[3:]))(sys.argv[sys.argv.index("--") + 1:])
bpy.ops.wm.open_mainfile(filepath=out + "/game/rigged.blend")
rig, B = bpy.data.objects["Rig"], body()
light("studio", 4, 6)
top = bpy.data.lights.new("top", "SPOT"); top.energy, top.spot_size, top.shadow_soft_size = 2600, 1.1, .3
o = bpy.data.objects.new("top", top); o.location = (0, -3, 17); o.rotation_euler = (Vector((0, 0, 6)) - o.location).to_track_quat("-Z", "Y").to_euler()
bpy.context.collection.objects.link(o)
mix = lambda a, b: a + (b - a) * k
HEAD = 8.4                                       # what the reel takes when a body doesn't say
pics = []
for q in shots:
    put_all(rig, B.pose(**read(q)))
    eye, aim = Vector((0, -mix(19, 13.5), mix(3.6, HEAD - 1.6))), Vector((0, 0, mix(HEAD - 3.1, HEAD - 1.1)))
    p = shot(out + "/_r.png", tuple(eye - aim), tuple(aim), mix(9.4, 7), (760, 428), lens=(eye - aim).length * 36 * 428 / 760 / mix(9.4, 7))[..., :3].copy()
    p[int(428 * .60):int(428 * .60) + 2] = .5
    pics.append(p)
kit.save(out + "/reel_%s.png" % name, np.concatenate(pics, 1))
