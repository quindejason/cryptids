--[[ The passengers of the train in the snow and its conductor, as whole avatars, ready to be cloned by the server:

         require(ServerStorage.CinemaBuilders.Passengers:Clone())()      -- while editing. Makes ReplicatedStorage.Passengers

     Each model has a Humanoid and the usual joints, so animations and MoveTo work. Attribute Voice = the name for
     Shared/Voices. Their clothes are chosen in Cinema/People (People.Looks), so the opening film shows the same people. ]]
return function()
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local People = require(ReplicatedStorage.Cinema.People:Clone())
	local Voices = require(ReplicatedStorage.Shared.Voices:Clone())
	local folder = Instance.new("Folder")
	folder.Name = "Passengers"
	local names = { "Conductor" }
	for _, who in Voices.Lost do
		table.insert(names, who[1])
	end
	local left = #names
	for i, name in names do
		task.spawn(function()
			local m = People.make(name)
			m.Name = name
			m:SetAttribute("Voice", name)
			local hum = m:FindFirstChildOfClass("Humanoid")
			hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
			hum.WalkSpeed = 11 -- through deep snow
			for _, d in m:GetDescendants() do
				if d:IsA("BaseScript") or d:IsA("Sound") then
					d:Destroy()
				elseif d:IsA("BasePart") then
					d.CanQuery = false -- nobody hides behind them, and no blow stops at them
				end
			end
			m:PivotTo(CFrame.new(i * 6, 500, 0))
			m.Parent = folder
			left -= 1
		end)
	end
	local t0 = os.clock()
	while left > 0 and os.clock() - t0 < 60 do
		task.wait(0.1)
	end
	local old = ReplicatedStorage:FindFirstChild("Passengers")
	if old then
		old:Destroy()
	end
	folder.Parent = ReplicatedStorage
	return #folder:GetChildren() .. " of " .. #names
end
