-- The Skinwalker's opening. The film itself is in Cinema.Films.DoubleCrowd (since 28 Dec 2026, before it was Double), for Client/Film.
-- Sounds that are not in Shared/Audio yet are left out, so it also runs before they are uploaded.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Library = require(ReplicatedStorage.Shared.Audio)
local film = require(script.Parent.Parent.Parent:WaitForChild("Cinema"):WaitForChild("Films"):WaitForChild("DoubleCrowd"))

return function(f, Film)
	local shots = film(f, Film)
	for _, shot in shots do
		local cues, loops = {}, {}
		for _, cue in shot.cues or {} do
			if type(cue[2]) == "function" or Library[cue[2]] then
				table.insert(cues, cue)
			end
		end
		for name, volume in shot.loops or {} do
			loops[name] = Library[name] and volume or nil
		end
		shot.cues, shot.loops = cues, loops
	end
	return shots
end
