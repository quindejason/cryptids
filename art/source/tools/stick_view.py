"""What a monster sees of its own arms during an act, as capsules: stick_view.py -- CREATURE OUT ACT [t ...]  -> OUT/view_CREATURE.png. STAND = studs to a thing 2.35 high (the act Smash).
For timing and for where the hands are in the picture; the real arms are looked at in the game. 70 degrees high, 16:9; the box is the thing, whole until the blow."""
import sys, os, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
A = sys.argv[sys.argv.index("--") + 1:]
sys.path[:0] = [HERE, os.path.join(HERE, "..", A[0])]
from PIL import Image, ImageDraw
if A[0] == "el-silbon":
    import act as P
else:
    import pose as P
import hands
from motion import ang
from rig import skeleton
VIEW, B, J = hands.VIEW, P.body(), skeleton()
act = VIEW["Acts"][A[2]]
ts = [float(q) for q in A[3:]] or list(np.linspace(.1, act["long"] - .1, 15))
W, H, stand, AIM = 420, 236, float(os.environ.get("STAND", "0")), 31.8 if A[2] == "Smash" else 0
f = H / 2 / math.tan(math.radians(35))
eye = np.array(VIEW["Eye"], float)
r = lambda h: (P.C @ np.append(np.array(h, float), 1))
im = Image.new("RGB", (W * 5, H * math.ceil(len(ts) / 5)), (38, 40, 46))
for i, t in enumerate(ts):
    p = Image.new("RGB", (W, H), (52, 58, 70))
    d = ImageDraw.Draw(p)
    now = hands.layers("%s:%f" % (A[2], t))
    B.pose()
    hands.pose(B, now)
    c = now["Cam"]
    E = ang(-AIM) @ ang(*c[:3])
    def px(q):
        return (W / 2 + q[0] / -q[2] * f, H / 2 - q[1] / -q[2] * f) if q[2] < -.12 else None
    world = lambda q: E.T @ (np.array(q, float) - np.array(c[3:]) - (0, VIEW["Height"], -VIEW["Ahead"]))      # studs from under his middle -> the picture
    for x in range(-12, 13, 2):
        for z in range(0, 30, 2):
            a = px(world((x, 0, -z)))
            if a:
                d.point(a, fill=(110, 120, 130))
    if stand:
        whole = t < act["hit"] if "hit" in act else True
        V = [(x, y, -(stand + z)) for x in (-4, 4) for y in (0, 2.35 if whole else .5) for z in (0, 2.5)]
        for a in range(8):
            for b in range(a + 1, 8):
                if sum(u != v for u, v in zip(V[a], V[b])) == 1:
                    u, v = np.array(world(V[a])), np.array(world(V[b]))
                    if u[2] > -.15 and v[2] > -.15:
                        continue
                    if u[2] > -.15 or v[2] > -.15:
                        n, m = (u, v) if u[2] < v[2] else (v, u)
                        k = (-.15 - n[2]) / (m[2] - n[2])
                        u, v = n, n + (m - n) * k
                    d.line([px(u), px(v)], fill=(200, 150, 80), width=2)
    links = []
    for n, (up, h) in J.items():
        if n in B.D and up in B.D and ("Arm" in n or "Hand" in n) and "Fur" not in n and "Hair" not in n:
            a, b = (B.D[n] @ r(h))[:3] - eye, (B.D[up] @ r(J[up][1]))[:3] - eye
            links.append((max(a[2], b[2]), a, b, .30 if "Arm" in n else .24 if n.endswith("Hand") else .11, n))
    ks = [(k[0], k[1]["SackDir"]) for k in act["keys"] if k[1] and "SackDir" in k[1]]
    if ks and .2 < t:                                                                      # El Silbon's sack, as if it had no weight: from his fist
        from own_view import value
        v = np.array(value(ks, t))
        a = np.array(now["Right"][:3]) + np.array(now["Right"][3:6]) * .4
        b = a + E.T @ (v / np.linalg.norm(v)) * 3.4
        for k, w in ((0, .15), (.2, .25), (.4, .5), (.6, .8), (.75, .95), (.9, .8)):
            links.append((9 if (a + (b - a) * k)[2] > -.3 else (a + (b - a) * k)[2], a + (b - a) * k, a + (b - a) * k, w, "Sack"))
    for _, a, b, w, n in sorted(links, key=lambda q: q[0]):
        for k in np.linspace(0, 1, 9):
            q = b + (a - b) * k
            s = px(q)
            if s:
                R = min(90, w * f / -q[2])
                col = (150, 135, 105) if n == "Sack" else (214, 120, 90) if n.startswith("Right") else (110, 150, 210)
                d.ellipse([s[0] - R, s[1] - R, s[0] + R, s[1] + R], fill=col)
    d.text((6, 4), "%.2f%s" % (t, "  HIT" if abs(t - act.get("hit", 2.2)) < .004 else ""), fill=(255, 255, 255))
    im.paste(p, (W * (i % 5), H * (i // 5)))
im.save(A[1] + "/view_%s.png" % A[0])
print(len(act["keys"]), "keys")
