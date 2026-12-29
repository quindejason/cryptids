# crow.py : the bird of "A murder of crows", a catch effect for 199 Robux (28 Dec 2026). One skinned mesh a bird, so a flock is cheap to move.
#   python crow.py -- <folder> [look]        Crow.glb, crow_color.png, crow_normal.png, crow_rough.png, crow_glow.png; look: pictures of it
# It looks along -y (that is -Z in Roblox), z is up, sizes in studs, about 2.2 long and 3.9 across the wings. Rest pose: gliding.
# Every feather is a blade of its own with a quill and a slight twist: primaries that stand apart like fingers, secondaries, two rows of coverts, a wedge
# of a tail and hackles at the throat. Bones: see BONES. flight.py moves them, Client/Crows plays what that writes.
import bpy, math, os, sys
import numpy as np
V = lambda *a: np.array(a, float)
unit = lambda a: a / (np.linalg.norm(a) + 1e-9)
R = np.random.default_rng(7)

# bone: (parent, where it starts, where it ends). The right side is the mirror
BONES = {
    "Body": (None, (0, .30, 0), (0, -.20, 0)), "Neck": ("Body", (0, -.36, .05), (0, -.56, .10)), "Head": ("Neck", (0, -.56, .10), (0, -.80, .10)), "Jaw": ("Head", (0, -.66, .05), (0, -.98, .02)),
    "Tail": ("Body", (0, .42, .02), (0, .80, .02)),
    "WingL1": ("Body", (-.12, -.20, .10), (-.56, -.02, .13)), "WingL2": ("WingL1", (-.56, -.02, .13), (-1.06, -.22, .12)), "WingL3": ("WingL2", (-1.06, -.22, .12), (-1.34, -.16, .11)), "WingL4": ("WingL3", (-1.10, -.21, .12), (-1.80, -.18, .10)),
    "LegL": ("Body", (-.10, .16, -.14), (-.10, .24, -.34)), "FootL": ("LegL", (-.10, .24, -.34), (-.10, .20, -.56)),
}
for k in [k for k in BONES if k[-1] == "L" or "L" in k[4:]]:
    p, a, b = BONES[k]
    f = lambda s: s.replace("WingL", "WingR").replace("LegL", "LegR").replace("FootL", "FootR") if s else s
    BONES[f(k)] = (f(p), (-a[0], *a[1:]), (-b[0], *b[1:]))

# the picture: left half one feather (v = quill to tip), right half: plumage, horn, eye, mouth
FEATHER, PLUME, HORN, EYE, MOUTH = (0, 0, .5, 1), (.5, .5, 1, 1), (.5, 0, .75, .25), (.75, 0, 1, .25), (.5, .25, .75, .5)


class Bird:
    def __init__(s): s.v, s.t, s.f, s.w = [], [], [], []

    def put(s, p, uv, cell, w):
        a, b, c, d = cell
        s.v.append(tuple(p)); s.t.append((a + (c - a) * min(.985, max(.015, uv[0])), b + (d - b) * min(.985, max(.015, uv[1])))); s.w.append(w)
        return len(s.v) - 1

    def loft(s, rows, n, cell, w, turns=1, cap=True):
        """rows: (centre, right, up, half width, half height, how flat its underside is). w(centre) -> weights"""
        ids = []
        for i, (c, r, u, a, b, *_) in enumerate(rows):
            row = []
            for k in range(n + 1):
                g = 2 * math.pi * k / n - math.pi / 2
                row.append(s.put(V(*c) + V(*r) * a * math.cos(g) + V(*u) * b * math.sin(g), (abs((k / n * 2 * turns) % 2 - 1) if turns == 1 else (k / n * turns) % 1, i / (len(rows) - 1)), cell, w(c)))
            ids.append(row)
        for a, b in zip(ids, ids[1:]):
            for k in range(n): s.f.append((a[k], a[k + 1], b[k + 1], b[k]))
        if cap:
            for row, flip in ((ids[0], 1), (ids[-1], 0)):
                m = s.put(np.mean([s.v[j] for j in row[:-1]], 0), (.5, 0 if flip else 1), cell, s.w[row[0]])
                for k in range(n): s.f.append((row[k + 1], row[k], m) if flip else (row[k], row[k + 1], m))

    def feather(s, a, e, wide, up, w, bow=.0, twist=.0, rows=4, tip=.72, notch=0.):
        """one blade from quill a to tip e, folded a little along its shaft. notch: it gets suddenly narrower, like the fingers of a raven's hand"""
        a, e = V(*a), V(*e); d = e - a; long = np.linalg.norm(d); d /= long
        up = unit(V(*up) - d * np.dot(up, d)); side = np.cross(d, up)
        last = None
        for i in range(rows + 1):
            t = (1 - (1 - i / rows) ** 1.7) if tip >= .7 or rows > 2 else (0, .62, 1)[i]                              # closer together towards the tip: it is round, not a spike
            r = .34 + .66 * min(1, t / .28) if t < .28 else 1.
            if t > tip: r = math.sqrt(max(0, 1 - ((t - tip) / (1 - tip)) ** 2)) * .62 + .38
            if notch and t > .42: r *= 1 - notch * min(1, (t - .42) / .16)
            c, h = math.cos(twist * t), math.sin(twist * t)
            sd, uu = side * c + up * h, up * c - side * h
            m = a + d * long * t + up * bow * math.sin(math.pi * .5 * t) ** 2
            row = [s.put(m - sd * wide * r * .62 - uu * wide * .16, (.5 - .5 * r * .9, t), FEATHER, w), s.put(m + uu * wide * .10, (.5, t), FEATHER, w), s.put(m + sd * wide * r - uu * wide * .2, (.5 + .5 * r * .9, t), FEATHER, w)]
            if last:
                for k in (0, 1): s.f.append((last[k], last[k + 1], row[k + 1], row[k]))
            last = row


