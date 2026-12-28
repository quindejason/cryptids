--!strict
--[[ Found by looking. A place that Kit:marker marked with "seen" has no sign over it until I have had it in view myself, near enough and with
     nothing in between. Then the sign is there for the rest of the round, on my screen only: the server knows nothing of it, so people call out
     what they have found. The monster's signs are not touched by this (Client/Hud).
       Seen.has(part)     may I see its sign?
       Seen.fresh(part)   1 in the moment it is found, falling to 0: the sign lands a little bigger ]]
local CollectionService = game:GetService("CollectionService")
local View = require(script.Parent.View)

local Seen = {}
local RANGE = 60 -- studs, where Kit:marker gives no other number
local LONG = 0.25 -- seconds in view: a flick of the head finds nothing
local EDGE = 0.06 -- of the picture: what only peeps in at the rim was not looked at
local EVERY = 0.1
local LANDS = 0.45

local found: { [BasePart]: number } = {}
local held: { [BasePart]: number } = {}
local last = 0
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Exclude
ray.RespectCanCollide = true

local function inView(camera: Camera, at: BasePart, range: number): boolean
	local eye = camera.CFrame.Position
	local size = at.Size.Magnitude / 2
	for _, up in { 0, math.max(1.2, at.Size.Y * 0.4) } do -- the middle, or its upper part over a wall
		local p = at.Position + Vector3.new(0, up, 0)
		local way = p - eye
		if way.Magnitude <= range then
			local v, inFront = camera:WorldToViewportPoint(p)
			local x, y = v.X / camera.ViewportSize.X, v.Y / camera.ViewportSize.Y
			if inFront and x > EDGE and x < 1 - EDGE and y > EDGE and y < 1 - EDGE then
				local hit = workspace:Raycast(eye, way, ray)
				if not hit or (hit.Position - p).Magnitude < size + 1.5 then -- its own body does not hide it
					return true
				end
			end
		end
	end
	return false
end

function Seen.has(at: BasePart): boolean
	local rule = at:GetAttribute("MarkerSeen")
	return rule == nil or rule ~= "never" and found[at] ~= nil
end

function Seen.fresh(at: BasePart): number
	local t = found[at]
	return t and math.clamp(1 - (os.clock() - t) / LANDS, 0, 1) or 0
end

function Seen.step()
	if not View.hunting() then -- a new round: the same boots and shrines stand there, and nobody has found them yet
		if next(found) or next(held) then
			table.clear(found)
			table.clear(held)
		end
		return
	end
	local now = os.clock()
	local gone = now - last
	if gone < EVERY then
		return
	end
	last = now
	local me = View.char()
	local camera = workspace.CurrentCamera
	if not me or not camera or me:GetAttribute("Role") == "Cryptid" then
		return
	end
	ray.FilterDescendantsInstances = View.actors()
	for _, thing in CollectionService:GetTagged("Marker") do
		local at = thing :: BasePart
		local rule = at:GetAttribute("MarkerSeen")
		if rule ~= nil and rule ~= "never" and not found[at] then
			if inView(camera, at, type(rule) == "number" and rule or RANGE) then
				held[at] = (held[at] or 0) + math.min(gone, EVERY * 2)
				if held[at] >= LONG then
					found[at], held[at] = now, nil
				end
			else
				held[at] = nil
			end
		end
	end
end

return Seen
