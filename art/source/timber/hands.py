"""What you hold while you work on something with your own hands (Client/Work): a wheel nut and its brace, battery clamps, a single plug, a funnel, matches,
a tamping rod, a small spade, a fuse panel with its switch, and a heap that is earth or snow.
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


def fuse(s, at):                             # a paper cartridge between two brass caps, lying along x
    x, y, z = at
    lathe(s, (x - .42, y, z), (1, 0, 0), [(0, .0), (.0, .15), (.02, .175), (.17, .175), (.18, .15), (.66, .15), (.67, .175), (.82, .175), (.84, .15), (.84, .0)], BRASS, 16)
    lathe(s, (x - .235, y, z), (1, 0, 0), [(0, .155), (.0, .163), (.47, .163), (.47, .155)], PAPER, 16)


@prop
def HandFuse():
    s = Shape("HandFuse_Solid", 3)
    fuse(s, (0, 0, 0))
    return [s]


def panel(n, full):                          # what is behind the little door: three fuses on the left, the main switch on the right (as you see it)
    s = Shape(n + "_Solid", 3)
    s.box((3.5, .1, 2.75), (0, -.16, 0), BLACK)
    for z in (-1.33, 1.33):
        s.box((3.62, .3, .12), (0, -.05, z), IRON)
    for x in (-1.78, 1.78):
        s.box((.12, .3, 2.78), (x, -.05, 0), IRON)
    for x in (-1.55, 1.55):
        for z in (-1.12, 1.12):
            lathe(s, (x, -.11, z), (0, 1, 0), [(0, .075), (.03, .07), (.05, .03), (.05, 0)], STEEL, 8)
    for z in (-.8, 0, .8):                   # clips that hold a fuse, and the bars that feed them
        for e in (-1, 1):
            x = .62 + e * .34
            s.box((.16, .05, .3), (x, -.085, z), BRASS)
            for f in (-1, 1):
                s.box((.14, .24, .035), (x, .03, z + f * .19), BRASS)
        s.box((.5, .03, .4), (.62, -.1, z), PAPER)
        if full:
            fuse(s, (.62, .06, z))
    s.box((.12, .05, 1.95), (1.2, -.09, 0), COPPER)
    s.box((.12, .05, 1.95), (.06, -.09, 0), COPPER)
    for z in (-.8, 0, .8):
        s.box((.2, .045, .1), (1.07, -.09, z), COPPER)
        s.box((.12, .045, .1), (.15, -.09, z), COPPER)
    s.box((1.05, .07, 1.95), (-.95, -.09, .05), BOARDS)
    for e in (-1, 1):                        # the switch: hinges below, jaws above
        x = -.95 + e * .27
        for f in (-1, 1):
            s.box((.045, .3, .24), (x + f * .07, .06, -.68), BRASS)
            s.box((.045, .26, .26), (x + f * .07, .06, .6), BRASS)
        s.box((.24, .05, .3), (x, -.05, -.68), BRASS)
        s.box((.24, .05, .32), (x, -.05, .6), BRASS)
        lathe(s, (x - .12, .11, -.68), (1, 0, 0), [(0, .0), (0, .05), (.24, .05), (.24, 0)], STEEL, 8)
        s.tube([(x, -.07, .74), (x, -.07, 1.0), (x, -.07, 1.3)], [.05, .05, .05], COPPER, 7)
        s.tube([(x, -.07, -.82), (x, -.07, -1.0), (x, -.07, -1.3)], [.05, .05, .05], COPPER, 7)
    return [s]


@prop
def HandPanel():
    return panel("HandPanel", False)


@prop
def HandPanelFull():
    return panel("HandPanelFull", True)


@prop
def HandKnife():                             # the two blades of the main switch and its handle. Turns round x at its foot
    s = Shape("HandKnife_Solid", 3)
    for e in (-1, 1):
        s.box((.05, .13, 1.45), (e * .27, 0, .7), COPPER)
    s.box((.72, .15, .16), (0, .02, 1.36), BLACK)
    s.tube([(0, .06, 1.36), (0, .2, 1.4), (0, .3, 1.42)], [.05, .06, .06], STEEL, 8)
    s.tube([(0, .28, 1.42), (0, .32, 1.42), (0, .55, 1.44), (0, .8, 1.45), (0, .86, 1.45)], [.07, .12, .1, .13, .07], YELLOW, 12)
    return [s]


@prop
def HandLoop():                              # a goat's lead: a wide open ring of twisted rope that runs through a small brass eye, its end goes off to your hand. Looks along y
    s = Shape("HandLoop_Solid", 3)
    def twist(pts, r):                       # three strands round each other
        P = np.asarray(pts, float)
        T = np.gradient(P, axis=0)
        T /= np.linalg.norm(T, axis=1)[:, None]
        long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
        up = np.tile([0., 1., 0.], (len(P), 1))
        a = np.cross(T, up)
        a /= np.linalg.norm(a, axis=1)[:, None]
        b = np.cross(T, a)
        for k in range(3):
            w = long * 14 + k * 2 * math.pi / 3
            s.tube(P + r * .52 * (a * np.cos(w)[:, None] + b * np.sin(w)[:, None]), r * .62, PAPER, 5)
    f = -.6                                  # where the eye sits
    a = np.linspace(f + .06, f + 2 * math.pi - .02, 60)
    twist([(.86 * math.cos(t), .07 * math.sin(2 * t), .66 * math.sin(t)) for t in a], .05)
    e = V(.86 * math.cos(f), 0, .66 * math.sin(f))
    ring(s, e, (.55, .15, .8), .085, .03, BRASS, 16, 6)
    t = np.linspace(0, 1, 34)
    twist(np.stack([e[0] + 1.35 * t, .16 * np.sin(t * 4), e[2] - .25 * t - .75 * t ** 2], 1), .05)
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
