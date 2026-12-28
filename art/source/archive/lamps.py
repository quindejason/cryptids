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


SHADES = {n: dict(ground=False, moss=0, dirt=0, reach=1.0, deep=1.0) for n in PROPS}
VIEWS = {n: ((-.8, -1, .35), (1, .5, .4)) for n in PROPS}

if __name__ == "__main__":
    go("HandLamps", VIEWS, SHADES)
