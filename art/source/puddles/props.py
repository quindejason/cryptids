# props.py : three puddles for every map where it rains. Flat pieces with a soft, uneven edge: wet ground around, smooth water in the middle.
#   blender -b -P puddles/props.py -- OUT     PuddleKit.glb, 512 x 512 pictures
# Before these a puddle was two or three see-through discs on top of each other. Brady, 26 Dec 2026: "glitch".
import sys, os, math
import numpy as np
import bpy
OUT = sys.argv[sys.argv.index("--") + 1]
S = 512
rng = np.random.default_rng(12)


def noise(fx, power=1.5):
    k = np.hypot(np.fft.rfftfreq(S, 1 / S)[None, :], np.fft.fftfreq(S, 1 / S)[:, None])
    amp = 1 / (1 + (k / fx) ** 2) ** power
    amp[0, 0] = 0
    a = np.fft.irfft2(amp * np.exp(2j * np.pi * rng.random(amp.shape)), (S, S))
    return a / a.std()


step = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))


def image(name, a, color):
    im = bpy.data.images.new(name, S, S, alpha=a.shape[2] == 4, float_buffer=False)
    im.colorspace_settings.name = "sRGB" if color else "Non-Color"
    full = np.ones((S, S, 4), np.float32)
    full[..., :a.shape[2]] = a
    im.pixels.foreach_set(full[::-1].ravel())
    im.filepath_raw, im.file_format = os.path.join(OUT, name + ".png"), "PNG"
    im.save()
    im.pack()
    return im


bpy.ops.wm.read_factory_settings(use_empty=True)
x = (np.arange(S) + .5) / S * 2 - 1
X, Y = np.meshgrid(x, x)
rows = []
for n, (w, d, lobes) in enumerate(((7.0, 5.0, 2), (4.6, 4.2, 3), (8.4, 3.6, 4)), 1):
    # a few pools that ran together, and an edge that follows the ground
    f = np.zeros((S, S))
    for i in range(lobes):
        t = (i + .5) / lobes * 2 - 1
        cx, cy, r = t * .42 + rng.uniform(-.06, .06), rng.uniform(-.16, .16), rng.uniform(.34, .46)
        f = np.maximum(f, 1 - np.hypot((X - cx) * .8, Y - cy) / r * .62)
    f += .075 * noise(5) + .022 * noise(24) - .9 * step(.74, .97, np.maximum(abs(X), abs(Y)))
    water, wet = step(.40, .47, f), step(.14, .40, f)
    k = water[..., None]
    c = (np.array([58, 46, 36]) / 255) * (1 - k) + (np.array([21, 24, 28]) / 255) * k
    c = c * (1 + .05 * noise(60, 1))[..., None]
    color = np.dstack([np.clip(c, 0, 1), .46 * wet * (1 - water) + .80 * water])
    rough = .74 * (1 - water) + .05 * water
    metal = np.dstack([np.ones((S, S)), np.clip(rough, 0, 1), np.zeros((S, S))])
    m = bpy.data.materials.new("Puddle%d" % n)
    m.use_nodes = True
    nt = m.node_tree
    p = next(q for q in nt.nodes if q.type == "BSDF_PRINCIPLED")
    a, b = nt.nodes.new("ShaderNodeTexImage"), nt.nodes.new("ShaderNodeTexImage")
    a.image, b.image = image("puddle%d_color" % n, color, True), image("puddle%d_rough" % n, metal, False)
    sep = nt.nodes.new("ShaderNodeSeparateColor")
    nt.links.new(a.outputs["Color"], p.inputs["Base Color"])
    nt.links.new(a.outputs["Alpha"], p.inputs["Alpha"])
    nt.links.new(b.outputs["Color"], sep.inputs[0])
    nt.links.new(sep.outputs[1], p.inputs["Roughness"])
    nt.links.new(sep.outputs[2], p.inputs["Metallic"])
    me = bpy.data.meshes.new("Puddle%d_Leaf" % n)
    g = 4
    P = [((i / g - .5) * w, (j / g - .5) * d, 0) for j in range(g + 1) for i in range(g + 1)]
    F = [(j * (g + 1) + i, j * (g + 1) + i + 1, (j + 1) * (g + 1) + i + 1, (j + 1) * (g + 1) + i) for j in range(g) for i in range(g)]
    me.from_pydata(P, [], F)
    uv = me.uv_layers.new(name="UVMap")
    for l in me.loops:
        q = P[l.vertex_index]
        uv.data[l.index].uv = (q[0] / w + .5, q[1] / d + .5)
    me.materials.append(m)
    bpy.context.scene.collection.objects.link(bpy.data.objects.new(me.name, me))
    rows.append("\t%s = { 0, 0, 0, %.3f, 0.05, %.3f }," % (me.name, w, d))
open(os.path.join(OUT, "PuddleKitPieces.luau"), "w", newline="\n").write("-- The pieces of PuddleKit.glb: middle x y z, size x y z. Written by art/source/puddles/props.py, sorted by CinemaBuilders/Kit.\nreturn {\n%s\n}\n" % "\n".join(rows))
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "PuddleKit.glb"), export_format="GLB", export_yup=True)
print("GLB", os.path.getsize(os.path.join(OUT, "PuddleKit.glb")) / 1e6)
