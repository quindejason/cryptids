"""Pictures: python3 look.py OUT sheet|night [samples]"""
import sys, math, numpy as np, bpy, worm
from mathutils import Vector
OUT, what = sys.argv[1], sys.argv[2]; N = int(sys.argv[3]) if len(sys.argv) > 3 else 40
bpy.ops.wm.read_factory_settings(use_empty=True); S = bpy.context.scene; S.render.engine = "CYCLES"; S.cycles.samples = N
S.cycles.use_denoising = True; S.cycles.max_bounces = 4; S.view_settings.view_transform = "AgX"; S.view_settings.look = "AgX - Medium High Contrast"
def mat(name, col=None, rough=.6, tex=None, glow=0, sub=0):
    m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree; b = t.nodes["Principled BSDF"]; b.inputs["Roughness"].default_value = rough
    if col: b.inputs["Base Color"].default_value = (*col, 1)
    if glow: b.inputs["Emission Color"].default_value = (*col, 1); b.inputs["Emission Strength"].default_value = glow
    if tex:
        def im(k, nc):
            n = t.nodes.new("ShaderNodeTexImage"); n.image = bpy.data.images.load(f"{OUT}/{tex}_{k}.png"); n.extension = "EXTEND"
            if nc: n.image.colorspace_settings.name = "Non-Color"
            return n.outputs["Color"]
        t.links.new(im("color", 0), b.inputs["Base Color"]); t.links.new(im("rough", 1), b.inputs["Roughness"])
        n = t.nodes.new("ShaderNodeNormalMap"); t.links.new(im("normal", 1), n.inputs["Color"]); t.links.new(n.outputs["Normal"], b.inputs["Normal"])
        b.inputs["Specular IOR Level"].default_value = .4
    return m
M = dict(Front=mat("Front", tex="Front"), Back=mat("Back", tex="Back"), Horn=mat("Horn", (.17, .115, .07), .42), Hook=mat("Hook", (.05, .022, .018), .25), Man=mat("Man", (.16, .16, .17), .9))
def add(name, P, F, mats, slot=None, uv=None):
    m = bpy.data.meshes.new(name); m.from_pydata([tuple(map(float, p)) for p in P], [], [tuple(map(int, f)) for f in F]); [m.materials.append(k) for k in mats]
    if uv is not None: l = m.uv_layers.new(); l.data.foreach_set("uv", uv.astype(np.float32).ravel())
    m.polygons.foreach_set("use_smooth", [True]*len(F))
    if slot is not None: m.polygons.foreach_set("material_index", slot.astype(np.int32))
    m.update(); o = bpy.data.objects.new(name, m); S.collection.objects.link(o); return o
def put(e, up, line, beat=0.):
    k, h, c = worm.mesh(e, up, line, beat); uv = k["uv"][k["F"].ravel()].copy(); back = np.repeat(k["back"], 4); uv[:, 1] = uv[:, 1]*2-back
    P, F = k["P"], k["F"]; q = P[F[2000]]; mid = P[F[2000][0]//49*49:][:48].mean(0)
    if np.cross(q[1]-q[0], q[3]-q[0])@(q[0]-mid) < 0:
        F = F[:, ::-1]; uv = uv.reshape(-1, 4, 2)[:, ::-1].reshape(-1, 2)
    add("Skin", P, F, [M["Front"], M["Back"]], k["back"], uv); add("Points", h["P"], h["F"], [M["Horn"]]); add("Hooks", c["P"], c["F"], [M["Hook"]])
def man(x, y, z=0, face=0):
    for sx, sz, px, pz in ((2, 2, 0, 3), (.95, 2, -.5, 1), (.95, 2, .5, 1), (.9, 2, -1.5, 3), (.9, 2, 1.5, 3), (1.15, 1.2, 0, 4.7)):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(x+px*math.cos(face), y+px*math.sin(face), z+pz), rotation=(0, 0, face)); o = bpy.context.object; o.scale = (sx, 1, sz)
        b = o.modifiers.new("b", "BEVEL"); b.width = .12; b.segments = 3; o.data.materials.append(M["Man"])
def light(kind, at, to, power, size, col=(1, 1, 1)):
    d = bpy.data.lights.new("L", kind); d.energy = power; d.color = col
    if kind == "AREA": d.size = size
    elif kind == "SPOT": d.spot_size = size; d.spot_blend = .5; d.shadow_soft_size = .3
    else: d.shadow_soft_size = size
    o = bpy.data.objects.new("L", d); S.collection.objects.link(o); o.location = at; o.rotation_euler = (Vector(to)-Vector(at)).to_track_quat("-Z", "Y").to_euler()
def shoot(name, at, to, lens, w, h):
    c = bpy.data.objects.new("C", bpy.data.cameras.new("C")); S.collection.objects.link(c); c.location = at; c.rotation_euler = (Vector(to)-Vector(at)).to_track_quat("-Z", "Y").to_euler()
    c.data.lens = lens; S.camera = c; S.render.resolution_x, S.render.resolution_y = w, h; S.render.filepath = f"{OUT}/{name}.png"; bpy.ops.render.render(write_still=True)
