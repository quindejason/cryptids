"""One .glb that carries many surfaces to Roblox in a single upload: a small plate for each, wearing its colour, normal and roughness picture.
  surfcase.py -- OUT FILE Name Name ...      reads OUT/s_<Name>_*.png, writes OUT/FILE.glb (jpeg inside, keep it under 20 MB)
Load the uploaded model and read the ids off the SurfaceAppearances: they work in a MaterialVariant."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
import numpy as np
import kit

METAL = {"Tin": .35, "Rust": .1, "Paint": .1, "Brass": .55}

if __name__ == "__main__":
    out, file, *names = sys.argv[sys.argv.index("--") + 1:]
    kit.fresh()
    for i, n in enumerate(names):
        rough = kit.load(os.path.join(out, "s_%s_rough.png" % n))[:, :, 0]
        kit.save(os.path.join(out, "mr_%s.png" % n), np.stack([np.zeros_like(rough), rough, np.full_like(rough, METAL.get(n, 0))], 2))
        bpy.ops.mesh.primitive_plane_add(size=4, location=(i * 5, 0, 0))
        o = bpy.context.object
        o.name = o.data.name = "Surf_" + n
        m = bpy.data.materials.new("Surf_" + n)
        m.use_nodes = True
        t = m.node_tree
        b = next(x for x in t.nodes if x.type == "BSDF_PRINCIPLED")

        def pic(path, data):
            x = t.nodes.new("ShaderNodeTexImage")
            x.image = bpy.data.images.load(path)
            if data:
                x.image.colorspace_settings.name = "Non-Color"
            return x.outputs[0]
        t.links.new(pic(os.path.join(out, "s_%s_color.png" % n), False), b.inputs["Base Color"])
        nm = t.nodes.new("ShaderNodeNormalMap")
        t.links.new(pic(os.path.join(out, "s_%s_normal.png" % n), True), nm.inputs["Color"])
        t.links.new(nm.outputs[0], b.inputs["Normal"])
        s = t.nodes.new("ShaderNodeSeparateColor")
        t.links.new(pic(os.path.join(out, "mr_%s.png" % n), True), s.inputs[0])
        t.links.new(s.outputs[1], b.inputs["Roughness"])
        t.links.new(s.outputs[2], b.inputs["Metallic"])
        o.data.materials.append(m)
    glb = os.path.join(out, file + ".glb")
    bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", export_yup=True, export_image_format="JPEG", export_image_quality=88)
    for n in names:
        os.remove(os.path.join(out, "mr_%s.png" % n))
    print("GLB", file, round(os.path.getsize(glb) / 1e6, 2), "MB")
