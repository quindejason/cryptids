-- Speed test: which sounds started late? Paste into execute_luau on the Client in Play, once. From then on every AudioPlayer that is made and plays is timed until its
-- recording is loaded. Read the attribute "Late" on ReplicatedStorage.Client.Start: { heard = how many, late = { name = { times, worst ms } }, never = { name = times } }.
-- late: more than 80 ms. never: not loaded after 6 s. The parked players of Client/Parked don't count, they never play.
local Http, RS = game:GetService("HttpService"), game:GetService("ReplicatedStorage")
local Start = RS.Client.Start
local names = {}
for name, takes in require(RS.Shared.Audio) do
	for _, take in type(takes) == "table" and takes or {} do
		if type(take) == "table" then
			names["rbxassetid://" .. tostring(take[1])] = names["rbxassetid://" .. tostring(take[1])] or name
		end
	end
end
local heard, late, never = 0, {}, {}
local function write()
	Start:SetAttribute("Late", Http:JSONEncode({ heard = heard, late = late, never = never }))
end
write()
game.DescendantAdded:Connect(function(d)
	if not d:IsA("AudioPlayer") then
		return
	end
	local from = os.clock()
	task.defer(function()
		while d.Parent and not d.IsPlaying and os.clock() - from < 1 do
			task.wait()
		end
		if not d.Parent or not d.IsPlaying then
			return
		end
		heard += 1
		local name = (names[d.Asset] or d.Asset) .. " " .. tostring(RS.State:GetAttribute("Phase"))
		while d.Parent and not d.IsReady and os.clock() - from < 6 do
			task.wait()
		end
		local ms = math.round((os.clock() - from) * 1000)
		if not d.IsReady then
			never[name] = (never[name] or 0) + 1
		elseif ms > 80 then
			late[name] = late[name] or { 0, 0 }
			late[name] = { late[name][1] + 1, math.max(late[name][2], ms) }
		end
		write()
	end)
end)
return "listening"
