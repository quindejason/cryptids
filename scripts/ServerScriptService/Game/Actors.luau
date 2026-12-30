-- Everyone in the round, players and bots alike, is an "actor". The server owns
-- all of this; clients only see the attributes on each character.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Moves = require(ReplicatedStorage.Shared.Moves)
require(ReplicatedStorage.Shared.Balance) -- the sliders of the F2 menu change Config
local Avatars = require(script.Parent.Avatars)
local Apart = require(script.Parent.Apart)
local Storm = require(ReplicatedStorage.Shared.Storm)
local State = require(script.Parent.World).State

local Actors = { list = {}, onDeath = nil }

-- A monster's simple shape (Hull) begins at its hips, so it walked through tables, boats and cupboards (Brady, 26 Dec: "make sure big
-- foot gets stopped by things too short"). An upright roller at the height of its shins stops at them. What is lower than STEP it steps over.
-- It was a ball: the ball slid up over the edge of every fence up to 3.5 studs, so monsters walked over what survivors climb, without a jump
-- (measured 27 Dec 2026). A flat underside stops at everything from STEP up. Nobody jumps over an obstacle any more, survivors climb (Client/Vault).
local STEP = Config.Hop.Step
local function stoops(char) -- it gets through every door a person gets through (Config.Stoop). The Loch Ness Monster has nothing to bend
	local hull, tall = char:FindFirstChild("Hull"), char:GetAttribute("Tall")
	local weld = hull and hull:FindFirstChildOfClass("Weld")
	if not weld or not tall or char:GetAttribute("CryptidId") == "LochNess" then
		return
	end
	char:SetAttribute("Slim", math.min(hull.Size.X, hull.Size.Z)) -- as wide as it was built (shins)
	local girth = Config.Girth[char:GetAttribute("CryptidId")] or Config.Girth.Any
	hull.Size = Vector3.new(math.max(hull.Size.X, girth), hull.Size.Y, math.max(hull.Size.Z, girth))
	local over = weld.C0.Y + hull.Size.Y / 2 + tall - Config.Stoop
	if over > 0 and over < hull.Size.Y - 1 then
		hull.Size -= Vector3.new(0, over, 0)
		weld.C0 *= CFrame.new(0, -over / 2, 0)
	end
	char:SetAttribute("Passes", weld.C0.Y + hull.Size.Y / 2 + tall) -- so high a way has to be (Game/Bots)
end
local function shins(char)
	local hull, root, tall = char:FindFirstChild("Hull"), char.HumanoidRootPart, char:GetAttribute("Tall")
	if not hull or not tall or char:FindFirstChild("Shins") then
		return
	end
	local wide, slim = math.min(hull.Size.X, hull.Size.Z), char:GetAttribute("Slim") or 2
	local p = Instance.new("Part")
	local under = root.CFrame:PointToObjectSpace(hull.Position).Y + tall - hull.Size.Y / 2 -- where the hull begins, above the ground
	-- One roller from its shins to where the hull ends. The hull itself was a box: wide enough for the body, its corners would catch on every doorpost
	local high = under + hull.Size.Y - STEP
	hull.CanCollide = false
	local weighs = 0.7 * (slim / wide) ^ 2 * math.max(slim, under - STEP + 0.4) / high -- as heavy as before
	p.Name, p.Shape, p.Size = "Shins", Enum.PartType.Cylinder, Vector3.new(high, wide, wide)
	p.Transparency, p.CastShadow, p.Massless, p.CanQuery, p.CanTouch = 1, false, false, false, false -- Massless: Bigfoot and the Yeti went straight through 3.5 studs of fence
	p.CustomPhysicalProperties, p.CollisionGroup = PhysicalProperties.new(math.max(weighs, 0.05), 0, 0, 100, 1), hull.CollisionGroup
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = root, p
	weld.C0 = CFrame.new(0, STEP + high / 2 - tall, 0) * CFrame.Angles(0, 0, math.pi / 2)
	p.CFrame = root.CFrame * weld.C0
	weld.Parent = p
	p.Parent = char
end

