--[[ Mercer Landing, West Virginia, December 1966 (our own town, after Point Pleasant). The power is out, the crossings over the river are barred, and by
     midnight they fall. Turn the power back on, open a way over the river, get across.
     (Brady approved: "restore power at boxes, bridge opens, cross before it falls". And: "objectives that keep players kind of all in one area are unfair".)
     Mothman is a person, and nothing here counts on him doing anything:
       - the boxes hang all over the town, there are more than are needed, and any of them counts
       - three ways over the river, far apart. One is enough, and the others can still be opened when he waits at the first
       - whoever waits at an open way is seen by everybody (Game/Leave)
     The map: Props.Power1..n (parts, their front looks out of the wall, 3.7 x 2.8 of it is covered while somebody works there), the bulbs of the town are parts called Bulb with a light in them, anywhere in Props.
     Props.Way1..3, models with the attribute Title: Lever (a part with the crank as its child Lever, as at Bigfoot's winch), Bar (with the attribute Gone),
     Exit (a part as big as the zone on the far bank, its front away from the river, with the attribute Seats: whoever is over stands there and sees them fall), Lamp (Flame and a light), Falls (what comes down at the end). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Scenarios = script.Parent
local Actors = require(Scenarios.Parent.Actors)
local Leave = require(Scenarios.Parent.Leave)
local Effect = ReplicatedStorage.Remotes.Effect

local HOLDS = 45 -- how long the others have, once somebody is over
local Warm = Color3.fromRGB(255, 206, 140)

return function(kit)
	local props = kit.props
	local boxes, ways = {}, {}
	while props:FindFirstChild("Power" .. #boxes + 1) do
		table.insert(boxes, props["Power" .. #boxes + 1])
	end
	while props:FindFirstChild("Way" .. #ways + 1) do
		local model = props["Way" .. #ways + 1]
		table.insert(ways, { model = model, title = model:GetAttribute("Title"), exit = model.Exit, bar = model:FindFirstChild("Bar"), lamp = model:FindFirstChild("Lamp") })
	end

	---------------------------------------------------------------- 1. the power. Each box has the lamps that hang closest to it
	local street = {}
	for _, box in boxes do
		street[box] = {}
	end
	for _, d in props:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Bulb" then
			local best, near = nil, 1e4
			for _, box in boxes do
				local far = (box.Position - d.Position).Magnitude
				if far < near then
					best, near = box, far
				end
			end
			if best then
				table.insert(street[best], { d, near })
			end
		end
	end
	local function shine(box) -- they come on one after the other, away from the box
		table.sort(street[box], function(a, b)
			return a[2] < b[2]
		end)
		task.spawn(function()
			for i, one in street[box] do
				local bulb = one[1]
				bulb.Material, bulb.Color = Enum.Material.Neon, Warm
				for _, l in bulb:GetDescendants() do
					if l:IsA("Light") then
						l.Enabled = true
					end
				end
				if i % 3 == 0 then
					task.wait(0.12)
				end
			end
		end)
	end

	local leave = Leave.new(kit, "It is still barred. Turn the power on first", ways)
	local need = kit:need(3, #boxes - 2)
	kit:objective(1, "Turn the power on at any " .. need .. " boxes", need, 3)
	kit:several(boxes, {
		need = need, label = "Power box", action = "Fix the fuses", object = "Power box", job = "Power", ring = { "FuseFit", 1, 110 },
		done = function(box, got)
			kit:sound("Breaker", box, 1, 170)
			shine(box)
			if got == need - 1 then
				kit:announce("One more box")
			end
		end,
	})

	---------------------------------------------------------------- 2. a way over the river. One is enough, the others stay possible
	kit:announce("The power is back. Open a way over the river")
	kit:objective(2, "Open any way over the river", 0, 3)
	local opened = 0
	local cranks = {}
	leave.early = "It is still barred. Turn the crank beside it"
	for _, way in ways do
		local lever = way.model.Lever
		if lever:FindFirstChild("Lever") then
			lever.Lever:SetAttribute("Rest", lever.Lever.CFrame) -- Client/Work turns it
		end
		kit:noise(lever, false)
		local clear = kit:marker(lever, string.upper(string.sub(way.title, 1, 1)) .. string.sub(way.title, 2))
		local t
		t = kit:task(lever, {
			action = "Raise the barrier", object = way.title, job = "Winch", range = 10,
			step = function()
				lever:SetAttribute("On", true)
				kit:sound("Crank", lever, 1, 170)
			end,
			done = function()
				t.remove()
				clear()
				lever:SetAttribute("On", false)
				kit:sound("GateSqueal", lever, 1, 200, 0.8)
				opened += 1
				leave:unlock(way)
				if opened > 1 then
					kit:announce(string.upper(string.sub(way.title, 1, 1)) .. string.sub(way.title, 2) .. " is open too")
				end
			end,
		})
		table.insert(cranks, t)
	end
	while opened < 1 do
		task.wait(0.1)
	end
	for _, t in cranks do -- the bots go for the open one
		t.o.extra = true
	end

	---------------------------------------------------------------- 3. over the river
	local first
	for _, way in ways do
		first = first or way.open and way
	end
	kit:announce("Get across! " .. string.upper(string.sub(first.title, 1, 1)) .. string.sub(first.title, 2) .. " is open")
	leave:go({ stage = 3, text = "Get over the river", holds = HOLDS, closing = "They won't hold much longer.", shut = true })
	kit:finish("The bridges are falling", 8, true)
	kit:announce("Midnight. The bridges are falling")
	for _, a in Actors.survivors() do
		if a.aboard then -- from the far bank, with their own eyes
			a.char:SetAttribute("Out", nil)
			a.char:SetAttribute("Over", true)
		end
	end
	task.wait(0.2)
	Effect:FireAllClients("BridgeFalls")
	task.wait(7.4)
end
