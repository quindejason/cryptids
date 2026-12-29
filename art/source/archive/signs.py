# signs.py : the signs of the lobby that ask for something (Brady, 28 Dec 2026, 21:30: "make the group sign, plus sign, and the like sign bigger and
# more legible and attention drawing"). They replace the small Placard of games.py.
#   b.sh archive/signs.py look [names]     pictures            b.sh archive/signs.py     ArchiveSigns.glb, ArchiveSignsNotes.luau
# One stand for all of them: two iron posts, a dark board that is written on in the game (mark "card"), a hoop over it. In the hoop hangs a round lamp of
# coloured glass with a black iron symbol on both its faces. The lamp is a prop of its own, (0, 0, 0) = the hook it hangs from (mark "hook" of the
# stand): Client/Hall lets it swing. Dark board and pale letters, because pale paper washes out in the hall's light.
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from words import *
PROPS.clear()
DARK, DARKL = dye("Paint", (34, 40, 38), .06), dye("Paint", (58, 62, 58), .08)
BOARD = dye("Paint", (20, 32, 30), .03)
BLACKI = dye("Paint", (16, 15, 15), .03)
W, H, FOOT = 4.4, 2.7, 1.15                                 # the board that is written on, and how high its lower edge is
P = W / 2 + .3                                              # the posts, from the middle
SPRING, R = FOOT + H + 1.45, 1.42                           # where the hoop turns round; the round lamp
HOOK = SPRING + P - .16


@prop
def SignStand():
    h = House("SignStand", 220); s = h.s
    for x in (-P, P):
        lathe(s, (x, 0, 0), UP, [(0, .5), (.07, .56), (.14, .52), (.2, .3), (.3, .16), (.42, .13)], DARK, 12)
        for y in (-1, 1):                                                                         # a foot to the front and to the back, or it would tip over
            s.tube([V(x, y * .1, .34), V(x, y * .62, .22), V(x, y * 1.0, .1), V(x, y * 1.12, .07)], [.1, .09, .075, .09], DARK, 7)
        lathe(s, (x, 0, .4), UP, [(0, .15), (.08, .11), (FOOT - .72, .1), (FOOT + H - .5, .1), (FOOT + H - .44, .17), (FOOT + H - .32, .17), (FOOT + H - .26, .1), (SPRING - .4, .09)], DARK, 9)
        for z in (FOOT - .25, FOOT + H + .03):
            ring(s, (x, 0, z), (0, 0, 1), .15, .035, BRASS, 12, 5)
    A = np.linspace(0, math.pi, 15)                                                               # the hoop
    s.tube([V(P * math.cos(a), 0, SPRING + P * math.sin(a)) for a in A], [.1] * 15, DARK, 7)
    for e in (-1, 1):                                                                             # and a scroll in each lower corner of it
        pts = [V(e * (P - .02), 0, SPRING - .75), V(e * (P - .3), 0, SPRING - .95), V(e * (P - .62), 0, SPRING - 1.12), V(e * (P - .95), 0, SPRING - 1.08), V(e * (P - 1.05), 0, SPRING - .88), V(e * (P - .88), 0, SPRING - .78)]
        s.tube(pts, [.05, .05, .05, .045, .04, .05], DARKL, 6)
    lathe(s, (0, 0, SPRING + P - .06), UP, [(0, .12), (.06, .17), (.14, .19), (.2, .12), (.27, .08), (.36, .13), (.46, .11), (.56, .02)], BRASS, 10)   # the knob on its top
    ring(s, (0, 0, HOOK), (0, 1, 0), .085, .03, BRASS, 12, 5)                                      # the eye the lamp hangs in
    s.box((2 * P - .16, .16, .14), (0, 0, FOOT - .12), DARK, cut=.03)
    s.box((2 * P - .16, .16, .14), (0, 0, FOOT + H + .12), DARK, cut=.03)
    s.box((W + .2, .14, H + .16), (0, .02, FOOT + H / 2), WAL2, cut=.03)                           # the board in its frame
    s.box((W, .03, H), (0, -.055, FOOT + H / 2), BOARD, cut=0, hide=((1, 1),))
    for x in (-1, 1):
        s.box((.13, .1, H + .16), (x * (W / 2 + .045), -.08, FOOT + H / 2), BRASSD, cut=.03)
        s.box((W - .04, .1, .13), (0, -.08, FOOT + H / 2 + x * (H / 2 + .015)), BRASSD, cut=.03)
    h.solid((0, 0, FOOT + H / 2 - .6), (2 * P + .3, .5, FOOT + H + 1.2 - .4))
    h.note("card", V(0, -.075, FOOT + H / 2), (W - .1, .02, H - .12), np.eye(3), "")
    h.mark("hook", (0, 0, HOOK), 0, (.1, .1, .1))
    return h.shapes()


