--[[ Everything a test in play needs, in two lines, and whole rounds with bots one after the other.
       Server:  require(game.ServerStorage.DevTools.RoundBench:Clone()).server()     puts Hand, Ears, VaultMap, WorkBench and this one where the client finds them
       Client:  local R = require(game.ReplicatedStorage:WaitForChild("RoundBench")) _G.R, _G.H, _G.B, _G.dev = R, R.H, R.B, R.dev
     R.errors()                       script errors of both sides
     R.play({ "Yeti", "Bigfoot" }, 420, 6)   you are the monster and do nothing, 6 bots play, at most 420 s each. R.log fills up: how long every part took
     R.now()                          where the round is ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LogService = game:GetService("LogService")
local R = { log = {} }

function R.server()
	local tools = game:GetService("ServerStorage").DevTools
	for _, n in { "Hand", "SwingBench", "ChainBench" } do
		require(tools[n]:Clone()).server()
	end
	for _, n in { "Ears", "VaultMap", "WorkBench" } do
		tools[n]:Clone().Parent = ReplicatedStorage
	end
	local told = Instance.new("StringValue")
	told.Name, told.Parent = "ServerErrors", ReplicatedStorage
	LogService.MessageOut:Connect(function(m, t)
		if t == Enum.MessageType.MessageError and #told.Value < 1500 and not told.Value:find(m:sub(1, 60), 1, true) then
			told.Value ..= m .. "\n"
		end
	end)
	local me = tools.RoundBench:Clone()
	me.Parent = ReplicatedStorage
	return "ready"
end
if game:GetService("RunService"):IsServer() then
	return R
end

local State = ReplicatedStorage:WaitForChild("State")
R.H, R.B, R.dev = require(ReplicatedStorage:WaitForChild("Hand")), require(ReplicatedStorage:WaitForChild("WorkBench")), ReplicatedStorage.Remotes.Dev

function R.errors()
	local seen, out = {}, {}
	for _, x in LogService:GetLogHistory() do
		if x.messageType == Enum.MessageType.MessageError and not seen[x.message] then
			seen[x.message] = true
			table.insert(out, x.message)
		end
	end
	return "client: " .. table.concat(out, "\n", math.max(1, #out - 4)) .. " | server: " .. ReplicatedStorage.ServerErrors.Value
end

function R.now()
	local function a(n)
		return tostring(State:GetAttribute(n))
	end
	return a("Cryptid") .. " " .. a("Phase") .. " " .. a("Stage") .. "/" .. a("Stages") .. " " .. a("Objective") .. " " .. a("Progress") .. "/" .. a("ProgressMax") .. " " .. a("Missing")
end

function R.play(list, limit, bots, role)
	table.clear(R.log)
	task.spawn(function()
		for _, id in list do
			R.H.round(id, role or "Cryptid", bots or 6, true)
			local began, last, parts = os.clock(), nil, {}
			while os.clock() - began < limit and State:GetAttribute("Phase") == "Hunt" do
				local s = tostring(State:GetAttribute("Stage")) .. " " .. tostring(State:GetAttribute("Objective"))
				if s ~= last then
					last = s
					table.insert(parts, math.round(os.clock() - began) .. "s: " .. s)
				end
				task.wait(0.5)
			end
			table.insert(R.log, id .. " " .. math.round(os.clock() - began) .. "s, " .. R.now() .. "\n   " .. table.concat(parts, "\n   ") .. "\n   " .. tostring(State:GetAttribute("ResultText")))
			task.wait(1)
		end
		table.insert(R.log, "ALL DONE")
	end)
	return "running"
end

return R
