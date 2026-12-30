--[[ What the second pocket looks like (rules: Game/Helpers, numbers: Config.Helpers).
       The string of cans. Survivors see a thin light edge on it from close by. The monster gets nothing: no edge, no prompt, no sign. It has the colour of the ground
       it hangs over and nothing on it shines, so at a run it goes under. Whoever looks where he walks sees the line and the cans, and whoever stands still next to it
       hears it stir.
       Before it is tied: whoever has one sees the line where it would hang (Shared/Span, the same rule the server has).
       The bar while the hands are busy, and what is in them. ]]
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Span = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Span"))
local View = require(script.Parent.View)
local Arms = require(script.Parent.Arms)
local Eyes = require(script.Parent.Eyes)
local Hud = require(script.Parent.Hud)
local Sounds = require(script.Parent.Sounds)
local H = View.Config.Helpers
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local EDGE = Color3.fromRGB(255, 226, 170) -- as in Client/Usable
local CORD = Color3.fromRGB(92, 84, 70)
local SEGMENTS, SAG = 8, 0.22

local Helpers = {}
local strings = {} -- the server's part -> what is drawn of it
local falling = {}
Helpers.span = nil -- where it could be tied right now (Client/Held)
View.mate = nil -- somebody hurt right beside them, while they have a bandage (Client/Held, Client/Hud)
local looked = 0

local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local function cast(from, way)
	return workspace:Raycast(from, way, ray)
end

local function ghost(props)
	return View.make("Part", props, nil)