def lamp(s):
    """The round lamp without its symbol: a brass rim, glass on both faces, and what it hangs from."""
    c = -.3 - R
    ring(s, (0, 0, -.07), (1, 0, 0), .08, .026, BRASSD, 10, 5)
    lathe(s, (0, 0, -.34), UP, [(0, .2), (.05, .17), (.1, .09), (.2, .05)], BRASS, 9)
    lathe(s, (0, .19, c), OUT, [(0, R - .16), (.02, R - .02), (.08, R + .04), (.3, R + .04), (.36, R - .02), (.38, R - .16), (0, R - .16)], BRASS, 28, caps=False)   # the rim
    for y, n in ((-.15, OUT), (.15, -OUT)):
        lathe(s, (0, y, c), n, [(0, R - .14), (.025, R * .6), (.035, .002)], GLOW, 28)
    for i in range(12):                                                                           # rivets round the rim
        a = i * math.pi / 6 + .26
        lathe(s, (math.cos(a) * (R + .035), 0, c + math.sin(a) * (R + .035)), V(math.cos(a), 0, math.sin(a)), [(0, .05), (.025, .045), (.045, .01)], BRASSD, 7)
    return c


def faces(s, c, draw):
    """The symbol on the front and on the back, the right way round on both."""
    for m, y in ((np.eye(3), -.2), (Z(180), .2)):
        draw(m, V(0, y, c))


@prop
def SignGroup():
    """Three people, the middle one in front."""
    h = House("SignGroup", 221); s = h.s
    c = lamp(s)
    def one(m, o, x, z, k, y):
        at = o + m @ V(x, -y, z)
        lathe(s, at + m @ V(0, 0, .42 * k), m @ OUT, [(-.02, .27 * k), (.05, .27 * k), (.09, .22 * k), (.1, .002)], BLACKI, 16)
        n = 12
        A = np.linspace(0, math.pi, n + 1)                                                        # shoulders: half a round, on a short straight foot
        top = [V(.46 * k * math.cos(a), 0, -.42 * k + .5 * k * math.sin(a)) for a in A] + [V(-.46 * k, 0, -.6 * k), V(.46 * k, 0, -.6 * k)]
        front = [at + m @ (p + V(0, -.09, 0)) for p in top]
        rear = [at + m @ (p + V(0, .03, 0)) for p in top]
        def work():
            mid = at + m @ V(0, -.09, -.3 * k)
            for i in range(len(top)):
                j = (i + 1) % len(top)
                poly(s, [front[i], front[j], mid], m @ OUT, BLACKI)
                poly(s, [front[i], front[j], rear[j], rear[i]], m @ ((top[i] + top[j]) / 2 - V(0, 0, -.3 * k)), BLACKI)
        s._one(work)
    def draw(m, o):
        for e in (-1, 1):
            one(m, o, e * .66, -.02, .78, 0)
        one(m, o, 0, -.06, 1.12, .07)
    faces(s, c, draw)
    return h.shapes()


