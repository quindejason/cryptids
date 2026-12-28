# video_close.py -- video out.png "0.4,0.9,1.4" [x0,y0,x1,y1] [tile width] [across]: a part of the picture, large, at the seconds given (from the top left, 0..1).
# For looking closely at what the contact sheet (video_sheet.py) made suspicious. "3:5:0.2" = from 3 to 5, every 0.2. Absolute paths.
import bpy, sys, os, numpy as np
a = sys.argv[sys.argv.index("--") + 1:]; v, out = a[0], a[1]
ts = []
for p in a[2].split(","):
    q = [float(x) for x in p.split(":")]; ts += list(np.arange(*q)) if len(q) == 3 else q
box = [float(x) for x in a[3].split(",")] if len(a) > 3 else [0, 0, 1, 1]; tile = int(a[4]) if len(a) > 4 else 640; across = int(a[5]) if len(a) > 5 else 3
sc = bpy.context.scene; se = sc.sequence_editor_create(); S = se.strips if hasattr(se, "strips") else se.sequences; r = sc.render
sc.view_settings.view_transform = "Standard"; r.fps = 30; m = S.new_movie("m", v, 1, 1, fit_method="ORIGINAL"); W, H = m.elements[0].orig_width, m.elements[0].orig_height
k = min(1.0, tile / ((box[2] - box[0]) * W)) if tile else 1.0; w, h = int(W * k), int(H * k)
m.transform.scale_x = m.transform.scale_y = k; r.resolution_x, r.resolution_y, r.resolution_percentage = w, h, 100; r.image_settings.file_format = "PNG"
x0, x1, y0, y1 = int(box[0] * w), int(box[2] * w), int(box[1] * h), int(box[3] * h); cw, ch = x1 - x0, y1 - y0
rows = -(-len(ts) // across); big = np.zeros((rows * ch, across * cw, 4), np.float32); big[..., 3] = 1
for n, t in enumerate(ts):
    sc.frame_set(1 + int(t * 30)); r.filepath = out[:-4] + "_tmp.png"; bpy.ops.render.render(write_still=True); im = bpy.data.images.load(r.filepath); p = np.array(im.pixels[:], np.float32).reshape(h, w, 4); bpy.data.images.remove(im)
    y = (rows - 1 - n // across) * ch; big[y:y + ch, n % across * cw:(n % across + 1) * cw] = p[h - y1:h - y1 + ch, x0:x0 + cw]
os.remove(out[:-4] + "_tmp.png"); im = bpy.data.images.new("b", across * cw, rows * ch); im.pixels = big.ravel(); im.filepath_raw = out; im.file_format = "PNG"; im.save()
print("CLOSE", len(ts), "pictures", cw, "x", ch)
