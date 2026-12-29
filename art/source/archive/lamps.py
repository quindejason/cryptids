# lamps.py : three more lights for a survivor's hand, each with a shape of its own (Brady, 28 Dec 2026: better cosmetics, flashlights
# first, "clearly different models and beams", earned with Evidence).
#   b.sh archive/lamps.py look [names]     pictures            b.sh archive/lamps.py     HandLamps.glb, HandLampsNotes.luau
# Each stands on (0, 0, 0) and shines along -y, like everything here. In the hand it is carried upright (Client/Night, a look with `kit`),
# by its handle on top, or by its body where the look says so (`hold`). No real make.
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from words import *
PROPS.clear()                                 # hall.py, things.py and games.py have their own files
OLIVE, OLIVED = dye("Paint", (88, 94, 62), .07), dye("Paint", (58, 62, 44), .07)
ENAMEL, ENAMELD = dye("Paint", (146, 36, 30), .06), dye("Paint", (36, 34, 34), .05)
CHROME = dye("Paint", (176, 178, 176), .04)
FRONT = V(0, -1, 0)


def glass(s, at, r):
    """The glass, a little domed, and lit: the game makes it glow."""
    lathe(s, at, FRONT, [(0, r), (.014, r * .86), (.026, r * .62), (.034, r * .34), (.038, r * .12)], GLOW, 16)
    e, y = r * .14, at[1] - .0378                                                                 # its middle is a flat piece: a fan of slivers there came out with dark wedges
    quad(s, (at[0] - e, y, at[2] - e), (at[0] + e, y, at[2] - e), (at[0] + e, y, at[2] + e), (at[0] - e, y, at[2] + e), FRONT, GLOW)


@prop
def AngleLamp():
    """A service light of the forties: a round body to clip on a belt, the head at a right angle on top, so that it shines ahead while it
    hangs on you. Held by its body."""
    h = House("AngleLamp", 201); s = h.s
    lathe(s, (0, 0, 0), UP, [(0, .15), (.02, .2), (.1, .2), (.12, .185), (.17, .185), (.19, .2)], OLIVED, 14)                      # the cap underneath, knurled by its two steps
    body = [(.19, .2)]
    for i in range(5):                                                                                                             # ribs to hold it by
        z = .26 + i * .1
        body += [(z, .2), (z + .02, .212), (z + .05, .212), (z + .07, .2)]
    lathe(s, (0, 0, 0), UP, body + [(.86, .2), (.9, .215), (.96, .215)], OLIVE, 14)
    lathe(s, (0, 0, 0), UP, [(.96, .215), (.98, .235), (1.34, .235), (1.4, .2), (1.43, .12), (1.44, .002)], OLIVE, 14)             # the house of the head
    lathe(s, (0, -.14, 1.18), FRONT, [(0, .2), (.1, .2), (.12, .24), (.2, .27), (.27, .27)], OLIVE, 14)                           # the head, forward
    lathe(s, (0, -.41, 1.18), FRONT, [(0, .27), (.01, .285), (.07, .285), (.08, .27), (.085, .235)], OLIVED, 14)                  # its ring, screwed on
    glass(s, V(0, -.47, 1.18), .24)
    s.box((.07, .12, .26), (.2, -.02, .62), OLIVED, cut=.02, hide=((0, -1),))                                                      # the switch at the side,
    s.box((.05, .07, .09), (.245, -.02, .68), STEEL, cut=.015, hide=((0, -1),))                                                    # its slide,
    lathe(s, (.215, -.02, .44), V(1, 0, 0), [(0, .035), (.03, .035), (.045, .02), (.047, .002)], STEEL, 8)                         # and the button to signal with
    s.box((.16, .025, .66), (0, .225, .9), STEEL, cut=.008)                                                                        # the clip at the back
    s.box((.16, .06, .06), (0, .21, 1.2), STEEL, cut=.01)
    ring(s, (0, 0, -.005), (1, 0, 0), .09, .018, STEEL, 12, 4, arc=.5, start=math.pi)                                             # a loop underneath
    h.solid((0, 0, .72), (.5, .5, 1.44))
    return h.shapes()


