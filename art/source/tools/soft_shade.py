"""Shade.png: the darkness behind words on the screen, with no edge anywhere (polish pass, 27 Dec 2026: a band that ends in a
straight line reads as a box). White, with an alpha that is full in the middle and falls away to nothing over the outer 96 of
256 pixels, so it can be drawn nine-sliced (Rect 96, 96, 160, 160) at any size and tinted black by ImageColor3.
  blender -b --factory-startup -P tools/soft_shade.py -- OUTFOLDER
Asset: see Shared/Art (Shade). Used by View.shade(frame, side, soft)."""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit
OUT = sys.argv[sys.argv.index("--") + 1]
N, EDGE = 256, 96
d = np.minimum(np.arange(N), np.arange(N)[::-1]).astype(np.float32)        # how far from the nearest side
f = np.clip(d / EDGE, 0, 1)
f = f * f * f * (f * (f * 6 - 15) + 10)                                     # eased at both ends: no line where it starts, none where it is full
alpha = f[:, None] * f[None, :]
rgba = np.ones((N, N, 4), np.float32)
rgba[..., 3] = alpha
kit.save(os.path.join(OUT, "Shade.png"), rgba)
print("Shade.png", N, "corner", float(alpha[0, 0]), "middle", float(alpha[N // 2, N // 2]), "a quarter in", float(alpha[48, N // 2]))
