--[[ A phone: touch the thing itself (Brady, 29 Dec 2026: "when u go up to a hiding place u should js be able to click on the highlighted object or when u r at a task u can js click on the
     task to do it, rather than everything needing its own button", and as the monster "js clicking the screen as a mobile player counts as an attack").
       - survivors: a tap on what the prompt at the bottom is about uses it. What has to be held is held by itself: one tap is enough. A tap on what can be pulled down pulls it down.
       - the monster: a tap anywhere is a blow. On something it can use (search a hiding place, tear boards off) the tap uses it, but only while nobody stands in reach in front
         of it: a blow never gets lost to a cupboard. Not in a borrowed skin: there a tap by accident would give it away, so tearing out of it has its button only.
       - a tap is short and hardly moves. Looking round, walking, a button and a skill check (Client/Beat has fingers of its own) are never one.
     The prompt and the round buttons stay as the second way. Mouse, keyboard and gamepad don't come here. ]]
local GuiService = game:GetService("GuiService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Usable = require(script.Parent.Usable)
local Inputs = ReplicatedStorage:WaitForChild("Inputs")

local Taps = { TAP = 0.32, WANDER = 16 } -- seconds, pixels: a blow, and the skill checks
local SLOW, SLIP = 0.55, 26 -- the same for a tap on a thing: nobody hits a chest as quickly as a button
local SEEN = 26 -- studs: from so far a tap on a thing says at least "Step closer"
local ROOM, LEAST = 34, 110 -- pixels: so far beside the thing still counts, and nothing is smaller than this for a finger
local STILL = 0.6 -- seconds: whoever walked a moment ago has their thumb on the stick, and there it is no blow

function Taps.stick(at) -- is that where the stick is (Roblox keeps those touches for itself)
	local pad = View.player.PlayerGui:FindFirstChild("TouchGui")
	pad = pad and pad:FindFirstChild("TouchControlFrame")
	for _, name in { "DynamicThumbstickFrame", "ThumbstickFrame" } do
		local f = pad and pad:FindFirstChild(name)
		if f and f.Visible then
			local p, size = f.AbsolutePosition, f.AbsoluteSize
			if at.X >= p.X and at.Y >= p.Y and at.X <= p.X + size.X and at.Y <= p.Y + size.Y then
				return true
			end
		end
	end
	return false
end
function Taps.button(at)
	for _, g in View.player.PlayerGui:GetGuiObjectsAtPosition(at.X, at.Y) do
		local screen = g:FindFirstAncestorOfClass("ScreenGui")
		if g:IsA("GuiButton") and g.Active and not (screen and screen.Name:find("^Touch")) then
			return true
		end
	end
	return false
end
function Taps.finger(input)
	return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 and View.touch() -- the mouse: AsTouch in Studio
end
function Taps.free(input, taken, at) -- on no button of ours and on none of Roblox's
	return not (Taps.button(at) or taken and input.UserInputType == Enum.UserInputType.Touch and not Taps.stick(at))
end

---------------------------------------------------------------- what is under the finger
-- The thing as a box on the screen, with room around it. nil: it is behind you.
local function covers(part, at)
	local camera = workspace.CurrentCamera
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	local function add(cf, size)
		for i = 0, 7 do
			local corner = cf * Vector3.new((i % 2 - 0.5) * size.X, (i // 2 % 2 - 0.5) * size.Y, (i // 4 - 0.5) * size.Z)
			local p = camera:WorldToScreenPoint(corner)
			if p.Z > 0.1 then
				x0, y0, x1, y1 = math.min(x0, p.X), math.min(y0, p.Y), math.max(x1, p.X), math.max(y1, p.Y)
			end
		end
	end
	add(part.CFrame, part.Size)
	for _, d in Usable.things(part) do
		if d:IsA("Model") then
			add(d:GetBoundingBox())
		else
			add(d.CFrame, d.Size)
		end
	end
	if x1 < x0 then
		return nil
	end
	local wide, high = math.max(ROOM, (LEAST - (x1 - x0)) / 2), math.max(ROOM, (LEAST - (y1 - y0)) / 2)
	if at.X >= x0 - wide and at.X <= x1 + wide and at.Y >= y0 - high and at.Y <= y1 + high then
		return (at - Vector2.new((x0 + x1) / 2, (y0 + y1) / 2)).Magnitude -- how far from its middle
	end
	return nil
end
Taps.covers = covers -- also for the hall (Client/Hall)

local current
ProximityPromptService.PromptShown:Connect(function(prompt)
	current = prompt
end)
ProximityPromptService.PromptHidden:Connect(function(prompt)
	current = current ~= prompt and current or nil
end)
local function place(prompt)
	local at = prompt.Parent
	return at and (at:IsA("Attachment") and at.Parent or at)
end

-- Every prompt there is: the one on the screen is only the nearest, and a finger may mean the chest beside it
local prompts = {}
local function add(d)
	if d:IsA("ProximityPrompt") then
		prompts[d] = true
	end
end
workspace.DescendantAdded:Connect(add)
workspace.DescendantRemoving:Connect(function(d)
	prompts[d] = nil
end)
for _, d in workspace:GetDescendants() do
	add(d)
end
local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Exclude
local function under(at, char) -- the thing under the finger: its prompt, and whether it is in reach
	local head = char:FindFirstChild("Head") or char.PrimaryPart
	local root = char.PrimaryPart
	local best, least, reach
	sight.FilterDescendantsInstances = View.actors()
	for prompt in prompts do
		local part = prompt.Enabled and prompt:GetAttribute("ForRole") == View.role() and place(prompt)
		if part and part:IsA("BasePart") then
			local d = (part.Position - root.Position).Magnitude
			local far = covers(part, at)
			if d <= SEEN and far then
				local near = d <= prompt.MaxActivationDistance
				local hit = workspace:Raycast(head.Position, part.Position - head.Position, sight)
				local open = not hit or (hit.Position - part.Position).Magnitude < part.Size.Magnitude / 2 + 2
				if open and (not best or near and not reach or near == reach and far < least) then
					best, least, reach = prompt, far, near
				end
			end
		end
	end
	return best, reach
end

local holding
local function letGo()
	if holding then
		holding:InputHoldEnd()
		holding = nil
	end
end
local function use(prompt)
	letGo()
	holding = prompt
	prompt:InputHoldBegin()
	task.delay(prompt.HoldDuration + 0.1, function()
		if holding == prompt then
			letGo()
		end
	end)
end

-- One that is in reach but not on the screen, because something else is nearer. Roblox holds only a prompt that is shown (tried 30 Dec 2026), so for a moment the others reach nowhere
-- on this screen, and it comes up by itself
local busy = false
local function useOther(prompt, root)
	local quiet = {}
	busy = true
	for p in prompts do
		local part = p ~= prompt and p.Enabled and place(p)
		if part and part:IsA("BasePart") and (part.Position - root.Position).Magnitude <= p.MaxActivationDistance + 4 then
			quiet[p] = p.MaxActivationDistance
			p.MaxActivationDistance = 0
		end
	end
	task.spawn(function()
		local since = os.clock()
		while current ~= prompt and os.clock() - since < 0.6 do
			task.wait()
		end
		if current == prompt then
			use(prompt)
			task.wait(prompt.HoldDuration + 0.3)
		end
		for p, reach in quiet do
			p.MaxActivationDistance = reach
		end
		busy = false
	end)
end

---------------------------------------------------------------- the tap
Taps.strike = nil -- Client/Controls
Taps.near = nil -- Client/Cues: who stands in reach in front of the monster
Taps.far = nil -- Client/Hud: says that it is too far away
Taps.hall = nil -- Client/Hall: a tap in the lobby
local walked = 0
local function tap(at, quick)
	local char = View.char()
	if not char then
		return
	elseif not View.playing() then
		if Taps.hall and not View.role() then
			Taps.hall(at)
		end
		return
	end
	local prompt = current
	prompt = prompt and prompt.Enabled and prompt:IsDescendantOf(workspace) and ProximityPromptService.Enabled and prompt:GetAttribute("ForRole") == View.role() and prompt or nil
	local thing = prompt and place(prompt)
	local on = thing and thing:IsA("BasePart") and covers(thing, at)
	if Inputs.Cryptid.Enabled and View.role() == "Cryptid" then
		if char:GetAttribute("Masked") then
			return
		elseif on and not (Taps.near and Taps.near(char)) then
			use(prompt)
		elseif quick and not (Taps.stick(at) and os.clock() - walked < STILL) then
			letGo()
			Taps.strike()
		end
	elseif Inputs.Survivor.Enabled and View.role() == "Survivor" then
		if View.pull then
			if View.pull.part and covers(View.pull.part, at) then
				View.pull.go()
			end
		elseif on then
			use(prompt)
		elseif char.PrimaryPart and ProximityPromptService.Enabled and not char:GetAttribute("Hiding") then
			local other, reach = under(at, char)
			if other and reach then
				if not busy then
					useOther(other, char.PrimaryPart)
				end
			elseif other and not Taps.stick(at) and Taps.far then
				Taps.far()
			end
		end
	end
end

local fingers = {}
UserInputService.InputBegan:Connect(function(input, taken)
	if not Taps.finger(input) or not View.touch() or View.menu or View.calling or View.tapping or View.searching or GuiService.MenuIsOpen then
		return
	end
	local at = Vector2.new(input.Position.X, input.Position.Y)
	if Taps.free(input, taken, at) then
		fingers[input] = { at = at, since = os.clock(), far = 0 }
	end
end)
UserInputService.InputChanged:Connect(function(input)
	local f = fingers[input]
	if f then
		f.far = math.max(f.far, (Vector2.new(input.Position.X, input.Position.Y) - f.at).Magnitude)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	local f = fingers[input]
	fingers[input] = nil
	if f and input.UserInputState ~= Enum.UserInputState.Cancel and f.far <= SLIP and os.clock() - f.since <= SLOW and not (View.menu or View.calling or View.tapping) then
		f.far = math.max(f.far, (Vector2.new(input.Position.X, input.Position.Y) - f.at).Magnitude)
		if f.far <= SLIP then
			tap(f.at, f.far <= Taps.WANDER and os.clock() - f.since <= Taps.TAP)
		end
	end
end)

function Taps.step()
	local char = View.char()
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.MoveDirection.Magnitude > 0.1 then
		walked = os.clock()
	end
end

return Taps
