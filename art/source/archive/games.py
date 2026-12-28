# games.py : the chess table of the Archive and its men (Brady, 27 Dec 2026: "Add a chess table to somewhere in the lobby").
#   b.sh archive/games.py look [names]     pictures            b.sh archive/games.py     ArchiveGames.glb, ArchiveGamesNotes.luau
# The table looks along -y like everything here; white sits on its -y side. (0, 0, 0) = the middle of its foot, or of a man's foot.
# The game moves the men (Client/ChessTable): each is one prop, turned in boxwood (W) or ebony (B).
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from words import *
PROPS.clear()                                 # hall.py and things.py have their own files
BOX, BOXD = dye("Walnut", (214, 184, 132), .05), dye("Walnut", (188, 156, 108), .05)      # boxwood: the pale men and the pale squares
EBONY, EBONYL = dye("Walnut", (44, 36, 32), .04), dye("Walnut", (72, 54, 44), .05)        # ebony: the dark men; the dark squares a little lighter, so that the men stand out
FELT = dye("Cloth", (38, 70, 50), .03)

TOP, WIDE, SQ = 2.9, 3.5, .33               # how high the board lies, how wide the table is, one square
BOARD = SQ * 8


def carcass(s):
    """The games table itself, without what lies on it: also for the table of four in a row (archive/four.py)."""
    lathe(s, (0, 0, .42), UP, [(0, .36), (.1, .42), (.22, .26), (.5, .19), (.9, .3), (1.25, .34), (1.5, .2), (1.72, .17), (1.95, .3), (2.06, .5), (2.1, .5)], WALD, 12)
    for i in range(4):
        m = Z(45 + i * 90)
        s.tube([m @ V(.25, 0, .62), m @ V(.8, 0, .5), m @ V(1.3, 0, .16), m @ V(1.42, 0, .09)], [.17, .15, .12, .13], WALD, 6)
        lathe(s, m @ V(1.42, 0, 0), UP, [(0, .13), (.05, .16), (.12, .15), (.17, .08)], BRASSD, 8)
    s.box((WIDE - .36, WIDE - .36, .42), (0, 0, TOP - .37), WAL2, cut=.05)                     # the box under the top, with the drawers
    s.box((WIDE, WIDE, .16), (0, 0, TOP - .08), WAL, cut=.06)
    for a in range(4):                                                                         # the rim: four mouldings, mitred
        m = Z(a * 90)
        mould(s, m @ V(-WIDE / 2, -WIDE / 2, TOP), m @ V(WIDE / 2, -WIDE / 2, TOP), [(0, 0), (0, .05), (.07, .07), (.1, .07), (.1, 0)], WALX, m @ OUT, UP, mitre=1)
    for y in (-1, 1):                                                                          # a drawer on each side, with its knob
        s.box((1.5, .05, .26), (0, y * (WIDE / 2 - .16), TOP - .37), WAL, cut=.02, hide=((1, -y),))
        lathe(s, (0, y * (WIDE / 2 - .13), TOP - .37), V(0, y, 0), [(0, .04), (.06, .07), (.1, .075), (.13, .03)], BRASS, 8)


@prop
def ChessTable():
    """A games table of 1890: one turned leg on four feet, a square top with a rim, the board let into it. A drawer on each player's side."""
    h = House("ChessTable", 171); s = h.s
    carcass(s)
    z = TOP + .04                                                                              # the board stands a little proud of the top; nothing lies under its squares in the same plane
    for a in range(4):                                                                         # the dark line around it
        m = Z(a * 90)
        s.box((BOARD + .16, .08, .04), m @ V(0, -BOARD / 2 - .04, TOP + .02), WALX, m, cut=0, hide=((2, -1),))
    for f in range(8):
        for r in range(8):
            x, y = (f - 3.5) * SQ, (r - 3.5) * SQ
            quad(s, (x - SQ / 2, y - SQ / 2, z), (x + SQ / 2, y - SQ / 2, z), (x + SQ / 2, y + SQ / 2, z), (x - SQ / 2, y + SQ / 2, z), UP, EBONYL if (f + r) % 2 == 0 else BOX)
    for x in (-1, 1):                                                                          # a strip of felt on each side for what has been taken
        s.box((.3, BOARD, .03), (x * (WIDE / 2 - .26), 0, TOP + .015), FELT, cut=0, hide=((2, -1),))
    h.solid((0, 0, TOP - .25), (WIDE, WIDE, .5))
    h.solid((0, 0, 1.3), (.8, .8, 2.6))
    h.mark("board", (0, 0, TOP + .04), 0, (BOARD, BOARD, .02))                                # where the squares are: the game reads it
    for y, tag in ((-1, "white"), (1, "black")):
        h.mark("chair", (0, y * 3.0, 0), 0 if y < 0 else 180, (1.9, 1.9, 2.3), tag)
        h.mark("taken", (-y * (WIDE / 2 - .26), 0, TOP + .03), 0, (.3, BOARD, .02), tag)        # what this side has taken lies at its right hand
    return h.shapes()


