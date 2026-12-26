"""boards.py and settle.py of tools/ for Sallow Fork: every board of all seven kits, then the furniture of the hollow's houses pushed out of walls and beams.
blender -b -P fair/fit.py -- OUT       (from art/source)   writes OUT/boards.pkl and OUT/HollowHousesNotes.luau. After it: tools/clash.py"""
import sys, os
here = os.getcwd()
sys.path[:0] = [os.path.join(here, "tools"), os.path.join(here, "fork"), os.path.join(here, "fair")]


def run(file, *swaps):
    src = open(os.path.join(here, "tools", file), encoding="utf8").read()
    for a, b in swaps:
        assert a in src, a
        src = src.replace(a, b)
    exec(compile(src, file, "exec"), {"__name__": "__main__", "__file__": os.path.join(here, "tools", file)})


if "clash" in sys.argv:                     # ... -- clash boards.pkl place.rbxlx report.txt
    sys.argv.remove("clash")
    run("clash.py", ("np.array(green))", "np.array(green, bool))"), ('if t["name"] in BOARDS]', 'if any(axes(np.asarray(p, float)) is not None for p, _ in BOARDS[t["name"]][:400])]'))
    sys.exit()
run("boards.py", ('("houses", "wood", "gear")', '("hollow", "rides", "trees", "small", "houses", "wood", "gear")'))
import carpentry
carpentry.NOTES.clear()
sys.path[:0] = [os.path.join(here, "fork")]
sys.modules.pop("houses", None)
sys.modules.pop("hollow", None)
run("settle.py", ("import kit, carpentry, houses", "import kit, carpentry, hollow as houses"), ("PineHousesNotes.luau", "HollowHousesNotes.luau"))
