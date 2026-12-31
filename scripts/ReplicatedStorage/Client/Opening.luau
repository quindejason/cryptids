--[[ The scene before somebody's first hunt (Brady, 30 Dec 2026, 12:10 ET: "a bot survivor hiding among corn stalks .. crouched down seemingly frightened, and then you hear it, the whistle, medium
     distance away, and then the screen fades to black as u come in control of el silbon"; 12:52 ET: "have her sitting on the ground curled up in fright when the whistle happens and try to make it
     more ominous", and no breathing). Seven seconds, one shot, no words: nothing but the wind, somebody curled up in the dark. The whistle. The head comes up, and then nothing moves any more. Game/Hunt sets the one who hides and waits until this says it is over.
       Opening.step(dt)   every frame, from Client/HuntUi. Returns how dark the screen is, 0 to 1, or nil while there is no scene
     The camera is Eyes.shot: everything else on the screen makes room for it by itself. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local Whistle = require(ReplicatedStorage:WaitForChild("Cinema"):WaitForChild("Whistle"))

local Opening = { skip = false }
local LONG, HEARS, OUT = 7.4, 2.7, 6.8 -- seconds; when he whistles; when it goes dark
local V3 = Vector3.new
local lamp -- the moon on its face: the night of the map alone is too dark to read a face in
local HUSH = 6.1 -- from here his whistle dies away: it is gone before the picture is (Brady, 30 Dec 2026, 18:40 ET)
local t, shot, whistled, starts, aim, done = nil, nil, false, false, nil, false
local call -- his whistle
local waited = 0
local cut = {} -- the stalks right in front of the lens: a whole bed of maize is one mesh, and somebody in the middle of it has leaves before their face from every side

local function ease(k)
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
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

-- From low between the stalks, a little to the side of its face, where nothing solid is in the way and maize stands behind it: in front of the village it does not look hidden
local function set(body, head)
	local look, params = body.PrimaryPart.CFrame.LookVector * V3(1, 0, 1), RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { body, View.char() }
	local maize = rows(head.Position)
	local best, score, free
	for _, a in { 24, -24, 12, -12, 40, -40, 55, -55, 75, -75 } do
		local way = CFrame.Angles(0, math.rad(a), 0):VectorToWorldSpace(look)
		local hit = workspace:Spherecast(head.Position + way * 0.9, 0.35, way * 8, params) -- everything but the maize
		local room, behind = (hit and hit.Distance or 8) + 0.9, 0
		for _, p in maize do
			local to = (p.Position - head.Position) * V3(1, 0, 1)
			if to.Magnitude > 1.5 and to.Unit:Dot(-way) > 0.8 then
				behind += 1
			end
		end
		local good = math.min(room, 7) + math.min(behind, 5) * 0.8 - math.abs(a) / 30
		if not score or good > score + 0.5 then
			best, score, free = way, good, room
		end
	end
	return { way = best, far = math.clamp(free - 0.4, 3.2, 6.5) }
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

local function stop(skipped)
	if t and not done then
		done = true
		ReplicatedStorage.Remotes.Hunt:FireServer("Opened", skipped)
	end
end

function Opening.step(dt)
	if View.State:GetAttribute("Phase") ~= "Opening" then
		if t then
			t, shot, aim, Eyes.shot, waited, done = nil, nil, nil, nil, 0, false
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
			t, whistled, starts, Opening.skip = 0, false, false, false
			shot = head and body.PrimaryPart and set(body, head)
			if not shot then -- nothing to show: straight into the hunt
				stop(true)
				return 1
			end
			part({ rows = rows(head.Position), head = head.Position, way = shot.way, far = shot.far })
			lamp = View.make("Part", { Name = "Moon", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V3(0.2, 0.2, 0.2), CFrame = CFrame.new(head.Position + shot.way * 3 + shot.way:Cross(V3(0, 1, 0)) * 3.5 + V3(0, 4.5, 0)) }, workspace)
			View.make("PointLight", { Color = Color3.fromRGB(176, 196, 232), Brightness = 0.8, Range = 13, Shadows = true }, lamp)
			aim = head.Position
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
	aim = aim:Lerp(head.Position, 1 - math.exp(-2.2 * dt)) -- the head shoots up, the camera only drifts after it
	local face = aim
	local up = V3(0, 1, 0)
	local far = shot.far * (1 - 0.42 * k)
	local shake = V3(math.noise(t * 0.7, 3), math.noise(t * 0.6, 9), math.noise(t * 0.8, 17)) * 0.07
	local eye = face + shot.way * far + up * (0.55 - 0.4 * k) + shake
	Eyes.shot = CFrame.lookAt(eye, face - up * 0.2 + shake * 0.4)
	body:SetAttribute("HeadYaw", 0)
	body:SetAttribute("Pitch", 0)
	if t > HEARS and not whistled then
		whistled = true
		local him = View.char()
		call = Whistle(Sounds, him and him.PrimaryPart or head, body.PrimaryPart)
	elseif t > HEARS + 0.4 and not starts then -- it hears him: the head comes up over the knees, and the shaking stops (only on this screen)
		starts = true
		body:SetAttribute("Working", "Heard")
		Sounds.at("Rustle", head, 0.35, 60)
	end
	if call and (t > HUSH or Opening.skip) then
		Sounds.fade(call, Opening.skip and 0.15 or OUT - HUSH)
		call = nil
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
