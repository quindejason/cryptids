"""The flashlight in every survivor's hand: a two-cell lamp of the fifties, no real make. It is on screen for the whole round, so it is a
model of its own with a skin of its own, not cylinders from code (Brady, 27 Dec 2026: "fix things that aren't AAA studio worthy").
  blender -b --factory-startup -P timber/handlamp.py -- OUT look     OUT/HandLamp_look_Plain.png: as you hold it (look Ranger, look Signal, look Brass for the other colours), from the side, from the front, from behind
  blender -b --factory-startup -P timber/handlamp.py -- OUT          OUT/HandLamp.glb, OUT/HandLampPieces.luau, and the three pictures of its skin
Four meshes with one skin: Body (the tube), Trim (collar, cap, switch, ring), Head (bell and bezel), Mirror (reflector and bulb). And Lens, the glass, plain.
The skin is laid over the colour of each part, which is the colour of the player's look (Shared/Looks: body, dark, head), see paint().
The glass sits at y = 0 and looks along -y, the tube runs back to y = 1.6, the switch is on top (+z). In Roblox that is -Z, +Z and +Y."""
import os, sys, math
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
import numpy as np
import bpy
from mathutils import Vector
import kit
from pictures import grain, step, normal_of

ARGS = sys.argv[sys.argv.index("--") + 1:]
OUT, ARGS = ARGS[0], ARGS[1:]
N = 28                                       # sides of everything turned round the long axis
T = 1024                                     # the pictures
V0, V1 = 0.10, 1.0                           # the turned surfaces unroll into this band, front at the top. Below it: three plain patches
PATCH = {"nickel": (0.02, 0.30), "ridged": (0.36, 0.64), "mirror": (0.70, 0.98)}
ZONES = {z: dict(co=[], nrm=[], uv=[], faces=[]) for z in ("Body", "Trim", "Head", "Mirror", "Lens")}
TURNED = []                                  # what unrolls into the band, in order: (zone, points, kind)
BANDS = []                                   # (s0, s1, kind, s of each point, r of each point): for the painter
unit = lambda a: np.asarray(a, float) / np.linalg.norm(a)


def frame(axis):
    axis = unit(axis)
    e1 = np.array([0.0, 0, -1]) if abs(axis[2]) < 0.9 else np.array([0.0, -1, 0])     # u = 0 is underneath, where nobody looks
    e1 = unit(e1 - axis * e1.dot(axis))
    return axis, e1, np.cross(e1, axis)


def turn(zone, pts, at=(0, 0, 0), axis=(0, 1, 0), n=N, flip=False, uv=None, patch=None):
    """Points (along the axis, away from it) turned round an axis. uv: v of each point in the band. patch: one of PATCH instead."""
    z = ZONES[zone]
    pts = np.asarray(pts, float)
    closed = np.allclose(pts[0], pts[-1])
    axis, e1, e2 = frame(axis)
    k, base = len(pts), len(z["co"])
    s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1))])
    for i in range(k):
        a, b = pts[(i - 1) % (k - 1)] if closed else pts[max(i - 1, 0)], pts[(i + 1) % (k - 1)] if closed else pts[min(i + 1, k - 1)]
        d = unit(b - a)
        nh, nr = (-d[1], d[0]) if not flip else (d[1], -d[0])
        for j in range(n + 1):
            ang = 2 * math.pi * j / n
            out = e1 * math.cos(ang) + e2 * math.sin(ang)
            z["co"].append(np.asarray(at, float) + axis * pts[i][0] + out * pts[i][1])
            z["nrm"].append(axis * nh + out * nr)
            if patch:
                u0, u1 = PATCH[patch]
                z["uv"].append((u0 + (u1 - u0) * (0.08 + 0.84 * j / n), 0.012 + 0.056 * (s[i] / max(s[-1], 1e-6))))
            else:
                z["uv"].append((j / n, uv[i]))
    quads = [(base + i * (n + 1) + j, base + (i + 1) * (n + 1) + j, base + (i + 1) * (n + 1) + j + 1, base + i * (n + 1) + j + 1) for i in range(k - 1) for j in range(n)]
    co, nrm = z["co"], z["nrm"]
    for q in quads:                          # which way round? Ask the first face that has any size
        g = np.cross(co[q[1]] - co[q[0]], co[q[2]] - co[q[0]])
        if np.linalg.norm(g) > 1e-9:
            if g.dot(nrm[q[0]] + nrm[q[2]]) < 0:
                quads = [q[::-1] for q in quads]
            break
    z["faces"] += quads


