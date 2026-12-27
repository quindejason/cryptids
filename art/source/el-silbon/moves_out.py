"""Writes moves.py as the game's own table: moves_out.py OUT -> OUT/ElSilbon.moves.luau (kept as scripts/.../Cinema/Moves/ElSilbon.luau)."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
from moves import SPEC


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
    count, poses, acts, kill, victim, stunned, carry = [S.pop(k) for k in ("Counting", "Poses", "Acts", "Kill", "Victim", "Stunned", "carry")]
    o = ["-- How El Silbón moves, in the same units as Shared/Moves. Written by art/source/el-silbon/moves_out.py: change moves.py there, not this.",
         "-- Step, Knees, Carry, Lips, Hat, HatSlip, Brim, Held, SackDir and SackTail are explained in Client/Motion.", "local V3 = Vector3.new", "local ElSilbon = {"]
    for k, v in S.items():
        o.append("\t%s = %s," % (k, value(v)))
    o.append("\ttrim = true, -- he has lips, a hat, a sack and loose cloth")
    o.append("\tcarry = {")
    for side, c in carry.items():
        o.append("\t\t%s = { at = %s, pole = %s, grip = %s, turn = CFrame.new(0, 0, 0, %s) }," % (side, v3(c["at"]), v3(c["pole"]), num(c["grip"]), ", ".join(num(x) for x in np.array(c["turn"]).flatten())))
    o.append("\t},")
    o.append("\tStunned = %s," % flat(stunned))
    each = lambda ks: "{ " + ", ".join("{ \"%s\", %s%s }" % (k[0], num(k[1]), "".join(", " + row(x) for x in k[2:])) for k in ks) + " }"
    o.append("\tCounting = { long = %s, every = %s, blendIn = %s, blendOut = %s, pole = %s, hold = %s, shown = %s, bones = %s, inside = %s, keys = {\n%s\t}, Down = {\n%s\t} }," % (
        *[num(count[k]) for k in ("long", "every", "blendIn", "blendOut")], v3(count["pole"]), row(count["hold"]), row(count["shown"]), each(count["bones"]), each(count["inside"]), keys(count["keys"], "\t\t"), keys(count["Down"], "\t\t")))
    o.append("\tPoses = {")
    for n, p in poses.items():
        o.append("\t\t%s = %s," % (n, flat(p)))
    o.append("\t},\n\tActs = {")
    for n, a in acts.items():
        head = ", ".join("%s = %s" % (k, num(v)) for k, v in a.items() if k != "keys")
        o.append("\t\t%s = { %s, keys = {\n%s\t\t} }," % (n, head, keys(a["keys"], "\t\t\t")))
    o.append("\t},\n\tKill = {\n%s\t}," % keys(kill, "\t\t"))
    ks, mouth = victim.pop("keys"), victim.pop("mouth")
    o.append("\tVictim = { %s, mouth = { %s, %s }," % (", ".join("%s = %s" % (k, '"%s"' % v if isinstance(v, str) else value(v)) for k, v in victim.items()), v3(mouth[0]), v3(mouth[1])))
    for k in ks:
        o.append("\t\t{ %s, %s%s }," % (num(k[0]), ", ".join(v3(x) for x in k[1:6] if not isinstance(x, str)), ", snap = true" if k[-1] == "snap" else ""))
    o += ["\t},", "}", "ElSilbon.Acts.Roar = ElSilbon.Acts.Whistle -- the game calls every monster's call Roar", "return ElSilbon", ""]
    with open(out + "/ElSilbon.moves.luau", "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(o))
    print("moves written", len("\n".join(o)))


main(sys.argv[sys.argv.index("--") + 1])
