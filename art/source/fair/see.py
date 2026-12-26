"""tools/stage.py for Sallow Fork, with the ground: a map script writes its terrain, and here that becomes a surface you can see, walk rays on and stand things on.
  blender -b -P fair/see.py -- OUT shot [shot ...]        shot = name:x,height above the ground,z>x,height,z[:fov[:day|night]]"""
import sys, os
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "tools"), HERE]
import stage
from stage import Inst, V3, CF, T
from luau import index
import luau

_arith = luau.arith


def arith(op, a, b):                                     # numpy's False counts as true in luau.py: every comparison with a place worked out by numpy said yes
    v = _arith(op, a, b)
    return bool(v) if isinstance(v, np.bool_) else v


luau.arith = arith
_g = np.random.default_rng(3); _p = np.tile(_g.permutation(256), 3); _v = _g.normal(size=(256, 3)); _v /= np.linalg.norm(_v, axis=1)[:, None]
_p, _v = _p.tolist(), _v.tolist()


def perlin(x, y=0, z=0):                                 # smooth, as math.noise in Studio (not the same numbers)
    i, j, k = int(x // 1), int(y // 1), int(z // 1)
    f, g, h = x - i, y - j, z - k
    e = [q * q * q * (q * (q * 6 - 15) + 10) for q in (f, g, h)]
    out = 0.0
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1):
                w = _v[_p[_p[_p[(i + a) & 255] + ((j + b) & 255)] + ((k + c) & 255)]]
                out += (e[0] if a else 1 - e[0]) * (e[1] if b else 1 - e[1]) * (e[2] if c else 1 - e[2]) * (w[0] * (f - a) + w[1] * (g - b) + w[2] * (h - c))
    return out


luau.noise = perlin
KITS = "HollowHouses FairRides BareTrees HollowThings PineHouses PineWood PineGear".split()
land, slots = {}, {}


class Region:
    def __init__(s, a, b): s.a, s.b = a, b


def write(s, region, res, channels):
    solid, mat = [np.array([[[float(v) for v in k.list()] for k in j.list()] for j in index(channels, n).list()], dtype=float) for n in ("SolidOccupancy", "SolidMaterialIndex")]
    x0, y0, z0 = region.a.X, region.a.Y, region.a.Z
    h = y0 + 4 * solid.sum(1) + 2
    top = np.maximum(0, (solid > 0).sum(1) - 1)
    for i in range(solid.shape[0]):
        for k in range(solid.shape[2]):
            land[(round(x0 / 4) + i, round(z0 / 4) + k)] = (h[i, k], int(mat[i, top[i, k], k]))


def level(x, z):
    u, v = (x - 2) / 4, (z - 2) / 4
    i, k = int(np.floor(u)), int(np.floor(v))
    q = [land.get((i + a, k + b)) for a in (0, 1) for b in (0, 1)]
    if None in q:
        return None
    u, v = u - i, v - k
    return (q[0][0] * (1 - v) + q[1][0] * v) * (1 - u) + (q[2][0] * (1 - v) + q[3][0] * v) * u


def fast(row, make):
    seen = {}

    def f(t, x, z):
        a = seen.get(id(t))
        if a is None:
            a = seen[id(t)] = (np.array([[float(v) for v in q.list()[:row]] for q in t.list()]), t)
        return make(a[0], x, z)
    return f


def lines(a, x, z):
    d = a[:, 2:4] - a[:, :2]
    p = np.array([x, z]) - a[:, :2]
    t = np.clip((p * d).sum(1) / (d * d).sum(1), 0, 1)[:, None]
    return float((np.hypot(*(p - d * t).T) - a[:, 4]).min())


def boxes(a, x, z):
    dx, dz = x - a[:, 0], z - a[:, 1]
    u, v = a[:, 2] * dx - a[:, 3] * dz, a[:, 3] * dx + a[:, 2] * dz
    return float(np.hypot(np.maximum(abs(u - a[:, 4]) - a[:, 6], 0), np.maximum(abs(v - a[:, 5]) - a[:, 7], 0)).min())


class Hit:
    def __init__(s, p): s.Position, s.Normal, s.Distance, s.Instance = p, V3(0, 1, 0), 0, None


def ray(s, a, d, *more):
    if s.ClassName != "Workspace" and s.Name != "Workspace":
        return None
    y = level(a.X, a.Z)
    return Hit(V3(a.X, y, a.Z)) if y is not None and a.Y >= y >= a.Y + d.Y else None


Inst.FillBlock = Inst.FillRegion = lambda s, *a: None
Inst.SetMaterialSlot = lambda s, n, base, variant, tint: slots.__setitem__(int(n), (str(variant), tint))
Inst.WriteVoxelChannels, Inst.Raycast = write, ray


