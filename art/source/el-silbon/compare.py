"""The whole sculpt beside Brady's sheet, at the same scale."""
import sys, os
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import kit
out = sys.argv[sys.argv.index("--") + 1]
kit.fresh()
for n in ("Head", "Chest", "LeftArm", "LeftFoot", "Trousers", "Shirt", "LeftSleeve", "Hat", "Sack", "Hair"):
    o = kit.recall(n, out + "/hi_%s.npz" % n)
    if n.startswith("Left"):
        kit.mirror(o, n.replace("Left", "Right"))
sheet = kit.load(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../our-four/el-silbon-sheet.png"))[:, :, :3]
pics = []
for v, mid in (("front", 302), ("right", 750), ("back", 1228)):
    kit.look(out + "/_c.png", (500, 1024), at=(0, 0, 5.6), high=1024 / 90.2, view=v)
    pics += [sheet[:, mid - 250:mid + 250], kit.load(out + "/_c.png")]
kit.side_by_side(out + "/compare.png", pics)
