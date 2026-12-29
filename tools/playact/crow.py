"""The crow on the scarecrow's post, moved by the real Client/Living, drawn in Blender: does it sit, look round, fly off when he strikes, and come back the right way round?
    python3 tools/playact/crow.py <rigged.blend of art/source/el-silbon-scarecrow> <picture.png> [seconds,seconds,...] [nod=<degrees he leans his head back>]
He flares up two seconds in."""
import sys, json, pathlib, subprocess, tempfile
here = pathlib.Path(__file__).resolve().parent; root = here.parent.parent
NAMES = ("CrowBody", "CrowHead", "CrowShut", "CrowLeft", "CrowRight")
HINGE = {"CrowBody": (-1.05, 3.05, .575), "CrowHead": (-1.222, 3.682, .319), "CrowLeft": (-1.199, 3.599, .495), "CrowRight": (-1.068, 3.599, .407)}   # Specs.Straw in CinemaBuilders/Body


def play(secs, nod=0, fps=48):
    src = (root / "scripts/ReplicatedStorage/Client/Living.luau").read_text(); kids = []
    for n in NAMES: kids.append("(function() local p = thing('MeshPart', '%s', { thing('Weld', 'Weld') }, { Hinge = %s }) p.kids[1].Part1 = p p.kids[1].Part0 = torso p.kids[1].C0 = CFrame.identity p.Transparency = 0 return p end)()" % (n, "Vector3.new(%g, %g, %g)" % HINGE[n] if n in HINGE else "nil"))
    code = (here / "math.luau").read_text() + """
pretend('NumberSequence', 'NumberSequenceKeypoint', 'ColorSequence', 'ColorSequenceKeypoint', 'NumberRange', 'TweenInfo', 'Enum', 'script', 'task', 'nothing')
local now = 0 local clock = { clock = function() return now end }
local torso, head = thing('MeshPart', 'UpperTorso'), thing('MeshPart', 'Head')
head.CFrame = CFrame.Angles(math.rad(NOD), 0, 0)
local body = thing('Model', 'Straw', { torso, head, KIDS }, { Look = 'Straw' })
rawset(body, 'FindFirstAncestorWhichIsA', function() end) body.PrimaryPart = torso torso.AssemblyLinearVelocity, torso.Position = Vector3.zero, Vector3.zero body.Parent = body
workspace = { CurrentCamera = { CFrame = CFrame.new(0, 0, -8) } }
game = { GetService = function() return { GetTagged = function() return { body } end, HasTag = function() return true end } end }
local Living = (function(os, require) SRC
end)(clock, function() return { char = function() end, Art = {}, make = function() end } end)
for i = 0, STEPS do
  now = i / FPS
  if i == 2 * FPS then Living.flare(body, 1) end
  Living.step(1 / FPS)
  local got = {}
  for _, k in body.kids do if k.kids[1] then got[k.Name] = { part = { CFrame = k.kids[1].C0, Transparency = k.Transparency }, bones = {} } end end
  write(got)
end""".replace("KIDS", ", ".join(kids)).replace("SRC", src).replace("STEPS", str(int(secs * fps))).replace("FPS", str(fps)).replace("NOD", str(nod))
    with tempfile.TemporaryDirectory() as d:
        f = pathlib.Path(d) / "a.luau"; f.write_text(code); r = subprocess.run(["luau", str(f)], capture_output=True, text=True)
    if r.returncode or not r.stdout.startswith("{"): print(r.stdout[-600:], r.stderr[-1500:]); sys.exit(1)
    return [json.loads(l) for l in r.stdout.splitlines() if l.startswith("{")], fps


if __name__ == "__main__":
    import bpy
    from mathutils import Matrix as M, Vector as V
    from PIL import Image
    A_ = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]; blend, pic = A_[:2]; when = [float(x) for x in A_[2].split(",")] if len(A_) > 2 else [.5, 1.2, 1.8, 2.06, 2.12, 2.25, 2.4, 2.6, 2.8, 3., 5.8, 6.2, 6.6, 7.2]
    frames, fps = play(max(when) + .1, next((float(a[4:]) for a in A_ if a.startswith("nod=")), 0))
    sys.path[:0] = [str(root / "art/source/tools")]; bpy.ops.wm.open_mainfile(filepath=blend); from render import light; light("studio", 6, 7); sc = bpy.context.scene
    A = M(((-1, 0, 0, 0), (0, 0, 1, -6.05), (0, 1, 0, 0), (0, 0, 0, 1))); B = A.inverted(); mat = lambda c: M(((*c[3:6], c[0]), (*c[6:9], c[1]), (*c[9:12], c[2]), (0, 0, 0, 1)))
    c = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(c); sc.camera = c; c.data.type = "ORTHO"; sc.cycles.samples = 10; sc.cycles.use_denoising = True; sc.render.resolution_x = sc.render.resolution_y = 330; im = []
    for way, at, high in (((1, -1.4, .25), (1.2, .6, 9.6), 4.), ((.8, 1.2, .5), (1.6, 1.6, 9.8), 5.)):
        w = V(way).normalized(); c.location = V(at) + w * 30; c.rotation_euler = (-w).to_track_quat("-Z", "Y").to_euler(); c.data.ortho_scale = high
        for t in when:
            for n, d in frames[int(t * fps)].items(): o = bpy.data.objects[n]; o.hide_render = d["fade"] > .5; o.matrix_world = B @ mat(d["at"]) @ A
            sc.render.filepath = "/tmp/_crow.png"; bpy.ops.render.render(write_still=True); im.append(Image.open("/tmp/_crow.png").convert("RGB"))
    n = (len(when) + 1) // 2 if len(when) > 7 else len(when); u = Image.new("RGB", (330 * n, 330 * -(-len(im) // n))); [u.paste(m, (330 * (i % n), 330 * (i // n))) for i, m in enumerate(im)]; u.save(pic)
