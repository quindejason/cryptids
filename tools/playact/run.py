"""Plays a moving look with the real game script, outside Studio, and draws it in Blender. So a wrong sign shows before anybody opens Studio.
    python3 tools/playact/run.py keep <blend> <kit: WispLantern|Specimen> <out folder> <seconds> [x,y,z of the eye] [still:t,t,t]
keep = Client/Kept. The lamp stands still, is carried at a run between 60 and 80 percent of the time, and the eye is where it is held (Roblox axes).
    python3 tools/playact/run.py catch <blend> <Ash> <out folder> <seconds> [x,y,z of the eye] [still:t,t,t]
catch = Client/<Ash>.start: somebody lies at 0, 0, 0 and whoever caught them stands at 0, 0, -7. Fire, smoke, light and sound are not drawn, only what is modeled.
With still: only these moments, side by side (sheet.png); without: a clip (clip.mp4), 24 pictures a second."""
import json, math, os, pathlib, subprocess, sys, tempfile
here = pathlib.Path(__file__).resolve().parent; scripts = here.parent.parent / "scripts"
KITS = {"WispLantern": ({"Wisp": True}, .72), "Specimen": ({"Beast": True, "Eye": False, "Needle": False}, .82)}


def play(kit, bones, secs, eye, fps=24):
    pieces, mid = KITS[kit]; out = [(here / "math.luau").read_text(), "local Kept = (function()\n" + (scripts / "ReplicatedStorage/Client/Kept.luau").read_text() + "\nend)()"]
    out.append("workspace = thing('Workspace', 'Workspace') game = thing('Game', 'Game') workspace.CurrentCamera = { CFrame = CFrame.new(%g, %g, %g) }" % eye)
    for p, sk in pieces.items(): out.append("local p_%s = thing('MeshPart', '%s', { thing('SurfaceAppearance', 'SurfaceAppearance'), %s }, { Moves = '%s' })" % (p, p, ", ".join("thing('Bone', '%s')" % b for b in (bones if sk else ())), p))
    out.append("""local kit = thing('Folder', 'kit', { %s }) local root = thing('Part', 'root') local got = {}
local new = Instance.new Instance.new = function(k) return new(k) end
local parent = getmetatable(root) local kept = {}
local clone = parent.Clone parent.Clone = function(t) local c = clone(t) if t.ClassName == 'MeshPart' then kept[t.Name] = c end return c end
root.Parent = workspace root.CFrame = CFrame.new(0, %g, 0) root.Position = root.CFrame.Position
Kept.live(root, kit, 1, Vector3.new(0, %g, 0), true)
for name, p in kept do local b = {} for _, d in p:GetDescendants() do if d:IsA('Bone') then b[d.Name] = { d } end end got[name] = { part = p, bones = b, skin = p:FindFirstChildOfClass('SurfaceAppearance') } end
local far = 0
for i = 1, %d do
  local u = i / %d
  local fast = u > .6 and u < .8
  far += fast and 16 / 60 or 0
  root.CFrame = CFrame.new(0, %g, -far) root.Position = root.CFrame.Position
  workspace.CurrentCamera.CFrame = CFrame.new(%g, %g, %g - far)
  Kept.step(1 / 60)
  if math.floor(i * %d / 60) ~= math.floor((i - 1) * %d / 60) then
    for _, p in got do p.part.CFrame = p.part.CFrame + Vector3.new(0, 0, far) end
    write(got)
  end
end""" % (", ".join("p_" + p for p in pieces), mid, mid, int(secs * 60), int(secs * 60), mid, *eye, fps, fps))
    with tempfile.TemporaryDirectory() as d:
        f = pathlib.Path(d) / "a.luau"; f.write_text("\n".join(out)); r = subprocess.run(["luau", str(f)], capture_output=True, text=True)
    if r.returncode or "stack" in r.stderr: print(r.stdout[-600:], r.stderr[-1500:]); sys.exit(1)
    return [json.loads(l) for l in r.stdout.splitlines() if l.startswith("{")]


