--[[ The signs over places in the world (Game/Kit, Kit:marker). A sign is a picture and how far it is, near by also its name.
     Tasks (o.kind = "Task", Brady, 29 Dec 2026): "every player can see the nearest 3 tasks to them, not all tasks or it might overwhelm the UI", the monster the nearest 5,
     through walls and without having found them first. Both kinds of task count together. What fits the thing in your hands has one of the three for sure.
     The last places and the ways out (o.kind = "Final"): "everyone sees both the exit tasks and their icons are yellow". Always all of them, however far.
     Nothing over what you are working on, nothing across the skill check, and fainter in the middle of the picture, where you look for somebody who hides.
     Not marked at all: what a mission wants you to search for. On the Wendigo's map that is the people in the snow (Scenarios/Wendigo has no marker for them).
       Marks.step(dt, who)   who = "Survivor", "Cryptid", "Watching" (sees what survivors see) or nil for nobody ]]
local CollectionService = game:GetService("CollectionService")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Seen = require(script.Parent.Seen)

local Marks = {}
local MANY = { Survivor = 3, Watching = 3, Cryptid = 5 }
local EVERY = 0.25 -- seconds: how often the nearest are looked for
local STAYS, LEEWAY = 0.85, 8 -- one that is shown counts as nearer than it is (times, studs), or two that are equally far would take turns
local FADES = 5 -- how quickly a sign comes and goes
local MINE = 9 -- studs from what you are working on: that sign is gone
local YELLOW = Color3.fromRGB(255, 206, 72)
local Middle = Vector2.new(0.5, 0.5)

local marks = {} -- part -> its sign
local chosen, last = {}, 0
local function add(at)
	if marks[at] or not at:IsDescendantOf(workspace) then
		return
	end
	local b = View.make("BillboardGui", { Name = "Marker", Adornee = at, AlwaysOnTop = true, Size = UDim2.fromOffset(220, 70), StudsOffsetWorldSpace = Vector3.new(0, 5, 0), LightInfluence = 0, ResetOnSpawn = false, Enabled = false }, View.player:WaitForChild("PlayerGui"))
	local dot = View.frame(b, { AnchorPoint = Middle, Position = UDim2.fromOffset(110, 20), Size = UDim2.fromOffset(9, 9), Rotation = 45, BackgroundColor3 = View.Red, BackgroundTransparency = 0 })
	local ring = View.frame(b, { AnchorPoint = Middle, Position = UDim2.fromOffset(110, 20), Size = UDim2.fromOffset(16, 16), Rotation = 45 })
	local stroke = View.make("UIStroke", { Color = View.Bone, Transparency = 0.25, Thickness = 1.5 }, ring)
	local pic = View.icon(b, "Flame", 30, { AnchorPoint = Middle, Position = UDim2.fromOffset(110, 20), Visible = false })
	local label = View.tag(b, 16, { Position = UDim2.fromOffset(0, 38), Size = UDim2.fromOffset(220, 17), TextStrokeTransparency = 0.6 })
	local far = View.tag(b, 14, { Position = UDim2.fromOffset(0, 55), Size = UDim2.fromOffset(220, 15), TextTransparency = 0.3, TextStrokeTransparency = 0.7 })
	marks[at] = { gui = b, label = label, far = far, dot = dot, ring = ring, stroke = stroke, pic = pic, k = 0 }
end
local function drop(at)
	if marks[at] then
		marks[at].gui:Destroy()
		marks[at], chosen[at] = nil, nil
	end
end
CollectionService:GetInstanceAddedSignal("Marker"):Connect(add)
CollectionService:GetInstanceRemovedSignal("Marker"):Connect(drop)
for _, at in CollectionService:GetTagged("Marker") do
	add(at)
end

