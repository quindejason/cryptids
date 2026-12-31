--[[ Survivors jump through windows, over sills, fences, crates and logs. Monsters don't: their hull is too big for the opening (Brady,
     26 Dec 2026). Nothing has to be marked on a map. Whatever stands in front of a survivor is measured (Shared/Climb). The higher and the deeper it
     is, the longer the way over it.
       At a sprint, from whatever side: over it at nine tenths of that speed, and heard far away. Walking: at nine tenths of a walk, and almost silent. Just starting to run: in between.
       Without any breath left: the slow one, and heard. A monster behind you catches you there (Brady, 27 Dec 2026).
       (Config.Survivor.Vault; the three ways are those of Dead by Daylight, see method/monster-styles.md)
     As often as they like. Nobody runs circles round one window for ever: no breath comes back on the way over it, and without breath it is the slow one (Brady, 29 Dec 2026, 17:14 ET).
     On a phone, whoever sprints straight at it goes over BY ITSELF, with no button (Brady, 29 Dec 2026, 14:07 ET: "when u are running and u run into a vaultable object u should automatically
     vault it to keep it seamless for them. When they aren't sprinting it can be a button", 14:34: "automatic vaulting only for mobile players"). Keys and gamepads press for it, always. Not when
     they only brush along it, not over a thing they are about to use (a chest, a hiding place),
     not without breath: that way takes 2.7 s, so it is theirs to choose. Rules: alone, below.
     The body belongs to this computer, so this computer moves it. The server tells everybody else (Round, Actions.Vault). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Press = require(script.Parent.Press)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local Breath = require(script.Parent.Breath)
local Cues = require(script.Parent.Cues)
local Climb = require(ReplicatedStorage.Shared.Climb)
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")
local V = View.Config.Survivor.Vault
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis

local Vault = {}
-- What is in front of me. The rules are in Shared/Climb: a bot climbs by the same ones
local rail
function Vault.find(root, hum, look, ahead)
	local but = table.clone(View.actors())
	table.insert(but, rail) -- our own wall in front of it (below): measured as well, it was the thing to climb every other moment, and they trembled in front of it
	return Climb.find(root, hum, look, but, ahead)
end

---------------------------------------------------------------- the jump
local going = nil
local function finish(speed)
	local g = going
	going = nil
	for p, group in g.groups do
		if p.CollisionGroup == "Vault" then
			p.CollisionGroup = group
		end
	end
	Eyes.dip, Eyes.lean = 0, 0
	if speed and g.root.Parent then
		g.root.AssemblyLinearVelocity = g.at.into * speed
	end
	g.char:SetAttribute("VaultFor", nil)
	g.char:SetAttribute("VaultDone", workspace:GetServerTimeNow()) -- only here: with a slow line the server's word about it comes when it is long over (Client/Gait)
end

local function go(char, root, at, kind, speed)
	local seconds = Climb.time(at, root.Position, kind, speed, char:GetAttribute("Carrying"))
	going = { char = char, root = root, at = at, kind = kind, speed = speed, seconds = seconds, t0 = os.clock(), from = root.Position, groups = {} }
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") then
			going.groups[d] = d.CollisionGroup
			d.CollisionGroup = "Vault" -- made by the server (Game/Ward): touches nothing
		end
	end
	char:SetAttribute("VaultKind", kind) -- which of the moves (Client/Gait)
	char:SetAttribute("VaultAt", workspace:GetServerTimeNow())
	char:SetAttribute("VaultFor", seconds)
	Action:FireServer("Vault", kind, seconds)
	Vault.sound(root, kind, true)
end

-- Cloth, a hand on wood, feet on the other side. How far it carries is the price of the fast way.
function Vault.sound(root, kind, own, char) -- char: somebody else climbs. The monster reads it with the thud
	local far, loud = View.ear(V.Heard[kind], not own and root or nil, kind == "Slow"), kind == "Slow" and 0.35 or (kind == "Medium" or kind == "Tired") and 0.75 or 1
	if own then
		Sounds.play("Swing", 0.3 * loud, 0.9)
		task.delay(0.08, Sounds.play, "LogDrop", 0.35 * loud, 1.25)
	else
		Sounds.at("Swing", root, 0.5 * loud, View.role() == "Survivor" and math.min(far, View.Config.Noise.Level.Around) or far)
		task.delay(0.08, Cues.noise, "LogDrop", root, char and View.Config.Noise.Climb[1], far, { volume = loud, speed = 1.25, key = char, work = true, quiet = kind == "Slow" })
	end
end

RunService.PreSimulation:Connect(function(dt)
	local g = going
	if not g then
		return
	end
	if not g.root.Parent or g.root.Anchored or g.char:GetAttribute("BeingKilled") or g.char:GetAttribute("Alive") == false then
		finish()
		return
	end
	local at = g.at
	local k = math.min(1, (os.clock() - g.t0) / g.seconds)
	for p in g.groups do -- the server gave a part another group meanwhile (Game/Apart): that one counts afterwards, on the way over nothing may stop them
		if p.CollisionGroup ~= "Vault" then
			g.groups[p], p.CollisionGroup = p.CollisionGroup, "Vault"
		end
	end
	g.root.CFrame = Climb.at(at, g.from, g.kind, k)
	g.root.AssemblyLinearVelocity, g.root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
	local arc = math.sin(math.pi * k)
	Eyes.dip, Eyes.lean = 0.35 * arc, math.rad(g.kind == "Fast" and 9 or 5) * arc
	if k >= 1 then
		local rest = Climb.rest(at, g.from) -- somebody shut a door or moved something there meanwhile: never left inside of it (Brady, 29 Dec 2026: "one person got stuck in the vault")
		if rest ~= at.land then
			g.root.CFrame = CFrame.lookAlong(rest, at.into)
		end
		finish(g.kind == "Fast" and g.speed or Climb.speed(g.kind, g.speed, g.char:GetAttribute("Carrying")))
	end
end)

---------------------------------------------------------------- the button
local gui = View.screen("Vault", 3)
local group = View.group(gui, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.725), UDim2.fromOffset(300, 40))
local cap, setKey = View.key(group, 28, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, -58, 0.5, 0) })
View.say(group, 20, { Text = "Climb over", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.5, -48, 0.5, 0), Size = UDim2.fromOffset(240, 26), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
gui.Enabled = false
-- On a phone Roblox takes its jump button away, because nobody can jump. In its place, only while there is something to climb over
-- The same place pulls things down in passing (View.pull, Client/Pulls): the thumb is there already
local thumb = View.make("TextButton", { Name = "Climb", AnchorPoint = Vector2.new(0.5, 0.5), Position = View.at("Main"), Size = View.wide("Main"), Text = "", Visible = false,
	BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.5, AutoButtonColor = true }, View.thumbs(gui))
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, thumb)
local thumbLine = View.make("UIStroke", { Color = View.Bone, Transparency = 0.2, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, thumb)
local thumbIcon = View.icon(thumb, "Run", 48, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42) })
local thumbWord = View.tag(thumb, 17, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.78), Size = UDim2.new(1, 0, 0, 18), Text = "Climb", TextWrapped = false })
local RED = Color3.fromRGB(255, 92, 66) -- as the edge round what can be pulled down
local shows
local function button(what, side) -- "Pull", "Climb" or nil
	thumb.Visible = what ~= nil and not View.calling -- the call-outs lie over it
	View.aside = what ~= nil and side -- Crouch makes room (Client/Hud)
	if what then
		thumb.Position, thumb.Size = View.at(side and "Side" or "Main"), View.wide(side and "Side" or "Main")
		if what ~= shows then
			shows = what
			View.setIcon(thumbIcon, what == "Pull" and "Pull" or "Run")
			thumbWord.Text, thumbLine.Color = what, what == "Pull" and RED or View.Bone
		end
	end
