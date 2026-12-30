-- Plays the survivor's tutorial by itself, for tests in Studio: attribute SchoolSelf on ServerScriptService.Game, then begin it (F2 > "Survivor tutorial"). Game/School calls this.
-- It walks with the bots' legs and does what each lesson asks. Prints when each lesson came. SchoolSelf = "Lazy": never throws the flare, so that he has to stand over them
local RunService = game:GetService("RunService")
return function(h, lazy)
	local a, w = h.me, h.w
	local legs = w.Legs.new(a, { turn = 420 })
	local tick, was, from, turned = 0, nil, os.clock(), 0
	print("SCHOOL begins, fence", h.school.fence, "hide", h.school.out)
	while not h.over and a.alive and a.char.Parent do
		local dt = RunService.Heartbeat:Wait()
		if a.root.Anchored and not a.hidden then
			continue
		end
		if not a.root.Anchored and a.root:GetNetworkOwner() then -- after hiding the body belongs to the player again, and the legs got nowhere
			a.root:SetNetworkOwner(nil)
		end
		legs:step(dt)
		tick += dt
		if tick < 0.1 then
			continue
		end
		tick = 0
		local l = w.World.State:GetAttribute("Lesson")
		local now = os.clock()
		if l ~= was then
			print(string.format("SCHOOL %s at %.1f s, monster %s", tostring(l), now - from, h.bot and math.floor((h.bot.root.Position - a.root.Position).Magnitude) or "away"))
			was, turned = l, now
		end
		local goal = w.World.State:GetAttribute("Mark")
		if l == "Hide" then
			legs:go(h.school.out)
			if legs:near(6) then
				for _, hide in h.kit.hides.all do
					if (hide.part:GetAttribute("Out").Position - h.school.out).Magnitude < 1 then
						h.kit.hides:enter(hide, a)
						break
					end
				end
			end
		elseif l == "Run" or l == "Out" or l == "Flare" or l == "Now" then
			if a.hidden then
				h.kit.hides:leave(a)
			end
			if l == "Now" and not lazy and now - turned > 1 then
				h.kit.charms:use(a)
			elseif l == "Run" or l == "Out" then
				legs:go(goal or h.school.out + ((h.arena.at - h.school.out) * Vector3.new(1, 0, 1) + Vector3.new(0.1, 0, 0)).Unit * 45, true)
			else
				legs:halt()
			end
		elseif l == "Climb" and goal then
			legs:go(goal, true)
			if legs:near(4) then
				legs:halt()
				-- Not w.Bots.climb: the body of a player fell through the ground after it. Real people climb with Client/Vault, and that is played by hand
				local over = (goal - a.root.Position) * Vector3.new(1, 0, 1)
				a.root.CFrame = CFrame.lookAlong(goal + over.Unit * 5 + Vector3.new(0, 1.5, 0), over)
				a.overAt = now
			end
		elseif l == "Low" then
			a.wantLow = true -- or it gets them up again at once
			w.Actors.crouch(a, true)
			legs:go(h.arena.at + Vector3.new(30, 0, 30))
		elseif l == "Work" then
			a.wantLow = false
			w.Actors.crouch(a, false)
			legs:go(goal)
			if legs:near(9) then
				legs:halt()
				h.did = 1
			end
		end
	end
	print(string.format("SCHOOL over: %s after %.1f s, hurt %s", tostring(h.over), os.clock() - from, tostring(a.hurt)))
end