def lathe(zone, pts, kind):
    TURNED.append((zone, [tuple(p) for p in pts], kind))


def slab(zone, cy, half, wide, z0, z1, bevel, patch, n=7):
    """A plate with round ends, lying along y on top of the tube: side wall, a bevel, a flat top."""
    z = ZONES[zone]
    ring = []
    for e in (1, -1):                        # the back end, then the front end, counter-clockwise from above
        for i in range(n + 1):
            a = -math.pi / 2 + math.pi * i / n
            ring.append((e * wide * math.cos(a), cy + e * (half - wide) + e * wide * math.sin(a) * 1.0))
    ring = np.array(ring)
    m = len(ring)
    out = np.array([unit(np.array([ring[(i + 1) % m][1] - ring[i - 1][1], -(ring[(i + 1) % m][0] - ring[i - 1][0])])) for i in range(m)])
    u0, u1 = PATCH[patch]
    uv = lambda x, y: (u0 + (u1 - u0) * (0.5 + (y - cy) / (2.3 * half)), 0.012 + 0.056 * (0.5 + x / (2.4 * wide)))
    rows = [(z0, 0.0, (1, 0)), (z1 - bevel, 0.0, (1, 0)), (z1 - bevel, 0.0, (0.7, 0.7)), (z1, bevel, (0.7, 0.7)), (z1, bevel, (0, 1))]      # height, inset, normal (out, up)
    base = len(z["co"])
    for h, inset, (no, nu) in rows:
        for i in range(m):
            x, y = ring[i] - out[i] * inset
            z["co"].append(np.array([x, y, h]))
            z["nrm"].append(np.array([out[i][0] * no, out[i][1] * no, nu]))
            z["uv"].append(uv(x, y))
    for r in (0, 2):
        for i in range(m):
            a, b = base + r * m + i, base + r * m + (i + 1) % m
            z["faces"].append((a, b, b + m, a + m))
    c = len(z["co"])
    z["co"].append(np.array([0, cy, z1])); z["nrm"].append(np.array([0.0, 0, 1])); z["uv"].append(uv(0, cy))
    for i in range(m):
        z["faces"].append((c, base + 4 * m + i, base + 4 * m + (i + 1) % m))


# ------------------------------------------------------------------ the shape
R, RIB = 0.126, 0.011                        # the tube, and how far its ribs stand out
lathe("Head", [(0.024, 0.212), (0.006, 0.220), (0.0, 0.232), (0.0, 0.256), (0.004, 0.265), (0.012, 0.269)], "plate")      # the front of the bezel
lathe("Head", [(0.012, 0.269), (0.094, 0.269)], "knurl")
lathe("Head", [(0.094, 0.269), (0.101, 0.264), (0.108, 0.252)], "plate")
lathe("Head", [(0.108 + 0.332 * t, 0.142 + 0.110 * (1 - t) ** 1.75) for t in np.linspace(0, 1, 12)], "plate")           # the bell
lathe("Trim", [(0.440, 0.142), (0.445, 0.154)], "plate")                                                                 # a collar where head and tube screw together
lathe("Trim", [(0.445, 0.154), (0.487, 0.154)], "knurl")
lathe("Trim", [(0.487, 0.154), (0.492, R)], "plate")
lathe("Body", [(0.492, R), (0.80, R)], "paint")                                                                           # smooth, under the switch
ribs = [(0.80, R)]
for i in range(8):                                                                                                        # rolled ribs to hold it by
    y = 0.815 + i * 0.060
    ribs += [(y + 0.044 * t, R + RIB * math.sin(math.pi * t) ** 2) for t in (0.0, 0.2, 0.36, 0.5, 0.64, 0.8, 1.0)]
