--[[ Things to pull down, for somebody who runs (Brady, 29 Dec 2026, 13:36 ET: "it needs to be easier to do as u run by, like they should get highlighted when ur running
     towards them and have sum time to plan", "make it clear to the survivor what is and isn't a pulldown").
       - While you run, whatever you run towards lights up RED, like the rag on it, about 2.7 seconds before you are there: the next one strongly, the two after it faintly.
         Nothing else on the map has this red edge. Walk or stand, and only the one right beside you shows, so the map doesn't glow.
       - From Tap.Before studs ahead to Tap.After behind there is one button for it, before every other prompt: one tap, no stopping, no looking at it.
         The server lets it fall as soon as it lands behind you (Game/Topples).
     The next one also carries a small sign over it, which is there in snow and fog and on a small screen as well. Never through a wall.
       View.pulls = { [part] = how strong }   for the light edge (Client/Usable)      View.pull = { text, object, go, part }   for the button (Client/Hud) and a tap on it (Client/Taps)
     Numbers: Config.Topples.Tap and .Light. ]]
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local T = View.Config.Topples
local FLAT = Vector3.new(1, 0, 1)
local RED = Color3.fromRGB(255, 92, 66)
local RUNS = 11.5 -- studs a second: faster than a walk

local Pulls = {}
View.pulls = {}
local asked, target, tapped = 0, nil, {}
local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide, ray.IgnoreWater = Enum.RaycastFilterType.Exclude, true, true

local gui = View.screen("PullSign", 2)
local sign = View.make("BillboardGui", { Name = "Sign", Size = UDim2.fromOffset(40, 40), AlwaysOnTop = true, LightInfluence = 0, Enabled = false, ResetOnSpawn = false }, gui)
local back = View.frame(sign, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(18, 14, 12), BackgroundTransparency = 0.35 })
View.make("UICorner", { CornerRadius = UDim.new(1, 0) }, back)
local edge = View.make("UIStroke", { Color = RED, Thickness = 2 }, back)
local icon = View.icon(back, "Pull", 0)
icon.AnchorPoint, icon.Position, icon.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.72, 0.72)

local function word(part)
	return T.Words[part:GetAttribute("Kind") or "Tree"] or T.Words.Tree
end
local function rag(part)
	local at = part:FindFirstChild("Rag")
	return at and at.WorldPosition or part.Position
end
local people = {}
local function seen(from, part)
	ray.FilterDescendantsInstances = { part, table.unpack(people) }
	local way = rag(part) - from
	return workspace:Raycast(from, way * 0.97, ray) == nil
end

local function go()
	local o = target
	if o and o.Parent and not o:GetAttribute("Fell") and (tapped[o] or 0) < os.clock() then
		tapped[o] = os.clock() + T.Tap.Wait
		Sounds.play("Rustle", 0.4)
		Remotes.Action:FireServer("Pull", o:GetAttribute("Index"))
	end
end

local function look(root, char)
	local lit = {}
	target = nil
	local v = root.AssemblyLinearVelocity * FLAT
	local runs = v.Magnitude > RUNS
	local ahead, p = runs and v.Unit or nil, root.Position
	local eye = p + Vector3.new(0, 1.5, 0)
	local list, best = {}, nil
	for _, part in CollectionService:GetTagged("Pull") do
		if not part:IsDescendantOf(workspace) or part:GetAttribute("Fell") then
			continue
		end
		local way = (part.Position - p) * FLAT
		local far = way.Magnitude
		if math.abs(part.Position.Y - p.Y) > 16 or far > v.Magnitude * T.Light.Seconds + 12 and far > 12 then
			continue
		end
		if runs then
			local along = way:Dot(ahead)
			local side = math.sqrt(math.max(0, far * far - along * along))
			if along > -T.Tap.After and side < math.max(T.Tap.Side, 4 + along * 0.42) and along < v.Magnitude * T.Light.Seconds then
				table.insert(list, { part = part, along = along, side = side, d = math.abs(along) + side * 0.6 + (along < 0 and 6 or 0) })
			end
		elseif far < T.Light.Calm then
			table.insert(list, { part = part, along = 0, side = far, d = far })
		end
	end
	table.sort(list, function(a, b)
		return a.d < b.d
	end)
	people = #list > 0 and View.actors() or people
	local n = 0
	for _, o in list do
		if n >= (runs and T.Light.Many or 1) then
			break
		end
		if seen(eye, o.part) then
			n += 1
			lit[o.part] = n == 1 and 1.25 or 0.55
			best = best or o
			if not target and (runs and o.along < T.Tap.Before and o.side < T.Tap.Side or not runs) then
				target = o.part
			end
		end
	end
	return lit, best and best.part, runs
end

local first
function Pulls.step(dt)
	local char = View.char()
	local root = char and char.PrimaryPart
	local on = root and View.role() == "Survivor" and View.playing() and View.alive() and not View.menu and not View.leave and not View.tapping and not char:GetAttribute("Hiding")
		and not char:GetAttribute("Taken") and not char:GetAttribute("BeingKilled") and not char:GetAttribute("Aboard") and not char:GetAttribute("Seat") and not char:GetAttribute("Working")
	if not on then
		target, first = nil, nil
		table.clear(View.pulls)
		View.pull, sign.Enabled = nil, false
		return
	end
	if os.clock() > asked then
		asked = os.clock() + 0.08
		local lit, next_, runs = look(root, char)
		View.pulls = lit
		first = runs and next_ or nil
		local mine = target and (runs or not View.prompting) and (tapped[target] or 0) < os.clock()
		View.pull = mine and { text = "Pull it down", object = word(target), go = go, first = runs, part = target } or nil
	end
	sign.Enabled = first ~= nil and first.Parent ~= nil
	if sign.Enabled then
		local tree = (first:GetAttribute("Kind") or "Tree") == "Tree"
		sign.Adornee = first
		sign.StudsOffsetWorldSpace = Vector3.new(0, tree and -1.5 or first.Size.Y / 2 + 1.2, 0)
		local close = target == first
		local size = close and 46 or 34
		sign.Size = sign.Size:Lerp(UDim2.fromOffset(size, size), math.min(1, dt * 12))
		edge.Thickness = close and 3 or 2
		icon.ImageColor3 = (tapped[first] or 0) > os.clock() and RED or View.Bone
	end
end

UserInputService.InputBegan:Connect(function(input, taken)
	if View.pull and not taken and (input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonX) then
		go()
	end
end)

return Pulls