def mix(a, b, t): return {k: v for k, v in ((a, 1 - t), (b, t)) if v > .001} if a != b else {a: 1.}


def build():
    b = Bird(); X, Z = (1, 0, 0), (0, 0, 1)
    def w(c):
        y = c[1]
        return {"Head": 1.} if y < -.60 else mix("Neck", "Head", min(1, max(0, (-.48 - y) / .12))) if y < -.48 else mix("Body", "Neck", min(1, max(0, (-.26 - y) / .20))) if y < -.26 else {"Body": 1.}
    b.loft([((0, .50, .02), X, Z, .05, .035), ((0, .40, .015), X, Z, .12, .09), ((0, .22, -.01), X, Z, .185, .165), ((0, .02, -.03), X, Z, .225, .205), ((0, -.16, -.02), X, Z, .222, .205), ((0, -.31, .02), X, Z, .175, .17),
            ((0, -.43, .06), X, Z, .135, .14), ((0, -.54, .09), X, Z, .13, .135), ((0, -.65, .105), X, Z, .125, .125), ((0, -.74, .10), X, Z, .095, .098), ((0, -.79, .09), X, Z, .06, .068)], 14, PLUME, w, turns=1)
    head = lambda c: {"Head": 1.}
    b.loft([((0, -.755, .10), X, Z, .062, .058), ((0, -.84, .098), X, Z, .050, .055), ((0, -.93, .088), X, Z, .038, .048), ((0, -1.02, .066), X, Z, .026, .036), ((0, -1.085, .032), X, Z, .012, .020), ((0, -1.10, .008), X, Z, .003, .006)], 8, HORN, head)   # the bill, heavy, with a hook
    b.loft([((0, -.76, .052), X, Z, .048, .026), ((0, -.88, .046), X, Z, .036, .024), ((0, -.98, .036), X, Z, .022, .016), ((0, -1.05, .026), X, Z, .006, .006)], 8, HORN, lambda c: {"Jaw": 1.})
    b.loft([((0, -.74, .068), X, Z, .046, .010), ((0, -.96, .056), X, Z, .018, .006)], 6, MOUTH, lambda c: {"Jaw": .5, "Head": .5})
    for e in (-1, 1):
        c, n = V(e * .098, -.705, .135), unit(V(e * 1., -.35, .15)); r = unit(np.cross(n, Z)); u = np.cross(r, n)
        b.loft([(c - n * .012, r, u, .030, .030), (c + n * .008, r, u, .026, .026), (c + n * .018, r, u, .012, .012)], 8, EYE, head)
        b.feather(c + V(0, .09, .035), c + V(e * .012, -.055, .030), .030, (e * .7, 0, 1), {"Head": 1.}, rows=2)                                              # a brow: it scowls
    # hackles at the throat and the nape, the shoulders' cape
    for i in range(11):
        a = (i - 5) * .24
        b.feather((math.sin(a) * .115, -.60 + abs(a) * .05, .09 - math.cos(a) * .115), (math.sin(a) * .20, -.44 + abs(a) * .05, .02 - math.cos(a) * (.30 - .05 * abs(a))), .045, (math.sin(a), 0, -math.cos(a)), {"Neck": .7, "Head": .3}, rows=3, tip=.4)
    for i in range(9):
        a = (i - 4) * .33
        b.feather((math.sin(a) * .12, -.44, .07 + math.cos(a) * .125), (math.sin(a) * .20, -.12, .05 + math.cos(a) * .19), .060, (math.sin(a), 0, math.cos(a)), {"Neck": .5, "Body": .5}, rows=3, tip=.5)
    for i in range(9):
        a = (i - 4) * .36
        b.feather((math.sin(a) * .19, -.10, .0 + math.cos(a) * .185), (math.sin(a) * .15, .36, .02 + math.cos(a) * .13), .075, (math.sin(a), 0, math.cos(a)), {"Body": 1.}, rows=3, tip=.5)
    for i in range(-5, 6):                                                                                                                                   # the tail: a wedge
        a, n = i * .10, .72 - abs(i) * .045
        b.feather((i * .013, .38, .03 - abs(i) * .004), (i * .013 + math.sin(a) * n, .38 + math.cos(a) * n, .025 - abs(i) * .010), .068, (0, 0, 1), {"Tail": 1.}, bow=-.03, twist=i * .03)
    for e, S in ((-1, "L"), (1, "R")):
        P = lambda x, y, z: (e * -x, y, z)                                                                                                                   # written for the left: x < 0
        arm = [V(-.12, -.20, .10), V(-.56, -.02, .13), V(-1.06, -.22, .12), V(-1.34, -.16, .11)]
        B = ["Wing" + S + str(i) for i in (1, 2, 3, 4)]
        def on(q):                                                                                                                                           # 0..3 along the arm
            i = min(2, int(q)); t = q - i
            here = B[i]; last = B[i - 1] if i else "Body"; nxt = B[i + 1] if i < 2 else B[2]
            if t < .25: return mix(last, here, .5 + t * 2)
            if t > .75: return mix(here, nxt, (t - .75) * 2)
            return {here: 1.}
        rows = []
        for k in range(13):
            q = k / 12 * 3; i = min(2, int(q)); t = q - i; c = arm[i] * (1 - t) + arm[i + 1] * t
            rows.append((P(*c), (0, 1, 0), Z, .115 * (1 - q / 3) ** .6 + .030, .040 * (1 - q / 3) ** .7 + .014))
        ids = iter([k / 12 * 3 for k in range(13)])
        ws = {r[0]: on(q) for r, q in zip(rows, ids)}
        b.loft(rows, 8, PLUME, lambda c: ws[c])
        at = lambda q: arm[min(2, int(q))] * (1 - (q - min(2, int(q)))) + arm[min(2, int(q)) + 1] * (q - min(2, int(q)))
        for i in range(12):                                                                                                                                  # secondaries, body to wrist
            q = .25 + i / 11 * 1.75; m = at(q); n = .62 - .05 * (i / 11)
            b.feather(P(*(m + V(0, .03, -.012))), P(*(m + V(-.05 - .06 * i / 11, .03 + n, -.055))), .098, (0, .12, 1), on(q), bow=.035, twist=e * .06)
        for i in range(10):                                                                                                                                  # primaries, out to the tip
            t = i / 9; m = arm[2] * (1 - t) + arm[3] * t; a = math.radians(82 - 88 * t ** .82); n = .68 + .34 * math.sin(math.pi * min(1, t * .85 + .12)); n *= 1 - .20 * max(0, t - .75) / .25
            b.feather(P(*(m + V(0, .02, -.008 + .004 * i))), P(*(m + V(-math.cos(a) * n, math.sin(a) * n + .02, -.03 + .02 * t))), .072 if i < 4 else .066, (0, .05, 1), mix(B[2], B[3], t ** .8), bow=.05 + .06 * t, twist=e * -.10 * t, rows=5, notch=0 if i < 4 else .42)
        for row, (cnt, n, wide, z, back) in enumerate(((12, .38, .088, .016, .02), (13, .24, .078, .034, -.05), (13, .15, .060, .036, -.115))):                                             # two rows of coverts on top
            for i in range(cnt):
                q = .15 + i / (cnt - 1) * 2.75; m = at(q); a = math.radians(88 - 55 * max(0, q - 1.7) / 1.2); k = 1 - .25 * i / cnt
                b.feather(P(*(m + V(0, back, z))), P(*(m + V(-math.cos(a) * n * k - .02, back + math.sin(a) * n * k, z - .03))), wide, (0, .15, 1), on(q), bow=.02, rows=2, tip=.45)
        for i in range(8):                                                                                                                                   # and one underneath
            q = .3 + i / 7 * 2.3; m = at(q)
            b.feather(P(*(m + V(0, .0, -.03))), P(*(m + V(-.04, .30, -.065))), .085, (0, .1, -1), on(q), rows=2, tip=.5)
        for k in range(5):                                                                                                                                   # trousers, shin, toes
            a = k * 1.26
            b.feather((e * .10 + math.sin(a) * .05, .14 + math.cos(a) * .05, -.12), (e * .10 + math.sin(a) * .035, .24, -.36), .050, (math.sin(a), math.cos(a), 0), {"Leg" + S: 1.}, rows=2, tip=.5)
        b.loft([((e * .10, .235, -.33), X, (0, 1, 0), .017, .017), ((e * .10, .20, -.56), X, (0, 1, 0), .013, .013)], 6, HORN, lambda c: {"Foot" + S: 1.})
        for x, y in ((-.075, -.15), (0, -.19), (.075, -.15), (0, .13)):
            b.loft([((e * .10, .20, -.555), X, Z, .015, .015), ((e * .10 + x * .6, .20 + y * .6, -.545), X, Z, .012, .014), ((e * .10 + x, .20 + y, -.575), X, Z, .003, .004)], 5, HORN, lambda c: {"Foot" + S: 1.})
    return b