def main(out, shots):
    import bpy
    names, require, folder = stage.world(out, {k: [k] for k in KITS})
    names["Region3"] = T(new=lambda a, b: Region(a, b))
    kit = require(folder.MapKit)
    kit.h["nearest"], kit.h["outside"] = fast(5, lines), fast(8, boxes)
    print("SEE", luau.one(require(folder.FindFirstChild("Double"))()))
    root = names["workspace"]
    placed, lamps = stage.stage(root, out, KITS)
    skin = bpy.data.materials.new("Own"); skin.use_nodes = True                       # no surface of its own (Dead): the colours of the model
    t = skin.node_tree; c = t.nodes.new("ShaderNodeVertexColor"); c.layer_name = "Col"; q = next(k for k in t.nodes if k.type == "BSDF_PRINCIPLED")
    t.links.new(c.outputs[0], q.inputs["Base Color"]); q.inputs["Roughness"].default_value = .9
    for o, p in placed:
        if p.ClassName == "MeshPart" and o.data.materials and o.data.materials[0].name == "PlainSmooth" and o.data.color_attributes:
            o.data.materials[0] = skin
    ks = sorted({k for k, _ in land}); zs = sorted({z for _, z in land})
    n, m = len(ks), len(zs)
    P = np.array([[(-x * 4 - 2, z * 4 + 2, land[(x, z)][0]) for z in zs] for x in ks], float)
    me = bpy.data.meshes.new("Land")
    f = [(i * m + k, i * m + k + 1, (i + 1) * m + k + 1, (i + 1) * m + k) for i in range(n - 1) for k in range(m - 1)]
    me.from_pydata(P.reshape(-1, 3).tolist(), [], f)
    if me.polygons[0].normal.z < 0:
        me.flip_normals()
    BASE = {"Litter": (.42, .38, .30), "Duff": (.34, .29, .24), "Mud": (.30, .25, .21), "Dirt": (.40, .34, .27), "Gravel": (.42, .41, .39), "Creek": (.32, .32, .31), "Earth": (.36, .30, .25), "Rock": (.42, .41, .39)}
    use = sorted({v[1] for v in land.values()})
    for s in use:
        variant, tint = slots.get(s, ("Rock", None))
        name = next((k for k in BASE if variant.endswith(k)), "Rock")
        c = [min(1, a * b * 2.2) for a, b in zip(BASE[name], (tint.R, tint.G, tint.B) if tint else (.4, .4, .4))]
        q = bpy.data.materials.new("Land%d" % s); q.use_nodes = True
        t = next(k for k in q.node_tree.nodes if k.type == "BSDF_PRINCIPLED")
        t.inputs["Base Color"].default_value = (*[(v / 12.92 if v < .04 else ((v + .055) / 1.055) ** 2.4) for v in c], 1); t.inputs["Roughness"].default_value = .95
        me.materials.append(q)
    slot = np.array([[use.index(land[(x, z)][1]) for z in zs[:-1]] for x in ks[:-1]], np.int32).reshape(-1)
    me.polygons.foreach_set("material_index", slot); me.polygons.foreach_set("use_smooth", np.ones(len(slot), bool))
    bpy.context.scene.collection.objects.link(bpy.data.objects.new("Land", me))
    bpy.ops.mesh.primitive_plane_add(size=1, location=(280, 0, -1.2)); w = bpy.context.object; w.scale = (190, 720, 1)
    q = bpy.data.materials.new("Water"); q.use_nodes = True; t = next(k for k in q.node_tree.nodes if k.type == "BSDF_PRINCIPLED")
    t.inputs["Base Color"].default_value, t.inputs["Roughness"].default_value = (.012, .018, .02, 1), .08; w.data.materials.append(q)
    keep = stage.light_up

    def light_up(lamps, kind):
        keep(lamps, kind)
        d = bpy.data.lights.new("Moon", "SUN"); d.energy, d.color = (2.6, (1, .96, .9)) if kind == "day" else (.22, (.55, .68, 1)); d.angle = .03
        o = bpy.data.objects.new("Moon", d); o.rotation_euler = (.75, .25, .6); bpy.context.scene.collection.objects.link(o)
        bg = next(k for k in bpy.context.scene.world.node_tree.nodes if k.type == "BACKGROUND")
        if kind != "day":
            bg.inputs[0].default_value, bg.inputs[1].default_value = (.03, .045, .075, 1), .55
    stage.light_up = light_up
    done = []
    for s in shots:
        n, way, *more = s.split(":")
        p = [[float(v) for v in q.split(",")] for q in way.split(">")]
        for q in p:
            q[1] += level(q[0], q[2]) or 0
        done.append(":".join([n, ">".join(",".join("%.2f" % v for v in q) for q in p), *more]))
    stage.shoot(out, "Double", done, lamps)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    main(a[0], a[1:])
