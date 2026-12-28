--[[ Somebody is dragged out of a hiding place (Game/Hides.rip, times and ways in Shared/Drag). The server only puts both where they end. The way there is drawn here, on every
     screen, so that it runs smoothly and the hider hangs on the hand that pulls.
     The hider sees it from inside: the head turns to what is coming in, then the way out along its arm. The monster looks at the place until it has them. ]]
local GuiService = game:GetService("GuiService")
local Way = require(game:GetService("ReplicatedStorage").Shared.Drag)
local View = require(script.Parent.View)

local Drag = { mine = nil }
local live = {}
local TURN = 0.3 -- seconds until you look where you can run
local RAISE = 0.45 -- and until the monster looks up again

-- In a dark house nobody saw what had them. A little moonlight on its face, for the one who is dragged out only (like the one in Client/KillCam).
local lamp = View.make("Part", { Name = "DragLamp", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.1 }, nil)
local light = View.make("PointLight", { Color = Color3.fromRGB(196, 208, 230), Brightness = 0, Range = 12, Shadows = false }, lamp)
local LAMP = 0.9
local function lit(face, eye, much)
	if (lamp.Parent ~= nil) ~= (much > 0) then
		lamp.Parent = much > 0 and workspace or nil
	end
	if much > 0 then
		lamp.Position = face:Lerp(eye.Position, 0.5) + eye.RightVector * 1.5 + Vector3.new(0, 1, 0)
		light.Brightness = LAMP * much
	end
end

function Drag.start(monster, victim, o)
	local d = { monster = monster, victim = victim, o = o, since = os.clock(), low = o.low }
	live[victim] = d
	if victim == View.char() then
		Drag.mine = d
		d.view = workspace.CurrentCamera.CFrame
	elseif monster == View.char() then
		Drag.pulls = d
		d.view = workspace.CurrentCamera.CFrame
	end
	return d
end

function Drag.stop(victim) -- somebody saved them, or it lost its hold
	local d = live[victim]
	live[victim] = nil
	if d and d == Drag.mine then
		Drag.mine = nil
		lit(nil, nil, 0)
	elseif d and d == Drag.pulls then
		Drag.pulls = nil
	end
end

function Drag.on(d)
	return live[d.victim] == d
end

-- Before the bodies are drawn (PreSimulation)
function Drag.move()
	for victim, d in live do
		local t = os.clock() - d.since
		local a, b = d.monster.PrimaryPart, victim.PrimaryPart
		if t >= Way.Hit + (d == Drag.pulls and RAISE or TURN) or not a or not b or not d.monster.Parent or not victim.Parent then
			Drag.stop(victim)
		elseif t < Way.Hit then
			if a.Anchored then
				a.CFrame = Way.monster(d.o, t)
			end
			if b.Anchored then
				b.CFrame = Way.victim(d.o, t)
			end
		end
	end
end

local function skull(monster)
	local head = monster:FindFirstChild("Head", true)
	return head and head:IsA("BasePart") and head.Position or monster.PrimaryPart.Position + Vector3.new(0, 3, 0)
end

-- The hider's eyes. true: the camera is taken care of
function Drag.look()
	local d = Drag.mine
	local char = View.char()
	if not d or not char or d.victim ~= char or not d.monster.PrimaryPart then
		lit(nil, nil, 0)
		return false
	end
	local camera, t = workspace.CurrentCamera, os.clock() - d.since
	local still = GuiService.ReducedMotionEnabled
	local shake = still and 0 or (t < Way.Grip and 0.25 or 1) * math.max(0, 1 - math.abs(t - (t < 0.33 and Way.Brace or Way.Grip)) / 0.16)
	local wild = CFrame.Angles(math.rad(3) * shake * math.noise(t * 23, 1), math.rad(4) * shake * math.noise(t * 23, 7), math.rad(5) * shake * math.noise(t * 23, 13))
	if t < Way.Hit then
		local k = math.clamp((t - Way.Grip) / (Way.Hit - Way.Grip), 0, 1)
		local body = Way.victim(d.o, t)
		local head = body * Vector3.new(0, 1.5, 0)
		local target = skull(d.monster) - Vector3.new(0, 1.2 * (1 - k), 0)
		if d.low then -- along the floor, eyes on its feet, until there is nothing over them any more
			local up = Way.rise(t)
			head = Vector3.new(body.X, d.view.Position.Y + (head.Y - d.view.Position.Y) * up, body.Z)
			local feet = d.monster.PrimaryPart.Position
			target = Vector3.new(feet.X, d.view.Position.Y + 0.3, feet.Z):Lerp(target, up)
		end
		d.off = d.off or d.view.Position - head -- where the eyes are in there, seen from the body: that melts away, so that they never go backwards first
		local at = head + d.off * (1 - k * k * (3 - 2 * k))
		local to = CFrame.lookAt(at, target)
		local turn = math.clamp(t / 0.34, 0, 1)
		camera.CFrame = CFrame.new(at) * d.view.Rotation:Lerp(to.Rotation, turn * turn * (3 - 2 * turn)) * CFrame.Angles(0, 0, still and 0 or math.rad(d.low and 4 or 7) * math.sin(math.pi * k)) * wild
		d.last = camera.CFrame
		lit(skull(d.monster), camera.CFrame, math.clamp(t / Way.Grip, 0, 1))
		return true
	elseif d.last and char.PrimaryPart then -- on your feet: your eyes go where there is room
		local k = math.clamp((t - Way.Hit) / TURN, 0, 1)
		k = k * k * (3 - 2 * k)
		lit(skull(d.monster), d.last, 1 - k)
		camera.CFrame = CFrame.new(camera.CFrame.Position:Lerp(d.last.Position, (1 - k) ^ 2)) * d.last.Rotation:Lerp(CFrame.lookAlong(Vector3.zero, d.o.out.LookVector), k)
		return true
	end
	return false
