# push.py base out.rbxm [name name ..] : every script that differs from the commit "base", packed for CinemaBuilders/Sync. base = the commit whose scripts the
# shared place has now (the newest "in the shared place, version ..." in git log). Sync leaves alone whatever is not as in base, and says so.
# With COMMITTED=1 before it: as they are in the newest commit, without what somebody is still working on in this folder.
# Then: upload out.rbxm as a Model of the game's group (POST /assets/v1/assets, assetType Model), and in Edit, with the number it gets:
#   return require(game.ServerStorage.CinemaBuilders.Sync:Clone())(game:GetObjects("rbxassetid://<id>")[1], "<date>_<what>")
import subprocess, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from scriptpack import pack
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))) + "/"; BASE = sys.argv[1]; DONE = os.environ.get("COMMITTED")
def summ(t):
    v = 0
    for c in t.replace("\r\n", "\n").strip(" \t\n\r\f\v").encode("utf8"): v = (v * 31 + c) % 2147483648
    return v
rows = []; names = []
subprocess.run(["git", "-C", R, "add", "-N", "scripts"])
for l in subprocess.run(["git", "-C", R, "diff", "--name-status", "--no-renames", BASE] + (["HEAD"] if DONE else []) + ["--", "scripts"], capture_output=True, text=True).stdout.splitlines():
    p = l.split("\t")[-1].strip(); name = p[len("scripts/"):]
    if l[0] == "D": print("GONE, take it out by hand:", name); continue
    if not p.endswith(".luau") or len(sys.argv) > 3 and not any(x in name for x in sys.argv[3:]): continue
    s = subprocess.run(["git", "-C", R, "show", "HEAD:" + p], capture_output=True).stdout.decode("utf8") if DONE else open(R + p, encoding="utf8").read()
    g = subprocess.run(["git", "-C", R, "show", BASE + ":" + p], capture_output=True); old = summ(g.stdout.decode("utf8")) if g.returncode == 0 else 0
    if summ(s) == old: continue
    cls = "Script" if name.endswith(".server.luau") else "LocalScript" if name.endswith(".client.luau") else "ModuleScript"; n = len(rows) + 1; names.append(name)
    rows.append(("%s|%s %s" % (name, old, cls), s.replace("\r\n", "\n")))
pack(sys.argv[2], rows); print(len(rows), *names)
