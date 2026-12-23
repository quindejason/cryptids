-- West Virginia, 1966: bring back the power, warn the town, close the bridge.
-- Every repair lights more lamps, and Mothman is drawn to light.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Actors = require(script.Parent.Parent.Actors)
local Effect = ReplicatedStorage.Remotes.Effect

local function light(folder)
	for _, d in folder:GetDescendants() do
		if d:IsA("Light") then
			d.Enabled = true
		elseif d:IsA("BasePart") and d.Name == "Bulb" then
			d.Material = Enum.Material.Neon
			d.Color = Color3.fromRGB(255, 206, 140)
		end
	end
end

return function(kit)
	local props, points = kit.props, kit.points

	local need = math.clamp(math.ceil(kit.n / 2) + 1, 2, 6)
	kit:objective(1, "Find fuses and fit them at the power station", need)
	kit:scatter("Fuse", need + 1, points.Items)
	kit:deliver(props.FuseBox, "Fuse", need, "Fit the fuse")
	kit:announce("The power station is humming. Reconnect the town.")

	kit:objective(2, "Reconnect the relay boxes around town", 100)
	local lamps = props.Lamps:GetChildren()
	table.sort(lamps, function(a, b)
		return a.Name < b.Name
	end)
	kit:jobs(props.Relays:GetChildren(), {
		action = "Reconnect", object = "Relay box", seconds = 9, sound = "WorkSpark",
		onEach = function(_, done)
			if lamps[done] then
				light(lamps[done])
			end
		end,
	})

	kit:objective(2, "Broadcast the warning from the radio station", 100)
	kit:jobs({ props.Microphone }, { action = "Broadcast", object = "Microphone", seconds = 22, sound = "RadioVoices" })
	kit:announce("The town heard you. Now close the bridge.")

	-- Both barriers have to come down together, so split up.
	kit:objective(3, "Close both bridge barriers within 15 seconds of each other", 2)
	local pulledAt = {}
	local tasks, clear = {}, {}
	local function closed()
		local n = 0
		for _ in pulledAt do
			n += 1
		end
		return n
	end
	local function arm(side, down)
		local hinge = props["Barrier" .. side]
		hinge:PivotTo(hinge:GetAttribute(down and "DownCFrame" or "UpCFrame"))
		kit:sound("Lever", hinge, 1, 90, 0.8)
		kit:sound("GateSqueal", hinge, 1, 160, 0.8)
	end
	for _, side in { "North", "South" } do
		local lever = props["Lever" .. side]
		table.insert(clear, kit:marker(lever, side .. " barrier"))
		table.insert(tasks, kit:task(lever, {
			action = "Close", object = side .. " barrier", hold = 1.5, why = "This side is closed. Get the other one!",
			can = function()
				return pulledAt[side] == nil
			end,
			done = function()
				pulledAt[side] = os.clock()
				arm(side, true)
				kit:progress(closed())
			end,
		}))
	end
	while closed() < 2 do
		task.wait(0.1)
		-- One person alone gets long enough to run across.
		local window = #Actors.survivors() > 1 and 15 or 60
		for side, at in pulledAt do
			if closed() < 2 and os.clock() - at > window then
				pulledAt[side] = nil
				arm(side, false)
				kit:progress(0)
				kit:announce("The " .. string.lower(side) .. " barrier swung back up.")
			end
		end
	end
	for i, t in tasks do
		t.remove()
		clear[i]()
	end
	Effect:FireAllClients("BridgeFalls")
	task.wait(3)
end
