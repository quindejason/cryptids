--[[ The cold that runs out from El Silbón after his Chilling Whistle (Game/Chill). It lies low over the ground and is where it slows people at every moment: from him,
     Wave studs a second, out to Range. It stops at whatever is solid, as it does on the server, so that everybody can see why somebody behind a wall was spared.
     Whoever it caught breathes white for as long as they are slow. The ice at the edge of their own picture: Client/Lens. ]]
local Debris = game:GetService("Debris")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local A = View.Config.Cryptids.ElSilbon.Second
local SMOKE, SPARK = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local ARMS, GAP = 28, 3 -- places around the ring, studs from puff to puff

local Chill = {}
local look = RaycastParams.new()
look.FilterType, look.RespectCanCollide = Enum.RaycastFilterType.Exclude, true

function Chill.out(monster, from)
	look.FilterDescendantsInstances = View.actors()
	local chest = from
	local arms = {}
	for i = 1, ARMS do
		local a = i / ARMS * 2 * math.pi
		local way = Vector3.new(math.cos(a), 0, math.sin(a))
		local wall = workspace:Raycast(chest, way * A.Range, look)
		local at = View.make("Part", { Name = "Cold", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.new(2, 0.2, 2), CFrame = CFrame.new(from) }, workspace)
		local mist = View.make("ParticleEmitter", {
			Texture = SMOKE, Color = ColorSequence.new(Color3.fromRGB(176, 208, 236)), LightInfluence = 0.45, LightEmission = 0.18, Rate = 0, Lifetime = NumberRange.new(0.6, 1.3), Drag = 3,
			Speed = NumberRange.new(2, 7), SpreadAngle = Vector2.new(70, 70), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), Size = NumberSequence.new(1.6, 4.6),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(0.3, 0.62), NumberSequenceKeypoint.new(1, 1) }),
		}, at)
		local ice = View.make("ParticleEmitter", {
			Texture = SPARK, Color = ColorSequence.new(Color3.fromRGB(232, 244, 255)), LightInfluence = 0.35, LightEmission = 0.4, Rate = 0, Lifetime = NumberRange.new(0.4, 0.9), Drag = 2,
			Speed = NumberRange.new(5, 13), SpreadAngle = Vector2.new(40, 40), Acceleration = Vector3.new(0, -22, 0), Size = NumberSequence.new(0.22, 0.05), Rotation = NumberRange.new(0, 360),
		}, at)
		Debris:AddItem(at, 3)
		arms[i] = { way = way, at = at, mist = mist, ice = ice, reach = wall and wall.Distance or A.Range }
	end
	Sounds.at("EerieWind", from, 0.8, 130, 1.35)
	Sounds.at("IceCrack", from, 0.45, 90, 1.2)
	local start, done = os.clock(), 2
	while done < A.Range do
		local far = math.min((os.clock() - start) * A.Wave, A.Range)
		while done + GAP <= far do
			done += GAP
			for _, m in arms do
				if done < m.reach then
					local hit = workspace:Raycast(from + m.way * done + Vector3.new(0, 3, 0), Vector3.new(0, -22, 0), look)
					if hit then
						m.at.CFrame = CFrame.new(hit.Position + Vector3.new(0, 0.5, 0))
						m.mist:Emit(done > 18 and 2 or 1)
						m.ice:Emit(3)
					end
				end
			end
		end
		if far >= A.Range then
			break
		end
		task.wait()
	end
end

local breath = {} -- somebody chilled -> the white in front of their mouth
function Chill.step()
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
