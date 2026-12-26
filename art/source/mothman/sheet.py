"""One picture with every view at the same scale: the big figure as it is, his right side beside it. sheet.py OUT -> OUT/views.png
On Brady's sheet the small figures are drawn at 48 pixels a stud, the big one at 52.3."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit
from project import sample
out = sys.argv[sys.argv.index("--") + 1]
s = kit.load(os.path.join(HERE, "../../other-four/mothman-sheet.png"))[:, :, :3]
W = 1536 + 280
new = np.full((1024, W, 3), s[5:40, 5:200].mean((0, 1)), np.float32)
new[:, :1536] = s
k = 48 / 52.3                                                                    # his ankle at x = 770, the ground at y = 470
yy, xx = np.mgrid[0:1024, 1540:W]
px, py = 770 + (xx - 1700) * k, 470 + (yy - 1001) * k
ok = (py > 0) & (py < 478) & (px > 640) & (px < 860)
new[yy[ok], xx[ok]] = sample(s, px[ok], py[ok])
kit.save(out + "/views.png", new)
