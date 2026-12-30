--[[ What the monster hears of people who walk and run. One rule for every monster and every map (Brady, 28 Dec 2026: "Noise tracking should be CLEAN", 29 Dec: "any noise indicator u get is
     smth u can ACTUALLY hear in game"): the word, the circle and the sound belong together and reach equally far (Config.Noise). Everything that makes one noise at one moment goes to Cues.noise.
     Feet go on and on, so they come in turns (Brady, 30 Dec 2026, 01:44 ET, see Cues.due): every Noise.Every seconds he hears a few steps of somebody and sees where that was. In between, nothing: neither
     sign nor sound. Whoever stops in between gets no new one. Only the Noise.Most nearest have turns.
     Whom he sees has the same turns and the same sign, the clock runs on when he looks away (Brady, 30 Dec 2026, 03:53 ET: "if he sees someone and then looks away like the icon still shows so he can
     look back and be like oh there was a dude there or even if he js sees a glimpse of the person"; for two hours before that there was none within 40 studs before his eyes). In between those he
     sees, or who are right beside him, sound as people sound to anybody (Noise.Feet). ]]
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
	local sees = Cues.sees(at)
	local told = sees and far < BESIDE and "Near" or "Told" -- close before his eyes his steps stay as loud as they are
	if far < reach then
		if now - (since[char] or -9) < BURST then
			return told
		elseif Cues.due("Feet", char, far / reach) then
			since[char] = now
			Cues.moves(char, o, reach)
			return told
		end
	end
	return (sees or far < BESIDE) and "Near" or nil
end

return Noises
