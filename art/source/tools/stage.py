"""Runs a building script (CinemaBuilders/<Name>.luau) in Blender, without Studio: the same MapKit, the same Forge, the same models. For looking at a layout, walking through heights and finding clashes
while Studio is closed or somebody else needs the memory.
blender -b -P tools/stage.py -- <folder with .glb, Notes and textures> <Builder> <Kit>=<file>[,<file>] shot [shot ...]
  shot = name:x,y,z>x,y,z[:field of view[:light]]      studs, eye and target. light = day (default: flat daylight) or night (only the lamps of the map)
  check                                                 faces of different things that lie in each other (they flicker), as in flat.py
Not here: terrain, words on signs, monsters, particles. Light is only roughly Roblox's."""
import sys, os, re, math, random, uuid
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import luau
from luau import T, index

REPO = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
BUILD = os.path.join(REPO, "scripts", "ServerStorage", "CinemaBuilders")


# ---------------------------------------------------------------- Roblox's own things
class V3:
    __slots__ = ("X", "Y", "Z")

    def __init__(self, x=0, y=0, z=0):
        self.X, self.Y, self.Z = float(x or 0), float(y or 0), float(z or 0)
    a = property(lambda s: np.array([s.X, s.Y, s.Z]))
    Magnitude = property(lambda s: math.sqrt(s.X ** 2 + s.Y ** 2 + s.Z ** 2))

    @property
    def Unit(s):
        m = s.Magnitude
        return V3(s.X / m, s.Y / m, s.Z / m)
    x, y, z = property(lambda s: s.X), property(lambda s: s.Y), property(lambda s: s.Z)
    def __add__(s, o): return V3(s.X + o.X, s.Y + o.Y, s.Z + o.Z)
    def __sub__(s, o): return V3(s.X - o.X, s.Y - o.Y, s.Z - o.Z)
    def __neg__(s): return V3(-s.X, -s.Y, -s.Z)
    def __mul__(s, o): return V3(s.X * o.X, s.Y * o.Y, s.Z * o.Z) if isinstance(o, V3) else V3(s.X * o, s.Y * o, s.Z * o)
    def __rmul__(s, o): return s * o
    def __truediv__(s, o): return V3(s.X / o.X, s.Y / o.Y, s.Z / o.Z) if isinstance(o, V3) else V3(s.X / o, s.Y / o, s.Z / o)
    def __eq__(s, o): return isinstance(o, V3) and (s.X, s.Y, s.Z) == (o.X, o.Y, o.Z)
    def Dot(s, o): return s.X * o.X + s.Y * o.Y + s.Z * o.Z
    def Cross(s, o): return V3(*np.cross(s.a, o.a))
    def Lerp(s, o, t): return s + (o - s) * t
    def Max(s, o): return V3(*np.maximum(s.a, o.a))
    def Min(s, o): return V3(*np.minimum(s.a, o.a))
    def __str__(s): return "%g, %g, %g" % (s.X, s.Y, s.Z)


class CF:
    __slots__ = ("R", "p")

    def __init__(self, R, p):
        self.R, self.p = np.asarray(R, float), np.asarray(p, float)
    Position = property(lambda s: V3(*s.p))
    X, Y, Z = property(lambda s: s.p[0]), property(lambda s: s.p[1]), property(lambda s: s.p[2])
    Rotation = property(lambda s: CF(s.R, (0, 0, 0)))
    XVector, YVector, ZVector = property(lambda s: V3(*s.R[:, 0])), property(lambda s: V3(*s.R[:, 1])), property(lambda s: V3(*s.R[:, 2]))
    RightVector, UpVector, LookVector = XVector, YVector, property(lambda s: V3(*-s.R[:, 2]))
    def __mul__(s, o): return CF(s.R @ o.R, s.R @ o.p + s.p) if isinstance(o, CF) else V3(*(s.R @ o.a + s.p))
    def __add__(s, o): return CF(s.R, s.p + o.a)
    def __sub__(s, o): return CF(s.R, s.p - o.a)
    def __eq__(s, o): return isinstance(o, CF) and np.allclose(s.R, o.R) and np.allclose(s.p, o.p)
    def Inverse(s): return CF(s.R.T, -s.R.T @ s.p)
    def ToObjectSpace(s, o): return s.Inverse() * o
    def ToWorldSpace(s, o): return s * o
    def PointToWorldSpace(s, v): return s * v
    def PointToObjectSpace(s, v): return s.Inverse() * v
    def VectorToWorldSpace(s, v): return V3(*(s.R @ v.a))
    def VectorToObjectSpace(s, v): return V3(*(s.R.T @ v.a))
    def Orthonormalize(s): return s
    def GetComponents(s): return [float(v) for v in (*s.p, *s.R.reshape(-1))]
    def ToOrientation(s): return [math.asin(-s.R[1, 2]), math.atan2(s.R[0, 2], s.R[2, 2]), math.atan2(s.R[1, 0], s.R[1, 1])]

    def Lerp(s, o, t):
        import mathutils
        q = mathutils.Matrix(s.R.tolist()).to_quaternion().slerp(mathutils.Matrix(o.R.tolist()).to_quaternion(), t)
        return CF(np.array(q.to_matrix()), s.p + (o.p - s.p) * t)
    def __str__(s): return ", ".join("%.6g" % v for v in s.GetComponents())