lathe("Body", ribs + [(1.30, R)], "ribs")
lathe("Body", [(1.30, R), (1.372, R)], "paint")
lathe("Trim", [(1.372, R), (1.379, 0.140)], "plate")                                                                      # the cap
lathe("Trim", [(1.379, 0.140), (1.468, 0.140)], "knurl")
lathe("Trim", [(1.468, 0.140), (1.498, 0.135), (1.528, 0.119), (1.548, 0.092), (1.558, 0.055), (1.560, 0.030)], "plate")

total = sum(np.linalg.norm(np.diff(np.array(p), axis=0), axis=1).sum() for _, p, _ in TURNED)
run = 0.0
for zone, pts, kind in TURNED:
    p = np.array(pts)
    s = run + np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))])
    turn(zone, pts, uv=[V1 - (V1 - V0) * x / total for x in s])
    BANDS.append((s[0], s[-1], kind, s, p[:, 1]))
    run = s[-1]

turn("Mirror", [(0.20 - 3.9 * r * r, r) for r in np.linspace(0.212, 0.04, 9)] + [(0.196, 0.002)], flip=True, patch="mirror")   # the reflector, a parabola
turn("Mirror", [(0.150 - 0.028 * math.cos(a), 0.002 + 0.028 * math.sin(a)) for a in np.linspace(0, math.pi, 7)], n=12, patch="mirror")    # the bulb
turn("Lens", [(0.030 - 0.9 * r * r, r) for r in np.linspace(0.0015, 0.214, 7)], n=24, patch="mirror")                                    # the glass, a little domed
slab("Trim", 0.650, 0.128, 0.042, 0.10, 0.141, 0.007, "nickel")                                                           # the switch: a plate,
slab("Trim", 0.612, 0.042, 0.027, 0.138, 0.166, 0.006, "ridged")                                                          # its slide, pushed forward,
turn("Trim", [(0, 0.017), (0.009, 0.017), (0.013, 0.012), (0.013, 0.002)], at=(0, 0.742, 0.139), axis=(0, 0, 1), n=12, patch="ridged")    # and the button to signal with
turn("Trim", [(1.560, 0.030), (1.584, 0.030), (1.590, 0.023), (1.590, 0.002)], n=14, patch="nickel")                      # where the ring hangs
turn("Trim", [(0.008 * math.sin(a), 0.05 + 0.008 * math.cos(a)) for a in np.linspace(0, 2 * math.pi, 9)], at=(0, 1.588, -0.049), axis=(1, 0.25, 0), n=20, patch="nickel")


