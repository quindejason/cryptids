-- Venezuela, 1974. A STAND-IN, so that he can be played: stay alive until the sun comes up.
-- The real objective is quindejason's: find the bones he leaves on doorsteps (Props.Doorstep1 to 7) and bury them
-- (Props.Grave), with more bones lying about than are needed, so that he can't guard the last one.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

return function(kit)
	kit:objective(1, "Stay alive until the sun comes up", 0)
	task.wait(Config.Times.HeadStart + Config.Times.Hunt - 2)
end
