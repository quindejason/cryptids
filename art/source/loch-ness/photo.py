"""The photographer's last picture: a shot of the monster in the pose Tower, made ready for tools/old_photo.py.
blender -b --factory-startup -P photo.py -- shot.jpg out.png x0 y0 x1 y1        the part of the shot to keep, about 3:2"""
import bpy, sys, numpy as np
a = sys.argv[sys.argv.index("--") + 1:]
im = bpy.data.images.load(a[0]); W, H = im.size
p = np.empty(W * H * 4, "f"); im.pixels.foreach_get(p); p = p.reshape(H, W, 4)[::-1, :, :3]
x0, y0, x1, y1 = map(int, a[2:6]); p = p[y0:y1, x0:x1].copy()
p = np.repeat(np.repeat(p, 2, 0), 2, 1)
blue = np.clip((p[..., 2] - p[..., 0]) * 6 - .1, 0, 1)    # the sky is blue and the skin is not: a flash does not reach the sky
p *= (1 - .84 * blue)[..., None]
Y = np.linspace(0, 1, p.shape[0])[:, None, None]
p *= 1.15 - .6 * Y                                        # its light falls off down the neck
# he fell over backwards when he took it: drawn out a little
p = sum(np.roll(np.roll(p, -int(i * .5), 0), -i, 1) for i in range(0, 13, 2)) / 7 * .6 + p * .4
o = np.ones((*p.shape[:2], 4), "f"); o[..., :3] = np.clip(p, 0, 1)
out = bpy.data.images.new("o", p.shape[1], p.shape[0]); out.pixels.foreach_set(o[::-1].ravel()); out.filepath_raw = a[1]; out.file_format = "PNG"; out.save()