-- The same for a survivor: whoever doesn't climb a bench (Client/Vault) goes round it. Lower than Hop.Knee they step over
local KNEE, SHIN = Config.Hop.Knee, 1.6 -- SHIN: how wide. Narrower and the legs have already lifted them before it touches (measured 28 Dec 2026)
local function knees(char, hum, root)
	if char:FindFirstChild("Shins") then
		return
	end
	local tall = hum.HipHeight + root.Size.Y / 2
	local high = math.max(0.4, tall - KNEE)
	local p = Instance.new("Part")
	p.Name, p.Shape, p.Size = "Shins", Enum.PartType.Cylinder, Vector3.new(high, SHIN, SHIN)
	p.Transparency, p.CastShadow, p.Massless, p.CanQuery, p.CanTouch = 1, false, true, false, false
	p.CustomPhysicalProperties, p.CollisionGroup = PhysicalProperties.new(0.7, 0, 0, 100, 1), root.CollisionGroup
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = root, p
	weld.C0 = CFrame.new(0, KNEE + high / 2 - tall, 0) * CFrame.Angles(0, 0, math.pi / 2)
	p.CFrame = root.CFrame * weld.C0
	weld.Parent = p
	p.Parent = char
end

function Actors.add(char, role, player, name)
	local hum = char:WaitForChild("Humanoid")
	local actor = {
		char = char,
		hum = hum,
		root = char:WaitForChild("HumanoidRootPart"),
		player = player,
		name = name,
		role = role,
		alive = true,
		frozen = true,
		mods = {}, -- name -> { add = studs per second, untilTime = os.clock() }
		slowUntil = 0,
		-- survivors
		stamina = 1,
		sprintHeld = false,
		tired = 0,
		flares = 0, -- and bandages: Shared/Pack
		helps = 0,
		safe = false, -- true: nothing can catch them (Dev)
		carrying = nil,
		warmth = 1,
		-- cryptid
		stunnedUntil = 0,
		immuneUntil = 0,
		attackAt = 0,
		abilityAt = 0,
		slowMissUntil = 0,
	}
	char:SetAttribute("Role", role)
	char:SetAttribute("Alive", true)
	char:SetAttribute("DisplayName", name)
	if role == "Survivor" then
		char:SetAttribute("Stamina", 1)
		char:SetAttribute("LightOn", true)
		char:SetAttribute("Pitch", 0)
		char:SetAttribute("Flares", 0)
		char:SetAttribute("Sprinting", false)
		knees(char, hum, actor.root)
		Apart.person(char)
	else
		local info = Config.Cryptids[State:GetAttribute("Cryptid")]
		if info and info.Swim then -- it walks along the bed and Client/Serpent draws it at the surface. The engine's own swimming can't climb a bank
			char:SetAttribute("Swims", true) -- Client/Eyes does the same for a player
		end
		if not (info and info.Swim) then
			stoops(char)
			shins(char)
			Apart.monster(char, State:GetAttribute("Cryptid"))
		end
		hum.MaxHealth = 1e6
		hum.Health = 1e6
	end
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.WalkSpeed = 0
	hum.UseJumpPower = false -- a monster built here comes with JumpPower 50, and then JumpHeight means nothing: all of them jumped over 6 studs (measured 27 Dec 2026)
	hum.JumpHeight = 0
	hum.BreakJointsOnDeath = false
	hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false) -- nobody trips on a steep bank and slides back. Client/Eyes does the same for a player
	hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	hum:SetStateEnabled(Enum.HumanoidStateType.Swimming, false) -- nobody swims, they wade (Config.Water)
	hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, player == nil) -- a survivor's bot still gets over a fence that way (Game/Bots)
	actor.died = hum.Died:Connect(function()
		Actors.kill(actor)
	end)
	table.insert(Actors.list, actor)
	return actor
end

function Actors.byPlayer(player)
	for _, a in Actors.list do
		if a.player == player and not a.home then -- home: back in the lobby (Round, goHome)
			return a
		end
	end
	return nil
end

function Actors.chars() -- every body there is: for rays that look for walls and ground
	local out = {}
	for _, a in Actors.list do
		table.insert(out, a.char)
	end
	return out
end
function Actors.survivors()
	local out = {}
	for _, a in Actors.list do
		if a.role == "Survivor" and a.alive then
			table.insert(out, a)
		end
	end
	return out
end