-- The nearest tasks to here
local function choose(may, here, hands, many)
	local list = {}
	for at in marks do
		if at:GetAttribute("MarkerKind") == "Task" and may(at) then
			local d = (at.Position - here).Magnitude
			table.insert(list, { at = at, d = chosen[at] and d * STAYS - LEEWAY or d, fits = hands ~= "" and at:GetAttribute("MarkerFor") == hands })
		end
	end
	table.sort(list, function(a, b)
		return a.d < b.d
	end)
	table.clear(chosen)
	local fits = false
	for i = 1, math.min(many, #list) do
		chosen[list[i].at] = true
		fits = fits or list[i].fits
	end
	for i = many + 1, fits and 0 or #list do
		if list[i].fits then
			chosen[list[many].at], chosen[list[i].at] = nil, true
			break
		end
	end
end

function Marks.step(dt, who)
	local camera, char = workspace.CurrentCamera, View.char()
	local eye, size = camera.CFrame.Position, camera.ViewportSize
	local hands = char and char:GetAttribute("Carrying") or ""
	local function may(at)
		if who == "Cryptid" then
			return at:GetAttribute("MarkerHim") == true
		end
		local whose = at:GetAttribute("MarkerFor") -- see Kit:marker
		return who == "Watching" or who ~= nil and (whose == nil or whose == hands) and Seen.has(at)
	end
	if os.clock() - last > EVERY then
		last = os.clock()
		choose(may, who ~= "Watching" and char and char.PrimaryPart and char.PrimaryPart.Position or eye, hands, MANY[who] or 0)
	end
	local work = View.tapping
	local pulse = 13 + 3 * math.sin(os.clock() * 3)
	for at, m in marks do
		local kind = at:GetAttribute("MarkerKind")
		local on = Eyes.shot == nil and at:GetAttribute("MarkerSeen") ~= "never" and may(at) and (kind ~= "Task" or chosen[at] == true)
		if on and work and (work.Position - at.Position).Magnitude < MINE then
			on = false
		end
		local clear = 1
		if on or m.k > 0.01 then
			local p, ahead = camera:WorldToViewportPoint(at.Position + Vector3.new(0, 5, 0))
			local x, y = p.X / size.X - 0.5, p.Y / size.Y
			if ahead and kind then
				local out = math.sqrt((x * size.X / size.Y) ^ 2 + (y - 0.5) ^ 2) -- from the middle, in heights of the picture
				clear = math.clamp((out - 0.05) / 0.13, kind == "Final" and 0.7 or 0.55, 1) -- 0.3 was next to nothing at 65 m, just when you walk towards it (seen 29 Dec)
				if work and math.abs(x) < 0.24 and y > 0.52 then -- there is the skill check
					clear = 0
				end
			end
		end
		m.k = (Eyes.shot or View.smoked() > 0.3) and 0 or View.ease(m.k, on and clear or 0, FADES, dt)
		m.gui.Enabled = m.k > 0.02
		if m.gui.Enabled then
			local final = kind == "Final"
			local d = (eye - at.Position).Magnitude
			local icon = at:GetAttribute("MarkerIcon") -- a picture says enough from far away. The words come when you are near
			if icon and m.icon ~= icon then
				m.icon = icon
				View.setIcon(m.pic, icon)
			end
			if m.final ~= final then
				m.final = final
				m.pic.Size = UDim2.fromOffset(final and 40 or 28, final and 40 or 28)
				m.pic.ImageColor3, m.label.TextColor3, m.far.TextColor3 = final and YELLOW or View.Bone, final and YELLOW or View.Bone, final and YELLOW or View.Bone
				m.dot.BackgroundColor3 = final and YELLOW or View.Red
				m.stroke.Color = final and YELLOW or View.Bone
			end
			m.pic.Visible, m.dot.Visible, m.ring.Visible = icon ~= nil, icon == nil, icon == nil
			local k = m.k * (final and 1 or 1 - math.clamp((d - 60) / 400, 0, 0.35))
			m.pic.ImageTransparency, m.dot.BackgroundTransparency, m.stroke.Transparency = 1 - k, 1 - k, 1 - 0.75 * k
			m.label.TextTransparency, m.label.TextStrokeTransparency = 1 - k, 1 - 0.4 * k
			m.far.TextTransparency, m.far.TextStrokeTransparency = 1 - 0.75 * k, 1 - 0.3 * k
			m.label.Text = (final or not icon or d < 45) and at:GetAttribute("Label") or ""
			m.far.Text = d > 14 and math.round(d / 3.2) .. " m" or ""
			m.dot.Size = UDim2.fromOffset(pulse * 0.65, pulse * 0.65)
		end
	end
end

return Marks
