"""Pictures of the painted model before it has bones. look.py OUT studio | night"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, spec
from render import paint, light, shot
out, kind = sys.argv[sys.argv.index("--") + 1:][:2]
bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
paint(out, spec.SHEETS)
for n in ("LeftArm", "LeftLeg"):
    kit.mirror(bpy.data.objects[n], n.replace("Left", "Right"))
light(kind, 4, 16)
row = [shot(out + "/_%s_%s.png" % (kind, v), v, (0, -.3, 3.75), 8.0, (560, 760)) for v in ("front", "three2", "left", "rear")]
kit.save(out + "/look_%s.png" % kind, np.concatenate(row, 1)[..., :3])
row = [shot(out + "/_%s_%s.png" % (kind, v), *spec.CLOSE[v][:3], (640, 640)) for v in ("face", "hand", "nape", "chest")]
kit.save(out + "/look_%s_close.png" % kind, np.concatenate(row, 1)[..., :3])