@prop
def BoxLamp():
    """A lantern on a six volt battery, the kind that stood in every boat house: an enamelled box, a wide head on its front, a wire
    handle over the top. Carried by the handle."""
    h = House("BoxLamp", 202); s = h.s
    s.box((.62, .62, .66), (0, 0, .35), ENAMEL, cut=.05)
    s.box((.66, .66, .05), (0, 0, .045), ENAMELD, cut=.015)                                                                        # a foot,
    s.box((.66, .66, .07), (0, 0, .7), ENAMELD, cut=.02)                                                                           # and the lid, with its two screws
    for x in (-1, 1):
        lathe(s, (x * .22, .2, .735), UP, [(0, .045), (.03, .045), (.04, .03), (.042, .002)], STEEL, 8)
    lathe(s, (0, -.31, .4), FRONT, [(0, .17), (.05, .19), (.11, .25), (.2, .33), (.24, .345)], CHROME, 16)                         # the bell of the head
    lathe(s, (0, -.55, .4), FRONT, [(0, .345), (.012, .36), (.06, .36), (.07, .345), (.075, .31)], ENAMELD, 16)                    # the ring that holds the glass
    glass(s, V(0, -.6, .4), .315)
    lathe(s, (0, -.05, .735), UP, [(0, .06), (.02, .06), (.03, .035), (.08, .035), (.09, .05), (.1, .002)], STEEL, 8)              # the switch on the lid
    for x in (-1, 1):                                                                                                              # the ears of the handle
        s.box((.03, .1, .14), (x * .33, 0, .76), STEEL, cut=.008)
    ring(s, (0, 0, .8), (0, 1, 0), .33, .022, IRON, 16, 5, arc=.5, start=0)                                                        # the handle, over the top
    lathe(s, (-.1, 0, 1.13), V(1, 0, 0), [(0, .04), (.02, .05), (.18, .05), (.2, .04)], WALD, 8)                                   # turned wood where the hand is
    h.solid((0, 0, .38), (.66, .66, .76))
    return h.shapes()


@prop
def CarbideLamp():
    """A miner's lamp of brass: water above, carbide below, a small flame in front of a polished dish. Older than anything else here, and
    the only one that burns. Carried by its handle."""
    h = House("CarbideLamp", 203); s = h.s
    lathe(s, (0, 0, 0), UP, [(0, .17), (.02, .225), (.06, .24), (.3, .24), (.33, .225)], BRASS, 14)                                # the pot for the carbide
    lathe(s, (0, 0, 0), UP, [(.33, .225), (.335, .25), (.41, .25), (.415, .225)], BRASSD, 14)                                      # where the two halves screw together
    lathe(s, (0, 0, 0), UP, [(.415, .225), (.44, .235), (.66, .235), (.72, .2), (.76, .12), (.77, .002)], BRASS, 14)               # the water
    lathe(s, (0, .06, .77), UP, [(0, .05), (.05, .05), (.06, .03), (.1, .03)], BRASSD, 8)                                          # the cap to fill it,
    s.box((.2, .035, .03), (.02, -.08, .8), BRASSD, cut=.008)                                                                      # and the lever that lets the water drip
    lathe(s, (0, -.08, .77), UP, [(0, .025), (.04, .025)], BRASSD, 6)
    dish = V(0, -.2, .5)
    lathe(s, dish, FRONT, [(0, .05), (.03, .1), (.08, .2), (.13, .28), (.16, .3), (.165, .29), (.14, .265), (.1, .195), (.06, .11), (.05, .03), (.05, .002)], BRASS, 16)   # the dish, polished inside
    lathe(s, dish + V(0, -.04, 0), FRONT, [(0, .022), (.07, .018), (.08, .01)], BRASSD, 6)                                         # the burner
    lathe(s, dish + V(0, -.12, 0), FRONT, [(0, .012), (.03, .03), (.09, .022), (.15, .002)], GLOW, 6)                              # the flame
    s.tube([V(0, .2, .62), V(0, .33, .64), V(0, .4, .56), V(0, .41, .42), V(0, .36, .3)], [.026, .024, .022, .02, .016], BRASSD, 6)   # the hook at the back, to hang it on a cap or a nail
    for x in (-1, 1):
        s.box((.025, .07, .12), (x * .24, 0, .72), BRASSD, cut=.006)
    ring(s, (0, 0, .76), (0, 1, 0), .245, .018, IRON, 14, 4, arc=.5, start=0)                                                      # a wire handle over the top
    h.solid((0, 0, .4), (.5, .5, .8))
    return h.shapes()