# ------------------------------------------------------------------ the skin
def paint():
    """The colour picture is laid OVER the colour of the part (SurfaceAppearance, AlphaMode Overlay): clear where the enamel is whole, so that
    the colour of the player's look shows as it is; bright where the enamel is gone; dark where dirt sits."""
    rng = np.random.default_rng(58)
    v = 1 - (np.arange(T)[:, None] + 0.5) / T
    u = (np.arange(T)[None, :] + 0.5) / T
    s = (V1 - v) / (V1 - V0) * total                                    # studs from the front, down the picture
    g = lambda fx, fy, p=1.4: grain(T, fx, fy * 2, p, w=T)
    Ro, M, Hh = np.full((T, T), 0.4, np.float32), np.full((T, T), 0.9, np.float32), np.zeros((T, T), np.float32)
    bare, dirt, lift = np.zeros((T, T), np.float32), np.zeros((T, T), np.float32), np.zeros((T, T), np.float32)
    streak = g(2.5, 420, 1.0)                                           # the marks of the lathe run round it
    grime = g(5, 5)
    for s0, s1, kind, ss, rr in BANDS:
        rows = ((s >= s0) & (s < s1))[:, 0]
        if not rows.any():
            continue
        if kind == "plate":                                             # spun and plated: a little brighter along the marks of the tool
            Ro[rows], M[rows] = 0.30, 0.95
            Hh[rows] += 0.05 * streak[rows]
            Ro[rows] += 0.05 * streak[rows]
            lift[rows] += (0.10 + 0.10 * step(-1, 1.5, streak))[rows]
            dirt[rows] += (0.16 * step(0.2, 1.8, -streak))[rows]
        elif kind == "knurl":
            r0 = rr[0]
            teeth = max(24, round(2 * math.pi * r0 / 0.024))
            pitch = 2 * math.pi * r0 / teeth
            a, b = np.abs(np.sin(math.pi * (teeth * u + s / pitch))), np.abs(np.sin(math.pi * (teeth * u - s / pitch)))
            h = np.minimum(a, b) ** 0.6
            Ro[rows], M[rows] = (0.55 - 0.2 * h)[rows], 0.95
            Hh[rows] += 0.9 * h[rows]
            dirt[rows] += (0.75 * step(0.55, 0.05, h))[rows]
            bare[rows] += (step(0.7, 1.0, h) * 0.4)[rows]
        else:                                                           # enamel on the tube
            Ro[rows], M[rows] = 0.46, 0.5
            Ro[rows] += 0.03 * streak[rows]
            if kind == "ribs":
                up = np.interp(s[:, 0], ss, rr)[:, None] - R            # how far out this row stands
                crest = step(0.6 * RIB, RIB, up) * step(0.1, 1.5, g(14, 40) + 0.2)
                low = step(0.35 * RIB, 0.0, up)
                bare[rows] += (crest * 0.6)[rows]
                dirt[rows] += (low * (0.38 + 0.22 * step(-1, 1, g(9, 30))))[rows]
                Ro[rows] += (0.2 * low)[rows]
            chips = step(2.25, 2.6, g(70, 70) + 0.7 * g(9, 9))
            bare[rows] += chips[rows]
            Hh[rows] -= 0.35 * chips[rows]
    for s0, s1, kind, ss, rr in BANDS:                                  # every hard edge is rubbed bright, more in some places than in others
        for e in (s0, s1):
            near = np.exp(-((s - e) / 0.006) ** 2)
            bare += near * step(-0.3, 1.2, g(26, 3) + 0.2) * 0.6
    # scratches: most run the long way, from pockets and tool boxes
    scr = np.zeros((T, T), np.float32)
    for i in range(90):
        x0, y0 = rng.uniform(0, T), rng.uniform(0, T * (1 - 0.1))
        long = rng.uniform(0, 1) < 0.72
        ln = rng.uniform(18, 150 if long else 60)
        ang = rng.normal(math.pi / 2 if long else 0, 0.22)
        t = np.arange(0, ln, 0.5)
        xs, ys = (x0 + t * math.cos(ang) + rng.normal(0, 0.15, len(t)).cumsum() * 0.3).astype(int) % T, (y0 + t * math.sin(ang)).astype(int)
        ok = ys < int(T * (1 - 0.095))
        np.maximum.at(scr, (ys[ok], xs[ok]), rng.uniform(0.35, 1.0) * np.sin(math.pi * t[ok] / ln) ** 0.5)
    bare = np.clip(bare + 0.55 * scr, 0, 1)
    Hh -= 0.3 * scr
    for i in range(6):                                                  # a few knocks
        cx, cy, w = rng.uniform(0, T), rng.uniform(T * 0.05, T * 0.85), rng.uniform(7, 16)
        dx = np.minimum(np.abs(np.arange(T)[None, :] - cx), T - np.abs(np.arange(T)[None, :] - cx))
        Hh -= 1.6 * np.exp(-(dx ** 2 + (np.arange(T)[:, None] - cy) ** 2) / (2 * w * w))
    dirt = np.clip(dirt + 0.16 * step(-0.3, 1.6, grime) + 0.05 * step(0, 2, g(120, 120)), 0, 0.85)       # and where a thumb has been
    Ro += 0.08 * step(-0.5, 1.5, grime) + 0.03 * g(180, 180)
    Ro = Ro + (0.26 - Ro) * bare
    M = M + (1.0 - M) * bare
    lift = lift * (1 - bare)
    BRIGHT, DARK, PALE = np.array([0.93, 0.90, 0.83]), np.array([0.035, 0.03, 0.028]), np.array([0.78, 0.78, 0.76])
    wd, wl = (1 - bare) * dirt * (1 - lift), (1 - bare) * lift
    alpha = bare + wd + wl
    color = (bare[..., None] * BRIGHT + wd[..., None] * DARK + wl[..., None] * PALE) / np.maximum(alpha, 1e-4)[..., None]
    color = np.where(alpha[..., None] < 0.004, 0.5, color)
    # the three plain patches under the band
    low = (v < 0.085)[:, 0]
    alpha[low], color[low] = 1.0, (0.80, 0.79, 0.76)
    Ro[low], M[low], Hh[low] = 0.36, 0.95, 0.0
    for name, (u0, u1) in PATCH.items():
        cols = ((u >= u0 - 0.02) & (u < u1 + 0.02))[0]
        box = np.ix_(low, cols)
        if name == "nickel":
            brushed = g(300, 4)
            color[box] = (0.80 + 0.05 * brushed[box])[..., None] * np.array([1.0, 0.99, 0.96])
            Ro[box], Hh[box] = 0.33 + 0.05 * brushed[box], 0.04 * brushed[box]
        elif name == "ridged":                                          # the slide: red bakelite, ribbed across so that a thumb holds
            rid = np.broadcast_to(0.5 + 0.5 * np.sin(2 * math.pi * (u - u0) / (u1 - u0) * 9), (T, T))
            color[box] = (0.55 + 0.45 * rid[box])[..., None] * np.array([0.40, 0.065, 0.05])
            Ro[box], M[box], Hh[box] = 0.5, 0.0, 1.3 * rid[box]
        else:
            color[box], Ro[box], M[box] = (0.95, 0.95, 0.93), 0.08, 1.0
    kit.save(os.path.join(OUT, "HandLamp_color.png"), np.concatenate([np.clip(color, 0, 1), np.clip(alpha, 0, 1)[..., None]], -1))
    kit.save(os.path.join(OUT, "HandLamp_normal.png"), normal_of(Hh, 2.2))
    kit.save(os.path.join(OUT, "HandLamp_mr.png"), np.stack([np.ones_like(Ro), np.clip(Ro, 0.04, 1), np.clip(M, 0, 1)], -1))


