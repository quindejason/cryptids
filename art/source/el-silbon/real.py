"""El Silbón moved by the game's own scripts, outside Studio: Client/Motion, Client/Sack, Client/Heft and Cinema/Hands are read from scripts/ and run as they are
(../survivor/test/luau.py turns Luau into Python). So what is measured and drawn here is what the game does, not a second set of sums that has to be kept the same.
  as a module:  g = Game(); b = Body(g); b.play(list, each)        list = as in DevTools/SackAudit, each(t, D, name) in every picture. D = where every part and bone is, from the root part
                v = Own(g, b); v.step(dt, state)                    his own view: the arms, the hat and the sack as Cinema/Hands puts them, and the camera
The pictures and the numbers: sack_look.py. Needs Blender's Python (rig.py), or a skeleton saved by it."""
import copy, math, os, random, re, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
TEST = os.path.join(HERE, "..", "survivor", "test")
sys.path[:0] = [HERE, os.path.join(HERE, "..", "tools")]
import importlib.util


def _load(name, path):                                      # ../tools has a luau.py of its own
    s = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(s)
    sys.modules[name] = m
    s.loader.exec_module(m)
    return m


_was = sys.modules.pop("luau", None)
L = _load("luau", os.path.join(TEST, "luau.py"))
X = _load("silbon_roblox", os.path.join(TEST, "roblox.py"))
sys.modules.pop("luau")
if _was:
    sys.modules["luau"] = _was
V3, CF, Tab, Multi, Inst, Box = X.V3, X.CF, L.Tab, L.Multi, X.Inst, X.Box
SCRIPTS = os.path.abspath(os.path.join(HERE, "../../../scripts/ReplicatedStorage")).replace("\\", "/")
G0 = 6.05                                                   # from the ground to the root part
PARTS = [("Root", "LowerTorso", "HumanoidRootPart"), ("Waist", "UpperTorso", "LowerTorso"), ("Neck", "Head", "UpperTorso")]
for _s in ("Left", "Right"):
    PARTS += [(_s + "Hip", _s + "UpperLeg", "LowerTorso"), (_s + "Knee", _s + "LowerLeg", _s + "UpperLeg"), (_s + "Ankle", _s + "Foot", _s + "LowerLeg"),
              (_s + "Shoulder", _s + "UpperArm", "UpperTorso"), (_s + "Elbow", _s + "LowerArm", _s + "UpperArm"), (_s + "Wrist", _s + "Hand", _s + "LowerArm")]


def between(a, b, *_):
    a, b = a.Unit, b.Unit
    v, c = a.Cross(b), a.Dot(b)
    if c < -.999999:
        x = V3(1, 0, 0) if abs(a.X) < .8 else V3(0, 1, 0)
        return X.about(a.Cross(x), math.pi)
    k = 1 / (1 + c)
    return CF(None, (v.X * v.X * k + c, v.X * v.Y * k - v.Z, v.X * v.Z * k + v.Y, v.X * v.Y * k + v.Z, v.Y * v.Y * k + c, v.Y * v.Z * k - v.X, v.X * v.Z * k - v.Y, v.Y * v.Z * k + v.X, v.Z * v.Z * k + c))


def ortho(s, *_):
    x = s.XVector.Unit
    y = s.YVector
    y = (y - x * x.Dot(y)).Unit
    return X.cols(s.p, x, y, x.Cross(y))


def orient(s, *_):                                          # CFrame:ToOrientation(): y, then x, then z
    m = s.m
    return Multi((math.asin(max(-1, min(1, -m[5]))), math.atan2(m[2], m[8]), math.atan2(m[3], m[4])))


CF.Orthonormalize, CF.ToOrientation = ortho, orient


