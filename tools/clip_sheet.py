"""A film for the cards of the first visit (Client/Cards): pictures of a clip, in rows on sheets of at most 1024 x 1024 (Roblox makes larger pictures smaller).
   python tools/clip_sheet.py NAME video.mp4 FROM SECONDS X Y W H [--cell 256x144] [--rate 8] [--zoom-to W]
 FROM, SECONDS: the part of the video. X Y W H: the part of the picture, in the video's own pixels (keep test buttons out of it).
 Writes art/ui/clips/NAME_1.png (and _2 ...), and prints the line for Art.Clips in Shared/Art. Needs ffmpeg."""
import subprocess, sys, os, math
a = sys.argv[1:]
name, video, start, secs, x, y, w, h = a[0], a[1], float(a[2]), float(a[3]), *map(int, a[4:8])
opt = dict(zip(a[8::2], a[9::2]))
cw, ch = map(int, opt.get('--cell', '256x144').split('x'))
rate = float(opt.get('--rate', 8))
across, down = 1024 // cw, 1024 // ch
frames = round(secs * rate)
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'art', 'ui', 'clips')
os.makedirs(out, exist_ok=True)
n = math.ceil(frames / (across * down))
for i in range(n):
    first = i * across * down
    count = min(across * down, frames - first)
    rows = math.ceil(count / across)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-ss', str(start + first / rate), '-t', str(count / rate), '-i', video,
        '-vf', f'crop={w}:{h}:{x}:{y},fps={rate},scale={cw}:{ch}:flags=lanczos,eq=gamma={opt.get("--gamma", "1")},tile={across}x{rows}', '-frames:v', '1',
        os.path.join(out, f'{name}_{i + 1}.png')], check=True)
print(f'\t{name} = {{ Cell = Vector2.new({cw}, {ch}), Across = {across}, Frames = {frames}, Rate = {rate:g}, ' + ', '.join('"rbxassetid://?"' for _ in range(n)) + ' },')
