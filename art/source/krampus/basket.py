"""Only his basket, in the size gear.py gives it, for the body that is in the game already: rig.py makes the whole body, and that is not needed for one piece.
  blender -b -P krampus/basket.py -- krampus OUT        OUT/KrampusBasket.glb
One mesh Basket on one bone Basket. No picture in the file: the piece takes over the SurfaceAppearance of the old Basket (same picture, same places on it).
Prints where its middle belongs and how big it is, in studs from the root part of a body of scale 1: x right, y up, z behind."""
import sys, os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), HERE]
OUT = sys.argv[sys.argv.index("--") + 2]
import numpy as np, bpy
import kit, gear
from rigging import armature, bind, export

bpy.ops.wm.read_factory_settings(use_empty=True)
JOINT, TALL = (0, .55, 8.40), 5.6                                                  # the bone Basket, as in rig.py. TALL = how high the root part is
rig = armature({"Basket": (None, JOINT)})
o = gear.basket(gear.T()).mesh(bpy.data.materials.new("Gear"))
o.name = o.data.name = "Basket"
g = o.vertex_groups.new(name="Basket")
g.add(range(len(o.data.vertices)), 1, "REPLACE")
bind(o, rig)
P = np.array([v.co[:] for v in o.data.vertices])
low, high = P.min(0), P.max(0)
mid, size = (low + high) / 2, high - low
print("middle (%.3f, %.3f, %.3f)  size (%.3f, %.3f, %.3f)" % (-mid[0], mid[2] - TALL, mid[1], size[0], size[2], size[1]))
export(os.path.join(OUT, "KrampusBasket.glb"), [o], rig)
