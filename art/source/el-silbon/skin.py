"""El Silbón's bare skin: head, neck, chest, arms, hands, shins and feet. Sizes in studs, taken from
Brady's sheet at 90.2 pixels a stud. The right side is a mirror of the left."""
import sys, os
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from sculpt import Field, V, rot, fbm, ridged, noise
import kit


def both(fn):
    for s in (-1, 1):
        fn(s)


def head(vox=0.014):
    f = Field((-0.75, -1.45, 8.75), (0.75, 0.25, 10.85), vox)
    c = V(0, -0.72, 10.2)
    f.ball(c, (0.31, 0.40, 0.40), 0.05)                       # skull
    f.ball((0, -0.86, 9.93), (0.235, 0.27, 0.27), 0.10)          # face
    f.bone((0, -1.0, 9.70), (0, -0.96, 9.78), 0.10, 0.13, 0.08)    # chin
    both(lambda s: f.chain([(s * 0.23, -0.62, 9.95), (s * 0.20, -0.72, 9.77), (s * 0.05, -1.03, 9.68)], [0.045, 0.05, 0.05], 0.09))  # jaw
    both(lambda s: f.chain([(s * 0.26, -0.72, 10.06), (s * 0.215, -0.98, 10.03), (s * 0.13, -1.06, 9.98)], [0.035, 0.055, 0.03], 0.06))  # cheekbones
    f.chain([(-0.21, -1.0, 10.21), (0, -1.09, 10.20), (0.21, -1.0, 10.21)], [0.05, 0.055, 0.05], 0.07)  # brow
    both(lambda s: f.ball((s * 0.115, -1.10, 10.115), (0.085, 0.10, 0.062), 0.05, how="cut"))     # sockets
    both(lambda s: f.ball((s * 0.112, -1.015, 10.112), 0.062, 0.012))                           # eyeballs under shut lids
    both(lambda s: f.ball((s * 0.235, -0.95, 9.86), (0.075, 0.14, 0.12), 0.09, how="cut"))         # sunken cheeks
    f.chain([(0, -1.075, 10.17), (0, -1.155, 10.03), (0, -1.20, 9.965)], [0.032, 0.036, 0.048], 0.035)   # nose
    both(lambda s: f.ball((s * 0.043, -1.15, 9.955), (0.034, 0.045, 0.030), 0.02))
    both(lambda s: f.ball((s * 0.022, -1.175, 9.925), (0.013, 0.02, 0.014), 0.012, how="cut"))
    # mouth: a hard, thin-lipped line that turns down, with deep folds beside it
    f.ball((0, -1.055, 9.845), (0.135, 0.075, 0.085), 0.05)
    f.chain([(-0.105, -1.075, 9.822), (-0.05, -1.118, 9.842), (0, -1.128, 9.838), (0.05, -1.118, 9.842), (0.105, -1.075, 9.822)], [0.011, 0.017, 0.016, 0.017, 0.011], 0.02)
    f.chain([(-0.10, -1.075, 9.795), (0, -1.12, 9.795), (0.10, -1.075, 9.795)], [0.011, 0.021, 0.011], 0.02)
    f.chain([(-0.12, -1.078, 9.800), (-0.05, -1.141, 9.819), (0, -1.152, 9.819), (0.05, -1.141, 9.819), (0.12, -1.078, 9.800)], [0.010, 0.012, 0.012, 0.012, 0.010], 0.010, how="cut")
    both(lambda s: f.chain([(s * 0.075, -1.13, 9.97), (s * 0.135, -1.09, 9.87), (s * 0.145, -1.02, 9.76)], [0.008, 0.013, 0.008], 0.03, how="cut"))
    both(lambda s: f.ball((s * 0.31, -0.68, 10.02), (0.03, 0.07, 0.10), 0.03, rot(0, 0, -s * 15)))   # ears
    # neck: cords, windpipe
    f.chain([(0, -0.62, 9.85), (0, -0.42, 9.35), (0, -0.20, 8.85)], [0.165, 0.118, 0.20], 0.08)
    both(lambda s: f.curve([(s * 0.19, -0.62, 9.92), (s * 0.145, -0.575, 9.50), (s * 0.075, -0.53, 9.05)], [0.040, 0.036, 0.034], 0.05))
    f.chain([(0, -0.76, 9.62), (0, -0.63, 9.40), (0, -0.50, 9.10)], [0.045, 0.050, 0.045], 0.05)
    f.ball((0, -0.700, 9.47), (0.045, 0.05, 0.06), 0.05)
    f.shift(lambda x, y, z: 0.006 * fbm(x * 9, y * 9, z * 5, 3) - 0.010 * np.clip(ridged(x * 5, y * 5, z * 9, 8, 3) - 0.75, 0, 1) * 4 * np.clip((z - 9.72) / 0.15, 0, 1))
    return kit.from_field("Head", f)