def play_catch(name, bones, secs, fps=24):
    src = (scripts / ("ReplicatedStorage/Client/%s.luau" % name)).read_text()
    out = [(here / "math.luau").read_text(), """
pretend('NumberSequence', 'NumberSequenceKeypoint', 'ColorSequence', 'ColorSequenceKeypoint', 'NumberRange', 'TweenInfo', 'Enum', 'View', 'Sounds', 'script', 'task', 'nothing')
local now = 0
local clock = { clock = function() return now end }
local kit = thing('MeshPart', 'NAME', { thing('SurfaceAppearance', 'SurfaceAppearance'), BONES })
local store = thing('Folder', 'NAME', { kit })
local shown
local clone = kit.Clone
rawset(kit, 'Clone', function(t) shown = clone(t) return shown end)
local rs = thing('ReplicatedStorage', 'ReplicatedStorage', { store })
workspace = thing('Workspace', 'Workspace')
game = { GetService = function(_, k) return k == 'ReplicatedStorage' and rs or nothing end }
local Act = (function(os, require) SRC
end)(clock, function() return nothing end)
assert(Act.start(Vector3.zero, Vector3.new(0, 0, -7)))
local bones = {}
for _, d in shown:GetDescendants() do if d.ClassName == 'Bone' then bones[d.Name] = { d } end end
for i = 0, STEPS do
  now = i / 60
  Act.step(1 / 60)
  if math.floor(i * FPS / 60) ~= math.floor((i - 1) * FPS / 60) then write({ NAME = { part = shown, bones = bones, skin = shown:FindFirstChildOfClass('SurfaceAppearance'), } }) end
end""".replace("NAME", name).replace("BONES", ", ".join("thing('Bone', '%s')" % b for b in bones)).replace("STEPS", str(int(secs * 60))).replace("FPS", str(fps)).replace("SRC", src)]
    with tempfile.TemporaryDirectory() as d:
        f = pathlib.Path(d) / "a.luau"; f.write_text("\n".join(out)); r = subprocess.run(["luau", str(f)], capture_output=True, text=True)
    if r.returncode or "stack" in r.stderr: print(r.stdout[-600:], r.stderr[-1500:]); sys.exit(1)
    return [json.loads(l) for l in r.stdout.splitlines() if l.startswith("{")]


