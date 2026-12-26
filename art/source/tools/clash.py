"""Which things of a finished map stick into each other. Reads boards.pkl (tools/boards.py) and the list of everything that was placed
(ForgeKit's attribute Track = true makes Forge keep it in ServerStorage.ForgeLog; save the place as .rbxlx).
blender -b -P tools/clash.py -- <boards.pkl> <place.rbxlx> <report.txt> [smallest depth]"""
import sys, os, re, pickle, html
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from boxes import axes, sat

a = sys.argv[sys.argv.index("--") + 1:]
BOARDS, LEAST = pickle.load(open(a[0], "rb")), float(a[3]) if len(a) > 3 else .12
text = ""
with open(a[1], encoding="utf-8", errors="replace") as f:
    src = f.read()
for m in re.finditer(r'<string name="Value">(?:<!\[CDATA\[)?(FORGE#[^<\]]*)', src):
    text += html.unescape(m.group(1))[6:] + "\n"
del src
PLANT = re.compile("Fern|Sorrel|GrassTuft|Brush|Sapling|Thicket|Slash|Sticks|Bough")
WILD = re.compile("Fern|Sorrel|GrassTuft|Brush|Sapling|Thicket|Slash|Sticks|Bough|Redwood|Stump|Root|Log$|Boulder|Stones|Cliff|Snag|BurntTree|Crossed|Hollow|Topple|Jam|LogDeck|WoodPile")
JOINED = [("CrewTruck", "CrewWheel|HeadLamp|PlugRow|FanBelt|TruckRadiator"), ("YardMast", "YardLamp"), ("Loader", "LoaderBoom"), ("Winch", "WinchLever"),
          ("Barn|BunkRuin|BunkStilts|Cabin|Cookhouse|FishHut|FuelShed|Latrine|LumberShed|Office|OldCamp|Powder|Shack", "PlankDoor|HangLamp|Lamp|Stove|StoveFallen|Range")]      # they are one thing
meant = lambda a, b: any(re.fullmatch(p, a) and re.fullmatch(q, b) or re.fullmatch(p, b) and re.fullmatch(q, a) for p, q in JOINED)
things = []
for row in text.split("\n"):
    t = row.split("|")
    if len(t) < 5:
        continue
    c = np.array([float(v) for v in t[3].split(",")])
    things.append(dict(name=t[0], unit=t[1], group=t[2], at=c[:3], rot=c[3:12].reshape(3, 3), s=np.array([float(v) for v in t[4].split(",")])))
print("THINGS", len(things), "MISSING", sorted({t["name"] for t in things if t["name"] not in BOARDS}))
things = [t for t in things if t["name"] in BOARDS]


kit = {}
for name in {t["name"] for t in things}:
    c, f, h, green = [], [], [], []
    for p, leaf in BOARDS[name]:
        b = axes(np.asarray(p, float))
        if b is None:
            continue
        c.append(b[0]); f.append(b[1]); h.append(b[2]); green.append(leaf)
    kit[name] = (np.array(c), np.array(f), np.array(h), np.array(green))
for t in things:
    c, f, h, green = kit[t["name"]]
    if t["name"].startswith(("Redwood", "Snag", "BurntTree")):      # far up nobody looks at the branches
        k = c[:, 1] < 14
        c, f, h, green = c[k], f[k], h[k], green[k]
    if t["name"] == "Den":                                          # one shell of roots with a room in it: look at it yourself
        k = h.min(1) < 2
        c, f, h, green = c[k], f[k], h[k], green[k]
    k = ~green if not PLANT.search(t["name"]) else np.ones(len(c), bool)
    c, f, h = c[k], f[k], h[k]
    s = t["s"]
    t["c"] = (c * s) @ t["rot"].T + t["at"]
    t["f"] = np.einsum("nij,kj->nik", f, t["rot"])                   # rows = directions in the world
    t["h"] = h * np.linalg.norm(f * s, axis=2) if np.ptp(s) > 1e-6 else h * s[0]
    r = np.einsum("nij,ni->nj", np.abs(t["f"]), t["h"])
    t["lo"], t["hi"] = t["c"] - r, t["c"] + r
    if len(c):
        t["LO"], t["HI"] = t["lo"].min(0), t["hi"].max(0)