@prop
def SignLike():
    """A thumb, up."""
    h = House("SignLike", 222); s = h.s
    c = lamp(s)
    def draw(m, o):
        def slab(wide, high, x, z, y=0, tilt=0, thick=.13, cut=.05):
            s.box((wide, thick, high), o + m @ V(x, -.02 - y, z), BLACKI, m @ np.array(Y_(tilt)), cut=cut)
        slab(.3, .98, -.68, -.34)                                                                 # the cuff,
        slab(.55, .94, -.2, -.33)                                                                 # the palm,
        for i, (wide, x) in enumerate(((.62, .37), (.68, .4), (.64, .38), (.52, .32))):             # four fingers, each a little apart from the next,
            slab(wide, .215, x, .035 - i * .245, .015, cut=.06)
        s.tube([o + m @ V(x, -.05, z) for x, z in ((-.3, .0), (-.17, .28), (-.02, .56), (.02, .8), (.01, .9))], [.18, .19, .165, .16, .1], BLACKI, 9)   # the thumb
    faces(s, c, draw)
    return h.shapes()


def Y_(deg):
    a = math.radians(deg)
    return [[math.cos(a), 0, math.sin(a)], [0, 1, 0], [-math.sin(a), 0, math.cos(a)]]


@prop
def SignPlus():
    """A plus."""
    h = House("SignPlus", 223); s = h.s
    c = lamp(s)
    def draw(m, o):
        s.box((1.56, .14, .5), o + m @ V(0, -.02, 0), BLACKI, m, cut=.05)
        for e in (-1, 1):
            s.box((.5, .14, .56), o + m @ V(0, -.02, e * .5), BLACKI, m, cut=.05)
    faces(s, c, draw)
    return h.shapes()


KNIGHT = [(-.74, -1.0), (.74, -1.0), (.74, -.78), (.58, -.7), (.5, -.56), (.58, -.3), (.64, 0), (.61, .3), (.5, .58), (.32, .78), (.14, .88), (.06, 1.1), (-.06, .86), (-.24, .74),
          (-.42, .52), (-.62, .26), (-.84, .04), (-.88, -.1), (-.78, -.24), (-.62, -.25), (-.46, -.13), (-.24, -.1), (-.04, -.06), (-.14, -.28), (-.36, -.46), (-.5, -.6), (-.58, -.7), (-.74, -.78)]


@prop
def SignChess():
    """A knight, for the tables with a game on them (Brady, 29 Dec 2026: "advertise that u can play chess")."""
    from mathutils.geometry import tessellate_polygon
    h = House("SignChess", 224); s = h.s
    c = lamp(s)
    k = .97
    tris = tessellate_polygon([[(x, z, 0) for x, z in KNIGHT]])
    def draw(m, o):
        at = lambda i, y: o + m @ V(KNIGHT[i][0] * k, y, KNIGHT[i][1] * k - .03)
        def work():
            for t in tris:
                poly(s, [at(i, -.09) for i in t], m @ OUT, BLACKI)
            for i in range(len(KNIGHT)):
                j = (i + 1) % len(KNIGHT)
                e = at(j, 0) - at(i, 0)
                poly(s, [at(i, -.09), at(j, -.09), at(j, .03), at(i, .03)], np.cross(e, m @ OUT) * -1, BLACKI)
        s._one(work)
        lathe(s, o + m @ V(-.3, -.085, .36), m @ OUT, [(0, .1), (.02, .085), (.024, .002)], GLOW, 12)      # its eye: the light comes through
        s.tube([o + m @ V(x, -.085, z) for x, z in ((.16, .62), (.34, .36), (.4, .06), (.36, -.24))], [.022, .03, .03, .02], GLOW, 5)      # and one line of the mane
    faces(s, c, draw)
    return h.shapes()


SHADES = {n: dict(ground=False, moss=0, dirt=0, reach=1.0, deep=1.0) for n in PROPS}
VIEWS = {n: ((-.35, -1, .1),) for n in PROPS}
VIEWS["SignStand"] = ((-.5, -1, .15), (.7, 1, .2))

if __name__ == "__main__":
    go("ArchiveSigns", VIEWS, SHADES)
