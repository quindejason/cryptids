-- Venezuela, 1974: find the bones he left on the doorsteps and bury them in his father's grave.
-- There are always more bones than are needed, a bone he guards turns up somewhere else, and he doesn't dare to
-- go near the grave. So he can't win by standing still. Then his seven notes, and he can count his bones in peace: none is missing. The design: plan/our-four/2-el-silbon.md
local Actors = require(script.Parent.Parent.Actors)
local Combat = require(script.Parent.Parent.Combat)
local Ward = require(script.Parent.Parent.Ward)
local State = game:GetService("ReplicatedStorage").State
local Effect = game:GetService("ReplicatedStorage").Remotes.Effect

local DOORS = 7
local GUARD_RANGE, GUARD_SECONDS = 30, 12 -- this close to a bone, this long, with nobody to chase
local CHASE_RANGE = 45
local DROPPED_SECONDS = 20 -- then a dropped bone goes back to a doorstep
local GRAVE_RANGE = 25 -- he can't come closer than this
local LYING, AGAIN, ALONE = 5, 6, 40 -- fewer bones than this on the doorsteps: he leaves another, not sooner than this, where nobody is this near
local STAY_SECONDS, WARN_SECONDS = 10, 5 -- how long somebody without a bone can hide there
local Notes = { 1, 1.122, 1.26, 1.335, 1.498, 1.682, 1.888 } -- do re mi

local function flat(a, b)
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

