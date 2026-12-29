"""Black ice: splinters where the Yeti has fur, on his own bones. rig.py OUT : OUT/rigged.blend and OUT/YetiIce.glb. Pieces that are his alone: Case (the hollow in his
belly and the broken edge of it, hung on the chest so that it never bends), Climber and Pane, both without bones: Client/Living moves the climber."""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import spec, body, kit, bpy
from body import S, far_from, bowed, FRONT
from look import load, shines, plain
painter = load("yeti-ice", "paint")
shines(); import render; rig = load("yeti", "rig"); rig.body, rig.spec = body, spec
trunk, clear, grow, export = rig.trunk, rig.clear, rig.grow, rig.export
rig.trunk = lambda P, n: trunk(P, n) * ~((far_from(P[:, 0], P[:, 2]) < .24) & (P[:, 1] < .2))


def kept(P, N, D, length, width, lift, fall):
    """nothing hangs over the pane"""
    ok = clear(P, N, D, length, width, lift, fall); T = rig.unit(D - N * (D * N).sum(1, keepdims=True)); d = rig.unit(T * np.cos(lift * np.pi / 2)[:, None] + N * np.sin(lift * np.pi / 2)[:, None]); p = P.copy(); f = np.broadcast_to(fall, (len(P),))[:, None]
    for i in range(9): ok &= ~((far_from(p[:, 0], p[:, 2]) < .02 + .20 * width) & (p[:, 1] < .2)); d = rig.unit(d + np.array([0, 0, -1.0]) * (f / 4)); p = p + d * (length / 8)[:, None]
    return ok


def window(out):
    """the pane: a thin sheet, bowed like the edge it sits in"""
    n = 22; a, b = painter.PANE; X, Z = np.meshgrid(np.linspace(a[0], b[0], n), np.linspace(a[2], b[2], n)); o = far_from(X, Z); k = np.clip((o - .06) / .86, 0, None)                          # its rim is drawn in to the edge
    X2, Z2 = body.MID[0] + (X - body.MID[0]) * (1 - np.clip(k, 0, .4)), body.MID[2] + (Z - body.MID[2]) * (1 - np.clip(k, 0, .4)); Y = FRONT + .075 + bowed(X2, Z2); P = np.stack([X2, Y, Z2], 2).reshape(-1, 3); F = [(i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j) for i in range(n - 1) for j in range(n - 1) if min(o[i, j], o[i, j + 1], o[i + 1, j], o[i + 1, j + 1]) < .10]
    me = bpy.data.meshes.new("Pane"); me.from_pydata(P.tolist(), [], F); used = sorted({q for f in F for q in f}); ob = bpy.data.objects.new("Pane", me); bpy.context.scene.collection.objects.link(ob); uv = me.uv_layers.new(name="UVMap")
    for l in me.loops: p = P[l.vertex_index]; uv.data[l.index].uv = ((p[0] - a[0]) / (b[0] - a[0]), (p[2] - a[2]) / (b[2] - a[2]))
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons)); me.materials.append(render.material(out, "Pane", True)); return ob


def grown(O, g, mat):
    made = grow({n: O[n] for n in O if n not in ("Case", "Climber")}, g, mat)
    for n in ("Case", "Climber"): O[n].data.uv_layers.active.name = "UVMap"
    rig.dress(O["Case"], {"UpperTorso": np.ones(len(kit.coords(O["Case"])))}); return made


def sent(path, made, r):
    out = os.path.dirname(path); case = bpy.data.objects["Case"]; rig.bind(case, r); p = window(out); bpy.ops.wm.save_as_mainfile(filepath=out + "/rigged.blend"); export(path.replace("Yeti.glb", "YetiIce.glb"), made + [case, plain(bpy.data.objects["Climber"]), p], r)


rig.clear, rig.grow, rig.export = kept, grown, sent
if __name__ == "__main__":
    rig.main(sys.argv[sys.argv.index("--") + 1])
