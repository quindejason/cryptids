-- A village in Tyrol, 5 December 1987. A STAND-IN, so that it can be played: stay alive until midnight.
-- The real objective is quindejason's: gather the parcels (Props.Parcel1 to 6, attribute Sign), bring each to the door with the
-- same sign (Props.Door1 to 7, attribute Sign) so that its lamp goes on (Props.Lamp1 to 7), and ring the church bell three times
-- (Props.BellRope, Props.Bell). The clock on the tower is the round's timer (Props.ClockHour1 to 4, Props.ClockMinute1 to 4).
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

return function(kit)
	kit:objective(1, "Stay alive until midnight", 0)
	task.wait(Config.Times.HeadStart + Config.Times.Hunt - 2)
end
