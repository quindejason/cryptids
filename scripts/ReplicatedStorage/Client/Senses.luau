-- What only the cryptid can see. Each one hunts in its own way. And what a light in the yard shows the survivors.
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Hop = require(game:GetService("ReplicatedStorage").Shared.Hop)
local View = require(script.Parent.View)

local Senses = {}
local glows, prints, lastPrint, lastRing = {}, {}, {}, {}
local gui = View.screen("Senses", 2, true)

local function glow(target, color, fill)
	local h = glows[target]
	if not h then
		h = View.make("Highlight", { Adornee = target, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop }, gui)
		glows[target] = h
	end
	h.FillColor, h.OutlineColor = color, color
	h.FillTransparency, h.OutlineTransparency = fill, 0.35
	return h
end

-- A ring of sound that spreads and fades.
local function ring(position, size)
	local at = View.make("Attachment", { WorldPosition = position }, workspace.Terrain)
	local b = View.make("BillboardGui", { Adornee = at, AlwaysOnTop = true, Size = UDim2.fromScale(2, 2), LightInfluence = 0, ResetOnSpawn = false }, gui.Parent)
	local f = View.make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.94, 0.94), BackgroundTransparency = 1 }, b)
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
	local s = View.make("UIStroke", { Color = Color3.fromRGB(255, 190, 110), Thickness = 3 }, f)
	local info = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(b, info, { Size = UDim2.fromScale(size, size) }):Play()
	local t = TweenService:Create(s, info, { Transparency = 1 })
	t.Completed:Once(function()
		b:Destroy()
		at:Destroy()
	end)
	t:Play()
end

Senses.ring = ring

-- A scent on the wind (Game/Anywhere.scent): a soft bow on the side it comes from, for the monster that has had nobody near for a while. Only roughly where:
-- it is wide, it says nothing about how far, and it stays where it was while they walk on.
local LASTS, PIECES = 6, 9
local bow, bowTo, bowAt = {}, nil, -99
for i = 1, PIECES do
	bow[i] = View.make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(255, 190, 110), BackgroundTransparency = 1 }, gui)
	View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, bow[i])
end
function Senses.scent(way)
	bowTo, bowAt = way, os.clock()
end
local function stepBow()
	local t = (os.clock() - bowAt) / LASTS
	local on = bowTo and t < 1 and View.role() == "Cryptid" and View.phase() == "Hunt"
	if not on then
		for _, f in bow do
			f.BackgroundTransparency = 1
		end
		return
	end
	local camera = workspace.CurrentCamera
	local look, size = camera.CFrame.LookVector * Vector3.new(1, 0, 1), camera.ViewportSize
	local side = math.atan2(look.X * bowTo.Z - look.Z * bowTo.X, look:Dot(bowTo)) -- 0 = straight ahead, to the right is positive
	local r = size.Y * 0.36
	local shown = math.min(1, t * 6) * math.min(1, (1 - t) * 2.5) * (0.8 + 0.2 * math.sin(os.clock() * 5))
	for i, f in bow do
		local k = (i - (PIECES + 1) / 2) / ((PIECES - 1) / 2) -- -1 .. 1
		local a = side + k * 0.42
		f.Position = UDim2.fromOffset(size.X / 2 + math.sin(a) * r, size.Y / 2 - math.cos(a) * r)
		f.Size, f.Rotation = UDim2.fromOffset(r * 0.112, 7 * (1 - 0.6 * math.abs(k))), math.deg(a)
		f.BackgroundTransparency = 1 - shown * (1 - math.abs(k)) ^ 0.7 * 0.75
	end
end

local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Include

-- Whoever has just got away from it, or creeps, isn't found by hearing or by tracks (Combat.look).
local function lost(s)
	return s:GetAttribute("Crouch") or (s:GetAttribute("LostUntil") or 0) > workspace:GetServerTimeNow()
end

local Hunt = {}

-- Lights, but only what he could really see: under the open sky, and nothing solid in between (Brady, 26 Dec 2026: seeing them through walls was too much).
local lit, litAt = {}, 0
local clear = RaycastParams.new()
clear.FilterType, clear.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
function Hunt.Mothman(used)
	local now = os.clock()
	if now - litAt > 0.12 then
		litAt = now
		table.clear(lit)
		clear.FilterDescendantsInstances = View.actors()
		local eye = workspace.CurrentCamera.CFrame.Position
		for _, s in View.actors("Survivor") do
			if s:GetAttribute("Alive") and s:GetAttribute("LightOn") and not lost(s) and not s:GetAttribute("Hiding") then
				local head = s.PrimaryPart.Position + Vector3.new(0, 1.5, 0)
				lit[s] = not workspace:Raycast(head, Vector3.new(0, 45, 0), clear) and not workspace:Raycast(eye, head - eye, clear)
			end
		end
	end
	for _, s in View.actors("Survivor") do
		if lit[s] then
			glow(s, Color3.fromRGB(255, 226, 170), 0.65)
			used[s] = true
		end
	end
end

function Hunt.Bigfoot()
	local now = os.clock()
	for _, s in View.actors("Survivor") do
		if s:GetAttribute("Sprinting") and not lost(s) and now - (lastRing[s] or 0) > 0.8 then
			lastRing[s] = now
			ring(s.PrimaryPart.Position, 16)
		end
	end
	for _, p in CollectionService:GetTagged("Noise") do
		if p:GetAttribute("On") and p:IsDescendantOf(workspace) and now - (lastRing[p] or 0) > 0.8 then
			lastRing[p] = now
			ring(p.Position, 34)
		end
	end
end