return function(kit)
	local grave = kit.props.Grave
	local doors = {}
	for i = 1, DOORS do
		doors[i] = kit.props["Doorstep" .. i]
	end
	local need = kit:need()
	local more, nextAt = math.max(0, need + 2 - DOORS), 0 -- so many come later: there are seven doorsteps

	local bones = {} -- the ones lying about: { t = its task, door = where, backAt = when a dropped one goes home }
	local function lay(door)
		local i = table.find(doors, door)
		local t = kit:item("Bone", door.CFrame * CFrame.new(0, door.Size.Y / 2, 0))
		t.part:SetAttribute("Note", Notes[i])
		table.insert(bones, { t = t, door = door, guarded = 0 })
	end
	local function take(bone)
		table.remove(bones, table.find(bones, bone))
		local model = bone.t.part.Parent
		bone.t.remove()
		model:Destroy()
	end
	-- An empty doorstep, away from him if there is one.
	local function empty(mustBeFar)
		local far, near = {}, {}
		for _, door in doors do
			local free = true
			for _, b in bones do
				free = free and b.door ~= door
			end
			if free then
				table.insert(Actors.far(door.Position, GUARD_RANGE * 1.5) and far or near, door)
			end
		end
		local from = #far > 0 and far or not mustBeFar and near or far
		return #from > 0 and from[kit.rng:NextInteger(1, #from)] or nil
	end
	local function move(bone, door)
		take(bone)
		lay(door)
		kit:sound("ElSilbonIdle", door, 0.5, 60)
	end

	for _, door in doors do
		lay(door)
	end
	kit.onDrop = function(name, t)
		if name == "Bone" then
			table.insert(bones, { t = t, backAt = os.clock() + DROPPED_SECONDS, guarded = 0 })
		end
	end

	local wall = Ward.wall(kit.map, CFrame.new(grave.Position) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(90, GRAVE_RANGE * 2, GRAVE_RANGE * 2), Enum.PartType.Cylinder)
	for _, m in Actors.monsters() do
		Ward.join(m.char)
	end
	kit.safe = function(position)
		return wall.CanCollide and flat(position, grave.Position) < GRAVE_RANGE
	end

	local stayed, warned, told = {}, {}, 0 -- how long each of them has been hiding at the grave
	kit:everyTick(function(dt)
		local now, c = os.clock(), Actors.cryptid(grave.Position) -- whoever is closest to the grave
		local here = c.root.Position
		for i = #bones, 1, -1 do -- somebody picked it up
			if not bones[i].t.active then
				table.remove(bones, i)
			end
		end

		if more > 0 and #bones < LYING and now > nextAt then
			local free = {}
			for _, door in doors do
				local alone = true
				for _, b in bones do
					alone = alone and b.door ~= door
				end
				for _, s in Actors.survivors() do
					alone = alone and flat(s.root.Position, door.Position) > ALONE
				end
				if alone then
					table.insert(free, door)
				end
			end
			if #free > 0 then
				more -= 1
				nextAt = now + AGAIN
				local door = free[kit.rng:NextInteger(1, #free)]
				lay(door)
				kit:sound("ElSilbonIdle", door, 0.5, 60)
			end
		end

		local idle = {} -- those who hunt nobody
		for _, m in Actors.monsters() do
			local chasing = m.killing ~= nil
			for _, s in Actors.survivors() do
				chasing = chasing or flat(s.root.Position, m.root.Position) < CHASE_RANGE and Combat.clearView(m, s)
			end
			if not chasing then
				table.insert(idle, m)
			end
		end
		for _, b in table.clone(bones) do
			if b.backAt then
				local door = now > b.backAt and empty(false)
				if door then
					move(b, door)
				end
				continue
			end
			local guarded = false
			for _, m in idle do
				guarded = guarded or flat(b.door.Position, m.root.Position) <= GUARD_RANGE
			end
			if Actors.far(b.door.Position, GUARD_RANGE) then
				b.guarded = 0
			elseif Combat.live and guarded then
				b.guarded += dt
				local door = b.guarded > GUARD_SECONDS and empty(true)
				if door then
					move(b, door)
				end
			end
		end

		local hiding = false
		for _, s in Actors.survivors() do
			local inside = flat(s.root.Position, grave.Position) < GRAVE_RANGE
			local t = math.max(0, (stayed[s] or 0) + (inside and not s.carrying and dt or -dt))
			stayed[s] = t
			if t == 0 then
				warned[s] = nil
			elseif t > WARN_SECONDS and not warned[s] then
				warned[s] = true
				kit:hint(s, "You can't hide here. Find another bone")
			end
			hiding = hiding or inside and t > STAY_SECONDS
		end
		local away = flat(here, grave.Position)
		if hiding and wall.CanCollide then
			wall.CanCollide = false
			kit:announce("Someone hid at the grave too long. He can come in")
		elseif not hiding and not wall.CanCollide and away > GRAVE_RANGE + 3 then
			wall.CanCollide = true
		end
		if wall.CanCollide and away < GRAVE_RANGE + 3 and now > told then
			told = now + 8
			kit:hint(c, "Your father's grave. You don't dare go closer")
		end
	end)

	local chimes = {}
	while kit.props:FindFirstChild("Chime" .. #chimes + 1) do
		table.insert(chimes, kit.props["Chime" .. #chimes + 1])
	end
	kit:objective(1, "Take the bones from the doorsteps and bury them in the grave", need, 3)
	kit:deliver(grave, "Bone", need, "Bury the bone", function(got)
		if got < need then
			kit:announce(need - got == 1 and "One more bone" or need - got .. " more bones")
		end
	end, "Bone")

	---------------------------------------------------------------- 2. his whistle, given back to him
	-- He whistles do re mi fa sol la si. A chime for each note hangs somewhere around the village, and some of them are enough, whichever you like.
	-- Every one is heard far away, so he knows where you are: ring it and go. (Our own idea. The seven notes are the legend's.)
	more = 0
	for _, b in table.clone(bones) do
		take(b)
	end
	for _, s in Actors.survivors() do
		if s.carrying then
			kit:letGo(s, true)
		end
	end
	local alive = #Actors.survivors()
	local rings = math.min(#chimes, math.max(2, math.round((alive < 3 and 2 or alive < 6 and 3 or 4) * kit.ease)))
	kit:announce("The bones are at rest. Now give him back his whistle")
	kit:objective(2, "Ring " .. rings .. " of the seven chimes. Any of them", rings, 3)
	kit:several(chimes, {
		need = rings, label = "Chime", action = "Ring the chime", object = "Bone and cane", job = "Chime", range = 9,
		ring = { "Bell", 0.55, 170, function(chime)
			return 1.3 * chime:GetAttribute("Note")
		end },
		done = function(_, got)
			if got < rings then
				kit:announce(rings - got == 1 and "One more chime" or rings - got .. " more chimes")
			end
		end,
	})

	---------------------------------------------------------------- 3. he is at rest
	-- (Brady, 26 Dec 2026: a primary objective, a secondary one, and then "a resolution of sum sort".) He counts his bones once more, on his
	-- knees wherever he is, and this time the number is right. What is left of him is the sack: Client/Bodies and Client/Effects (AtRest).
	kit:finish("All seven ring. He has to listen", 14)
	for _, chime in chimes do -- by themselves, from the lowest to the highest
		kit:sound("Bell", chime, 0.8, 600, 1.3 * chime:GetAttribute("Note"))
		task.wait(0.5)
	end
	State:SetAttribute("Objective", "He counts his bones one last time")
	for _, c in Actors.monsters() do
		c.char:SetAttribute("Counting", true)
		kit:hint(c, "Count them once more")
	end
	task.wait(4.2)
	State:SetAttribute("Objective", "He is at rest")
	kit:announce("None is missing. He is at rest")
	for _, c in Actors.monsters() do
		c.char:SetAttribute("Rest", workspace:GetServerTimeNow())
		Effect:FireAllClients("AtRest", c.char)
	end
	task.wait(5)
end
