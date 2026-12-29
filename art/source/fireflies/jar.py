# jar.py : the "Jar of fireflies", a light for 149 Robux, for a survivor's hand (28 Dec 2026). Seen from an arm's length all night, so everything in it is real.
#   python jar.py -- <folder>        Jar.glb, jar_color/normal/rough/glow.png, jar.blend
# Pieces: Glass (the game makes it see-through), Lid, Inside (moss, ferns, toadstools, a twig), Bail (its origin is the hinge: it stands up in the hand and the jar
# hangs from it), Tag (origin: where its string is tied), Fly (one beetle with bones; Client/Swarm lets ten of them live in here). It stands on 0, 0, 0; front = -y.
import bpy, math, os, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "crows"))
import crow
from crow import V, unit
TIN, MOSS, LEAF, WOOD, PAPER, BUG, LAMP, WIRE = (0, .5, .5, 1), (.5, .5, 1, 1), (0, 0, .25, .5), (.25, 0, .5, .5), (.5, 0, .75, .5), (.75, 0, 1, .25), (.75, .25, .875, .5), (.875, .25, 1, .5)
R = np.random.default_rng(3)
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)


class Thing(crow.Bird):
    def lathe(s, rows, n, cell, wave=lambda a, i: 1, u=1):
        """rows: (z, r)"""
        last = None
        for i, (z, r) in enumerate(rows):
            row = [s.put((math.cos(a := 2 * math.pi * k / n) * r * wave(a, i), math.sin(a) * r * wave(a, i), z), ((k / n * u) % 1 if k < n else 1, i / (len(rows) - 1)), cell, {}) for k in range(n + 1)]
            if last: s.f += [(last[k], last[k + 1], row[k + 1], row[k]) for k in range(n)]
            last = row

    def tube(s, pts, rs, cell, n=6, w=None):
        pts = [V(*p) for p in pts]; rows = []
        for i, p in enumerate(pts):
            d = unit(pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]); r = unit(np.cross(d, Z if abs(d[2]) < .9 else X)); rows.append((tuple(p), tuple(r), tuple(np.cross(r, d)), rs[i], rs[i]))
        s.loft(rows, n, cell, lambda c: w or {})

    def leaf(s, a, e, wide, up, cell=LEAF, bow=0, w=None):
        a, e = V(*a), V(*e); d = unit(e - a); up = unit(V(*up) - d * np.dot(up, d)); side = np.cross(d, up); m = (a + e) / 2 + up * bow
        p = [s.put(q, uv, cell, w or {}) for q, uv in ((a, (.5, 0)), (m - side * wide, (.05, .5)), (m + up * wide * .25, (.5, .5)), (m + side * wide, (.95, .5)), (e, (.5, 1)))]
        s.f += [(p[0], p[2], p[1]), (p[0], p[3], p[2]), (p[1], p[2], p[4]), (p[2], p[3], p[4])]


def glass():
    s = Thing(); flute = lambda a, i: 1 + (.012 * math.cos(16 * a) if 4 <= i <= 6 else 0)
    s.lathe([(.0, .002), (.004, .19), (.012, .25), (.045, .276), (.10, .278), (.30, .278), (.62, .278), (.80, .272), (.87, .252), (.915, .226), (.95, .224), (.962, .238), (.975, .238), (.985, .224)], 48, PAPER, flute); return s


