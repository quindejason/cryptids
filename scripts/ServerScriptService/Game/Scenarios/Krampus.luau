-- Glockenau, 5 December 1987: fill the boots at the doors before midnight. The last ones ring the church bell, and he has to go.
-- Any present fits any boots, there are more boots and more presents than anybody needs, and the presents lie in four places
-- far apart: so there is no last thing he could stand beside. What Brady approved: plan/NEXT.md, number 9.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Actors = require(script.Parent.Parent.Actors)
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

return function(kit)
	local props, points = kit.props, kit.points
	local all = {}
	while props:FindFirstChild("Boots" .. #all + 1) do
		table.insert(all, props["Boots" .. #all + 1])
	end
	local need = math.min(math.round(1.5 * (kit.n + 1)), #all - SPARE) -- one and a half times everybody in the round (Brady)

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
	for i, label in PLACES do
		local folder = points["Gifts" .. i]
		kit:scatter("Present", many[i], folder)
		local clear = kit:marker(folder["1"], label, "")
		kit:everyTick(function() -- a place that is empty isn't worth the way
			if clear then
				local left = false
				for _, t in kit.tasks do
					left = left or t.item == "Present" and (t.part.Position - folder["1"].Position).Magnitude < 24
				end
				if done or not left then
					clear()
					clear = nil
				end
			end
		end)
	end

	---------------------------------------------------------------- the boots
	kit:objective(1, "Put a present in every pair of boots you can find", need, 1)
	local full, houses = 0, {}
	for i, boots in all do
		local flame, house = props["BootLight" .. i], boots:GetAttribute("House")
		light(flame, false)
		if house then
			houses[house] = (houses[house] or 0) + 1
		end
		local clear = kit:marker(boots, "Empty boots", "Present")
		local t
		t = kit:task(boots, {
			action = "Fill", object = "Empty boots", hold = 1.5, range = 9, needs = "Present", why = "Find a present first",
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
