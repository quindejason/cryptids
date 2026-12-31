"""Torn edges of the sleeve and shirt that peep out of the sack while he stands: which points of the sack have to come out how far to cover them.
  blender -b -P bag_sleeve.py -- OUT      OUT has bag.blend, built WITHOUT bag_over.json beside this file (delete it first). Writes bag_over.json; then run bag.py again."""
import json, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
out = sys.argv[sys.argv.index("--") + 1]
sys.argv = sys.argv[:sys.argv.index("--") + 1] + [out, "x", "move", "none"]
from sack_look import *
from bag import AROUND, T_ROWS, S
from mathutils.bvhtree import BVHTree

rig, g, b = start(out)
act.B0 = act.body()
P = {}


def each(t, D, what):
    if round(t * 60) == 60:
        act.put_all(rig, D)
        bpy.context.view_layer.update()
        for n in ("Sack", "RightSleeve", "Shirt"):
            P[n] = points(bpy.data.objects[n])[0]


b.play(SCENES["move"][0], each, long=1.1)
R, c = len(T_ROWS), AROUND
sack = P["Sack"][:R * c].reshape(R, c, 3)
faces = [[i * c + j, i * c + (j + 1) % c, (i + 1) * c + (j + 1) % c, (i + 1) * c + j] for i in range(R - 1) for j in range(c)]
first, last = int(np.searchsorted(T_ROWS, .4)), int(np.searchsorted(T_ROWS, 2.4))
over = np.zeros((R, c))
for turn in range(1):                                                      # once: a second time it grows into bulges
    me = bpy.data.meshes.new("x")
    n = np.cross(np.roll(sack, -1, 1) - np.roll(sack, 1, 1), np.gradient(sack, axis=0))
    n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-9
    if np.mean(((sack - sack.mean(1, keepdims=True)) * n).sum(-1)) < 0:
        n = -n
    tree = BVHTree.FromPolygons(sack.reshape(-1, 3).tolist(), faces)
    push, hits = np.zeros((R, c)), 0
    for v in np.concatenate([P["RightSleeve"], P["Shirt"]]):
        h = tree.find_nearest(Vector(v), .085)
        if h[0] is None or not first * c <= h[2] < last * c:
            continue
        i, j = h[2] // c, h[2] % c
        d = (v - np.array(h[0])) @ (n[i, j] + n[i + 1, (j + 1) % c]) / 2
        if 0 < d < .085:
            far = (d + .012) * (1 - S(.055, .085, d))
            for a, e in ((i, j), (i, (j + 1) % c), (i + 1, j), (i + 1, (j + 1) % c)):
                push[a, e] = max(push[a, e], far)
            hits += 1
    push = np.maximum(push, .35 * np.maximum(np.roll(push, 1, 1), np.roll(push, -1, 1)))
    over += push
    sack = sack + n * push[..., None]
    print("OVER", turn, hits, push.max().round(3))
json.dump({str(i): round(float(x), 3) for i, x in enumerate(over.ravel()) if x > .002}, open(HERE + "/bag_over.json", "w"))