def chest(vox=0.02):
    f = Field((-1.25, -1.0, 6.2), (1.25, 0.8, 9.45), vox)
    f.ball((0, -0.12, 8.15), (0.75, 0.455, 1.04), 0.1)
    f.ball((0, -0.16, 6.9), (0.50, 0.30, 0.95), 0.25)
    both(lambda s: f.ball((s * 0.42, -0.02, 8.95), (0.42, 0.26, 0.20), 0.15, rot(0, s * 14, 0)))  # shoulders
    f.bone((0, -0.22, 8.9), (0, -0.36, 9.3), 0.24, 0.17, 0.12)
    both(lambda s: f.curve([(s * 0.05, -0.55, 8.98), (s * 0.32, -0.45, 9.04), (s * 0.70, -0.15, 9.08)], [0.045, 0.038, 0.05], 0.09))   # collarbones
    both(lambda s: f.ball((s * 0.24, -0.50, 9.17), (0.16, 0.10, 0.07), 0.06, how="cut"))
    f.chain([(0, -0.55, 8.9), (0, -0.545, 7.95)], [0.03, 0.035], 0.09)                             # breastbone
    for i in range(8):                                                                          # ribs
        z = 8.78 - i * 0.185
        w = 0.60 + 0.12 * np.sin((i + 1) / 8 * np.pi)
        both(lambda s: f.curve([(s * 0.05, -0.53, z), (s * (0.30 + 0.01 * i), -0.505, z - 0.05), (s * w, -0.24, z + 0.08), (s * (w + 0.04), 0.08, z + 0.26)], [0.016, 0.024, 0.024, 0.018], 0.10, n=6))
    f.ball((0, -0.52, 7.2), (0.32, 0.16, 0.42), 0.15, how="cut")                                   # hollow belly
    f.shift(lambda x, y, z: 0.008 * fbm(x * 6, y * 6, z * 5, 21))
    ob = kit.from_field("Chest", f)
    return kit.drop(ob, lambda p: (p[:, 1] < 0.0) & (p[:, 2] > 6.4) & (np.abs(p[:, 0]) < 0.78))  # the shirt hides the rest


def arm(vox=0.015):
    """His left arm, hanging: elbow, forearm and a long, bony hand."""
    f = Field((0.80, -0.75, 4.55), (1.55, 0.35, 7.6), vox)
    e, w = V(1.03, 0.0, 7.35), V(1.16, -0.18, 5.88)
    f.curve([e + (0, 0, 0.2), e, e * 0.72 + w * 0.28, e * 0.35 + w * 0.65, w], [0.13, 0.135, 0.14, 0.10, 0.075], 0.05, n=8)
    f.ball(e + (0.0, 0.11, -0.03), (0.07, 0.07, 0.09), 0.05)
    f.curve([e + (0.03, -0.09, -0.1), (e + w) / 2 + (0.03, -0.09, 0), w + (0.02, -0.055, 0)], [0.03, 0.026, 0.02], 0.035, n=8)   # tendons
    f.curve([e + (-0.05, -0.08, -0.1), (e + w) / 2 + (-0.04, -0.07, 0), w + (-0.03, -0.05, 0)], [0.028, 0.022, 0.018], 0.035, n=8)
    f.ball(w + (0.055, 0.03, 0.02), 0.035, 0.03)
    hand(f, w, V(0.05, -0.10, -1), V(0.18, -1, 0.05), 1.0)
    f.shift(lambda x, y, z: 0.004 * fbm(x * 12, y * 12, z * 7, 5))
    return kit.from_field("LeftArm", f)


