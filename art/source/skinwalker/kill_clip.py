"""kill_look.py -- OUT clip [every part parts]: OUT/kill/0000.png, 30 a second, in the game's own time. First as the game's camera sees it (Client/KillCam: from the side, 13.5 studs), then the two faces from near."""
import sys, os
import numpy as np
import bpy
from mathutils import Vector


def main(out, a):
    L = sys.modules["__main__"]
    every, part, parts = [int(v) for v in (list(a) + [1, 0, 1])[:3]] if len(a) > 2 else (int(a[0]) if a else 1, 0, 1)
    rig, B, obs = L.scene(True)
    sc = bpy.context.scene
    for e in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
        try:
            sc.render.engine = e
            break
        except TypeError:
            pass
    sc.eevee.taa_render_samples = 24
    sc.render.resolution_x, sc.render.resolution_y = 1280, 720
    cam = bpy.data.objects.new("c", bpy.data.cameras.new("c"))
    key = bpy.data.objects.new("k", bpy.data.lights.new("k", "AREA"))
    key.data.size, key.data.color = 5, (.86, .92, 1)
    for ob in (cam, key):
        sc.collection.objects.link(ob)
    sc.camera, cam.data.type, cam.data.sensor_fit, cam.data.angle = cam, "PERSP", "VERTICAL", np.radians(62)
    aim = lambda ob, at, to: (setattr(ob, "location", at), setattr(ob, "rotation_euler", (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler()))
    c = L.pace()
    FPS, last = 30, c[-1] - .35                                                  # by then the copy has got up: that part the game shows
    n = int(last * FPS)
    os.makedirs(out + "/kill", exist_ok=True)
    print("SECONDS %.2f in the game" % c[-1])
    for f in range(2 * n):
        if f % every or (f // every) % parts != part:
            continue
        w, real = f // n, (f % n) / FPS
        t = float(np.interp(real, c, np.arange(len(c)) * .01))
        L.put_all(rig, B.pose(kill=t, time=real))
        M = L.place(obs, t)
        h = M["Head"][:3, 3]
        low = L.sm(1.5, 1.95, t)
        mid = Vector((-h[0] * .4, 1.7 * -1 + 0, 5.6 - 2.0 * low))
        yaw = np.radians((float(os.environ.get("YAW1", "84")) + 9 * real) if w == 0 else (float(os.environ.get("YAW2", "106")) + 4 * real))     # degrees from behind him
        far, pitch = (9.6, .16) if w == 0 else (6.2 + 1.6 * low, .06)
        if w:                                                                   # near: the two faces, and down with them
            mid = Vector((-h[0] * .5, -1.9, 4.72 + 3.4 - 3.9 * low - 1.6 * (1 - L.sm(.28, .62, t))))
        d = Vector((-np.sin(yaw) * np.cos(pitch), np.cos(yaw) * np.cos(pitch), np.sin(pitch)))
        aim(cam, mid + d * far, mid)
        side = Vector((d.y, -d.x, 0)).normalized()
        aim(key, mid + d * 9 + side * 6 + Vector((0, 0, 5)), mid)
        key.data.energy = 1700
        sc.render.filepath = out + "/kill/%04d.png" % f
        bpy.ops.render.render(write_still=True)
    print("frames", 2 * n)