FOOT = [(0, .118), (.016, .13), (.034, .13), (.05, .112), (.064, .09), (.074, .074)]            # every man stands on the same turned foot


def man(name, seed, strip, body, sides=14):
    h = House(name, seed); s = h.s
    lathe(s, (0, 0, 0), UP, FOOT + body, strip, sides)
    return h, s


def men(kind, seed):
    """Makes the pale and the dark one of a kind."""
    def both(build):
        for k, (tag, strip) in enumerate((("W", BOX), ("B", EBONY))):
            def one(tag=tag, strip=strip, k=k):
                return build(kind + tag, seed + k, strip, -1 if tag == "W" else 1)
            one.__name__ = kind + tag
            prop(one)
        return build
    return both


@men("Pawn", 172)
def pawn(name, seed, strip, way):
    h, s = man(name, seed, strip, [(.11, .052), (.2, .04), (.235, .075), (.25, .075), (.262, .045), (.29, .078), (.335, .092), (.38, .078), (.41, .045), (.42, .005)])
    return h.shapes()


@men("Rook", 174)
def rook(name, seed, strip, way):
    h, s = man(name, seed, strip, [(.1, .082), (.3, .07), (.33, .105), (.4, .105), (.4, .075), (.37, .07), (.37, .0)], 14)
    for i in range(6):                                                                           # the battlements
        a = 2 * math.pi * i / 6
        s.box((.05, .038, .06), (math.cos(a) * .088, math.sin(a) * .088, .425), strip, Z(math.degrees(a) + 90), cut=.004)
    return h.shapes()


@men("Knight", 176)
def knight(name, seed, strip, way):
    """A horse's head and neck on the foot. It looks at the other side: way = which way that is."""
    h, s = man(name, seed, strip, [(.1, .092), (.122, .098), (.14, .08)], 14)
    m = Z(0 if way < 0 else 180)                 # white looks along +y (at black), black along -y
    # a skin along a bent line: up the neck, over the poll and down the face. (y forward, z up, how wide, how deep)
    line = [(.0, .136, .15, .156), (-.012, .2, .14, .185), (-.02, .27, .12, .185), (-.012, .345, .105, .175), (.012, .41, .1, .16), (.05, .452, .098, .14),
            (.095, .452, .09, .125), (.135, .42, .078, .105), (.168, .382, .066, .088), (.19, .352, .058, .074)]
    P = [V(0, y, z) for y, z, _, _ in line]
    rows = []
    for i, (y, z, w, d) in enumerate(line):
        t = unit(P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)])
        n = V(0, -t[2], t[1])                    # across the line, in the plane the horse is drawn in: towards its back
        e = lambda c: math.copysign(abs(c) ** (2 / 2.6), c)
        rows.append([m @ (P[i] + RIGHT * e(math.cos(k)) * w / 2 + n * e(math.sin(k)) * d / 2) for k in (2 * math.pi * (j + .5) / 12 for j in range(12))])
    loft(s, rows, strip, 4)
    for x in (-.03, .03):                                                                          # ears, a little apart and leaning back
        lathe(s, m @ V(x, .035, .485), m @ unit(V(x * 3, -.25, 1)), [(0, .022), (.03, .024), (.075, .004)], strip, 6)
    back = [(-.085, .2), (-.092, .28), (-.082, .35), (-.055, .425), (-.01, .485)]                  # the mane: a ridge down the back of the neck
    s.tube([m @ V(0, y, z) for y, z in back], [.02, .024, .024, .022, .012], strip, 6)
    return h.shapes()


@men("Bishop", 178)
def bishop(name, seed, strip, way):
    h, s = man(name, seed, strip, [(.11, .058), (.26, .042), (.295, .085), (.31, .085), (.325, .05), (.36, .078), (.42, .088), (.5, .06), (.545, .022), (.555, .038), (.585, .04), (.605, .005)])
    return h.shapes()


