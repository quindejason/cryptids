"""tools/stage.py for a whole map, with the ground: the map script writes its terrain, and here that becomes a surface you can see, that answers rays and that things stand on. Grown out of fair/see.py.
  blender -b -P tools/see.py -- OUT Builder shelf=glb,glb [shelf=glb ...] [water=-0.9] [check] [clash] shot [shot ...]
  shot = name:x,height above the ground,z>x,height,z[:fov[:day|night]]      heights that start with = are heights in the map, not over the ground (name:0,=300,1>0,=0,0)
  name@House:x,y,z>x,y,z = in that house's own measure.  A fourth word after day or night cuts away everything nearer than that (a look into a house from above: plan@Widow:0,70,.1>0,0,0:30:day:62)
  walk = name:walk:x,z>x,z      says how steep the ground is along that line, and what stands in the way of somebody 5.4 high"""
import sys, os, re, math, hashlib
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import stage
from stage import Inst, V3, CF, T
from luau import index
import luau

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
land, slots = {}, {}


class Region:
    def __init__(s, a, b): s.a, s.b = a, b


def write(s, region, res, channels):
    if index(channels, "SolidMaterialIndex") is None:                                 # the open water round the map
        return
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


class Hit:
    def __init__(s, p, d): s.Position, s.Normal, s.Distance, s.Instance = p, V3(0, 1, 0), d, None


def ray(s, a, d, *more):
    if s.ClassName != "Workspace" and s.Name != "Workspace":
        return None
    y = level(a.X, a.Z)
    return Hit(V3(a.X, y, a.Z), a.Y - y) if y is not None and a.Y >= y >= a.Y + d.Y else None


# what is solid: every part made so far that things bump into, as turned boxes
made, boxes = [], dict(n=0, p=np.zeros((0, 3)), R=np.zeros((0, 3, 3)), h=np.zeros((0, 3)), who=[])


def solids():
    new = made[boxes["n"]:]
    if new:
        boxes["n"] = len(made)
        new = [p for p in new if p.CanCollide is not False and p.up is not None]
        if new:
            boxes["p"] = np.concatenate([boxes["p"], [p.CFrame.p for p in new]]); boxes["R"] = np.concatenate([boxes["R"], [p.CFrame.R for p in new]])
            boxes["h"] = np.concatenate([boxes["h"], [p.Size.a / 2 for p in new]]); boxes["who"] += new
    return boxes


def touching(at, r):                                     # which solid boxes a ball touches
    b = solids()
    if not len(b["p"]):
        return []
    q = np.einsum("nji,nj->ni", b["R"], np.asarray(at, float) - b["p"])
    far = np.linalg.norm(np.maximum(abs(q) - b["h"], 0), axis=1)
    return [b["who"][i] for i in np.nonzero(far < r)[0]]


Inst.FillBlock = Inst.FillRegion = lambda s, *a: None
Inst.SetMaterialSlot = lambda s, n, base, variant, tint: slots.__setitem__(int(n), (str(variant), tint))
Inst.WriteVoxelChannels, Inst.Raycast = write, ray
Inst.GetPartBoundsInRadius = lambda s, at, r, *a: T([p for p in touching(at.a, float(r)) if p.up is not None])
Inst.GetPartBoundsInBox = lambda s, cf, size, *a: T([p for p in touching(cf.p, float(min(size.X, size.Z)) / 2) if p.up is not None])


def ground(water):
    import bpy, forge
    ks = sorted({k for k, _ in land}); zs = sorted({z for _, z in land})
    n, m = len(ks), len(zs)
    P = np.array([[(-x * 4 - 2, z * 4 + 2, land[(x, z)][0]) for z in zs] for x in ks], float)
    me = bpy.data.meshes.new("Land")
    f = [(i * m + k, i * m + k + 1, (i + 1) * m + k + 1, (i + 1) * m + k) for i in range(n - 1) for k in range(m - 1)]
    me.from_pydata(P.reshape(-1, 3).tolist(), [], f)
    if me.polygons[0].normal.z < 0:
        me.flip_normals()
    use = sorted({v[1] for v in land.values()})
    lin = lambda v: v / 12.92 if v < .04 else ((v + .055) / 1.055) ** 2.4
    tint = []
    for s in use:
        variant, c = slots.get(s, ("Rock", None))
        me.materials.append(forge.look_of(variant.replace("Fork", ""), OUT))
        tint.append([lin(v) for v in ((c.R, c.G, c.B) if c else (.4, .4, .4))] + [1])
    slot = np.array([[use.index(land[(x, z)][1]) for z in zs[:-1]] for x in ks[:-1]], np.int32).reshape(-1)
    me.polygons.foreach_set("material_index", slot); me.polygons.foreach_set("use_smooth", np.ones(len(slot), bool))
    li = np.empty(len(me.loops), np.int32); me.loops.foreach_get("vertex_index", li)
    uv = me.uv_layers.new(name="UVMap"); uv.data.foreach_set("uv", P.reshape(-1, 3)[li, :2].astype(np.float32).ravel())
    col = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER"); col.data.foreach_set("color", np.repeat(np.array(tint, np.float32)[slot], 4, 0).ravel())
    bpy.context.scene.collection.objects.link(bpy.data.objects.new("Land", me))
    if water is not None:
        bpy.ops.mesh.primitive_plane_add(size=1, location=(0, 0, water)); w = bpy.context.object; w.scale = (1400, 1400, 1)
        q = bpy.data.materials.new("Water"); q.use_nodes = True; t = next(k for k in q.node_tree.nodes if k.type == "BSDF_PRINCIPLED")
        t.inputs["Base Color"].default_value, t.inputs["Roughness"].default_value = (.03, .04, .04, 1), .08; w.data.materials.append(q)


