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
light("studio", 6, 24)
for o in list(bpy.data.objects):                                                    # harder light, so that the skin shows what it has
    if o.type == "LIGHT":
        bpy.data.objects.remove(o)
from mathutils import Vector
bpy.context.scene.world.node_tree.nodes["Background"].inputs[0].default_value = (.035, .037, .042, 1)
for at, size, power, c in (((-6, -8, 14), 2.0, 1500, (1, .95, .88)), ((8, -5, 6), 5, 190, (.75, .85, 1)), ((5, 9, 12), 2.5, 1500, (.72, .84, 1)), ((-9, 6, 8), 2.5, 700, (.8, .88, 1))):
    l = bpy.data.lights.new("l", "AREA"); l.size, l.energy, l.color = size, power, c
    o = bpy.data.objects.new("l", l); o.location = at
    o.rotation_euler = (Vector((0, 0, 6)) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(o)
H = tuple(body.HEAD + (0, 0, -.05))
if kind == "face":
    row = [shot(out + "/_l%d.png" % i, v, H, h, (680, 760)) for i, (v, h) in enumerate((("front", 1.7), ("three2", 1.7), ("front", .75)))]
else:
    row = [shot(out + "/_l%d.png" % i, v, at, h, (560, 900)) for i, (v, at, h) in enumerate((("front", (0, -.1, 4.7), 10), ("three2", (0, -.1, 4.7), 10), ("back", (0, -.1, 4.7), 10), ("three2", (2.25, 0, 2.5), 2.6)))]
kit.save(out + "/look_%s.png" % kind, np.concatenate(row, 1)[..., :3])