FINGERS = {  # start on the palm across and down it, lengths of the three bones, thickness, how far it curls
    "Index": ((0.115, 0.42), (0.27, 0.19, 0.14), 0.040, (8, 16, 12)),
    "Middle": ((0.035, 0.45), (0.30, 0.21, 0.15), 0.042, (12, 18, 14)),
    "Ring": ((-0.045, 0.43), (0.28, 0.20, 0.14), 0.040, (16, 22, 16)),
    "Little": ((-0.115, 0.37), (0.21, 0.15, 0.12), 0.034, (20, 24, 18)),
}


def hand(f, w, down, thumb, size=1.0, bones=None, side="Left"):
    """down = where the fingers point, thumb = the edge the thumb is on (roughly at right angles)."""
    d = down / np.linalg.norm(down)
    t = thumb - d * thumb.dot(d)
    t /= np.linalg.norm(t)
    n = np.cross(d, t)                     # out of the palm or the back, whichever: fixed below
    if n[0] < 0:
        n = -n                              # the back of the hand faces away from the body
    P = lambda a, b, c=0.0: w + (t * a + d * b + n * c) * size
    f.chain([P(0, -0.02), P(0.01, 0.16), P(0.0, 0.36)], [0.075 * size, 0.10 * size, 0.115 * size], 0.05, flat=0.52, side=tuple(t))
    out = {}
    for name, ((a, b), ls, r, curl) in FINGERS.items():
        root = P(a * 0.55, 0.12, 0.02)
        k = P(a, b, 0.012)
        f.chain([root, k], [0.028 * size, 0.040 * size], 0.045)     # tendon on the back of the hand
        p, ang, pts = k, 0, [k]
        spread = t * a * 0.35
        for i, l in enumerate(ls):
            ang += np.radians(curl[i])
            v = d * np.cos(ang) - n * np.sin(ang) + spread * (1 - 0.4 * i)
            q = p + v / np.linalg.norm(v) * l * size
            f.bone(p, q, r * size * (1.06 - 0.10 * i), r * size * (0.92 - 0.12 * i), 0.018)
            f.ball(p, r * size * (1.24 - 0.08 * i), 0.02)                  # knuckle
            p = q
            pts.append(q)
        v = (pts[-1] - pts[-2]) / np.linalg.norm(pts[-1] - pts[-2])
        f.bone(pts[-1] - v * 0.05 * size + n * 0.016 * size, pts[-1] + v * 0.055 * size + n * 0.004, r * size * 0.62, r * size * 0.34, 0.01, flat=0.5, side=tuple(t))   # a long dirty nail
        out[name] = pts
    a, b, c = P(0.07, 0.10, -0.02), P(0.185, 0.27, -0.05), P(0.215, 0.47, -0.08)
    e = P(0.20, 0.62, -0.11)
    f.chain([a, b, c, e], [0.06 * size, 0.052 * size, 0.043 * size, 0.030 * size], 0.035)
    f.ball(b, 0.056 * size, 0.02)
    f.ball(c, 0.047 * size, 0.02)
    out["Thumb"] = [b, c, e]
    if bones is not None:
        bones.update({side + k: v for k, v in out.items()})
    return out


