# signal.py : the signal fires of Siding Nine (Scenarios/Wendigo, 26 Dec 2026). One stands on every rope that has work tonight.
#   b.sh siding9/signal.py look [names]     pictures            b.sh siding9/signal.py     SidingSignal.glb and its Notes
# Split logs laid crosswise, long poles leaned together over them like a tent, birch bark and brushwood in the gap at the front (-y).
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import things as T0
from things import *
T0.PROPS.clear()


@prop
def SignalFire():
    """5.6 wide, 9 high. The gap with the kindling looks to -y at z = 1.5: that is where the match goes."""
    h = T("SignalFire", 91); s = h.s; r = h.r
    for i in range(11):                                                  # stones in a ring, pressed into the snow
        a = 2 * math.pi * i / 11 + .2
        k = r.uniform(.62, .95)
        h.s.box((k * 1.25, k, k * .8), (3.05 * math.cos(a), 3.05 * math.sin(a), .22), dye("Rock", (128, 130, 136), .16), Z(math.degrees(a) + 90 + r.uniform(-14, 14)) @ X(r.uniform(-8, 8)), cut=.2)
    for row in range(5):                                                 # the crib: two logs one way, two the other
        z, w = .42 + row * .60, 1.62 - row * .10
        for e in (-1, 1):
            a, b = V(-2.15 + r.uniform(-.2, .1), e * w, z), V(2.15 + r.uniform(-.1, .2), e * w + r.normal(0, .05), z)
            if row % 2:
                a, b = V(a[1], a[0], a[2]), V(b[1], b[0], b[2])
            q = r.uniform(.29, .35)
            s.tube([a, (a + b) / 2 + V(0, 0, r.normal(0, .02)), b], [q, q * .97, q * .92], LOGW, 10, caps=False)
            for c, d in ((a, a - b), (b, b - a)):
                lathe(s, c, unit(d), [(-.02, q * .98), (0, q * .9), (.02, q * .5), (.02, .01)], PALEW, 10)
    n = 13                                                               # the poles. At the front one is missing
    for i in range(n):
        a = -math.pi / 2 + .42 + (2 * math.pi - .84) * i / (n - 1)
        q = r.uniform(.13, .2)
        foot = V(2.35 * math.cos(a), 2.35 * math.sin(a), .15)
        top = V(-.35 * math.cos(a) + r.normal(0, .1), -.35 * math.sin(a) + r.normal(0, .1), r.uniform(7.6, 9.0))
        s.tube([foot, foot + (top - foot) * .5 + V(r.normal(0, .06), r.normal(0, .06), 0), top], [q * 1.15, q, q * .7], LOGW if i % 3 else DARKW, 7)
    for i in range(3):                                                   # rope round their necks
        ring(s, (0, 0, 6.7 + i * .15), (.05 * (-1) ** i, .04, 1), .62 - i * .03, .085, ROPE, 16, 6)
    for i in range(34):                                                  # brushwood inside, thicker towards the front
        a, d = r.uniform(0, 6.28), 1.15 * r.uniform(0, 1) ** .5
        o = V(d * math.cos(a), d * math.sin(a) - .25, r.uniform(.4, 1.1))
        e = o + V(r.uniform(-.9, .9), r.uniform(-.9, .6), r.uniform(.5, 2.0))
        s.tube([o, (o + e) / 2 + V(r.normal(0, .07), r.normal(0, .07), 0), e], [.05, .04, .015], DARKW, 4)
    for i in range(9):                                                   # curls of birch bark: they burn even wet
        x = r.uniform(-.95, .95)
        ring(s, (x, -1.5 + r.uniform(-.15, .2), 1.15 + r.uniform(0, .75)), (r.uniform(-1, 1), r.uniform(-.4, .4), r.uniform(-.3, .3)), r.uniform(.13, .22), .05, PAPER, 10, 5, arc=.8)
    for e in (-1, 1):                                                    # snow on the ends of the upper logs
        for q in (-1, 1):
            h.heap(q * 1.8, e * 1.22, 3.0, .85, .46, .26, None, 3, rows=5, n=12); h.heap(q * 1.32, e * 1.95, 2.42, .46, .7, .26, None, 5, rows=5, n=12)
    h.patch(0, 0, -.12, 8.4, 7.8, .5, seed=41)
    h.solid((0, 0, 2.0), (4.4, 4.4, 4.2))
    return h.shapes()


forge.SHADE[""] = dict(ground=True, reach=2.4, dirt=.25, mud=(.62, .64, .68), wet=.2, low=0.0)
if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    forge.main("SidingSignal", T0.PROPS, a, out, "siding", views={})
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "SidingSignalNotes.luau"), by="art/source/siding9/signal.py")