if __name__ == "__main__":
    import bpy
    from mathutils import Matrix as M, Vector as V
    act, blend, kit, folder, secs = sys.argv[1:6]; catch = act == "catch"
    if catch: KITS[kit] = {kit: True}, 2.2
    eye = tuple(map(float, sys.argv[6].split(","))) if len(sys.argv) > 6 else (2.6, 4.6, -7) if catch else (.5, 1.5, -2.6); still = next((a[6:] for a in sys.argv if a.startswith("still:")), None)
    os.makedirs(folder, exist_ok=True); bpy.ops.wm.open_mainfile(filepath=blend); o = bpy.data.objects; sc = bpy.context.scene
    skinned = next(k for k, v in KITS[kit][0].items() if v); rig = o[skinned + "Rig"]; bones = [b.name for b in rig.data.bones]; frames = play_catch(kit, bones, float(secs)) if catch else play(kit, bones, float(secs), eye)
    A = M(((-1, 0, 0, 0), (0, 0, 1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))                              # from Blender's axes to Roblox's
    B = A.inverted(); mat = lambda c: M(((*c[3:6], c[0]), (*c[6:9], c[1]), (*c[9:12], c[2]), (0, 0, 0, 1)))
    rest = {b.name: b.matrix_local.copy() for b in rig.data.bones}; up = {b.name: b.parent.name if b.parent else None for b in rig.data.bones}; shine = {}
    for k in KITS[kit][0]:                                                                          # each piece its own glow
        ob = o[k]; m = ob.data.materials[0].copy(); ob.data.materials[0] = m; shine[k] = next(n.inputs[1] for n in m.node_tree.nodes if n.type == "MATH")
    if catch: bpy.ops.mesh.primitive_plane_add(size=60); gm = bpy.data.materials.new("floor"); gm.use_nodes = True; q = next(n for n in gm.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); q.inputs["Base Color"].default_value = (.05, .05, .055, 1); q.inputs["Roughness"].default_value = .9; bpy.context.object.data.materials.append(gm)
    g = bpy.data.materials.new("G"); g.use_nodes = True; p = next(n for n in g.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); p.inputs["Base Color"].default_value = (.8, .92, .95, 1); p.inputs["Roughness"].default_value = .04; p.inputs["Alpha"].default_value = .10
    if not catch: o["Glass"].data.materials.clear(); o["Glass"].data.materials.append(g)

    def put(f):
        for k, d in f.items():
            w = B @ mat(d["at"]) @ A; shine[k].default_value = d["glow"] * 1.3
            if k != skinned: o[k].matrix_world = w; continue
            rig.matrix_world = w; G = {}
            for b in bones:
                j = M.Translation(A @ rest[b].translation); G[b] = (G[up[b]] if up[b] else M()) @ j @ mat(d["bones"][b]) @ j.inverted(); rig.pose.bones[b].matrix = B @ G[b] @ A @ rest[b]; bpy.context.view_layer.update()

    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.018, .023, .032, 1); mid = KITS[kit][1]
    big = 3.2 if catch else 1
    for at, pw, c in (((-1.6, -2, 2.4), 26, (1, .95, .88)), ((2, 1.5, 1.8), 30, (.7, .85, 1))):
        l = bpy.data.lights.new("l", "AREA"); l.energy = pw * big ** 2; l.size = big; l.color = c; q = o.new("l", l); sc.collection.objects.link(q); q.location = V(at) * big; q.rotation_euler = (V((0, 0, mid)) - q.location).to_track_quat("-Z", "Y").to_euler()
    for at, pw in () if catch else ((((0, .09, .36), .5),) if kit == "WispLantern" else (((0, 0, .30), .8), ((0, -.05, 1.21), .8))):
        l = bpy.data.lights.new("l", "POINT"); l.energy = pw; l.color = (.45, .85, 1) if kit == "WispLantern" else (.4, 1, .8); l.shadow_soft_size = .02; q = o.new("l", l); sc.collection.objects.link(q); q.location = at
    c = o.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(c); sc.camera = c; c.data.lens = 40 if catch else 60; c.location = B @ V(eye); c.rotation_euler = (V((0, 0, mid)) - c.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.engine = "CYCLES"; sc.cycles.samples = 14; sc.cycles.use_denoising = True; sc.cycles.transparent_max_bounces = 12; sc.render.resolution_x, sc.render.resolution_y = 480, 640; sc.view_settings.view_transform = "Standard"
    if still:
        from PIL import Image
        im = []
        for t in map(float, still.split(",")): put(frames[min(len(frames) - 1, int(t * 24))]); sc.render.filepath = folder + "/_s.png"; bpy.ops.render.render(write_still=True); im.append(Image.open(folder + "/_s.png").convert("RGB"))
        n = min(5, len(im)); u = Image.new("RGB", (480 * n, 640 * math.ceil(len(im) / n))); [u.paste(m, (480 * (i % n), 640 * (i // n))) for i, m in enumerate(im)]; u.save(folder + "/sheet.png")
    else:
        for i, f in enumerate(frames): put(f); sc.render.filepath = folder + "/f_%04d.png" % i; bpy.ops.render.render(write_still=True)
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "24", "-i", folder + "/f_%04d.png", "-pix_fmt", "yuv420p", "-crf", "20", folder + "/clip.mp4"])
