# four.py : four in a row for the Archive (Brady, 28 Dec 2026: "connect 4 that ppl can actually play with their friends").
#   b.sh archive/four.py look [names]     pictures            b.sh archive/four.py     ArchiveFour.glb, ArchiveFourNotes.luau
# A parlour game of 1890: a rack of walnut with brass, seven columns and six rows of round windows, on the same games table as the chess.
# The rack stands across the table; white (the pale discs) sits on its -y side, as at the chess table. (0, 0, 0) = the middle of the
# table's foot. The game drops the discs (Client/Hall): each is one prop, turned in boxwood (W) or stained red (B), its middle at (0, 0, 0),
# standing as it stands in the rack.
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from games import *
PROPS.clear()                                 # hall.py, things.py, games.py and lamps.py have their own files
REDW, REDD = dye("Walnut", (136, 40, 32), .05), dye("Walnut", (96, 30, 26), .05)             # the red discs, and what is turned deeper into them
BOXW = BOX

CELL, COLS, ROWS = .28, 7, 6                 # one window with its wood; Client/Hall reads it from the board's attributes (CinemaBuilders/FourTable)
HOLE, DISC, THICK = .105, .12, .08           # the window's radius, a disc's radius, how thick a disc is
PLATE, GAP = .04, .11                        # how thick one face of the rack is, and how far the two are apart: a disc and some air
FELTZ = TOP + .04                            # the felt on the table
FOOT = FELTZ + .16                           # where the lowest row begins
W, H = CELL * COLS, CELL * ROWS


def face(s, y, out, strip, n=16):
    """One face of the rack: a board with a round window for every cell. y = its outer side, out = which way that looks (-1 or 1)."""
    v = (strip[0] + strip[1]) / 2
    yi = y - out * PLATE                                                                         # its inner side
    for c in range(COLS):
        for r in range(ROWS):
            x, z = (c - (COLS - 1) / 2) * CELL, FOOT + (r + .5) * CELL
            A = [2 * math.pi * k / n for k in range(n + 1)]
            ring = [(math.cos(t) * HOLE, math.sin(t) * HOLE) for t in A]
            edge = [(math.cos(t) / max(abs(math.cos(t)), abs(math.sin(t))) * CELL / 2, math.sin(t) / max(abs(math.cos(t)), abs(math.sin(t))) * CELL / 2) for t in A]
            for k in range(n):
                for yy, way in ((y, out), (yi, -out)):                                           # the wood around the window, outside and inside
                    P = [V(x + ring[k][0], yy, z + ring[k][1]), V(x + edge[k][0], yy, z + edge[k][1]), V(x + edge[k + 1][0], yy, z + edge[k + 1][1]), V(x + ring[k + 1][0], yy, z + ring[k + 1][1])]
                    s._quad(P, V(0, way, 0), [(float(p[0]), v) for p in P])
                # the window's own edge, through the board: round
                P = [V(x + ring[k][0], y, z + ring[k][1]), V(x + ring[k + 1][0], y, z + ring[k + 1][1]), V(x + ring[k + 1][0], yi, z + ring[k + 1][1]), V(x + ring[k][0], yi, z + ring[k][1])]
                N = [unit(V(-ring[k][0], 0, -ring[k][1])), unit(V(-ring[k + 1][0], 0, -ring[k + 1][1]))]
                f = (0, 1, 2, 3) if np.cross(P[1] - P[0], P[2] - P[0]) @ N[0] > 0 else (3, 2, 1, 0)
                s.add(P, [N[0], N[1], N[1], N[0]], [f], [tuple((float(P[i][0]), v) for i in f)])


def disc(s, at, axis, strip, deep, sides=20):
    """A turned disc: a rim, a field cut a little deeper, a boss in the middle. at = the middle of its back."""
    T, D = THICK, .016
    at, axis = V(*at), unit(V(*axis))
    lathe(s, at, axis, [(0, .03), (D, .042), (D, .08), (0, .094), (0, DISC - .008), (.008, DISC), (T - .008, DISC), (T, DISC - .008), (T, .094), (T - D, .08), (T - D, .042), (T, .03)], strip, sides)
    a = unit(np.cross(axis, (0, 0, 1) if abs(axis[2]) < .9 else (1, 0, 0)))                      # the two bosses are flat pieces: turned to a point they come out with dark wedges
    b = np.cross(axis, a)
    for h, way in ((0, -1), (T, 1)):
        poly(s, [at + axis * h + (a * math.cos(t) + b * math.sin(t)) * .03 for t in (2 * math.pi * k / sides for k in range(sides))], axis * way, strip)


