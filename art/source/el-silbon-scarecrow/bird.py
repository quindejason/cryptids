"""The crow that sits on the bar behind his shoulder: the bird of crows/crow.py with its wings folded. Five stiff pieces, moved by Client/Living: CrowBody, CrowHead,
CrowShut (the folded wings), CrowLeft and CrowRight (the wings thrown open; only seen while it flaps, then CrowShut is hidden)."""
import sys, os, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "crows")]
import crow, flight
from crow import V, unit, FEATHER
AT, YAW, PITCH, SIZE = V(1.05, .575, 9.10), 34, -34, .66            # where its feet stand, which way it looks (0 = as he does), how upright it sits
NECK = V(0, -.47, .07); NOD = 27                                    # its head turns here, and is held level
WING = {"L": V(-.12, -.20, .10), "R": V(.12, -.20, .10)}
OPEN = {**flight.REST, "lift": 38, "sweep": -14, "elbow": 30, "wrist": -36, "fan": -14, "hand": 14}
YS, HW, HH, ZC = (-.31, -.16, .02, .22, .40, .60), (.175, .222, .225, .185, .12, .07), (.17, .205, .205, .165, .09, .05), (.02, -.02, -.03, -.01, .015, .02)


def on(y, deg, e, out=1.):
    a, b, c = [np.interp(y, YS, q) for q in (HW, HH, ZC)]; t = math.radians(deg); return V(e * a * out * math.sin(t), y, c + b * out * math.cos(t)), V(e * math.sin(t), 0, math.cos(t))


def shut(b, e):
    w = {"Body": 1.}
    for i in range(7): p, n = on(.02, 62 + i * 7, e, 1.05); b.feather(p, (e * (.125 - .014 * i), 1.0 - .075 * i, .075 - .018 * i), .052, n, w, bow=.02, rows=4, tip=.8)                         # the long ones, one over the other, crossed above the tail
    for k, (y0, y1, n_, a0, a1, wide, out) in enumerate(((-.04, .56, 7, 34, 108, .076, 1.08), (-.14, .28, 7, 32, 112, .078, 1.13), (-.23, .10, 7, 30, 112, .070, 1.17), (-.31, -.06, 6, 34, 108, .066, 1.19))):
        for i in range(n_ - 1, -1, -1):
            a = a0 + (a1 - a0) * i / (n_ - 1); p, n = on(y0, a, e, out); q, _ = on(y1 - .05 * i / n_, a * .93 + 4, e, out * (1.0 if k else 1.05)); b.feather(p, q, wide, n, w, bow=.015, rows=3, tip=.5)


def pieces():
    """name -> (points, faces, uv), all in studs on his body"""
    b = crow.build(); top = [max(w, key=w.get) for w in b.w]; group = lambda t: "CrowHead" if t in ("Head", "Jaw") else "CrowLeft" if t.startswith("WingR") else "CrowRight" if t.startswith("WingL") else "CrowBody"
    who = [group(t) for t in top]; P = np.array(b.v, float); W = b.w; out = {}
    done = {}; T = dict(flight.bones(OPEN))                                                                                              # the open wings, bent as the flock's are
    for k, (par, a, _) in crow.BONES.items(): M = done.get(par, np.eye(4)); h = np.eye(4); h[:3, 3] = a; g = np.eye(4); g[:3, 3] = -V(*a); r = np.eye(4); r[:3, :3] = T.get(k, np.eye(3)); done[k] = M @ h @ r @ g
    Q = np.array([sum(x * (done[k] @ np.append(p, 1))[:3] for k, x in w.items()) if n in ("CrowLeft", "CrowRight") else p for p, w, n in zip(P, W, who)])
    names = sorted(set(who)); wing = crow.Bird(); [shut(wing, e) for e in (-1, 1)]
    a = math.radians(PITCH); RX = np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]]); n = math.radians(NOD); RN = np.array([[1, 0, 0], [0, math.cos(n), -math.sin(n)], [0, math.sin(n), math.cos(n)]]); y = math.radians(YAW); RY = np.array([[math.cos(y), -math.sin(y), 0], [math.sin(y), math.cos(y), 0], [0, 0, 1]])
    legs = np.array([t.startswith(("Leg", "Foot")) for t in top]); hip = V(0, .16, -.10); Q[legs] = (Q[legs] - hip) @ RX + hip                                              # it leans, its legs stay upright
    foot = hip + (V(0, .20, -.565) - hip) @ RX; place = lambda p: ((p - foot) @ RX.T) @ RY.T * SIZE + AT
    hd = np.array([k == "CrowHead" for k in who]); Q[hd] = (Q[hd] - NECK) @ RN.T + NECK; near = np.array([t == "Neck" for t in top]); Q[near] = (Q[near] - NECK) @ RN.T * .55 + (Q[near] - NECK) * .45 + NECK
    def part(pts, faces, uv, keep): ids = sorted({i for f in faces if keep(f) for i in f}); new = {i: k for k, i in enumerate(ids)}; return place(pts[ids]), [tuple(new[i] for i in f) for f in faces if keep(f)], [uv[i] for i in ids]
    for k in names: out[k] = part(Q, b.f, b.t, lambda f, k=k: who[f[0]] == k)
    out["CrowShut"] = part(np.array(wing.v, float), wing.f, wing.t, lambda f: True); return out, {"CrowHead": place(NECK[None])[0], "CrowLeft": place(WING["R"][None])[0], "CrowRight": place(WING["L"][None])[0]}
