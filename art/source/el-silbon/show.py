"""Pictures of the finished, rigged model. show.py OUT PICTURE views... ; 'sheet' puts Brady's sheet beside each, 'night' lights it like the game,
and do=walk:9,phase:.3 (as in act.py) poses him; without it he stands and holds the sack."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy
from mathutils import Vector
from build import SHEETS


def paint(out):
    for sheet, names in SHEETS.items():
        m = bpy.data.materials.new(sheet)
        m.use_nodes = True
        T = m.node_tree
        p = next(n for n in T.nodes if n.type == "BSDF_PRINCIPLED")
        for k, sock, data in (("color", "Base Color", False), ("rough", "Roughness", True), ("normal", "Normal", True)):
            t = T.nodes.new("ShaderNodeTexImage")
            t.image = bpy.data.images.load(out + "/%s_%s.png" % (sheet, k))
            if data:
                t.image.colorspace_settings.name = "Non-Color"
            if k == "normal":
                q = T.nodes.new("ShaderNodeNormalMap")
                T.links.new(t.outputs[0], q.inputs["Color"])
                T.links.new(q.outputs[0], p.inputs[sock])
            else:
                T.links.new(t.outputs[0], p.inputs[sock])
        p.inputs["Specular IOR Level"].default_value = .35
        for n in names:
            o = bpy.data.objects[n]
            o.data.materials.clear()
            o.data.materials.append(m)


def light(kind="studio"):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = 24
    sc.cycles.use_denoising = True
    sc.view_settings.view_transform = "Standard"
    w = sc.world = bpy.data.worlds.new("w")
    w.use_nodes = True
    b = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    b.inputs[0].default_value = (.10, .10, .10, 1) if kind == "studio" else (.004, .006, .010, 1)
    b.inputs[1].default_value = 1.0
    for at, size, power, c in (((-6, -9, 15), 7, 1500, (1, .97, .93)), ((9, -7, 9), 8, 500, (.85, .92, 1)), ((0, 11, 13), 7, 1100, (.9, .95, 1)), ((-11, 2, 9), 7, 700, (1, .97, .93))) if kind == "studio" else (((-5, 9, 15), 5, 1500, (.55, .70, 1)), ((5, -9, 4), 4, 130, (1, .62, .32))):
        l = bpy.data.lights.new("l", "AREA")
        l.size, l.energy, l.color = size, power, c
        o = bpy.data.objects.new("l", l)
        o.location = at
        o.rotation_euler = (Vector((0, 0, 6)) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
        sc.collection.objects.link(o)


def shot(path, view, at=(0, 0, 5.41), high=1024 / 90.2, size=(440, 900), lens=None):
    sc = bpy.context.scene
    cam = bpy.data.objects.get("Cam")
    if not cam:
        cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
        sc.collection.objects.link(cam)
    d = Vector({"front": (0, -1, 0), "back": (0, 1, 0), "right": (-1, 0, 0), "left": (1, 0, 0), "three": (-.75, -1, .12), "three2": (.75, -1, .12), "low": (.35, -1, -.32), "rear": (-.6, 1, .15), "top": (0, -.02, 1)}.get(view, view)).normalized()
    if lens:
        cam.data.type, cam.data.lens = "PERSP", lens
        dist = high * lens / 36 * max(size) / size[1]
    else:
        cam.data.type, cam.data.ortho_scale, dist = "ORTHO", high * max(1, size[0] / size[1]), 40
    cam.location = Vector(at) + d * dist
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    sc.camera = cam
    sc.render.resolution_x, sc.render.resolution_y = size
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
    return kit.load(path)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    out, name, views = a[0], a[1], a[2:]
    bpy.ops.wm.open_mainfile(filepath=out + "/rigged.blend")
    from act import body, put_all, read
    B = body()
    do = [v[3:] for v in views if v.startswith("do=")] or ["walk:0"]
    put_all(bpy.data.objects["Rig"], B.pose(**read(do[0])))
    light("night" if "night" in views else "studio")
    pics = []
    sheet = kit.load(os.path.join(HERE, "../../our-four/el-silbon-sheet.png"))[:, :, :3] if "sheet" in views else None
    for v in views:
        if v in ("sheet", "night"):
            continue
        if v.startswith("do="):
            put_all(bpy.data.objects["Rig"], B.pose(**read(v[3:])))
            continue
        if v == "face":
            pics.append(shot(out + "/_%s.png" % name, "low", (0, -.9, 9.75), 3.4, (900, 900)))
            continue
        if v == "hand":
            pics.append(shot(out + "/_%s.png" % name, "three2", (1.1, -.2, 5.9), 3.6, (600, 900)))
            continue
        if sheet is not None and v in ("front", "right", "back"):
            mid = {"front": 302, "right": 750, "back": 1228}[v]
            c = sheet[:, mid - 250:mid + 250]
            yy, xx = np.linspace(0, 1022, 900).astype(int), np.linspace(0, 499, 440).astype(int)
            pics.append(c[yy][:, xx])
        pics.append(shot(out + "/_%s.png" % name, v))
    kit.side_by_side(out + "/%s.png" % name, pics)