end
local function thin(color)
	return ghost({ Shape = Enum.PartType.Cylinder, Size = V3(1, 0.045, 0.045), Color = color, Material = Enum.Material.Fabric, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
end
local function lay(p, a, b, wide)
	local way = b - a
	p.Size = V3(math.max(way.Magnitude, 0.05) + 0.02, wide, wide)
	p.CFrame = CFrame.lookAt((a + b) / 2, b + V3(0, 1e-3, 0)) * ANG(0, math.pi / 2, 0)
end

-- The colour of the ground there, so that the cord isn't a black line on snow or a white one on earth
local function soil(at)
	local hit = cast(at + V3(0, 0.6, 0), V3(0, -4, 0))
	if not hit then
		return CORD
	elseif hit.Instance == workspace.Terrain then
		local ok, c = pcall(workspace.Terrain.GetMaterialColor, workspace.Terrain, hit.Material)
		return ok and c or CORD
	end
	return hit.Instance.Color
end

local function hang(mid)
	local long = mid:GetAttribute("Long")
	if strings[mid] or not long then
		return
	end
	local ends = { mid.CFrame * V3(0, 0, long / 2), mid.CFrame * V3(0, 0, -long / 2) }
	local box = View.make("Model", { Name = "Cans" }, nil)
	local s = { mid = mid, a = ends[1], b = ends[2], long = long, box = box, cord = {}, cans = {}, born = os.clock(), seed = (ends[1].X * 7 + ends[1].Z * 3) % 10, stir = os.clock() + 2, kick = 0 }
	local ground = soil(mid.Position)
	local tone = CORD:Lerp(ground, 0.55)
	for i = 1, SEGMENTS do
		s.cord[i] = thin(tone)
		s.cord[i].Parent = box
	end
	local kit = ReplicatedStorage:FindFirstChild("WorkKit")
	local from = kit and kit:FindFirstChild("HelperCan")
	from = from and from:FindFirstChild("Solid")
	local many = math.clamp(math.round(long / 1.7), 3, 7)
	for i = 1, many do
		local can = from and from:Clone() or ghost({ Shape = Enum.PartType.Cylinder, Size = V3(0.42, 0.32, 0.32), Color = Color3.fromRGB(104, 92, 80), Material = Enum.Material.CorrodedMetal })
		can.Anchored, can.CanCollide, can.CanQuery, can.CanTouch, can.CastShadow = true, false, false, false, true
		local skin = can:FindFirstChildOfClass("SurfaceAppearance")
		if skin then
			skin.Color = Color3.new(0.8, 0.8, 0.8):Lerp(ground, 0.35)
		end
		can.Parent = box
		s.cans[i] = { part = can, mesh = from ~= nil, at = (i - 0.5 + 0.28 * math.sin(i * 2.4 + s.seed)) / many, drop = 0.1 + 0.07 * (i % 3), turn = i * 1.9 + s.seed, phase = i * 1.3 }
	end
	s.edge = View.make("Highlight", { Adornee = box, FillTransparency = 1, OutlineColor = EDGE, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false }, box)
	box.Parent = workspace
	strings[mid] = s
end
local function gone(mid)
	local s = strings[mid]
	if s then
		s.box:Destroy()
		strings[mid] = nil
	end
end

local function draw(s, now)
	local side = (s.b - s.a).Unit:Cross(Vector3.yAxis)
	local sway = 0.03 + s.kick
	local function on(u)
		return s.a:Lerp(s.b, u) - V3(0, 4 * u * (1 - u) * SAG, 0) + side * math.sin(now * 1.7 + u * 5 + s.seed) * sway * 0.5 * math.sin(u * math.pi)
	end
	local before = s.a
	for i, p in s.cord do
		local next_ = i == SEGMENTS and s.b or on(i / SEGMENTS)
		lay(p, before, next_, 0.045)
		before = next_
	end
	for _, c in s.cans do
		local top = on(c.at)
		local swing = math.sin(now * 2.3 + c.phase) * sway * 2.2
		local at = CF(top) * ANG(0, c.turn, 0) * ANG(swing, 0, swing * 0.6) * CF(0, -c.drop, 0)
		c.part.CFrame = c.mesh and at or at * CF(0, -0.21, 0) * ANG(0, 0, math.pi / 2)
	end
end

local function clatter(at, many, volume, range, told) -- told: there is a sign for it, so the first ones reach as far as that
	task.spawn(function()
		for i = 1, many do
			(told and i <= 3 and Sounds.told or Sounds.at)("Clank", at + V3(math.random() - 0.5, 0, math.random() - 0.5), volume * (1 - 0.55 * i / many), range, 1.45 + 0.75 * math.random())
			task.wait(0.05 + 0.1 * math.random() + 0.012 * i)
		end
	end)
end

function Helpers.fall(a, b) -- cut or torn: it lies on the ground for a moment
	local tone = CORD:Lerp(soil((a + b) / 2), 0.55)
	local cord = thin(tone)
	lay(cord, a, b, 0.045)
	cord.Parent = workspace
	local from = os.clock()
	table.insert(falling, function(now)
		local t = now - from
		local down = math.min(0.75, 14 * t * t)
		lay(cord, a - V3(0, down, 0), b - V3(0, down, 0), 0.045)
		cord.Transparency = math.clamp(t - 2, 0, 1)
		if t > 3 then
			cord:Destroy()
			return true
		end
		return false
	end)
	clatter((a + b) / 2, 3, 0.35, View.ear(26, (a + b) / 2))
end

function Helpers.ring(at, monster) -- he is in it: the whole map hears that
	clatter(at, 11, 1, 900, true)
	if monster == View.char() then
		Eyes.shake = math.max(Eyes.shake, 1)
		Hud.hint("Cans on a string. Everybody heard that")
	elseif View.role() == "Survivor" or View.role() == nil or not View.alive() then
		local p = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V3(1, 1, 1), Position = at + V3(0, 3, 0) }, workspace)
		local b = View.make("BillboardGui", { AlwaysOnTop = true, Size = UDim2.fromOffset(46, 46), LightInfluence = 0 }, p)
		View.icon(b, H.Cans.Icon, 40, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = Color3.fromRGB(255, 150, 96) })
		Debris:AddItem(p, H.Cans.Shows)
	end
end

function Helpers.mended(who)
	if who.PrimaryPart then
		Sounds.at("BreathOut", who.PrimaryPart, 0.5, 30)
	end
end

-- ---------------------------------------------------------------- the screen
local gui = View.screen("Helpers", 4)
local work = View.group(gui, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.735), UDim2.fromOffset(420, 74), 0.72) -- 0.65 is the cue of Client/Teach
View.shade(View.frame(work, { Size = UDim2.fromScale(1, 1) }), "Both", 20, 0.35)
local words = View.say(work, 21, { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 26), TextWrapped = false })
local _, fill = View.bar(work, UDim2.new(0.5, -120, 0, 36), UDim2.fromOffset(240, 5), View.Bone)
local stopRow = View.frame(work, { Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 0, 22) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, stopRow)
local _, setKey = View.key(stopRow, 20, {})
View.tag(stopRow, 14, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), Text = "Stop", TextWrapped = false, LayoutOrder = 1 })
work.Visible = false

local line = thin(EDGE)
line.Material, line.Transparency = Enum.Material.Neon, 0.35
local asked = 0
local held -- the thing in the hand while it is used

