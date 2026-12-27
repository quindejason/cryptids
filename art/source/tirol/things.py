# things.py : what stands in and around the houses of Krampus's village. The best of the old kits (../alpine, ../alm) in the new finish, under real snow, and much that is new.
#   b.sh tirol/things.py look [names]     pictures            b.sh tirol/things.py     TirolThings.glb and its Notes
# A lid, a door, a wheel is a prop of its own that turns round its (0, 0, 0). x = right, y = back, z = up, front = -y.
import sys, os, math, importlib.util
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "alpine"), os.path.join(HERE, "..", "tools")]
import numpy as np
import forge
import houses as alp                     # ../alpine/houses.py


def _load(name, *path):
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, "..", *path))
    m = importlib.util.module_from_spec(spec)
    sys.modules[name] = m
    spec.loader.exec_module(m)
    return m


village, meadow = _load("alpine_props", "alpine", "props.py"), _load("alm_props", "alm", "props.py")
import propkit
from propkit import ring, lathe
OLD = dict(propkit.PROPS)
sys.path[:0] = [HERE]
from alm import *
from alm import Alm
loft, pad = meadow.loft, meadow.pad

forge.use({
    alp.PLASTER: ("Plaster", (222, 218, 208), .03), alp.TIMBER: ("Rough", (106, 78, 60), .18), alp.WOOD: ("Rough", (138, 106, 80), .16), alp.SHINGLE: ("Rough", (104, 98, 96), .22),
    alp.STONE: ("Stone", (122, 122, 124), .14), alp.IRON: ("Paint", (52, 50, 50), .08), alp.SNOW: ("Snow", (226, 232, 244), .02), alp.RED: ("Paint", (136, 44, 38), .06), alp.GREEN: ("Paint", (58, 88, 68), .06),
    alp.BRASS: ("Brass", (206, 160, 82), .06), alp.CLOTH: ("Cloth", (150, 128, 98), .10), alp.PAPER: ("Cloth", (206, 196, 172), .08), alp.BREAD: ("Slab", (186, 132, 78), .10)})
PROPS = {}


def prop(f):
    PROPS[f.__name__] = f
    return f


def tilt(axis, a):
    """A turn round Roblox's x (0) or z (2), as Blender sees it."""
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    r = np.array([[1, 0, 0], [0, c, -s], [0, s, c]]) if axis == 0 else np.array([[c, -s, 0], [s, c, 0], [0, 0, 1.0]])
    w = np.array([[-1, 0, 0], [0, 0, 1], [0, 1, 0.0]])
    return w.T @ r @ w


def reforge(name, new=None):
    def f():
        out = [s for s in OLD[name]() if s.p]
        for s in out:
            s.name = (new or name) + ("_Leaf" if s.leaf else "_Solid")
        rows = NOTES.setdefault(new or name, [])
        rows.clear()
        for kind, p, q, roll in alp.NOTES.get(name, []):
            m = tilt(0, -roll) if kind == "slope" else tilt(2, -roll) if kind == "rampx" else tilt(0, roll) if kind == "slab" else Z(roll)
            kind = {"block": "solid", "slab": "solid", "post": "solid", "slope": "solid", "rampx": "solid", "wall": "solid"}.get(kind, kind)
            rows.append((kind, V(*p), V(*q), m, ""))
        return out
    f.__name__ = new or name
    PROPS[new or name] = f


for _n in ("Pew", "Altar", "Grave", "Shrine", "StoneWall", "Fence", "Steps", "LampPost", "WallLamp", "Stall", "Sweets", "Parcel1", "Parcel2", "Parcel3", "Boots", "BootsGiven", "Sledge", "Sleigh", "Well", "Trough", "WoodStack",
           "TileStove", "Table", "Settle", "WorkBench", "Oven", "BreadShelf", "Mugs", "ChurchBell", "BigStar", "Hay", "HayMan1", "HayMan2", "BeeHouse", "HuntStand", "MillWheel", "MillRace", "CoveredBridge",
           "MinePortal", "MineFrame", "MineRail", "Bus", "BusFlap", "MaskStand", "FarmBed", *("Sign" + q for q in ("Star", "Moon", "Heart", "Fish", "Key", "Bell", "Boot", "Tree"))):
    if _n in OLD:
        reforge(_n)
    else:
        print("NOT THERE", _n)


import small, stube, wild, gates, saint                          # made new by hand: these win over the old ones
PROPS.update(small.SMALL)
PROPS.update(stube.STUBE)
PROPS.update(wild.WILD)
PROPS.update(gates.GATES)
PROPS.update(saint.SAINT)
YELLOW = forge.dye("Paint", (196, 138, 46), .05)
for _n in ("Bus", "BusFlap"):                # the post buses are yellow
    def _bus(old=PROPS[_n]):
        meadow.PLASTER, was = YELLOW, meadow.PLASTER
        try:
            return old()
        finally:
            meadow.PLASTER = was
    PROPS[_n] = _bus

forge.SHADE[""] = dict(ground=True, reach=4.0, dirt=.2, mud=(.62, .64, .68), wet=.3, low=0.0)
VIEWS = {"NickShrine": ((0, -7, 5.4, 0, 0, 5.0), (3.4, -4.6, 5.2, 0, 0, 5.0), (-6, -11, 6.5, 0, 0, 4.4))}
if __name__ == "__main__":
    out, *a = sys.argv[sys.argv.index("--") + 1:]
    tag = os.environ.get("TAG", "")          # TAG=B with names: a second upload for the same kit
    forge.main("TirolThings" + tag, PROPS, a, out, "alpine", VIEWS)
    if a[:1] != ["look"]:
        write_notes(os.path.join(out, "TirolThings%sNotes.luau" % tag), None, "art/source/tirol/things.py")
