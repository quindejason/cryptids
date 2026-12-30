--[[ What can be climbed over, and how the body goes over it. Client/Vault does it for a player, Game/Bots for a bot, so both follow the same rules.
     Nothing has to be marked on a map, whatever stands in front of somebody is measured (Brady, 29 Dec 2026: "make sure most props that are low and for the
     purpose of counterplay are vaultable"): fences and walls, but also round logs and sloping rocks.
       Climb.find(root, hum, look, ignore)  { front, into, sill, thick, tall, land (where the root ends up), more } or nil
             more  so many times longer than a low, thin sill: high and deep things take their time
       Climb.at(at, from, kind, k)          where the root is, k = 0..1 of the way
       Climb.time(at, from, kind, speed, carries)   how many seconds it takes: the way at nine tenths of their speed (Config.Survivor.Vault.Keep), without breath the long one
       Climb.rest(at, from)                 where they stand afterwards: where it ends, or if something is in the way there now, the nearest place that is free
     As often as they like (Brady, 29 Dec 2026, 17:14 ET: "dont limit amount of times u can vault smth, that stuff gets balanced js by making vaults slow with no stamina and
     not letting stamina regen during vaults"): until then the same thing was closed after three times in 40 seconds
     It stays closed: higher than High, deeper than Deep, a window higher than Sill or in a wall thicker than Thick, no room above, nowhere to stand behind, and nowhere to go from
     there (a seat, or a gap under a stud: Brady, 29 Dec 2026, version 749). What is drawn on top of a low solid thing needs a body too: CinemaBuilders/Pipes, check DevTools/VaultRoom ]]
local S = require(script.Parent.Config).Survivor
local V = S.Vault
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis
local STEEP = 0.75 -- a rock may lean back this far, more is a slope one walks up
local HEIGHTS = { 1.35, 1.8, 2.5 }
local ASIDE = { 0, 0.45, -0.45, 0.9, -0.9 }

local Climb = {}
local solid, room = RaycastParams.new(), OverlapParams.new()
solid.FilterType, solid.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
room.FilterType, room.RespectCanCollide = Enum.RaycastFilterType.Exclude, true

-- GetPartBoundsInBox goes by the box round a mesh. Beside a rock or a leaning trunk that box is full although nothing is there, so this asks for the shape itself
local probe = Instance.new("Part")
probe.Name, probe.Anchored, probe.Transparency = "Probe", true, 1
probe.CanCollide, probe.CanQuery, probe.CanTouch, probe.CastShadow = false, false, false, false
local function full(cf, size)
	local near = workspace:GetPartBoundsInBox(cf, size, room)
	if #near == 0 then
		return false
	end
	for _, p in near do
		if not p:IsA("MeshPart") then
			return true
		end
	end
	probe.Size, probe.CFrame, probe.Parent = size, cf, workspace
	return #workspace:GetPartsInPart(probe, room) > 0
end

-- Is where they come down a place to go on from: not the seat of a chair, and not a gap between two things
local STAND = Vector3.new(1.4, 3.2, 0.2)
local WAYS = { 0, 90, -90, 45, -45 }
local function leads(ground, into)
	local thing, at = ground.Instance, ground.Position
	if thing ~= workspace.Terrain and (math.max(thing.Size.X, thing.Size.Z) < 5 or math.min(thing.Size.X, thing.Size.Z) < 3) then
		local lower = 0
		for i = 0, 3 do
			local side = CFrame.Angles(0, i * math.pi / 2, 0):VectorToWorldSpace(into) * 1.8
			if not workspace:Raycast(at + UP, side, solid) and not workspace:Raycast(at + side + UP * 2, -UP * 3, solid) then -- nothing beside it, and lower there
				lower += 1
			end
		end
		if lower >= 3 then
			return false
		end
	end
	for _, turn in WAYS do
		local way = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(into)
		if not workspace:Blockcast(CFrame.lookAlong(at + UP * 3.2, way), STAND, way, solid) then
			return true
		end
	end
	return false
end

local function measure(hit, foot, tall, high, deep)
	local into = -(hit.Normal * FLAT).Unit
	-- how high, and how deep
	local sill, thick = foot, nil
	local from = high + 0.8
	for d = 0.1, deep + 0.2, 0.3 do
		local p = hit.Position + into * d
		local top = workspace:Raycast(Vector3.new(p.X, foot + from, p.Z), -UP * (from - 1), solid)
		if top and top.Instance ~= workspace.Terrain then
			sill = math.max(sill, top.Position.Y)
			if sill - foot > high then
				return nil
			end
		elseif sill > foot then
			thick = d
			break
		end
	end
	if not thick or sill - foot < V.Low then
		return nil
	end
	-- Something close above it makes it a window, a counter or a shelf. Those keep the old measures: a house has the ways out it was built with
	local inside = workspace:Raycast(hit.Position * FLAT + into * thick / 2 + UP * (sill + 0.1), UP * V.Open, solid)
	if inside and (sill - foot > V.Sill or thick > V.Thick + 0.2) then
		return nil
	end
	-- a way through, and if need be a little to the side of where they look
	local right = into:Cross(UP)
	local size = Vector3.new(V.Room.X, V.Room.Y, 0.6)
	for _, aside in ASIDE do
		local mid = hit.Position * FLAT + right * aside + UP * (sill + 0.12 + size.Y / 2)
		local start = mid - into * 0.9
		if not workspace:Blockcast(CFrame.lookAlong(start, into), size, into * (0.9 + thick + V.Beyond), solid) and not full(CFrame.lookAlong(start, into), size) then
			local behind = mid + into * (thick + V.Beyond)
			local ground = workspace:Raycast(behind, -UP * (V.Drop + size.Y), solid)
			if ground and ground.Position.Y < sill - 0.8 and not full(CFrame.lookAlong(ground.Position + UP * 2.7, into), Vector3.new(1.6, 4.4, 1)) and leads(ground, into) then
				local y = math.max(ground.Position.Y, foot - 1.2) + tall
				return {
					front = hit.Position * FLAT + right * aside, into = into, sill = sill, thick = thick, tall = tall,
					land = behind * FLAT + UP * y,
					more = 1 + math.max(0, sill - foot - V.Sill) * V.Up + math.max(0, thick - V.Thick) * V.Across,
				}
			end
		end
	end
	return nil
end

function Climb.near(root) -- from so far they can start over it
	return V.Reach + (root.AssemblyLinearVelocity * FLAT).Magnitude * 0.07
end
function Climb.find(root, hum, look, ignore, ahead) -- ahead: look so many seconds further, for a prompt that comes in time
	local tall = hum.HipHeight + root.Size.Y / 2
	solid.FilterDescendantsInstances, room.FilterDescendantsInstances = ignore, ignore
	local floor = workspace:Raycast(root.Position, -UP * (tall + 6), solid)
	if not floor then
		return nil
	end
	local foot = floor.Position.Y
	local reach = Climb.near(root) + (root.AssemblyLinearVelocity * FLAT).Magnitude * (ahead or 0)
	local hit
	for _, h in HEIGHTS do
		local r = workspace:Raycast(Vector3.new(root.Position.X, foot + h, root.Position.Z), look * reach, solid)
		local lean = r and math.abs(r.Normal.Y)
		if r and lean < STEEP and (lean < 0.4 or r.Instance ~= workspace.Terrain) and (not hit or r.Distance < hit.Distance - 0.3) then
			hit = r
		end
	end
	if not hit then
		return nil
	end
	local into = -(hit.Normal * FLAT).Unit
	if into:Dot(look) < 0.55 then
		return nil
	end
	-- First as a window or a fence. Measured from higher up, the wall over a low window would count as the top of what is climbed
	return measure(hit, foot, tall, V.Sill, V.Thick) or measure(hit, foot, tall, V.High, V.Deep)
end

function Climb.speed(kind, speed, carries) -- how fast they go over it, and come out behind it. Tired: only the coming out
	if kind == "Fast" then
		return math.max(speed, S.Walk) * V.Keep
	elseif kind == "Tired" then
		return 3
	end
	return (kind == "Medium" and (S.Walk + S.Sprint) / 2 or S.Walk) * (carries and S.CarrySlow or 1) * V.Keep
end
function Climb.time(at, from, kind, speed, carries)
	if kind == "Tired" then
		return V.Tired * at.more * (carries and V.Carry or 1)
	end
	return math.max(V.Fast, ((at.land - from) * FLAT).Magnitude / Climb.speed(kind, speed, carries))
end

local function stands(p, into) -- is there room for a body whose root is at p
	return function(tall)
		return not full(CFrame.lookAlong(p - UP * (tall - 2.7), into), Vector3.new(1.4, 4.2, 1))
	end
end
function Climb.rest(at, from)
	if stands(at.land, at.into)(at.tall) then
		return at.land
	end
	local right = at.into:Cross(UP)
	for _, d in { at.into, right, -right, at.into * 2, at.into + right, at.into - right, right * 2, right * -2 } do
		local g = workspace:Raycast(at.land + d * 1.2 + UP, -UP * (at.tall + 4), solid)
		local p = g and g.Position + UP * at.tall
		if p and not workspace:Raycast(at.land, d * 1.2, solid) and stands(p, at.into)(at.tall) then
			return p
		end
	end
	return from
end

local function smooth(k)
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Climb.at(at, from, kind, k)
	local way = kind == "Tired" and k + 0.11 * math.sin(k * 2 * math.pi) or k -- only without breath do they hang on it for a moment
	local a, b = from * FLAT, at.land * FLAT
	local flat = a:Lerp(b, way)
	local gone = (flat - at.front):Dot(at.into) -- studs behind the front of the sill
	local start = (a - at.front):Dot(at.into)
	local over = math.max(at.sill + V.Over, math.max(from.Y, at.land.Y) + 0.35) -- over a bench they don't duck
	local y
	if gone < -0.2 then
		y = from.Y + (over - from.Y) * smooth((gone - start) / math.max(0.05, -0.2 - start)) -- in the middle of a jump that is down
	elseif gone < at.thick + 0.2 then
		y = over
	else
		local last = (b - at.front):Dot(at.into)
		y = over + (at.land.Y - over) * ((gone - at.thick - 0.2) / math.max(0.05, last - at.thick - 0.2)) ^ 1.6
	end
	return CFrame.lookAlong(flat + UP * y, at.into)
end

return Climb
