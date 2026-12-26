"""Pictures of the finished model with its hair, in good light and at night with a flashlight on it. haired.py OUT"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, spec
from pose import body, put_all, read
from render import light, shot
out, kind = sys.argv[sys.argv.index("--") + 1:][:2]
bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
light(kind, 4, 16)
if kind == "night":                                              # somebody shines a flashlight at it
    t = bpy.data.objects.new("t", bpy.data.lights.new("t", "SPOT"))
    t.data.energy, t.data.spot_size, t.data.spot_blend, t.location, t.rotation_euler = 2600, .62, .8, (1.6, -14, 4.6), (1.62, 0, .11)
    bpy.context.scene.collection.objects.link(t)
rig, B = bpy.data.objects["Rig"], body()
put_all(rig, B.pose(speed=0))
row = [shot(out + "/_h%s_%s.png" % (kind, v), v, (0, -.3, 3.75), 8.0, (560, 760)) for v in ("front", "three2", "left", "rear")]
kit.save(out + "/hair_%s.png" % kind, np.concatenate(row, 1)[..., :3])
row = [shot(out + "/_h%s_%s.png" % (kind, v), *spec.CLOSE[v][:2], 2.6, (750, 750)) for v in ("face", "nape")]
put_all(rig, B.pose(act="Crack", t=1.5))
row.append(shot(out + "/_h%s_c.png" % kind, "front", (0, -1.6, 6.6), 5.2, (750, 750)))
kit.save(out + "/hair_%s_close.png" % kind, np.concatenate(row, 1)[..., :3])
