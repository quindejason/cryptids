--[[ What the monster hears of people and machines that make a noise all the time. One rule for every monster and every map (Brady, 28 Dec 2026: "Noise tracking should
     be CLEAN"): the word, the ring and the sound belong together and reach equally far (Config.Noise). Everything that makes one noise at one moment goes
     straight to Cues.heard: a slip, somebody climbing, a breath, the sounds of the map (Client/Effects, Client/Breath).
       Somebody runs: a sign where they are at that moment, again and again while they run. It never follows them. Walking and creeping: nothing.
       A machine that runs (tagged Noise, attribute On): its own sign. Says = the word, if it isn't "A machine".
       While somebody works at it, the word for the work stands there alone (under = true). ]]
local CollectionService = game:GetService("CollectionService")
local View = require(script.Parent.View)
local Cues = require(script.Parent.Cues)
local Noise = View.Config.Noise
local EVERY, MACHINE = Noise.Again, 2.4 -- seconds from sign to sign

local Noises = {}
local at = {}

function Noises.step()
	if View.role() ~= "Cryptid" or View.phase() ~= "Hunt" or not View.playing() then
		table.clear(at)
		return
	end
	local now = os.clock()
	for _, s in View.actors("Survivor") do
		if s:GetAttribute("Sprinting") and s:GetAttribute("Alive") and not s:GetAttribute("Hiding") and s.PrimaryPart and now - (at[s] or 0) > EVERY then
			at[s] = now
			Cues.heard(s.PrimaryPart.Position, Noise.Run[1], View.ear(Noise.Run[2]), { key = s, ring = 12 })
		end
	end
	for _, p in CollectionService:GetTagged("Noise") do
		if p:GetAttribute("On") and p:IsDescendantOf(workspace) and now - (at[p] or 0) > MACHINE then
			at[p] = now
			Cues.heard(p.Position, p:GetAttribute("Says") or Noise.Machine[1], View.ear(Noise.Machine[2]), { key = p, ring = 26, under = true, exact = true })
		end
	end
end

return Noises
