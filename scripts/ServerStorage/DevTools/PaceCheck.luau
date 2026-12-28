--[[ Does hitting out again and again carry a monster further than walking? It never may (Brady, 28 Dec 2026). In a playtest in Studio, as the monster, in a round
     that hunts, on open flat ground with nobody near (RoundBench: H.round("Bigfoot", "Cryptid", 1, true), then H.go):
       Server:  game.ServerStorage.DevTools.PaceCheck:Clone().Parent = game.ReplicatedStorage
       Client:  return require(game.ReplicatedStorage.PaceCheck)(20)
     He runs in a circle for that many seconds, once only walking and once with the blow pressed all the time. The way he goes is measured, not the distance between
     start and end. For Bigfoot expect about 0.75 (on paper: 254 studs against 340 in 20 s). over 1 = he can use the blow to travel.
     low = true in the second argument: he looks down, for the low blow. ]]
local RunService = game:GetService("RunService")
local FLAT = Vector3.new(1, 0, 1)

return function(seconds, o)
	local Inputs = game.ReplicatedStorage:WaitForChild("Inputs")
	local char = game.Players.LocalPlayer.Character
	local root, hum = char.PrimaryPart, char.Humanoid
	local function go(strikes)
		local way, blows, last, began, pressed = 0, 0, root.Position, os.clock(), 0
		local ready = char:GetAttribute("AttackReadyAt")
		while os.clock() - began < seconds do
			RunService.PreRender:Wait()
			local a = (os.clock() - began) / 10 * 2 * math.pi
			local ahead = Vector3.new(math.cos(a), 0, math.sin(a))
			local camera = workspace.CurrentCamera
			camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, ahead + Vector3.new(0, o and o.low and -0.9 or 0, 0))
			hum:Move(ahead, false)
			if strikes and os.clock() - pressed > 0.15 then
				pressed = os.clock()
				Inputs.Cryptid.Attack:Fire(true)
				task.delay(0.05, Inputs.Cryptid.Attack.Fire, Inputs.Cryptid.Attack, false)
			end
			if char:GetAttribute("AttackReadyAt") ~= ready then
				ready = char:GetAttribute("AttackReadyAt")
				blows += 1
			end
			way += ((root.Position - last) * FLAT).Magnitude
			last = root.Position
		end
		return way, blows
	end
	local walked = go(false)
	task.wait(1)
	local struck, blows = go(true)
	return ("%.0f studs walking, %.0f with %d blows: %.2f"):format(walked, struck, blows, struck / walked)
end