def walk(name, a, b):
    """Somebody 2 wide and 5.4 high goes straight from a to b: every place where a step is higher than 1, the ground is steeper than 40 degrees, or something is in the way."""
    a, b = np.array(a), np.array(b); far = np.linalg.norm(b - a); n = int(far) + 1; y0, bad = level(*a), []
    for i in range(1, n + 1):
        x, z = a + (b - a) * i / n
        y = level(x, z)
        if y is None:
            bad.append("no ground at %.0f,%.0f" % (x, z)); break
        tops = [t for t in touching((x, y0 + .8, z), .7)]
        hit = {p.Name + "<" + p.up.Name for h in (2.2, 3.2, 4.4) for p in touching((x, max(y, y0) + h, z), 1.0)}
        if hit:
            bad.append("%.0f,%.0f %s" % (x, z, sorted(hit)[:2]))
        elif not tops and abs(y - y0) > .84 * far / n:
            bad.append("%.0f,%.0f steep %.1f" % (x, z, y - y0))
        y0 = y
    print("WALK", name, "%.0f studs:" % far, "free" if not bad else "; ".join(bad[:8]))


def columns(part, parts, done):
    """MapKit's terrain for one part of the columns: how high, and which slot lies on top."""
    def terrain(b, height, surface, under=None, water=None):
        half = b.h["Half"]
        n = int(half / 2)
        for i in range(part, n, parts):
            x = -half + (i + .5) * 4
            for k in range(n):
                z = -half + (k + .5) * 4
                h = luau.one(height(x, z))
                done[(int(-half / 4) + i, int(-half / 4) + k)] = (float(h), int(luau.one(surface(x, z, h))))
        raise SystemExit
    return terrain


def share(out, builder, kits, keep, parts=8):
    """The ground takes ten minutes: eight processes do it in one or two."""
    import subprocess
    py = os.path.join(sys.prefix, "bin", "python.exe" if os.name == "nt" else "python3")
    if not os.path.exists(py):
        return False
    way = [py, os.path.abspath(__file__), "--", out, builder] + ["%s=%s" % (k, ",".join(v)) for k, v in kits.items()]
    jobs = [subprocess.Popen(way + ["LAND:%d/%d:%s" % (i, parts, keep)]) for i in range(parts)]
    if any([j.wait() for j in jobs]):
        return False
    np.savez_compressed(keep, a=np.concatenate([np.load(keep + ".%d.npz" % i)["a"] for i in range(parts)]))
    for i in range(parts):
        os.remove(keep + ".%d.npz" % i)
    return True


