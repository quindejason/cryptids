-- Inverdhu on Loch Ness, October 1934: the bridge is out. Light the harbour lamps, so that the last steamer finds the pier in the mist, and get aboard.
-- A FIRST VERSION, so that it can be played and won. The design is in plan/our-four/4-loch-ness-monster.md, and what is still missing here is listed there.
-- It never needs the monster: whoever hides in the loch gives the lamps away. There are more lamps and more cans than are needed, so it can't guard the last one.
local Scenarios = script.Parent
local Actors = require(Scenarios.Parent.Actors)
local Combat = require(Scenarios.Parent.Combat)
local Steamer = require(game:GetService("ReplicatedStorage").Client.Steamer)

local LAMPS = 18
local FILL = 4 -- seconds
local SAILS = 45 -- how long she takes to come in
local WAITS = 50 -- how long she waits for the others, once somebody is aboard
local BLIND, SAFE = 2.5, 9 -- her searchlight blinds the monster for so long, and then not again for so long

return function(kit)
	local props = kit.props
	local ship, plank = props.Steamer, props.GangPlank
	local need = math.min(math.round(1.5 * (kit.n + 1) * kit.ease), LAMPS - 2) -- one and a half times everybody in the round (Brady)

	kit:objective(1, "Fill the harbour lamps with oil and light them", need, 2)
	kit:scatter("Oil can", need + 2, kit.points.Items)
	local lit, open = 0, {}
	for i = 1, LAMPS do
		local tank = props["Beacon" .. i]
		local clear = kit:marker(tank, "Harbour lamp")
		local t
		t = kit:task(tank, {
			action = "Fill and light", object = tank:GetAttribute("Place"), hold = FILL, why = "Find an oil can first",
			can = function(a)
				return a.carrying == "Oil can"
			end,
			done = function(a)
				kit:letGo(a, true)
				open[tank] = nil
				t.remove()
				clear()
				local light = tank.Light
				light.Transparency, light.PointLight.Enabled, light.Halo.Enabled = 0.1, true, true
				tank:SetAttribute("Lit", true)
				kit:sound("FireWhoosh", light, 1, 110)
				lit += 1
				kit:progress(lit)
				if lit < need then
					kit:announce(need - lit == 1 and "One more lamp" or need - lit .. " more lamps")
				end
			end,
		})
		open[tank] = function()
			t.remove()
			clear()
		end
	end
	while lit < need do
		task.wait(0.1)
	end
	for _, close in open do
		close()
	end
	for _, a in Actors.survivors() do -- the oil has done its work: nobody should still carry it, or look for it
		if a.carrying == "Oil can" then
			kit:letGo(a, false)
		end
	end
	for i = #kit.tasks, 1, -1 do
		local t = kit.tasks[i]
		if t.item == "Oil can" then
			t.remove()
			t.part:FindFirstAncestorOfClass("Model"):Destroy()
		end
	end

	kit:announce("She has seen the lights. The steamer is coming to the pier")
	kit:objective(2, "Get to the end of the pier", 0, 2)
	ship:SetAttribute("Seconds", SAILS)
	ship:SetAttribute("Sails", workspace:GetServerTimeNow())
	kit:sound("ShipHorn", ship:GetAttribute("Moored").Position, 1, 900)
	local clear = kit:marker(plank, "Steamer")
	local blindAgain, live = 0, true
	kit:everyTick(function() -- whoever stands in her light can't see: so nobody can wait on the pier for the survivors
		local c = Actors.cryptid(Steamer.spot(ship, workspace:GetServerTimeNow()))
		if live and c and c.alive and os.clock() > blindAgain and not c.killing and os.clock() >= c.stunnedUntil then
			local d = (c.root.Position - Steamer.spot(ship, workspace:GetServerTimeNow())) * Vector3.new(1, 0, 1)
			if d.Magnitude < 13 then
				c.stunnedUntil = os.clock() + BLIND
				blindAgain = os.clock() + SAFE
				kit:hint(c, "Her searchlight blinds you")
			end
		end
	end)
	task.wait(SAILS)
	ship:PivotTo(ship:GetAttribute("Moored"))
	ship:SetAttribute("In", true)
	plank:PivotTo(plank:GetAttribute("Down"))
	kit:sound("ShipHorn", ship, 1, 900)
	kit:announce("She won't stay long. Get aboard")

	local aboard, leaves = 0, nil
	local deck = ship:FindFirstChild("Deck", true)
	kit.safe = function(p) -- bots leave the people on her deck alone
		local q = deck.CFrame:PointToObjectSpace(p)
		return math.abs(q.X) < 9 and math.abs(q.Z) < 46
	end
	kit:objective(2, "Go aboard the steamer", #Actors.survivors(), 2)
	kit:task(plank, {
		action = "Go aboard", object = "Steamer", hold = 0.6, range = 11,
		done = function(a)
			a.aboard, a.frozen = true, true
			kit:letGo(a, false)
			a.char:PivotTo(ship:GetAttribute("Moored") * CFrame.new(-6.6 + 2.2 * (aboard % 3), 9, 36 - 2.6 * (aboard // 3)) * CFrame.Angles(0, math.rad(90), 0))
			aboard += 1
			kit:progress(aboard)
			if aboard == 1 and #Actors.survivors() > 1 then
				kit:announce("The steamer leaves in " .. WAITS .. " seconds")
			end
			leaves = leaves or os.clock() + WAITS
		end,
	})
	while true do
		task.wait(0.1)
		local ashore = 0
		for _, s in Actors.survivors() do
			ashore += s.aboard and 0 or 1
		end
		if aboard > 0 and (ashore == 0 or os.clock() > leaves) then
			break
		end
	end
	live = false
	clear()
	kit:sound("ShipHorn", ship, 1, 900)
	task.wait(1.5)
end
