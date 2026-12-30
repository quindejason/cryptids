--[[ The scene before somebody's first hunt (Brady, 30 Dec 2026, 12:10 ET: "a bot survivor hiding among corn stalks .. crouched down seemingly frightened, and then you hear it, the whistle, medium
     distance away, and then the screen fades to black as u come in control of el silbon"). Eight seconds, one shot, no words. Game/Hunt sets the one who hides and waits until this says it is over.
       Opening.step(dt)   every frame, from Client/HuntUi. Returns how dark the screen is, 0 to 1, or nil while there is no scene
     The camera is Eyes.shot: everything else on the screen makes room for it by itself. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local Whistle = require(ReplicatedStorage:WaitForChild("Cinema"):WaitForChild("Whistle"))

local Opening = { skip = false }
local LONG, HEARS, OUT = 8.2, 3.3, 7.2 -- seconds; when he whistles; when it goes dark
local V3 = Vector3.new
local lamp -- the moon on its face: the night of the map alone is too dark to read a face in
local t, shot, breath, whistled, gasped, done = nil, nil, nil, false, false, false
local waited = 0
local cut = {} -- the stalks right in front of the lens: a whole bed of maize is one mesh, and somebody in the middle of it has leaves before their face from every side

local function hush()
	if breath then
		breath:Stop()
		breath = nil
	end
end

local function ease(k)
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

-- From low between the stalks, a little to the side of its face, where nothing solid is in the way
local function set(body, head)
	local look, params = body.PrimaryPart.CFrame.LookVector * V3(1, 0, 1), RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { body, View.char() }
	local best, score
	for _, a in { 35, -35, 20, -20, 55, -55, 75, -75, 100, -100 } do
		local way = CFrame.Angles(0, math.rad(a), 0):VectorToWorldSpace(look)
		local hit = workspace:Spherecast(head.Position + way * 0.9, 0.35, way * 8, params) -- everything but the maize
		local room = (hit and hit.Distance or 8) + 0.9 - math.abs(a) / 60
		if not score or room > score + 0.5 then
			best, score = way, room
		end
	end
	return { way = best, far = math.clamp(score - 0.4, 3.2, 6.5) }
end

local function part(shut) -- the stalks between the lens and them stay away on this screen, all others stand
	for _, p in cut do
		p.LocalTransparencyModifier = 0
	end
	table.clear(cut)
	if not shut then
		return
	end
	local head, eye = shut.head, shut.head + shut.way * (shut.far + 0.5)
	for _, p in shut.rows do
		for i = 0, 6 do
			local at = p.CFrame:PointToObjectSpace(head:Lerp(eye, i / 6))
			if math.abs(at.X) < p.Size.X / 2 + 0.7 and math.abs(at.Z) < p.Size.Z / 2 + 0.7 then
				p.LocalTransparencyModifier = 1
				table.insert(cut, p)
				break
			end
		end
	end
end

local function rows(head) -- no query finds the maize (CanQuery is off), so it is looked for by hand
	local out, map = {}, workspace:FindFirstChild("ActiveMap")
	for _, p in map and map:GetDescendants() or {} do
		if p.Name == "MaizeRow" and p:IsA("BasePart") and (p.Position - head).Magnitude < 20 then
			table.insert(out, p)
		end
	end
	return out
end

local function stop(skipped)
	if t and not done then
		done = true
		hush()
		ReplicatedStorage.Remotes.Hunt:FireServer("Opened", skipped)
	end
end

function Opening.step(dt)
	if View.State:GetAttribute("Phase") ~= "Opening" then
		if t then
			t, shot, breath, Eyes.shot, waited, done = nil, nil, nil, nil, 0, false
			part()
			if lamp then
				lamp:Destroy()
				lamp = nil
			end
		end
		return nil
	end
	local body = View.actors("Survivor")[1]
	local head = body and body:FindFirstChild("Head")
	if not t then
		waited += dt
		if head and body.PrimaryPart and waited > 0.5 or waited > 5 then
			t, whistled, gasped, Opening.skip = 0, false, false, false
			shot = head and body.PrimaryPart and set(body, head)
			if not shot then -- nothing to show: straight into the hunt
				stop(true)
				return 1
			end
			part({ rows = rows(head.Position), head = head.Position, way = shot.way, far = shot.far })
			lamp = View.make("Part", { Name = "Moon", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V3(0.2, 0.2, 0.2), CFrame = CFrame.new(head.Position + shot.way * 3 + shot.way:Cross(V3(0, 1, 0)) * 3.5 + V3(0, 3.5, 0)) }, workspace)
			View.make("PointLight", { Color = Color3.fromRGB(176, 196, 232), Brightness = 1.5, Range = 15, Shadows = false }, lamp)
			breath = Sounds.at("Pant", head, 0.5, 60, 1.05)
		end
		return 1
	end
	if not (head and shot) or done then
		-- In the dark the lens already goes where his eyes will be, turned to the stalks: the camera carries on from there. Turned later it springs back, on a phone within one frame
		local me = View.char() and View.char().PrimaryPart
		local way = me and body and body.PrimaryPart and (body.PrimaryPart.Position - me.Position) * V3(1, 0, 1)
		if way and way.Magnitude > 1 then
			Eyes.shot = CFrame.lookAlong(me.Position + V3(0, 1.5, 0), way)
		end
		return 1
	end
	t += dt
	local k = ease(t / LONG)
	local face = head.Position
	local up = V3(0, 1, 0)
	local far = shot.far * (1 - 0.32 * k)
	local shake = V3(math.noise(t * 0.7, 3), math.noise(t * 0.6, 9), math.noise(t * 0.8, 17)) * 0.12
	local eye = face + shot.way * far + up * (0.5 - 0.7 * k) + shake
	Eyes.shot = CFrame.lookAt(eye, face - up * 0.2 + shake * 0.4)
	-- the head: small quick looks, then it hears him, stands still, and turns that way very slowly
	local yaw, pitch
	if t < HEARS + 0.25 then
		local n = math.noise(math.floor(t * 1.4) * 7.3, 1.7)
		yaw, pitch = math.clamp(n * 2.4, -0.8, 0.8), -0.12 + math.noise(t * 6, 5) * 0.08
	else
		local late = ease((t - HEARS - 1.1) / 2.2)
		yaw, pitch = 1.15 * late, -0.05 + 0.12 * late
	end
	body:SetAttribute("HeadYaw", yaw)
	body:SetAttribute("Pitch", pitch)
	if t > HEARS and not whistled then
		whistled = true
		hush() -- it holds its breath
		local him = View.char()
		Whistle(Sounds, him and him.PrimaryPart or head, body.PrimaryPart)
	elseif t > HEARS + 0.35 and not gasped then
		gasped = true
		Sounds.at("BreathIn", head, 0.7, 60)
	end
	if t > LONG or Opening.skip then
		stop(Opening.skip)
	end
	return math.max(1 - t / 0.9, (t - OUT) / (LONG - OUT), 0)
end

function Opening.pressed() -- Skip
	if t and t > 0.4 then
		Opening.skip = true
	end
end

return Opening