local function stepOwn(now)
	local char = View.char()
	local root, hum = char and char.PrimaryPart, char and char:FindFirstChildOfClass("Humanoid")
	local on = root and hum and View.playing() and View.role() == "Survivor" and View.alive()
	local kind = on and char:GetAttribute("Helping") or nil
	work.Visible = kind ~= nil and not char:GetAttribute("BeingKilled")
	if kind then
		local done = math.clamp((workspace:GetServerTimeNow() - (char:GetAttribute("HelpFrom") or 0)) / (char:GetAttribute("HelpFor") or 1), 0, 1)
		words.Text = kind == "Bandage" and "Bandaging. Stand still" or "Tying the string. Stand still"
		fill.Size = UDim2.fromScale(done, 1)
		stopRow.Visible = not View.touch()
		local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		setKey(ReplicatedStorage.Inputs.Survivor.Help[pad and "Gamepad" or "Keyboard"].KeyCode)
		if not held or held.Name ~= kind then
			if held then
				held:Destroy()
			end
			local from = ReplicatedStorage:FindFirstChild("WorkKit") and ReplicatedStorage.WorkKit:FindFirstChild(kind == "Bandage" and "HelperBandage" or "HelperCans")
			held = from and from:Clone() or Instance.new("Model")
			held.Name = kind
			if held.PrimaryPart then
				held:ScaleTo(kind == "Bandage" and 0.55 or 0.68) -- in its real size it covers the view, and he may be coming
			end
			held.Parent = workspace
		end
		local eye = workspace.CurrentCamera.CFrame
		local turn = now * (kind == "Bandage" and 3.4 or 2.2)
		local at = eye * CF(-0.8 + 0.28 * math.cos(turn), -1.3 + 0.18 * math.sin(turn), -2.7)
		if held.PrimaryPart then
			held:PivotTo(at * ANG(0.5, 0.4, 0.3 * math.sin(turn)))
		end
		Arms.put("Left", at.Position, (eye * CF(-2.4, -4.2, -0.4)).Position, 0.62)
	elseif held then
		held:Destroy()
		held = nil
	end

	if now > looked then
		looked = now + 0.2
		View.mate = nil
		for _, m in on and char:GetAttribute("Helper") == H.Bandage.Name and View.actors("Survivor") or {} do
			if m ~= char and m:GetAttribute("Hurt") and not m:GetAttribute("BeingKilled") and not m:GetAttribute("Hiding") and (m.PrimaryPart.Position - root.Position).Magnitude < H.Bandage.Near then
				View.mate = m
			end
		end
	end
	local ready = on and not kind and char:GetAttribute("Helper") == H.Cans.Name and not char:GetAttribute("Hiding") and not char:GetAttribute("Working") and not View.menu
	if not ready then
		Helpers.span = nil
	elseif now > asked then
		asked = now + 0.12
		ray.FilterDescendantsInstances = View.actors()
		Helpers.span = Span.find(root, hum, cast)
	end
	local s = Helpers.span
	line.Parent = s and workspace or nil
	if s then
		lay(line, s[1], s[2], 0.05)
		line.Transparency = 0.4 + 0.18 * math.sin(now * 4)
	end
end

function Helpers.step(dt)
	local now = os.clock()
	local eye = workspace.CurrentCamera.CFrame.Position
	local him = View.role() == "Cryptid" and View.playing()
	local me = View.char()
	local root = me and me.PrimaryPart
	for mid, s in strings do
		local far = (mid.Position - eye).Magnitude
		if not mid:IsDescendantOf(workspace) then
			gone(mid)
			continue
		end
		s.kick *= math.exp(-1.2 * dt)
		if far < 140 then
			draw(s, now)
		end
		s.box.Parent = far < 170 and workspace or nil
		local lit = not him and far < H.Cans.Far
		s.edge.Enabled = lit
		s.edge.OutlineTransparency = lit and 0.45 + 0.5 * math.clamp(far / H.Cans.Far, 0, 1) or 1
		if him and root and now > s.stir and far < H.Cans.Still and (root.AssemblyLinearVelocity * V3(1, 0, 1)).Magnitude < 3 then -- he stands there and listens
			s.stir = now + 2.6 + math.random() * 1.5
			s.kick = 0.08
			Sounds.at("Clank", mid.Position, 0.16, H.Cans.Still + 6, 2.1)
		end
	end
	for i = #falling, 1, -1 do
		if falling[i](now) then
			table.remove(falling, i)
		end
	end
	stepOwn(now)
end

CollectionService:GetInstanceAddedSignal("CanString"):Connect(hang)
CollectionService:GetInstanceRemovedSignal("CanString"):Connect(gone)
for _, p in CollectionService:GetTagged("CanString") do
	hang(p)
end

return Helpers
