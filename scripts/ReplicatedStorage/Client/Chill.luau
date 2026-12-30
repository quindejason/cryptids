--[[ The cold that runs out from El Silbón after his Chilling Whistle (Game/Chill). It lies low over the ground and is where it slows people at every moment: a long
     narrow strip straight ahead of him, Wave studs a second, out to Range. It stops at whatever is solid, as it does on the server, so that everybody can see why somebody behind a wall was spared.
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
	local wide = A.Wide[1] + (A.Wide[2] - A.Wide[1]) * far / A.Range -- as in Config.chill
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
	Sounds.at("EerieWind", from, 0.8, 130, 1.35)
	Sounds.at("IceCrack", from, 0.45, 90, 1.2)
	local start, done = os.clock(), 0
	while done < A.Range do
		local far = math.min((os.clock() - start) * A.Wave, A.Range)
		while done + GAP <= far do
			done += GAP
			for _, m in arms do
				local spot
				spot, m.last = ground(from, ahead, done, m.side, m.last)
				if spot then
					m.at.CFrame = CFrame.new(spot + Vector3.new(0, 0.5, 0))
					m.mist:Emit(1)
					m.ice:Emit(2)
				end
			end
		end
		if far >= A.Range then
			break
		end
		task.wait()
	end
end

-- While he whistles, on his own screen only: the two edges of the strip on the ground, so that he can aim it. They end where something solid stops the cold.
local STEP, edges, told = 2.5, {}, 0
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
	for side = -1, 1, 2 do
		local before, last = nil, from.Y - 3
		for far = STEP, A.Range, STEP do
			local spot
			spot, last = ground(from, ahead, far, side, last)
			n += 1
			local p = edges[n]
			if not p then
				p = View.make("Part", { Name = "ColdEdge", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Color = Color3.fromRGB(176, 214, 240), Transparency = 1 }, workspace)
				edges[n] = p
			end
			if spot and before and (spot - before).Magnitude < 2 * STEP then
				local a, b = before + UP * 0.25, spot + UP * 0.25
				p.Size = Vector3.new(0.12 + 0.2 * far / A.Range, 0.05, (b - a).Magnitude)
				p.CFrame, p.Transparency = CFrame.lookAt((a + b) / 2, b), 0.5 + 0.35 * far / A.Range -- fainter further away
			else
				p.Transparency = 1
			end
			before = spot
		end
	end
end

local breath = {} -- somebody chilled -> the white in front of their mouth
function Chill.step()
	aim()
	local t = workspace:GetServerTimeNow()
	for _, s in View.actors("Survivor") do
		local on = (s:GetAttribute("ChilledUntil") or 0) > t and s ~= View.char()
		if on and not breath[s] and s:FindFirstChild("Head") then
			breath[s] = View.make("ParticleEmitter", {
				Texture = SMOKE, Color = ColorSequence.new(Color3.fromRGB(226, 236, 244)), LightInfluence = 0.8, Rate = 14, Lifetime = NumberRange.new(0.5, 0.9), EmissionDirection = Enum.NormalId.Front,
				Speed = NumberRange.new(2, 4), SpreadAngle = Vector2.new(14, 14), Size = NumberSequence.new(0.25, 1.3), Rotation = NumberRange.new(0, 360),
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }),
			}, s.Head)
		elseif breath[s] and not on then
			breath[s].Enabled = false
			Debris:AddItem(breath[s], 1)
			breath[s] = nil
		end
	end
	for s in breath do
		if not s.Parent then
			breath[s] = nil
		end
	end
end

return Chill