def cf_new(*a):
    if not a or a[0] is None:
        return CF(np.eye(3), (0, 0, 0))
    if isinstance(a[0], V3):
        return CF(np.eye(3), a[0].a) if len(a) == 1 else look(a[0], a[1])
    if len(a) == 12:
        return CF(np.array(a[3:]).reshape(3, 3), a[:3])
    return CF(np.eye(3), a[:3])


def look(at, to, up=None):
    return along(at, to - at, up)


def along(at, way, up=None):
    b = -way.Unit.a
    r = np.cross((up or V3(0, 1, 0)).a, b)
    if np.linalg.norm(r) < 1e-6:
        r = np.array([1.0, 0, 0]) if up is None else np.cross(V3(0, 0, 1).a, b)
    r /= np.linalg.norm(r)
    return CF(np.stack([r, np.cross(b, r), b], 1), at.a)


def angles(x=0, y=0, z=0):
    c, s = math.cos, math.sin
    X = np.array([[1, 0, 0], [0, c(x), -s(x)], [0, s(x), c(x)]]); Y = np.array([[c(y), 0, s(y)], [0, 1, 0], [-s(y), 0, c(y)]]); Z = np.array([[c(z), -s(z), 0], [s(z), c(z), 0], [0, 0, 1]])
    return CF(X @ Y @ Z, (0, 0, 0))


def orient(x, y, z):
    return angles(0, y, 0) * angles(x, 0, 0) * angles(0, 0, z)


def columns(p, x, y, z=None):
    x, y = x.a, y.a
    return CF(np.stack([x, y, z.a if z else np.cross(x, y)], 1), p.a)


class Color:
    def __init__(self, r=0, g=0, b=0):
        self.R, self.G, self.B = r, g, b
    def Lerp(s, o, t): return Color(s.R + (o.R - s.R) * t, s.G + (o.G - s.G) * t, s.B + (o.B - s.B) * t)
    def ToHSV(s):
        import colorsys
        return list(colorsys.rgb_to_hsv(s.R, s.G, s.B))
    def __eq__(s, o): return isinstance(o, Color) and (s.R, s.G, s.B) == (o.R, o.G, o.B)


def hsv(h, s, v):
    import colorsys
    return Color(*colorsys.hsv_to_rgb(h, s, v))


class Any:
    """Values that matter only in Roblox: Enum, UDim2, NumberSequence... Any name on it gives another one, a call gives one too."""
    cache = {}

    def __new__(cls, path="", args=()):
        k = (path, len(cls.cache) if args else 0)
        if args or k not in cls.cache:
            o = object.__new__(cls); o.path, o.args = path, args
            if args:
                return o
            cls.cache[k] = o
        return cls.cache[k]
    def __getattr__(s, n): return s.path.rsplit(".", 1)[-1] if n == "Name" else Any(s.path + "." + n)
    def __call__(s, *a): return Any(s.path, a or (None,))
    def __str__(s): return "Enum" + s.path
    def __iter__(s): return iter(())
    def __mul__(s, o): return s
    __rmul__ = __add__ = __sub__ = __truediv__ = __mul__


BASE = dict(Name="", Archivable=True)
PART = dict(Transparency=0, Color=Color(.64, .64, .65), CanCollide=True, CanQuery=True, CanTouch=True, CastShadow=True, Reflectance=0, MaterialVariant="", Anchored=False)
KIN = {"Part": "BasePart PVInstance", "WedgePart": "BasePart PVInstance", "MeshPart": "BasePart PVInstance", "SpawnLocation": "BasePart Part PVInstance", "Model": "PVInstance", "PointLight": "Light", "SpotLight": "Light", "SurfaceLight": "Light"}


