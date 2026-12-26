# dark.py -- video from to [from to ...] : brightness of the frames, to find where a cut lies
import bpy, sys, os, numpy as np
a = sys.argv[sys.argv.index("--") + 1:]; v = a[0]; q = [float(x) for x in a[1:]]; F = 30
sc = bpy.context.scene; se = sc.sequence_editor_create(); S = se.strips if hasattr(se, "strips") else se.sequences; r = sc.render; r.fps = F
r.resolution_x, r.resolution_y, r.resolution_percentage = 160, 92, 100
m = S.new_movie("v", v, 1, 1, fit_method="FIT"); r.image_settings.file_format = "PNG"; import tempfile; p = tempfile.gettempdir().replace("\\", "/") + "/_d%d.png" % os.getpid()
o = []; T = int(m.frame_final_duration)
for t0, t1 in zip(q[::2], q[1::2]):
    o.append("|"); last = None
    for f in range(int(t0 * F), min(T, int(t1 * F))):
        sc.frame_set(1 + f); r.filepath = p; bpy.ops.render.render(write_still=True); im = bpy.data.images.load(p, check_existing=False); x = np.empty(len(im.pixels), "f"); im.pixels.foreach_get(x); b = round(float(x.reshape(-1, 4)[:, :3].mean() * 255)); bpy.data.images.remove(im)
        if b != last: o.append("%d:%d" % (f, b)); last = b
os.remove(p); print("DARK", os.path.basename(v), T, " ".join(o))
