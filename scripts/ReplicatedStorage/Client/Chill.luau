--[[ The cold that runs out from El Silbón after his Chilling Whistle (Game/Chill). It lies low over the ground and is where it slows people at every moment: a long
     slim cone straight ahead of him, Wave studs a second, out to Range. It stops at whatever is solid, as it does on the server, so that everybody can see why somebody behind a wall was spared.
     Whoever it caught breathes white for as long as they are slow. The ice at the edge of their own picture: Client/Lens. ]]
local Debris = game:GetService("Debris")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local A = View.Config.Cryptids.ElSilbon.Second
local SMOKE, SPARK = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local ARMS, GAP = 7, 3 -- places side by side in the strip, studs from puff to puff

local Chill = {}
local look = RaycastParams.new()
look.FilterType, look.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)

-- The ground so far ahead and so far to the side (-1 .. 1 of its width), nil where something solid keeps the cold away. last: the height of the ground before it
local function ground(from, ahead, far, side, last)
	local wide = View.Config.chillWide(far)
	local at = from + ahead * far + ahead:Cross(UP) * (side * wide)
	local hit = workspace:Raycast(Vector3.new(at.X, last + 4, at.Z), Vector3.new(0, -23, 0), look)
	if not hit or math.abs(hit.Position.Y + 3 - from.Y) > 25 then
		return nil, last
	end
	local chest = hit.Position + Vector3.new(0, 3, 0)
	return not workspace:Raycast(from, chest - from, look) and hit.Position or nil, hit.Position.Y
end

function Chill.out(monster, from, ahead)
	look.FilterDescendantsInstances = View.actors()
	local arms = {}
	for i = 1, ARMS do
		local at = View.make("Part", { Name = "Cold", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.new(1, 0.2, 1), CFrame = CFrame.new(from) }, workspace)
		local mist = View.make("ParticleEmitter", {
			Texture = SMOKE, Color = ColorSequence.new(Color3.fromRGB(150, 190, 226)), LightInfluence = 0.3, LightEmission = 0.12, Rate = 0, Lifetime = NumberRange.new(0.6, 1.3), Drag = 3,
			Speed = NumberRange.new(1, 3), SpreadAngle = Vector2.new(70, 70), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), Size = NumberSequence.new(1.2, 3),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.52), NumberSequenceKeypoint.new(0.3, 0.7), NumberSequenceKeypoint.new(1, 1) }),
		}, at)
		local ice = View.make("ParticleEmitter", {
			Texture = SPARK, Color = ColorSequence.new(Color3.fromRGB(232, 244, 255)), LightInfluence = 0.35, LightEmission = 0.4, Rate = 0, Lifetime = NumberRange.new(0.4, 0.9), Drag = 2,
			Speed = NumberRange.new(4, 10), SpreadAngle = Vector2.new(25, 25), Acceleration = Vector3.new(0, -22, 0), Size = NumberSequence.new(0.22, 0.05), Rotation = NumberRange.new(0, 360),
		}, at)
		Debris:AddItem(at, 3.5)
		arms[i] = { side = (i - 1) / (ARMS - 1) * 2 - 1, last = from.Y - 3, at = at, mist = mist, ice = ice }
	end
	-- The front itself: a bank of cold as high as a man with a pale light in it, so that nobody misses it going out, whoever sent it (Brady, 30 Dec: "I didn't even see the chilling whistle fire")
	local front = View.make("Part", { Name = "ColdFront", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.new(6, 3, 1), CFrame = CFrame.lookAlong(from, ahead) }, workspace)
	local lamp = View.make("PointLight", { Color = Color3.fromRGB(150, 205, 255), Range = 24, Brightness = 2.2, Shadows = false }, front)
	local bank = View.make("ParticleEmitter", {
		Texture = SMOKE, Color = ColorSequence.new(Color3.fromRGB(196, 224, 250)), LightInfluence = 0.35, LightEmission = 0.1, Rate = 0, Lifetime = NumberRange.new(0.35, 0.8), Drag = 4,
		Speed = NumberRange.new(2, 6), SpreadAngle = Vector2.new(50, 50), EmissionDirection = Enum.NormalId.Front, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60), Size = NumberSequence.new(2, 4.6),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.62), NumberSequenceKeypoint.new(0.35, 0.78), NumberSequenceKeypoint.new(1, 1) }),
		Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
	}, front)
	Debris:AddItem(front, 3.5)
	Sounds.at("EerieWind", from, 0.8, 130, 1.35)
	Sounds.at("IceCrack", from, 0.45, 90, 1.2)
	local start, done = os.clock(), 0
	while done < A.Range do
		local far = math.min((os.clock() - start) * A.Wave, A.Range)
		while done + GAP <= far do
			done += GAP
			local open, low, high = false, 1, -1 -- low, high: which part of its width still gets through here
			for _, m in arms do
				local spot
				if done <= View.Config.chillFar(m.side) then
					spot, m.last = ground(from, ahead, done, m.side, m.last)
				end
				if spot then
					open, low, high = true, math.min(low, m.side), math.max(high, m.side)
					m.at.CFrame = CFrame.new(spot + Vector3.new(0, 0.5, 0))
					m.mist:Emit(1)
					m.ice:Emit(2)
				end
			end
			if open then
				local wide = View.Config.chillWide(done)
				front.CFrame = CFrame.lookAlong(from + ahead * done + ahead:Cross(UP) * (wide * (low + high) / 2), ahead)
				front.Size = Vector3.new(math.max(1, wide * (high - low)), 3, 1)
				bank:Emit(math.clamp(math.round(wide * (high - low) * 0.6), 1, 10)) -- as thick in a gap as over the whole width, and as far out as at his mouth
			end
		end
		if far >= A.Range then
			break
		end
		task.wait()
	end
	for k = 1, 12 do
		lamp.Brightness = 2.2 * (1 - k / 12)
		task.wait()
	end
