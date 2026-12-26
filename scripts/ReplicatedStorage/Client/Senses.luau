-- What only the cryptid can see. Each one hunts in its own way. And what a light in the yard shows the survivors.
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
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

function Hunt.Yeti()
	local now = os.clock()
	for _, s in View.actors("Survivor") do
		local at = s.PrimaryPart.Position
		local last = lastPrint[s]
		if s:GetAttribute("Alive") and not lost(s) and (not last or (last - at).Magnitude > 4) then
			lastPrint[s] = at
			ground.FilterDescendantsInstances = { workspace.Terrain, View.map() }
			local hit = workspace:Raycast(at, Vector3.new(0, -9, 0), ground)
			if hit then
				local side = #prints % 2 == 0 and 0.5 or -0.5
				local look = s.PrimaryPart.CFrame.LookVector
				local flat = CFrame.lookAt(hit.Position, hit.Position + look, hit.Normal)
				local p = View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Size = Vector3.new(0.8, 0.12, 1.6), Material = Enum.Material.Neon, Color = Color3.fromRGB(110, 190, 255), CFrame = flat * CFrame.new(side, 0.06, 0) }, workspace)
				table.insert(prints, { part = p, born = now })
			end
		end
	end
end

function Hunt.Chupacabra(used)
	local map, me = View.map(), View.char().PrimaryPart
	for _, g in map and map:GetChildren() or {} do
		if g.Name == "Goat" and g.PrimaryPart and me and (g.PrimaryPart.Position - me.Position).Magnitude < 130 then
			local prompt = g.PrimaryPart:FindFirstChildOfClass("ProximityPrompt")
			if prompt then -- gone once a goat is drained or penned
				glow(g, Color3.fromRGB(200, 60, 44), 0.8)
				used[g] = true
			end
		end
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
			p.part.Transparency = 0.25 + 0.75 * age
		end
	end
	if not on then
		table.clear(lastPrint)
		table.clear(lastRing)
	end
end

return Senses