class Mod:
    """A script or a folder of scripts, from the disk."""
    def __init__(s, path): s.__dict__["path"] = path
    Name = property(lambda s: s.path.rsplit("/", 1)[1])
    Parent = property(lambda s: Mod(s.path.rsplit("/", 1)[0]))
    def __getattr__(s, k): return s.FindFirstChild(k)
    def FindFirstChild(s, k, *_):
        p = s.path + "/" + k
        return Mod(p) if os.path.exists(p) or os.path.exists(p + ".luau") else None
    WaitForChild = FindFirstChild
    def GetChildren(s, *_): return Tab(enumerate((Mod(s.path + "/" + f[:-5]) for f in sorted(os.listdir(s.path)) if f.endswith(".luau")), 1))


class Thing(Inst):
    """A part, a bone, a joint, that can be copied and taken away."""
    Position = property(lambda s: s.CFrame.p)
    def GetAttributes(s): return s.at
    def GetScale(s, *_): return 1
    def Destroy(s, *_):
        p = s.__dict__.get("Parent")
        if p is not None and s in p.kids:
            p.kids.remove(s)
        s.Parent = None
    def Clone(s, *_):
        up, s.Parent = s.Parent, None
        c = copy.deepcopy(s)
        s.Parent = up
        return c
    def __deepcopy__(s, memo):
        c = object.__new__(type(s))
        memo[id(s)] = c
        for k, v in s.__dict__.items():
            c.__dict__[k] = copy.deepcopy(v, memo) if isinstance(v, (Inst, list, dict)) else v
        return c
    def __eq__(a, b): return a is b
    __hash__ = object.__hash__
    def FindFirstChildWhichIsA(s, n, deep=False, *_):
        return next((k for _, k in L.it(s.GetDescendants() if deep else s.GetChildren()) if k.IsA(n)), None)
    def FindFirstChild(s, n, deep=False, *_):
        return next((k for _, k in L.it(s.GetDescendants() if deep else s.GetChildren()) if k.Name == n), None)


def setmeta(t, m, *_):
    for k, v in m.items():
        if k != "__index":
            t.setdefault(k, v)
    return t


class Game:
    def __init__(s, scripts=SCRIPTS):
        random.seed(5)
        s.scripts, s.mods = scripts, {}
        s.world = X.World()
        s.world.CurrentCamera = Thing("Camera", "Camera")
        s.world.Gravity = 196.2
        s.world.Spherecast = lambda *_: None
        s.world.GetServerTimeNow = lambda *_: 0.
        s.world.Blockcast = lambda *_: None
        s.world.boxes.append(Box(V3(4000, 4, 4000), V3(0, -2, 0)))
        s.G = X.base(s.world, {"ReplicatedStorage": Thing("Folder", "ReplicatedStorage")})
        s.G["CFrame"].fromRotationBetweenVectors, s.G["setmetatable"], s.G["script"] = between, setmeta, None
        s.G["math"].tanh, s.G["math"].atan, s.G["math"].fmod = math.tanh, math.atan, math.fmod
        for n in ("Client", "Shared", "Cinema"):
            setattr(s.G["game"].GetService("ReplicatedStorage"), n, Mod(scripts + "/" + n))
        s.G["ipairs"] = lambda t, *_: [(i, t[i]) for i in range(1, L.ln(t) + 1)]
        s.G["Instance"] = X.NS(new=lambda c, *_: Thing(c))

    def require(s, m, *_):
        if m.path not in s.mods:
            G = dict(s.G, script=m, require=s.require)
            src = open(m.path + ".luau", encoding="utf8").read()
            src = re.sub(r"(?m)^export type .*$", "", src)
            src = re.sub(r"::\s*(\{[^}\n]*\}\??|\w+\??)", "", src)
            s.mods[m.path] = L.load(m.path + ".luau", G, src)
        return s.mods[m.path]

    def script(s, name): return s.require(Mod(s.scripts + "/" + name))


def skeleton():
    """name -> (what it hangs on, place from the root part): the body with the one sack, whose bones hang on his chest each by itself (CinemaBuilders/NewSack)."""
    import rig, sack
    J = dict(rig.skeleton())
    J.update({n: ("UpperTorso", tuple(at)) for n, (_, at, _) in sack.rings().items()})
    out = {}
    for n, (up, h) in J.items():
        out[n] = ("UpperTorso" if n.startswith(("Sack", "Rim")) else up, (-h[0], h[2] - G0, h[1]))
    return out


