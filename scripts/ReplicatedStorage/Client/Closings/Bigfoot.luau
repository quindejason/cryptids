-- How the night at Widow Fork ends (Client/Closing says what a stage can do)
local Sounds = require(script.Parent.Parent.Sounds)
local Truck = require(script.Parent.Parent.Truck)
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local WALK = "rbxassetid://913402848"
local Films = {}

local function walks(model)
	local hum = model:FindFirstChildOfClass("Humanoid")
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	local a = Instance.new("Animation")
	a.AnimationId = WALK
	local track = animator:LoadAnimation(a)
	track.Looped, track.Priority = true, Enum.AnimationPriority.Action
	track:Play(0)
end
local function off(stage, name) -- the crank, the water that is still falling: not in the picture
	local p = stage.map.Props:FindFirstChild(name)
	if p then
		p:Destroy()
	end
end

-- the truck drives off with whoever reached it, and he watches from the trees
function Films.Truck(stage)
	local truck = stage.map.Props.CrewTruck
	off(stage, "TruckCrank")
	local home = truck:GetPivot()
	truck:SetAttribute("Running", true)
	truck:SetAttribute("Drives", workspace:GetServerTimeNow() + 0.4) -- Client/Truck does the rest
	local riders = stage.riders({ CF(), CF(), CF(), CF(), CF(), CF(), CF(), CF() }, 0)
	stage.monster((home * CF(-13, 0.2, -11)).Position, (home * CF(0, 0, -30)).Position) -- behind the truck: it drives away and there he is
	Sounds.at("TruckStart", home.Position + V3(0, 4, 0), 0.8, 300)
	stage.each(function(t)
		local now = truck:GetPivot()
		for i, r in riders do -- the first one drives, the others stand in the back and hold on
			local hum = r[1]:FindFirstChildOfClass("Humanoid")
			local side = i % 2 == 0 and -1 or 1
			local seat = i == 1 and Truck.Seats[1] or CF(side * 1.4, 3.75 + hum.HipHeight + r[1].PrimaryPart.Size.Y / 2, 3 + 2.2 * (i // 2)) * ANG(0, math.pi + side * 0.35, 0)
			r[1]:PivotTo(now * seat)
		end
		return CFrame.lookAt((home * CF(11 + 0.3 * t, 6.5 + 0.35 * t, 13)).Position, (home * CF(0, 5, -4)).Position:Lerp(now.Position + V3(0, 5, 0), 0.75))
	end)
end

-- over the rope bridge, one behind the other, and he stays on his side of the gorge
function Films.Bridge(stage)
	local bar = stage.map.Props:FindFirstChild("Bar1")
	if bar then
		bar:PivotTo(bar:GetAttribute("Gone"))
	end
	local riders = stage.riders({ CF(-344, 0, 262), CF(-339.6, 0, 262.6), CF(-335.4, 0, 261.5), CF(-331.2, 0, 262.4), CF(-327, 0, 261.7) }, stage.at(0, 8.6, 0).Y)
	for _, r in riders do
		walks(r[1])
	end
	stage.monster(stage.at(-318, 9, 254), stage.at(-360, 9, 264))
	local creak = 0.3
	stage.each(function(t)
		for _, r in riders do
			r[1]:PivotTo(r[2] * ANG(0, math.pi / 2, 0) + V3(-6.5 * t, 0, 0))
		end
		if t > creak then
			creak = t + 0.75
			Sounds.at("StepWood", stage.at(-346 - 6 * t, 9, 262), 0.7, 160)
		end
		return CFrame.lookAt(stage.at(-363 - 0.5 * t, 14.5, 267.5), stage.at(-325, 12.3, 260))
	end)
end

-- first light: the last one stands at the yard, and what stood between the trees isn't there any more
function Films.Dawn(stage)
	local home = stage.map.Props.CrewTruck:GetPivot()
	local at = home * CF(9, 0, 4)
	local riders = stage.riders({ CF() }, 0)
	for _, r in riders do
		local hum = r[1]:FindFirstChildOfClass("Humanoid")
		r[1]:PivotTo(at * CF(0, hum.HipHeight + r[1].PrimaryPart.Size.Y / 2, 0) * ANG(0, -math.pi / 2, 0))
	end
	local him = stage.monster((home * CF(46, 0, 4)).Position, at.Position)
	local fog = stage.cloud(stage.point(V3(16, 4, 4), (home * CF(42, 5, 4)).Position), Color3.fromRGB(150, 160, 160), 0, 20, 4, 3)
	stage.each(function(t)
		fog.Rate = t > 1.6 and t < 3.4 and 30 or 0
		if him and t > 3.6 then
			him:Destroy()
			him = nil
			Sounds.at("Twig", (home * CF(46, 3, 4)).Position, 0.8, 200)
		end
		return CFrame.lookAt((home * CF(-1 + 0.4 * t, 7, 8)).Position, (home * CF(40, 6, 3)).Position)
	end)
end

-- nobody came: the engine still runs, its lamps are on, and he stands in their light
function Films.Lost(stage)
	local truck = stage.map.Props.CrewTruck
	off(stage, "TruckCrank")
	local home = truck:GetPivot()
	truck:SetAttribute("Running", true)
	stage.monster((home * CF(-1.5, 0, -24)).Position, home.Position)
	stage.each(function(t)
		return CFrame.lookAt((home * CF(9 - 0.5 * t, 7.5, 15 - 0.7 * t)).Position, (home * CF(-2, 5, -20)).Position)
	end)
end

return Films
