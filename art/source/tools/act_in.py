"""Puts one act of an exported table into the game's own file and leaves everything else in there as it is (some of them were changed by hand since): act_in.py NEW.luau GAME.luau Act"""
import re, sys
new, game, name = sys.argv[1:4]
a, b = (open(p, encoding="utf-8", newline="").read() for p in (new, game))
block = re.search(r"^\t\t%s = \{.*?^\t\t\} \},\n" % name, a, re.S | re.M).group(0)
old = re.search(r"^\t\t%s = \{.*?^\t\t\} \},\n" % name, b, re.S | re.M)
if old:
    b = b[:old.start()] + block + b[old.end():]
else:
    at = b.index("\n\t},", b.index("\n\tActs = {")) + 1
    b = b[:at] + block + b[at:]
open(game, "w", encoding="utf-8", newline="").write(b)
