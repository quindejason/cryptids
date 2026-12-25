"""What people carry at the loch: the tin of lamp oil that the objective needs, and a suitcase for those who wait on the pier.
  PART=D TINY=1 lo.sh lochside/hand.py     writes LochKitD.glb and its pieces.   TAG=d lo.sh lochside/hand.py look OilCan Suitcase     pictures
A paraffin tin of the thirties: round, with a cone, a long bent spout and a hoop to carry it by."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import things
from things import *
things.PROPS.clear()
NOTES.clear()


@prop
def OilCan():
    s = Shape("OilCan_Solid", 1.6)
    up = (0, 0, 1)
    lathe(s, (0, 0, 0), up, [(0, .1), (0, .47), (.03, .5), (.07, .5), (.09, .47), (.88, .47), (.9, .5), (.95, .5), (.97, .47), (1.02, .45), (1.3, .15), (1.32, .13)], RED, 20)
    lathe(s, (0, 0, 1.3), up, [(0, .15), (.02, .18), (.12, .18), (.14, .15), (.15, .02)], IRON, 14)
    for z in (.3, .62):                                       # pressed hoops, so that the tin keeps its shape
        lathe(s, (0, 0, z), up, [(0, .468), (.015, .49), (.045, .49), (.06, .468)], RED, 20)
    s.tube([(0, .4, .98), (0, .62, 1.16), (0, .82, 1.5), (0, .93, 1.6), (0, 1.03, 1.58)], [.085, .07, .05, .045, .055], IRON, 9)       # the spout
    s.tube([(0, .1, 1.24), (0, .42, 1.2), (0, .7, 1.3)], .018, IRON, 5)                                                               # its stay
    s.tube([(-.4, 0, 1.0), (-.44, 0, 1.34), (-.3, 0, 1.66), (0, 0, 1.78), (.3, 0, 1.66), (.44, 0, 1.34), (.4, 0, 1.0)], .03, IRON, 7)  # the hoop
    s.tube([(-.17, 0, 1.76), (0, 0, 1.79), (.17, 0, 1.76)], .06, WOOD, 8)
    s.tube([(0, -.46, .3), (0, -.72, .42), (0, -.74, .74), (0, -.46, .84)], .035, IRON, 7)                                             # and a grip to pour with
    return [s]


@prop
def Suitcase():
    s = Shape("Suitcase_Solid", 2.2)
    s.box((1.95, .3, 1.3), (0, -.165, .68), WOOD, scale=2)
    s.box((1.95, .3, 1.3), (0, .165, .68), WOOD, scale=2)
    s.box((1.97, .05, 1.32), (0, 0, .68), IRON)
    for x in (-.62, .62):                                     # two straps
        s.box((.13, .68, 1.36), (x, 0, .68), TIMBER)
        s.box((.19, .04, .15), (x, -.35, 1.0), COPPER)
    for x in (-.93, .93):                                     # corners
        for z in (.08, 1.28):
            s.box((.2, .67, .2), (x, 0, z), IRON)
    s.tube([(-.3, 0, 1.33), (-.27, 0, 1.5), (0, 0, 1.56), (.27, 0, 1.5), (.3, 0, 1.33)], .045, IRON, 7)
    for x in (-.32, .32):
        s.box((.16, .03, .12), (x, -.33, 1.18), COPPER)
    return [s]


VIEWS["OilCan"] = ((-.8, -.6, .3), (.6, .1, .1))
VIEWS["Suitcase"] = ((-.6, -.9, .4), (.5, -.3, .1))

if __name__ == "__main__":
    for n in [k for k in PROPS if k not in ("OilCan", "Suitcase")]:
        PROPS.pop(n)
    main("lochside", "LochKitD")