@prop
def FourTable():
    """The games table with the rack on it: felt on the top, a walnut foot for the rack, two turned posts with brass knobs, and between
    them the two faces with their windows. Open at the top: there the discs go in. A few spare discs lie at each player's right hand."""
    h = House("FourTable", 192); s = h.s
    carcass(s)
    F = 2.7                                                                                      # the felt, and the dark line around it
    for a in range(4):
        m = Z(a * 90)
        s.box((F + .16, .08, .04), m @ V(0, -F / 2 - .04, TOP + .02), WALX, m, cut=0, hide=((2, -1),))
    quad(s, (-F / 2, -F / 2, FELTZ), (F / 2, -F / 2, FELTZ), (F / 2, F / 2, FELTZ), (-F / 2, F / 2, FELTZ), UP, FELT)
    # the rack's foot: a long block with a moulding, on four brass buttons
    s.box((W + .62, .62, .05), (0, 0, FELTZ + .045), WALX, cut=.02)
    s.box((W + .5, .5, .09), (0, 0, FELTZ + .105), WAL2, cut=.03)
    for x in (-1, 1):
        for y in (-1, 1):
            lathe(s, (x * (W / 2 + .2), y * .22, FELTZ), UP, [(0, .035), (.012, .05), (.022, .05)], BRASSD, 8)
    for x in (-1, 1):                                                                            # the posts, turned, with a brass knob
        lathe(s, (x * (W / 2 + .09), 0, FELTZ + .14), UP, [(0, .1), (.03, .11), (.07, .075), (.16, .062), (.3, .08), (.36, .058), (H - .2, .052), (H - .12, .075), (H - .04, .08), (H + .02, .06), (H + .06, .075), (H + .09, .05)], WALD, 12)
        lathe(s, (x * (W / 2 + .09), 0, FELTZ + .14 + H + .09), UP, [(0, .05), (.015, .058), (.03, .04), (.05, .055), (.085, .062), (.12, .045), (.135, .004)], BRASS, 10)
    for y, out in ((-GAP / 2 - PLATE, -1), (GAP / 2 + PLATE, 1)):
        face(s, y, out, WAL)
        yc = y - out * PLATE / 2
        s.box((W + .04, PLATE + .02, .04), (0, yc, FOOT - .02), WALX, cut=.008)                  # a rail under each face,
        s.box((W + .04, PLATE + .016, .028), (0, yc, FOOT + H + .014), BRASS, cut=.006)          # a brass edge on top of it,
        for x in (-1, 1):                                                                        # and a strip that closes its end against the post
            s.box((.03, PLATE, H), (x * (W / 2 + .015), yc, FOOT + H / 2), WAL2, cut=0, hide=((2, -1), (2, 1)))
    for c in range(COLS + 1):                                                                    # what keeps the columns apart, between the faces
        s.box((.022, GAP, H), ((c - COLS / 2) * CELL, 0, FOOT + H / 2), WALX, cut=0, hide=((2, -1), (1, -1), (1, 1)))
    s.box((W, GAP, .03), (0, 0, FOOT - .015), WALX, cut=0, hide=((2, -1), (1, -1), (1, 1)))      # and the floor the lowest discs lie on
    for y, strip, deep in ((-1, BOXW, BOXD), (1, REDW, REDD)):                                   # spare discs: a small pile at each player's right hand
        x0 = -y * (WIDE / 2 - .55)
        for i, (dx, dy) in enumerate(((0, 0), (.012, -.008), (-.01, .012), (.006, .004))):
            disc(s, (x0 + dx, y * .95 + dy, FELTZ + .002 + i * THICK), UP, strip, deep, 14)
        disc(s, (x0 + y * .3, y * 1.06, FELTZ + .002), UP, strip, deep, 14)
    h.solid((0, 0, TOP - .25), (WIDE, WIDE, .5))
    h.solid((0, 0, 1.3), (.8, .8, 2.6))
    h.solid((0, 0, FELTZ + (H + .3) / 2), (W + .5, .5, H + .3))
    h.mark("board", (0, 0, FOOT), 0, (W, .02, GAP))                                              # under the lowest row, in the middle of the rack: the game reads it
    for y, tag in ((-1, "white"), (1, "black")):
        h.mark("chair", (0, y * 3.0, 0), 0 if y < 0 else 180, (1.9, 1.9, 2.3), tag)
    return h.shapes()


@prop
def DiscW():
    h = House("DiscW", 194); s = h.s
    disc(s, (0, -THICK / 2, 0), V(0, 1, 0), BOXW, BOXD)
    return h.shapes()


@prop
def DiscB():
    h = House("DiscB", 195); s = h.s
    disc(s, (0, -THICK / 2, 0), V(0, 1, 0), REDW, REDD)
    return h.shapes()


SHADES = {n: dict(ground=False, moss=0, dirt=0, reach=1.0, deep=1.0) for n in PROPS if n != "FourTable"}
VIEWS = {n: ((-.6, -1, .3),) for n in PROPS}
VIEWS["FourTable"] = ((-.45, -1, .45), (0, -1, .28))

if __name__ == "__main__":
    go("ArchiveFour", VIEWS, SHADES)