def pictures(out, n=512):
    """Blue black with a cold sheen: barbs that run away from the shaft, scallops on the body, polished horn. In a round it is night: the sheen is in the roughness."""
    from PIL import Image
    N = n; y, x = np.mgrid[0:N, 0:N]; u, v = (x + .5) / N, 1 - (y + .5) / N
    col, rough, hgt, glow = np.zeros((N, N, 3)), np.ones((N, N)) * .45, np.zeros((N, N)), np.zeros((N, N))
    noise = lambda a, b, seed: np.sin(a * 91.7 + np.sin(b * 37.1 + seed) * 2.3) * np.sin(b * 113.3 + seed * 1.7)
    f = u < .5; fu, fv = u * 2, v; d = np.abs(fu - .5) * 2                                                          # the feather
    barb = np.sin((fv * 1.0 - d * .16) * 2 * math.pi * 46); split = np.clip(np.sin((fv - d * .16) * 2 * math.pi * 7 + 1.3) * 6 - 5.2, 0, 1) * np.clip(d * 1.6 - .5, 0, 1)
    sheen = np.clip(1 - np.abs(d - .45) / .5, 0, 1)
    base = V(.0105, .0115, .017)[None, None] * (1 + .35 * barb[..., None] * .5) + sheen[..., None] * V(.003, .008, .021) + np.clip(fv - .75, 0, 1)[..., None] * V(.05, .045, .06)
    shaft = np.exp(-(d / (.05 * (1.15 - fv))) ** 2)
    base = base * (1 - .7 * split[..., None]) + shaft[..., None] * V(.05, .045, .045)
    col[f] = base[f]; rough[f] = (.44 + .08 * barb + .22 * split - .06 * sheen)[f]; hgt[f] = (barb * .22 + shaft * 1.2 - split * .8 - d * d * .8)[f]
    p = (u >= .5) & (v >= .5); pu, pv = (u - .5) * 2, (v - .5) * 2                                                  # plumage: rows of small round feathers
    best, bh = np.zeros((N, N)) - 9, np.zeros((N, N))
    for row in range(-1, 16):
        for off in (0,):
            s = 11; cu = (np.floor(pu * s + .5 * (row % 2)) + .5 - .5 * (row % 2)) / s; cv = row / 15.; dx, dy = (pu - cu) * s * 1.5, (pv - cv) * 15 / 2.1
            r = dx * dx + dy * dy; h = np.where((r < 1) & (dy > -1), 20 - row + (1 - r) ** .5 * .8, -9); take = h > best
            best = np.where(take, h, best); bh = np.where(take, r, bh)
    edge = np.clip(bh, 0, 1) ** 3
    base = V(.010, .011, .016)[None, None] + edge[..., None] * V(.007, .010, .019) + (.5 + .5 * np.sin(pu * 420 + pv * 60))[..., None] * .005
    col[p] = base[p]; rough[p] = (.50 - .08 * edge)[p]; hgt[p] = ((1 - edge) * 1.2)[p]
    h = (u >= .5) & (u < .75) & (v < .25); hv = v * 4
    col[h] = (V(.030, .030, .034)[None, None] * (1 + .4 * np.sin(hv * 60 + noise(u, v, 1))[..., None] * .5) + hv[..., None] * V(.02, .018, .018))[h]; rough[h] = .24; hgt[h] = (np.sin(hv * 60) * .15)[h]
    e = (u >= .75) & (v < .25); er = v * 4                                                                          # v = from the rim to the middle
    ring = np.clip((er - .25) * 5, 0, 1); pup = np.clip((er - .80) * 9, 0, 1)
    col[e] = (V(.02, .02, .02)[None, None] * (1 - ring[..., None]) + ring[..., None] * V(.62, .16, .04) * (1 - pup[..., None]))[e]; rough[e] = .08; glow[e] = (ring * (1 - pup))[e]
    m = (u >= .5) & (u < .75) & (v >= .25) & (v < .5); col[m] = V(.22, .035, .035); rough[m] = .3
    gy, gx = np.gradient(hgt); k = 1.1; nx, ny = -gx * k, gy * k; L = np.sqrt(nx * nx + ny * ny + 1)
    srgb = lambda c: np.where(c < .0031308, c * 12.92, 1.055 * np.clip(c, 0, None) ** (1 / 2.4) - .055)
    save = lambda a, name: Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).save(os.path.join(out, name))
    save(srgb(col), "crow_color.png"); save(rough, "crow_rough.png"); save(np.dstack([nx / L * .5 + .5, ny / L * .5 + .5, 1 / L * .5 + .5]), "crow_normal.png"); save(np.dstack([glow] * 3), "crow_glow.png")


