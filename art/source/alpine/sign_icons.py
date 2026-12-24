"""The seven door signs as flat white pictures: art/ui/signs.png, 4 x 2 cells of 256 pixels, in the order of NAMES.
They are the same outlines as the carved signs over the doors (SIGNS in props.py). Drawn for Cinema/Tag and for the screen.
Run in Blender: blender -b -P sign_icons.py -- <folder for the work> """
import os, sys, math, re
import numpy as np
import bpy
HERE = os.path.dirname(os.path.abspath(__file__))
NAMES = ["Star", "Moon", "Heart", "Fish", "Key", "Bell", "Boot", "Tree"]
text = open(os.path.join(HERE, "props.py"), encoding="utf8").read()
block = text[text.index("SIGNS = {"):]
block = block[:block.index("\n}\n") + 2]
env = {"math": math, "np": np}
exec(block, env)
S, N = 4, 256
big = np.zeros((2 * N * S, 4 * N * S), bool)
yy, xx = np.mgrid[0:N * S, 0:N * S]
for i, name in enumerate(NAMES):
    pts = np.array(env["SIGNS"][name], float)
    mid = (pts.max(0) + pts.min(0)) / 2
    pts = (pts - mid) / (pts.max(0) - pts.min(0)).max() * .84 + .5
    px, py = pts[:, 0] * N * S, (1 - pts[:, 1]) * N * S
    inside = np.zeros((N * S, N * S), bool)
    for a in range(len(pts)):
        b = (a + 1) % len(pts)
        cross = (py[a] > yy) != (py[b] > yy)
        with np.errstate(divide="ignore", invalid="ignore"):
            inside ^= cross & (xx < (px[b] - px[a]) * (yy - py[a]) / (py[b] - py[a]) + px[a])
    r, c = divmod(i, 4)
    big[r * N * S:(r + 1) * N * S, c * N * S:(c + 1) * N * S] = inside
alpha = big.reshape(2 * N, S, 4 * N, S).mean((1, 3))
out = np.ones((2 * N, 4 * N, 4), np.float32)
out[..., 3] = alpha
img = bpy.data.images.new("signs", 4 * N, 2 * N, alpha=True)
img.pixels.foreach_set(out[::-1].ravel())
img.filepath_raw = os.path.abspath(os.path.join(HERE, "../../ui/signs.png"))
img.file_format = "PNG"
img.save()
dark = out.copy(); dark[..., :3] = alpha[..., None]; dark[..., 3] = 1
look = bpy.data.images.new("look", 4 * N, 2 * N)
look.pixels.foreach_set(dark[::-1].ravel())
look.filepath_raw = os.path.join(sys.argv[-1], "signs_look.png"); look.file_format = "PNG"; look.save()
