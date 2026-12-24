"""Pictures of the finished model. show.py CREATURE OUT PICTURE views... : front left back three three2 low rear, and the close-ups named in its spec.py; 'sheet' puts Brady's sheet beside
each of the first three, 'night' lights it like the game, do=walk:9,phase:.3 poses it (see pose.py)."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ARGS = sys.argv[sys.argv.index("--") + 1:]
sys.path[:0] = [HERE, os.path.join(HERE, "..", ARGS[0])]
import kit, bpy, spec
from render import light, shot
WIDE, TALL = getattr(spec, "WIDE", 215), getattr(spec, "SHEET", 1024)       # half the width of one view, and the height of the sheet, in its pixels

if __name__ == "__main__":
    out, name, views = ARGS[1], ARGS[2], ARGS[3:]
    bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
    for n in [v[4:] for v in views if v.startswith("off=")]:
        for o in bpy.data.objects:
            if n in o.name:
                o.hide_render = True
    light("night" if "night" in views else "studio", 6)
    pics = []
    sheet = kit.load(os.path.join(HERE, "../../our-four/" + spec.PICTURE))[:, :, :3] if "sheet" in views else None
    for v in views:
        if v in ("sheet", "night") or v.startswith("off="):
            continue
        if v.startswith("do="):
            from pose import body, put_all, read
            put_all(bpy.data.objects["Rig"], body().pose(**read(v[3:])))
            continue
        if v in spec.CLOSE:
            w, at, high, size = spec.CLOSE[v]
            pics.append(shot(out + "/_%s.png" % name, w, at, high, size))
            continue
        if sheet is not None and v in spec.MID:
            c = sheet[:, max(0, spec.MID[v] - WIDE):spec.MID[v] + WIDE]
            yy, xx = np.linspace(0, sheet.shape[0] - 1, 900).astype(int), np.linspace(0, c.shape[1] - 1, int(c.shape[1] * 900 / sheet.shape[0])).astype(int)
            pics.append(c[yy][:, xx])
        h = TALL / spec.S
        pics.append(shot(out + "/_%s.png" % name, v, (0, 0, h / 2 - (TALL - spec.BASE) / spec.S), h, (int(2 * WIDE * 900 / TALL), 900)))
    kit.side_by_side(out + "/%s.png" % name, pics)
