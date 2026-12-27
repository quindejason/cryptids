# bank.py : the high snow banks that close off half of Siding Nine when only a few people play (Game/Fit, CinemaBuilders/SmallMaps, 26 Dec 2026).
#   b.sh siding9/bank.py look [names]     pictures            b.sh siding9/bank.py     SidingBank.glb and its Notes
# What the wind does with deep snow: a hollow steep face towards the players (-y), a lip that hangs over at the top, a long soft back.
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import things as T0
from things import *
T0.PROPS.clear()

LONG = 46                                                               # they stand 32 apart, so each covers the thin ends of the next
FACE = [(-13.5, -2.0), (-11.2, -.2), (-9.0, 1.0), (-7.0, 2.5), (-5.6, 4.6), (-4.8, 7.2), (-4.4, 10.0), (-4.7, 12.6), (-5.6, 14.6), (-6.0, 15.7), (-5.2, 16.7), (-3.0, 17.3), (-.2, 17.0), (3.2, 15.2),
        (7.0, 11.8), (11.0, 7.4), (14.5, 3.2), (17.5, -.4), (19.0, -2.4)]


def bank(name, seed):
    h = T(name, seed)
    r = R(seed)
    f = r.uniform(0, 6.28, 9)
    P = []
    n = 44
    for i in range(n + 1):
        u = i / n * 2 - 1
        x = u * LONG / 2
        end = max(0, 1 - abs(u) ** 5) ** .55                             # the ends run out under the neighbours
        tall = (.88 + .09 * math.sin(x * .17 + f[0]) + .05 * math.sin(x * .41 + f[1])) * (.12 + .88 * end)
        push = 1.5 * math.sin(x * .13 + f[2]) + .7 * math.sin(x * .37 + f[3]) + 3.0 * (1 - end)
        lip = .55 + .45 * math.sin(x * .22 + f[4])                       # in some places the lip has broken off
        row = []
        for j, (y, z) in enumerate(FACE):
            if 8 <= j <= 10:
                y += 2.2 * (1 - lip)
            if j <= 5:                                                   # what fell down lies at the foot
                y -= (1.6 + 1.4 * math.sin(x * .31 + f[5])) * (1 - j / 6); z += .5 * (1 - lip) * (j > 1)
            z += .16 * math.sin(x * .9 + j * 1.3 + f[6]) + .10 * math.sin(x * 1.7 - j * 2.1 + f[7])
            y += .22 * math.sin(x * .7 + j * .9 + f[8])
            row.append(V(x, y * (.55 + .45 * end) + push, z * tall if z > 0 else z))
        P.append(row)
    loft(h.s, P, SNOW, (False, False), False)
    for k in range(7):                                                   # lumps that broke off the lip
        x = r.uniform(-LONG * .4, LONG * .4)
        w = r.uniform(1.0, 2.6)
        h.heap(x, -12.4 + r.uniform(-1.6, 1.8), -.35, w, w * r.uniform(.6, .9), w * r.uniform(.35, .6), None, seed + k, rows=5, n=10, yaw=r.uniform(0, 180))
    return h.shapes()


@prop
def SnowBank1():
    return bank("SnowBank1", 7)


@prop
def SnowBank2():
    return bank("SnowBank2", 23)


forge.SHADE[""] = dict(ground=True, reach=3.0, dirt=.12, mud=(.62, .64, .68), wet=.1, low=0.0)
if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    forge.main("SidingBank", T0.PROPS, a, out, "siding", views={})
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "SidingBankNotes.luau"), by="art/source/siding9/bank.py")
