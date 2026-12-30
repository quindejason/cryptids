--!nocheck
--[[ The new counterplay on the maps (Brady, 29 Dec 2026), for the shared place and for every test copy alike. While editing, after the scripts are in and AFTER StepTwo:

         _G.S = {} task.spawn(function() require(game.ServerStorage.CinemaBuilders.StepThree:Clone())(_G.S) end)
         return table.concat(_G.S, "\n")        -- 1 to 2 minutes a map, until the last line is ALL DONE

     All three model kits come in from the group's assets (PullKit 119167627605937, PullKit2 123329354221030, HelperKit 104197188084739), then for each of the six maps that is there RockSeats (rocks that hang in the air come down), SightBreaks (the maps less open) and PullDowns. Last ShopThings: it needs the haired Skinwalker's body (`Body`).
     It takes its own pieces away first, so it may run again, and has to after every change to a map's houses. Right is "Nobody further than" about 60 studs from one and "Missing models: none". ]]
local ServerStorage = game:GetService("ServerStorage")
local MAPS = { "Bigfoot", "ElSilbon", "Krampus", "Yeti", "Double", "Wendigo" }

return function(said, only)
	said = said or {}
	local builders, maps = ServerStorage.CinemaBuilders, workspace.Maps
	local function step(what, work)
		local ok, answer = pcall(work)
		table.insert(said, string.format("%s%s: %s", what, ok and "" or " FAILED", string.sub(tostring(answer), 1, 1600)))
		task.wait()
	end
	local function asset(id, use)
		local m = game:GetObjects("rbxassetid://" .. id)[1]
		m.Parent = workspace
		local ok, answer = pcall(use, m)
		m:Destroy()
		assert(ok, answer)
		return answer
	end
	local pulls = require(game:GetService("ReplicatedStorage").Shared.Config:Clone()).Topples.On > 0 -- off until the next update: then their models don't come in either
	step("PullKit", function()
		if not pulls then
			return "switched off (Config.Topples.On)"
		end
		return asset(119167627605937, function(m)
			return require(builders.Forge:Clone()).sort(m, "PullKit")
		end)
	end)
	step("PullKit2", function()
		if not pulls then
			return "switched off"
		end
		return asset(123329354221030, function(m)
			return require(builders.Forge:Clone()).sort(m, "PullKit2") .. "\n" .. require(builders.PullBits:Clone())()
		end)
	end)
	step("HelperKit", function()
		return asset(104197188084739, function(m)
			return require(builders.HelperKit:Clone())(m)
		end)
	end)
	for _, id in MAPS do
		local map = maps:FindFirstChild(id)
		if map and (not only or only[id]) then
			step(id .. " rocks", function() -- before the pull-downs, they look for room beside them
				return require(builders.RockSeats:Clone())(map)
			end)
			step(id .. " rooms", function() -- before the view: washing and logs look for room outside, and nothing it moves may stand in the way
				return require(builders.ClearSilbon:Clone())(map)
			end)
			step(id .. " view", function() -- large things that block the view, rows to climb over. 1 to 2 minutes a map; its numbers before and after are in the answer
				return require(builders.SightBreaks:Clone())(map)
			end)
			step(id, function()
				local on = require(game:GetService("ReplicatedStorage").Shared.Config:Clone()).Topples.On
				if on == 0 then
					return id .. ": pull-downs are switched off (Config.Topples.On)"
				end
				return require(builders.PullDowns:Clone())(map, { count = on < 1 and 0 or nil }) -- 0.5: only the rags come onto the dead trees
			end)
		end
	end
	step("Skinwalker", function() -- quindejason's hairless body for everybody again (Brady, 29 Dec 2026). The haired one stays in ServerStorage. Before ShopThings: the drowned look is made from it
		local now = game:GetService("ReplicatedStorage").Cryptids.Double
		if not (now:FindFirstChild("Mane") or now:FindFirstChild("Scalp")) then
			return "has no hair already"
		end
		local kept = now:Clone()
		kept.Name, kept.Parent = "Backup_2026-12-29_DoubleHaired", ServerStorage
		local b = builders.Body:Clone() -- it looks for its neighbours too (Stretch)
		b.Name, b.Parent = "BodyRun", builders
		local ok, answer = pcall(function()
			return require(b)("Double", game:GetObjects("rbxassetid://129891712221247")[1])
		end)
		b:Destroy()
		assert(ok, answer)
		return answer
	end)
	step("ShopThings", function() -- signs, lights, looks and effects of the shop, once and last. It looks for its neighbours, so its copy has to hang beside them
		local b = builders.ShopThings:Clone()
		b.Name, b.Parent = "ShopThingsRun", builders
		local ok, answer = pcall(function()
			return require(b)()
		end)
		b:Destroy()
		assert(ok, answer)
		return answer
	end)
	table.insert(said, "ALL DONE")
	return table.concat(said, "\n")
end
