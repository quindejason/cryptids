# film_video.py -- spec.json : one finished video out of several recordings of the same film. Joins lie in the black between two shots.
# spec = { out, w, h, kbit, vertical (the camera lay on its side), parts = [[video, first frame, last frame]], still = [seconds] (pictures only) }, 30 frames a second
# also: hold = [upright picture, frames] stands at the end while the sound goes on.  fade = frames to black at the very end (14).
#       words = [[from s, to s, "text", how high 0..1, size 0..1]] white with a black edge, as people write on a TikTok. Leave it out for the clean version
import bpy, sys, json
sp = json.load(open(sys.argv[sys.argv.index("--") + 1])); X = 5
sc = bpy.context.scene; se = sc.sequence_editor_create(); S = se.strips if hasattr(se, "strips") else se.sequences; r = sc.render
r.fps = 30; r.resolution_x, r.resolution_y, r.resolution_percentage = sp["w"], sp["h"], 100; sc.view_settings.view_transform = "Standard"
def key(s, k, f, v): setattr(s, k, v); s.keyframe_insert(k, frame=f)
at = 1; N = len(sp["parts"]); FADE = sp.get("fade", 14); HOLD = sp.get("hold", [None, 0])
for n, (v, a, b) in enumerate(sp["parts"]):
    m = S.new_movie("m%d" % n, v, 1 + n, at - a, fit_method="ORIGINAL"); L = min(b, int(m.frame_final_duration)) - a
    m.frame_offset_start = a; m.frame_final_end = at + L; W, H = m.elements[0].orig_width, m.elements[0].orig_height; t = m.transform
    if sp.get("vertical"): t.rotation = -1.5707963268; t.scale_x = t.scale_y = max(sp["h"] / W, sp["w"] / H)
    else: t.scale_x = t.scale_y = max(sp["w"] / W, sp["h"] / H)
    last = n == N - 1; s = S.new_sound("s%d" % n, v, 20 + n, at - a); s.frame_offset_start = a; E = at + L + (HOLD[1] if last else 0); s.frame_final_end = E + (0 if last else X)
    key(s, "volume", at, 0); key(s, "volume", at + X, 1)
    if last:
        key(s, "volume", E - 10 - FADE, 1); key(s, "volume", E - 1, 0)
        if HOLD[0]: m = S.new_image("hold", HOLD[0], 1 + n, at + L, fit_method="STRETCH"); m.frame_final_end = E
        m.blend_type = "ALPHA_OVER"; key(m, "blend_alpha", E - FADE, 1); key(m, "blend_alpha", E - 1, 0); L += HOLD[1]
    else: key(s, "volume", at + L, 1); key(s, "volume", at + L + X, 0)
    print("PART", n, "starts at %.2f s" % ((at - 1) / 30)); at += L
for n, (a, b, say, y, size) in enumerate(sp.get("words", [])):
    a, b = 1 + int(a * 30), 1 + int(b * 30); k = dict(name="w%d" % n, type="TEXT", channel=40 + n, frame_start=a)
    try: t = S.new_effect(length=b - a, **k)
    except TypeError: t = S.new_effect(frame_end=b, **k)
    t.font = bpy.data.fonts.load("C:/Windows/Fonts/arialbd.ttf"); t.text, t.font_size, t.location = say, sp["h"] * size, (0.5, y); t.color = (1, 1, 1, 1); t.use_outline = True; t.outline_color = (0, 0, 0, 1); t.outline_width = 0.12
    t.anchor_x, t.anchor_y, t.alignment_x, t.blend_type = "CENTER", "CENTER", "CENTER", "ALPHA_OVER"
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
