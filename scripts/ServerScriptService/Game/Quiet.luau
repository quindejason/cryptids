-- Stands in for Purse, Tally, Odds, Dev .. in the copies of a hunt (Game/Hunt): whatever is asked of it, nothing happens. So a hunt touches no Evidence, statistics, odds or badges.
local function nothing() end
return setmetatable({}, { __index = function()
	return nothing
end })
