-- Glockenau, 5 December 1987: fill the boots at the doors before midnight. The last ones ring the church bell, and he has to go.
-- Any present fits any boots, there are more boots and more presents than anybody needs, and the presents lie in four places
-- far apart: so there is no last thing he could stand beside. What Brady approved: plan/NEXT.md, number 9.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Actors = require(script.Parent.Parent.Actors)
local Spots = require(script.Parent.Parent.Spots)
local State = game:GetService("ReplicatedStorage").State
local Effect = game:GetService("ReplicatedStorage").Remotes.Effect

local PLACES = { "Presents: the sleigh", "Presents: the inn", "Presents: the mill", "Presents: the hut on the pasture" }
local SPARE = 3 -- so many boots are always left over
local SWEET = { Speed = 6, Seconds = 5, Again = 40 } -- faster for a moment, and for as long he sees you through the walls

local function light(flame, on, k)
	flame.Transparency = on and 0 or 0.35
	flame.Color = on and Color3.fromRGB(255, 190, 104) or Color3.fromRGB(150, 60, 24)
	flame.PointLight.Enabled = true
	flame.PointLight.Range = on and 24 or 7
	flame.PointLight.Brightness = (on and 1.6 or 0.5) * (k or 1)
end

-- Which boots wait tonight. The map has two pairs at every house with a sign. Brady, 26 Dec 2026: far too easy, "either more spread
-- out or a higher count per player". So now it is both: some of those, and the rest anywhere on the map, against a wall, a
-- fence or a tree, and all of them as far from each other as they get. Returns { { boots, flame }, .. }
local function bootsFor(kit, count)
	local props = kit.props
	local doors, sets = {}, {}
	while props:FindFirstChild("Boots" .. #doors + 1) do
		local i = #doors + 1
		local boots = props["Boots" .. i]
		local set = { boots = boots, flame = props["BootLight" .. i], parts = {} }
		for _, d in workspace:GetPartBoundsInRadius(boots.Position, 5) do -- what stands there: the pair, and the lantern
			if (d.Name == "Boots" or d.Name == "Lantern") and d:IsDescendantOf(kit.map) and not set.parts[d.Name] and d ~= boots then
				set.parts[d.Name] = d
			end
		end
		doors[i] = set
	end
	local template = doors[1]
	for _, set in doors do
		if set.parts.Boots and set.parts.Lantern then
			template = set
		end
	end
	kit.rng:Shuffle(doors)
	local places = {}
	for _, set in doors do -- one pair at a house, and at most half of them
		local alone = #sets < math.floor(count / 2)
		for _, other in sets do
			alone = alone and (other.boots.Position - set.boots.Position).Magnitude > 40
		end
		if alone then
			table.insert(sets, set)
			table.insert(places, set.boots.Position)
			set.used = true
		end
	end
	local away = {}
	for i = 1, #PLACES do
		table.insert(away, { kit.points["Gifts" .. i]["1"].Position, 45 }) -- no boots where the presents lie: that would be no way at all
	end
	local base = template.boots.CFrame * CFrame.new(0, -1.1, 0)
	for _, cf in Spots.find(kit, count - #sets, { apart = 45, taken = places, away = away, wall = true, size = Vector3.new(5, 3, 2.6) }) do
		local function copy(d)
			local new = d:Clone()
			local move = cf * base:Inverse()
			for _, p in { new, table.unpack(new:GetDescendants()) } do
				if p:IsA("BasePart") then
					p.CFrame = move * p.CFrame
				end
			end
			new.Parent = kit.map
			return new
		end
		local set = { boots = copy(template.boots), flame = copy(template.flame), used = true }
		set.boots:SetAttribute("House", nil)
		for _, d in template.parts do
			copy(d)
		end
		table.insert(sets, set)
	end
	for _, set in doors do
		if #sets >= count then
			break
		elseif not set.used then -- there wasn't room for enough of them out there
			set.used = true
			table.insert(sets, set)
		end
	end
	for _, set in doors do
		if not set.used then
			set.boots:Destroy()
			set.flame:Destroy()
			for _, d in set.parts do
				d:Destroy()
			end
		end
	end
	return sets
end

return function(kit)
	local props, points = kit.props, kit.points
	local need = kit:need(4, 30)
	local all = bootsFor(kit, need + math.max(SPARE, math.ceil(need / 4)))

	---------------------------------------------------------------- the presents
	for _, name in { "Spilled", "Parcel5", "Parcel6" } do -- those were for the film
		if props:FindFirstChild(name) then
			props[name]:Destroy()
		end
	end
	local done, open = false, {}
	-- fewer where they start: a round is won with a few long ways, not at the first doorstep
	local each = math.clamp(math.ceil(need * 0.4), 3, 6)
	local many = { each // 2 + 1, each, each - 1, each - 1 }
	local more = need + SPARE - many[1] - many[2] - many[3] - many[4] -- a big group needs more than lie there at once
	for i, label in PLACES do
		local folder = points["Gifts" .. i]
		kit:scatter("Present", many[i], folder)
		local nextAt = 0
		local clear = kit:marker(folder["1"], label, "")
		kit:everyTick(function() -- a place that is empty isn't worth the way
			if clear then
				local left, now = 0, os.clock()
				for _, t in kit.tasks do
					left += t.item == "Present" and (t.part.Position - folder["1"].Position).Magnitude < 24 and 1 or 0
				end
				if more > 0 and left < 2 and now > nextAt and not done then -- another one, at a place where nothing lies
					nextAt = now + 6
					for _, spot in folder:GetChildren() do
						local free = true
						for _, t in kit.tasks do
							free = free and not (t.item == "Present" and (t.part.Position - spot.Position).Magnitude < 2.5)
						end
						if free then
							more -= 1
							kit:item("Present", spot.CFrame)
							break
						end
					end
				end
				if done or left == 0 and more <= 0 then
					clear()
					clear = nil
				end
			end
		end)
	end

	---------------------------------------------------------------- the boots
	kit:objective(1, "Put a present in every pair of boots you can find", need, 1)
	local full, houses = 0, {}
	for _, set in all do
		local boots, flame = set.boots, set.flame
		local house = boots:GetAttribute("House")
		light(flame, false)
		if house then
			houses[house] = (houses[house] or 0) + 1
		end
		local clear = kit:marker(boots, "Empty boots", "Present")
		local t
		t = kit:task(boots, {
			action = "Fill", object = "Empty boots", job = "Present", range = 9, needs = "Present", why = "Find a present first",
			can = function(a)
				return a.carrying == "Present"
			end,
			done = function(a)
				kit:letGo(a, true)
				t.remove()
				clear()
				open[boots] = nil
				for _, d in boots:GetDescendants() do
					if d:IsA("BasePart") then
						d.Transparency = 0
					end
				end
				light(flame, true)
				kit:sound("Bell", boots, 0.3, 110, 1.7)
				if house then
					houses[house] -= 1
					if houses[house] == 0 then -- everybody here has something: the lamp over the door, and the room behind it
						for _, name in { "Lamp", "Home" } do
							local lamp = props[name .. house]
							lamp.Transparency, lamp.PointLight.Enabled = 0, true
						end
					end
				end
				full += 1
				kit:progress(full)
				if full < need then
					kit:announce(need - full == 1 and "One more pair of boots" or need - full .. " more pairs of boots")
				end
			end,
		})
		open[boots] = function()
			t.remove()
			clear()
		end
	end

	---------------------------------------------------------------- the clock on the tower: it starts at eleven, and at midnight the time is up
	local hands = {}
	for i = 1, 4 do
		for name, turn in { ClockHour = 30, ClockMinute = 360 } do
			local hand = props[name .. i]
			table.insert(hands, { hand, hand:GetPivot(), math.rad(turn) })
		end
	end
	local wind = 0
	kit:everyTick(function()
		if os.clock() > wind and not done then
			wind = os.clock() + 1
			local left = (State:GetAttribute("PhaseEnds") or 0) - workspace:GetServerTimeNow()
			local gone = math.clamp(1 - left / Config.Times.Hunt, 0, 1)
			for _, h in hands do
				h[1]:PivotTo(h[2] * CFrame.Angles(0, 0, h[3] * gone))
			end
		end
	end)

	---------------------------------------------------------------- sweets: the one risk to choose
	for i = 1, 4 do
		local bowl, again = props["Sweets" .. i], 0
		kit:task(bowl, {
			action = "Eat some", object = "Sweets: fast, but he sees you", hold = 0.4, range = 9, extra = true, why = "Nothing left here for now",
			can = function()
				return os.clock() > again
			end,
			done = function(a)
				again = os.clock() + SWEET.Again
				a.stamina = 1
				a.mods.sweet = { add = SWEET.Speed, untilTime = os.clock() + SWEET.Seconds }
				a.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + SWEET.Seconds) -- Client/Senses
				kit:hint(a, "Run! He knows who took them")
			end,
		})
	end

	while full < need do
		task.wait(0.1)
	end

	---------------------------------------------------------------- the bell
	done = true
	for _, close in open do
		close()
	end
	for _, h in hands do
		h[1]:PivotTo(h[2] * CFrame.Angles(0, 0, h[3]))
	end
	local c = Actors.cryptid()
	if c then
		c.frozen = true
		c.char:SetAttribute("SeenUntil", workspace:GetServerTimeNow() + 6)
	end
	State:SetAttribute("Objective", "The bell rings. He has to go")
	kit:announce("The church bell rings by itself. He has to go")
	for _ = 1, 3 do
		Effect:FireAllClients("Bell", props.BellRope)
		task.wait(1.6)
	end
end
