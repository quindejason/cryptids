# push.py base out.rbxmx [name name ..] : every script that differs from the commit "base", packed for CinemaBuilders/Sync. base = the commit whose scripts the
# shared place has now (the newest "in the shared place, version ..." in git log). Sync leaves alone whatever is not as in base, and says so.
# Then: upload out.rbxmx as a Model of the game's group (POST /assets/v1/assets, assetType Model), and in Edit, with the number it gets:
#   return require(game.ServerStorage.CinemaBuilders.Sync:Clone())(game:GetObjects("rbxassetid://<id>")[1], "<date>_<what>")
import subprocess, sys, os
from xml.sax.saxutils import escape
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))) + "/"; BASE = sys.argv[1]
def summ(t):
    v = 0
    for c in t.replace("\r\n", "\n").strip(" \t\n\r\f\v").encode("utf8"): v = (v * 31 + c) % 2147483648
    return v
rows = []; names = []
subprocess.run(["git", "-C", R, "add", "-N", "scripts"])
for l in subprocess.run(["git", "-C", R, "diff", "--name-status", "--no-renames", BASE, "--", "scripts"], capture_output=True, text=True).stdout.splitlines():
    p = l.split("\t")[-1].strip(); name = p[len("scripts/"):]
    if l[0] == "D": print("GONE, take it out by hand:", name); continue
    if not p.endswith(".luau") or len(sys.argv) > 3 and not any(x in name for x in sys.argv[3:]): continue
    s = open(R + p, encoding="utf8").read(); assert "]]>" not in s, p
    g = subprocess.run(["git", "-C", R, "show", BASE + ":" + p], capture_output=True); old = summ(g.stdout.decode("utf8")) if g.returncode == 0 else 0
    if summ(s) == old: continue
    cls = "Script" if name.endswith(".server.luau") else "ModuleScript"; n = len(rows) + 1; names.append(name)
    rows.append('<Item class="ModuleScript" referent="R%d"><Properties><string name="Name">%s</string><ProtectedString name="Source"><![CDATA[%s]]></ProtectedString></Properties><Item class="StringValue" referent="V%d"><Properties><string name="Name">Was</string><string name="Value">%s %s</string></Properties></Item></Item>' % (n, escape(name), s.replace("\r\n", "\n"), n, old, cls))
open(sys.argv[2], "w", encoding="utf8", newline="\n").write('<roblox version="4"><Item class="Folder" referent="R0"><Properties><string name="Name">Pack</string></Properties>%s</Item></roblox>' % "".join(rows)); print(len(rows), *names)
