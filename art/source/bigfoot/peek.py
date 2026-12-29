"""Bigfoot behind his tree in shot 7 of his film (Cinema/Films/Bigfoot, WAITS and SHOWS), measured without Studio: his bones in the pose Peek against the real mesh of
the redwood, and what the camera sees of him. Written on 29 Dec 2026, after he had floated inside a trunk that was thinner than he is.
    python3 art/source/bigfoot/peek.py            (needs Blender's bpy)     -> one line for each step from WAITS to SHOWS:
    hand = studs between his left hand and the bark (0 = it lies on it, below 0 = in the wood), rest = the same for all the rest of him, seen = how much of him shows
Run it again when the tree is moved or turned (change AXIS and TURNED), or when Peek in moves.py changes."""
import sys, os, math, importlib.util
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), HERE]
sys.argv = [sys.argv[0], "--", "bigfoot"]
import pose
from body import FINGERS
from mathutils import Vector
from mathutils.bvhtree import BVHTree
_s = importlib.util.spec_from_file_location("fork_wood", os.path.join(HERE, "..", "fork", "wood.py"))
wood = importlib.util.module_from_spec(_s)
_s.loader.exec_module(wood)

# the tree on the map: the middle of its trunk (NOT the middle of its piece: the foot flares out further on one side, that is 2.25 studs), size, and which way its mesh is turned
AXIS, SIZE, TURNED = np.array([-73.01, 8.66]), .9905, (np.array([.87537, .48345]), np.array([.48345, -.87537]))
CAMERA, EYE = np.array([-113.2, 73.4]), 5.0                      # CLOSE in the film
WAITS, SHOWS, YAW, GROUND = (8.5, 5.0), (5.25, 7.75), 35, (-.4, .36)   # (behind, left), degrees he turns to the tree, the ground under him at both ends
behind = (AXIS - CAMERA) / np.linalg.norm(AXIS - CAMERA)
left = np.array([behind[1], -behind[0]])

foot = wood.Redwood1()[0]
def place(v):
    w = SIZE * (v[0] * TURNED[0] + v[1] * TURNED[1])
    return float(w @ behind), float(w @ left), float(5.9577 + SIZE * (v[2] - 6.75))
tree = BVHTree.FromPolygons([place(v) for part in foot.p for v in part], [tuple(int(i) for i in f) for f in foot.f])


def gap(p):
    """How far a place is from the bark; below 0 inside the wood."""
    p, odd = Vector(p), 0
    for d in (Vector((1, .013, .027)), Vector((-.31, 1, .05)), Vector((.4, -.8, .1))):
        o, n = p.copy(), 0
        while n < 40:
            h = tree.ray_cast(o, d)
            if h[0] is None:
                break
            n, o = n + 1, h[0] + d * 1e-3
        odd += n % 2
    g = tree.find_nearest(p)[3]
    return -g if odd >= 2 else g


def seen(p):
    eye = Vector((float((CAMERA - AXIS) @ behind), float((CAMERA - AXIS) @ left), EYE))
    v = Vector(p) - eye
    h = tree.ray_cast(eye, v.normalized())
    return h[0] is None or h[3] > v.length


def bones(name="Peek"):
    """Points along his bones with the thickness there: name -> (place from his root part, radius)."""
    B = pose.body()
    B.pose(pose=name)
    J, out = B.p, {}
    flip = lambda h: (pose.C @ np.append(h, 1))[:3]
    def bone(part, a, b, r):
        for i in range(4):
            out["%s%d" % (part, i)] = (B.at(part, a + (b - a) * i / 3), r)
    for s, k in (("Left", 1), ("Right", -1)):
        for part, a, b, r in (("UpperArm", "Shoulder", "Elbow", .5), ("LowerArm", "Elbow", "Wrist", .42), ("UpperLeg", "Hip", "Knee", .55), ("LowerLeg", "Knee", "Ankle", .4)):
            bone(s + part, J[s + a], J[s + b], r)
        for n, (q, r) in FINGERS.items():
            for i in range(4):
                part = s + "Hand" + ("" if i == 0 else "%s%d" % ("Ring" if n == "Pinky" else n, i))
                out["%sHand_%s%d" % (s, n, i)] = (B.at(part, flip(np.array(q[i]) * [k, 1, 1])), r)
    for h in (5, 6, 7):
        for x in (-1.1, 0, 1.1):
            out["Torso%d/%.1f" % (h, x)] = (B.at("UpperTorso", flip((x, 0, h))), .8)
    out["Head"] = (B.at("Head", flip((0, -.2, 8.6))), .75)
    return out


def stand(pts, back, side, ground):
    a, out = math.radians(YAW), {}
    ahead, right = -behind, np.array([behind[1], -behind[0]])
    for n, (p, r) in pts.items():
        w = right * (p[0] * math.cos(a) + p[2] * math.sin(a)) - ahead * (p[2] * math.cos(a) - p[0] * math.sin(a))
        out[n] = ((back + float(w @ behind), side + float(w @ left), ground + pose.G + p[1]), r)
    return out


if __name__ == "__main__":
    pts = bones()
    for i in range(9):
        u = i / 8
        e = u * u * (3 - 2 * u)
        q = stand(pts, *[a + (b - a) * e for a, b in zip(WAITS + GROUND[:1], SHOWS + GROUND[1:])])
        g = {n: gap(p) - r for n, (p, r) in q.items()}
        hand = min((v, n) for n, v in g.items() if n.startswith("LeftHand_"))
        rest = min((v, n) for n, v in g.items() if not n.startswith("LeftHand_"))
        print("%.2f  hand %5.2f %-18s rest %5.2f %-14s seen %3d %%" % (u, *hand, *rest, 100 * np.mean([seen(p) for p, r in q.values()])))
