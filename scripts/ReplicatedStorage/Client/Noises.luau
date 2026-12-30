--[[ What the monster hears of people who walk and run. One rule for every monster and every map (Brady, 28 Dec 2026: "Noise tracking should be CLEAN", 29 Dec: "any noise indicator u get is
     smth u can ACTUALLY hear in game"): the word, the circle and the sound belong together and reach equally far (Config.Noise). Everything that makes one noise at one moment goes to Cues.noise.
     Feet go on and on, so they come in turns (Brady, 30 Dec 2026, 01:44 ET, see Cues.due): every Noise.Every seconds he hears a few steps of somebody and sees where that was. In between, nothing: neither
     sign nor sound. Whoever stops in between gets no new one. Only the Noise.Most nearest have turns.
     Whom he sees, or who is right beside him, sounds as people sound to anybody (Noise.Feet) and has no sign. When he loses sight of them it takes Every seconds until the first turn: time to get away. ]]
local View = require(script.Parent.View)
local Cues = require(script.Parent.Cues)
local Noise = View.Config.Noise
local BURST = 0.8 -- so long his turn sounds: two or three steps
local BESIDE = 15 -- studs

local Noises = {}
local since = setmetatable({}, { __mode = "k" }) -- who: when their turn began

-- A foot of somebody else is down. o: Noise.Run or .Walk, reach: how far it carries. "Told": he hears it as far as its sign is seen. "Near": as anybody would. nil: not at all
function Noises.foot(char, o, reach)
	local at, now = char.PrimaryPart.Position, os.clock()
	local far = (at - workspace.CurrentCamera.CFrame.Position).Magnitude
	if Cues.sees(at) then
		Cues.plain(char)
		since[char] = nil
		return "Near"
	elseif far < reach then
		if now - (since[char] or -9) < BURST then
			return "Told"
		elseif Cues.due("Feet", char, far / reach) then
			since[char] = now
			Cues.moves(char, o, reach)
			return "Told"
		end
	end
	return far < BESIDE and "Near" or nil
end

return Noises
