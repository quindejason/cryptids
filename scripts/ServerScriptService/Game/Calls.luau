--[[ Players can call out in every monster's round (Brady, 26 Dec 2026). No monster but the Wendigo ever speaks.
     Everybody who calls out: players with a key (nobody needs voice chat), the lost people of the Wendigo's night, the
     conductor, and the Wendigo with somebody else's voice. Who has which voice is in Shared/Voices, the wheel and the words on
     screen are in Client/Calls.
       Calls.call(actor, line)          a survivor calls: one of the six on their wheel
       Calls.start()                    Round, once. Remotes.Lines: from the screen "Voice", name or "Lines", list (Client/Lines)
       Calls.say(sound, position, o)    anybody. o = { under, wrong, range, who = the name to show, flat = the Skinwalker says it again }
       Calls.range()                    how far a voice carries right now
       Calls.onCall(actor, line)        filled in by a scenario that answers ]]
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Voices = require(ReplicatedStorage.Shared.Voices)
local Storm = require(ReplicatedStorage.Shared.Storm)
local Save = require(script.Parent.Save)
local State = require(script.Parent.World).State
local Effect = require(script.Parent.World).Effect

local FAR, AGAIN = 150, 2 -- studs on a still night, seconds of silence after a call before the same player can call again (Brady, 29 Dec 2026, was 4)
local Bots = { Ruth = "WomanA", Walter = "ManA", Elena = "WomanB", Tomas = "ManB", June = "WomanC", Harold = "ManC", Ines = "WomanA", Clyde = "ManA", Pearl = "WomanB" }
local Long = {} -- about how many seconds each line takes to say
for _, l in Voices.Lines do
	Long[l[1]] = 0.5 + 0.06 * #l[2]
end
local chosen = {} -- player -> { voice, lines }: what they picked since they came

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
	if actor.role ~= "Survivor" or not actor.alive or actor.beingKilled or now < (actor.callAt or 0) or not table.find(Voices.wheel(actor.player or actor.char), line) then
		return
	end
	local wait = Long[line] + AGAIN
	actor.callAt = now + wait
	actor.char:SetAttribute("CallReadyAt", workspace:GetServerTimeNow() + wait) -- the button counts down (Client/Hud), the wheel stays shut (Client/Calls)
	local head = actor.char:FindFirstChild("Head") or actor.root
	actor.lastCall = Voices.sound(Calls.voice(actor), line) -- the Skinwalker can say it again (Game/Disguise)
	Calls.say(actor.lastCall, head.Position, { who = actor.name })
	if Calls.onCall then
		task.spawn(Calls.onCall, actor, line)
	end
end

-- What somebody picked counts at once and is written down a moment later: whoever tries all six voices makes one change, not six.
local function write(player)
	local c = chosen[player]
	if not (c and c.waiting) then
		return
	end
	c.waiting = false
	local voice, lines = c.voice, c.lines
	Save.change(player.UserId, HttpService:GenerateGUID(false), function(r)
		r.voice = voice or r.voice
		r.lines = lines and table.clone(lines) or r.lines
	end)
end
local function pick(player, what, value)
	local c = chosen[player] or {}
	chosen[player] = c
	if what == "Voice" then
		c.voice = value
		player:SetAttribute("Voice", value)
	else
		c.lines = value
		player:SetAttribute("Lines", table.concat(value, ","))
	end
	if not c.waiting then
		c.waiting = true
		task.delay(1.5, write, player)
	end
end
local function asked(player, what, value)
	if what == "Voice" and type(value) == "string" and table.find(Voices.Names, value) then
		pick(player, what, value)
	elseif what == "Lines" then
		local lines = Voices.check(value)
		if lines then
			pick(player, what, lines)
		end
	end
end

-- The guess can be wrong, so everybody can take the next voice in the middle of a round too.
function Calls.change(player)
	local at = table.find(Voices.Names, Voices.of(player)) or 0
	pick(player, "Voice", Voices.Names[at % #Voices.Names + 1])
end

function Calls.join(player)
	task.spawn(function() -- a voice for the first visit. It is not saved: only what they pick themselves is
		local guess = Voices.guess(player)
		if player.Parent and not player:GetAttribute("Voice") then
			player:SetAttribute("Voice", guess)
		end
	end)
	while player.Parent and not Save.get(player) do
		task.wait(0.5)
	end
	local r, c = Save.get(player), chosen[player] or {}
	if not (player.Parent and r) then
		return
	end
	if not c.voice and table.find(Voices.Names, r.voice) then
		player:SetAttribute("Voice", r.voice)
	end
	local lines = not c.lines and Voices.check(r.lines)
	if lines then
		player:SetAttribute("Lines", table.concat(lines, ","))
	end
end

function Calls.start()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Lines"
	remote.OnServerEvent:Connect(asked)
	remote.Parent = ReplicatedStorage.Remotes
	Players.PlayerRemoving:Connect(function(player)
		write(player)
		chosen[player] = nil
	end)
end

return Calls
