-- Inverdhu on Loch Ness, October 1934. A STAND-IN, so that it can be played: stay alive until the mist lifts.
-- The real objective is quindejason's, in plan/our-four/4-loch-ness-monster.md: find the camera, bulbs and plates (Props.Camera1 to 2,
-- Bulbs1 to 5, Plates1 to 7), take pictures of it, develop them in the hotel (Props.DarkTable, RedLamp), crank the bridge shut
-- (Props.Capstan, CapstanBars, SwingBridge: attributes Open and Shut) and drive away (Props.PressCar, WayOut).
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

return function(kit)
	kit:objective(1, "Stay alive until the mist lifts", 0)
	task.wait(Config.Times.HeadStart + Config.Times.Hunt - 2)
end
