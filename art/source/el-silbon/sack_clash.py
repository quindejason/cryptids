"""How deep his body sits in the closed sack, and the hat with it: sack_clash.py -- OUT SCENE t,t,...   (BLEND=sack.blend for the old one)
Studs of the deepest point of each piece inside the cloth, and how many points are in it."""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sack_look import *
from mathutils.bvhtree import BVHTree


def main(out, scene, times):
    rig, g, b = start(out)
    act.B0 = act.body()
    chain, long = SCENES[scene]
    want = {round(float(x) * 60) for x in times.split(",")}

    def each(t, D, what):
        if round(t * 60) not in want:
            return
        act.put_all(rig, D)
        bpy.context.view_layer.update()
        C, T = points(bpy.data.objects["Sack"])
        tree = BVHTree.FromPolygons(C.tolist(), T.tolist())
        line = []
        for n in ("Shirt", "Hair", "Head", "Hat", "RightArm", "RightSleeve", "Trousers"):
            P, _ = points(bpy.data.objects[n])
            P = P[((P > C.min(0)) & (P < C.max(0))).all(1)]
            if not len(P):
                continue
            w = winding(P, C, T) > .5
            if w.any():
                line.append("%s %d %.2f" % (n, w.sum(), max(tree.find_nearest(Vector(x))[3] for x in P[w])))
        print("CLASH %s %.2f %s: %s" % (scene, t, what, ", ".join(line)))
    b.play(chain, each, long=max(want) / 60 + .05)


a = sys.argv[sys.argv.index("--") + 1:]
main(*a[:3])
