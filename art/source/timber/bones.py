"""His father's bones, for the doorsteps of Caño Callado (Brady, 26 Dec 2026: "remodel the bones too they look kinda dumb").
  bf.sh timber/bones.py look [names]      pictures (TAG=b)
  TINY=1 bf.sh timber/bones.py            BoneKit.glb (asset 114900878830662, put in with CinemaBuilders/CharmKit) and its pieces. The skins come from ForkLogTruck, which is in the place already.
Grown from soft balls (metaballs), so that shaft and joint are one surface: that is what makes a bone a bone. Old, dry, chipped, with two rings
burnt into each. Lying along x, about 1.9 long so that they can be seen on a step at night, middle at (0, 0, 0)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import crummy
from crummy import *
import things
things.PROPS.clear()
NOTES.clear()


def grown(s, balls, strip, fine=.036, scale=11, axis=(1, 0, 0), dents=.006):
    """balls = [(x, y, z, r)], negative r takes away."""
    mb = bpy.data.metaballs.new("Grow")
    mb.resolution = mb.render_resolution = fine
    mb.threshold = .42
    for x, y, z, r in balls:
        e = mb.elements.new()
        e.co, e.radius, e.use_negative = (x, y, z), abs(r) * 1.55, r < 0
    ob = bpy.data.objects.new("Grow", mb)
    bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(ob)
    P = np.array([v.co[:] for v in me.vertices])
    N = np.array([v.normal[:] for v in me.vertices])
    wave = np.sin(P[:, 0] * 23 + P[:, 1] * 41) * np.sin(P[:, 2] * 37 + P[:, 0] * 9)      # never quite smooth
    P = P + N * (wave * dents)[:, None]
    v0, v1 = strip[0] + .006, strip[1] - .006
    faces, uvs = [], []
    for f in me.polygons:
        i = list(f.vertices)
        a = [math.atan2(P[k][2], P[k][1]) / (2 * math.pi) + .5 for k in i]
        faces.append(tuple(i))
        # up one side and down the other, so there is no seam
        uvs.append(tuple((P[k][0] / scale + .3, v0 + (v1 - v0) * (.08 + .84 * abs(2 * t - 1))) for k, t in zip(i, a)))
    s.add(P, N, faces, uvs)


def along(pts, radii, n):
    """Balls along a bent line."""
    pts, out = [V(*p) for p in pts], []
    k = len(pts) - 1
    for i in range(n):
        t = i / (n - 1) * k
        j = min(int(t), k - 1)
        u = t - j
        a, b, c, d = pts[max(j - 1, 0)], pts[j], pts[j + 1], pts[min(j + 2, k)]
        q = .5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3)
        r = radii[j] + (radii[j + 1] - radii[j]) * u
        out.append((*q, r))
    return out


def burnt(s, x, y, z, r):
    for d in (-.05, .05):
        ring(s, (x + d, y, z), (1, 0, .05), r, .014, BLACK, 16, 5)


@prop
def BoneThigh():
    s = Shape("BoneThigh_Solid", 3)
    b = along([(-.72, 0, 0), (-.3, .0, .05), (.25, 0, .06), (.66, 0, .0)], [.125, .085, .083, .13], 30)
    b += [(-.80, .13, -.01, .155), (-.80, -.13, -.01, .15), (-.70, .1, .0, .12), (-.70, -.1, .0, .12), (-.93, 0, -.05, -.07)]      # the knee: two rollers with a groove
    b += [(.78, -.05, .0, .13), (.80, .20, .05, .17), (.72, .1, .03, .11), (.86, -.11, .02, .12)]                              # the hip: a ball on a neck, and the knob beside it
    grown(s, b, PAPER)
    burnt(s, .02, 0, .057, .088)
    return [s]


@prop
def BoneArm():                               # the two of the forearm, still held together by a dry sinew
    s = Shape("BoneArm_Solid", 3)
    a = along([(-.8, .05, 0), (-.3, .13, .02), (.3, .12, .02), (.8, .04, 0)], [.1, .062, .06, .11], 28)
    b = along([(-.88, -.08, 0), (-.3, -.1, .0), (.3, -.13, .0), (.74, -.08, 0)], [.13, .075, .055, .075], 28)
    b += [(-.98, -.08, .07, .1), (-.86, -.06, .1, -.05), (.86, .08, 0, .1)]
    grown(s, a, PAPER)
    grown(s, b, PAPER)
    for x in (-.62, .56):
        for k in range(3):
            pts = [(x + k * .035 + .012 * math.sin(t * 2), .165 * math.cos(t) + .0, .105 * math.sin(t)) for t in np.linspace(0, 6.283, 15)]
            s.tube(pts, .016, BLACK, 5, caps=False)
    return [s]


@prop
def BoneRibs():                              # three ribs on a piece of the breastbone
    s = Shape("BoneRibs_Solid", 3)
    for i, (x, big) in enumerate(((-.42, .92), (0, 1), (.42, .9))):
        pts = [(x + .1 * t + .05 * (i - 1) * t, -.62 * big + 1.25 * big * t, .46 * big * math.sin(math.pi * (.08 + .8 * t)) - .2) for t in np.linspace(0, 1, 7)]
        grown(s, along(pts, [.085, .068, .062, .06, .058, .055, .05], 30), PAPER)
    grown(s, [(x, y + e, z, r) for x, y, z, r in along([(-.62, -.6, -.12), (-.42, -.66, -.1), (-.2, -.63, -.1), (0, -.67, -.09), (.2, -.63, -.1), (.42, -.66, -.1), (.66, -.6, -.13)], [.05, .078, .055, .08, .055, .075, .035], 22) for e in (-.055, .055)], PAPER, dents=.012)
    return [s]


@prop
def BoneBack():                              # four from the spine on a cord
    s = Shape("BoneBack_Solid", 3)
    for i in range(4):
        x = -.66 + i * .44
        z = .05 * math.sin(i * 1.9)
        b = [(x - .09, 0, z, .17), (x + .09, 0, z, .17), (x, 0, z, .15)]
        b += along([(x, 0, z + .14), (x + .05, 0, z + .28), (x + .13, 0, z + .42)], [.09, .06, .05], 6)
        for e in (-1, 1):
            b += along([(x, e * .12, z + .08), (x + .02, e * .27, z + .12), (x + .05, e * .4, z + .1)], [.085, .06, .055], 6)
        grown(s, b, PAPER)
    s.tube([(-1.0, .02, -.03), (-.6, 0, .02), (0, 0, .03), (.6, 0, .02), (.98, -.04, -.05)], .03, BLACK, 6)
    return [s]


if __name__ == "__main__":
    main("timber", "BoneKit")
