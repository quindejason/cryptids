"""Paints the Skinwalker without a sheet: a sallow human face on something grey, and its hair. paint.py OUT Face | Skin | Fur"""
import sys, os, time
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, spec, body
from sculpt import fbm, noise, ridged
from project import Canvas
from fur import draw

S = body.S
WAX, ASH, BRUISE, TALLOW, DIRT = [np.array(c) for c in ((.345, .315, .285), (.215, .200, .190), (.200, .150, .155), (.560, .490, .410), (.070, .058, .050))]
TOOTH, GUM, SHINE = np.array([.560, .470, .300]), np.array([.150, .055, .050]), np.array([.95, .93, .74])


def over(c, new, k):
    k = np.reshape(np.clip(k, 0, 1), (-1, 1))
    return c * (1 - k) + new * k


def run(out, sheet):
    t0 = time.time()
    C = Canvas(spec, out, sheet)
    for name in spec.SHEETS[sheet]:
        m, P, N, ao, edge = C.part(name)
        x, y, z = P.T
        fine, wide = fbm(x * 15, y * 15, z * 15, 201, 4), fbm(x * 1.7, y * 1.7, z * 1.5, 205, 3)
        blot = np.clip(fbm(x * 3.2, y * 3.2, z * 3.2, 207, 3) * 2.0, 0, 1)
        vein = np.clip(ridged(x * 2.3, y * 2.3, z * 1.7, 209, 3) - .80, 0, 1) * 5
        crack = np.clip(ridged(x * 7, y * 7, z * 7, 211, 3) - .80, 0, 1) * 5                   # dry skin: a net of tiny cracks
        speck = np.clip(noise(x * 26, y * 26, z * 26, 213) - .52, 0, 1) * 2
        c = WAX * (1 + .10 * wide + .07 * fine)[:, None]
        c = over(c, ASH, .45 * blot)
        c = over(c, BRUISE, .20 * vein)
        c = over(c, DIRT * 1.8, .30 * speck)
        r, h, deep = .66 + .10 * wide + .08 * fine, .0022 * fine - .0030 * crack, .62
        if name in ("Head", "Jaw"):
            a, b, v = body._local(x, y, z)
            q = np.abs(a)
            front = S(.10, .0, b)
            worn = S(1.02, .985, np.hypot(a / .345, (v + .07) / np.where(v < -.07, .74, .47)) + .03 * noise(a * 6, b * 6, v * 6, 12)) * front              # where the human face ends
            c = over(c, ASH * .16, .94)                                                            # under it: the thing itself
            c = over(c, TALLOW * (1 + .22 * wide + .16 * fine)[:, None], .96 * worn)
            c = over(c, BRUISE * 1.2, .55 * worn * blot)
            c = over(c, BRUISE * .8, .60 * worn * vein)
            lip, gap = body._line(a, b)
            u = v - lip if name == "Head" else lip - gap - v
            line = S(1.10, .98, body._side(a, b)) * worn
            c = over(c, np.array([.260, .110, .100]), .75 * S(.050, .0, u) * line)                          # dry lips
            c = over(c, DIRT, .65 * S(.022, .0, u) * line)
            if name == "Head":
                for s, dz in ((-1, 0.), (1, -.030)):
                    c = over(c, BRUISE * .42, .92 * np.exp(-(np.hypot((a - s * .147) / 1.15, v - .070 - dz) / .125) ** 4) * front)
                    e = np.stack([a - s * .140, b + .225, v - .080 - dz * .6], 1)
                    d = np.linalg.norm(e, axis=1)
                    ball = (d < .074) & (e[:, 1] < .02)
                    w = np.hypot(e[:, 0], e[:, 2])
                    c[ball] = np.array([.018, .015, .014])
                    c = over(c, SHINE, ball * S(.040, .026, w))                                     # the light comes back out of them, like out of a dog's
                    r = np.where(ball, .12, r)
                pit = np.exp(-(np.hypot(q - .034, v + .165) / .024) ** 2) * front
                c = over(c, DIRT * .5, .9 * pit)
            inner = np.hypot(a / .232, (b + .05) / .292)                                             # the mouth: gums, then teeth
            wet = (inner < .985) & (np.abs(v - lip) < .24) & (b < .16) & ((u < .02) if name == "Jaw" else (u < .13)) & (b > -.36)
            wet &= (v > -.60)
            c[wet] = (GUM * (.6 + .4 * fine[:, None]))[wet]
            tooth = (np.abs(inner - 1) < .075) & (u < .012) & (u > -.13) & (body._side(a, b) < 1.02)
            t = np.arctan2(a, -(b + .05) * .8)
            n_, way = (13, -1) if name == "Head" else (12, 1)
            between = np.abs(((t / 1.10) * (n_ - 1) / 2 + (n_ - 1) / 2 + .5) % 1 - .5) * 2                      # 0 in the middle of a tooth, 1 between two
            c = over(c, TOOTH * (1 + .15 * fine - .25 * np.clip(noise(a * 30, b * 30, v * 8, 219), 0, 1))[:, None], .96 * tooth)
            c = over(c, GUM * .35, tooth * S(.72, .96, between))
            r = np.where(wet | tooth, .30, r - .12 * worn)
            h = h * (1 - .5 * worn)
        elif name == "Torso":

            import rig
            wool = np.clip(rig.ridge(P, N) * 1.3, 0, 1)
            c = over(c, ASH * .16, .92 * wool)                                                      # dark under the hair, so that no bald patch shows
            rib = np.clip(edge, 0, 1) * S(6.0, 5.6, z) * S(4.6, 4.9, z)
            c = over(c, WAX * 1.35, .35 * rib)
            c = over(c, BRUISE * .8, .38 * S(5.0, 4.3, z) * (y < .5))                              # nothing in the belly
        else:
            import rig
            c = over(c, ASH * .20, .85 * np.clip((rig.sleeve if name == "LeftArm" else rig.stocking)(P, N) * 1.2, 0, 1))
            low = S(3.4, 1.0, z) if name == "LeftArm" else S(1.6, .2, z)
            c = over(c, BRUISE * .72, .42 * low)
            c = over(c, DIRT, .72 * (S(1.0, .1, z + .25 * wide) if name == "LeftArm" else S(.55, .0, z + .2 * wide)))
            if name == "LeftArm":
                claw = np.zeros(len(P))
                for p, _ in body.FINGERS.values():
                    a0, b0 = np.array(p[2]), np.array(p[3])
                    L = np.linalg.norm(b0 - a0)
                    s = (P - a0) @ ((b0 - a0) / L)
                    claw = np.maximum(claw, S(.62, .72, s / L) * (np.linalg.norm(P - b0, axis=1) < .2))
                c = over(c, np.array([.110, .088, .066]) * (1 + .3 * fine)[:, None], .9 * claw)
                r = r * (1 - claw) + .34 * claw
        shade = .20 + .80 * np.clip(ao, 0, 1) ** .85
        c = c * (1 - deep + deep * shade)[:, None] * (1 + .16 * edge)[:, None]
        c = over(c, DIRT, .30 * np.clip(-edge, 0, 1) * (.6 + .6 * wide))                             # dirt sits in the creases
        C.col[m], C.rough[m], C.H[m] = c, r - .05 * edge, h
        print(name, m.sum(), c.mean(0).round(3), "%.1fs" % (time.time() - t0), flush=True)
    C.save()


def hair(out):
    """Lank and greasy: long thin locks that stick together, black with a little rust at the tips."""
    draw(out, [dict(root=(.020, .017, .016), tip=t) for t in ((.075, .058, .048), (.060, .050, .046), (.105, .072, .052), (.050, .044, .042)) * 2], locks=7, hairs_each=13, strays=14, gather=.028, point=.010, wild=.12, thick=(1.4, 2.8), wave=.022, seed=33, short=.42, spread=.92)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    hair(a[0]) if a[1] == "Fur" else run(a[0], a[1])
