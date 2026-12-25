"""The halo round a lamp in the mist: a soft round light on nothing.  lo.sh lochside/halo.py  -> halo.png"""
import sys, os
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import kit
OUT = sys.argv[sys.argv.index("--") + 1]
n = 256
y, x = np.mgrid[0:n, 0:n]
r = np.hypot(x - n / 2 + .5, y - n / 2 + .5) / (n / 2)
a = np.clip(1 - r, 0, 1)
a = .75 * a ** 4.2 + .25 * a ** 1.7                    # a small bright heart and a wide faint skirt
im = np.ones((n, n, 4), np.float32)
im[:, :, 3] = a * np.clip((1 - r) * 8, 0, 1)
kit.save(os.path.join(OUT, "halo.png"), im)