# ---- the three for Robux (Brady, 28 Dec 2026, 21:07: "robux specific cosmetic stuff (which should rlly be worth it)"). The glass itself isn't modelled:
# the game sets a tube of its own Glass there, and what moves inside (Shared/Looks, `glass` and `swarm`). They light no better than any other.
TIN, TIND = dye("Paint", (150, 150, 144), .08), dye("Paint", (98, 98, 94), .08)
GRASS, TWIG = dye("Leather", (92, 110, 52), .2), dye("Leather", (86, 64, 44), .14)
FLESH, FLESHD = dye("Leather", (152, 146, 122), .1), dye("Leather", (112, 104, 86), .1)
ENDS = dye("Paint", (62, 70, 72), .06)


def bead(s, at, r, strip=GLOW):
    """A small round light."""
    lathe(s, V(*at) - V(0, 0, r), UP, [(0, .002), (r * .4, r * .8), (r, r), (r * 1.6, r * .8), (r * 2, .002)], strip, 8)


@prop
def FireflyJar():
    """A preserving jar with a tin lid somebody has punched holes in, a twig and some grass in it, and what they caught."""
    h = House("FireflyJar", 211); s = h.s
    r = R(4)
    lathe(s, (0, 0, 0), UP, [(0, .002), (.002, .24), (.02, .28), (.05, .285), (.065, .25), (.1, .002)], JAR, 18)                      # the thick foot of the glass
    lathe(s, (0, 0, .92), UP, [(0, .2), (.015, .235), (.05, .235), (.065, .2)], JAR, 18)                                              # and its neck
    lathe(s, (0, 0, .98), UP, [(0, .2), (.004, .252), (.12, .252), (.135, .238), (.14, .2), (.172, .002)], TIN, 18)                   # the lid: a ring that screws, a plate in it
    for z in (1.01, 1.04, 1.07):
        ring(s, (0, 0, z), (0, 0, 1), .253, .007, TIND, 18, 4)
    for i in range(7):                                                                                                               # holes, punched with a nail from inside: each has a rim
        a, d = i * 2.4, .06 * math.sqrt(i)
        lathe(s, (math.cos(a) * d, math.sin(a) * d, 1.145 - d * .16), UP, [(-.02, .026), (.008, .024), (.014, .018)], TIND, 8)
        lathe(s, (math.cos(a) * d, math.sin(a) * d, 1.145 - d * .16), UP, [(.0, .019), (.013, .018), (.018, .002)], BLACK, 8)
    for x in (-1, 1):                                                                                                                # the wire bail
        ring(s, (x * .262, 0, 1.04), (1, 0, 0), .03, .009, STEEL, 10, 4)
    ring(s, (0, 0, 1.04), (0, 1, 0), .285, .012, STEEL, 18, 5, arc=.5, start=0)
    s.tube([V(-.12, .05, .06), V(-.05, .02, .32), V(.05, -.03, .55), V(.13, -.02, .78)], [.02, .017, .013, .006], TWIG, 6)            # a twig,
    s.tube([V(.0, .0, .43), V(-.07, .03, .58), V(-.1, .08, .7)], [.011, .008, .004], TWIG, 5)
    for i in range(16):                                                                                                              # and a handful of grass
        a, d, up = r.uniform(0, 6.28), r.uniform(.03, .18), r.uniform(.18, .44)
        x, y, lean = math.cos(a) * d, math.sin(a) * d, r.uniform(.02, .09)
        s.tube([V(x, y, .055), V(x + math.cos(a) * lean * .3, y + math.sin(a) * lean * .3, .055 + up * .6), V(x + math.cos(a) * lean, y + math.sin(a) * lean, .055 + up)], [.009, .007, .002], GRASS, 4)
    for x, y, z in ((.05, -.09, .62), (-.12, -.05, .5), (.13, .06, .4), (-.04, .1, .74), (.11, -.02, .82), (-.13, .04, .3), (.01, -.14, .33), (-.08, -.11, .8)):
        bead(s, (x, y, z), .022)
    h.solid((0, 0, .56), (.56, .56, 1.12))
    return h.shapes()


