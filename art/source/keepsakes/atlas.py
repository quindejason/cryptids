# atlas.py : what the lights for Robux share (grave.py, specimen.py; the jar in ../fireflies came first and lends its shapes): bars with an edge to them, beads, one picture
# for everything in a lamp, bones, and the file for the game. z is up, the front looks along -y, studs.
import bpy, math, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.join(HERE, "..", "fireflies"), os.path.join(HERE, "..", "crows")]
import jar
from crow import V, unit
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
L = lambda a, b, t: V(*a) + (V(*b) - V(*a)) * np.clip(t, 0, 1)[..., None]


class Thing(jar.Thing):
    def bar(s, pts, wide, deep, side, cell, cut=.3, twist=0, long=2.2, w=None):
        """a forged bar with its edges broken, through pts. side: the way its width goes. twist: turns over its whole length"""
        pts = [V(*p) for p in pts]; n = len(pts); far = 0; last = None; c = min(wide, deep) * cut
        prof = [(wide - c, -deep), (wide, -deep + c), (wide, deep - c), (wide - c, deep), (-wide + c, deep), (-wide, deep - c), (-wide, -deep + c), (-wide + c, -deep)]
        for i, p in enumerate(pts):
            d = unit(pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]); r = unit(V(*side) - d * np.dot(side, d)); u = np.cross(r, d); far += np.linalg.norm(p - pts[i - 1]) if i else 0
            a = twist * 2 * math.pi * i / max(1, n - 1); r, u = r * math.cos(a) + u * math.sin(a), u * math.cos(a) - r * math.sin(a)
            row = [s.put(p + r * x + u * y, ((far * long) % 1 if far * long < 1 else 1 - abs((far * long) % 2 - 1), k / 8), cell, w or {}) for k, (x, y) in enumerate(prof + prof[:1])]
            if last: s.f += [(last[k], last[k + 1], row[k + 1], row[k]) for k in range(8)]
            else: s.f.append(tuple(row[:8]))
            last = row
        s.f.append(tuple(last[7::-1]))

    def bead(s, c, r, cell, way=Z, flat=.7, n=7):
        way = unit(V(*way)); a = unit(np.cross(way, X if abs(way[0]) < .8 else Y)); b = np.cross(way, a); c = V(*c)
        s.loft([(tuple(c + way * r * flat * q), tuple(a), tuple(b), r * e, r * e) for q, e in ((-.3, .96), (.1, 1), (.55, .82), (.9, .42), (1, .05))], n, cell, lambda c: {}, cap=False)


def smoothnoise(N, seed):
    rng = np.random.default_rng(seed); k = np.hypot(np.fft.fftfreq(N)[:, None], np.fft.fftfreq(N)[None]) * N
    def noise(f): a = np.real(np.fft.ifft2(np.fft.fft2(rng.normal(size=(N, N))) * np.exp(-((k - f) / (f * .45)) ** 2))); return a / a.std()
    return noise


class Sheet:
    def __init__(s, N=1024, seed=5):
        s.N = N; y, x = np.mgrid[0:N, 0:N]; s.u, s.v = (x + .5) / N, 1 - (y + .5) / N
        s.col, s.rough, s.hgt, s.glow = np.zeros((N, N, 3)), np.ones((N, N)) * .5, np.zeros((N, N)), np.zeros((N, N)); q = N / 512; n = smoothnoise(N, seed); s.big, s.mid, s.fine = n(6), n(24), n(90 * q)

    def cell(s, c): a, b, d, e = c; return (s.u >= a) & (s.u < d) & (s.v >= b) & (s.v < e), (s.u - a) / (d - a), (s.v - b) / (e - b)

    def fill(s, c, colour, r, h=0, glow=0):
        m = s.cell(c)[0]; f = lambda a: np.broadcast_to(a, (s.N, s.N))[m]; s.col[m] = np.broadcast_to(colour, (s.N, s.N, 3))[m]; s.rough[m], s.hgt[m], s.glow[m] = f(r), f(h), f(glow)

    def save(s, out, name):
        from PIL import Image
        gy, gx = np.gradient(s.hgt); nx, ny = -gx * .8, gy * .8; l = np.sqrt(nx * nx + ny * ny + 1); srgb = lambda c: np.where(c < .0031308, c * 12.92, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - .055)
        for a, k in ((srgb(s.col), "color"), (s.rough, "rough"), (np.dstack([nx / l * .5 + .5, ny / l * .5 + .5, 1 / l * .5 + .5]), "normal"), (np.dstack([s.glow] * 3), "glow")):
            Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).save(os.path.join(out, "%s_%s.png" % (name, k)))


def material(out, name, power=1.6):
    m = bpy.data.materials.new(name); m.use_nodes = True; T = m.node_tree; p = next(n for n in T.nodes if n.type == "BSDF_PRINCIPLED")
    def tex(k, raw=True): t = T.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(os.path.join(out, "%s_%s.png" % (name, k))); t.image.colorspace_settings.name = "Non-Color" if raw else "sRGB"; return t.outputs[0]
    c = tex("color", False); T.links.new(c, p.inputs["Base Color"]); T.links.new(c, p.inputs["Emission Color"]); T.links.new(tex("rough"), p.inputs["Roughness"])
    n = T.nodes.new("ShaderNodeNormalMap"); T.links.new(tex("normal"), n.inputs["Color"]); T.links.new(n.outputs[0], p.inputs["Normal"])
    k = T.nodes.new("ShaderNodeMath"); k.operation = "MULTIPLY"; k.inputs[1].default_value = power; T.links.new(tex("glow"), k.inputs[0]); T.links.new(k.outputs[0], p.inputs["Emission Strength"]); return m


def make(out, name, file, parts, sheet):
    """parts: {name: Thing, or (Thing, bones)}; bones: {name: (parent, from, to)}"""
    os.makedirs(out, exist_ok=True); bpy.ops.wm.read_factory_settings(use_empty=True); sheet.save(out, name); mat = material(out, name)
    for k, s in parts.items():
        s, bones = s if isinstance(s, tuple) else (s, None)
        me = bpy.data.meshes.new(k); me.from_pydata([tuple(map(float, q)) for q in s.v], [], s.f); me.update(); uv = me.uv_layers.new(name="UVMap")
        for l in me.loops: uv.data[l.index].uv = s.t[l.vertex_index]
        for p in me.polygons: p.use_smooth = True
        me.set_sharp_from_angle(angle=math.radians(getattr(s, "sharp", 38))); ob = bpy.data.objects.new(k, me); bpy.context.collection.objects.link(ob); me.materials.append(mat)
        print("TRIS", k, sum(len(p.vertices) - 2 for p in me.polygons))
        if bones:
            g = {b: ob.vertex_groups.new(name=b) for b in bones}
            for i, w in enumerate(s.w):
                for b, q in w.items(): g[b].add([i], q, "REPLACE")
            ar = bpy.data.objects.new(k + "Rig", bpy.data.armatures.new(k + "Rig")); bpy.context.collection.objects.link(ar); bpy.context.view_layer.objects.active = ar; ar.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
            for b, (p, a, c) in bones.items(): e = ar.data.edit_bones.new(b); e.head, e.tail = a, c; e.parent = ar.data.edit_bones.get(p) if p else None
            bpy.ops.object.mode_set(mode="OBJECT"); ob.parent = ar; ob.modifiers.new("Rig", "ARMATURE").object = ar
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, name + ".blend")); bpy.ops.export_scene.gltf(filepath=os.path.join(out, file), export_format="GLB", export_yup=True, export_animations=False)