class Inst:
    def __init__(self, cls):
        d = self.__dict__
        d["ClassName"], d["kids"], d["up"], d["attr"], d["tags"], d["props"] = cls, [], None, {}, set(), dict(BASE, Name=cls)
        if "BasePart" in KIN.get(cls, ""):
            d["props"].update(PART, Size=V3(4, 1.2, 2), CFrame=cf_new(), Material=Any(".Material.Plastic"))
        if "Light" == KIN.get(cls):
            d["props"].update(Enabled=True, Brightness=1, Range=8, Color=Color(1, 1, 1), Angle=90, Shadows=False)

    def __getattr__(self, n):
        d = self.__dict__
        if n in d["props"]:
            return d["props"][n]
        if n == "Parent":
            return d["up"]
        if n == "Position" and "CFrame" in d["props"]:
            return d["props"]["CFrame"].Position
        if n == "MaxTrees":
            raise AttributeError(n)
        for k in d["kids"]:
            if k.Name == n:
                return k
        return None

    def __setattr__(self, n, v):
        d = self.__dict__
        if n == "Parent":
            if d["up"] is not None:
                d["up"].kids.remove(self)
            d["up"] = v
            if v is not None:
                v.kids.append(self)
        elif n == "Position" and "CFrame" in d["props"]:
            d["props"]["CFrame"] = CF(d["props"]["CFrame"].R, v.a)
        else:
            d["props"][n] = v

    def GetChildren(s): return T(s.kids)
    def all(s):
        for k in list(s.kids):
            yield k
            yield from k.all()
    def GetDescendants(s): return T(list(s.all()))
    def FindFirstChild(s, n, deep=False): return next((k for k in (s.all() if deep else s.kids) if k.Name == n), None)
    def WaitForChild(s, n, t=None): return s.FindFirstChild(n)
    def FindFirstChildOfClass(s, n): return next((k for k in s.kids if k.ClassName == n), None)
    def FindFirstChildWhichIsA(s, n, deep=False): return next((k for k in (s.all() if deep else s.kids) if k.IsA(n)), None)
    def FindFirstAncestor(s, n):
        u = s.up
        while u is not None and u.Name != n:
            u = u.up
        return u
    def IsA(s, n): return n == s.ClassName or n in KIN.get(s.ClassName, "").split() or n == "Instance"
    def IsDescendantOf(s, o):
        u = s.up
        while u is not None and u is not o:
            u = u.up
        return u is o
    def SetAttribute(s, n, v): s.attr.pop(n, None) if v is None else s.attr.__setitem__(n, v)
    def GetAttribute(s, n): return s.attr.get(n)
    def GetAttributes(s): return T(**s.attr)
    def AddTag(s, n): s.tags.add(n)
    def RemoveTag(s, n): s.tags.discard(n)
    def HasTag(s, n): return n in s.tags
    def GetTags(s): return T(sorted(s.tags))
    def ClearAllChildren(s):
        for k in list(s.kids):
            k.Parent = None
    def Destroy(s): s.Parent = None
    def Clone(s):
        o = Inst(s.ClassName); o.props.update(s.props); o.attr.update(s.attr); o.tags.update(s.tags)
        for k in s.kids:
            k.Clone().Parent = o
        return o
    def Raycast(s, *a): return None
    def PivotTo(s, cf):
        if "CFrame" in s.props:
            s.CFrame = cf
        elif "WorldPivot" in s.props:                        # a model that says where its pivot is: everything in it goes along
            by = cf * s.props["WorldPivot"].Inverse()
            for k in [s] + [d for d in s.all() if d is not s]:
                for n in ("CFrame", "WorldPivot"):
                    if n in k.props:
                        k.props[n] = by * k.props[n]
    def GetPivot(s): return s.props.get("CFrame", s.props.get("WorldPivot", cf_new()))
    def GetService(s, n):
        k = s.FindFirstChild(n)
        if k is None:
            k = Inst(n); k.Parent = s
        return k
    def __str__(s): return s.Name


def silent(*n):                                              # terrain and the like: asked for, not drawn
    def f(self, *a): return None
    for k in n:
        setattr(Inst, k, f)


silent("FillBlock", "FillCylinder", "FillBall", "WriteVoxels", "WriteVoxelChannels", "SetMaterialColor", "SetMaterialSlot", "Clear", "Emit", "IsStudio", "IsServer", "IsClient", "IsRunning", "ScaleTo", "Play", "Stop")


class Rand:
    def __init__(self, seed=0): self.r = random.Random(seed)
    def NextNumber(s, a=0, b=1): return a + (b - a) * s.r.random()
    def NextInteger(s, a, b): return s.r.randint(int(a), int(b))
    def Clone(s): return s
    def Shuffle(s, t): pass


def lua_pattern(p):
    out, i = "", 0
    while i < len(p):
        c = p[i]
        if c == "%":
            i += 1; c = p[i]
            out += {"a": "[A-Za-z]", "d": r"\d", "w": r"\w", "s": r"\s", "l": "[a-z]", "u": "[A-Z]", "p": r"[^\w\s]"}.get(c, re.escape(c))
        elif c == "-" and out and p[i - 1] not in "([":
            out += "*?"
        else:
            out += c if c in "().[]*+?^$" or c.isalnum() else re.escape(c) if c in "{}|\\" else c
        i += 1
    return out


def match(s, p, start=1):
    m = re.compile(lua_pattern(p)).search(s, int(start) - 1)
    return None if not m else list(m.groups()) if m.groups() else m.group()


def gsub(s, p, r, n=0):
    f = (lambda m: str(luau.one(r(*(m.groups() or (m.group(),)))) or m.group())) if callable(r) else re.sub(r"%(\d)", r"\\\1", r)
    return list(re.subn(lua_pattern(p), f, s, int(n)))


luau.STRING.h.update(match=match, gsub=gsub, gmatch=lambda s, p: [[(m.groups() or (m.group(),)) for m in re.finditer(lua_pattern(p), s)]])