def lid():
    s = Thing(); s.lathe([(.955, .222), (.958, .250), (.968, .256), (.975, .256)], 40, TIN)
    s.lathe([(.975, .254), (1.06, .254)], 80, TIN, lambda a, i: 1 + .010 * math.copysign(1, math.cos(40 * a)), 4)                                                  # milled, to grip it by
    s.lathe([(1.06, .257), (1.075, .254), (1.085, .240), (1.078, .222), (1.076, .205), (1.080, .12), (1.082, .002)], 40, TIN)
    for i in range(10):                                                                                                                                        # punched with a nail, from inside: the tin stands up in four teeth
        a, d = i * 2.4 + .3, .062 * math.sqrt(i); c = V(math.cos(a) * d, math.sin(a) * d, 1.081)
        s.lathe_at = None
        ids = [s.put(c + V(math.cos(k * math.pi / 4) * .015, math.sin(k * math.pi / 4) * .015, .003), (.5, .5), BUG, {}) for k in range(8)]; m = s.put(c + V(0, 0, .002), (.5, .5), BUG, {}); s.f += [(ids[k], ids[(k + 1) % 8], m) for k in range(8)]
        for k in range(5):
            b = k * 1.257 + i; p, q = V(math.cos(b - .5), math.sin(b - .5), 0) * .021, V(math.cos(b + .5), math.sin(b + .5), 0) * .021; t = V(math.cos(b), math.sin(b), 0) * .019
            s.leaf(c + (p + q) / 2, c + t + V(0, 0, .024), .011, t, TIN)
    s.tube([(math.cos(k / 24 * 6.2832) * .234, math.sin(k / 24 * 6.2832) * .234, .938) for k in range(25)], [.009] * 25, WIRE, 6)                                   # the wire round the neck, twisted at the front
    for x in (-1, 1): s.tube([(x * .234, 0, .938), (x * .262, 0, .945), (x * .280, 0, .965), (x * .268, 0, .985), (x * .252, 0, .968)], [.009] * 5, WIRE, 6)
    for k in range(5): s.tube([(-.012 + .006 * k, -.240, .930 + .004 * k), (-.006 + .006 * k, -.252, .946), (.0 + .006 * k, -.240, .930)], [.006] * 3, WIRE, 5)
    return s


def inside():
    s = Thing()
    H = lambda x, y: .075 + .085 * math.exp(-((x + .06) ** 2 + (y - .05) ** 2) / .022) + .030 * math.exp(-((x - .12) ** 2 + (y + .06) ** 2) / .008) + .008 * math.sin(x * 60) * math.sin(y * 53)
    n, k = 11, 26; ids = []                                                                                                                                      # the moss
    for i in range(n + 1):
        r = .258 * i / n; ids.append([s.put((math.cos(a := 6.2832 * j / k) * r, math.sin(a) * r, H(math.cos(a) * r, math.sin(a) * r) if i < n else .03), (.5 + math.cos(a) * r * 1.9, .5 + math.sin(a) * r * 1.9), MOSS, {}) for j in range(k + 1)])
    for a, b in zip(ids, ids[1:]): s.f += [(a[j], b[j], b[j + 1], a[j + 1]) for j in range(k)]
    for i in range(150):                                                                                                                                         # and what stands up from it
        a, r = R.uniform(0, 6.28), .245 * math.sqrt(R.uniform()); x, y = math.cos(a) * r, math.sin(a) * r; z = H(x, y) - .006; l = R.uniform(.018, .042); s.leaf((x, y, z), (x + R.uniform(-.012, .012), y + R.uniform(-.012, .012), z + l), .0045, (math.cos(a * 3), math.sin(a * 3), .2), MOSS)
    for a, long, lean in ((2.3, .46, .15), (3.6, .38, .17), (.4, .34, .15), (5.1, .27, .16), (1.4, .30, .14)):                                                      # ferns: a stem and leaflets that get smaller
        b = V(math.cos(a) * .07 - .03, math.sin(a) * .07 + .03, .10); w = V(math.cos(a), math.sin(a), 0); side = np.cross(Z, w)
        at = lambda t: b + V(0, 0, 1) * long * (t - .32 * t ** 3) + w * lean * t ** 1.7
        s.tube([at(t) for t in (0, .33, .66, 1)], [.006, .005, .004, .002], LEAF, 5)
        for i in range(13):
            t = .16 + i / 13 * .82; l = .085 * (1 - .82 * ((t - .16) / .84) ** 1.3) * min(1, .5 + i * .2)
            for e in (-1, 1): s.leaf(at(t), at(t) + side * e * l + V(0, 0, l * .30) + w * l * .25, l * .20, Z, LEAF, l * .06)
    s.tube([(.155, .10, .06), (.12, .07, .26), (.06, .05, .45), (.02, .03, .62), (-.05, .0, .78)], [.017, .015, .012, .010, .005], WOOD, 7)                       # the twig, forked,
    s.tube([(.075, .055, .42), (.12, .0, .54), (.165, -.03, .67)], [.010, .008, .004], WOOD, 6); s.tube([(.03, .035, .59), (.06, .09, .69), (.07, .13, .74)], [.008, .006, .003], WOOD, 6)
    for a, e in (((.12, .0, .54), (.17, -.075, .58)), ((-.05, .0, .78), (-.11, -.03, .82)), ((.07, .13, .74), (.03, .17, .80)), ((.165, -.03, .67), (.20, .01, .73))): s.leaf(a, e, .018, Z, LEAF, .006)
    for x, y, h, r in ((-.13, -.10, .115, .046), (-.075, -.145, .070, .032), (-.165, -.045, .060, .027), (.13, -.12, .055, .024)):                                 # toadstools
        z = H(x, y) - .01; tip = (x * .97, y * .97 - .006, z + h); s.tube([(x, y, z), (x + .004, y, z + h * .5), tip], [r * .24, r * .17, r * .15], PAPER, 7)
        s.loft([(tuple(V(*tip) + V(0, 0, q)), X, Y, r * e, r * e) for q, e in ((-r * .12, .30), (-r * .22, 1.0), (r * .04, .97), (r * .30, .78), (r * .50, .42), (r * .56, .06))], 14, WOOD, lambda c: {})
    for x, y, r in ((.06, -.17, .034), (.19, -.05, .028), (.02, -.19, .020)):                                                                                      # pebbles
        s.loft([((x, y, H(x, y) + q * r), X, Y, r * e, r * e * .8) for q, e in ((-.6, .7), (-.1, 1), (.35, .8), (.62, .1))], 9, TIN, lambda c: {})
    return s


