"""Blender side of the workshop: meshes from fields, clean-up, unwrapping, baking and quick looks."""
import math, os, sys
import bpy, bmesh
import numpy as np
from mathutils import Matrix, Vector


def fresh():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def mesh_from(name, points, faces, smooth=True):
    me = bpy.data.meshes.new(name)
    me.from_pydata([], [], [])
    faces = np.asarray(faces)
    points = np.asarray(points, np.float32)
    me.vertices.add(len(points))
    me.vertices.foreach_set("co", points.ravel())
    n = faces.shape[1]
    me.loops.add(faces.size)
    me.loops.foreach_set("vertex_index", faces.astype(np.int32).ravel())
    me.polygons.add(len(faces))
    me.polygons.foreach_set("loop_start", np.arange(0, faces.size, n, dtype=np.int32))
    me.update(calc_edges=True)
    me.validate()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    if smooth:
        me.shade_smooth()
    return ob


def from_field(name, field, flip=False):
    p, q = field.polygons()
    ob = mesh_from(name, p, q[:, ::-1] if flip else q)
    return ob


def coords(ob):
    a = np.empty(len(ob.data.vertices) * 3, np.float32)
    ob.data.vertices.foreach_get("co", a)
    return a.reshape(-1, 3)


def normals(ob):
    a = np.empty(len(ob.data.vertices) * 3, np.float32)
    ob.data.vertices.foreach_get("normal", a)
    return a.reshape(-1, 3)


def set_coords(ob, a):
    ob.data.vertices.foreach_set("co", np.asarray(a, np.float32).ravel())
    ob.data.update()


def push(ob, amount):
    """Moves every corner along its normal."""
    set_coords(ob, coords(ob) + normals(ob) * np.asarray(amount, np.float32)[:, None])


def only(ob):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob


def apply(ob, kind, **o):
    only(ob)
    m = ob.modifiers.new("m", kind)
    for k, v in o.items():
        setattr(m, k, v)
    bpy.ops.object.modifier_apply(modifier=m.name)
    return ob


SPARE = .8


def tris(ob):
    ob.data.calc_loop_triangles()
    return len(ob.data.loop_triangles)


def reduce(ob, to, spare=None):
    """spare: a number for every vertex, 1 where its triangles are to stay (a small face on a large body)"""
    n = tris(ob)
    if n > to:
        more = {}
        if spare is not None:
            g = ob.vertex_groups.new(name="spare")
            for k in range(1, 11):
                g.add(np.flatnonzero(np.round(10 - 9 * spare) == k).tolist(), k / 10, "REPLACE")
            more = dict(vertex_group="spare", vertex_group_factor=SPARE)
        apply(ob, "DECIMATE", ratio=to / n, **more)
        ob.vertex_groups.clear()
    return ob


def copy(ob, name):
    c = ob.copy()
    c.data = ob.data.copy()
    c.name = name
    c.data.name = name
    bpy.context.scene.collection.objects.link(c)
    return c


def join(name, obs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in obs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.object.join()
    obs[0].name = name
    obs[0].data.name = name
    return obs[0]


def mirror(ob, name):
    c = copy(ob, name)
    a = coords(c)
    a[:, 0] *= -1
    set_coords(c, a)
    c.data.flip_normals()
    return c


def drop(ob, keep):
    """Deletes every face whose middle fails keep(points) -> mask."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    mid = np.array([f.calc_center_median()[:] for f in bm.faces])
    ok = keep(mid)
    bmesh.ops.delete(bm, geom=[f for f, k in zip(bm.faces, ok) if not k], context="FACES")
    bm.to_mesh(ob.data)
    bm.free()
    return ob


# ---------------------------------------------------------------- quick looks
def look(path, size=(1100, 1000), at=(0, 0, 5.5), high=11.6, view="front", matcap=None, color="MATERIAL"):
    """A plain clay picture without perspective."""
    sc = bpy.context.scene
    cam = bpy.data.objects.get("LookCam")
    if not cam:
        cam = bpy.data.objects.new("LookCam", bpy.data.cameras.new("LookCam"))
        sc.collection.objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = high * max(1.0, size[0] / size[1])
    cam.data.clip_end = 500
    d = {"front": (0, -1, 0), "back": (0, 1, 0), "right": (-1, 0, 0), "left": (1, 0, 0), "three": (-0.7, -1, 0.15), "three2": (0.7, -1, 0.15), "top": (0, -0.01, 1), "under": (0.2, -1, -0.5)}.get(view, view)
    d = Vector(d).normalized()
    cam.location = Vector(at) + d * 60
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    sc.camera = cam
    sc.render.engine = "BLENDER_WORKBENCH"
    s = sc.display.shading
    s.light = "STUDIO"
    s.color_type = color
    s.show_cavity = True
    s.cavity_type = "BOTH"
    s.curvature_ridge_factor, s.curvature_valley_factor = 1.0, 1.2
    s.show_shadows = False
    sc.render.resolution_x, sc.render.resolution_y = size
    sc.render.film_transparent = False
    sc.view_settings.view_transform = "Standard"
    sc.render.filepath = path
    sc.render.image_settings.file_format = "PNG"
    bpy.ops.render.render(write_still=True)


def load(path):
    """A picture as rows from top to bottom, 0-1, as stored (sRGB)."""
    import OpenImageIO as oiio
    i = oiio.ImageInput.open(path)
    a = i.read_image("float")
    i.close()
    return np.asarray(a, np.float32)


def save(path, a):
    import OpenImageIO as oiio
    a = np.clip(a, 0, 1)
    if a.ndim == 2:
        a = a[:, :, None]
    a8 = (a * 255 + 0.5).astype(np.uint8)
    o = oiio.ImageOutput.create(path)
    spec = oiio.ImageSpec(a8.shape[1], a8.shape[0], a8.shape[2], "uint8")
    spec.attribute("oiio:UnassociatedAlpha", 1)         # or it divides the colour by the alpha, and every half clear edge turns white
    o.open(path, spec)
    o.write_image(a8)
    o.close()


def side_by_side(path, pics):
    h = min(p.shape[0] for p in pics)
    save(path, np.concatenate([p[:h, :, :3] for p in pics], axis=1))


def keep(ob, path):
    """Stores a mesh so that the slow sculpting runs only once."""
    n = len(ob.data.loops)
    li, ls = np.empty(n, np.int32), np.empty(len(ob.data.polygons), np.int32)
    ob.data.loops.foreach_get("vertex_index", li)
    ob.data.polygons.foreach_get("loop_start", ls)
    np.savez(path, co=coords(ob), li=li, ls=ls)


def recall(name, path):
    d = np.load(path)
    me = bpy.data.meshes.new(name)
    me.vertices.add(len(d["co"]))
    me.vertices.foreach_set("co", d["co"].ravel())
    me.loops.add(len(d["li"]))
    me.loops.foreach_set("vertex_index", d["li"])
    me.polygons.add(len(d["ls"]))
    me.polygons.foreach_set("loop_start", d["ls"])
    me.update(calc_edges=True)
    me.shade_smooth()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob
