"""Sallow Fork as numbers (the names in PLACES are older than the story: plan/our-four/5-the-double.md says what stands there now). Places, paths, generators and mirror lines, checked and drawn before anything is modelled.
  blender -b -P plan.py -- OUT : OUT/fair-plan.png, and OUT/fair-lines.txt with the stands. Studs, x = east, y = north, middle = the big wheel."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
HALF = 310
# name -> (x, y, half width, half depth, blocks light and looks)
PLACES = {
    "Big wheel": (0, 0, 30, 10, 1), "Mirror House": (-98, -42, 27, 20, 1), "Merry-go-round": (88, -52, 22, 22, 1), "Midway west": (-50, -128, 26, 12, 1), "Midway east": (54, -128, 26, 12, 1),
    "Dance tent": (-118, 72, 30, 22, 1), "Swing boats": (62, 78, 20, 12, 1), "Animals' stalls": (178, -28, 28, 16, 1), "Wagons": (-204, -48, 32, 24, 1), "Ticket booth west": (-19, -244, 7, 7, 1), "Ticket booth east": (19, -244, 7, 7, 1), "Ticket gate": (0, -244, 11, 3, 0),
    "Barn": (206, 96, 30, 22, 1), "Threshing machine": (112, 178, 22, 12, 1), "Scarecrow field": (-36, 168, 34, 26, 0), "Boathouse": (-214, 156, 20, 16, 1), "Hay ricks": (-138, -190, 24, 20, 1), "Pump and cart": (146, -186, 20, 16, 1),
}
ROADS = {"Gate road": (0, -304), "Farm road": (304, 150), "River road": (-304, 96)}
PATHS = [("Big wheel", "Mirror House"), ("Big wheel", "Merry-go-round"), ("Big wheel", "Midway west"), ("Big wheel", "Midway east"), ("Big wheel", "Dance tent"), ("Big wheel", "Swing boats"), ("Midway west", "Ticket gate"), ("Midway east", "Ticket gate"),
         ("Mirror House", "Wagons"), ("Mirror House", "Midway west"), ("Mirror House", "Dance tent"), ("Merry-go-round", "Animals' stalls"), ("Merry-go-round", "Midway east"), ("Swing boats", "Threshing machine"), ("Swing boats", "Barn"), ("Animals' stalls", "Barn"),
         ("Barn", "Threshing machine"), ("Threshing machine", "Scarecrow field"), ("Scarecrow field", "Dance tent"), ("Dance tent", "Boathouse"), ("Wagons", "Boathouse"), ("Wagons", "Hay ricks"), ("Hay ricks", "Ticket gate"), ("Hay ricks", "Midway west"), ("Pump and cart", "Ticket gate"), ("Pump and cart", "Animals' stalls"), ("Pump and cart", "Midway east")]
CRANKS = {"Crank by the wagons": (-160, -92), "Crank by the pump": (120, -152), "Crank by the thresher": (76, 146)}       # none beside the wheel, none beside another
SPAWN = (0, -200)
LAMP = np.array([0., 0.])
XY = {n: np.array(v[:2], float) for n, v in PLACES.items()}
XY["Ticket gate"] = np.array([0., -230.])                                                  # paths end in front of the arch


def hits(a, b, air=3.0):
    """Which places the line from a to b goes through."""
    out, t = [], np.linspace(0, 1, 90)[:, None]
    p = a + (b - a) * t
    for n, (x, y, w, d, solid) in PLACES.items():
        if solid and n != "Big wheel" and ((np.abs(p[:, 0] - x) < w + air) & (np.abs(p[:, 1] - y) < d + air)).any():
            out.append(n)
    return out


def inside(p, air=5.0):
    return any(abs(p[0] - x) < w + air and abs(p[1] - y) < d + air for n, (x, y, w, d, s) in PLACES.items() if s)


def bend(a, b, c):
    u, v = (a - b) / np.linalg.norm(a - b), (c - b) / np.linalg.norm(c - b)
    return np.degrees(np.arccos(np.clip(u @ v, -1, 1)))


def line(end, n, taken, g):
    """n mirrors from the lamp to a road: no leg through a building, every turn one a mirror can make, mirrors far from the other lines."""
    end, best = np.array(end, float), (1e9, None)
    side = np.array([-end[1], end[0]]) / np.linalg.norm(end)
    for _ in range(40000):
        t = (np.arange(1, n + 1) + g.uniform(-.40, .40, n)) / (n + 1)
        off = g.uniform(-100, 100, n)
        q = [LAMP] + [end * a + side * b for a, b in zip(t, off)] + [end]
        turn = [bend(q[i], q[i + 1], q[i + 2]) for i in range(n)]
        legs = [np.linalg.norm(q[i + 1] - q[i]) for i in range(n + 1)]
        if min(turn) < 45 or max(turn) > 150 or min(legs) < 42 or any(inside(p) or max(abs(p)) > 285 for p in q[1:-1]):
            continue
        if any(np.linalg.norm(p - o) < 40 for p in q[1:-1] for o in taken) or any(np.linalg.norm(p - np.array(c)) < 30 for p in q[1:-1] for c in CRANKS.values()):
            continue
        cost = sum(legs) + 1.5 * max(legs)
        if cost < best[0] and not any(hits(q[i], q[i + 1]) for i in range(n + 1)):
            best = cost, q
    return best[1]


def checks():
    bad = 0
    names = [n for n in PLACES if "booth" not in n]
    for a, b in ((a, b) for i, a in enumerate(names) for b in names[i + 1:]):
        x, y = PLACES[a], PLACES[b]
        gap = max(abs(x[0] - y[0]) - x[2] - y[2], abs(x[1] - y[1]) - x[3] - y[3])
        if gap < 8:
            bad += 1
            print("TOO CLOSE", a, b, round(gap, 1))
    for a, b in PATHS:
        extra = [n for n in hits(XY[a], XY[b], -1) if n not in (a, b)]
        if extra:
            bad += 1
            print("PATH", a, "-", b, "runs through", extra)
    for n in names:
        k = sum(n in p for p in PATHS)
        if k < 2:
            bad += 1
            print("DEAD END", n)
        d = min(np.linalg.norm(XY[n] - XY[m]) for m in names if m != n)
        if d > 135:
            bad += 1
            print("LONELY", n, round(d))
    c = [np.array(v) for v in CRANKS.values()]
    print("cranks apart", [round(float(np.linalg.norm(c[i] - c[j]))) for i, j in ((0, 1), (0, 2), (1, 2))], "from the wheel", [round(float(np.linalg.norm(v))) for v in c], "inside a building", [inside(v, 1) for v in c])
    print("longest path", max((round(float(np.linalg.norm(XY[a] - XY[b]))), a, b) for a, b in PATHS))
    return bad


def draw(path, lines):
    import kit
    n = 1240
    s = n / (2 * HALF)
    im = np.zeros((n, n, 3), np.float32) + (.10, .13, .07)
    yy, xx = np.mgrid[0:n, 0:n]
    X, Y = xx / s - HALF, HALF - yy / s

    def seg(a, b, w, c):
        a, b = np.array(a, float), np.array(b, float)
        d = b - a
        t = np.clip(((X - a[0]) * d[0] + (Y - a[1]) * d[1]) / (d @ d), 0, 1)
        im[np.hypot(X - a[0] - t * d[0], Y - a[1] - t * d[1]) < w] = c

    def dot(p, r, c):
        im[np.hypot(X - p[0], Y - p[1]) < r] = c
    for a, b in PATHS:
        seg(XY[a], XY[b], 5, (.36, .30, .21))
    for (r, e), near in zip(ROADS.items(), ("Ticket gate", "Barn", "Boathouse")):
        seg(XY[near], e, 7, (.42, .36, .26))
    for x, y, w, d, solid in PLACES.values():
        im[(np.abs(X - x) < w) & (np.abs(Y - y) < d)] = (.50, .46, .40) if solid else (.27, .27, .13)
    dot((0, 0), 12, (.95, .75, .35))
    for (r, q), c in zip(lines.items(), ((1, .85, .4), (.5, .85, 1), (1, .55, .55))):
        for a, b in zip(q, q[1:]):
            seg(a, b, .9, c)
        for p in q[1:-1]:
            dot(p, 4.5, c)
        dot(q[-1], 8, c)
    for v in CRANKS.values():
        dot(v, 6, (.9, .25, .15))
    dot(SPAWN, 6, (.4, 1, .5))
    kit.save(path, im)


def main(out):
    print("PROBLEMS", checks())
    g = np.random.default_rng(7)
    rows, show = [], None
    for n in (2, 3, 4, 5):
        taken, found = [], {}
        for r, e in ROADS.items():
            q = line(e, n, taken, g)
            if q is None:
                print("NO LINE", r, n)
                continue
            found[r] = q
            taken += q[1:-1]
            legs = [round(float(np.linalg.norm(b - a))) for a, b in zip(q, q[1:])]
            rows.append("%d %s: %s | legs %s" % (n, r, " ".join("%.0f,%.0f" % tuple(p) for p in q[1:-1]), legs))
        show = found
    print("\n".join(rows))
    open(out + "/fair-lines.txt", "w").write("\n".join(rows) + "\n")
    draw(out + "/fair-plan.png", show)


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