def build(J):
    """The body as Motion.new wants it: parts, joints, bones. Nothing of it is turned at rest."""
    c = Thing("Model", "ElSilbon")
    parts = {"HumanoidRootPart"} | {b for _, b, _ in PARTS}
    mid = {n: np.array(J[n][1]) if n in J else np.zeros(3) for n in parts}
    for s in ("Left", "Right"):
        mid[s + "Hand"] = mid[s + "Hand"] + (0, -.42, -.05)
        mid[s + "Foot"] = np.array((mid[s + "Foot"][0], -G0 + .25, -.25))
    mid["Head"] = mid["Head"] + (0, .75, -.45)
    size = {"Head": (1, 1.5, 1), "HumanoidRootPart": (2, 2, 1), "LeftFoot": (.5, .5, 1.5), "RightFoot": (.5, .5, 1.5)}
    P = {n: Thing("MeshPart", n, c, isa=("BasePart",), CFrame=CF(), Size=V3(*size.get(n, (.5, 1, .5))), Anchored=True, AssemblyLinearVelocity=V3(), LocalTransparencyModifier=0) for n in parts}
    for j, b, a in PARTS:
        p = np.array(J[b][1])
        Thing("AnimationConstraint", j, P[b], Transform=CF(), Attachment0=Thing("Attachment", j + "A", P[a], CFrame=CF(v3(p - mid[a]))), Attachment1=Thing("Attachment", j + "B", P[b], CFrame=CF(v3(p - mid[b]))))
    B, left = {}, {n: v for n, v in J.items() if n not in parts}
    while left:
        for n, (up, p) in list(left.items()):
            on = P.get(up) or B.get(up)
            if on:
                B[n] = Thing("Bone", n, on, Transform=CF(), CFrame=CF(v3(np.array(p) - (mid[up] if up in P else np.array(J[up][1])))))
                del left[n]
    for n in ("Sack", "SackInside", "Hat"):
        on = "Head" if n == "Hat" else "UpperTorso"
        q = Thing("MeshPart", n, c, isa=("BasePart",), CFrame=CF(), Size=V3(1, 1, 1), Transparency=0, Anchored=False)
        Thing("Weld", "Weld", q, Part0=P[on], Part1=q, C0=CF(v3(-mid[on])), C1=CF())
    c.PrimaryPart = P["HumanoidRootPart"]
    c.Archivable = True
    Thing("Humanoid", "Humanoid", c, HipHeight=G0 - 1)
    c.at.update(Tall=G0, CryptidId="ElSilbon")
    return c


def v3(p):                                                  # plain numbers: numpy's own would come back as numpy's true and false
    return V3(*(float(x) for x in p))


def m4(cf):
    a, p = cf.m, cf.p
    return np.array([[a[0], a[1], a[2], p.X], [a[3], a[4], a[5], p.Y], [a[6], a[7], a[8], p.Z], [0, 0, 0, 1.]])


def places(char, J, extra=()):
    """Where every part and bone has gone from where it is at rest, from the root part."""
    D, bones = {"HumanoidRootPart": np.eye(4)}, {d.Name: d for _, d in L.it(char.GetDescendants()) if d.ClassName in ("Bone", "AnimationConstraint")}
    hang = [(b, a, bones[j].Transform) for j, b, a in PARTS if j in bones] + [(n, J[n][0], d.Transform) for n, d in bones.items() if d.ClassName == "Bone"]
    while hang:
        rest = []
        for n, up, T in hang:
            if up in D:
                p = np.eye(4)
                p[:3, 3] = J[n][1]
                D[n] = D[up] @ p @ m4(T) @ np.linalg.inv(p)
            else:
                rest.append((n, up, T))
        if len(rest) == len(hang):
            break
        hang = rest
    return D