end

-- It has reached somebody: ice bursts off them, and they are white and blue for as long as they are slow
local function frozen(s)
	local root = s.PrimaryPart
	if not root then
		return
	end
	local burst = View.make("ParticleEmitter", {
		Texture = SPARK, Color = ColorSequence.new(Color3.fromRGB(226, 242, 255)), LightInfluence = 0.2, LightEmission = 0.7, Rate = 0, Lifetime = NumberRange.new(0.5, 1), Drag = 3,
		Speed = NumberRange.new(8, 17), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, -24, 0), Size = NumberSequence.new(0.5, 0.08), Rotation = NumberRange.new(0, 360),
	}, root)
	local cloud = View.make("ParticleEmitter", {
		Texture = SMOKE, Color = ColorSequence.new(Color3.fromRGB(206, 230, 252)), LightInfluence = 0.2, LightEmission = 0.25, Rate = 9, Lifetime = NumberRange.new(0.6, 1.1), Drag = 3,
		Speed = NumberRange.new(1, 3), SpreadAngle = Vector2.new(180, 180), Rotation = NumberRange.new(0, 360), Size = NumberSequence.new(1.2, 3.2),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }),
	}, root)
	burst:Emit(36)
	cloud:Emit(8)
	Sounds.at("IceCrack", root, 1, 120)
	if View.role() == "Cryptid" then -- his own sign for it, which drains away and goes out behind walls: Client/Caught
		return { cloud }
	end
	local skin = View.make("Highlight", { Adornee = s, FillColor = Color3.fromRGB(150, 206, 255), FillTransparency = 0.68, OutlineColor = Color3.fromRGB(226, 242, 255), OutlineTransparency = 0.35, DepthMode = Enum.HighlightDepthMode.Occluded }, s)
	Debris:AddItem(burst, 2)
	return { skin, cloud }
end