def bail():
    s = Thing(); n = 18; s.tube([(math.cos(math.pi * k / n) * .283, 0, math.sin(math.pi * k / n) * .275) for k in range(n + 1)], [.0085] * (n + 1), WIRE, 6)
    for x in (-1, 1): s.tube([(x * .283, 0, .004), (x * .278, 0, -.022), (x * .262, 0, -.024), (x * .258, 0, -.004)], [.0085] * 4, WIRE, 6)
    s.loft([((x, 0, .275 - x * x * 1.6), Y, Z, r, r) for x, r in ((-.105, .012), (-.10, .021), (-.05, .026), (0, .027), (.05, .026), (.10, .021), (.105, .012))], 12, WOOD, lambda c: {}); return s


def tag():
    s = Thing(); s.tube([(0, 0, 0), (.006, -.012, -.06), (.0, -.016, -.115)], [.0035] * 3, PAPER, 4)
    for y, m in ((-.0165, -1), (-.0135, 1)):                                                                                                                       # a luggage tag, its corners cut off. Nothing is written on it
        p = [s.put((x, y + .012 * (z + .115) / .17 * m * 0 - .010 * math.sin((z + .115) * 14), z), (.5 + x * 5, 1 + (z + .10) * 3.4), PAPER, {}) for x, z in ((-.022, -.100), (.022, -.100), (.046, -.124), (.046, -.265), (-.046, -.265), (-.046, -.124))]
        s.f += [tuple(p[k] for k in q) for q in ((0, 1, 2, 5), (5, 2, 3, 4))]
    return s


BONES = {"Body": (None, (0, .3, 0), (0, -.3, 0)), "CaseL": ("Body", (-.07, -.16, .13), (-.09, .40, .13)), "CaseR": ("Body", (.07, -.16, .13), (.09, .40, .13)), "WingL": ("Body", (-.06, -.14, .11), (-.50, .10, .13)), "WingR": ("Body", (.06, -.14, .11), (.50, .10, .13))}