def world(out, kits):
    """game, workspace and everything a script finds by name. kits = { shelf name: [glb names] }"""
    game = Inst("DataModel")
    ws = game.GetService("Workspace"); ws.Name = "Workspace"; Inst("Terrain").Parent = ws
    SS, RS = game.GetService("ServerStorage"), game.GetService("ReplicatedStorage")

    def script(path, name, into):
        m = Inst("ModuleScript"); m.Name = name; m.props["File"] = path; m.Parent = into

    folder = Inst("Folder"); folder.Name = "CinemaBuilders"; folder.Parent = SS
    for f in os.listdir(BUILD):
        script(os.path.join(BUILD, f), f[:-5], folder)
    for f in os.listdir(out):                                # the notes of kits that are not in the repo yet
        if f.endswith("Notes.luau"):
            n = f[:-10]
            if folder.FindFirstChild(n) is None:
                script(os.path.join(out, f), n, folder)
    shared = Inst("Folder"); shared.Name = "Shared"; shared.Parent = RS
    for f in os.listdir(os.path.join(REPO, "scripts", "ReplicatedStorage", "Shared")):
        script(os.path.join(REPO, "scripts", "ReplicatedStorage", "Shared", f), f[:-5], shared)

    N = lambda f: T(new=f)
    col = T(new=lambda r=0, g=0, b=0: Color(r, g, b), fromRGB=lambda r=0, g=0, b=0: Color(r / 255, g / 255, b / 255), fromHSV=hsv, fromHex=lambda h: Color(*[int(h.lstrip("#")[i:i + 2], 16) / 255 for i in (0, 2, 4)]))
    names = dict(game=game, workspace=ws, Enum=Any(), Color3=col, Instance=N(lambda c, up=None: Inst(c)), Random=N(Rand),
                 Vector3=T(new=V3, zero=V3(), one=V3(1, 1, 1), xAxis=V3(1, 0, 0), yAxis=V3(0, 1, 0), zAxis=V3(0, 0, 1)),
                 CFrame=T(new=cf_new, identity=cf_new(), Angles=angles, fromEulerAnglesXYZ=angles, fromOrientation=orient, fromEulerAnglesYXZ=orient, lookAt=look, lookAlong=along, fromMatrix=columns, fromAxisAngle=axis),
                 task=T(wait=lambda *a: 0, spawn=lambda f, *a: f(*a), defer=lambda f, *a: f(*a), delay=lambda t, f, *a: f(*a)), os=T(clock=lambda: 0.0, time=lambda: 0), tick=lambda: 0.0,
                 typeof=lambda v: {V3: "Vector3", CF: "CFrame", Inst: "Instance", Color: "Color3", Any: "EnumItem"}.get(type(v)) or luau.one(luau.library()["type"](v)))
    for n in "UDim UDim2 Vector2 Font NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint NumberRange RaycastParams OverlapParams Region3 TweenInfo Rect PhysicalProperties".split():
        names[n] = Any(n)
    names["RaycastParams"] = names["OverlapParams"] = N(lambda: Inst("Params"))
    done = {}

    def require(m):
        if m.File not in done:
            done[m.File] = luau.run(open(m.File, encoding="utf8").read(), dict(names, script=m, require=require), os.path.basename(m.File))
        return done[m.File]

    F = require(folder.Forge)
    for shelf, files in kits.items():
        model = Inst("Model")
        for f in files:
            rows = luau.run(open(os.path.join(out, f + "Pieces.luau"), encoding="utf8").read(), {}, f)
            for n, q in rows.h.items():
                q = q.list()
                p = Inst("MeshPart"); p.Name, p.Size, p.CFrame = n, V3(*q[3:]), cf_new(*q[:3])
                p.props["Mesh"] = (f, n, V3(*q[3:]), V3(*q[:3])); p.Parent = model
        print("STAGE", index(F, "sort")(model, shelf))
    SS.ForgeKit.SetAttribute("Track", True)
    return names, require, folder


def axis(v, a):
    v = v.Unit.a; K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]])
    return CF(np.eye(3) + math.sin(a) * K + (1 - math.cos(a)) * K @ K, (0, 0, 0))


# ---------------------------------------------------------------- Blender
B = np.array([[-1.0, 0, 0], [0, 0, 1], [0, 1, 0]])           # Roblox -> Blender


def place(cf, scale, mid=None):
    from mathutils import Matrix
    A = B @ cf.R @ np.diag(scale) @ (B.T if mid is not None else B.T)
    t = B @ (cf.p - (cf.R @ (np.asarray(scale) * mid) if mid is not None else 0))
    m = np.eye(4); m[:3, :3], m[:3, 3] = A, t
    return Matrix(m.tolist())


def linear(c):
    return tuple((v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4) for v in (c.R, c.G, c.B))


