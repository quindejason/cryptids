"""What you hold while you work on something with your own hands (Client/Work): a wheel nut and its brace, battery clamps, a single plug, a funnel, matches,
a tamping rod, a small spade, and a heap that is earth or snow.
  bf.sh timber/hands.py look [names]     pictures
  TINY=1 bf.sh timber/hands.py           HandKit.glb and its pieces. The skins come from ForkLogTruck, which is in the place already. The heap takes the ground's own.
Everything looks along +y here, which arrives in Roblox as +Z: towards whoever does the work."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import crummy
from crummy import *
import things
things.PROPS.clear()
NOTES.clear()


@prop
def HandNut():
    s = Shape("HandNut_Solid", 3)
    lathe(s, (0, -.02, 0), (0, 1, 0), [(0, .27), (.05, .27), (.06, .2)], STEEL, 16)
    lathe(s, (0, .02, 0), (0, 1, 0), [(0, .2), (.03, .225), (.19, .225), (.24, .18)], STEEL, 6)
    lathe(s, (0, .2, 0), (0, 1, 0), [(0, .1), (.13, .1), (.16, .07)], IRON, 10)
    return [s]


@prop
def HandBrace():                             # its socket sits on the nut, and it turns round y
    s = Shape("HandBrace_Solid", 3)
    lathe(s, (0, .08, 0), (0, 1, 0), [(0, .27), (.02, .3), (.4, .3), (.48, .13)], IRON, 14)
    s.tube([(0, .5, 0), (0, .68, 0), (0, .78, .06), (0, .84, .2), (0, .86, .4), (0, .86, 1.5)], .085, IRON, 8)
    s.tube([(0, .86, 1.42), (0, .86, 1.5), (0, .86, 1.95), (0, .86, 2.0)], [.09, .125, .125, .1], BLACK, 10)
    return [s]


def clamp(n):
    s = Shape(n + "_Solid", 3)
    ring(s, (0, 0, 0), (0, 0, 1), .19, .062, STEEL, 16, 6, 1.0, .88, .38)
    for e in (-1, 1):
        s.box((.07, .26, .16), (e * .07, .28, 0), STEEL)
    lathe(s, (-.17, .32, 0), (1, 0, 0), [(0, .06), (.05, .06), (.06, .03), (.28, .03), (.29, .06), (.34, .06)], IRON, 6)
    s.tube([(0, -.16, 0), (0, -.3, .03), (0, -.42, .1)], [.07, .1, .1], PAPER, 8)
    return [s]


@prop
def HandClampA():
    return clamp("HandClampA")


@prop
def HandClampB():
    return clamp("HandClampB")


@prop
def HandPlug():                              # screwed in along -y, its tip away from you
    s = Shape("HandPlug_Solid", 3)
    lathe(s, (0, -.42, 0), (0, 1, 0), [(0, .035), (.02, .1), (.34, .1), (.35, .17), (.42, .17)], STEEL, 12)
    lathe(s, (0, 0, 0), (0, 1, 0), [(0, .2), (.02, .22), (.2, .22), (.22, .19)], STEEL, 6)
    lathe(s, (0, .2, 0), (0, 1, 0), [(0, .13), (.08, .14), (.14, .115), (.2, .13), (.26, .11), (.32, .12), (.5, .09), (.51, .045), (.62, .045)], PAPER, 12)
    return [s]


@prop
def HandFunnel():                            # stands on its spout, open at the top
    s = Shape("HandFunnel_Solid", 4)
    lathe(s, (0, 0, 0), (0, 0, 1), [(0, .1), (.5, .13), (.56, .18), (1.05, .62), (1.09, .66), (1.12, .64), (1.07, .6), (.6, .17), (.52, .11)], TIN, 18)
    return [s]


@prop
def HandMatch():                             # its head up
    s = Shape("HandMatch_Solid", 3)
    s.box((.05, .05, 1.0), (0, 0, .5), FRESH)
    s.tube([(0, 0, .95), (0, 0, 1.0), (0, 0, 1.08), (0, 0, 1.13)], [.035, .055, .05, .015], COPPER, 8)
    return [s]


@prop
def HandMatchbox():                          # its rough side towards you
    s = Shape("HandMatchbox_Solid", 3)
    s.box((1.5, .3, .84), (0, 0, 0), PAPER)
    s.box((1.46, .02, .62), (0, .155, 0), BARK)
    s.box((1.3, .24, .74), (.22, 0, 0), FRESH)
    return [s]


@prop
def HandRod():                               # a tamping rod, its foot at the origin
    s = Shape("HandRod_Solid", 4)
    s.tube([(0, 0, 0), (0, 0, .04), (0, 0, .5), (0, 0, .56), (0, 0, 3.2), (0, 0, 3.26)], [.12, .15, .15, .1, .1, .08], TIMBER, 10)
    lathe(s, (0, 0, .3), (0, 0, 1), [(0, .16), (.02, .165), (.1, .165), (.12, .16)], COPPER, 12)
    return [s]


@prop
def HandSpade():                             # its edge at the origin, down
    s = Shape("HandSpade_Solid", 4)
    n = 9
    for w in (0, 1):
        g = []
        for i in range(5):
            t = i / 4
            half = .06 + .36 * min(1, (t * 2.2) ** .6)
            g.append([V(half * (2 * j / (n - 1) - 1), .1 * (2 * j / (n - 1) - 1) ** 2 + .03 * w, 1.0 * t) for j in range(n)])
        for a, b in zip(g, g[1:]):
            for j in range(n - 1):
                q = [a[j], a[j + 1], b[j + 1], b[j]]
                nn = unit(np.cross(q[1] - q[0], q[3] - q[0]))
                want = 1 if w else -1
                f = (0, 1, 2, 3) if nn[1] * want > 0 else (3, 2, 1, 0)
                uv = [(p[2] / 3, STEEL[0] + (STEEL[1] - STEEL[0]) * (.5 + p[0])) for p in q]
                s.add(q, [nn * (1 if nn[1] * want > 0 else -1)] * 4, [f], [tuple(uv[i] for i in f)])
    s.tube([(0, .02, .82), (0, .05, 1.0), (0, .06, 1.3)], [.05, .085, .085], IRON, 8)
    s.tube([(0, .06, 1.2), (0, .06, 2.1), (0, .06, 2.5), (0, .06, 2.56)], [.07, .075, .095, .06], TIMBER, 10)
    return [s]


@prop
def HandHeap():                              # lies on the ground (z = 0): earth or snow, as Client/Work says
    s = Shape("HandHeap_Solid", 3)
    r = np.random.default_rng(7)
    ph = r.uniform(0, 6.28, (6, 2))
    M, N = 9, 28
    def at(i, j):
        t, a = i / M, 2 * math.pi * j / N
        wob = sum(.07 / (k + 1) * math.sin((k + 2) * a + ph[k, 0]) for k in range(5))
        rad = t * (1 + wob)
        h = .46 * (1 - t * t) ** 1.25
        lump = .05 * math.sin(7 * rad * math.cos(a) + ph[0, 1]) * math.cos(6 * rad * math.sin(a) + ph[1, 1]) + .035 * math.sin(13 * rad * math.cos(a) + ph[2, 1]) * math.sin(12 * rad * math.sin(a) + ph[3, 1])
        return V(.95 * rad * math.cos(a), .8 * rad * math.sin(a), max(0, h + lump * (1 - t ** 3)) - (.06 if i == M else 0))
    P = [[at(i, j) for j in range(N + 1)] for i in range(M + 1)]
    nor = {}
    for i in range(1, M):
        for j in range(N + 1):
            a, b = P[i + 1][j] - P[i - 1][j], P[i][(j + 1) % N] - P[i][(j - 1) % N]
            nor[i, j] = unit(np.cross(a, b))
    for j in range(N + 1):
        nor[0, j], nor[M, j] = V(0, 0, 1), unit(nor[M - 1, j] * V(1.4, 1.4, .5))
    for i in range(M):
        for j in range(N):
            c = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            if i == 0:
                c = c[:3]
            q = [P[x][y] for x, y in c]
            f = tuple(range(len(c)))
            if np.cross(q[1] - q[0], q[2] - q[0])[2] < 0:
                f = f[::-1]
            uv = [(p[0] / 2, .5 + p[1] / 4) for p in q]
            s.add(q, [nor[k] for k in c], [f], [tuple(uv[k] for k in f)])
    return [s]


if __name__ == "__main__":
    main("timber", "HandKit")