def main(out, builder, a):
    global OUT
    OUT = out
    piece = next((q[5:].split(":", 1) for q in a if q.startswith("LAND:")), None)
    if not piece:
        import bpy
    kits = dict(q.split("=", 1) for q in a if "=" in q and ">" not in q and not q.startswith(("water=", "LAND:")))
    kits = {k: v.split(",") for k, v in kits.items()}
    water = next((float(q[6:]) for q in a if q.startswith("water=")), None)
    shots = [q for q in a if ">" in q]
    names, require, folder = stage.world(out, kits)
    names["Region3"] = T(new=lambda a, b: Region(a, b))
    make = names["Instance"].h["new"]

    def new(c, up=None):
        p = make(c)
        if c in ("Part", "WedgePart", "MeshPart"):
            made.append(p)
        if up is not None:
            p.Parent = up
        return p
    names["Instance"].h["new"] = new
    text = open(os.path.join(stage.BUILD, builder + ".luau"), encoding="utf8").read()   # the ground takes minutes: it is kept as long as nothing above "return function" and no surface changes
    key = hashlib.md5((text.split("\nreturn function")[0] + re.split(r"b:sea\(|Forge\.on\(", text.split("b:terrain(")[-1])[0]).encode()).hexdigest()[:12]
    keep = os.path.join(out, "land_%s_%s.npz" % (builder, key))
    if piece:
        part, parts = [int(v) for v in piece[0].split("/")]
        got = {}
        require(folder.MapKit).h["terrain"] = columns(part, parts, got)
        try:
            require(folder.FindFirstChild(builder))()
        except SystemExit:
            np.savez_compressed(piece[1] + ".%d.npz" % part, a=np.array([(a, b, h, m) for (a, b), (h, m) in got.items()]))
        return
    if not os.path.exists(keep) and "slow" not in a:
        print("SEE the ground is new:", "done" if share(out, builder, kits, keep) else "the short way failed, now slowly")
    if os.path.exists(keep):
        q = np.load(keep)["a"]
        land.update({(int(a), int(b)): (h, int(m)) for a, b, h, m in q})
        require(folder.MapKit).h["terrain"] = lambda *a: None
    print("SEE", luau.one(require(folder.FindFirstChild(builder))()))
    if not os.path.exists(keep):
        np.savez_compressed(keep, a=np.array([(a, b, h, m) for (a, b), (h, m) in land.items()]))
    root = names["workspace"]
    for s in [q for q in shots if ":walk:" in q]:
        n, _, way = s.split(":")
        p = [[float(v) for v in q.split(",")] for q in way.split(">")]
        for i in range(len(p) - 1):
            walk("%s %d" % (n, i + 1), p[i], p[i + 1])
    shots = [q for q in shots if ":walk:" not in q]
    if not shots and "check" not in a and "clash" not in a:
        return
    gated = set()                                                                     # lamps that wait for power (attribute Grid): only shots of the kind "lit" show them burning
    for g in root.all():
        if g.IsA("Light") and not g.Enabled and g.Parent is not None and g.Parent.attr.get("Grid") is not None:
            g.Enabled = True; gated.add(id(g))
    placed, lamps = stage.stage(root, out, [f for v in kits.values() for f in v])
    if "check" in a:
        stage.check(placed)
    if "clash" in a:
        stage.clash(placed)
    if not shots:
        return
    skin = bpy.data.materials.new("Own"); skin.use_nodes = True                       # no surface of its own: the colours of the model
    t = skin.node_tree; c = t.nodes.new("ShaderNodeVertexColor"); c.layer_name = "Col"; q = next(k for k in t.nodes if k.type == "BSDF_PRINCIPLED")
    t.links.new(c.outputs[0], q.inputs["Base Color"]); q.inputs["Roughness"].default_value = .9
    for o, p in placed:
        if p.ClassName == "MeshPart" and o.data.materials and o.data.materials[0].name == "PlainSmooth" and o.data.color_attributes:
            o.data.materials[0] = skin
    ground(water)
    keep = stage.light_up

    glowing = [(o, o.data, p.attr.get("Glow"), p) for o, p in placed if p.attr.get("Grid") is not None and p.attr.get("Glow") is not None]
    glow = {}

    def shine(on):
        for o, me, c, p in glowing:
            if not on:
                o.data = me; continue
            k = (me.name, round(c.R, 2), round(c.G, 2), round(c.B, 2))
            if k not in glow:
                m = bpy.data.materials.new("Glow"); m.use_nodes = True; q = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
                q.inputs["Emission Color"].default_value, q.inputs["Emission Strength"].default_value = (*stage.linear(c), 1), 1.6
                glow[k] = me.copy(); glow[k].materials.clear(); glow[k].materials.append(m)
            o.data = glow[k]

    def light_up(lamps, kind):
        shine(kind == "lit")
        keep([l for l in lamps if kind == "lit" or id(l[1]) not in gated], kind)
        d = bpy.data.lights.new("Moon", "SUN"); d.energy, d.color = (2.6, (1, .96, .9)) if kind == "day" else (.22, (.55, .68, 1)); d.angle = .03
        o = bpy.data.objects.new("Moon", d); o.rotation_euler = (.75, .25, .6); bpy.context.scene.collection.objects.link(o)
        bg = next(k for k in bpy.context.scene.world.node_tree.nodes if k.type == "BACKGROUND")
        if kind != "day":
            bg.inputs[0].default_value, bg.inputs[1].default_value = (.03, .045, .075, 1), .55
    stage.light_up = light_up
    done = []
    for s in shots:
        n, way, *more = s.split(":")
        ends = []
        if "@" in n:                                                                  # inside a house: name@House, x,y,z in the house's own measure
            n, h = n.split("@")
            cf = next((k.attr["At"] for k in root.all() if k.ClassName == "Model" and k.Name == h and k.attr.get("At") is not None), None)
            if cf is None:
                print("NO HOUSE", h, "so no picture", n); continue
            done.append(":".join([n, ">".join(",".join("%.3f" % v for v in (cf.R @ np.array([float(v) for v in q.split(",")]) + cf.p)) for q in way.split(">")), *more]))
            continue
        for q in way.split(">"):
            x, y, z = q.split(",")
            ends.append("%s,%.2f,%s" % (x, float(y[1:]) if y[0] == "=" else float(y) + (level(float(x), float(z)) or 0), z))
        done.append(":".join([n, ">".join(ends), *more]))
    stage.shoot(out, builder, done, lamps)


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    main(a[0], a[1], a[2:])
