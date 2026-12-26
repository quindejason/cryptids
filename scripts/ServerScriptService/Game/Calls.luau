--[[ Players can call out in every monster's round (Brady, 26 Dec 2026). No monster but the Wendigo ever speaks.
     Everybody who calls out: players with a key (nobody needs voice chat), the lost people of the Wendigo's night, the
     conductor, and the Wendigo with somebody else's voice. Who has which voice is in Shared/Voices, the wheel and the words on
     screen are in Client/Calls.
       Calls.call(actor, line)          a survivor calls: one of Voices.Lines
       Calls.say(sound, position, o)    anybody. o = { under, wrong, range, who = the name to show, flat = the Skinwalker says it again }
       Calls.range()                    how far a voice carries right now
       Calls.onCall(actor, line)        filled in by a scenario that answers ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Voices = require(ReplicatedStorage.Shared.Voices)
local Storm = require(ReplicatedStorage.Shared.Storm)
local State = ReplicatedStorage.State
local Effect = ReplicatedStorage.Remotes.Effect

local FAR, AGAIN = 150, 4 -- studs on a still night, seconds between two calls
local Bots = { Ruth = "WomanA", Walter = "ManA", Elena = "WomanB", Tomas = "ManB", June = "WomanC", Harold = "ManC", Ines = "WomanA", Clyde = "ManA", Pearl = "WomanB" }
local Known = {}
for _, line in Voices.Lines do
	Known[line[1]] = true
end

local Calls = { onCall = nil }

function Calls.range()
	return FAR * (State:GetAttribute("Cryptid") == "Wendigo" and Storm.carry() or 1)
end

function Calls.say(sound, position, o)
	o = o or {}
	Effect:FireAllClients("Voice", sound, position, o.under or 0, o.wrong == true, o.range or Calls.range(), o.who, o.flat)
end

function Calls.voice(actor)
	if not actor.player and not actor.char:GetAttribute("Voice") then
		actor.char:SetAttribute("Voice", Bots[actor.name] or "ManA")
	end
	return Voices.of(actor.player or actor.char)
end

function Calls.call(actor, line)
	local now = os.clock()
	if not Voices.Wheel[State:GetAttribute("Cryptid")] then
		return
	end
	if type(line) ~= "string" or not Known[line] or actor.role ~= "Survivor" or not actor.alive or actor.beingKilled or now < (actor.callAt or 0) then
		return
	end
	actor.callAt = now + AGAIN
	local head = actor.char:FindFirstChild("Head") or actor.root
	actor.lastCall = Voices.sound(Calls.voice(actor), line) -- the Skinwalker can say it again (Game/Disguise)
	Calls.say(actor.lastCall, head.Position, { who = actor.name })
	if Calls.onCall then
		task.spawn(Calls.onCall, actor, line)
	end
end

-- The guess can be wrong, so everybody can take the next voice.
function Calls.change(player)
	local at = table.find(Voices.Names, Voices.of(player)) or 0
	player:SetAttribute("Voice", Voices.Names[at % #Voices.Names + 1])
end

function Calls.join(player)
	local guess = Voices.guess(player)
	if player.Parent and not player:GetAttribute("Voice") then
		player:SetAttribute("Voice", guess)
	end
end

return Calls
