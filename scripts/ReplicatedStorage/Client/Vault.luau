--[[ Survivors jump through windows, over sills, fences, crates and logs. Monsters don't: their hull is too big for the opening (Brady,
     26 Dec 2026). Nothing has to be marked on a map. Whatever stands in front of a survivor is measured (Shared/Climb). The higher and the deeper it
     is, the longer they are on it: a big rock takes twice as long as a window.
       At a sprint, from whatever side: over it without losing any speed, and heard far away. Just starting to run: in between. Walking: slow, and almost silent.
       Running without any breath left: the slowest, and heard. A monster behind you catches you there (Brady, 27 Dec 2026).
       (Config.Survivor.Vault; the three ways are those of Dead by Daylight, see method/monster-styles.md)
     The same opening three times in a short while, and it is closed to them for a moment: nobody runs circles round one window.
     The body belongs to this computer, so this computer moves it. The server tells everybody else (Round, Actions.Vault). ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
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
function Vault.find(root, hum, look, ahead)
	return Climb.find(root, hum, look, View.actors(), ahead)
end

---------------------------------------------------------------- the jump
local going, used = nil, {}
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
	Climb.use(used, at.key)
	going = { char = char, root = root, at = at, kind = kind, speed = speed, seconds = seconds, t0 = os.clock(), from = root.Position, groups = {} }
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") then
			going.groups[d] = d.CollisionGroup
			d.CollisionGroup = "Vault" -- made by the server (Game/Ward): touches nothing
		end
	end
	char:SetAttribute("VaultAt", workspace:GetServerTimeNow())
	char:SetAttribute("VaultFor", seconds)
	Action:FireServer("Vault", kind, seconds)
	Vault.sound(root, kind, true)
end

-- Cloth, a hand on wood, feet on the other side. How far it carries is the price of the fast way.
function Vault.sound(root, kind, own, char) -- char: somebody else climbs. The monster reads it with the thud
	local far, loud = View.ear(V.Heard[kind]), kind == "Slow" and 0.35 or (kind == "Medium" or kind == "Tired") and 0.75 or 1
	if own then
		Sounds.play("Swing", 0.3 * loud, 0.9)
		task.delay(0.08, Sounds.play, "LogDrop", 0.35 * loud, 1.25)
	else
		Sounds.at("Swing", root, 0.5 * loud, View.role() == "Survivor" and math.min(far, View.Config.Noise.Level.Around) or far)
		task.delay(0.08, Cues.noise, "LogDrop", root, char and View.Config.Noise.Climb[1], far, { volume = loud, speed = 1.25, key = char, work = true })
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
		finish(g.kind == "Fast" and g.speed or g.kind == "Medium" and 9 or 3)
	end
end)

---------------------------------------------------------------- the button
local gui = View.screen("Vault", 3)
local group = View.group(gui, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.725), UDim2.fromOffset(300, 40))
local cap, setKey = View.key(group, 28, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, -58, 0.5, 0) })
local line = View.say(group, 20, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.5, -48, 0.5, 0), Size = UDim2.fromOffset(240, 26), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
gui.Enabled = false
-- On a phone Roblox takes its jump button away, because nobody can jump. In its place, only while there is something to climb over
local thumb = View.make("TextButton", { Name = "Climb", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -84, 1, -92), Size = UDim2.fromOffset(96, 96), Text = "", Visible = false,
	BackgroundColor3 = Color3.fromRGB(12, 11, 10), BackgroundTransparency = 0.6, AutoButtonColor = true }, gui)
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, thumb)
View.make("UIStroke", { Color = View.Bone, Transparency = 0.3, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, thumb)
View.icon(thumb, "Run", 46, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42) })
View.tag(thumb, 14, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.8), Size = UDim2.new(1, 0, 0, 14), Text = "Climb", TextWrapped = false })

local seen, lookAt, pressed = nil, 0, 0
local function press()
	pressed = os.clock()
end
UserInputService.JumpRequest:Connect(press) -- whatever they used to jump with
thumb.MouseButton1Down:Connect(press)
UserInputService.InputBegan:Connect(function(input, taken) -- no JumpRequest comes where jumping is switched off
	if not taken and (input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA) then
		press()
	end
end)

-- Whatever can be climbed can't be walked over: a wall only this body feels, along its front (Brady, 28 Dec 2026: "not walk up and over a bench")
local rail = View.make("Part", { Name = "Rail", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(4, 5, 0.3), CollisionGroup = "Default" }, nil)
local railAt = 0
local function block(root, hum)
	if os.clock() < railAt then
		return
	end
	railAt = os.clock() + 0.05
	local way = hum.MoveDirection * FLAT
	local at = way.Magnitude > 0.1 and Vault.find(root, hum, way.Unit)
	if at then
		rail.CFrame = CFrame.lookAlong(at.front * FLAT + UP * (at.sill + 1.2) - at.into * 0.35, at.into) -- a bit before it: not even a foot goes up
		rail.Parent = workspace
	end
	rail.CanCollide = at and true or false
end

local ran, ranAt = 0, 0 -- how fast they were at a sprint, and when
function Vault.step()
	local char = View.char()
	local root = char and char.PrimaryPart
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local can = root and hum and not going and not Eyes.shot and View.playing() and View.role() == "Survivor" and not View.menu and not View.tapping and not root.Anchored
		and not (char:GetAttribute("Seat") or char:GetAttribute("Aboard") or char:GetAttribute("ChainLeft") or char:GetAttribute("BeingKilled"))
	if not can then
		seen, gui.Enabled, rail.CanCollide = nil, false, false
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
	thumb.Position = breathes and UDim2.new(1, -292, 1, -44) or UDim2.new(1, -84, 1, -92)
	gui.Enabled = seen ~= nil and not View.prompting
	if not seen then
		return
	end
	local shut = Climb.shut(used, seen.key)
	line.Text = shut and "Not again. Find another way" or "Climb over"
	line.TextColor3 = shut and View.Red or View.Bone
	cap.Visible = not shut and not View.touch()
	thumb.Visible = not shut and View.touch()
	group.Visible = shut or not View.touch()
	setKey(UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and Enum.KeyCode.ButtonA or Enum.KeyCode.Space)
	if os.clock() - pressed < wait and not shut and (seen.front - root.Position * FLAT):Dot(seen.into) < Climb.near(root) then
		pressed = 0
		local kind = char:GetAttribute("Puffed") and "Tired" or char:GetAttribute("Sprinting") and (os.clock() - ranAt < 0.35 and "Fast" or "Medium") or v.Magnitude > View.Config.Survivor.Walk + 1 and "Tired" or "Slow"
		gui.Enabled = false
		go(char, root, seen, kind, math.clamp(ran, 1, 34))
		seen = nil
	end
end

return Vault
