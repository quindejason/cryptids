-- A dead tree on its way down (Game/Topples). The server only says when: every screen turns it by itself, so that it falls smoothly.
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Topples = {}
local FALLS = 0.85 -- as in Game/Topples

local function fall(part)
	local at, to = part:GetAttribute("Fell"), part:GetAttribute("Fall")
	if not (at and to) then
		return
	end
	local from = part:GetPivot()
	local step
	step = RunService.PreRender:Connect(function()
		local k = math.clamp((workspace:GetServerTimeNow() - at) / FALLS, 0, 1)
		if not part.Parent then
			step:Disconnect()
			return
		end
		part:PivotTo(from:Lerp(to, k ^ 2.4)) -- slowly at first, like a real one
		if k >= 1 then
			step:Disconnect()
			local eye = workspace.CurrentCamera.CFrame.Position
			Eyes.shake = math.max(Eyes.shake, math.clamp(1.2 - (eye - to.Position).Magnitude / 60, 0, 1))
		end
	end)
end

local function find(map)
	local props = map:WaitForChild("Props", 10)
	for i = 1, 100 do
		local part = props and props:FindFirstChild("Topple" .. i)
		if not part then
			break
		end
		part:GetAttributeChangedSignal("Fell"):Connect(function()
			fall(part)
		end)
	end
end
workspace.ChildAdded:Connect(function(c)
	if c.Name == "ActiveMap" then
		task.delay(1, find, c)
	end
end)
if View.map() then
	task.spawn(find, View.map())
end
return Topples