@prop
def WispLantern():
    """A lantern of wrought iron from beside a grave: four panes under pointed arches, a steep roof with a spike, a cold flame that needs no oil."""
    h = House("WispLantern", 212); s = h.s
    s.box((.62, .62, .06), (0, 0, .03), IRON, cut=.015)
    s.box((.54, .54, .06), (0, 0, .085), IRONL, cut=.015)
    for x in (-1, 1):
        for y in (-1, 1):
            s.box((.055, .055, .78), (x * .225, y * .225, .5), IRON, cut=.012)                                                       # the corners
            lathe(s, (x * .27, y * .27, -.05), UP, [(0, .002), (.012, .035), (.05, .035), (.06, .02)], IRONL, 8)                      # feet
            lathe(s, (x * .225, y * .225, .89), UP, [(.06, .034), (.09, .026), (.13, .034), (.18, .002)], IRONL, 6)                   # a small spike on each
    for m in (np.eye(3), Z(90), Z(180), Z(270)):                                                                                     # each pane: a pointed arch and a bar
        for e in (-1, 1):
            pts = [m @ V(e * .2, -.235, .6), m @ V(e * .185, -.235, .7), m @ V(e * .13, -.235, .79), m @ V(0, -.235, .87)]
            s.tube(pts, [.014, .014, .014, .014], IRONL, 5)
            s.tube([m @ V(e * .2, -.235, .6), m @ V(e * .1, -.235, .53), m @ V(0, -.235, .6)], [.009, .009, .009], IRONL, 5)          # and a little tracery under it
        s.tube([m @ V(0, -.235, .12), m @ V(0, -.235, .87)], [.011, .011], IRONL, 5)
        s.tube([m @ V(-.2, -.235, .3), m @ V(.2, -.235, .3)], [.009, .009], IRONL, 5)
    s.box((.6, .6, .05), (0, 0, .915), IRON, cut=.015)
    # the roof: steep, four sides, two steps
    rings = [[V(x * w, y * w, z) for x, y in ((1, 1), (-1, 1), (-1, -1), (1, -1))] for w, z in ((.3, .94), (.21, 1.06), (.11, 1.2), (.06, 1.3))]
    loft(s, rings, IRON)
    lathe(s, (0, 0, 1.29), UP, [(0, .085), (.03, .1), (.06, .07), (.09, .045), (.12, .06), (.15, .03), (.16, .002)], IRONL, 10)
    ring(s, (0, 0, 1.53), (0, 1, 0), .1, .018, IRON, 16, 5)                                                                          # what the hand goes through
    lathe(s, (0, 0, .115), UP, [(0, .1), (.03, .12), (.06, .1), (.07, .04), (.1, .03)], BRASSD, 10)                                   # the dish it stands over
    lathe(s, (0, 0, .3), UP, [(0, .002), (.05, .05), (.12, .07), (.2, .055), (.3, .026), (.4, .002)], GLOW, 9)                        # the flame, clear of the dish
    bead(s, (.09, -.05, .52), .02); bead(s, (-.08, .06, .66), .016); bead(s, (.05, .08, .74), .012)
    h.solid((0, 0, .7), (.62, .62, 1.4))
    return h.shapes()


