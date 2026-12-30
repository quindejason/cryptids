-- Turns key presses into requests. The server decides what really happens.
local CollectionService = game:GetService("CollectionService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local Calls = require(script.Parent.Calls)
local Inputs = ReplicatedStorage:WaitForChild("Inputs")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Action, Aim = Remotes:WaitForChild("Action"), Remotes:WaitForChild("Aim")

local Swings = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Swings"))
local Effects = require(script.Parent.Effects)
local Chain = require(script.Parent.Chain)
local Taps = require(script.Parent.Taps)
local striking = 0

local Controls = {}
local sprinting, lastAim, lastTurn, aimAt = false, 0, 0, 0
local toggled = false -- a phone: one tap runs, the next one stops (Brady, 29 Dec 2026: "run should be toggle on mobile"). Keyboard and gamepad hold it, as ever
local resetAllowed = nil

local function sprint(on)
	if sprinting ~= on then
		sprinting = on
		Action:FireServer("Sprint", on)
	end
end
local function walk() -- the toggle goes off
	if toggled then
		toggled = false
		sprint(false)
	end
end

-- The arm goes, I leap with it, and when it is furthest out the server hears where everybody stood on my screen.
local function throw(char, id, them, S)
	local root = char.PrimaryPart
	striking = os.clock() + S.to / S.speed + 0.25
	Swings.throw(root, id, them, S, function()
		local list = {}
		for _, s in them do
			if s.Parent and s.PrimaryPart and (s.PrimaryPart.Position - root.Position).Magnitude < 20 then
				table.insert(list, { s, s.PrimaryPart.Position })
			end
		end
		Action:FireServer("Struck", root.CFrame, list)
	end)
	local lesson = View.State:GetAttribute("First") and View.State:GetAttribute("Lesson")
	if (lesson == "Strike" or lesson == "Again") and them[1] then
		task.delay(S.strike - 0.07, function() -- there the sack goes across the one in front of me
			if not (char:GetAttribute("Stunned") or char:GetAttribute("Killing")) then
				Effects.touched(char, them[1])
			end
		end)
	end
end
-- The second blow follows by itself when the first hit nobody (the Wendigo). The server says so.
function Effects.again(char, low)
	local id = char:GetAttribute("CryptidId")
	local S = Swings.path(id, low, true, char:GetAttribute("Sack"))
	if S and char == View.char() and View.alive() then
		throw(char, id, View.actors("Survivor"), S)
	end
end

-- My own swing begins at once, and throws me forward. The server judges the same arm on the same way (Game/Combat).
local function strike()
	local char = View.char()
	local id = char and char:GetAttribute("CryptidId")
	if char and char:GetAttribute("Flight") then -- in the air both keys do the same
		Action:FireServer("Ability", Chain.value())
		return
	end
	if char and char:GetAttribute("Burrow") == "Under" then -- up he comes, no blow (Game/Burrow)
		Action:FireServer("Attack")
		return
	end
	local them = View.actors("Survivor")
	local low = char and char.PrimaryPart and Swings.low(char.PrimaryPart, them)
	Action:FireServer("Attack", low)
	local S = id and Swings.path(id, low, false, char:GetAttribute("Sack"))
	if not S or not View.alive() or (char:GetAttribute("AttackReadyAt") or 0) > workspace:GetServerTimeNow() or os.clock() < striking
		or char:GetAttribute("Stunned") or char:GetAttribute("Killing") or char:GetAttribute("Counting") or char:GetAttribute("Masked") or char:GetAttribute("Casting") or char:GetAttribute("Dragging") then
		return
	end
	Effects.swing(char, low)
	throw(char, id, them, S)
end

Taps.strike = strike -- a phone: a tap anywhere

-- A phone: the ability's own button cancels it (Brady, 29 Dec 2026: "js let them re click the ability button to cancel it"). Two quick taps in a row are one, or whoever hits it twice by accident
-- has cancelled what they just began. The server takes only a cancel for what can be cancelled (Game/Combat).
local TWICE = 0.45
local last = 0
local function again()
	local char, now = View.char(), os.clock()
	if View.touch() and char and char:GetAttribute("Casting") and now - last < TWICE then
		return true
	end
	last = now
	return false
end

function Controls.start()
	local s, c = Inputs:WaitForChild("Survivor"), Inputs:WaitForChild("Cryptid")
	s:WaitForChild("Sprint").Pressed:Connect(function()
		if View.touch() then
			toggled = not toggled
			sprint(toggled)
		else
			sprint(true)
		end
	end)
	s.Sprint.Released:Connect(function()
		if not toggled then
			sprint(false)
		end
	end)
	s:WaitForChild("Flashlight").Pressed:Connect(function()
		Sounds.play("Flashlight", 0.4)
		Action:FireServer("Light")
	end)
	s:WaitForChild("Stun").Pressed:Connect(function()
		Action:FireServer("Stun")
	end)
	s:WaitForChild("Help").Pressed:Connect(function()
		if View.role() == "Survivor" then -- the Skinwalker in somebody's skin has these keys too, but no pocket
			Action:FireServer("Help")
		end
	end)
	s:WaitForChild("Crouch").Pressed:Connect(function()
		walk() -- else the server stops and the button still says that they run
		Action:FireServer("Crouch")
	end)
	s:WaitForChild("Drop").Pressed:Connect(function()
		Action:FireServer("Drop")
	end)
	c:WaitForChild("Attack").Pressed:Connect(function()
		if View.calling then -- this click chooses a voice
			return
		end
		strike()
	end)
	c:WaitForChild("Ability").Pressed:Connect(function()
		if not again() and not Calls.ability(true) then
			Action:FireServer("Ability", Chain.value())
		end
	end)
	c.Ability.Released:Connect(function()
		Calls.ability(false)
	end)
	c:WaitForChild("Second").Pressed:Connect(function()
		if not View.calling and not again() then
			local print = View.print -- Bigfoot: the one he looks at (Client/Scent)
			Action:FireServer("Second", print and print.color, print and print.id)
		end
	end)
	Calls.start()
	Inputs:WaitForChild("Spectate"):WaitForChild("Next").Pressed:Connect(Eyes.next)

	for _, kind in { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.EmotesMenu } do
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, kind, false)
	end

	-- Prompts meant for the other side never show up.
	workspace.DescendantAdded:Connect(function(d)
		if d:IsA("ProximityPrompt") then
			local role = View.role()
			if role and d:GetAttribute("ForRole") and d:GetAttribute("ForRole") ~= role then
				d.Enabled = false
			end
		end
	end)
