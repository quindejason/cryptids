# album_frames.py -- video outfolder [hold s] [wide px] : one picture for every shot of a tour made with DevTools/Album (method/polish-pass.md).
# The tour shows one white frame, then holds every shot for `hold` seconds: shot i is taken in the middle of its time. Prints where the white was.
#   blender -b --factory-startup -P album_frames.py -- take.mp4 out/bigfoot 1 1280
import bpy, sys, os, numpy as np, tempfile
a = sys.argv[sys.argv.index("--") + 1:]; v, out = a[0], a[1]; hold = float(a[2]) if len(a) > 2 else 1.0; wide = int(a[3]) if len(a) > 3 else 1280; F = 30
os.makedirs(out, exist_ok=True)
sc = bpy.context.scene; se = sc.sequence_editor_create(); S = se.strips if hasattr(se, "strips") else se.sequences; r = sc.render
sc.view_settings.view_transform = "Standard"; r.fps = F; m = S.new_movie("m", v, 1, 1, fit_method="ORIGINAL"); W, H = m.elements[0].orig_width, m.elements[0].orig_height
T = int(m.frame_final_duration); tmp = tempfile.gettempdir().replace("\\", "/") + "/_album%d.png" % os.getpid()


def frame(f, w, h, path, kind):
    k = w / W; m.transform.scale_x = m.transform.scale_y = k
    r.resolution_x, r.resolution_y, r.resolution_percentage = w, h, 100; r.image_settings.file_format = kind
    if kind == "JPEG":
        r.image_settings.quality = 88
    sc.frame_set(1 + f); r.filepath = path; bpy.ops.render.render(write_still=True)


white = None                                    # the last nearly white frame in the first eight seconds
for f in range(0, min(T, 8 * F)):
    frame(f, 160, int(160 * H / W), tmp, "PNG")
    im = bpy.data.images.load(tmp, check_existing=False); x = np.empty(len(im.pixels), "f"); im.pixels.foreach_get(x); bpy.data.images.remove(im)
    x = x.reshape(-1, 4)[:, :3]
    if x.mean() > 0.8 and x.std() < 0.06:     # white and the same all over: snow is bright too, but never even
        white = f
    elif white is not None:
        break
if white is None:
    print("ALBUM no white frame found: was the tour started before the recording?"); sys.exit(1)
start = white + 1 + int(0.05 * F)               # the first shot begins 0.05 s after the white ends
n = int((T - start) / (hold * F))
for i in range(n):
    frame(start + int((i + 0.5) * hold * F), wide, int(wide * H / W), os.path.join(out, "%02d.jpg" % (i + 1)), "JPEG")
if os.path.exists(tmp):
    os.remove(tmp)
print("ALBUM white ends at %.2f s, %d shots of %.2f s, %d x %d, in %s" % ((white + 1) / F, n, hold, wide, int(wide * H / W), out))
