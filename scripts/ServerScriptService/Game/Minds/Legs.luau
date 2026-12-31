--[[ How a bot of a hunt walks (plan/BOT-HUNT.md). It heads for a point a few steps ahead on its way, not from corner to corner, and turns as fast as a body can: no zigzag, no stop at each corner.
       local legs = Legs.new(actor, { turn = degrees a second })
       legs:go(place, sprint)   again and again, as often as you like. The way is worked out anew only when the place has moved or something is in it
       legs:halt()              stand still        legs:near(d)  is it there    legs.lost  no way leads there
       legs:look(place or nil)  where its eyes go: head and torch on every screen (Client/Gait, Client/Bodies)
       legs:step(dt)            every frame ]]
local PathfindingService = game:GetService("PathfindingService")
local Actors = require(script.Parent.Parent.Actors)
local Bots = require(script.Parent.Parent.Bots)
local Combat = require(script.Parent.Parent.Combat)

local Legs = {}
Legs.__index = Legs
local FLAT = Vector3.new(1, 0, 1)
local studio = game:GetService("RunService"):IsStudio()

-- Can a body walk straight from here to there? Combat.freeWay looks 2.5 studs over the ground, and the walls of the yards are 2.4 high: the bots ran against them (Brady, 30 Dec 2026).
-- A ball as wide as the body, at the shins and at the chest, from the ground here to the ground there. from, to: on the ground
local params = RaycastParams.new()
params.FilterType, params.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local sorted = 0
local function clear(from, to)
	if os.clock() > sorted then
		sorted = os.clock() + 0.5
		local chars = {}
		for _, a in Actors.list do
			table.insert(chars, a.char)
		end
		params.FilterDescendantsInstances = chars
	end
	local way = to - from
	if (way * FLAT).Magnitude < 0.3 then
		return true
	end
	return not workspace:Spherecast(from + Vector3.new(0, 1.75, 0), 0.95, way, params) and not workspace:Spherecast(from + Vector3.new(0, 3.6, 0), 0.95, way, params)
end

function Legs.new(actor, o)
	local char = actor.char
	local hull = char:FindFirstChild("Hull")
	local beast = actor.role == "Cryptid"
	local self = setmetatable({
		a = actor, turn = math.rad(o.turn), beast = beast, points = {}, i = 1, at = 0, heading = actor.root.CFrame.LookVector * FLAT, yaw = 0, pitch = 0, still = 0,
		path = PathfindingService:CreatePath({
			AgentRadius = hull and hull.Size.X / 2 + 0.4 or 1.8, AgentHeight = hull and (char:GetAttribute("Passes") or hull.Size.Y + 1.9) or 5,
			AgentCanJump = not beast, WaypointSpacing = 4,
		}),
	}, Legs)
	if beast and hull then -- through a door it only just fits. With 0.4 of room it went into a house and stood there for the rest of the hunt: no way led out (measured 30 Dec 2026, 66 s)
		self.narrow = PathfindingService:CreatePath({ AgentRadius = hull.Size.X / 2 + 0.1, AgentHeight = char:GetAttribute("Passes") or hull.Size.Y + 1.9, AgentCanJump = false, WaypointSpacing = 3 })
	end
	self.level = PathfindingService:CreatePath({ AgentRadius = 1.8, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 })
	char:SetAttribute("Minded", not beast or nil) -- its head follows HeadYaw (Client/Gait)
	actor.hum.AutoRotate = false -- it turns itself, below
	pcall(function()
		actor.root:SetNetworkOwner(nil)
	end)
	if not beast and not actor.player then -- a motor turns it. Its CFrame set anew on every step arrived on the screens as tiny jumps: she slid (Brady, 30 Dec 2026, 16:28 ET: "the bot slides around")
		local hold, motor = Instance.new("Attachment"), Instance.new("AlignOrientation")
		hold.Name, motor.Name = "Turn", "Turns"
		motor.Mode, motor.Attachment0 = Enum.OrientationAlignmentMode.OneAttachment, hold
		motor.MaxTorque, motor.Responsiveness, motor.Enabled = 1e6, 60, false
		hold.Parent, motor.Parent = actor.root, actor.root
		self.motor = motor
	end
	return self
