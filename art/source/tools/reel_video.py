# reel_video.py -- spec.json : a gameplay video out of pieces of recordings, each with a line of text. Runs in Blender without a window.
# spec = { out, w, h, kbit, parts = [[video, from s, to s, "text" or ""]] }, 30 frames a second
import bpy, sys, json
sp = json.load(open(sys.argv[sys.argv.index("--") + 1])); X = 5
sc = bpy.context.scene; se = sc.sequence_editor_create(); S = se.strips if hasattr(se, "strips") else se.sequences; r = sc.render
r.fps = 30; r.resolution_x, r.resolution_y, r.resolution_percentage = sp["w"], sp["h"], 100; sc.view_settings.view_transform = "Standard"
def key(s, k, f, v): setattr(s, k, v); s.keyframe_insert(k, frame=f)
at = 1; N = len(sp["parts"])
for n, (v, a, b, say) in enumerate(sp["parts"]):
    a, b = int(a * 30), int(b * 30)
    m = S.new_movie("m%d" % n, v, 1 + n % 2, at - a, fit_method="ORIGINAL"); L = min(b, int(m.frame_final_duration)) - a
    m.frame_offset_start = a; m.frame_final_end = at + L; W, H = m.elements[0].orig_width, m.elements[0].orig_height
    m.transform.scale_x = m.transform.scale_y = max(sp["w"] / W, sp["h"] / H)
    s = S.new_sound("s%d" % n, v, 10 + n % 2, at - a); s.frame_offset_start = a; s.frame_final_end = at + L
    key(s, "volume", at, 0); key(s, "volume", at + X, 1); key(s, "volume", at + L - X, 1); key(s, "volume", at + L - 1, 0)
    if say:
        FONT = bpy.data.fonts.load("C:/Windows/Fonts/georgia.ttf", check_existing=True)
        k = dict(name="t%d" % n, type="TEXT", channel=20 + n % 2, frame_start=at)
        try: t = S.new_effect(length=min(L, 105), **k)
        except TypeError: t = S.new_effect(frame_end=at + min(L, 105), **k)
        t.font = FONT; t.text, t.font_size, t.location = say, sp["h"] * 0.042, (0.5, 0.94); t.color = (0.93, 0.9, 0.82, 1); t.use_shadow = True; t.use_box = True; t.box_color = (0, 0, 0, 0.55); t.box_margin = 0.012
        for q, w in (("anchor_x", "CENTER"), ("align_x", "CENTER"), ("alignment_x", "CENTER")):
            if hasattr(t, q): setattr(t, q, w)
    at += L
sc.frame_start, sc.frame_end = 1, at - 1; i = r.image_settings
if hasattr(i, "media_type"): i.media_type = "VIDEO"
i.file_format = "FFMPEG"; f = r.ffmpeg; f.format, f.codec, f.constant_rate_factor, f.ffmpeg_preset = "MPEG4", "H264", "NONE", "GOOD"
f.video_bitrate, f.maxrate, f.minrate, f.buffersize, f.gopsize = sp["kbit"], int(sp["kbit"] * 1.5), 0, sp["kbit"] * 2, 30; f.audio_codec, f.audio_bitrate, f.audio_mixrate = "AAC", 192, 48000
r.filepath = sp["out"]; bpy.ops.render.render(animation=True)
print("FINAL %.2f s" % ((at - 1) / 30))