function Actors.cryptid()
	for _, a in Actors.list do
		if a.role == "Cryptid" then
			return a
		end
	end
	return nil
end

-- The joints let go and the body crumples where it was dropped. Once it lies still it stays
-- there, and nobody trips over it.
local function goLimp(char)
	local ends = char:GetAttribute("Ends")
	if ends then -- frozen where they lie, in a basket, or dust: nothing falls over
		for _, d in char:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CollisionGroup = "CryptidSkin"
			end
			if ends ~= "still" and (d:IsA("BasePart") or d:IsA("Decal")) then
				d:SetAttribute("Whole", d.Transparency) -- the closing film shows them once more (Client/Closing, copy)
				d.Transparency = 1
			end
		end
		return
	end
	for _, d in char:GetDescendants() do
		if d:IsA("AnimationConstraint") and d.Name ~= "Root" then
			d.Enabled = false
		end
	end
	task.wait(5)
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CollisionGroup = "CryptidSkin" -- bumps into nothing
		end
	end
end

-- Dragged out of a hiding place a moment ago (Game/Hides.rip): barely moves, and neither climbs, hides nor throws anything
function Actors.staggers(a)
	return os.clock() < (a.staggers or 0)
end

function Actors.kill(actor)
	if not actor.alive then
		return
	end
	actor.alive = false
	actor.char:SetAttribute("Alive", false)
	actor.char:SetAttribute("LightOn", false)
	actor.char:SetAttribute("Sprinting", false)
	if actor.hum.Health > 0 then
		actor.hum.Health = 0
	end
	if actor.role == "Survivor" then
		if not actor.late then -- the Skinwalker: nobody is told yet (Combat, tell)
			State:SetAttribute("Alive", #Actors.survivors())
		end
		task.spawn(goLimp, actor.char)
	end
	if Actors.onDeath then
		Actors.onDeath(actor)
	end
end

-- A player who leaves counts as gone, so the round can still end.
function Actors.left(player)
	local actor = Actors.byPlayer(player)
	if actor then
		Actors.leave(actor)
	end
end
-- quit = somebody who was still in it left: there is less to do for the others (Game/Anywhere). Not whoever was caught, being killed, or away already
function Actors.leave(actor)
	actor.quit = actor.role == "Survivor" and actor.alive and not actor.beingKilled and not actor.char:GetAttribute("Out") or nil
	actor.gone = true
	Actors.kill(actor)
end

function Actors.clear()
	for _, a in Actors.list do
		a.died:Disconnect()
		if not a.player or a.home then
			a.char:Destroy()
		end
	end
	table.clear(Actors.list)
end

local function setAttr(char, name, value)
	if char:GetAttribute(name) ~= value then
		char:SetAttribute(name, value)
	end
end

-- Is there more than a puddle over its feet? Only the Loch Ness Monster asks.
local wet = RaycastParams.new()
wet.FilterType, wet.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
-- How high the water stands where somebody is in it, or nil.
function Actors.surface(a)
	local at = a.root.Position
	local hit = workspace:Raycast(at + Vector3.new(0, 14, 0), Vector3.new(0, -24, 0), wet)
	if hit and hit.Material == Enum.Material.Water and hit.Position.Y > at.Y - a.hum.HipHeight - a.root.Size.Y / 2 + 1.6 then
		return hit.Position.Y
	end
	return nil
end
function Actors.inWater(a)
	return Actors.surface(a) ~= nil
end
-- How deep somebody stands in water, in studs over their feet. The ground's water, and parts with the tag Wet (a ditch that has been filled)
local WATER = Config.Water
function Actors.depth(a, now)
	if now < (a.depthAt or 0) then
		return a.depth
	end
	a.depthAt, a.depth = now + 0.15, 0
	local at = a.root.Position
	local feet = at.Y - a.hum.HipHeight - a.root.Size.Y / 2
	wet.FilterDescendantsInstances = { workspace.Terrain, table.unpack(CollectionService:GetTagged("Wet")) }
	local hit = workspace:Raycast(Vector3.new(at.X, feet + 8, at.Z), Vector3.new(0, -8, 0), wet)
	wet.FilterDescendantsInstances = { workspace.Terrain }
	if hit and (hit.Material == Enum.Material.Water or hit.Instance:HasTag("Wet")) then
		a.depth = math.max(0, hit.Position.Y - feet)
	end
	return a.depth
end

-- Down on their knees they fit under low things (Client/Bodies bends them, and the lower body is lower for the walls too).
-- Nobody can stand up where there is something over their head.
local above = RaycastParams.new()
above.FilterType, above.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local DOWN = 1.16 -- studs their hips come down. The pose in Client/Bodies bends the legs by just as much
function Actors.crouch(a, want)
	if want == (a.crouch == true) or a.role ~= "Survivor" and not a.mask then
		return true
	end
	if not want then
		local chars = {}
		for _, o in Actors.list do
			table.insert(chars, o.char)
		end
		above.FilterDescendantsInstances = chars
		if workspace:Spherecast(a.root.Position, 0.7, Vector3.new(0, DOWN + a.root.Size.Y / 2 + 0.4, 0), above) then
			return false
		end
	end
	a.legs = a.legs or a.hum.HipHeight
	a.crouch = want
	a.hum.HipHeight = want and a.legs - DOWN or a.legs
	local shin = a.role == "Survivor" and a.char:FindFirstChild("Shins")
	if shin then -- they stay as high above the ground
		shin.Weld.C0 += Vector3.new(0, want and DOWN or -DOWN, 0)
	end
	Avatars.low(a.char, want)
	a.char:SetAttribute("Crouch", want or nil)
	return true
end

local function survivorSpeed(a, dt, now)
	local S = Config.Survivor
	if a.crouch and not a.hidden and (a.sprintHeld or not a.wantLow or a.beingKilled) then -- running gets them up
		a.wantLow = a.wantLow and not a.sprintHeld
		Actors.crouch(a, false)
	end
	local moving = a.hum.MoveDirection.Magnitude > 0.1 or a.root.AssemblyLinearVelocity.Magnitude > 3
	local running = a.sprintHeld and moving and not a.working and not a.crouch and not a.holding and not a.leading -- leading: a goat on a rope (Scenarios/Chupacabra)
	if a.stamina == 0 then
		a.puffed = true
	elseif a.stamina >= S.SecondWind then
		a.puffed = false
	end
	local sprinting = running and not a.puffed
	if sprinting then
		a.stamina = math.max(0, a.stamina - dt / S.SprintSeconds)
		a.tired = now + S.RecoverDelay
	elseif now > a.tired and not a.overAt then -- no breath comes back on the way over something (Brady, 29 Dec 2026)
		local lost = now < (a.lostUntil or 0) -- it doesn't know where they are: time to breathe
		a.stamina = math.min(1, a.stamina + dt / S.RecoverSeconds * (running and 0.5 or a.crouch and not a.hidden and S.Low or 1) * (lost and 2 or 1))
	end
	setAttr(a.char, "Sprinting", sprinting)
	setAttr(a.char, "Puffed", a.puffed or nil) -- Client/Vault: out of breath they climb slowly, however they come
	setAttr(a.char, "Stamina", math.round(a.stamina * 50) / 50)
	local speed = sprinting and S.Sprint or running and S.Jog or a.crouch and S.Crouch or S.Walk
	if a.carrying then
		speed *= S.CarrySlow
	end
	if a.holding and not a.hidden then -- Game/Breath
		speed = math.min(speed, S.Walk * Config.Breath.Pace)
	end
	return speed
end

function Actors.step(dt)
	local now = os.clock()
	for _, a in Actors.list do
		if not a.alive then
			continue
		end
		if a.overAt and now > a.overAt then -- the climb is over (Round, Actions.Vault)
			a.overAt = nil
			a.char:SetAttribute("VaultFor", nil)
		end
		Apart.step(a, now)
		local held = a.frozen or a.beingKilled or a.killing or a.windup or now < a.stunnedUntil
		local speed
		if a.role == "Survivor" or a.mask then -- mask: the Skinwalker as somebody else (Game/Disguise)
			speed = survivorSpeed(a, dt, now)
			if a.mask then
				setAttr(a.char, "Winded", false)
			end
		else
			local info = Config.Cryptids[State:GetAttribute("Cryptid")]
			speed = (info.Swim and Actors.inWater(a) and info.Swim or info.Speed) * Config.group("Pace", State:GetAttribute("Survivors"), State:GetAttribute("Cryptid")) + (info.Gust and info.Gust * Storm.gust() or 0)
			if now < a.slowMissUntil then
				speed *= 0.5
			end
			if now < (a.tameUntil or 0) then -- what he can't stand (Game/Charms)
				speed *= a.tame
			end
			if info.Downhill then
				local v = a.root.AssemblyLinearVelocity
				local ahead = (v * Vector3.new(1, 0, 1)).Magnitude
				local steep = ahead > 7 and -v.Y / ahead or 0
				a.steep = (a.steep or 0) + (math.clamp(steep, -0.6, 0.6) - (a.steep or 0)) * math.min(1, dt * 5) -- not for one step or a jump
				if a.steep > info.Downhill.Steep then
					a.hairUntil = now + info.Downhill.Stay
				end
				local down = now < (a.hairUntil or 0)
				speed *= down and info.Downhill.Pace or 1
				setAttr(a.char, "HairDown", down)
			end
			if info.Winded then -- a long chase takes his breath away
				local w = info.Winded
				if a.killing then
					a.spent = true
				elseif a.spent then -- and so does a kill: the others get a head start
					a.spent, a.windedUntil = nil, now + math.max(0, w.Kill - Moves.slower(a.char:GetAttribute("CryptidId"))) -- the longer finisher is part of that head start
				end
				if now < (a.windedUntil or 0) then
					speed = math.min(speed, w.Speed)
				else
					local chasing = false
					if a.root.AssemblyLinearVelocity.Magnitude > 8 then
						for _, s in Actors.survivors() do
							chasing = chasing or s.chaseFrom ~= nil -- Combat.look
						end
					end
					a.effort = math.max(0, (a.effort or 0) + (chasing and dt or -dt))
					if a.effort >= w.After then
						a.effort, a.windedUntil = 0, now + w.Seconds
					end
				end
				setAttr(a.char, "Winded", now < (a.windedUntil or 0))
			end
			setAttr(a.char, "Stunned", now < a.stunnedUntil)
		end
		for name, mod in a.mods do
			if now < mod.untilTime then
				-- A burst of speed (hurt, got away) gets them up once. Whoever goes down again after that creeps: nobody is low and fast at the same time (Brady, 30 Dec 2026)
				local rush = mod.add > 0 and a.crouch and not a.hidden and (a.role == "Survivor" or a.mask ~= nil)
				if rush and not mod.up then
					mod.up, a.wantLow = true, false
					Actors.crouch(a, false)
				end
				if not rush then
					speed += mod.add
				end
			else
				a.mods[name] = nil
			end
		end
		speed = math.max(speed, 0)
		if a.role == "Cryptid" and not a.mask then
			speed = math.min(speed, Config.Fastest)
		end
		local wading = Actors.depth(a, now) > WATER.From and not (a.role ~= "Survivor" and Config.Cryptids[State:GetAttribute("Cryptid")].Swim)
		setAttr(a.char, "Wading", wading or nil)
		if wading then
			speed *= WATER.Pace
		end
		if now < a.slowUntil then
			speed *= 0.55
		end
		if Actors.staggers(a) then
			speed *= Config.Hide.Pace
		end
		if a.turning then -- the Skinwalker unfolds
			if now < a.turning then
				speed = Config.Cryptids.Double.Ability.Crawl
			else
				a.turning = nil
			end
		end
		speed = a.under and a.under * (now < (a.tameUntil or 0) and a.tame or 1) or speed -- the Yeti under the snow (Game/Burrow)
		speed *= a.pace or 1 -- on Krampus's chain, both of them
		if held then
			speed = a.away or 0 -- away = out of the film, in the Archive (Game/Skip)
		end
		if math.abs(a.hum.WalkSpeed - speed) > 0.05 then
			a.hum.WalkSpeed = speed
		end
		local jump = now < (a.climbs or 0) and not held and 5 or Config.Hop.Survivor -- a bot over a fence (Game/Bots). Nobody else jumps
		if a.hum.JumpHeight ~= jump then
			a.hum.JumpHeight = jump
		end
	end
end

return Actors