def sky(col, k): S.world = bpy.data.worlds.new("W"); S.world.use_nodes = True; b = S.world.node_tree.nodes["Background"]; b.inputs[0].default_value = (*col, 1); b.inputs[1].default_value = k
def clear():
    for o in list(S.collection.objects): bpy.data.objects.remove(o, do_unlink=True)
if what == "sheet":
    sky((.5, .52, .55), .35); grey = mat("Grey", (.20, .20, .205), .95)
    def floor(z): add("Floor", [(-200, -200, z), (200, -200, z), (200, 60, z), (-200, 60, z)], [(0, 1, 2, 3)], [grey]); add("Wall", [(-200, 40, z), (200, 40, z), (200, 40, 150), (-200, 40, 150)], [(0, 1, 2, 3)], [grey])
    floor(0); put(0, 0, worm.Line([(12, 1, 2.1), (7, -1.6, 2.15), (1, -1.2, 2.2), (-5, 1.6, 2.2), (-10, 1.2, 2.25), (-13.2, -.9, 2.6)])); man(-14.8, 5.2)
    light("AREA", (-12, -20, 22), (0, 0, 2), 6500, 9); light("AREA", (16, -14, 9), (0, 0, 2), 1500, 12); light("AREA", (6, 18, 15), (0, 0, 2), 4500, 8)
    shoot("side", (-1, -34, 9), (-1.2, 0, 2.5), 40, 1536, 560)
    for i, (e, up) in enumerate(((0, 0), (0, 1), (.5, 1), (1, 1))):
        clear(); sky((.5, .52, .55), .35); floor(-30); put(e, up, worm.Line([(0, 24, -6), (0, 16, -3), (0, 8, -.6), (0, 0, 0)]))
        d = Vector((-1.0, -1.35, .35)).normalized(); t = Vector((0, 1.0, .1))
        light("AREA", (-9, -9, 11), t, 1300, 4); light("AREA", (9, -9, 2), t, 260, 7); light("AREA", (6, 9, 9), t, 1500, 4)
        shoot(f"head{i}", t+d*19, t, 58, 768, 700)
else:
    from numpy.random import default_rng
    sky((.10, .085, .17), .16); sand = mat("Sand", (.42, .27, .16), .95); n = 420; X, Y = np.meshgrid(np.linspace(-60, 60, n), np.linspace(-26, 110, n)); r = default_rng(3)
    Z = np.zeros_like(X)
    for k in range(26): a = r.normal(.35, .5); w = r.uniform(.12, 1.9); Z += .10/w**.75*np.sin((X*np.sin(a)+Y*np.cos(a))*w+r.uniform(0, 6))*.5
    d = np.hypot(X, Y-4); Z += 1.7*np.exp(-((d-4.3)/1.5)**2)*(1+.25*np.sin(np.arctan2(Y-4, X)*7))-2.2*np.exp(-(d/2.7)**4)
    ly = np.clip(Y-8, 0, None); cx = 9*np.sin(ly*.055); Z += np.where(Y > 7, 1.5*np.exp(-((X-cx)/2.0)**2)*np.exp(-ly/45)*(1+.2*np.sin(Y*1.4+X)), 0)
    i = np.arange((n-1)*n).reshape(n-1, n)[:, :-1].ravel(); add("Sand", np.c_[X.ravel(), Y.ravel(), Z.ravel()], np.c_[i, i+1, i+n+1, i+n], [sand])
    r2 = default_rng(5); X2 = r2.uniform(-60, 60, 2)
    put(.9, 1, worm.Line([(3.4, 7.2, -7), (3.0, 6.0, -3), (2.8, 5.2, 2), (2.4, 4.4, 7.6), (.6, 2.4, 11.6), (-2.6, -.6, 11.4), (-5.2, -3.0, 8.6), (-6.6, -4.4, 6.4)]), 1.)
    man(-10.5, -9.5, -.25, -.8)
    light("SPOT", (-9.2, -8.0, 3.4), (-4.4, -2, 8.6), 5200, 1.05, (1, .88, .70)); light("AREA", (26, 30, 24), (2, 5, 7), 22000, 10, (.50, .56, 1)); light("AREA", (-30, 18, 14), (0, 4, 7), 5200, 10, (1, .55, .35))
    light("AREA", (4, -30, 16), (0, 2, 5), 1500, 18, (.6, .6, 1))
    t = S.world.node_tree; b = t.nodes["Background"]; g = t.nodes.new("ShaderNodeTexCoord"); z = t.nodes.new("ShaderNodeSeparateXYZ"); q = t.nodes.new("ShaderNodeValToRGB"); b.inputs[1].default_value = .55
    t.links.new(g.outputs["Generated"], z.inputs[0]); t.links.new(z.outputs["Z"], q.inputs[0]); t.links.new(q.outputs[0], b.inputs[0]); e = q.color_ramp.elements
    e[0].position, e[0].color = 0, (.30, .10, .07, 1); e[1].position, e[1].color = .45, (.012, .013, .04, 1); k = e.new(.12); k.color = (.09, .045, .10, 1)
    shoot("night", (9, -27, 3.0), (-3.4, -1, 6.2), 31, 1536, 1024)
