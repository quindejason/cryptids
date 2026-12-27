# video_sheet.py -- video out.png [every s] [from s] [to s] [across] [turn]: many pictures of a video on one sheet, left to right then down, and the loudness of every step.
# turn = 1 for a recording made with the camera on its side. The film is finished only after somebody has looked at all of it.
import bpy, sys, os, numpy as np, aud
a = sys.argv[sys.argv.index("--") + 1:]; v, out = a[0], a[1]; g = lambda i, d: float(a[i]) if len(a) > i else d
ev, t0, t1, across, turn = g(2, 1), g(3, 0), g(4, 999), int(g(5, 7)), g(6, 0)
sc = bpy.context.scene; se = sc.sequence_editor_create(); S = se.strips if hasattr(se, "strips") else se.sequences; r = sc.render
sc.view_settings.view_transform = "Standard"; r.fps = 30; m = S.new_movie("m", v, 1, 1, fit_method="ORIGINAL"); W, H = m.elements[0].orig_width, m.elements[0].orig_height
k = 480 / max(W, H); w, h = int(W * k), int(H * k)
if turn: w, h = h, w; m.transform.rotation = -1.5707963268
m.transform.scale_x = m.transform.scale_y = k; r.resolution_x, r.resolution_y, r.resolution_percentage = w, h, 100; r.image_settings.file_format = "PNG"
t1 = min(t1, m.frame_final_duration / 30 - 0.05); ts = list(np.arange(t0, t1, ev)); rows = -(-len(ts) // across); big = np.zeros((rows * h, across * w, 4), np.float32); big[..., 3] = 1
for n, t in enumerate(ts):
    sc.frame_set(1 + int(t * 30)); r.filepath = out[:-4] + "_tmp.png"; bpy.ops.render.render(write_still=True); im = bpy.data.images.load(r.filepath); p = np.array(im.pixels[:], np.float32).reshape(h, w, 4); bpy.data.images.remove(im)
    y = (rows - 1 - n // across) * h; big[y:y + h, n % across * w:(n % across + 1) * w] = p
os.remove(out[:-4] + "_tmp.png"); im = bpy.data.images.new("b", across * w, rows * h); im.pixels = big.ravel(); im.filepath_raw = out; im.file_format = "PNG"; im.save()
s = aud.Sound(v); rate = s.specs[0]; d = s.data(); db = lambda x: 20 * np.log10(max(float(x), 1e-5))
print("SOUND peak %.1f dB, mean %.1f dB" % (db(np.abs(d).max()), db(np.sqrt((d ** 2).mean()))))
print("SOUND " + " ".join("%.1f:%.0f" % (t, db(np.sqrt((d[int(t * rate):int((t + ev) * rate)] ** 2).mean()))) for t in ts))
