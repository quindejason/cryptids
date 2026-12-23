"""Turn script exports from Studio into files under scripts/.

In Studio, tools/export.luau returns the scripts as JSON in pieces. Save each piece to a
file, then run:  python3 tools/split_export.py piece1.txt piece2.txt ...
Give it every piece at once: scripts that are no longer in the game are removed from scripts/.
"""
import json, pathlib, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent / "scripts"
KIND = {"ModuleScript": ".luau", "Script": ".server.luau", "LocalScript": ".client.luau"}

written = set()
for name in sys.argv[1:]:
    text = pathlib.Path(name).read_text()
    for item in json.loads(text[text.index("["):text.rindex("]") + 1]):
        path = ROOT.joinpath(*item["path"].split(".")[:-1]) / (item["path"].split(".")[-1] + KIND[item["class"]])
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(item["source"].rstrip("\n") + "\n")
        written.add(path)

if written:
    for old in ROOT.rglob("*.luau"):
        if old not in written:
            old.unlink()
            print("removed", old.relative_to(ROOT))
print(len(written), "scripts written")
