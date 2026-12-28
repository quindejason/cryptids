--[[ Doors, lids and curtains that know where they are shut and open (attributes Shut and Open, from CinemaBuilders/Forge). They turn on their hinge instead of
     sliding through the frame; a curtain slides. Only on this screen: the server only says that one is ajar (Client/Boxes, Client/Hides).
       Hinge.at(shut, open, much)      where it stands, 0 = shut, 1 = open. Second value: where its hinge is, nil when it slides
       Hinge.move(door, much, long, dir)   moves it there in so many seconds, from wherever it is ]]
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Hinge = {}
local SLIDES = 0.2 -- radians. Less than that is no hinge
local moving, much, running = {}, setmetatable({}, { __mode = "k" }), nil

function Hinge.at(shut, open, t)
	local axis, angle = (open.Rotation * shut.Rotation:Inverse()):ToAxisAngle()
	if angle < SLIDES then
		return shut:Lerp(open, t), nil
	end
	local way = open.Position - shut.Position
	local along = axis * way:Dot(axis)
	way -= along
	local hinge = shut.Position + way / 2 + axis:Cross(way) * (0.5 / math.tan(angle / 2)) -- the line that stays where it is
	local rot = CFrame.fromAxisAngle(axis, angle * t)
	return rot * shut.Rotation + (hinge + rot * (shut.Position - hinge) + along * t), hinge
end

local function now(door, shut, open) -- some stand a little open from the start
	if much[door] then
		return much[door]
	end
	local _, all = (open.Rotation * shut.Rotation:Inverse()):ToAxisAngle()
	local _, part = (door.CFrame.Rotation * shut.Rotation:Inverse()):ToAxisAngle()
	if all >= SLIDES then
		return math.clamp(part / all, 0, 1)
	end
	return math.clamp((door.Position - shut.Position).Magnitude / math.max((open.Position - shut.Position).Magnitude, 0.01), 0, 1)
end

local function step()
	for door, m in moving do
		local t = math.min((os.clock() - m.since) / m.long, 1)
		local k = m.from + (m.to - m.from) * TweenService:GetValue(t, Enum.EasingStyle.Quad, m.dir)
		much[door] = k
		door.CFrame = Hinge.at(m.shut, m.open, k)
		if t >= 1 or not door.Parent then
			moving[door] = nil
		end
	end
	if not next(moving) and running then
		running:Disconnect()
		running = nil
	end
end

function Hinge.move(door, to, long, dir)
	local shut, open = door:GetAttribute("Shut"), door:GetAttribute("Open")
	if not (door:IsA("BasePart") and shut and open) then
		return
	end
	moving[door] = { shut = shut, open = open, from = now(door, shut, open), to = to, since = os.clock(), long = long, dir = dir or Enum.EasingDirection.Out }
	running = running or RunService.PreRender:Connect(step)
end

return Hinge
