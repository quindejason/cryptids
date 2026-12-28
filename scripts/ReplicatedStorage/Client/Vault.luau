--[[ Survivors jump through windows, over sills, fences, crates and logs. Monsters don't: their hull is too big for the opening (Brady,
     26 Dec 2026). Nothing has to be marked on a map. Whatever stands in front of a survivor is measured: a sill between Low and High, free
     room above it, and somewhere to stand behind it.
       Straight at it at full speed: fast, and heard far away. At full speed but at an angle: in between. Walking: slow, and almost silent.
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
local Action = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")
local V = View.Config.Survivor.Vault
local FLAT, UP = Vector3.new(1, 0, 1), Vector3.yAxis

local Vault = {}
local solid, room = RaycastParams.new(), OverlapParams.new()
solid.FilterType, solid.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
room.FilterType, room.RespectCanCollide = Enum.RaycastFilterType.Exclude, true

---------------------------------------------------------------- what is in front of me
-- { front, into, sill, thick, land (where the root ends up), key } or nil
function Vault.find(root, hum, look)
	local tall = hum.HipHeight + root.Size.Y / 2
	local list = View.actors()
	solid.FilterDescendantsInstances, room.FilterDescendantsInstances = list, list
	local floor = workspace:Raycast(root.Position, -UP * (tall + 6), solid)
	if not floor then
		return nil
	end
	local foot = floor.Position.Y
	local reach = V.Reach + (root.AssemblyLinearVelocity * FLAT).Magnitude * 0.07
	local hit
	for _, h in { 1.15, 1.8, 2.5 } do
		local r = workspace:Raycast(Vector3.new(root.Position.X, foot + h, root.Position.Z), look * reach, solid)
		if r and math.abs(r.Normal.Y) < 0.4 and (not hit or r.Distance < hit.Distance - 0.3) then
			hit = r
		end
	end
	if not hit then
		return nil
	end
	local into = -(hit.Normal * FLAT).Unit
	if into:Dot(look) < 0.55 then
		return nil
	end
	-- how high, and how thick
	local sill, thick = foot, nil
	for d = 0.1, V.Thick + 0.2, 0.3 do
		local p = hit.Position + into * d
		local top = workspace:Raycast(Vector3.new(p.X, foot + V.High + 0.8, p.Z), -UP * (V.High + 0.8 - 1), solid)
		if top then
			sill = math.max(sill, top.Position.Y)
		elseif sill > foot then
			thick = d
			break
		end
	end
	if not thick or sill - foot < V.Low or sill - foot > V.High then
		return nil
	end
	-- a way through, and if need be a little to the side of where they look
	local right = into:Cross(UP)
	local size = Vector3.new(V.Room.X, V.Room.Y, 0.6)
	for _, aside in { 0, 0.45, -0.45, 0.9, -0.9 } do
		local mid = hit.Position * FLAT + right * aside + UP * (sill + 0.12 + size.Y / 2)
		local from = mid - into * 0.9
		if not workspace:Blockcast(CFrame.lookAlong(from, into), size, into * (0.9 + thick + V.Beyond), solid) and #workspace:GetPartBoundsInBox(CFrame.lookAlong(from, into), size, room) == 0 then
			local behind = mid + into * (thick + V.Beyond)
			local ground = workspace:Raycast(behind, -UP * (V.Drop + size.Y), solid)
			if ground and ground.Position.Y < sill - 0.8 and #workspace:GetPartBoundsInBox(CFrame.lookAlong(ground.Position + UP * 2.7, into), Vector3.new(1.6, 4.4, 1), room) == 0 then
				local y = math.max(ground.Position.Y, foot - 1.2) + tall
				return {
					front = hit.Position * FLAT + right * aside, into = into, sill = sill, thick = thick, tall = tall,
					land = behind * FLAT + UP * y,
					key = string.format("%d %d %d", hit.Position.X // 5, sill // 3, hit.Position.Z // 5),
				}
			end
		end
	end
	return nil
end

---------------------------------------------------------------- the jump
local going, used = nil, {}
local function smooth(k)
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

local function finish(speed)
	local g = going
	going = nil
	for p, group in g.groups do
		p.CollisionGroup = group
	end
	Eyes.dip, Eyes.lean = 0, 0
	if speed and g.root.Parent then
		g.root.AssemblyLinearVelocity = g.at.into * speed
	end
	g.char:SetAttribute("VaultFor", nil)
end

local function go(char, root, at, kind)
	local seconds = V[kind] * (char:GetAttribute("Carrying") and V.Carry or 1)
	local list = used[at.key] or {}
	table.insert(list, os.clock())
	used[at.key] = list
	going = { char = char, root = root, at = at, kind = kind, seconds = seconds, t0 = os.clock(), from = root.Position, groups = {} }
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") then
			going.groups[d] = d.CollisionGroup
			d.CollisionGroup = "Vault" -- made by the server (Game/Ward): touches nothing
		end
	end
	char:SetAttribute("VaultAt", workspace:GetServerTimeNow())
	char:SetAttribute("VaultFor", seconds)
	Action:FireServer("Vault", kind)
	Vault.sound(root, kind, true)
end

-- Cloth, a hand on wood, feet on the other side. How far it carries is the price of the fast way.
function Vault.sound(root, kind, own)
	local far, loud = V.Heard[kind], kind == "Slow" and 0.35 or (kind == "Medium" or kind == "Tired") and 0.75 or 1
	if own then
		Sounds.play("Swing", 0.3 * loud, 0.9)
		task.delay(0.08, Sounds.play, "LogDrop", 0.35 * loud, 1.25)
	else
		Sounds.at("Swing", root, 0.5 * loud, far)
		task.delay(0.08, Sounds.at, "LogDrop", root, loud, far, 1.25)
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
	local way = g.kind == "Fast" and k or g.kind == "Medium" and k + 0.06 * math.sin(k * 2 * math.pi) or k + 0.11 * math.sin(k * 2 * math.pi)
	local a, b = g.from * FLAT, at.land * FLAT
	local flat = a:Lerp(b, way)
	local gone = (flat - at.front):Dot(at.into) -- studs behind the front of the sill
	local start = (a - at.front):Dot(at.into)
	local over = math.max(at.sill + V.Over, math.max(g.from.Y, at.land.Y) + 0.35) -- over a bench they don't duck
	local y
	if gone < -0.2 then
		y = g.from.Y + (over - g.from.Y) * smooth((gone - start) / math.max(0.05, -0.2 - start)) -- in the middle of a jump that is down
	elseif gone < at.thick + 0.2 then
		y = over
	else
		local last = (b - at.front):Dot(at.into)
		y = over + (at.land.Y - over) * ((gone - at.thick - 0.2) / math.max(0.05, last - at.thick - 0.2)) ^ 1.6
	end
	local pos = flat + UP * y
	g.root.CFrame = CFrame.lookAlong(pos, at.into)
	g.root.AssemblyLinearVelocity, g.root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
	local arc = math.sin(math.pi * k)
	Eyes.dip, Eyes.lean = 0.35 * arc, math.rad(g.kind == "Fast" and 9 or 5) * arc
	if k >= 1 then
		finish(g.kind == "Fast" and V.Out or g.kind == "Medium" and 9 or 3)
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

local function closed(key)
	local list = used[key]
	if not list then
		return false
	end
	for i = #list, 1, -1 do
		if os.clock() - list[i] > V.Forget then
			table.remove(list, i)
		end
	end
	return #list >= V.Times
end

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

function Vault.step()
	local char = View.char()
	local root = char and char.PrimaryPart
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local can = root and hum and not going and not Eyes.shot and View.playing() and View.role() == "Survivor" and not View.menu and not View.tapping and not View.holding and not root.Anchored
		and not (char:GetAttribute("Seat") or char:GetAttribute("Aboard") or char:GetAttribute("ChainLeft") or char:GetAttribute("BeingKilled"))
	if not can then
		seen, gui.Enabled, rail.CanCollide = nil, false, false
		Breath.over = going ~= nil
		return
	end
	block(root, hum)
	if os.clock() > lookAt then
		lookAt = os.clock() + (os.clock() - pressed < 0.3 and 0 or 0.07)
		local look = workspace.CurrentCamera.CFrame.LookVector * FLAT
		seen = look.Magnitude > 0.05 and Vault.find(root, hum, look.Unit) or nil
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
	local shut = closed(seen.key)
	line.Text = shut and "Not again. Find another way" or "Climb over"
	line.TextColor3 = shut and View.Red or View.Bone
	cap.Visible = not shut and not View.touch()
	thumb.Visible = not shut and View.touch()
	group.Visible = shut or not View.touch()
	setKey(UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and Enum.KeyCode.ButtonA or Enum.KeyCode.Space)
	if os.clock() - pressed < 0.25 and not shut then
		pressed = 0
		local v = root.AssemblyLinearVelocity * FLAT
		local straight = v.Magnitude > 1 and v.Unit:Dot(seen.into) or 0
		local S = View.Config.Survivor
		local kind = char:GetAttribute("Puffed") and "Tired" or char:GetAttribute("Sprinting") and v.Magnitude > S.Sprint * 0.8 and straight > V.Straight and "Fast" or char:GetAttribute("Sprinting") and "Medium" or v.Magnitude > S.Walk + 1 and "Tired" or "Slow"
		gui.Enabled = false
		go(char, root, seen, kind)
		seen = nil
	end
end

return Vault
