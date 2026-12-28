"""Puts Pull, PullLow and the ability (Howl, Chill) into the game's tables, and nothing else: every other line of the four files stays byte for byte as it is (some were made by hand).
  python pull_out.py wendigo | el-silbon        run it again after every change"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
WHO = sys.argv[1]
sys.path[:0] = [os.path.join(HERE, "..", WHO), os.path.join(HERE, "..", "tools"), HERE]
GAME = os.path.join(HERE, "..", "..", "..", "scripts", "ReplicatedStorage", "Cinema")
NAME, LAST = {"wendigo": ("Wendigo", "Howl"), "el-silbon": ("ElSilbon", "Chill")}[WHO]
from moves import SPEC
if WHO == "wendigo":
    from view import VIEW
else:
    from hands import VIEW
SAYS = {"Pull": "somebody is dragged out of a closet, an outhouse, a thicket (Shared/Drag has the same moments). Made by art/source/%s/pulls.py" % WHO, "PullLow": "the same, from under a bed, out of a log, a hole in the snow",
        "Howl": "Hunger: it folds over its empty belly, throws its head back and shrieks (1.3 s), then drops into the hunt", "Chill": "the cold whistle: he draws back, then blows it out ahead of him (0.9 s)"}


def num(v, digits):
    s = ("%.*f" % (digits, v)).rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def block(name, act, digits, note):
    head = ", ".join("%s = %s" % (k, num(v, 4)) for k, v in act.items() if k != "keys")
    out = ["\t\t%s = { %s, keys = {%s" % (name, head, " -- " + note if note else "")]
    for k in act["keys"]:
        what = ", ".join("%s = { %s }" % (n, ", ".join(num(q, digits) for q in v)) for n, v in k[1].items())
        out.append("\t\t\t{ %s, %s%s }," % (num(k[0], 4), "{ " + what + " }" if what else "{}", ", snap = true" if len(k) > 2 else ""))
    return out + ["\t\t} },"]


def put(path, acts, digits, notes):
    raw = open(path, encoding="utf-8", newline="").read()
    assert "\r" not in raw
    lines = raw.split("\n")
    where = None
    for name in ("Pull", "PullLow", LAST):
        at = [i for i, l in enumerate(lines) if l.startswith("\t\t%s = { long" % name)]
        if at:
            end = next(i for i in range(at[0], len(lines)) if lines[i] == "\t\t} },")
            del lines[at[0]:end + 1]
            where = at[0] if where is None else where
    new = [l for name in ("Pull", "PullLow", LAST) for l in block(name, acts[name], digits, SAYS[name] if notes else name == LAST and "see Moves/%s" % NAME)]
    lines[where:where] = new
    open(path, "w", encoding="utf-8", newline="\n").write("\n".join(lines))
    print(os.path.basename(os.path.dirname(path)), NAME, len(new), "lines")


put(os.path.join(GAME, "Moves", NAME + ".luau"), SPEC["Acts"], 4, True)
put(os.path.join(GAME, "Views", NAME + ".luau"), VIEW["Acts"], 3, False)
