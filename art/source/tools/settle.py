"""Furniture that sticks into a wall, a rafter or other furniture is moved the shortest way out. Then the notes of the houses are written.
Only the notes change, no model has to be uploaded again.
blender -b -P tools/settle.py -- <out folder with boards.pkl>       (from art/source)"""
import sys, os, pickle
sys.path.insert(0, os.path.join(os.getcwd(), "tools"))
sys.path.insert(0, os.path.join(os.getcwd(), "fork"))
import numpy as np
import kit, carpentry, houses
from boxes import axes, sat

out = sys.argv[sys.argv.index("--") + 1]
BOARDS = pickle.load(open(os.path.join(out, "boards.pkl"), "rb"))
TOL = .07
FREE = ("PlankDoor", "HangLamp", "Stove", "Range", "Candle", "Lantern", "Triangle", "StoveFallen")     # built in, or never in the way
HUNG = ("ToolWall", "PegRow", "PegShort", "Pegs", "Chart", "Lamp", "SnowShoes", "NetRack", "SawWall", "Print")
LOW = np.array([1, 1, .86])                                  # Forge's "low"
seen = {}


def boxes(name):
    if name not in seen:
        rows = []
        for p, leaf in BOARDS[name]:
            q = np.asarray(p, float)
            b = axes(np.stack([-q[:, 0], q[:, 2], q[:, 1]], 1))       # back to Blender's axes
            if b is not None and not leaf:
                rows.append(b)
        if name == "Closet":                                          # with its door
            c, f, h = boxes("ClosetDoor")
            rows += list(zip(c + np.array([-1.86, -1.72, .42]), f, h))
        seen[name] = tuple(np.array(v) for v in zip(*rows))
    return seen[name]


def place(name, at, turn, s=1.0, over=None):
    c, f, h = boxes(name)
    if over is not None:
        k = c[:, 2] + h.max(1) > over
        c, f, h = c[k], f[k], h[k]
    if s is LOW:                                                      # upright boards get shorter, near enough
        h = np.linalg.norm(f * LOW, axis=2) * h
        c, s = c * LOW, 1.0
    F = np.einsum("nij,kj->nik", f, turn)
    C = (c * s) @ turn.T + at
    r = np.einsum("nij,ni->nj", np.abs(F), h * s)
    return dict(c=C, f=F, h=h * s, lo=C - r, hi=C + r, LO=(C - r).min(0), HI=(C + r).max(0))


def deepest(A, world, by):
    worst = 0.0
    lo, hi = A["lo"] + by, A["hi"] + by
    LO, HI = A["LO"] + by, A["HI"] + by
    for B in world:
        if (LO > B["HI"]).any() or (HI < B["LO"]).any():
            continue
        ib = np.where((B["lo"] < HI).all(1) & (B["hi"] > LO).all(1))[0]
        if not len(ib):
            continue
        x, y = np.where((lo[:, None] + TOL < B["hi"][ib][None]).all(2) & (hi[:, None] - TOL > B["lo"][ib][None]).all(2))
        if not len(x):
            continue
        y = ib[y]
        worst = max(worst, float(sat(A["c"][x] + by, A["f"][x], A["h"][x], B["c"][y], B["f"][y], B["h"][y]).max()))
        if worst > 1:
            break
    return worst


WAYS = [np.array([np.cos(a), np.sin(a), 0]) for a in np.arange(16) * np.pi / 8]
kit.fresh()
total = 0
for house, make in houses.PROPS.items():
    make()
    notes = carpentry.NOTES[house]
    world = [place(house, np.zeros(3), np.eye(3))]
    done = []
    rows = []
    for n in notes:
        kind, at, size, turn, tag = n
        what = tag.split("|")[0] if kind == "prop" else "Lamp" if kind == "lamp" and "hang" not in tag and tag != "bulb" else None
        if what and what in BOARDS:
            rows.append((n, what, .7 if tag.endswith("|small") else LOW if tag.endswith("|low") else 1.0))
    floor = min([r[0][1][2] for r in rows], default=0)
    size_of = lambda r: np.prod(np.ptp(np.concatenate([boxes(r[1])[0] - .2, boxes(r[1])[0] + .2]), axis=0))
    rows.sort(key=lambda r: (r[0][1][2] > floor + 1.2 and r[1] not in HUNG, -size_of(r)))      # what stands on the floor first, then what stands on that
    parents = {}
    for r in rows:
        at = r[0][1]
        for q in rows:
            if q is not r and at[2] > floor + 1.2 and r[1] not in HUNG and q[1] not in HUNG:
                A = place(q[1], q[0][1], q[0][3], q[2])
                if (A["LO"][:2] < at[:2]).all() and (A["HI"][:2] > at[:2]).all() and abs(at[2] - A["HI"][2]) < 3 and at[2] > q[0][1][2] + .5:
                    parents.setdefault(id(q[0]), []).append(r)
    for r in rows:
        n, what, s = r
        at, turn = n[1], n[3]
        A = place(what, at, turn, s)
        if what in FREE:
            world.append(A)
            continue
        if what.startswith("Boulder"):                                # they broke the floor they lie on
            A = place(what, at, turn, s, over=1.0)
            A["h"] = A["h"] * .92
        was = deepest(A, world, np.zeros(3))
        best = None
        if was > (.25 if what == "Lamp" else TOL * 1.6):
            ways = [np.array([0, 0, -1.0])] + WAYS if what == "Lamp" else [np.array([0, 0, 1.0])] + WAYS if at[2] > floor + 1.2 and what not in HUNG else WAYS
            for d in np.concatenate([np.arange(.05, .6, .05), np.arange(.6, 5 if what.startswith("Boulder") else 3.2, .15)]):
                tries = [(deepest(A, world, w * d), i) for i, w in enumerate(ways) if what != "Lamp" or i == 0 or d < .3]      # a lamp stays on its wall
                low = min(tries)
                if low[0] <= (.25 if what == "Lamp" else TOL * 1.6):
                    best = ways[low[1]] * d
                    break
            if best is None:
                print("STUCK", house, what, np.round(at, 1), "%.2f" % was)
            else:
                at += best                                               # the note itself
                for child in parents.get(id(n), ()):
                    child[0][1][:] += best
                total += 1
                print("MOVED", house, what, np.round(at, 1), "%.2f deep," % was, "by", np.round(best, 2))
                A = place(what, at, turn, s)
        world.append(A)
carpentry.write_notes(os.path.join(out, "PineHousesNotes.luau"), list(houses.PROPS), "art/source/tools/settle.py")
print("SETTLED", total)
