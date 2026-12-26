# film_video.py -- spec.json : one finished video out of several recordings of the same film. Joins lie in the black between two shots.
# spec = { out, w, h, kbit, vertical (the camera lay on its side), parts = [[video, first frame, last frame]] , still = [seconds] (pictures only) }, 30 frames a second
import bpy, sys, json
sp = json.load(open(sys.argv[sys.argv.index("--") + 1])); X = 5
sc = bpy.context.scene; se = sc.sequence_editor_create(); S = se.strips if hasattr(se, "strips") else se.sequences; r = sc.render
r.fps = 30; r.resolution_x, r.resolution_y, r.resolution_percentage = sp["w"], sp["h"], 100; sc.view_settings.view_transform = "Standard"
def key(s, k, f, v): setattr(s, k, v); s.keyframe_insert(k, frame=f)
at = 1; N = len(sp["parts"])
for n, (v, a, b) in enumerate(sp["parts"]):
    m = S.new_movie("m%d" % n, v, 1 + n, at - a, fit_method="ORIGINAL"); L = min(b, int(m.frame_final_duration)) - a
    m.frame_offset_start = a; m.frame_final_end = at + L; W, H = m.elements[0].orig_width, m.elements[0].orig_height; t = m.transform
    if sp.get("vertical"): t.rotation = -1.5707963268; t.scale_x = t.scale_y = max(sp["h"] / W, sp["w"] / H)
    else: t.scale_x = t.scale_y = max(sp["w"] / W, sp["h"] / H)
    last = n == N - 1; s = S.new_sound("s%d" % n, v, 20 + n, at - a); s.frame_offset_start = a; s.frame_final_end = at + L + (0 if last else X)
    key(s, "volume", at, 0); key(s, "volume", at + X, 1)
    if last:
        key(s, "volume", at + L - 24, 1); key(s, "volume", at + L - 1, 0); m.blend_type = "ALPHA_OVER"; key(m, "blend_alpha", at + L - 14, 1); key(m, "blend_alpha", at + L - 1, 0)
    else: key(s, "volume", at + L, 1); key(s, "volume", at + L + X, 0)
    print("PART", n, "starts at %.2f s" % ((at - 1) / 30)); at += L
sc.frame_start, sc.frame_end = 1, at - 1; i = r.image_settings
if sp.get("still"):
    i.file_format = "PNG"
    for x in sp["still"]: sc.frame_set(1 + int(x * 30)); r.filepath = sp["out"][:-4] + "_%05.1f.png" % x; bpy.ops.render.render(write_still=True)
else:
    if hasattr(i, "media_type"): i.media_type = "VIDEO"
    i.file_format = "FFMPEG"; f = r.ffmpeg; f.format, f.codec, f.constant_rate_factor, f.ffmpeg_preset = "MPEG4", "H264", "NONE", "GOOD"
    f.video_bitrate, f.maxrate, f.minrate, f.buffersize, f.gopsize = sp["kbit"], int(sp["kbit"] * 1.5), 0, sp["kbit"] * 2, 30; f.audio_codec, f.audio_bitrate, f.audio_mixrate = "AAC", 256, 48000
    r.filepath = sp["out"]; bpy.ops.render.render(animation=True)
print("FINAL %.2f s" % ((at - 1) / 30))