def fly():
    """a firefly, one stud long here (a tenth of that in the jar): a shield over its head, two cases, thin wings under them, and the last three rings of it are the lamp"""
    s = Thing(); B = lambda c: {"Body": 1.}
    s.loft([((0, y, z), X, Z, a, b) for y, z, a, b in ((-.36, .05, .02, .02), (-.33, .055, .13, .05), (-.24, .07, .19, .085), (-.14, .075, .18, .095), (-.06, .07, .16, .10), (.12, .055, .16, .10))], 12, BUG, B)
    s.loft([((0, y, z), X, Z, a, b) for y, z, a, b in ((.10, .055, .158, .10), (.17, .05, .165, .105), (.19, .05, .150, .098), (.27, .045, .155, .10), (.29, .045, .138, .09), (.38, .04, .125, .082), (.45, .035, .075, .055), (.475, .035, .02, .015))], 12, LAMP, B)
    s.loft([((0, y, .035), X, Z, a, a * .8) for y, a in ((-.33, .055), (-.385, .06), (-.42, .035), (-.43, .005))], 8, BUG, B)
    for e, S in ((-1, "L"), (1, "R")):
        s.loft([((e * .050, -.375, .045), Y, Z, .03, .03), ((e * .078, -.378, .048), Y, Z, .022, .022), ((e * .086, -.379, .048), Y, Z, .004, .004)], 7, WIRE, B)
        s.tube([(e * .03, -.41, .06), (e * .09, -.52, .12), (e * .16, -.58, .10), (e * .21, -.57, .06)], [.011, .009, .007, .004], BUG, 4, {"Body": 1.})
        n = 6; last = None                                                                                                                                       # the case: a long shell, domed
        for i in range(n + 1):
            t = i / n; y = -.15 + t * .53; w = .155 * math.sin(math.pi * min(1, .28 + t * .60)) ** .6 * (1 - .25 * t ** 3)
            row = [s.put((e * (.004 + w * u), y, .172 - .10 * u * u - .06 * t * t), (.25 + .5 * u, t), BUG, {"Case" + S: 1.}) for u in (0, .4, .75, 1.)]
            if last: s.f += [(last[k], last[k + 1], row[k + 1], row[k]) for k in range(3)]
            last = row
        w = {"Wing" + S: 1.}; pts = [(0, 0), (.18, -.10), (.40, -.10), (.56, -.02), (.55, .10), (.36, .17), (.14, .13)]
        ids = [s.put((e * (.05 + x), -.13 + y * 1.2, .115), (.4 + .2 * x, .5), PAPER, w) for x, y in pts]; s.f += [(ids[0], ids[k], ids[k + 1]) for k in range(1, 6)]
        for y, r in ((-.20, -.10), (-.08, .02), (.05, .14)): s.tube([(e * .09, y, .0), (e * .20, y + r * .5, .02), (e * .27, y + r, -.055)], [.014, .011, .006], BUG, 4, {"Body": 1.})
    return s


def pictures(out, N=512):
    from PIL import Image
    y, x = np.mgrid[0:N, 0:N]; u, v = (x + .5) / N, 1 - (y + .5) / N; rng = np.random.default_rng(5)
    def noise(f):
        from numpy.fft import fft2, ifft2
        k = np.hypot(np.fft.fftfreq(N)[:, None], np.fft.fftfreq(N)[None]) * N; a = np.real(ifft2(fft2(rng.normal(size=(N, N))) * np.exp(-((k - f) / (f * .45)) ** 2))); return a / a.std()
    big, mid, fine = noise(6), noise(24), noise(90)
    col, rough, hgt, glow = np.zeros((N, N, 3)), np.ones((N, N)) * .5, np.zeros((N, N)), np.zeros((N, N))
    def cell(c): a, b, d, e = c; return (u >= a) & (u < d) & (v >= b) & (v < e), (u - a) / (d - a), (v - b) / (e - b)
    def fill(c, colour, r, h=0): m = cell(c)[0]; col[m] = np.broadcast_to(colour, (N, N, 3))[m]; rough[m] = np.broadcast_to(r, (N, N))[m]; hgt[m] = np.broadcast_to(h, (N, N))[m]
    L = lambda a, b, t: V(*a) + (V(*b) - V(*a)) * np.clip(t, 0, 1)[..., None]
    rust = np.clip(big * .6 + mid * .35 - .55, 0, 1); fill(TIN, L((.36, .36, .34), (.17, .075, .032), rust * 1.3) * (1 + .08 * fine[..., None]), .30 + .5 * rust + .05 * fine, mid * .25 + rust * .8 - np.clip(fine - 1.8, 0, 1))
    fill(MOSS, L((.016, .040, .008), (.090, .150, .028), .45 + .28 * fine + .2 * mid), .95, fine * 1.3 + mid)
    m, a, b = cell(LEAF); vein = np.exp(-((a - .5) / .05) ** 2) + .5 * np.clip(np.sin((b - np.abs(a - .5) * .7) * 60) * 3 - 2, 0, 1); fill(LEAF, L((.030, .085, .014), (.12, .19, .045), .35 * vein + .3 + .12 * mid), .55, vein)
    m, a, b = cell(WOOD); grain = np.sin(a * 70 + 5 * np.sin(b * 6) + mid); fill(WOOD, L((.050, .026, .014), (.20, .105, .055), .45 + .25 * grain + .15 * fine), .7, grain * .7)
    m, a, b = cell(PAPER); fill(PAPER, L((.46, .37, .23), (.27, .18, .09), .18 * big + .15 * fine + .25), .85, fine * .3)
    m, a, b = cell(BUG); edge = np.clip(np.abs(a - .5) * 5 - 1.55, 0, 1); fill(BUG, L((.020, .012, .008), (.34, .16, .05), edge * .9 + .06 * fine), .30, np.sin(a * 60) * .25)
    m, a, b = cell(LAMP); ring = np.abs(np.sin(b * math.pi * 3)) ** .5; fill(LAMP, L((.40, .44, .10), (.80, 1., .30), ring), .4, ring); glow[m] = (.35 + .65 * ring)[m]
    fill(WIRE, L((.13, .13, .13), (.07, .04, .025), .5 + .4 * mid), .35, fine * .2)
    gy, gx = np.gradient(hgt); nx, ny = -gx * .8, gy * .8; l = np.sqrt(nx * nx + ny * ny + 1); srgb = lambda c: np.where(c < .0031308, c * 12.92, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - .055)
    save = lambda a, name: Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).save(os.path.join(out, name))
    save(srgb(col), "jar_color.png"); save(rough, "jar_rough.png"); save(np.dstack([nx / l * .5 + .5, ny / l * .5 + .5, 1 / l * .5 + .5]), "jar_normal.png"); save(np.dstack([glow] * 3), "jar_glow.png")


