"""Writes a creature's moves.py as the game's own table: moves_out.py CREATURE OUT -> OUT/<Id>.moves.luau (kept as scripts/.../Cinema/Moves/<Id>.luau)."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ARGS = sys.argv[sys.argv.index("--") + 1:]
sys.path[:0] = [HERE, os.path.join(HERE, "..", ARGS[0])]
from moves import SPEC, WHO, ROAR
import spec


def num(v):
    s = ("%.4f" % v).rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def row(v):
    return "{ " + ", ".join(num(x) for x in v) + " }"


def v3(v):
    return "V3(" + ", ".join(num(x) for x in v) + ")"


def flat(d):
    """A table on one line."""
    if not d:
        return "{}"
    return "{ " + ", ".join("%s = %s" % (k, value(v)) for k, v in d.items()) + " }"


def value(v):
    if isinstance(v, str):
        return '"%s"' % v
    if v is True or v is False:
        return "true" if v else "false"
    if isinstance(v, dict):
        return flat(v)
    if isinstance(v, (tuple, list)):
        return row(v)
    return num(v)


def keys(ks, tab):
    return "".join("%s{ %s, %s%s },\n" % (tab, num(k[0]), flat(k[1]), ", snap = true" if len(k) > 2 else "") for k in ks)


def main(out):
    S = dict(SPEC)
    poses, acts, kill, victim, stunned = [S.pop(k) for k in ("Poses", "Acts", "Kill", "Victim", "Stunned")]
    lift = S.pop("Lift", None)
    carry, hang, trim = S.pop("carry", {}), S.pop("hang", {}), S.pop("trim", True)
    ID = spec.NAME
    o = ["-- How %s moves, in the same units as Shared/Moves. Written by art/source/tools/moves_out.py: change art/source/%s/moves.py, not this." % (WHO, ARGS[0]),
         "-- Everything that is not explained in Shared/Moves is explained in Client/Motion.", "local V3 = Vector3.new", "local %s = {" % ID]
    for k, v in S.items():
        o.append("\t%s = %s," % (k, value(v)))
    if trim:
        o.append("\ttrim = true, -- it has loose bits that follow the body")
    if hang:
        o.append("\thang = { " + ", ".join('%s = { "%s", %s }' % (n, h[0], ", ".join(num(v) for v in h[1:])) for n, h in sorted(hang.items())) + " },")
    if carry:
        o.append("\tcarry = {")
    for side, c in carry.items():
        o.append("\t\t%s = { at = %s, pole = %s, grip = %s, turn = CFrame.new(0, 0, 0, %s) }," % (side, v3(c["at"]), v3(c["pole"]), num(c["grip"]), ", ".join(num(x) for x in np.array(c["turn"]).flatten())))
    if carry:
        o.append("\t},")
    o.append("\tStunned = %s," % flat(stunned))
    o.append("\tPoses = {")
    for n, p in poses.items():
        o.append("\t\t%s = %s," % (n, flat(p)))
    o.append("\t},\n\tActs = {")
    for n, a in acts.items():
        head = ", ".join("%s = %s" % (k, num(v)) for k, v in a.items() if k != "keys")
        o.append("\t\t%s = { %s, keys = {\n%s\t\t} }," % (n, head, keys(a["keys"], "\t\t\t")))
    o.append("\t},\n\tKill = {\n%s\t}," % keys(kill, "\t\t"))
    if lift:
        o.append("\tLift = { %s }, -- how high he takes them: { seconds, studs }, as far as there is room above (Moves.lift)" % ", ".join(row(k) for k in lift))
    o.append("\tVictim = { " + ", ".join("%s = %s" % (k, value(v)) for k, v in victim.items() if k != "keys") + ",")
    for k in victim["keys"]:
        o.append("\t\t{ %s, %s%s }," % (num(k[0]), ", ".join(v3(x) for x in k[1:6] if not isinstance(x, str)), ", snap = true" if k[-1] == "snap" else ""))
    o += ["\t},", "}", "%s.Acts.Roar = %s.Acts.%s -- the game calls every monster's call Roar" % (ID, ID, ROAR), "return %s" % ID, ""]
    with open(out + "/%s.moves.luau" % ID, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(o))
    print("moves written", len("\n".join(o)))


main(ARGS[1])
