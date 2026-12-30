-- What only the cryptid can see. Each one hunts in its own way. And what a light in the yard shows the survivors.
local Debris = game:GetService("Debris")
local Hop = require(game:GetService("ReplicatedStorage").Shared.Hop)
local View = require(script.Parent.View)

local Senses = {}
local glows, prints, lastPrint = {}, {}, {}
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

Senses.Orange = Color3.fromRGB(255, 164, 66) -- every noise, on snow as in the dark (Client/Cues)
-- A foot is heard: one circle that spreads flat on the ground there and is gone (Brady, 30 Dec 2026, 01:03 ET: "if someone is running you see lil pulsing circles at their feet that are making noise").
-- force: 0 to 1, how strong (Client/Cues). They are used again and again, MOST at once: then the weakest gives way, so what is near and loud is never missing
local MOST, LONG = 28, 0.75
local pulses = {}
function Senses.pulse(position, force, far)
	local p
	for _, o in pulses do
		if not o.born then
			p = o
			break
		end
	end
	if not p and #pulses >= MOST then
		for _, o in pulses do
			if o.force < (p and p.force or force) then
				p = o
			end
		end
		if not p then
			return
		end
	elseif not p then
		p = {}
		p.part = View.make("Part", { Name = "Pulse", Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, workspace)
		p.gui = View.make("SurfaceGui", { Adornee = p.part, Face = Enum.NormalId.Top, AlwaysOnTop = true, LightInfluence = 0, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, ResetOnSpawn = false }, gui.Parent)
		p.ring = View.make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 2 }, p.gui)
		View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, p.ring)
		p.line = View.make("UIStroke", { Color = Senses.Orange }, p.ring)
		p.under = View.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, p.ring)
		View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, p.under)
		p.dark = View.make("UIStroke", { Color = View.Black }, p.under) -- on snow the ring alone was gone
		table.insert(pulses, p)
	end
	local size = math.max(4 + 8 * force, far * 0.26 * (0.6 + 0.6 * force)) -- larger far away, or it is only a line there
	p.born, p.force = os.clock(), force
	p.part.Size, p.part.Position = Vector3.new(size, 0.05, size), position
	p.gui.PixelsPerStud = 168 / size
	p.line.Thickness, p.dark.Thickness = 4 + 8 * force, 9 + 11 * force
	p.ring.Size, p.line.Transparency, p.dark.Transparency = UDim2.fromScale(0.2, 0.2), 1, 1
	p.gui.Enabled = true
end
local function stepPulses()
	for _, p in pulses do
		local t = p.born and (os.clock() - p.born) / LONG
		if t and t >= 1 then
			p.born, p.gui.Enabled = nil, false
		elseif t then
			local wide, strong = 0.2 + 0.65 * (1 - (1 - t) ^ 2), math.min(1, p.force * 1.25) * (1 - t ^ 3)
			p.ring.Size, p.line.Transparency, p.dark.Transparency = UDim2.fromScale(wide, wide), 1 - strong, 1 - 0.55 * strong
		end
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

local Hard = {} -- what keeps no track: ice, bare rock, floors
for _, m in { "Ice", "Glacier", "Rock", "Slate", "Basalt", "Cobblestone", "Pavement", "Concrete" } do
	Hard[Enum.Material[m]] = true
end
function Hunt.Yeti()
	if View.smoked() > 0 then
		return
	end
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

function Senses.step()
	stepPulses()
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
			if View.smoked() < 0.3 and (a:GetAttribute("SeenUntil") or 0) > workspace:GetServerTimeNow() and a:GetAttribute("Alive") and not a:GetAttribute("Rest") then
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
			p.part.Transparency = math.max(0.1 + 0.9 * age ^ 1.6, View.smoked())
		end
	end
	if not on then
		table.clear(lastPrint)
	end
end

return Senses