def foot(vox=0.017):
    """His left foot and shin. It points forward and a little out."""
    f = Field((0.15, -1.45, -0.08), (1.35, 0.95, 1.95), vox)
    ank = V(0.62, 0.27, 0.62)
    f.curve([(0.60, 0.24, 1.9), (0.61, 0.25, 1.2), ank], [0.17, 0.125, 0.12], 0.05, n=8)
    f.chain([(0.60, 0.13, 1.9), (0.62, 0.15, 1.0), (0.63, 0.14, 0.66)], [0.045, 0.04, 0.045], 0.06)   # shin edge
    f.chain([(0.60, 0.38, 1.5), (0.61, 0.44, 0.75), (0.61, 0.54, 0.30)], [0.05, 0.035, 0.06], 0.07)   # heel cord
    f.ball((0.735, 0.27, 0.60), (0.055, 0.07, 0.07), 0.05)
    f.ball((0.51, 0.23, 0.65), (0.055, 0.07, 0.07), 0.05)
    f.chain([(0.61, 0.36, 0.95), (0.61, 0.38, 0.55), (0.61, 0.40, 0.25)], [0.07, 0.085, 0.12], 0.10)
    f.ball((0.61, 0.47, 0.16), (0.165, 0.22, 0.165), 0.09)                                          # heel
    f.chain([ank + (0, -0.05, -0.10), (0.65, -0.05, 0.36), (0.67, -0.45, 0.19)], [0.13, 0.13, 0.10], 0.12)
    f.chain([(0.62, 0.4, 0.11), (0.75, -0.10, 0.09), (0.83, -0.52, 0.09)], [0.11, 0.10, 0.09], 0.09)    # outer edge
    f.chain([(0.54, 0.3, 0.16), (0.53, -0.15, 0.20), (0.53, -0.62, 0.115)], [0.09, 0.085, 0.11], 0.09)    # inner edge
    f.ball((0.68, -0.52, 0.12), (0.20, 0.16, 0.10), 0.08)
    f.ball((0.62, 0.20, 0.36), (0.115, 0.27, 0.26), 0.10)
    f.ball((0.63, -0.05, 0.22), (0.13, 0.28, 0.15), 0.10)
    toes = [(0.515, -0.72, 0.080, 0.33, -0.02), (0.635, -0.76, 0.056, 0.34, 0.03), (0.730, -0.72, 0.052, 0.31, 0.08), (0.815, -0.65, 0.048, 0.27, 0.14), (0.890, -0.55, 0.043, 0.22, 0.20)]
    for x, y, r, l, o in toes:
        f.chain([(0.64 + (x - 0.64) * 0.5, y + 0.62, 0.34), (x, y + 0.10, 0.165)], [0.018, 0.022], 0.06)    # tendons
        a, b, c = V(x, y + 0.12, 0.10), V(x + o * l * 0.5, y - l * 0.42, 0.125), V(x + o * l, y - l * 0.95, 0.062)
        f.chain([a, b, c], [r * 0.86, r * 0.98, r * 0.88], 0.02)
        f.ball(c + (0, -0.022, 0.030), (r * 0.60, r * 0.85, r * 0.36), 0.006)                            # nail
    f.shift(lambda x, y, z: 0.004 * fbm(x * 10, y * 10, z * 8, 6))
    ob = kit.from_field("LeftFoot", f)
    a = kit.coords(ob)
    a[:, 2] = np.maximum(a[:, 2], 0.0)
    kit.set_coords(ob, a)
    return ob


if __name__ == "__main__":
    import time
    a = sys.argv[sys.argv.index("--") + 1:]
    out, only = a[0], a[1:]
    looks = {"head": [("front", (0, -0.7, 9.9), 2.1), ("three", (0, -0.7, 9.9), 2.1)], "chest": [("front", (0, 0, 8), 3.4), ("three", (0, 0, 8), 3.4)],
             "arm": [("left", (1.2, -0.2, 6.0), 3.2), ("front", (1.2, -0.2, 6.0), 3.2)], "foot": [("three2", (0.6, -0.3, 0.8), 2.2), ("left", (0.6, -0.3, 0.8), 2.2)]}
    kit.fresh()
    pics = []
    for n in only or looks:
        t = time.time()
        o = globals()[n]()
        print(o.name, kit.tris(o), "%.1fs" % (time.time() - t))
        for v, at, high in looks[n]:
            kit.look(out + "/_t.png", (520, 640), at=at, high=high, view=v)
            pics.append(kit.load(out + "/_t.png"))
        kit.bpy.data.objects.remove(o)
    kit.side_by_side(out + "/skin_" + "_".join(only or ["all"]) + ".png", pics)