def material(out, glow=3.):
    m = bpy.data.materials.new("Crow"); m.use_nodes = True; T = m.node_tree; p = next(n for n in T.nodes if n.type == "BSDF_PRINCIPLED")
    def tex(name, raw):
        t = T.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(os.path.join(out, name)); t.image.colorspace_settings.name = "Non-Color" if raw else "sRGB"; return t
    c = tex("crow_color.png", False); T.links.new(c.outputs[0], p.inputs["Base Color"]); T.links.new(c.outputs[0], p.inputs["Emission Color"])
    T.links.new(tex("crow_rough.png", True).outputs[0], p.inputs["Roughness"])
    nm = T.nodes.new("ShaderNodeNormalMap"); T.links.new(tex("crow_normal.png", True).outputs[0], nm.inputs["Color"]); T.links.new(nm.outputs[0], p.inputs["Normal"])
    k = T.nodes.new("ShaderNodeMath"); k.operation = "MULTIPLY"; k.inputs[1].default_value = glow; T.links.new(tex("crow_glow.png", True).outputs[0], k.inputs[0]); T.links.new(k.outputs[0], p.inputs["Emission Strength"])
    return m


def crow(out, name="Crow"):
    """the bird in the scene: (mesh object, armature object)"""
    b = build()
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(map(float, v)) for v in b.v], [], b.f); me.update()
    uv = me.uv_layers.new(name="UVMap")
    for l in me.loops: uv.data[l.index].uv = b.t[l.vertex_index]
    for p in me.polygons: p.use_smooth = True
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o)
    me.materials.append(bpy.data.materials.get("Crow") or material(out))
    groups = {k: o.vertex_groups.new(name=k) for k in BONES}
    for i, w in enumerate(b.w):
        for k, x in w.items(): groups[k].add([i], x, "REPLACE")
    ar = bpy.data.objects.new(name + "Rig", bpy.data.armatures.new(name + "Rig")); bpy.context.collection.objects.link(ar)
    bpy.context.view_layer.objects.active = ar; ar.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
    for k, (p, a, c) in BONES.items():
        e = ar.data.edit_bones.new(k); e.head, e.tail = a, c; e.roll = 0; e.parent = ar.data.edit_bones.get(p) if p else None
    bpy.ops.object.mode_set(mode="OBJECT"); ar.select_set(False)
    o.parent = ar; o.modifiers.new("Rig", "ARMATURE").object = ar
    return o, ar


if __name__ == "__main__":
    out = sys.argv[sys.argv.index("--") + 1]; os.makedirs(out, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    pictures(out)
    o, ar = crow(out)
    print("TRIS", sum(len(p.vertices) - 2 for p in o.data.polygons), "size", [round(x, 2) for x in o.dimensions])
    f = Bird(); f.feather((0, .30, 0), (0, -.30, 0), .075, (0, 0, 1), {}, bow=.05, twist=.25, rows=5)                          # one that is lost, lying flat
    me = bpy.data.meshes.new("Feather"); me.from_pydata([tuple(map(float, v)) for v in f.v], [], f.f); uv = me.uv_layers.new(name="UVMap")
    for l in me.loops: uv.data[l.index].uv = f.t[l.vertex_index]
    q = bpy.data.objects.new("Feather", me); bpy.context.collection.objects.link(q); me.materials.append(bpy.data.materials["Crow"]); q.hide_render = True
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, "crow.blend"))
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, "Crow.glb"), export_format="GLB", export_yup=True, export_animations=False)
