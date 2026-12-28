"""Puts Pull and PullLow into the game's tables (Cinema/Moves/Double and Cinema/Views/Double), and nothing else: every other line stays byte for byte as it is.
  python pull_out.py        run it again after every change to pulls.py or pulls_view.py. It needs numpy, no Blender. As ../wendigo/pull_out.py, but it keeps whatever line ends the file has.
tools/hands.py writes the whole Views file from view.py, which doesn't know these two: run this again after that."""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
GAME = os.path.join(HERE, "..", "..", "..", "scripts", "ReplicatedStorage", "Cinema")
import pulls, pulls_view
from view import VIEW
SAYS = {"Pull": "somebody is dragged out of a closet, an outhouse, a thicket (Shared/Drag has the same moments). Made by art/source/skinwalker/pulls.py", "PullLow": "the same, from under a bed, out of a log"}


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
    end = "\r\n" if "\r\n" in raw else "\n"
    lines = raw.split(end)
    for name in acts:                                                            # what an earlier run left
        at = [i for i, l in enumerate(lines) if l.startswith("\t\t%s = { long" % name)]
        if at:
            del lines[at[0]:lines.index("\t\t} },", at[0]) + 1]
    last = lines.index("\t},", lines.index("\tActs = {"))                        # behind his other acts
    new = [l for name, act in acts.items() for l in block(name, act, digits, notes.get(name))]
    lines[last:last] = new
    open(path, "w", encoding="utf-8", newline="").write(end.join(lines))
    print(os.path.basename(os.path.dirname(path)), "Double", len(new), "lines")


put(os.path.join(GAME, "Moves", "Double.luau"), pulls.acts(), 4, SAYS)
put(os.path.join(GAME, "Views", "Double.luau"), pulls_view.acts(VIEW), 3, {})
