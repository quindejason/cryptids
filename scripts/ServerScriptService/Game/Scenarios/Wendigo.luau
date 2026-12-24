-- Northern Ontario, 1913. A STAND-IN, so that it can be played: stay alive until the train gets through.
-- The real objective is quindejason's: carry the food (Props.Food1 to 6) to the cook car (Props.CookPot), feed the crew
-- (Props.Crew1 to 3) and get the train moving (Props.Brake1 to 3, Props.Pump, Props.WoodBlock, Props.Whistle).
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

return function(kit)
	kit:objective(1, "Stay alive until the train leaves", 0)
	task.wait(Config.Times.HeadStart + Config.Times.Hunt - 2)
end