class Body:
    def __init__(s, game, J=None):
        s.game, s.J = game, J or skeleton()
        s.char = build(s.J)
        s.root = s.char.PrimaryPart
        s.root.CFrame = CF(V3(0, G0, 0))
        s.Moves = game.script("Shared/Moves")
        s.m = game.script("Client/Motion")["new"](s.char, "ElSilbon")
        s.m["time"] = 1.
        s.m["warm"] = None
        s.victim, s.eyes = None, []

    def play(s, chain, each, long=None, fps=60, before=None):
        """{ when, what, ... }: speed, play, name, turn (degrees, seconds), set (attribute, value), as in DevTools/SackAudit."""
        dt, n, name, speed, goes, turn, m = 1 / fps, 0, "start", 0., 0., None, s.m
        for f in range(int((long or chain[-1][0] + 3) / dt)):
            t = f * dt
            while n < len(chain) and chain[n][0] <= t + 1e-9:
                c = chain[n]
                if c[1] == "speed": speed = c[2]
                elif c[1] == "play":
                    m["play"](m, c[2])
                    for o in s.eyes:
                        o.h["play"](o.h, c[2])
                elif c[1] == "name": name = c[2]
                elif c[1] == "turn": turn = [math.radians(c[2]), math.radians(c[2]) / c[3]]
                else:
                    s.char.SetAttribute(c[2], c[3])
                    if c[2] == "Counting": m["clock"] = 0.
                n += 1
            cf = s.root.CFrame
            if turn:
                by = min(turn[0], turn[1] * dt) if turn[1] > 0 else max(turn[0], turn[1] * dt)
                turn[0] -= by
                cf = cf * X.angles(0, by, 0)
                turn = turn if abs(turn[0]) > 1e-9 else None
            goes += min(max(speed - goes, -90 * dt), 90 * dt)
            s.root.CFrame = cf * CF(V3(0, 0, -goes * dt))
            if m.get("clock") is not None:
                m["clock"] += dt
            s.hold()
            if before:
                before(t, dt, goes)
            m["update"](m, dt)
            each(t, places(s.char, s.J), name)

    def hold(s):
        """The one he has caught, as Client/Bodies does it: s.victim is where they are, from the root part, or None."""
        s.victim, t = None, s.m.get("killT")
        s.m["hold"] = Tab()
        if s.char.GetAttribute("Killing"):
            t = t or 0.
            at, left, right = L.adj(s.Moves["hold"]("ElSilbon", t, 1, CF(V3(0, -3.05, -4.4), (-1, 0, 0, 0, 1, 0, 0, 0, -1))), 3)
            here = s.root.CFrame
            cf = here * at
            cf = cf + V3(0, max(0, .55 - cf.p.Y), 0)
            if left is not None:
                s.m["hold"]["Left"] = cf * left
            s.m["target"] = cf * V3(0, 1.6, 0)
            s.victim = m4(here.Inverse() * cf), t
        else:
            s.m["target"] = None


class Own:
    """What he sees himself: Cinema/Hands."""
    def __init__(s, body, shape=16 / 9):
        s.body, s.shape = body, shape
        s.h = body.game.script("Cinema/Hands")["new"](body.char, "ElSilbon")
        s.h["t"], s.h["clock"] = 1., None
        body.eyes.append(s)

    def step(s, dt, speed, look=0., pitch=0.):
        """Returns where everything is from the camera's root, and that root and the camera in the world. look, pitch: degrees his eyes are turned from where the body looks."""
        c, h = s.body.char, s.h
        g = c.GetAttribute
        st = Tab(speed=speed, stunned=g("Stunned") is True, killing=False, counting=g("Counting") is True, still=False)
        st["from"] = 0.
        h["clock"] = s.body.m.get("clock")
        cf = s.body.root.CFrame
        turn = cf.Rotation * X.angles(0, math.radians(look), 0) * X.angles(math.radians(pitch), 0, 0)
        r = h["step"](h, dt, cf, G0, turn, st, s.shape)
        eye = r[0]
        D = places(h["rig"], s.body.J)
        root = h["root"].CFrame
        hat = h["extra"]["Hat"]
        H = m4(root.Inverse() * hat["part"].CFrame * hat["rest"].Inverse())
        for n in s.body.J:
            if n.startswith("Hat"):
                D[n] = H
        return D, m4(root), m4(eye)