@men("Queen", 180)
def queen(name, seed, strip, way):
    h, s = man(name, seed, strip, [(.12, .064), (.34, .045), (.375, .095), (.39, .095), (.405, .055), (.47, .07), (.55, .105), (.565, .105), (.55, .06), (.565, .045), (.585, .0)], 16)
    for i in range(8):                                                                           # the points of the crown
        a = 2 * math.pi * i / 8
        lathe(s, (math.cos(a) * .092, math.sin(a) * .092, .56), UP, [(0, .018), (.03, .022), (.05, .004)], strip, 5)
    lathe(s, (0, 0, .575), UP, [(0, .03), (.03, .04), (.06, .03), (.075, .004)], strip, 8)
    return h.shapes()


@men("King", 182)
def king(name, seed, strip, way):
    h, s = man(name, seed, strip, [(.12, .066), (.37, .047), (.405, .1), (.42, .1), (.435, .058), (.5, .072), (.6, .1), (.615, .1), (.625, .07), (.65, .04), (.66, .0)], 14)
    s.box((.03, .03, .13), (0, 0, .715), strip, cut=.004)                                        # the cross
    s.box((.09, .03, .03), (0, 0, .73), strip, cut=.004)
    return h.shapes()


NOTICE = dye("Rough", (208, 198, 172), .04)


@prop
def Placard():
    """A museum's notice on a brass stand: a weighted foot, a turned post, a framed card leaning back a little. Large for a notice (the card
    is 2.3 wide), because it is read from where the eyes of a game are, four steps behind the reader.
    Brady, 28 Dec 2026: small physical signs in the hall, not UI. What stands on the card is written in the game (mark "card")."""
    h = House("Placard", 190); s = h.s
    W, H = 2.3, 1.6                                                                              # the card
    lathe(s, (0, 0, 0), UP, [(0, .62), (.06, .7), (.12, .68), (.18, .38), (.25, .17), (.32, .12)], BRASSD, 14)
    lathe(s, (0, 0, .3), UP, [(0, .1), (.1, .075), (1.5, .062), (1.57, .1), (1.66, .1), (1.73, .062), (3.2, .055), (3.28, .09), (3.36, .11), (3.44, .07)], BRASS, 10)
    m = X(-14)                                                                                   # its top leans away from whoever reads it
    c = V(0, -.3, 4.25)                                                                          # in front of the post, which carries it from behind
    s.box((W + .3, .12, H + .3), c, WAL2, m, cut=.035)
    for x in (-1, 1):                                                                            # the frame: four strips around the card
        s.box((.15, .06, H + .3), c + m @ V(x * (W / 2 + .075), -.085, 0), WALX, m, cut=.02, hide=((1, 1),))
        s.box((W, .06, .15), c + m @ V(0, -.085, x * (H / 2 + .075)), WALX, m, cut=.02, hide=((1, 1),))
    s.box((W, .03, H), c + m @ V(0, -.07, 0), NOTICE, m, cut=0, hide=((1, 1),))
    for x in (-1, 1):
        for z in (-1, 1):
            lathe(s, c + m @ V(x * (W / 2 + .075), -.115, z * (H / 2 + .075)), m @ V(0, -1, 0), [(0, .034), (.014, .037), (.026, .014)], BRASS, 6)
    top, back = V(0, 0, 3.72), c + m @ V(0, .06, -.2)                                            # the arm from the post to the back of the frame
    far = float(np.linalg.norm(back - top))
    lathe(s, top, unit(back - top), [(0, .07), (far * .5, .052), (far - .04, .07), (far, .1)], BRASSD, 8)
    h.solid((0, 0, .16), (1.3, 1.3, .32))
    h.solid((0, -.15, 2.6), (.7, .9, 4.6))
    h.note("card", c + m @ V(0, -.09, 0), (W, .02, H), m, "")
    return h.shapes()


SHADES = {n: dict(ground=False, moss=0, dirt=0, reach=1.0, deep=1.0) for n in PROPS if n != "ChessTable"}
low = (-.8, -1, .2)
VIEWS = {n: (low,) for n in PROPS}
VIEWS["ChessTable"] = ((-.5, -1, .7),)
VIEWS["Placard"] = ((-.9, -1, .45), (1, .6, .3))

if __name__ == "__main__":
    go("ArchiveGames", VIEWS, SHADES)