def stage(root, out, files):
    import bpy, forge
    bpy.ops.wm.read_factory_settings(use_empty=True)
    meshes = {}
    for f in files:
        bpy.ops.import_scene.gltf(filepath=os.path.join(out, f + ".glb"))
        for o in list(bpy.data.objects):
            if o.type == "MESH" and o.name not in meshes:
                me = meshes[re.sub(r"\.\d+$", "", o.name)] = o.data
                me.materials.clear()
                for col in me.color_attributes:              # Roblox takes the numbers as they are, Blender wants light
                    v = np.empty(len(col.data) * 4, np.float32); col.data.foreach_get("color", v); v = v.reshape(-1, 4)
                    v[:, :3] = np.where(v[:, :3] <= .04045, v[:, :3] / 12.92, ((v[:, :3] + .055) / 1.055) ** 2.4)
                    col.data.foreach_set("color", v.ravel()); col.name = "Col"
            bpy.data.objects.remove(o)
    sc = bpy.context.scene
    skins = {}

    def tinted(m):                                           # the colour of the part on top of the colour of the picture
        t = m.node_tree
        b = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED"); i = b.inputs["Base Color"]
        info = t.nodes.new("ShaderNodeObjectInfo"); mul = t.nodes.new("ShaderNodeMix"); mul.data_type, mul.blend_type = "RGBA", "MULTIPLY"; mul.inputs[0].default_value = 1
        ins = [q for q in mul.inputs if q.type == "RGBA"]
        t.links.new(i.links[0].from_socket, ins[0]); t.links.new(info.outputs["Color"], ins[1]); t.links.new(next(o for o in mul.outputs if o.type == "RGBA"), i)
        return m

    def plain(kind):
        if kind not in skins:
            m = skins[kind] = bpy.data.materials.new("Plain" + kind); m.use_nodes = True; t = m.node_tree
            b = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED"); info = t.nodes.new("ShaderNodeObjectInfo")
            t.links.new(info.outputs["Color"], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = .8
            if kind == "Neon":
                t.links.new(info.outputs["Color"], b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value = 4
            if kind == "Glass":
                b.inputs["Alpha"].default_value = .1; b.inputs["Roughness"].default_value = .1
                try:
                    m.surface_render_method = "BLENDED"
                except AttributeError:
                    pass
            if kind in ("Sky", "Moon"):
                pic = t.nodes.new("ShaderNodeTexImage"); pic.image = bpy.data.images.load(os.path.join(out, "archive_%s.png" % kind.lower())); co = t.nodes.new("ShaderNodeTexCoord")
                t.links.new(co.outputs["UV"], pic.inputs[0]); t.links.new(pic.outputs[0], b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value = 1.4
                t.links.new(pic.outputs[1], b.inputs["Alpha"]); b.inputs["Base Color"].default_value = (0, 0, 0, 1); [t.links.remove(k) for k in list(b.inputs["Base Color"].links)]
        return skins[kind]

    def leaves(f):                                           # cards with a picture that has holes
        sheet = "alpine" if f.startswith("TirolThings") else "timber"
        if "Leaf" + sheet not in skins:
            m = skins["Leaf" + sheet] = bpy.data.materials.new("Leaf" + sheet); m.use_nodes = True; t = m.node_tree
            b = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED"); info = t.nodes.new("ShaderNodeObjectInfo"); mul = t.nodes.new("ShaderNodeMix"); mul.data_type, mul.blend_type = "RGBA", "MULTIPLY"; mul.inputs[0].default_value = 1
            pic = t.nodes.new("ShaderNodeTexImage"); pic.image = bpy.data.images.load(os.path.join(out, sheet + "_leaf_color.png")); ins = [q for q in mul.inputs if q.type == "RGBA"]
            t.links.new(pic.outputs[0], ins[0]); t.links.new(info.outputs["Color"], ins[1]); t.links.new(next(o for o in mul.outputs if o.type == "RGBA"), b.inputs["Base Color"]); b.inputs["Roughness"].default_value = .8
            cut = t.nodes.new("ShaderNodeMath"); cut.operation = "GREATER_THAN"; cut.inputs[1].default_value = .4; t.links.new(pic.outputs[1], cut.inputs[0]); t.links.new(cut.outputs[0], b.inputs["Alpha"])
        return skins["Leaf" + sheet]

    def basic(kind):
        if kind == "Ball":
            bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, radius=.5)
        elif kind == "Cylinder":
            bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=.5, depth=1, rotation=(0, math.pi / 2, 0)); bpy.ops.object.transform_apply(rotation=True)
        else:
            bpy.ops.mesh.primitive_cube_add(size=1)
        o = bpy.context.object; me = o.data; bpy.data.objects.remove(o)
        if kind == "Wedge":                                  # high at the back (+Z of Roblox = +y here)
            for v in me.vertices:
                if v.co.z > 0 and v.co.y < 0:
                    v.co.z = -.5
        return me
    shapes = {k: basic(k) for k in ("Block", "Ball", "Cylinder", "Wedge")}
    placed, lamps = [], []
    dress = {}
    for p in root.all():
        if not p.IsA("BasePart"):
            continue
        for g in p.kids:
            if g.IsA("Light") and g.Enabled:
                lamps.append((p, g))
        if p.Transparency >= .97 and p.Name != "Moon" and not p.props.get("Gui"):
            continue
        c = (*linear(p.Color), 1)
        if p.ClassName == "MeshPart":
            f, n, size, mid = p.Mesh
            kind = n.split("_")[1].rstrip("abcdefghijklmnopqrstuvwxyz") if False else re.match(r"(?:Foot)?([A-Za-z]+)\d?", n.split("_")[1]).group(1)
            neon = str(p.Material).endswith("Neon"); bare = not p.MaterialVariant and not neon
            me = meshes[n]
            if n.endswith("_Leaf") and os.path.exists(os.path.join(out, ("alpine" if f.startswith("TirolThings") else "timber") + "_leaf_color.png")):
                if not me.materials:
                    me.materials.append(leaves(f))
            elif bare:
                me = dress.setdefault(n, me.copy()); me.materials.clear(); me.materials.append(plain("Glass" if p.Transparency > .3 else "Smooth"))
            elif not me.materials:
                k = "Glow" if neon else kind
                if k not in skins:
                    skins[k] = tinted(forge.look_of(k, out)) if k != "Glow" else forge.look_of("Glow", out)
                me.materials.append(skins[k])
            o = bpy.data.objects.new(p.Name, me)
            s = np.where(size.a > 1e-6, p.Size.a / np.maximum(size.a, 1e-6), 1)
            o.matrix_world = place(p.CFrame, s, mid.a)
        else:
            shape = "Wedge" if p.ClassName == "WedgePart" else str(p.props.get("Shape", "Block")).rsplit(".", 1)[-1]
            me = shapes.get(shape, shapes["Block"])
            mat = str(p.Material).rsplit(".", 1)[-1]
            kind = "Moon" if p.Name == "Moon" else "Sky" if p.Name == "Night" else "Neon" if mat == "Neon" else "Glass" if p.Transparency > .3 else "Smooth"
            key = shape + kind
            if key not in dress:
                dress[key] = me.copy(); dress[key].materials.clear(); dress[key].materials.append(plain(kind))
            o = bpy.data.objects.new(p.Name, dress[key])
            o.matrix_world = place(p.CFrame, p.Size.a)
            if kind in ("Moon", "Sky"):                      # only the front (-Z) is painted: a plane
                q = bpy.data.meshes.get("Front" + kind)
                if q is None:
                    q = bpy.data.meshes.new("Front" + kind)
                    r = [(-.5, .5, -.5), (.5, .5, -.5), (.5, -.5, -.5), (-.5, -.5, -.5)]      # seen from -Z: +x is on the left
                    q.from_pydata([tuple(B @ np.array(v)) for v in r], [], [(0, 1, 2, 3)]); uv = q.uv_layers.new()
                    for i, w in enumerate(((1, 1), (0, 1), (0, 0), (1, 0))):
                        uv.data[i].uv = w
                    q.materials.append(plain(kind))
                o.data = q
        o.color = c
        sc.collection.objects.link(o)
        placed.append((o, p))
    print("STAGE", len(placed), "things to see,", len(lamps), "lights")
    return placed, lamps


def light_up(lamps, kind):
    import bpy
    from mathutils import Vector
    sc = bpy.context.scene
    for o in [o for o in sc.objects if o.type == "LIGHT"]:
        bpy.data.objects.remove(o)
    if sc.world is None:
        sc.world = bpy.data.worlds.new("W"); sc.world.use_nodes = True
    bg = next(n for n in sc.world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value, bg.inputs[1].default_value = ((.8, .84, .9, 1), 1.5) if kind == "day" else ((.010, .011, .016, 1), 1.0)
    if kind == "day":
        return
    for p, g in lamps:
        kind2 = {"PointLight": "POINT", "SpotLight": "SPOT", "SurfaceLight": "SPOT"}[g.ClassName]
        d = bpy.data.lights.new("L", kind2)
        d.energy, d.color = 2.4 * g.Brightness * g.Range ** 2, linear(g.Color)
        d.shadow_soft_size = .4
        d.use_shadow = bool(g.Shadows)
        d.use_custom_distance, d.cutoff_distance = True, g.Range
        o = bpy.data.objects.new("L", d)
        cf = p.CFrame
        if kind2 == "SPOT":
            d.spot_size, d.spot_blend = math.radians(min(g.Angle, 170)), .35
            face = str(g.props.get("Face", "Front")).rsplit(".", 1)[-1]
            way = {"Front": (0, 0, -1), "Back": (0, 0, 1), "Top": (0, 1, 0), "Bottom": (0, -1, 0), "Left": (-1, 0, 0), "Right": (1, 0, 0)}[face]
            o.rotation_euler = Vector(B @ cf.R @ np.array(way, float)).to_track_quat("-Z", "Y").to_euler()
        o.location = B @ cf.p
        sc.collection.objects.link(o)


def shoot(out, name, shots, lamps, size=(960, 540)):
    import bpy
    from mathutils import Vector
    sc = bpy.context.scene
    try:
        sc.render.engine = "BLENDER_EEVEE"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    sc.eevee.taa_render_samples = 16
    sc.view_settings.view_transform = "Standard"
    sc.render.resolution_x, sc.render.resolution_y = size
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
    cam.data.sensor_fit, cam.data.clip_end, cam.data.clip_start = "VERTICAL", 2000, .1
    import kit
    pics = []
    for s in shots:
        n, way, *more = s.split(":")
        a, b = [np.array([float(v) for v in q.split(",")]) for q in way.split(">")]
        light_up(lamps, more[1] if len(more) > 1 else "day")
        cam.data.angle = math.radians(float(more[0]) if more and more[0] else 70)
        cam.data.clip_start = float(more[2]) if len(more) > 2 else .1
        cam.location = B @ a
        cam.rotation_euler = Vector(B @ (b - a)).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = os.path.join(out, "%s_%s.png" % (name, n))
        bpy.ops.render.render(write_still=True)
        pics.append(kit.load(sc.render.filepath)[:, :, :3])
    if len(pics) % 2:
        pics.append(np.zeros_like(pics[0]))
    kit.save(os.path.join(out, name + "_sheet.png"), np.concatenate([np.concatenate(pics[i:i + 2], 1) for i in range(0, len(pics), 2)], 0))
    print("STAGE pictures", len(shots), "in", name + "_sheet.png, two in a row")


def check(placed, near=.018, least=.12):
    """Faces of two different things that look the same way in the same place."""
    from mathutils import Vector
    from mathutils.bvhtree import BVHTree
    P, F, W, n = [], [], [], 0
    for k, (o, p) in enumerate(placed):
        if p.Name in ("Night", "Moon"):
            continue
        me = o.data; me.calc_loop_triangles()
        v = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", v); v = v.reshape(-1, 3)
        m = np.array(o.matrix_world); v = v @ m[:3, :3].T + m[:3, 3]
        t = np.empty(len(me.loop_triangles) * 3, np.int32); me.loop_triangles.foreach_get("vertices", t); t = t.reshape(-1, 3)
        if np.linalg.det(m[:3, :3]) < 0:
            t = t[:, ::-1]
        P.append(v); F.append(t + n); W.append(np.full(len(t), k)); n += len(v)
    P, F, W = np.concatenate(P), np.concatenate(F), np.concatenate(W)
    A = P[F]; N = np.cross(A[:, 1] - A[:, 0], A[:, 2] - A[:, 0]); area = np.linalg.norm(N, axis=1) / 2
    ok = area > .002; F, W, A, N, area = F[ok], W[ok], A[ok], N[ok] / (2 * area[ok][:, None]), area[ok]
    unit = [p.attr.get("Unit") or "p%d" % i for i, (o, p) in enumerate(placed)]
    print("STAGE", len(F), "triangles to compare")
    tree = BVHTree.FromPolygons([tuple(q) for q in P.tolist()], F.tolist())
    r = np.random.default_rng(1); spots = {}
    up = np.array([0, 0, 1.0])                               # undersides on the ground are never seen
    for i in range(len(F)):
        for _ in range(min(60, max(1, int(area[i] / .3 + r.random())))):
            u, v = r.random(2)
            if u + v > 1:
                u, v = 1 - u, 1 - v
            q = A[i, 0] + (A[i, 1] - A[i, 0]) * u + (A[i, 2] - A[i, 0]) * v
            for co, no, j, d in tree.find_nearest_range(Vector(q), near):
                if unit[W[j]] == unit[W[i]] or N[i] @ up < -.99 and q @ up < .1 or N[i] @ N[j] < .9995:
                    continue
                e = [A[j, (c + 1) % 3] - A[j, c] for c in range(3)]
                if min(np.cross(e[c], q - A[j, c]) @ N[j] / (np.linalg.norm(e[c]) + 1e-9) for c in range(3)) < .012:
                    continue
                a, b = sorted((placed[W[i]][1].Name, placed[W[j]][1].Name))
                key = (a, b, tuple(np.round(q / 6).astype(int)))
                spots.setdefault(key, [0, q, N[i]]); spots[key][0] += area[i] / max(1, min(60, int(area[i] / .3))) / 2
                break
    n = 0
    for (a, b, _), (s, q, no) in sorted(spots.items(), key=lambda k: -k[1][0]):
        if s > least:
            n += 1; q, no = B.T @ q, B.T @ no
            if n <= 60:
                print("SAME PLACE  %-14s %-14s %6.1f sq at (%.1f, %.1f, %.1f) facing (%.1f, %.1f, %.1f)" % (a, b, s, *q, *no))
    print("STAGE", n, "places where faces lie in each other")


def clash(placed, least=.25):
    """Things that stick into each other: every loose piece of every mesh as a box, then how deep the boxes of two different things are in each other."""
    from boxes import axes, sat
    C, H, X, W, seen = [], [], [], [], {}
    for k, (o, p) in enumerate(placed):
        if p.Name in ("Night", "Moon"):
            continue
        me = o.data
        if me.name not in seen:
            n = len(me.vertices); v = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", v); v = v.reshape(-1, 3)
            e = np.empty(len(me.edges) * 2, np.int32); me.edges.foreach_get("vertices", e); e = e.reshape(-1, 2)
            _, same = np.unique(np.round(v, 3), axis=0, return_inverse=True); same = same.reshape(-1)
            root = np.arange(same.max() + 1)
            a, b = same[e[:, 0]], same[e[:, 1]]
            while True:                                       # the pieces that hang together
                low = np.minimum(root[a], root[b]); was = root.copy()
                np.minimum.at(root, a, low); np.minimum.at(root, b, low); root = root[root]
                if (root == was).all():
                    break
            lab = root[same]; order = np.argsort(lab, kind="stable"); cut = np.flatnonzero(np.diff(lab[order])) + 1
            seen[me.name] = [v[i] for i in np.split(order, cut) if len(i) >= 4]
        m = np.array(o.matrix_world)
        for q in seen[me.name]:
            q = q @ m[:3, :3].T + m[:3, 3]
            if np.ptp(q, axis=0).max() < .5:
                continue
            b = axes(np.asarray(q[:: max(1, len(q) // 400)], float))
            if b is not None and b[2].min() > .02:
                C.append(b[0]); X.append(b[1]); H.append(b[2]); W.append(k)
    C, X, H, W = np.array(C), np.array(X), np.array(H), np.array(W)
    R = np.einsum("nij,ni->nj", np.abs(X), H); lo, hi = C - R, C + R
    unit = [p.attr.get("Unit") or "p%d" % i for i, (o, p) in enumerate(placed)]
    order = np.argsort(lo[:, 0]); L = lo[order, 0]; found = {}
    for a, i in enumerate(order):
        j = order[a + 1:np.searchsorted(L, hi[i, 0])]
        j = j[(lo[j] < hi[i]).all(1) & (hi[j] > lo[i]).all(1)]
        j = j[[unit[W[q]] != unit[W[i]] for q in j]] if len(j) else j
        if not len(j):
            continue
        d = sat(np.repeat(C[i][None], len(j), 0), np.repeat(X[i][None], len(j), 0), np.repeat(H[i][None], len(j), 0), C[j], X[j], H[j])
        for q, deep in zip(j, d):
            if deep > least:
                f = tuple(sorted((unit[W[i]], unit[W[q]]), key=str)); mid = (np.maximum(lo[i], lo[q]) + np.minimum(hi[i], hi[q])) / 2
                if deep > found.get(f, [0])[0]:
                    found[f] = [float(deep), W[i], W[q], B.T @ mid]
    from mathutils.bvhtree import BVHTree
    trees = {}

    def tree(k):                                              # the real faces of one part, in the world
        if k not in trees:
            o = placed[k][0]; me = o.data; me.calc_loop_triangles(); m = np.array(o.matrix_world)
            v = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get("co", v); v = v.reshape(-1, 3) @ m[:3, :3].T + m[:3, 3]
            t = np.empty(len(me.loop_triangles) * 3, np.int32); me.loop_triangles.foreach_get("vertices", t); t = t.reshape(-1, 3)
            trees[k] = BVHTree.FromPolygons([tuple(q) for q in v.tolist()], t.tolist()), v[t]
        return trees[k]
    big = {}                                                  # a hollow house is one box from outside: there the walls count, not the box
    for k, h in zip(W, H):
        big[k] = max(big.get(k, 0), h.min())
    members = {}
    for k in range(len(placed)):
        members.setdefault(unit[k], []).append(k)
    shell = {u for u, l in members.items() if max(big.get(k, 0) for k in l) > 3.2}
    def through(house, thing, by=None):                        # how far a thing reaches through the walls of a house, if it is moved by so much
        worst = None
        for a in members[house]:
            for b in members[thing]:
                V0 = tree(b)[1] + (0 if by is None else by)
                if by is None:
                    tb = tree(b)[0]
                else:
                    tb = BVHTree.FromPolygons([tuple(q) for q in V0.reshape(-1, 3).tolist()], np.arange(len(V0) * 3).reshape(-1, 3).tolist())
                hits = tree(a)[0].overlap(tb)
                if not hits:
                    continue
                T3 = tree(a)[1][[q[0] for q in hits]]; nn = np.cross(T3[:, 1] - T3[:, 0], T3[:, 2] - T3[:, 0]); nn /= np.linalg.norm(nn, axis=1)[:, None] + 1e-9
                wall = np.abs(nn[:, 2]) < .5
                if not wall.any():
                    continue
                V = V0[[q[1] for q in hits]][wall].reshape(-1, 3); T3, nn = T3[wall], nn[wall]
                w = np.repeat(np.arange(len(T3)), 3); d = np.einsum("ni,ni->n", V - T3[w, 0], nn[w])
                e = np.minimum(-d.reshape(-1, 3).min(1), d.reshape(-1, 3).max(1)); q = int(np.argmax(e))
                if worst is None or e[q] > worst[0]:
                    worst = [float(e[q]), a, b, B.T @ T3[q].mean(0)]
        return worst
    ways = {}
    for f in [f for f in found if f[0] in shell or f[1] in shell]:
        house, thing = (f[0], f[1]) if f[0] in shell else (f[1], f[0])
        worst = through(house, thing)
        if worst is None or worst[0] < least:
            del found[f]
        else:
            found[f] = worst
            hn, tn = (placed[members[u][0]][1].Name.split("_")[0] for u in (house, thing))
            if (hn, tn) not in ways and thing not in shell:     # the shortest way out, in the measure of the house
                M = placed[members[house][0]][1].CFrame.R; ways[hn, tn] = "no way out"
                for r in (.2, .4, .6, .8, 1, 1.3, 1.6, 2, 2.5):
                    got = min(((through(house, thing, B @ (M @ np.array([np.cos(g) * r, 0, np.sin(g) * r]))) or [0])[0], k, g) for k, g in enumerate(np.arange(8) * np.pi / 4))
                    if got[0] < .12:
                        ways[hn, tn] = "%+.1f, %+.1f" % (np.cos(got[2]) * r, np.sin(got[2]) * r); break
    for (a, b), w in ways.items():
        print("WAY %-14s in %-12s move by %s" % (b, a, w))
    kinds = {}
    for deep, i, j, at in found.values():
        k = tuple(sorted((placed[i][1].Name.split("_")[0], placed[j][1].Name.split("_")[0]))); kinds.setdefault(k, []).append((deep, at))
    print("CLASH", len(C), "pieces,", len(found), "pairs deeper than", least, "in", len(kinds), "kinds")
    for (a, b), l in sorted(kinds.items(), key=lambda q: -max(z[0] for z in q[1])):
        l.sort(key=lambda z: -z[0])
        print("CLASH %-16s %-16s %3dx  %s" % (a, b, len(l), "  ".join("%.2f at (%.0f, %.0f, %.0f)" % (d, *q) for d, q in l[:4])))


if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]
    out, builder, kit = a[0], a[1], a[2]
    shelf, files = kit.split("="); files = files.split(",")
    names, require, folder = world(out, {shelf: files})
    print("STAGE", luau.one(require(folder.FindFirstChild(builder))()))
    root = names["workspace"]
    placed, lamps = stage(root, out, files)
    if "check" in a:
        check(placed)
    shots = [s for s in a[3:] if ">" in s]
    if shots:
        shoot(out, builder, shots, lamps)
