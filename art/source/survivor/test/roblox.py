"""The Roblox maths and the few Instances a calculating module needs, for luau.py"""
import math, random, base64, struct
from luau import Tab, Multi, STR, fmt, it
class V3:
    __slots__ = ('X', 'Y', 'Z')
    def __init__(s, x=0, y=0, z=0): s.X = x or 0; s.Y = y or 0; s.Z = z or 0
    def __add__(a, b): return V3(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
    def __sub__(a, b): return V3(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
    def __mul__(a, b): return V3(a.X * b.X, a.Y * b.Y, a.Z * b.Z) if type(b) is V3 else V3(a.X * b, a.Y * b, a.Z * b)
    __rmul__ = __mul__
    def __truediv__(a, b): return V3(a.X / b.X, a.Y / b.Y, a.Z / b.Z) if type(b) is V3 else V3(a.X / b, a.Y / b, a.Z / b)
    def __neg__(a): return V3(-a.X, -a.Y, -a.Z)
    def __eq__(a, b): return type(b) is V3 and (a.X, a.Y, a.Z) == (b.X, b.Y, b.Z)
    def __hash__(a): return hash((a.X, a.Y, a.Z))
    def __repr__(a): return f'({a.X:.3f}, {a.Y:.3f}, {a.Z:.3f})'
    @property
    def Magnitude(a): return math.sqrt(a.X * a.X + a.Y * a.Y + a.Z * a.Z)
    @property
    def Unit(a):
        m = a.Magnitude
        return V3(a.X / m, a.Y / m, a.Z / m) if m else V3(math.nan, math.nan, math.nan)
    def Dot(a, b): return a.X * b.X + a.Y * b.Y + a.Z * b.Z
    def Cross(a, b): return V3(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X)
    def Lerp(a, b, k): return a + (b - a) * k
class CF:
    __slots__ = ('p', 'm')
    def __init__(s, p=None, m=(1, 0, 0, 0, 1, 0, 0, 0, 1)): s.p = p or V3(); s.m = m
    def __mul__(a, b):
        A = a.m
        if type(b) is V3: return V3(A[0] * b.X + A[1] * b.Y + A[2] * b.Z, A[3] * b.X + A[4] * b.Y + A[5] * b.Z, A[6] * b.X + A[7] * b.Y + A[8] * b.Z) + a.p
        B = b.m
        return CF(a * b.p, tuple(A[r] * B[c] + A[r + 1] * B[c + 3] + A[r + 2] * B[c + 6] for r in (0, 3, 6) for c in (0, 1, 2)))
    def __add__(a, v): return CF(a.p + v, a.m)
    def __sub__(a, v): return CF(a.p - v, a.m)
    def __eq__(a, b): return type(b) is CF and a.p == b.p and a.m == b.m
    __hash__ = None
    X = property(lambda s: s.p.X); Y = property(lambda s: s.p.Y); Z = property(lambda s: s.p.Z)
    Position = property(lambda s: s.p); Rotation = property(lambda s: CF(V3(), s.m))
    RightVector = XVector = property(lambda s: V3(s.m[0], s.m[3], s.m[6])); UpVector = YVector = property(lambda s: V3(s.m[1], s.m[4], s.m[7]))
    ZVector = property(lambda s: V3(s.m[2], s.m[5], s.m[8])); LookVector = property(lambda s: V3(-s.m[2], -s.m[5], -s.m[8]))
    def turn(s, v): m = s.m; return V3(m[0] * v.X + m[1] * v.Y + m[2] * v.Z, m[3] * v.X + m[4] * v.Y + m[5] * v.Z, m[6] * v.X + m[7] * v.Y + m[8] * v.Z)
    def back(s, v): m = s.m; return V3(m[0] * v.X + m[3] * v.Y + m[6] * v.Z, m[1] * v.X + m[4] * v.Y + m[7] * v.Z, m[2] * v.X + m[5] * v.Y + m[8] * v.Z)
    def Inverse(s): m = s.m; return CF(-s.back(s.p), (m[0], m[3], m[6], m[1], m[4], m[7], m[2], m[5], m[8]))
    def ToWorldSpace(a, b): return a * b
    def ToObjectSpace(a, b): return a.Inverse() * b
    def PointToWorldSpace(a, v): return a * v
    def PointToObjectSpace(a, v): return a.back(v - a.p)
    def VectorToWorldSpace(a, v): return a.turn(v)
    def VectorToObjectSpace(a, v): return a.back(v)
    def axis(s):
        m = s.m; c = max(-1, min(1, (m[0] + m[4] + m[8] - 1) / 2)); v = V3(m[7] - m[5], m[2] - m[6], m[3] - m[1]); n = v.Magnitude
        a = math.atan2(n / 2, c)
        if a < 1e-7: return V3(1, 0, 0), 0
        if n > 1e-5: return v / n, a
        x, y, z = (math.sqrt(max(0, (m[i] + 1) / 2)) for i in (0, 4, 8))
        if x >= y and x >= z: y = math.copysign(y, m[1]); z = math.copysign(z, m[2])
        elif y >= z: x = math.copysign(x, m[1]); z = math.copysign(z, m[5])
        else: x = math.copysign(x, m[2]); y = math.copysign(y, m[5])
        return V3(x, y, z).Unit, a
    def ToAxisAngle(s): return Multi(s.axis())
    def Lerp(a, b, k):
        ax, an = (a.Rotation.Inverse() * b.Rotation).axis()
        r = a.Rotation * about(ax, an * k)
        return CF(a.p.Lerp(b.p, k), r.m)
def about(v, a, *_):
    v = v.Unit; c, s = math.cos(a), math.sin(a); t = 1 - c; x, y, z = v.X, v.Y, v.Z
    return CF(None, (t * x * x + c, t * x * y - s * z, t * x * z + s * y, t * x * y + s * z, t * y * y + c, t * y * z - s * x, t * x * z - s * y, t * y * z + s * x, t * z * z + c))
def angles(x=0, y=0, z=0, *_): return about(V3(1, 0, 0), x) * about(V3(0, 1, 0), y) * about(V3(0, 0, 1), z)
def cols(p, x, y, z=None, *_):
    z = z or x.Cross(y)
    return CF(p, (x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z))
def along(p, d, up=None, *_):
    z = -d.Unit; x = (up or V3(0, 1, 0)).Cross(z); x = x.Unit if x.Magnitude > 1e-6 else V3(1, 0, 0)
    return cols(p, x, z.Cross(x), z)
def cfnew(*a):
    if not a or a[0] is None: return CF()
    if type(a[0]) is V3: return CF(a[0]) if len(a) < 2 or a[1] is None else along(a[0], a[1] - a[0])
    return CF(V3(*a[:3])) if len(a) < 12 else CF(V3(*a[:3]), tuple(a[3:12]))
class Stub:  # anything else of Roblox: whatever you ask it for, it is there and does nothing
    def __init__(s, n='?'): s.__dict__['_n'] = n
    def __getattr__(s, k):
        if k.startswith('__'): raise AttributeError(k)
        return Stub(s._n + '.' + k)
    def __call__(s, *a): return Stub(s._n + '()')
    def __repr__(s): return s._n
    def __eq__(a, b): return isinstance(b, Stub) and a._n == b._n
    def __hash__(s): return hash(s._n)
    for _o in ('add', 'sub', 'mul', 'truediv', 'radd', 'rmul', 'neg'): exec(f'def __{_o}__(s, *a): return s')
class Inst:
    def __init__(s, cls, name='', parent=None, **p):
        s.ClassName = cls; s.Name = name or cls; s.kids = []; s.at = {}; s.Parent = parent
        if parent: parent.kids.append(s)
        for k, v in p.items(): setattr(s, k, v)
    def IsA(s, c, *_): return c == s.ClassName or c in getattr(s, 'isa', ())
    def GetChildren(s, *_): return Tab(enumerate(s.kids, 1))
    def GetDescendants(s, *_):
        o = []
        def w(x):
            for k in x.kids: o.append(k); w(k)
        w(s); return Tab(enumerate(o, 1))
    def FindFirstChild(s, n, *_): return next((k for k in s.kids if k.Name == n), None)
    def FindFirstChildOfClass(s, n, *_): return next((k for k in s.kids if k.ClassName == n), None)
    FindFirstChildWhichIsA = FindFirstChildOfClass
    WaitForChild = FindFirstChild
    def GetAttribute(s, n, *_): return s.at.get(n)
    def SetAttribute(s, n, v=None, *_): s.at.pop(n, None) if v is None else s.at.__setitem__(n, v)
    def __getattr__(s, k):
        for c in s.__dict__.get('kids', ()):
            if c.Name == k: return c
        raise AttributeError(f'{k} is not a member of {s.__dict__.get("Name")}')
class Box:
    def __init__(s, size, cf): s.size = size; s.cf = cf if type(cf) is CF else CF(cf); s.inv = s.cf.Inverse()
class World(Inst):
    def __init__(s): super().__init__('Workspace', 'Workspace'); s.boxes = []; s.rays = 0
    def Raycast(s, o, d, *_):
        s.rays += 1; best = None
        for b in s.boxes:
            p, q = b.inv * o, b.inv.turn(d); lo, hi, ax, sg = 0.0, 1.0, None, 1; ok = True
            for i, (pp, qq, h) in enumerate(((p.X, q.X, b.size.X / 2), (p.Y, q.Y, b.size.Y / 2), (p.Z, q.Z, b.size.Z / 2))):
                if abs(qq) < 1e-12:
                    if abs(pp) > h: ok = False; break
                    continue
                t1, t2 = (-h - pp) / qq, (h - pp) / qq; sgn = -1
                if t1 > t2: t1, t2, sgn = t2, t1, 1
                if t1 > lo: lo, ax, sg = t1, i, sgn
                hi = min(hi, t2)
                if lo > hi: ok = False; break
            if ok and ax is not None and (best is None or lo < best[0]): best = (lo, b, ax, sg)  # a ray that begins inside sees nothing, like in Roblox
        if not best: return None
        t, b, ax, sg = best; n = b.cf.turn(V3(*[sg if i == ax else 0 for i in range(3)]))
        return Tab(Position=o + d * t, Normal=n, Distance=d.Magnitude * t, Instance=b)
class Clock: now = 100.0
class Rng:
    def __init__(s, seed=7): s.r = random.Random(seed)
    def NextNumber(s, a=0, b=1, *_): return s.r.uniform(a, b)
    def NextInteger(s, a, b, *_): return s.r.randint(int(a), int(b))
class NS:
    def __init__(s, **k): s.__dict__.update(k)
def rnd(a=None, b=None, *_): return random.random() if a is None else random.randint(1, int(a)) if b is None else random.randint(int(a), int(b))
def base(world, services):
    G = {}
    G['Vector3'] = NS(new=lambda x=0, y=0, z=0, *_: V3(x, y, z), zero=V3(), one=V3(1, 1, 1), xAxis=V3(1, 0, 0), yAxis=V3(0, 1, 0), zAxis=V3(0, 0, 1))
    G['CFrame'] = NS(new=cfnew, identity=CF(), Angles=angles, fromAxisAngle=about, fromMatrix=cols, lookAlong=along, lookAt=lambda a, b, u=None, *_: along(a, b - a, u))
    G['math'] = NS(pi=math.pi, huge=math.inf, sin=math.sin, cos=math.cos, tan=math.tan, rad=math.radians, deg=math.degrees, exp=math.exp, sqrt=lambda x: math.sqrt(x) if x >= 0 else math.nan, abs=abs, floor=math.floor, ceil=math.ceil,
        min=min, max=max, clamp=lambda x, a, b: min(max(x, a), b), atan2=math.atan2, acos=lambda x: math.acos(x) if -1 <= x <= 1 else math.nan, asin=math.asin, sign=lambda x: (x > 0) - (x < 0), random=rnd, round=lambda x: math.floor(x + .5), noise=lambda *a: 0, log=math.log, map=lambda x, a, b, c, d: c + (x - a) * (d - c) / (b - a))
    G['table'] = NS(create=lambda n=0, v=None, *_: Tab({i: v for i in range(1, int(n) + 1)}) if v is not None else Tab(), clone=lambda t, *_: Tab(t), clear=lambda t, *_: t.clear(), freeze=lambda t, *_: t,
        insert=lambda t, a, b=None, *_: t.__setitem__(len(t) + 1, a), concat=lambda t, s='', *_: s.join(fmt(v) for _, v in it(t)), find=lambda t, v, *_: next((k for k, x in it(t) if x == v), None))
    G['string'] = STR
    G['buffer'] = NS(fromstring=lambda s, *_: s, readi16=lambda b, at, *_: struct.unpack_from('<h', b, int(at))[0], len=len)
    G['os'] = NS(clock=lambda *_: Clock.now); G['task'] = Stub('task'); G['workspace'] = world
    G['Random'] = NS(new=lambda *a: Rng()); G['RaycastParams'] = NS(new=lambda *_: Tab()); G['next'] = lambda t, k=None, *_: next(iter(t), None)
    G['pairs'] = G['ipairs'] = lambda t, *_: t; G['type'] = G['typeof'] = lambda x, *_: 'table' if type(x) is Tab else 'nil' if x is None else 'number' if type(x) in (int, float) else type(x).__name__
    G['setmetatable'] = lambda t, m=None, *_: t  # only weak tables here
    G['print'] = G['warn'] = lambda *a: print(*map(fmt, a)); G['tostring'] = lambda v, *_: fmt(v); G['tonumber'] = lambda v, *_: float(v)
    services.setdefault('EncodingService', NS(Base64Decode=lambda s, *_: base64.b64decode(s)))
    G['game'] = NS(GetService=lambda n, *_: services.get(n) or Stub(n))
    for n in ('Enum', 'Color3', 'UDim2', 'UDim', 'Vector2', 'NumberRange', 'NumberSequence', 'ColorSequence', 'Instance', 'NumberSequenceKeypoint', 'ColorSequenceKeypoint', 'Font', 'TweenInfo', 'BrickColor', 'Rect'): G[n] = Stub(n)
    return G