@prop
def Specimen():
    """A tube out of the archive, small enough to carry: caps of steel, three rods, a lamp ring at each end, and something in it that is curled up and
    isn't quite asleep. The tubes of the loading screen, for the hand. Held by its body."""
    h = House("Specimen", 213); s = h.s
    for z, way in ((0, 1), (1.5, -1)):                                                                                               # the two caps are the same, one upside down
        up = V(0, 0, way)
        lathe(s, (0, 0, z), up, [(0, .002), (.002, .22), (.03, .27), (.12, .27), (.14, .25), (.2, .25), (.22, .285), (.27, .285), (.29, .25), (.291, .002)], ENDS, 18)
        ring(s, (0, 0, z + way * .17), (0, 0, 1), .262, .018, STEEL, 18, 5)
        lathe(s, (0, 0, z + way * .292), up, [(0, .16), (.012, .2), (.02, .2), (.028, .16), (.029, .002)], GLOW, 16)                  # the ring lamp
        for i in range(6):                                                                                                           # bolts
            a = i * math.pi / 3 + .3
            lathe(s, (math.cos(a) * .275, math.sin(a) * .275, z + way * .245), V(math.cos(a), math.sin(a), 0), [(0, .022), (.018, .022), (.022, .002)], STEEL, 6)
    for i in range(3):                                                                                                               # the rods outside the glass
        a = i * math.pi * 2 / 3 + math.pi / 2
        s.tube([V(math.cos(a) * .268, math.sin(a) * .268, .25), V(math.cos(a) * .268, math.sin(a) * .268, 1.25)], [.016, .016], STEEL, 6)
    s.box((.2, .014, .1), (0, -.277, .07), BRASS, cut=.01)                                                                           # a number plate nobody has filled in
    # what is in it: a spine curled like a question mark, a head too large, arms round its knees
    spine = [V(.03, .03, .44), V(.07, .07, .5), V(.075, .085, .6), V(.05, .085, .71), V(.015, .06, .81), V(0, .02, .88)]
    s.tube(spine, [.035, .06, .068, .072, .062, .036], FLESH, 9)
    for i in range(1, 9):                                                                                                            # every knob of the back
        k = i / 9 * 5
        j = int(k); p = spine[j] * (1 - (k - j)) + spine[min(j + 1, 5)] * (k - j)
        bead(s, p + V(.012, .064, 0), .014, FLESHD)
    lathe(s, (0, -.035, .84), unit(V(0, -.18, 1)), [(0, .002), (.02, .06), (.07, .098), (.13, .112), (.19, .1), (.235, .062), (.25, .002)], FLESH, 12)   # the skull
    for e in (-1, 1):
        lathe(s, (e * .045, -.125, .93), unit(V(e * .3, -1, -.1)), [(0, .034), (.012, .03), (.02, .002)], FLESHD, 8)                  # sockets, and in them
        bead(s, (e * .049, -.148, .928), .013)                                                                                       # two lights
        s.tube([V(e * .02, .05, .47), V(e * .09, -.09, .56), V(e * .07, -.12, .6)], [.042, .034, .03], FLESH, 7)                       # thigh,
        s.tube([V(e * .07, -.12, .61), V(e * .06, -.06, .47), V(e * .05, -.1, .41)], [.028, .02, .012], FLESH, 6)                     # shin
        s.tube([V(e * .055, .04, .79), V(e * .13, -.03, .69), V(e * .09, -.135, .64), V(e * -.03, -.165, .625)], [.026, .021, .018, .013], FLESH, 6)   # arm
        for f in (-1, 0, 1):                                                                                                          # three fingers, too long
            s.tube([V(e * -.03, -.165, .625 + f * .012), V(e * -.075, -.16, .615 + f * .02), V(e * -.1, -.135, .6 + f * .026)], [.008, .007, .003], FLESHD, 5)
    s.tube([V(.03, .03, .44), V(-.05, -.02, .39), V(-.1, -.08, .42), V(-.08, -.13, .47)], [.028, .02, .013, .004], FLESHD, 6)          # and a tail
    h.solid((0, 0, .75), (.58, .58, 1.5))
    return h.shapes()


SHADES = {n: dict(ground=False, moss=0, dirt=0, reach=1.0, deep=1.0) for n in PROPS}
VIEWS = {n: ((-.8, -1, .35), (1, .5, .4)) for n in PROPS}

if __name__ == "__main__":
    go("HandLamps", VIEWS, SHADES)
