--[[ What the monster hears of people who make a noise all the time: whoever runs. One rule for every monster and every map (Brady, 28 Dec 2026: "Noise tracking should
     be CLEAN", 29 Dec: "any noise indicator u get is smth u can ACTUALLY hear in game"): the word, the ring and the sound belong together and reach equally far
     (Config.Noise). Everything that makes one noise at one moment goes to Cues.noise, which makes both: work, a slip, somebody climbing, the sounds of the map (Client/Effects).
       Somebody runs or walks: an orange circle on the ground where they are at that moment, again and again as they go, so it seems to follow them, in view or not (Brady, 30 Dec 2026, 00:48 ET),
       and only if a foot has just been heard (Client/Steps, also of somebody who runs without any breath left). Creeping: nothing. Client/Cues.moves draws it.
     Until 29 Dec 2026 a machine somebody worked at also had a sign of its own ("A machine"), every 2.4 seconds and with nothing to be heard. The work itself is heard and says what it is. ]]
local View = require(script.Parent.View)
local Cues = require(script.Parent.Cues)
local Steps = require(script.Parent.Steps)
local Noise = View.Config.Noise
local STEP = 0.7 -- so long ago their last foot may be: walking they come slowly

local Noises = {}
local at = {}

function Noises.step()
	if View.role() ~= "Cryptid" or View.phase() ~= "Hunt" or not View.playing() then
		table.clear(at)
		return
	end
	local now = os.clock()
	for _, s in View.actors("Survivor") do
		local o = Steps.how[s] == "Step" and Noise.Walk or Noise.Run
		if s:GetAttribute("Alive") and not s:GetAttribute("Hiding") and s.PrimaryPart and now - (at[s] or 0) > o.Again and now - (Steps.ran[s] or 0) < STEP then
			at[s] = now
			Cues.moves(s, o, Steps.reach[s] or 0) -- as far as that very foot was heard
		end
	end
end

return Noises
