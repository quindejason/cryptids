-- What somebody in a round asks for with a key or a button. One copy for the round, one for every hunt (Game/Hunt).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Actors = require(script.Parent.Actors)
local Bots = require(script.Parent.Bots)
local Breath = require(script.Parent.Breath)
local Calls = require(script.Parent.Calls)
local Combat = require(script.Parent.Combat)
local Effect = require(script.Parent.World).Effect
local Game = script.Parent

local Actions = { kit = nil } -- kit: of the round or hunt these belong to
function Actions.Sprint(a, held)
	a.sprintHeld = held == true
	if held == true and a.leading then -- whoever starts to run lets go
		a.leading.free()
	end
end
function Actions.Crouch(a)
	if (a.role == "Survivor" or a.mask) and not a.char:GetAttribute("Seat") and not a.beingKilled and not a.hidden then
		a.wantLow = not a.crouch
		if a.wantLow then
			a.sprintHeld = false
			Actors.crouch(a, true)
		end
	end
end
function Actions.Light(a)
	if a.role == "Survivor" then
		a.char:SetAttribute("LightOn", not a.char:GetAttribute("LightOn"))
	elseif a.mask then
		a.mask:SetAttribute("LightOn", not a.mask:GetAttribute("LightOn"))
	end
end
function Actions.Hide(a) -- out of the hiding place (Game/Hides)
	if Actions.kit and a.hidden and not a.pulled and not a.beingKilled and not a.char:GetAttribute("Stays") and os.clock() - a.hidden.since > 0.5 then -- Stays: he stands outside and listens (Game/School)
		Actions.kit.hides:leave(a)
	end
end
function Actions.Stun(a)
	if a.role == "Survivor" then
		if not Actions.kit then
			return
		end
		if a.char:GetAttribute("Stays") then
			return
		end
		if a.hidden and Actions.kit.charms:held(a) then -- they jump out with it
			Actions.kit.hides:leave(a)
		end
		Actions.kit.charms:use(a)
	end
end
function Actions.Pull(a, i) -- something to bring down behind them (Game/Topples)
	if Actions.kit then
		Actions.kit.topples:ask(a, i)
	end
end
function Actions.Help(a) -- the bandage (Game/Helpers)
	if Actions.kit and a.role == "Survivor" then
		Actions.kit.helpers:use(a)
	end
end
function Actions.Heave(a, good)
	if a.role == "Survivor" then
		Combat.heave(a, good == true)
	end
end
function Actions.Vault(a, kind, seconds) -- Client/Vault moves the body. Here everybody else hears and sees it. It ends in Actors.step
	local V = Config.Survivor.Vault
	-- Not more often than a body can: every one of these goes to everybody, and a client that sends a thousand a second is one that cheats
	if a.role == "Survivor" and not a.beingKilled and not Actors.staggers(a) and V.Heard[kind] and os.clock() - (a.vaultAsked or 0) > 0.15 then -- Vault.Fast: no climb is shorter
		a.vaultAsked = os.clock()
		a.char:SetAttribute("VaultKind", kind)
		a.char:SetAttribute("VaultAt", workspace:GetServerTimeNow())
		seconds = type(seconds) == "number" and seconds == seconds and math.clamp(seconds, 0.1, V.Tired * 3) or V.Tired
		a.char:SetAttribute("VaultFor", seconds)
		a.overAt = os.clock() + seconds + 0.1
		Effect:FireAllClients("Vault", a.char, kind)
	end
end
Bots.vaulted = Actions.Vault
function Actions.Box(a, slot) -- Client/Boxes: take what lies there, or close it
	if Actions.kit and a.role == "Survivor" then
		Actions.kit.boxes:asked(a, slot)
	end
end
function Actions.Work(a, what, grade) -- Client/Work: a check was met and how well, a hand slipped, or they stop
	if a.work then
		a.work.asked(a, what, grade)
	end
end
function Actions.Drop(a)
	if Actions.kit and a.role == "Survivor" and not a.beingKilled then
		if a.leading then
			a.leading.free()
		end
		Actions.kit:letGo(a, false)
	end
end
function Actions.Attack(a, low)
	if a.role == "Cryptid" then
		Combat.attack(a, false, low == true)
	end
end
function Actions.Struck(a, at, seen)
	if a.role == "Cryptid" then
		Combat.struck(a, at, seen)
	end
end
function Actions.Call(a, line)
	if a.mask then
		require(Game.Disguise).say(a)
		return
	end
	Calls.call(a, line)
end
function Actions.Voice(a)
	if a.player then
		Calls.change(a.player)
	end
end
function Actions.Ability(a, value)
	if a.role == "Cryptid" then
		Combat.ability(a, value)
	end
end
function Actions.Point(a, value) -- where he looks while he whirls the chain (Client/Chain) or whistles (Client/Chill)
	if a.role == "Cryptid" and a.cast and (a.cast.whirl or a.cast.aims) then
		Combat.point(a, value)
	end
end
function Actions.Second(a, value, more)
	if a.role == "Cryptid" and not a.mask and not a.char:GetAttribute("Dragging") then
		Combat.second(a, value, more)
	end
end
function Actions.Breath(a, on) -- Game/Breath
	if a.role == "Survivor" then
		Breath.hold(a, on == true)
	end
end

return Actions
