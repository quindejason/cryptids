"""The white one's coat and pieces, on Bigfoot's own bones. rig.py OUT : OUT/rigged.blend and OUT/BigfootWhite.glb"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import spec, body
from body import S
from look import load, shines
shines(); rig = load("bigfoot", "rig"); trunk, crown, chin, export = rig.trunk, rig.crown, rig.chin, rig.export
rig.body, rig.spec = body, spec


def away(P):
    """no hair over the cut in its front, nor where it would hang into it"""
    x, y, z = P.T; m, w = body.cut_at(z); return 1 - S(.30, .16, np.abs(x - m) - w) * (y < 0) * S(4.75, 4.95, z) * S(8.15, 7.85, z)


def outside(P, n):
    """and none on the inside of the hide"""
    x, y, z = P.T; low = (((x / .93) ** 2 + ((y - .10) / .84) ** 2) < 1) & (z < 7.85); high = ((x / .42) ** 2 + ((y + .35) / .60) ** 2 + ((z - 8.45) / .47) ** 2) < 1; into = np.einsum("ij,ij->i", n, P - np.where((z > 7.95)[:, None], (0, -.35, 8.45), np.stack([0 * x, 0 * x + .1, z], 1))) < 0
    return ~((low | high) & into)


rig.trunk = lambda P, n: trunk(P, n) * away(P) * outside(P, n)
rig.crown = lambda P, n: crown(P, n) * outside(P, n)
rig.chin = lambda P, n: 0 * P[:, 0]
rig.export = lambda path, made, r: export(path.replace("Bigfoot.glb", "BigfootWhite.glb"), made, r)
if __name__ == "__main__":
    rig.main(sys.argv[sys.argv.index("--") + 1])