local Hard = {} -- what keeps no track: ice, bare rock, floors
for _, m in { "Ice", "Glacier", "Rock", "Slate", "Basalt", "Cobblestone", "Pavement", "Concrete" } do
	Hard[Enum.Material[m]] = true
end
function Hunt.Yeti()
	local now = os.clock()
	for _, s in View.actors("Survivor") do
		local at = s.PrimaryPart.Position
		local last = lastPrint[s]
		if s:GetAttribute("Alive") and not lost(s) and (not last or (last - at).Magnitude > 4) then
			lastPrint[s] = at
			ground.FilterDescendantsInstances = { workspace.Terrain, View.map() }
			local hit = workspace:Raycast(at, Vector3.new(0, -9, 0), ground)
			if hit and hit.Instance:IsA("Terrain") and not Hard[hit.Material] then
				local side = #prints % 2 == 0 and 0.5 or -0.5
				local look = s.PrimaryPart.CFrame.LookVector
				local flat = CFrame.lookAt(hit.Position, hit.Position + look, hit.Normal)
				local p = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Size = Vector3.new(1.05, 0.44, 2.3), Material = Enum.Material.Neon, Color = Color3.fromRGB(34, 124, 255), CFrame = flat * CFrame.new(side, 0.05, 0) }, workspace) -- deep blue: on white snow a pale one is lost
				View.make("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, p)
				table.insert(prints, { part = p, born = now })
			end
		end
	end
end

-- Where somebody hurt has walked: a scent that hangs over the ground and thins out. Whoever creeps leaves none, and water washes it away.
local scents = {}
function Hunt.Chupacabra()
	local now, long = os.clock(), View.Config.Cryptids.Chupacabra.Trail
	for _, s in View.actors("Survivor") do
		local at, last = s.PrimaryPart.Position, lastPrint[s]
		if s:GetAttribute("Alive") and s:GetAttribute("Hurt") and not lost(s) and (not last or (last - at).Magnitude > 3.5) then
			lastPrint[s] = at
			if not Hop.wet(at, 9, View.actors()) then
				local a = View.make("Attachment", { WorldPosition = at - Vector3.new(0, 1.6, 0) }, workspace.Terrain)
				local e = View.make("ParticleEmitter", {
					Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(Color3.fromRGB(214, 74, 48), Color3.fromRGB(120, 30, 26)), LightEmission = 0.35, LightInfluence = 0,
					Rate = 3, Lifetime = NumberRange.new(1.4, 2.2), Speed = NumberRange.new(0.2, 0.6), SpreadAngle = Vector2.new(70, 70), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20),
					Size = NumberSequence.new(0.7, 2.2), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.62), NumberSequenceKeypoint.new(1, 1) }),
				}, a)
				e:Emit(2)
				table.insert(scents, { at = a, emit = e, born = now })
			end
		end
	end
	while scents[1] and now - scents[1].born > long do
		Debris:AddItem(scents[1].at, 2.5)
		scents[1].emit.Enabled = false
		table.remove(scents, 1)
	end
	for _, p in scents do
		p.emit.Rate = 3 * (1 - (now - p.born) / long)
	end
end

-- Two monsters: each always knows where the other one is. Only the name, small and quiet.
local mate
local function other(on)
	local who
	for _, m in on and View.actors("Cryptid") or {} do
		if m ~= View.char() and m:GetAttribute("Alive") then
			who = m
		end
	end
	if not who then
		if mate then
			mate.Enabled = false
		end
		return
	end
	if not mate then
		mate = View.make("BillboardGui", { Name = "Mate", AlwaysOnTop = true, LightInfluence = 0, Size = UDim2.fromOffset(160, 22), StudsOffsetWorldSpace = Vector3.new(0, 5, 0), ResetOnSpawn = false }, View.player:WaitForChild("PlayerGui"))
		View.tag(mate, 15, { Name = "Text", Size = UDim2.fromScale(1, 1), TextWrapped = false, TextTransparency = 0.2 })
	end
	mate.Enabled, mate.Adornee = true, who.PrimaryPart
	mate.Text.Text = who:GetAttribute("DisplayName") or ""
end

function Senses.step()
	other(View.hunting() and View.role() == "Cryptid" and View.alive())
	stepBow()
	local used = {}
	local id = View.State:GetAttribute("Cryptid")
	local on = View.phase() == "Hunt" and View.role() == "Cryptid" and View.alive()
	if on and Hunt[id] then
		Hunt[id](used)
	end
	-- Whoever has been caught by a light, or by counting, can be seen by the other side for a moment (SeenUntil, set by the server).
	local role = View.role()
	if View.playing() and role then
		for _, a in View.actors(role == "Survivor" and "Cryptid" or "Survivor") do
			if (a:GetAttribute("SeenUntil") or 0) > workspace:GetServerTimeNow() and a:GetAttribute("Alive") and not a:GetAttribute("Rest") then
				glow(a, Color3.fromRGB(255, 96, 60), View.State:GetAttribute("Ending") and 1 or 0.6) -- the ending is worth seeing: only the line around him
				used[a] = true
			end
		end
	end
	for target, h in glows do
		if not used[target] or target:GetAttribute("BeingKilled") then -- a kill is seen as it is, not through his wings
			h:Destroy()
			glows[target] = nil
		end
	end
	for i = #prints, 1, -1 do
		local p = prints[i]
		local age = (os.clock() - p.born) / 14
		if age >= 1 or not on then
			p.part:Destroy()
			table.remove(prints, i)
		else
			p.part.Transparency = 0.1 + 0.9 * age ^ 1.6
		end
	end
	if not on then
		table.clear(lastPrint)
		table.clear(lastRing)
	end
end

return Senses