end

-- The monster's: it can't look away while it has its arm in there. Runs before Cinema/Hands puts the camera into its head.
function Drag.aim()
	local d = Drag.pulls
	if not d or d.monster ~= View.char() then
		return
	end
	local t = os.clock() - d.since
	if t < Way.Hit then
		local camera = workspace.CurrentCamera
		local root = d.monster.PrimaryPart.Position
		if not d.eye then -- its real eyes, high up in its head (Cinema/Hands): the camera is still down at the root here, and from there it looked over the one it holds
			local off = d.view.Position - root
			d.eye = Vector2.new(math.min((off * Vector3.new(1, 0, 1)).Magnitude, 2), math.clamp(off.Y, 0, 5))
		end
		local target = (t < Way.Grip and d.o.inside or Way.victim(d.o, t)).Position + Vector3.new(0, 1, 0)
		local flat = (target - root) * Vector3.new(1, 0, 1)
		local at = root + Vector3.new(0, d.eye.Y, 0) + (flat.Magnitude > 0.1 and flat.Unit or Vector3.zero) * math.min(d.eye.X, flat.Magnitude - 1)
		local to = CFrame.lookAt(at, Vector3.new(target.X, math.max(target.Y, at.Y - 4.5), target.Z))
		local k = math.clamp(t / Way.Brace, 0, 1)
		camera.CFrame = CFrame.new(camera.CFrame.Position) * d.view.Rotation:Lerp(to.Rotation, k * k * (3 - 2 * k))
	else -- it looks up again, or it would only see the floor while they run. Only up and down: left and right is the player's
		local camera = workspace.CurrentCamera
		local k = math.clamp((t - Way.Hit) / RAISE, 0, 1)
		k = k * k * (3 - 2 * k)
		local done = d.raised or 0
		d.raised = k
		if done < 1 then
			local goal = math.clamp((d.view:ToOrientation()), -0.21, 0.1)
			camera.CFrame *= CFrame.Angles((goal - (camera.CFrame:ToOrientation())) * (k - done) / (1 - done), 0, 0)
		end
	end
end

-- A bunk has boards at the height of its eyes, and bent down it saw nothing else. There they stay in front of the edge and below that board, and look in. Runs after Cinema/Hands; the
-- arms stay where they are.
local BENT = 3.1 -- how far PullLow takes the eyes down (Cinema/Views)
local function board(d)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { d.monster, d.victim, workspace.CurrentCamera }
	params.RespectCanCollide = true
	local inside, near = d.o.inside.Position, d.o.near.Position
	local eye, y = near.Y + d.eye.Y - BENT, inside.Y
	for _ = 1, 3 do
		local under = workspace:Raycast(Vector3.new(inside.X, y, inside.Z), Vector3.new(0, 9, 0), params)
		if not under then
			break
		end
		local top = workspace:Raycast(under.Position + Vector3.new(0, 2, 0), Vector3.new(0, -2, 0), params)
		local low, high = under.Position.Y, top and top.Position.Y or under.Position.Y + 2
		if eye > low - 0.5 and eye < high + 1.8 then
			local from = Vector3.new(near.X, low + 0.1, near.Z)
			local edge = workspace:Raycast(from, Vector3.new(inside.X, low + 0.1, inside.Z) - from, params)
			return edge and { low = low, at = edge.Position, out = (edge.Normal * Vector3.new(1, 0, 1)).Unit }
		end
		y = high + 0.05
	end
	return nil
end

function Drag.under()
	local d = Drag.pulls
	local t = d and os.clock() - d.since
	if not d or not d.low or not d.eye or t >= Way.Hit or d.monster ~= View.char() then
		return
	end
	if d.board == nil then
		d.board = board(d) or false
	end
	if d.board then
		local function smooth(k)
			k = math.clamp(k, 0, 1)
			return k * k * (3 - 2 * k)
		end
		local b, camera = d.board, workspace.CurrentCamera
		local eye = camera.CFrame.Position
		local k = smooth(t / Way.Brace) * (1 - smooth((t - Way.Grip - 0.08) / (Way.Hit - Way.Grip - 0.08)))
		local before = (eye - b.at):Dot(b.out) -- studs in front of the edge
		local goal = Vector3.new(eye.X, math.min(eye.Y, b.low - 0.6), eye.Z) + b.out * math.max(0, 1 - before)
		local at = eye:Lerp(goal, k)
		local to = CFrame.lookAt(at, d.o.inside.Position + Vector3.new(0, 0.8, 0))
		camera.CFrame = CFrame.new(at) * camera.CFrame.Rotation:Lerp(to.Rotation, 0.6 * k)
	end
end

return Drag