end

function Legs:feet()
	local a = self.a
	return a.root.Position - Vector3.new(0, a.hum.HipHeight + a.root.Size.Y / 2 - 1.3, 0)
end

local BESIDE = { Vector3.zero, Vector3.new(4, 0, 0), Vector3.new(-4, 0, 0), Vector3.new(0, 0, 4), Vector3.new(0, 0, -4) }
function Legs:plan(goal)
	if self.busy then
		return
	end
	self.busy, self.at = true, os.clock()
	task.spawn(function()
		local ok, path = false, nil
		for _, p in os.clock() < (self.noJump or 0) and { self.level, self.path } or { self.path, self.narrow } do
			for _, off in BESIDE do
				ok = pcall(p.ComputeAsync, p, self:feet(), goal + off) and p.Status == Enum.PathStatus.Success
				if ok then
					break
				end
			end
			path = p
			if ok then
				break
			end
		end
		self.busy = false
		if not self.goal then
			return
		end
		self.lost, self.planned = not ok, goal
		self.fails = ok and 0 or (self.fails or 0) + 1
		if self.beast and self.fails >= 4 then -- no way to four places one after the other: it is shut in
			self.fails = 0
			Bots.freed(self.a, goal)
		end
		if ok then
			local points, here, first = path:GetWaypoints(), self.a.root.Position, 1
			for i, w in points do -- it kept walking meanwhile
				if ((w.Position - here) * FLAT).Magnitude < ((points[first].Position - here) * FLAT).Magnitude then
					first = i
				end
			end
			self.points, self.i = points, math.min(first + 1, #points)
		end
	end)
end

function Legs:go(goal, sprint)
	self.goal = goal
	self.a.sprintHeld = sprint == true
	local since = os.clock() - self.at
	if not self.planned or (self.planned - goal).Magnitude > math.clamp((goal - self.a.root.Position).Magnitude * 0.2, 3, 12) and since > 0.35 or self.blocked and since > 0.5 then
		self.blocked = nil
		self:plan(goal)
	end
end

function Legs:straight(goal) -- whoever calls has looked: nothing stands between. No way is worked out
	self.goal, self.planned, self.points, self.i, self.at, self.lost, self.blocked = goal, goal, { { Position = goal, Action = Enum.PathWaypointAction.Walk } }, 1, os.clock(), false, nil
end

function Legs:halt()
	self.goal, self.planned, self.points = nil, nil, {}
	self.a.sprintHeld = false
end

function Legs:near(d)
	return self.goal ~= nil and ((self.goal - self.a.root.Position) * FLAT).Magnitude < d
end

function Legs:look(at)
	self.gaze = at
end

local function angle(from, to) -- to the left is more
	return math.atan2(from.Z * to.X - from.X * to.Z, from:Dot(to))
end

function Legs:step(dt)
	local a, now = self.a, os.clock()
	local root, hum = a.root, a.hum
	if not a.alive or root.Anchored or a.beingKilled or a.killing or a.windup or a.swing or a.hidden or self.climbing or a.pulled then
		hum:Move(Vector3.zero)
		self.heading = root.CFrame.LookVector * FLAT
		if self.motor then
			self.motor.Enabled = false
		end
		return
	end
	local here, wish = root.Position, nil
	if self.goal and #self.points > 0 and self.i <= #self.points then
		-- past every point it is already at. Never past one it has to climb to, and round a corner only once it can see the next
		local ground = self.beast and here or here - Vector3.new(0, hum.HipHeight + root.Size.Y / 2, 0)
		local function free(at)
			if self.beast then
				return Combat.freeWay(a, Vector3.new(at.X, here.Y, at.Z))
			end
			return clear(ground, at)
		end
		while self.i < #self.points do
			local point, off = self.points[self.i], ((self.points[self.i].Position - here) * FLAT).Magnitude
			if off >= 3 or not self.beast and (point.Action == Enum.PathWaypointAction.Jump or off > 1.2 and not free(self.points[self.i + 1].Position)) then
				break
			end
			self.i += 1
		end
		local w = self.points[self.i]
		if not self.beast and w.Action == Enum.PathWaypointAction.Jump and ((w.Position - here) * FLAT).Magnitude < 5 and now > (self.tryAt or 0) then
			self.climbing = true
			local far = ((w.Position - here) * FLAT).Magnitude > 2.5 and self.still < 0.2
			task.spawn(function()
				local ok, over = pcall(Bots.climb, a, w.Position)
				if ok and not over and far then -- not near enough to take hold of it
					self.climbing, self.tryAt = nil, now + 0.12
					return
				end
				if ok and not over and now > (self.noJump or 0) then -- nothing the game lets anybody climb: a way without a jump. It used to hop on the spot there, again and again
					self.noJump = now + 8
				elseif ok and not over then -- there is none
					a.climbs = os.clock() + 0.8
					hum.JumpHeight = 5
					hum.Jump = true
				end
				self.climbing, self.planned = nil, nil
				self.heading = root.CFrame.LookVector * FLAT
			end)
			if self.climbing then
				return
			end
		end
		-- a few steps ahead, as long as nothing stands between: that cuts the corners like a person does
		local aim, ahead = w.Position, 0
		for i = self.i + 1, math.min(self.i + 3, #self.points) do
			local p = self.points[i]
			ahead += 1
			if p.Action == Enum.PathWaypointAction.Jump or w.Action == Enum.PathWaypointAction.Jump and not self.beast or not free(p.Position) then
				break
			end
			aim = p.Position
			if ((aim - here) * FLAT).Magnitude < 3 then -- the way came back to where it already is
				self.i = i
			end
		end
		wish = (aim - here) * FLAT
		if self.i == #self.points and wish.Magnitude < 1.5 then
			wish = nil
		end
		local him = self.avoid and (self.avoid.Position - here) * FLAT
		if wish and him and him.Magnitude < 9 and him.Magnitude > 0.1 and wish.Magnitude > 0.1 and wish.Unit:Dot(him.Unit) > 0.35 then -- never into his arms: past him, on the side with more room
			local side, best = him.Unit:Cross(Vector3.yAxis), nil
			for _, s in { side, -side } do
				local to = (s - him.Unit * 0.45).Unit
				local room = to:Dot(wish.Unit) * 0.5
				if (not best or room > best[2]) and free((self.beast and here or ground + Vector3.new(0, 0.4, 0)) + to * 7) then
					best = { to, room }
				end
			end
			wish = best and best[1] * 8 or wish -- a wall on both sides: on along its way
		end
		if wish and self.aside and now < self.aside[2] then -- round what it was caught on
			wish = self.aside[1] * 6
		end
	end
	local gaze = self.gaze and (self.gaze - here) * FLAT
	local turnTo = wish and wish.Magnitude > 0.1 and wish.Unit or gaze and gaze.Magnitude > 0.5 and gaze.Unit or nil
	if turnTo then
		local by = angle(self.heading.Unit, turnTo)
		local most = self.turn * dt * (wish and 1 or 0.6)
		by = math.clamp(by * math.min(1, dt * 11), -most, most) -- quick at first, soft at the end
		self.heading = CFrame.Angles(0, by, 0):VectorToWorldSpace(self.heading.Unit) * FLAT
		if self.motor then
			self.motor.CFrame, self.motor.Enabled = CFrame.lookAlong(Vector3.zero, self.heading), true
		else
			root.CFrame = CFrame.lookAlong(here, self.heading)
		end
	end
	if wish then
		local off = math.abs(angle(self.heading.Unit, wish.Unit))
		hum:Move(self.heading.Unit * math.clamp(1.25 - off / 1.6, 0.25, 1)) -- slower round a sharp corner
		local ahead = (root.AssemblyLinearVelocity * FLAT):Dot(self.heading.Unit)
		local slow = self.beast and 1.2 or hum.WalkSpeed * 0.3 * math.clamp(1.25 - off / 1.6, 0.25, 1) -- sliding along a wall is being caught too
		self.still = ahead < slow and hum.WalkSpeed > 3 and self.still + dt or 0
		if self.still > (self.beast and 0.7 or 0.22) then -- caught on something: over it, or a step to the freer side and a new way
			self.blocked, self.still = true, 0
			self.caught = (self.caught or 0) + 1
			local spot = self.spot
			if spot and ((spot[1] - here) * FLAT).Magnitude < 4 and now - spot[2] < 6 then
				spot[2], spot[3] = now, spot[3] + 1
			else
				spot = { here, now, 1 }
				self.spot = spot
			end
			if self.beast then
				self.heading = CFrame.Angles(0, (math.random() < 0.5 and -1 or 1) * 1.1, 0):VectorToWorldSpace(self.heading.Unit) * FLAT
				if self.caught % 5 == 0 then
					task.spawn(Bots.freed, a, self.goal)
				end
			else
				local ground, best = here - Vector3.new(0, hum.HipHeight + root.Size.Y / 2 - 0.3, 0), nil
				for _, deg in { 50, -50, 90, -90, 135, -135 } do
					local to = CFrame.Angles(0, math.rad(deg), 0):VectorToWorldSpace(wish.Unit)
					if clear(ground, ground + to * 4) then
						best = to
						break
					end
				end
				self.aside = { best or -wish.Unit, now + 0.3 }
				if spot[3] >= 2 then
					self.climbing = true
					task.spawn(function()
						local ok, over = pcall(Bots.climb, a, here + wish.Unit * 4)
						if not (ok and over) and spot[3] >= 6 and self.goal then -- nothing helps: out of there
							spot[3] = 0
							Bots.freed(a, self.goal)
						end
						self.climbing, self.planned = nil, nil
						if ok and over then
							self.aside = nil
						end
						self.heading = root.CFrame.LookVector * FLAT
					end)
				end
			end
		end
	else
		hum:Move(Vector3.zero)
		self.still = 0
	end
	-- head and eyes: as far as a neck turns, and never at once
	local yaw, pitch = 0, 0
	if gaze and gaze.Magnitude > 0.5 then
		yaw = math.clamp(angle(self.heading.Unit, gaze.Unit), -1.3, 1.3)
		pitch = math.clamp(math.atan2(self.gaze.Y - here.Y - 1.5, gaze.Magnitude), -0.7, 0.6)
	end
	self.yaw += (yaw - self.yaw) * math.min(1, dt * 7)
	self.pitch += (pitch - self.pitch) * math.min(1, dt * 7)
	if now > (self.told or 0) then
		self.told = now + 0.1
		if a.player and not self.owned then -- only in tests, where a bot plays a player's body
			self.owned = true
			pcall(root.SetNetworkOwner, root, nil)
		end
		if studio then
			a.char:SetAttribute("Dbg", string.format("i%d/%d wish %s goal %s lost %s caught %s at %s", self.i, #self.points, wish and string.format("%.1f %.1f", wish.X, wish.Z) or "-", self.goal and tostring(self.goal - here) or "-", tostring(self.lost), tostring(self.caught), tostring(here)))
		end
		local char = a.char
		if self.beast then
			char:SetAttribute("Gaze", self.gaze or here + self.heading.Unit * 40 + Vector3.new(0, 1, 0))
		else
			char:SetAttribute("HeadYaw", math.round(self.yaw * 20) / 20)
			char:SetAttribute("Pitch", math.round(self.pitch * 20) / 20)
		end
	end
end

-- Which way its eyes point, for Senses
function Legs:eyes()
	return CFrame.Angles(0, self.yaw, 0):VectorToWorldSpace(self.heading.Unit)
end

return Legs
