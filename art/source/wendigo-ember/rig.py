"""Ember heart's skeleton, fur and pieces: the Wendigo's own rig, without its icicles, and with the Core hanging in the chest as a piece of its own.
  rig.py OUT : OUT/rigged.blend and OUT/WendigoEmber.glb"""
import sys, os, importlib.util
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import kit, bpy, spec, render
own = render.material


def material(out, sheet, alpha=False):
    m = own(out, sheet, alpha)
    T = m.node_tree
    p = next(n for n in T.nodes if n.type == "BSDF_PRINCIPLED")
    t = T.nodes.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(out + "/%s_glow.png" % sheet)
    t.image.colorspace_settings.name = "Non-Color"
    colour = next(n for n in T.nodes if n.type == "TEX_IMAGE" and n.image.filepath.endswith("_color.png"))
    T.links.new(colour.outputs[0], p.inputs["Emission Color"])
    k = T.nodes.new("ShaderNodeMath")
    k.operation, k.name = "MULTIPLY", "Glow"
    k.inputs[1].default_value = 2.2
    T.links.new(t.outputs[0], k.inputs[0])
    T.links.new(k.outputs[0], p.inputs["Emission Strength"])
    return m


render.material = material
s = importlib.util.spec_from_file_location("wendigo_rig", os.path.join(HERE, "..", "wendigo", "rig.py"))
rig = importlib.util.module_from_spec(s)
s.loader.exec_module(rig)
rig.ice = lambda out, obs, g: {}
_mane = rig.mane


def mane(P, n):
    """Burnt away over the hole in its chest, so the heart can be seen from in front."""
    x, y, z = P.T
    gone = (y < -.25) & (z < 8.33 - .25 * np.abs(x - .18)) & (x > -.30) & (x < .62)
    return np.where(gone, 0, _mane(P, n))


rig.mane = mane
_export, _check = rig.export, rig.check


def check(parts):
    """Before the pieces are cut: the Core is dressed and bound like everything else."""
    o = bpy.data.objects["Core"]
    o.data.uv_layers.active.name = "UVMap"
    rig.dress(o, {"UpperTorso": np.ones(len(o.data.vertices))})
    rig.bind(o, bpy.data.objects["Rig"])
    _check(parts)


def export(path, made, skeleton):
    _export(path.replace("Wendigo.glb", "WendigoEmber.glb"), made + [plain(bpy.data.objects["Core"])], skeleton)


from look import plain
rig.check, rig.export = check, export
if __name__ == "__main__":
    rig.main(sys.argv[sys.argv.index("--") + 1])