def material(out):
    m = bpy.data.materials.new("Jar"); m.use_nodes = True; T = m.node_tree; p = next(n for n in T.nodes if n.type == "BSDF_PRINCIPLED")
    def tex(name, raw): t = T.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(os.path.join(out, name)); t.image.colorspace_settings.name = "Non-Color" if raw else "sRGB"; return t.outputs[0]
    c = tex("jar_color.png", False); T.links.new(c, p.inputs["Base Color"]); T.links.new(c, p.inputs["Emission Color"]); T.links.new(tex("jar_rough.png", True), p.inputs["Roughness"])
    n = T.nodes.new("ShaderNodeNormalMap"); T.links.new(tex("jar_normal.png", True), n.inputs["Color"]); T.links.new(n.outputs[0], p.inputs["Normal"])
    k = T.nodes.new("ShaderNodeMath"); k.operation = "MULTIPLY"; k.inputs[1].default_value = 1.6; T.links.new(tex("jar_glow.png", True), k.inputs[0]); T.links.new(k.outputs[0], p.inputs["Emission Strength"]); return m


def make(out):
    pictures(out); mat = material(out); o = {}
    for name, f in (("Glass", glass), ("Lid", lid), ("Inside", inside), ("Bail", bail), ("Tag", tag), ("Fly", fly)):
        s = f(); me = bpy.data.meshes.new(name); me.from_pydata([tuple(map(float, q)) for q in s.v], [], s.f); me.update(); uv = me.uv_layers.new(name="UVMap")
        for l in me.loops: uv.data[l.index].uv = s.t[l.vertex_index]
        for p in me.polygons: p.use_smooth = True
        ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob); me.materials.append(mat); o[name] = ob
        print("TRIS", name, sum(len(p.vertices) - 2 for p in me.polygons))
        if name == "Fly":
            g = {k: ob.vertex_groups.new(name=k) for k in BONES}
            for i, w in enumerate(s.w):
                for k, q in w.items(): g[k].add([i], q, "REPLACE")
            ar = bpy.data.objects.new("FlyRig", bpy.data.armatures.new("FlyRig")); bpy.context.collection.objects.link(ar); bpy.context.view_layer.objects.active = ar; ar.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
            for k, (p, a, c) in BONES.items(): e = ar.data.edit_bones.new(k); e.head, e.tail = a, c; e.parent = ar.data.edit_bones.get(p) if p else None
            bpy.ops.object.mode_set(mode="OBJECT"); ob.parent = ar; ob.modifiers.new("Rig", "ARMATURE").object = ar; o["Rig"] = ar
    return o


if __name__ == "__main__":
    out = sys.argv[sys.argv.index("--") + 1]; os.makedirs(out, exist_ok=True); bpy.ops.wm.read_factory_settings(use_empty=True); make(out)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, "jar.blend")); bpy.ops.export_scene.gltf(filepath=os.path.join(out, "Jar.glb"), export_format="GLB", export_yup=True, export_animations=False)
