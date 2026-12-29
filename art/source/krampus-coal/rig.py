"""Coal sack's coat and pieces, on Krampus's own bones. rig.py OUT : OUT/rigged.blend and OUT/KrampusCoal.glb. Two pieces are his alone: Stove (all of it hangs on the
chest, so the door never bends) and Grip, the hands on the bars, which Client/Living shakes."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import spec, body, kit, bpy
from body import S, arch, OUT, LOW, SPRING, FRONT
from look import load, shines, plain
shines(); rig = load("krampus", "rig"); rig.body, rig.spec = body, spec
trunk, clear, outfit, export = rig.trunk, rig.clear, rig.outfit, rig.export
rig.BELLS.update(Bell2=(-1.08, 6.02, -1, .56, "UpperTorso"), Bell3=(1.06, 5.26, -1, .60, "LowerTorso"))                       # beside the door, not in front of it


def door(x, y, z, more): return (arch(x, z, OUT - .03 + more, LOW - .02 - more, SPRING) < 0) & (y < -.25)


rig.trunk = lambda P, n: trunk(P, n) * ~door(P[:, 0], P[:, 1], P[:, 2], .05)


def kept(P, N, D, length, width, lift, fall):
    """no hair hangs over the door either"""
    ok = clear(P, N, D, length, width, lift, fall); T = rig.unit(D - N * (D * N).sum(1, keepdims=True)); d = rig.unit(T * np.cos(lift * np.pi / 2)[:, None] + N * np.sin(lift * np.pi / 2)[:, None]); p = P.copy()
    for i in range(9): ok &= ~door(p[:, 0], p[:, 1], p[:, 2], .16 * width); p = p + d * (length / 8)[:, None]; d = rig.unit(d + np.array([0, 0, -1.0]) * (fall / 4))
    return ok


def cool(o, out, where):
    me = o.data; g = kit.load(out + "/Hide_glow.png"); g = g[..., 0] if g.ndim == 3 else g; n = g.shape[0]; uv = np.empty(len(me.loops) * 2); me.uv_layers.active.data.foreach_get("uv", uv); uv = uv.reshape(-1, 2); P = kit.coords(o); cold, big, wrong = None, 0, []
    for f in me.polygons:
        if not where(P[list(f.vertices)].mean(0)): continue
        l = list(f.loop_indices); v = max(g[min(n - 1, max(0, int((1 - b) * n))), min(n - 1, int(a * n))] for a, b in np.vstack([uv[l], uv[l].mean(0)]))
        if v > .12: wrong += l
        elif f.area > big: cold, big = uv[l].mean(0), f.area
    uv[wrong] = cold; me.uv_layers.active.data.foreach_set("uv", uv.ravel()); print("cooled", o.name, len(wrong) // 3)


def dressed(out, O, mat):
    b = body.belly(); parts = outfit(out, {**O, "Torso": b}, mat); bpy.data.objects.remove(b)
    for n in ("Stove", "Grip"): o = O[n]; o.data.uv_layers.active.name = "UVMap"; rig.dress(o, {"UpperTorso": np.ones(len(kit.coords(o)))}); parts[n] = o
    # slivers so small that no dot of the picture is theirs take their colour from whatever lies beside them there, and beside them there may be fire
    dark = lambda c: (c[1] - body.bowed(c[0]) - FRONT < -.01 and arch(c[0], c[2], body.INN, LOW + .46, SPRING) > .01) or arch(c[0], c[2], body.INN, LOW + .46, SPRING) > .105
    for n, where in (("Stove", dark), ("LeftArm", lambda c: c[2] > 5.1), ("ClawLeg", lambda c: c[2] > 1.2), ("HoofLeg", lambda c: c[2] > 1.2), ("Torso", lambda c: True)): cool(O[n], out, where)
    return parts


rig.clear, rig.outfit = kept, dressed
rig.export = lambda path, made, r: export(path.replace("Krampus.glb", "KrampusCoal.glb"), made + [bpy.data.objects["Stove"], plain(bpy.data.objects["Grip"])], r)
if __name__ == "__main__":
    rig.main(sys.argv[sys.argv.index("--") + 1])