-- While he whistles, on his own screen only: the two edges of the strip on the ground, so that he can aim it, and a line across where it ends (Brady, 30 Dec 2026, 20:17 ET: "the range seems to be
-- infinite": the edges faded away and nothing said how far it goes). They end where something solid stops the cold.
local STEP, TIP, edges, told = 2.5, 14, {}, 0
local Action = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("Action")
local function aim()
	local me = View.char()
	local on = me and me.PrimaryPart and View.role() == "Cryptid" and me:GetAttribute("CryptidId") == "ElSilbon" and me:GetAttribute("Casting") and me:GetAttribute("CastSecond")
	local eye = workspace.CurrentCamera.CFrame
	local ahead = on and eye.LookVector * FLAT
	if not on or ahead.Magnitude < 0.05 then
		for _, p in edges do
			p.Transparency = 1
		end
		return
	end
	look.FilterDescendantsInstances = View.actors()
	ahead = ahead.Unit
	if os.clock() - told > 0.04 then -- the server lets it go where this screen looks, not where his body has turned to by then
		told = os.clock()
		Action:FireServer("Point", { eye = eye.Position, look = eye.LookVector })
	end
	local from, n = me.PrimaryPart.Position, 0
	local function line(a, b, wide, fade)
		n += 1
		local p = edges[n]
		if not p then
			p = View.make("Part", { Name = "ColdEdge", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Color = Color3.fromRGB(176, 214, 240), Transparency = 1 }, workspace)
			edges[n] = p
		end
		if a and b and (a - b).Magnitude < 2 * STEP then
			a, b = a + UP * 0.25, b + UP * 0.25
			p.Size = Vector3.new(wide, 0.05, (b - a).Magnitude)
			p.CFrame, p.Transparency = CFrame.lookAt((a + b) / 2, b), fade
		else
			p.Transparency = 1
		end
	end
	local ends = {} -- the height of the ground at the far end, left and right
	for side = -1, 1, 2 do
		local before, last = nil, from.Y - 3
		local most = View.Config.chillFar(side)
		for i = 1, math.ceil(most / STEP) do
			local far = math.min(i * STEP, most)
			local spot
			spot, last = ground(from, ahead, far, side, last)
			line(before, spot, 0.12 + 0.2 * far / A.Range, 0.5 + 0.2 * far / A.Range) -- a little fainter further away
			before = spot
		end
		ends[side] = last
	end
	local before
	for i = 0, TIP do -- the round end
		local side = math.sin((i / TIP - 0.5) * math.pi)
		local spot = ground(from, ahead, View.Config.chillFar(side), side, ends[side < 0 and -1 or 1])
		if i > 0 then
			line(before, spot, 0.3, 0.45)
		end
		before = spot
	end
end

local cold = {} -- the same -> what frozen() put on them
local breath = {} -- somebody chilled -> the white in front of their mouth
function Chill.step()
	aim()
	local t = workspace:GetServerTimeNow()
	for _, s in View.actors("Survivor") do
		local on = (s:GetAttribute("ChilledUntil") or 0) > t and s ~= View.char()
		if on and not breath[s] and s:FindFirstChild("Head") then
			cold[s] = frozen(s)
			breath[s] = View.make("ParticleEmitter", {
				Texture = SMOKE, Color = ColorSequence.new(Color3.fromRGB(226, 236, 244)), LightInfluence = 0.8, Rate = 14, Lifetime = NumberRange.new(0.5, 0.9), EmissionDirection = Enum.NormalId.Front,
				Speed = NumberRange.new(2, 4), SpreadAngle = Vector2.new(14, 14), Size = NumberSequence.new(0.25, 1.3), Rotation = NumberRange.new(0, 360),
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }),
			}, s.Head)
		elseif breath[s] and not on then
			for _, x in cold[s] or {} do
				if x:IsA("Highlight") then
					x:Destroy()
				else
					x.Enabled = false
					Debris:AddItem(x, 1.2)
				end
			end
			cold[s] = nil
			breath[s].Enabled = false
			Debris:AddItem(breath[s], 1)
			breath[s] = nil
		end
	end
	for s in breath do
		if not s.Parent then
			breath[s], cold[s] = nil, nil
		end
	end
end

return Chill
