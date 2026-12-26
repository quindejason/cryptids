"""Mothman's wings: cut out of Brady's sheet, spread on two thin sheets each, and hung on a net of bones.
  wings.py OUT        : OUT/Wing_color, _normal, _rough
The net: F0-F4 along the front edge of the forewing, G0-G4 along its back edge; H0 the root of the hindwing, I, M and O its inner, middle and outer rib.
OPEN is where they are in the picture. FOLD, WRAP: where they lie as a cloak, and closed around somebody. tools/motion.py and Client/Motion move them.
Sizes in studs, Blender's axes: his left +x, his back +y, up +z."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
from sculpt import fbm, noise

PICTURE = os.path.join(HERE, "../../other-four/mothman-sheet.png")
S, MID, BASE = 52.3, 765, 1001
K, SIZE = 2.72, 2048                                                                # how much bigger than on the sheet
FORE, HIND = (790, 500, 1520, 812), (788, 560, 1238, 958)                             # what each wing takes from the sheet
AT = {"Fore": (FORE, 10, 10), "Hind": (HIND, 10, 884)}                              # and where that goes
SEAM = np.array([(780, 570), (840, 586), (870, 590), (900, 604), (1000, 654), (1050, 678), (1130, 716), (1207, 773), (1250, 822), (1560, 1200)], float)     # the front wing lies over the back one down to here
Y0, Y1 = .45, .60                                                                  # how far behind his middle

# the front edge and the back edge of the forewing, and the rim of the hindwing, a little outside the picture's own edge
LEAD = np.array([(800, 548), (900, 534), (1000, 526), (1080, 508), (1150, 504), (1250, 503), (1330, 507), (1400, 522), (1460, 552), (1518, 618)], float)
TRAIL = np.array([(800, 590), (930, 624), (1050, 682), (1150, 735), (1245, 812), (1300, 775), (1345, 742), (1410, 716), (1470, 662), (1518, 632)], float)
RIM = np.array([(792, 748), (850, 800), (905, 842), (960, 878), (1005, 902), (1060, 936), (1118, 956), (1152, 912), (1205, 878), (1230, 830), (1232, 700)], float)
ROOT = np.array((835, 572), float)
NODE = {"F": (0, 2, 4, 6, 9), "G": (0, 2, 4, 7, 9)}


def studs(p, y):
    p = np.atleast_2d(np.asarray(p, float))
    return np.stack([(p[:, 0] - MID) / S, np.full(len(p), y), (BASE - p[:, 1]) / S], 1)


def spline(P, t):
    """A smooth line through P: t from 0 to len(P) - 1."""
    P = np.asarray(P, float)
    i = np.clip(np.floor(t).astype(int), 0, len(P) - 2)
    u = (t - i)[:, None]
    a, b, c, d = P[np.maximum(i - 1, 0)], P[i], P[i + 1], P[np.minimum(i + 2, len(P) - 1)]
    return .5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u ** 2 + (3 * b - a - 3 * c + d) * u ** 3)


def rays(t):
    """The rim of the hindwing: t = 0 inner rib, 1 middle, 2 outer."""
    return spline(RIM, np.interp(t, [0, 1, 2], [0, 6, 10]))


OPEN = {}
for k, line in (("F", LEAD), ("G", TRAIL)):
    for i, n in enumerate(NODE[k]):
        OPEN["%s%d" % (k, i)] = studs(line[n], Y0)[0]
OPEN["H0"] = studs(ROOT, Y1)[0]
for i, k in enumerate("IMO"):
    e = rays(np.array([float(i)]))[0]
    OPEN[k + "1"], OPEN[k + "2"] = studs(ROOT * .5 + e * .5, Y1)[0], studs(e, Y1)[0]

FOLD = {"F0": (.98, .12, 8.50), "F1": (1.98, .08, 6.60), "F2": (2.45, .20, 4.55), "F3": (2.72, .85, 2.45), "F4": (2.30, 1.85, .45),
        "G0": (.10, .72, 8.22), "G1": (-.12, 1.45, 6.40), "G2": (-.38, 1.95, 4.30), "G3": (.30, 2.28, 2.30), "G4": (1.62, 2.10, .80),
        "H0": (1.00, .55, 7.70), "O1": (1.60, .58, 6.00), "O2": (1.95, .78, 2.90), "M1": (1.00, .80, 5.60), "M2": (1.15, 1.05, 2.60), "I1": (.22, .72, 6.00), "I2": (.10, .90, 3.40)}
WRAP = {"F0": (1.10, -.10, 8.50), "F1": (2.70, -1.60, 8.95), "F2": (2.45, -3.80, 9.05), "F3": (.90, -4.95, 8.70), "F4": (-.70, -5.05, 7.60),
        "G0": (1.00, .40, 7.40), "G1": (2.95, -.60, 6.00), "G2": (2.95, -2.90, 3.40), "G3": (1.30, -4.50, 3.00), "G4": (-.60, -4.85, 4.30),
        "H0": (1.05, .45, 7.60), "O1": (2.60, -.20, 5.40), "O2": (2.70, -2.00, 1.40), "M1": (1.80, .50, 5.00), "M2": (2.20, -.20, 1.20), "I1": (.80, .70, 5.60), "I2": (.90, .80, 2.80)}
# who lies along the rib and across it: the frame of every joint, so that the sheet turns with it
ALONG = {"F0": ("F0", "F1"), "F1": ("F0", "F2"), "F2": ("F1", "F3"), "F3": ("F2", "F4"), "F4": ("F3", "F4"), "G0": ("G0", "G1"), "G1": ("G0", "G2"), "G2": ("G1", "G3"), "G3": ("G2", "G4"), "G4": ("G3", "G4"),
         "H0": ("H0", "M1"), "I1": ("H0", "I2"), "I2": ("I1", "I2"), "M1": ("H0", "M2"), "M2": ("M1", "M2"), "O1": ("H0", "O2"), "O2": ("O1", "O2")}
ACROSS = {**{"F%d" % i: ("F%d" % i, "G%d" % i) for i in range(4)}, **{"G%d" % i: ("F%d" % i, "G%d" % i) for i in range(4)}, "F4": ("F3", "G3"), "G4": ("F3", "G3"),
          "H0": ("O1", "I1"), "I1": ("M1", "I1"), "I2": ("M2", "I2"), "M1": ("O1", "I1"), "M2": ("O2", "I2"), "O1": ("O1", "M1"), "O2": ("O2", "M2")}
NAMES = list(OPEN)


def joints():
    """For rig.skeleton: every joint hangs straight on the chest."""
    return {"Left" + n: ("UpperTorso", tuple(p)) for n, p in OPEN.items()}


def tents(t, at):
    """Shares t between its two neighbours on a line of places."""
    W = np.zeros((len(t), len(at)))
    i = np.clip(np.searchsorted(at, t, side="right") - 1, 0, len(at) - 2)
    u = np.clip((t - np.take(at, i)) / (np.take(at, i + 1) - np.take(at, i)), 0, 1)
    u = u * u * (3 - 2 * u) * .35 + u * .65
    W[np.arange(len(t)), i], W[np.arange(len(t)), i + 1] = 1 - u, u
    return W


def fore_grid(n=40, m=12):
    a, b = np.meshgrid(np.linspace(0, 1, n + 1), np.linspace(0, 1, m + 1), indexing="ij")
    a, b = a.ravel(), b.ravel()
    lead, trail = spline(LEAD, a * 9), spline(TRAIL, a * 9)
    p = lead * (1 - b)[:, None] + trail * b[:, None]
    wf, wg = tents(a * 9, NODE["F"]), tents(a * 9, NODE["G"])
    w = {"F%d" % i: wf[:, i] * (1 - b) for i in range(5)}
    w.update({"G%d" % i: wg[:, i] * b for i in range(5)})
    return p, w, (n, m), Y0


def hind_grid(n=26, m=14):
    a, b = np.meshgrid(np.linspace(0, 2, n + 1), np.linspace(0, 1, m + 1), indexing="ij")
    a, b = a.ravel(), b.ravel()
    p = ROOT * (1 - b)[:, None] + rays(a) * b[:, None]
    wa, wb = tents(a, [0, 1, 2]), tents(b, [0, .5, 1])
    w = {"H0": wb[:, 0]}
    for i, k in enumerate("IMO"):
        w[k + "1"], w[k + "2"] = wa[:, i] * wb[:, 1], wa[:, i] * wb[:, 2]
    return p, w, (n, m), Y1


def sheet(name, mat):
    """One wing as a mesh, his left, open. Returns the object and its weights."""
    import bpy
    p, w, (n, m), y = {"Fore": fore_grid, "Hind": hind_grid}[name]()
    (x0, y0, x1, y1), ax, ay = AT[name]
    V = studs(p, y)
    uv = np.stack([(ax + (p[:, 0] - x0) * K) / SIZE, 1 - (ay + (p[:, 1] - y0) * K) / SIZE], 1)
    F = [(i * (m + 1) + j, i * (m + 1) + j + 1, (i + 1) * (m + 1) + j + 1, (i + 1) * (m + 1) + j) for i in range(n) for j in range(m)]
    me = bpy.data.meshes.new(name)
    me.from_pydata(V.tolist(), [], F)
    lay = me.uv_layers.new(name="UVMap").data
    for l in me.loops:
        lay[l.index].uv = uv[l.vertex_index]
    me.materials.append(mat)
    me.shade_smooth()
    if me.polygons[0].normal[1] > 0:                                              # its face looks the way he looks
        me.flip_normals()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob, {"Left" + k: v for k, v in w.items()}


# ---------------------------------------------------------------- the picture
def cubic(img, x, y):
    """Smooth enlarging."""
    h, w = img.shape[:2]
    i, j = np.floor(x).astype(int), np.floor(y).astype(int)
    f = lambda t: (-.5 * t ** 3 + t ** 2 - .5 * t, 1.5 * t ** 3 - 2.5 * t ** 2 + 1, -1.5 * t ** 3 + 2 * t ** 2 + .5 * t, .5 * t ** 3 - .5 * t ** 2)
    wx, wy = f(x - i), f(y - j)
    out = 0
    for a in range(4):
        for b in range(4):
            out = out + img[np.clip(j + a - 1, 0, h - 1), np.clip(i + b - 1, 0, w - 1)] * wy[a] * wx[b]
    return out


def below(x, y):
    """How far under the seam, in pixels of the sheet."""
    return (y - np.interp(x, SEAM[:, 0], SEAM[:, 1])) * .85


def draw(out):
    import kit
    from project import blur, fill
    rgb = kit.load(PICTURE)[:, :, :3].astype(np.float32)
    h, w = rgb.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w].astype(float)
    # the grey around him: everything like it that hangs together with the edge of the picture
    grey = blur(np.where(np.ones((h, w, 1), bool), rgb, 0), 1)
    bg = fill(rgb, (yy < 494) & (yy > 484) | (xx > 1522) | (xx < 14) | (yy > 960) & ((xx < 640) | (xx > 880)))
    d = np.abs(rgb - blur(bg, 12)).max(2)
    like = d < .045
    out_ = np.zeros((h, w), bool)
    out_[486, 792:1530], out_[486:960, 1530], out_[958, 880:1530] = True, True, True
    out_ &= like
    box = slice(484, 962), slice(792, 1534)
    a, b = out_[box], like[box]
    while True:
        n = a.copy()
        n[1:] |= a[:-1]; n[:-1] |= a[1:]; n[:, 1:] |= a[:, :-1]; n[:, :-1] |= a[:, 1:]
        n &= b
        if n.sum() == a.sum():
            break
        a = n
    solid = np.ones((h, w), np.float32)
    solid[box] = 1 - a
    solid[:484], solid[962:], solid[:, 1534:] = 0, 0, 0
    for (x, y) in ((1475, 588), (1478, 592)):                                        # a hole near the tip
        solid[y - 5:y + 6, x - 5:x + 6] *= d[y - 5:y + 6, x - 5:x + 6] > .045
    # his arm hangs in front of the wing: the wing's own picture, turned over beside it, takes its place
    k = (xx < 868) & (yy > 552)
    sx, sy = 1736 - xx, np.clip(yy + 1.5 * (868 - xx), 0, h - 1)
    look = lambda im: im[np.clip(sy, 0, h - 1).astype(int), np.clip(sx, 0, w - 1).astype(int)]
    rgb, solid = np.where(k[..., None], look(rgb), rgb), np.where(k, look(solid), solid)
    core = blur(solid, 1) > .97
    col = fill(rgb, core)                                                            # no grey rim
    A, C = np.zeros((SIZE, SIZE), np.float32), np.zeros((SIZE, SIZE, 3), np.float32)
    H, good = np.zeros((SIZE, SIZE), np.float32), np.zeros((SIZE, SIZE), bool)
    for name, ((x0, y0, x1, y1), ax, ay) in AT.items():
        nx, ny = int((x1 - x0) * K), int((y1 - y0) * K)
        Y, X = np.mgrid[0:ny, 0:nx].astype(np.float32)
        X, Y = X / K + x0, Y / K + y0
        c = np.stack([cubic(col[..., i], X, Y) for i in range(3)], 2)
        al = np.clip((cubic(solid, X, Y) - .38) / .24, 0, 1)
        r, t = np.hypot(X - ROOT[0], Y - ROOT[1]), np.arctan2(Y - ROOT[1], X - ROOT[0])
        if name == "Fore":
            al *= np.clip(.5 - below(X, Y), 0, 1)
        else:
            al *= np.clip(.5 + below(X, Y) + 46 - 18 * noise(t * 30, r * .02, 0 * r, 3), 0, 1) * np.clip(1214 - X - 30 * np.clip((776 - Y) / 60, 0, 2), 0, 1)
        # what the sheet is too small to show: fine scales and hairs that lie along the ribs, and frayed edges
        fine = noise(t * 210, r * .16, 0 * r, 11) * .6 + noise(t * 420 + 5, r * .34, 0 * r, 12) * .5
        dust = fbm(X * .9, Y * .9, 0 * r, 13, 3)
        lum = c.mean(2)
        sharp = lum - blur(lum, 3)
        c = c * (1 + .20 * fine + .16 * dust)[..., None] + (.55 * sharp)[..., None]
        s = slice(ay, ay + ny), slice(ax, ax + nx)
        C[s], A[s], good[s] = np.clip(c, 0, 1), al, True
        H[s] = blur(lum, 2) * 2.2 + .10 * fine + .06 * dust
    C = fill(C, good & (A > .05)) if False else C
    C = np.clip(C * 1.12, 0, 1)
    kit.save(out + "/Wing_color.png", np.concatenate([C, A[..., None]], 2))
    gx, gy = np.zeros_like(H), np.zeros_like(H)
    gx[:, 1:-1], gy[1:-1] = H[:, 2:] - H[:, :-2], H[:-2] - H[2:]
    v = np.stack([-np.clip(gx * 1.6, -.6, .6), -np.clip(gy * 1.6, -.6, .6), np.ones_like(H)], 2)
    kit.save(out + "/Wing_normal.png", (v / np.linalg.norm(v, axis=2, keepdims=True) * .5 + .5)[::2, ::2])                # half the size is enough, and the file stays under 20 MB
    kit.save(out + "/Wing_rough.png", np.clip(.90 - .25 * C.mean(2), .5, 1)[::2, ::2])
    g = np.array([.30, .34, .42])
    kit.save(out + "/wing_look.png", (C * A[..., None] + g * (1 - A[..., None]))[::2, ::2])


if __name__ == "__main__":
    draw(sys.argv[sys.argv.index("--") + 1])
