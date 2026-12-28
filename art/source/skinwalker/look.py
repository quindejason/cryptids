"""Pictures of the painted model before it has bones. look.py -- OUT face | full"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, spec, body
from render import paint, light, shot
out, kind = sys.argv[sys.argv.index("--") + 1:][:2]
bpy.ops.wm.open_mainfile(filepath=out + "/low.blend")
paint(out, spec.SHEETS)
kit.mirror(bpy.data.objects["Body"], "Right")
light("studio", 6, 20)
H = tuple(body.HEAD + (0, 0, -.05))
if kind == "face":
    row = [shot(out + "/_l%d.png" % i, v, H, h, (680, 760)) for i, (v, h) in enumerate((("front", 1.7), ("three2", 1.7), ("front", .75)))]
else:
    row = [shot(out + "/_l%d.png" % i, v, at, h, (560, 900)) for i, (v, at, h) in enumerate((("front", (0, -.1, 4.7), 10), ("three2", (0, -.1, 4.7), 10), ("back", (0, -.1, 4.7), 10), ("three2", (2.25, 0, 2.5), 2.6)))]
kit.save(out + "/look_%s.png" % kind, np.concatenate(row, 1)[..., :3])