TINTS = dict(Plain=dict(Body=(74, 76, 78), Trim=(38, 38, 40), Head=(84, 86, 88)), Ranger=dict(Body=(62, 78, 52), Trim=(28, 32, 24), Head=(80, 96, 66)),
    Signal=dict(Body=(140, 32, 26), Trim=(30, 28, 28), Head=(160, 44, 34)), Brass=dict(Body=(172, 130, 62), Trim=(88, 62, 30), Head=(196, 152, 78)))


def material(name="HandLamp", tint=None):
    """tint = None: as it is uploaded, colour and its alpha. With a tint: as the game shows it, the picture laid over the colour of the part."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    t = m.node_tree
    b = next(x for x in t.nodes if x.type == "BSDF_PRINCIPLED")

    def pic(file, data):
        x = t.nodes.new("ShaderNodeTexImage")
        x.image = bpy.data.images.load(os.path.join(OUT, file), check_existing=True)
        if data:
            x.image.colorspace_settings.name = "Non-Color"
        return x
    c = pic("HandLamp_color.png", False)
    if tint:
        mixer = t.nodes.new("ShaderNodeMix")
        mixer.data_type = "RGBA"
        mixer.inputs["A"].default_value = tuple((x / 255) ** 2.2 for x in tint) + (1,)
        t.links.new(c.outputs["Alpha"], mixer.inputs["Factor"])
        t.links.new(c.outputs["Color"], mixer.inputs["B"])
        t.links.new(mixer.outputs["Result"], b.inputs["Base Color"])
    else:
        t.links.new(c.outputs["Color"], b.inputs["Base Color"])
        t.links.new(c.outputs["Alpha"], b.inputs["Alpha"])
    nm = t.nodes.new("ShaderNodeNormalMap")
    t.links.new(pic("HandLamp_normal.png", True).outputs[0], nm.inputs["Color"])
    t.links.new(nm.outputs[0], b.inputs["Normal"])
    sep = t.nodes.new("ShaderNodeSeparateColor")
    t.links.new(pic("HandLamp_mr.png", True).outputs[0], sep.inputs[0])
    t.links.new(sep.outputs[1], b.inputs["Roughness"])
    t.links.new(sep.outputs[2], b.inputs["Metallic"])
    return m


def glass(lit):
    m = bpy.data.materials.new("Glass")
    m.use_nodes = True
    b = next(x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (1.0, 0.93, 0.80, 1)
    b.inputs["Roughness"].default_value = 0.08
    if lit:
        b.inputs["Emission Color"].default_value, b.inputs["Emission Strength"].default_value = (1.0, 0.86, 0.62, 1), 9.0
    return m


def build(look=None):
    kit.fresh()
    paint()
    skin, made = None if look else material(), {}
    for zone, z in ZONES.items():
        me = bpy.data.meshes.new("HandLamp_" + zone)
        me.from_pydata([tuple(c) for c in z["co"]], [], [tuple(int(i) for i in f) for f in z["faces"]])
        me.update()
        lay = me.uv_layers.new(name="UVMap")
        for loop in me.loops:
            lay.data[loop.index].uv = z["uv"][loop.vertex_index]
        for p in me.polygons:
            p.use_smooth = True
        me.normals_split_custom_set_from_vertices([tuple(unit(n)) for n in z["nrm"]])
        if zone == "Lens":
            me.materials.append(glass(bool(look)))
        else:
            me.materials.append(material("HandLamp_" + zone, TINTS[look].get(zone)) if look else skin)
        ob = bpy.data.objects.new("HandLamp_" + zone, me)
        bpy.context.scene.collection.objects.link(ob)
        made[zone] = ob
    return made


def look(made):
    """As the game shows it: by night, a little light from above and behind. Then three plain views."""
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    w = sc.world = bpy.data.worlds.new("W")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.data.clip_start = 0.05
    sc.render.resolution_x, sc.render.resolution_y = 960, 540
    sc.render.image_settings.file_format = "PNG"
    sc.view_settings.view_transform = "Standard"

    def lamp(kind, at, to, power, color, size=1.0):
        l = bpy.data.objects.new("L", bpy.data.lights.new("L", kind))
        sc.collection.objects.link(l)
        l.location = at
        l.rotation_euler = (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
        l.data.energy, l.data.color = power, color
        if kind == "AREA":
            l.data.size = size
        return l
    floor = bpy.data.meshes.new("Floor")
    floor.from_pydata([(-30, -60, -5), (30, -60, -5), (30, 6, -5), (-30, 6, -5)], [], [(0, 1, 2, 3)])
    fo = bpy.data.objects.new("Floor", floor)
    sc.collection.objects.link(fo)
    fm = bpy.data.materials.new("Floor")
    fm.use_nodes = True
    fb = next(x for x in fm.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
    fb.inputs["Base Color"].default_value, fb.inputs["Roughness"].default_value = (0.12, 0.10, 0.08, 1), 0.9
    floor.materials.append(fm)
    shots = []
    views = [("held", (0.82, 1.75, 0.66), (0.82, -4, 0.66), 70, 0.06, True), ("side", (-2.1, 0.8, 0.5), (0, 0.8, 0), 34, 0.55, False),
        ("front", (-1.0, -1.5, 0.55), (0, 0.4, 0), 34, 0.55, False), ("behind", (0.9, 2.9, 0.75), (0, 0.9, 0), 34, 0.55, False)]
    lights = None
    for name, at, to, fov, sky, night in views:
        if lights:
            for l in lights:
                bpy.data.objects.remove(l)
        bg.inputs[0].default_value, bg.inputs[1].default_value = ((0.10, 0.13, 0.22, 1), sky * 6) if night else ((0.5, 0.5, 0.52, 1), sky)
        if night:                                # the moon from behind the left shoulder, and the lit ground ahead that throws a little back
            lights = [lamp("SUN", (-3, 5, 8), (0, 0, 0), 2.2, (0.62, 0.72, 1.0)), lamp("SPOT", (0, -0.2, 0), (0, -9, -1.2), 2600, (1.0, 0.9, 0.74))]
            lights[1].data.spot_size, lights[1].data.spot_blend = math.radians(50), 0.6
        else:
            lights = [lamp("AREA", (-2.5, -1.5, 3.2), (0, 0.7, 0), 240, (1.0, 0.96, 0.9), 2.5), lamp("AREA", (2.5, 2.5, 1.2), (0, 0.8, 0), 60, (0.7, 0.8, 1.0), 2.0)]
        fo.hide_render = not night
        cam.location = at
        cam.rotation_euler = (Vector(to) - Vector(at)).to_track_quat("-Z", "Y").to_euler()
        cam.data.sensor_fit, cam.data.angle = "VERTICAL", math.radians(fov)
        sc.render.filepath = os.path.join(OUT, "HandLamp_%s.png" % name)
        bpy.ops.render.render(write_still=True)
        shots.append(kit.load(sc.render.filepath)[:, :, :3])
    kit.save(os.path.join(OUT, "HandLamp_look_%s.png" % LOOK), np.concatenate([np.concatenate(shots[:2], 1), np.concatenate(shots[2:], 1)], 0))
    for name, *_ in views:
        os.remove(os.path.join(OUT, "HandLamp_%s.png" % name))


if __name__ == "__main__":
    LOOK = ARGS[1] if len(ARGS) > 1 else "Plain"
    made = build(LOOK if ARGS and ARGS[0] == "look" else None)
    tris = sum(len(f) - 2 for z in ZONES.values() for f in z["faces"])
    print("HandLamp:", tris, "triangles,", round(total, 3), "studs unrolled")
    if ARGS and ARGS[0] == "look":
        look(made)
    else:
        lines = []
        for zone, ob in made.items():
            c = np.array([v.co for v in ob.data.vertices])
            lo, hi = c.min(0), c.max(0)
            m, size = (lo + hi) / 2, hi - lo                    # Roblox: x = -x, y = z, z = y
            lines.append("\t%s = { %.4f, %.4f, %.4f, %.4f, %.4f, %.4f }," % (zone, -m[0], m[2], m[1], size[0], size[2], size[1]))
        with open(os.path.join(OUT, "HandLampPieces.luau"), "w") as f:
            f.write("-- middle x y z, size x y z, in studs: written by art/source/timber/handlamp.py\nreturn {\n" + "\n".join(lines) + "\n}\n")
        glb = os.path.join(OUT, "HandLamp.glb")
        bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", export_yup=True)
        print("GLB", round(os.path.getsize(glb) / 1e6, 2), "MB")
        print("\n".join(lines))
