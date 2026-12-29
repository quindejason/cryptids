"""What the looks for Robux share (bigfoot-white, krampus-coal, yeti-ice, ...): each is a body of its own on the free monster's bones, so it borrows that monster's
files and changes what it needs. wendigo-ember came first and has all this written out."""
import importlib.util, os, sys
import numpy as np
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")


def load(folder, name):
    """one file of the free monster, without mixing it up with ours of the same name"""
    s = importlib.util.spec_from_file_location("%s_%s" % (folder.replace("-", "_"), name), os.path.join(ROOT, folder, name + ".py")); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m


def field(fn):
    """the sculpture a function of the free monster makes, before it becomes a mesh"""
    import kit
    keep, old = {}, kit.from_field; kit.from_field = lambda name, f, *a: keep.setdefault("f", f)
    try: fn()
    except AttributeError:                                             # it went on working on the mesh, which there isn't
        if "f" not in keep: raise
    finally: kit.from_field = old
    return keep["f"]


def shines(power=2.2):
    """from now on every material whose <Sheet>_glow.png is there shines by it, as in the game"""
    import bpy, render
    own = render.material
    def material(out, sheet, alpha=False):
        m = own(out, sheet, alpha); p = out + "/%s_glow.png" % sheet
        if not os.path.exists(p): return m
        T = m.node_tree; b = next(n for n in T.nodes if n.type == "BSDF_PRINCIPLED"); t = T.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(p); t.image.colorspace_settings.name = "Non-Color"
        c = next(n for n in T.nodes if n.type == "TEX_IMAGE" and n.image.filepath.endswith("_color.png")); T.links.new(c.outputs[0], b.inputs["Emission Color"]); k = T.nodes.new("ShaderNodeMath"); k.operation, k.name = "MULTIPLY", "Glow"; k.inputs[1].default_value = power
        T.links.new(t.outputs[0], k.inputs[0]); T.links.new(k.outputs[0], b.inputs["Emission Strength"]); return m
    render.material = material


def plain(o):
    """a piece that the game moves or scales by itself: no bones in it, or it would go on following the body"""
    for m in [m for m in o.modifiers if m.type == "ARMATURE"]: o.modifiers.remove(m)
    w = o.matrix_world.copy(); o.parent = None; o.matrix_world = w; o.vertex_groups.clear(); return o


def save_glow(out, sheet, C, G):
    import kit
    from project import fill
    kit.save(out + "/%s_glow.png" % sheet, np.clip(fill(G[..., None], C.good)[..., 0], 0, 1))
