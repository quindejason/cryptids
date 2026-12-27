"""python check.py [Clip...]   looks for flicks in the drawn moves, 60 pictures a second, without Blender. For each clip the worst of
  kick   how much the turning of a limb changes from one picture to the next (degrees; a hard chop has about 15, above 25 it is a flick)
  hand   how near a wrist comes to its shoulder (below .75 the arm has to spin to get there), and how far it is out of reach
  foot   how near an ankle comes to its hip (below .75 the leg spins), and how deep a heel or toe is in the ground"""
import sys, os
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from r15 import solve, rotvec, BODY
import clips

LONG = {"Walk": 1.2, "Jog": .58, "Sprint": .484, "Creep": .68, "VaultFast": .5, "VaultMedium": .9, "VaultSlow": 1.5}  # a stride and a climb are drawn one second long


def check(name):
    c = clips.ALL[name]
    real = LONG.get(name, c["long"])
    n = int(real * 60)
    loop = c.get("loop")
    P = [solve(c, c["long"] * i / n) for i in range(n if loop else n + 1)]
    m = len(P)
    T = {}
    for s in ("Left", "Right"):
        T[s + "UpperArm"], T[s + "LowerArm"] = [p.arm[s][1] for p in P], [p.arm[s][3] for p in P]
        T[s + "Hip"], T[s + "Shin"] = [p.leg[s][1] for p in P], [p.leg[s][3] for p in P]
    T["Chest"], T["Hips"], T["Head"] = [p.C for p in P], [p.H for p in P], [p.HD for p in P]
    kicks = []
    for k, R in T.items():
        w = [rotvec(R[(i + 1) % m] @ R[i].T) for i in range(m if loop else m - 1)]
        for i in range(len(w) if loop else len(w) - 1):
            kicks.append((np.degrees(np.linalg.norm(w[(i + 1) % len(w)] - w[i])), k, round((i + 1) / n * c["long"], 2)))
    kicks.sort(reverse=True)
    seen, worst = set(), []
    for k in kicks:
        if k[1] not in seen and k[0] > 12:
            seen.add(k[1]); worst.append("%s %.0f at %.2f" % (k[1], k[0], k[2]))
    out = []
    for s, l in (("Left", "l"), ("Right", "r")):
        if l + "hand" in c:
            d = [(np.linalg.norm(p.arm[s][4] - p.arm[s][0]), round(i / n * c["long"], 2)) for i, p in enumerate(P)]
            if min(d)[0] < .75: out.append("%shand %.2f at %.2f" % (l, *min(d)))
        d = [(np.linalg.norm(p.leg[s][4] - p.leg[s][0]), round(i / n * c["long"], 2)) for i, p in enumerate(P)]
        if min(d)[0] < .75: out.append("%sfoot %.2f at %.2f" % (l, *min(d)))
        most = -BODY["knee"][1] - BODY["ankle"][1]
        w = [(np.linalg.norm((p.lfoot if l == "l" else p.rfoot) + [0, -BODY["sole"][1], 0] - p.leg[s][0]) / most, round(i / n * c["long"], 2)) for i, p in enumerate(P)]
        if max(w)[0] > 1.02: out.append("%sleg too short %.2f at %.2f" % (l, *max(w)))
        half = .53
        g = [(min((f + F @ np.array([0, 0, z]))[1] for z in (-half, half)), round(i / n * c["long"], 2)) for i, p in enumerate(P) for f, F in [((p.lfoot, p.LF) if l == "l" else (p.rfoot, p.RF))]]
        if min(g)[0] < -.05 and name != "HideFlat": out.append("%stoe %.2f at %.2f" % (l, *min(g)))
    print("%-11s %s   %s" % (name, "; ".join(worst[:6]) or "smooth", "  ".join(out)))


for n in sys.argv[1:] or clips.ALL:
    check(n)