end

local seen, lookAt, pressed = nil, 0, 0
local function press()
	pressed = os.clock()
end
UserInputService.JumpRequest:Connect(press) -- whatever they used to jump with
thumb.MouseButton1Down:Connect(function()
	if View.pull then
		View.pull.go()
	else
		press()
	end
end)
UserInputService.InputBegan:Connect(function(input, taken) -- no JumpRequest comes where jumping is switched off
	if not taken and (input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA) then
		press()
	end
end)

-- Whatever can be climbed can't be walked over: a wall only this body feels, along its front (Brady, 28 Dec 2026: "not walk up and over a bench")
rail = View.make("Part", { Name = "Rail", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(4, 5, 0.3), CollisionGroup = "Default" }, nil)
local railAt, front = 0, nil -- front: what stands in their way, where they are going
local function block(root, hum)
	if os.clock() < railAt then
		return
	end
	railAt = os.clock() + 0.05
	local way = hum.MoveDirection * FLAT
	local at = way.Magnitude > 0.1 and Vault.find(root, hum, way.Unit) or nil
	front = at
	if at then
		rail.CFrame = CFrame.lookAlong(at.front * FLAT + UP * (at.sill + 1.2) - at.into * 0.35, at.into) -- a bit before it: not even a foot goes up
		rail.Parent = workspace
	end
	rail.CanCollide = at and true or false
end