things = [t for t in things if len(t["c"])]


LO, HI = np.array([t["LO"] for t in things]), np.array([t["HI"] for t in things])
order = np.argsort(LO[:, 0])
found, pairs = [], 0
for oi, i in enumerate(order):
    j = order[oi + 1:]
    j = j[LO[j, 0] < HI[i, 0]]
    j = j[(LO[j] < HI[i]).all(1) & (HI[j] > LO[i]).all(1)]
    A = things[i]
    for k in j:
        B = things[k]
        if WILD.search(A["name"]) and WILD.search(B["name"]) or meant(A["name"], B["name"]):
            continue
        ia = np.where((A["lo"] < B["HI"]).all(1) & (A["hi"] > B["LO"]).all(1))[0]
        ib = np.where((B["lo"] < A["HI"]).all(1) & (B["hi"] > A["LO"]).all(1))[0]
        if not len(ia) or not len(ib):
            continue
        hit = ((A["lo"][ia][:, None] < B["hi"][ib][None]).all(2) & (A["hi"][ia][:, None] > B["lo"][ib][None]).all(2))
        x, y = np.where(hit)
        if not len(x):
            continue
        x, y = ia[x], ib[y]
        pairs += len(x)
        d = sat(A["c"][x], A["f"][x], A["h"][x], B["c"][y], B["f"][y], B["h"][y])
        w = int(np.argmax(d))
        if d[w] > LEAST:
            p = (np.maximum(A["lo"][x[w]], B["lo"][y[w]]) + np.minimum(A["hi"][x[w]], B["hi"][y[w]])) / 2
            found.append((float(d[w]), int((d > LEAST).sum()), A, B, p))
found.sort(key=lambda r: -r[0])


def depth(A, by, others):
    worst = 0
    for B in others:
        x, y = np.where(((A["lo"] + by)[:, None] < B["hi"][None]).all(2) & ((A["hi"] + by)[:, None] > B["lo"][None]).all(2))
        if len(x):
            worst = max(worst, float(sat(A["c"][x] + by, A["f"][x], A["h"][x], B["c"][y], B["f"][y], B["h"][y]).max()))
    return worst


def way_out(A):
    """The shortest way along the ground to where it touches nothing."""
    near = [B for B in things if B is not A and (B["LO"] < A["HI"] + 7).all() and (B["HI"] > A["LO"] - 7).all() and not (WILD.search(A["name"]) and WILD.search(B["name"])) and not meant(A["name"], B["name"]) and not PLANT.search(B["name"])]
    for d in (.15, .3, .5, .75, 1, 1.4, 1.8, 2.3, 3, 4, 5, 6.5):
        tries = [(depth(A, np.array([np.cos(a) * d, 0, np.sin(a) * d]), near), a) for a in np.arange(12) * np.pi / 6]
        low = min(tries)
        if low[0] <= LEAST:
            return "move %s by %.2f, %.2f" % (A["name"], np.cos(low[1]) * d, np.sin(low[1]) * d)
    return "no way out for " + A["name"]


hard = [r for r in found if not (PLANT.search(r[2]["name"]) or PLANT.search(r[3]["name"]))]
soft = [r for r in found if r not in hard]
with open(a[2], "w") as f:
    for title, rows in (("HARD", hard), ("PLANTS", soft)):
        f.write("%s %d\n" % (title, len(rows)))
        for d, n, A, B, p in rows:
            small = A if np.prod(A["HI"] - A["LO"]) < np.prod(B["HI"] - B["LO"]) else B
            f.write("%.2f x%d  %s/%s @%.0f,%.1f,%.0f  ~  %s/%s @%.0f,%.1f,%.0f   at %.1f, %.1f, %.1f   %s\n" % (d, n, A["group"], A["name"], *A["at"], B["group"], B["name"], *B["at"], *p, way_out(small) if title == "HARD" else ""))
print("CLASH", len(things), "things,", pairs, "pairs of boards,", len(hard), "clip,", len(soft), "plants in something")
