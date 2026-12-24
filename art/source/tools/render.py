"""Pictures of a painted creature: materials from its texture sheets, lights, a camera."""
import os
import numpy as np
import bpy
import kit
from mathutils import Vector


def material(out, sheet, alpha=False):
    m = bpy.data.materials.new(sheet)
    m.use_nodes = True
    T = m.node_tree
    p = next(n for n in T.nodes if n.type == "BSDF_PRINCIPLED")
    maps = [("color", "Base Color", False), ("rough", "Roughness", True), ("normal", "Normal", True)]
    if os.path.exists(out + "/%s_metal.png" % sheet):
        maps.append(("metal", "Metallic", True))
    for k, sock, data in maps:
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
        if k == "color" and alpha:
            T.links.new(t.outputs[1], p.inputs["Alpha"])
    p.inputs["Specular IOR Level"].default_value = .35
    if alpha:
        m.use_backface_culling = False
        try:
            m.surface_render_method = "DITHERED"
        except (AttributeError, TypeError):
            pass
    return m


def paint(out, sheets):
    for sheet, names in sheets.items():
        m = material(out, sheet)
        for n in names:
            o = bpy.data.objects[n]
            o.data.materials.clear()
            o.data.materials.append(m)


def light(kind="studio", mid=6, samples=24):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = samples
    sc.cycles.use_denoising = True
    sc.cycles.transparent_max_bounces = 24
    sc.view_settings.view_transform = "Standard"
    w = sc.world = bpy.data.worlds.new("w")
    w.use_nodes = True
    b = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    b.inputs[0].default_value = (.10, .10, .10, 1) if kind == "studio" else (.004, .006, .010, 1)
    b.inputs[1].default_value = 1.0
    day = (((-6, -9, 15), 7, 1500, (1, .97, .93)), ((9, -7, 9), 8, 500, (.85, .92, 1)), ((0, 11, 13), 7, 1100, (.9, .95, 1)), ((-11, 2, 9), 7, 700, (1, .97, .93)))
    night = (((-5, 9, 15), 5, 1500, (.55, .70, 1)), ((5, -9, 4), 4, 130, (1, .62, .32)))
    for at, size, power, c in day if kind == "studio" else night:
        l = bpy.data.lights.new("l", "AREA")
        l.size, l.energy, l.color = size, power, c
        o = bpy.data.objects.new("l", l)
        o.location = at
        o.rotation_euler = (Vector((0, 0, mid)) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
        sc.collection.objects.link(o)


VIEWS = {"front": (0, -1, 0), "back": (0, 1, 0), "right": (-1, 0, 0), "left": (1, 0, 0), "three": (-.75, -1, .12), "three2": (.75, -1, .12), "low": (.35, -1, -.32), "rear": (-.6, 1, .15)}


def shot(path, view, at, high, size=(440, 900), lens=None):
    sc = bpy.context.scene
    cam = bpy.data.objects.get("Cam")
    if not cam:
        cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
        sc.collection.objects.link(cam)
    d = Vector(VIEWS.get(view, view)).normalized()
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