-- Does it go over by itself? HEAD: how straight they run at it (0.77 = within 40 degrees). Somebody who began to run right in front of it never got up any speed: after PUSH seconds
-- against it, then as somebody who has just begun to run (Medium)
local HEAD, PUSH = 0.77, 0.18
local pushed = 0
local function uses(at) -- the thing with the prompt that is on the screen: they came for that
	local p = View.promptAt
	if not p then
		return false
	end
	local off = (p - at.front) * FLAT
	return (off - at.into * math.clamp(off:Dot(at.into), 0, at.thick)).Magnitude < 2.5 and math.abs(p.Y - at.sill) < 5
end
local function straight(at, hum)
	local way = hum.MoveDirection * FLAT
	return way.Magnitude > 0.3 and way.Unit:Dot(at.into) >= HEAD and not uses(at)
end
local function alone(char, root, hum, v, dt)
	if not View.touch() or not front or not char:GetAttribute("Sprinting") or char:GetAttribute("Puffed") or not straight(front, hum) then
		pushed = 0
		return false
	end
	pushed += dt
	return v:Dot(front.into) > View.Config.Survivor.Sprint * 0.6 or pushed > PUSH
end

local ran, ranAt = 0, 0 -- how fast they were at a sprint, and when
function Vault.step(dt)
	local char = View.char()
	local root = char and char.PrimaryPart
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local can = root and hum and not going and not Eyes.shot and View.playing() and View.role() == "Survivor" and not View.menu and not View.tapping and not root.Anchored
		and not (char:GetAttribute("Seat") or char:GetAttribute("Aboard") or char:GetAttribute("ChainLeft") or char:GetAttribute("BeingKilled") or (char:GetAttribute("Staggers") or 0) > workspace:GetServerTimeNow())
	if not can then
		seen, front, gui.Enabled, rail.CanCollide, View.aside = nil, nil, false, false, nil
		pushed = 0
		Breath.over = going ~= nil
		return
	end
	local v = root.AssemblyLinearVelocity * FLAT
	if char:GetAttribute("Sprinting") and v.Magnitude > View.Config.Survivor.Sprint * 0.7 then -- the wall in front of it stops them before they have pressed
		ran, ranAt = v.Magnitude, os.clock()
	end
	block(root, hum)
	-- At a sprint the prompt comes a third of a second earlier, and whoever presses early goes over it when they get there. Before, they stood at the wall for a moment first
	-- (measured 29 Dec 2026: 24 studs/s, then 3, then 19. Brady: "it should not slow u down at all")
	local runs = char:GetAttribute("Sprinting") == true
	local wait = runs and 0.6 or 0.25
	if os.clock() > lookAt then
		lookAt = os.clock() + (os.clock() - pressed < wait and 0 or 0.07)
		local look = workspace.CurrentCamera.CFrame.LookVector * FLAT
		seen = look.Magnitude > 0.05 and Vault.find(root, hum, look.Unit, runs and 0.32 or 0) or nil
	end
	-- The same key holds their breath (Client/Breath): then it climbs only for somebody who walks toward what is there
	local breathes = char:GetAttribute("Breathes") == true
	if seen and breathes and (hum.MoveDirection.Magnitude < 0.1 or hum.MoveDirection:Dot(seen.into) < 0.5 or char:GetAttribute("Holding")) then
		seen = nil
	end
	Breath.over = seen ~= nil
	local touch = View.touch()
	local pull = touch and View.pull ~= nil
	local kind = char:GetAttribute("Puffed") and "Tired" or char:GetAttribute("Sprinting") and (os.clock() - ranAt < 0.35 and "Fast" or "Medium") or v.Magnitude > View.Config.Survivor.Walk + 1 and "Tired" or "Slow"
	if alone(char, root, hum, v, dt or 1 / 60) then
		gui.Enabled, pressed, pushed = false, 0, 0
		go(char, root, front, kind, math.clamp(ran, 1, 34))
		seen, front = nil, nil
		return
	end
	local itself = touch and seen and runs and straight(seen, hum) -- no word and no button for what happens by itself
	-- with a prompt on the screen there is no second hint (Client/Hud). The button on a phone has its own place, there it may stay
	gui.Enabled = pull or seen ~= nil and not itself and (touch or not View.prompting)
	button(pull and "Pull" or touch and seen and not itself and "Climb" or nil, breathes)
	Press.pulse(thumb, touch and View.press == "Climb")
	group.Visible = seen ~= nil and not pull and not touch and not View.pops and not View.prompting and os.clock() > (View.flashing or 0) -- the word DONE after a job stands in the same place for a moment
	if not seen then
		return
	end
	cap.Visible = not touch
	setKey(UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and Enum.KeyCode.ButtonA or Enum.KeyCode.Space)
	if os.clock() - pressed < wait and (seen.front - root.Position * FLAT):Dot(seen.into) < Climb.near(root) then
		pressed = 0
		gui.Enabled = false
		go(char, root, seen, kind, math.clamp(ran, 1, 34))
		seen = nil
	end
end

return Vault