end

function Controls.step()
	local playing, role, phase = View.playing(), View.role(), View.phase()
	local mine = playing and not View.menu -- the developers' menu is not open
	local face = View.face() ~= nil -- the Skinwalker as somebody else runs, crouches, calls and has a lamp like them
	Inputs.Survivor.Enabled = mine and (role == "Survivor" or face)
	Inputs.Cryptid.Enabled = mine and role == "Cryptid" and phase == "Hunt"
	Inputs.Spectate.Enabled = View.hunting() and Eyes.watching ~= nil and not View.menu
	local char = View.char()
	ProximityPromptService.Enabled = mine and not (View.apart and View.phase() ~= "Hunt") and not (View.pull and View.pull.first) and not View.tapping and os.clock() - (View.workedAt or 0) > 0.2 and not (char and (char:GetAttribute("Helping") or char:GetAttribute("Taken") or char:GetAttribute("BeingKilled") or char:GetAttribute("Aboard") or char:GetAttribute("Seat") or char:GetAttribute("Hiding")))
	if not Inputs.Survivor.Enabled then
		walk()
		sprinting = false
	elseif toggled then
		-- Out of breath it stays on: they jog and sprint again by themselves, as with a key that is held. Off after whatever stands still: nobody comes out of a closet running, and heard
		if not View.touch() or not char or char:GetAttribute("Working") or char:GetAttribute("Hiding") or char:GetAttribute("Taken") or char:GetAttribute("BeingKilled")
			or char:GetAttribute("Seat") or char:GetAttribute("Aboard") or char:GetAttribute("ChainLeft") then
			walk()
		end
	elseif sprinting and not Inputs.Survivor.Sprint:GetState() then
		sprint(false)
	end

	View.running = toggled -- for its button (Client/Hud)

	-- A place that needs something shows itself only to whoever carries it.
	local carrying = playing and role == "Survivor" and View.char():GetAttribute("Carrying") or nil
	for _, prompt in CollectionService:GetTagged("Needs") do
		local on = carrying == prompt:GetAttribute("Needs")
		if prompt.Enabled ~= on then
			prompt.Enabled = on
		end
	end

	-- Quitting by resetting would spoil the night for everyone else.
	local allow = not (role and (View.hunting() or phase == "Cutscene" or View.skipped()))
	if allow ~= resetAllowed and pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", allow) then
		resetAllowed = allow
	end

	-- Tell others how far up or down my flashlight points.
	if playing and (role == "Survivor" or face) and os.clock() > aimAt then
		aimAt = os.clock() + 0.12
		local pitch = math.asin(math.clamp(workspace.CurrentCamera.CFrame.LookVector.Y, -1, 1))
		local turned = View.turned or 0 -- at a task the body stays and the head turns
		if math.abs(pitch - lastAim) > 0.05 or math.abs(turned - lastTurn) > 0.05 or turned == 0 and lastTurn ~= 0 then
			lastAim, lastTurn = pitch, turned
			Aim:FireServer(pitch, turned)
		end
	end
end

return Controls
