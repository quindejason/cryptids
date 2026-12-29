"""A creature's act as a figure of capsules, in seconds and without its body: sticks.py CREATURE OUT ACT [t ...]  -> OUT/sticks_CREATURE.png: from the side, and below from the front.
STAND = studs to a thing that lies there, 2.35 high (Config.Topples). For timing and reach; the real body is looked at in the game."""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
A = sys.argv[sys.argv.index("--") + 1:]
sys.path[:0] = [HERE, os.path.join(HERE, "..", A[0])]
import numpy as np
from PIL import Image, ImageDraw
from rig import skeleton
if A[0] == "el-silbon":                       # his sack has weight: every moment follows from the ones before it
    import act as pose
else:
    import pose
B, J, G = pose.body(), skeleton(), pose.G
def at(name, ts):
    if A[0] != "el-silbon":
        return {t: B.pose(act=name, t=t) for t in ts}
    out, now, left = {}, -.6, sorted(ts)
    while left:
        D = B.pose(dt=1 / 60, time=now + .6, **(dict(act=name, t=now) if now > 0 else {}))
        if now >= left[0] - 1 / 120:
            out[left.pop(0)] = {n: np.array(m) for n, m in B.D.items()}
        now += 1 / 60
    return out
act = pose.SPEC["Acts"][A[2]]
ts = [float(q) for q in A[3:]] or list(np.linspace(.1, act["long"] - .1, 14))
S, W, H = 26, 300, 330
stand = float(os.environ.get("STAND", "0"))
r = lambda h: (pose.C @ np.append(np.array(h, float), 1))
thick = {"UpperTorso": 34, "Head": 26, "UpperArm": 15, "LowerArm": 13, "Hand": 10, "UpperLeg": 18, "LowerLeg": 14, "Foot": 9}
im = Image.new("RGB", (W * len(ts), H * 2), (38, 40, 46))
d = ImageDraw.Draw(im)
all_ = at(A[2], ts)
for i, t in enumerate(ts):
    D = all_[t]
    P = {n: (D[n] @ r(h))[:3] for n, (p, h) in J.items() if n in D}
    P["Top"] = (D["Head"] @ (r(J["Head"][1]) + (0, 1.0, -.6, 0)))[:3]
    links = [(n, J[n][0]) for n in P if n != "Top" and J[n][0] in P and not any(k in n for k in ("Mane", "Fur", "Shirt", "Bell", "Chain", "Tongue", "Beard", "Lips", "Ear", "Jaw", "Eye", "Hair", "Straw", "Thread"))] + [("Top", "Head")]
    for row, (u, v) in enumerate((((2, 1)), ((0, 1)))):
        X = lambda p: (W * i + (W * .62 + p[2] * S if row == 0 else W / 2 + p[0] * S), H * row + H - 22 - (p[1] + G) * S)
        d.line([(W * i, H * row + H - 22), (W * (i + 1), H * row + H - 22)], fill=(90, 90, 96))
        if stand and row == 0:
            x = X((0, 0, -stand))[0]
            d.rectangle([x - 2.5 * S, H - 22 - 2.35 * S, x, H - 22], outline=(190, 140, 80), width=2)
        for a, b in sorted(links, key=lambda q: (P[q[0]][0] if row == 0 else -P[q[0]][2])):
            k = next((w for n, w in thick.items() if n in a and not any(f in a for f in ("Index", "Middle", "Ring", "Pinky", "Thumb"))), 4)
            c = (214, 120, 90) if a.startswith("Right") else (110, 150, 210) if a.startswith("Left") else (170, 170, 176)
            d.line([X(P[a]), X(P[b])], fill=c, width=k if a != "Top" else 24)
            x, y = X(P[a])
            d.ellipse([x - k / 2, y - k / 2, x + k / 2, y + k / 2], fill=c)
    d.text((W * i + 6, 6), "%.2f%s" % (t, "  HIT" if abs(t - act.get("hit", -1)) < .004 else "  first" if abs(t - act.get("first", -1)) < .004 else ""), fill=(255, 255, 255))
    d.line([(W * i, 0), (W * i, 2 * H)], fill=(20, 20, 24))
n = 7
rows = [im.crop((W * k, 0, W * min(k + n, len(ts)), 2 * H)) for k in range(0, len(ts), n)]
out = Image.new("RGB", (W * min(n, len(ts)), 2 * H * len(rows)))
for k, q in enumerate(rows):
    out.paste(q, (0, 2 * H * k))
out.save(A[1] + "/sticks_%s.png" % A[0])
