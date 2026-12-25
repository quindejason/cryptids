"""Pictures of the finished model, lying as it was modelled or in one of its moves. show.py OUT NAME [night] view... (a view: side front three three2 top under face mouth nape flipper)"""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import bpy, kit
from mathutils import Vector
from render import light, shot
VIEWS = {"side": ((1, 0, .06), (0, .5, 2.4), 7.6, (1600, 400)), "front": ((0, -1, .12), (0, -4, 2.6), 8.2, (900, 560)), "three": ((.8, -1, .32), (0, -2.0, 2.2), 12.5, (1500, 750)), "three2": ((-.9, -.75, .55), (0, -1, 2.0), 13, (1500, 750)),
         "top": ((.05, -.05, 1), (0, .5, 0), 13, (1500, 700)), "under": ((.6, -.6, -.5), (0, -1.5, 1.6), 13, (1500, 700)), "face": ((.85, -1, .10), (0, -14.6, 5.0), 3.0, (900, 800)), "mouth": ((.35, -1, .05), (0, -14.8, 4.75), 2.4, (800, 800)),
         "nape": ((.8, .9, .5), (0, -13.2, 5.3), 3.6, (900, 800)), "flipper": ((.9, -.7, .8), (3, -1.4, 1.2), 6.5, (900, 700)), "profile": ((1, 0, 0), (0, -14.1, 4.9), 3.0, (900, 700))}
if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    out, name, views = a[0], a[1], a[2:]
    bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
    light("night" if "night" in views else "studio", 2, 20)
    if "night" not in views:                                    # the shared lights are set for something that stands: this one is long
        for at, size, power in (((16, -12, 7), 10, 2600), ((-16, -14, 6), 10, 1500), ((9, -24, 3), 6, 900), ((0, 6, 22), 14, 2600), ((14, 12, 2), 9, 1200)):
            l = bpy.data.lights.new("l", "AREA")
            l.size, l.energy = size, power
            o = bpy.data.objects.new("l", l)
            o.location, o.rotation_euler = at, (Vector((0, -4, 2)) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
            bpy.context.scene.collection.objects.link(o)
    for v in views:
        if v != "night":
            d, at, high, size = VIEWS[v]
            shot(out + "/%s_%s.png" % (name, v), d, at, high, size)
