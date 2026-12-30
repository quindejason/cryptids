"""The moves for the game:  blender -b --factory-startup --python export.py -- REPO   writes scripts/ReplicatedStorage/Cinema/Acts/<Set>.luau, one script for each set in clips.SETS.
A move is 30 pictures a second (fps = something else for a very fast one, a stride 32 pictures), 40 numbers each, two bytes a number, as text. Shared/Acts reads it."""
import sys, os, base64
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from r15 import FPS, LEG, solve, rotvec, curve
import clips

NUMBERS = 40


def frame(P, clip, t):
    v = list(P.hips - P.rest)
    v += list(rotvec(P.H)) + list(rotvec(P.J["Waist"])) + list(rotvec(P.HD))
    for n in ("Left", "Right"):
        v += list(rotvec(P.J[n + "Shoulder"])) + [rotvec(P.J[n + "Elbow"])[0]] + list(rotvec(P.J[n + "Wrist"]))
    for foot, F, out in ((P.lfoot, P.LF, P.lknee), (P.rfoot, P.RF, P.rknee)):
        v += list(foot) + list(rotvec(F)) + [np.radians(out)]
    return v


def bake(clip):
    n = 32 if clip.get("stride") else max(2, int(round(clip["long"] * clip.get("fps", FPS))))
    rows = []
    for i in range(n if clip.get("loop") else n + 1):
        t = clip["long"] * i / n
        rows.append(frame(solve(clip, t), clip, t))
    a = np.array(rows)
    turns = [3, 6, 9, 12, 16, 19, 23, 29, 36]      # the same turn can be written two ways round: the one that is nearer to the picture before
    for i in range(1, len(a)):
        for j in turns:
            v, w = a[i, j:j + 3], np.linalg.norm(a[i, j:j + 3])
            if w > 2.2:
                o = v * (1 - 2 * np.pi / w)
                if np.linalg.norm(o - a[i - 1, j:j + 3]) < np.linalg.norm(v - a[i - 1, j:j + 3]):
                    a[i, j:j + 3] = o
    assert a.shape[1] == NUMBERS and np.isfinite(a).all()
    q = np.clip(np.round(a * 5000), -32767, 32767).astype("<i2")
    return len(rows), base64.b64encode(q.tobytes()).decode()


def main(repo):
    out = os.path.join(repo, "scripts", "ReplicatedStorage", "Cinema", "Acts")
    os.makedirs(out, exist_ok=True)
    for name, members in clips.SETS.items():
        L = ["-- Written by art/source/survivor/export.py out of Blender poses. Don't change it here. What the numbers mean: Shared/Acts", "return {"]
        for m in members:
            c = clips.ALL[m]
            n, text = bake(c)
            extra = "".join(", %s = %s" % (k, ("%.4g" % c[k]) if not isinstance(c[k], (dict, bool)) else str(c[k]).lower() if isinstance(c[k], bool) else "{ " + ", ".join("%s = %.4g" % q for q in c[k].items()) + " }")
                            for k in ("stride", "stand", "low", "loop", "upper", "rooted", "marks") if c.get(k))
            L.append('\t%s = { long = %.4g, n = %d%s, data = "%s" },' % (m, c["long"], n, extra, text))
        L.append("}")
        with open(os.path.join(out, name + ".luau"), "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(L) + "\n")
        print(name, len(members), "moves", sum(map(len, L)), "characters")


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1])
