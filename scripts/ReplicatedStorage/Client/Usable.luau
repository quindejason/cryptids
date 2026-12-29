--[[ What can be used shows itself by a thin light edge (Brady, 28 Dec 2026: "everything interactable is highlighted at least when it can be used").
       - whatever the prompt on the screen belongs to
       - things to pick up and chests from a few steps away (tag "Near", attribute Far = studs), at most MANY at a time
       - what can be pulled down has an edge of its own, red, and it lights up seconds before you are there (Client/Pulls)
       - hiding places only from close by and only while you look at them: their prompt does that by itself
     Never through walls: this is no radar. A place on the map is often an invisible part around the thing, then the visible things inside it get the edge. ]]
local CollectionService = game:GetService("CollectionService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local View = require(script.Parent.View)

local Usable = {}
local MANY, FADE = 5, 7
local EDGE = Color3.fromRGB(255, 226, 170)
local RED = Color3.fromRGB(255, 92, 66) -- only what can be pulled down, like the rag on it (Client/Pulls says which, and how strongly)
local shown = {} -- thing -> { lines, k }
local prompt, asked = nil, 0
local wanted = {}
local gui = View.make("Folder", { Name = "Usable" }, View.screen("UsableEdges", 1))

ProximityPromptService.PromptShown:Connect(function(p)
	prompt = p
end)
ProximityPromptService.PromptHidden:Connect(function(p)
	prompt = prompt ~= p and prompt or nil
end)

local seen = setmetatable({}, { __mode = "k" })
local function visible(d)
	return d:IsA("BasePart") and d.Transparency < 0.95 and d.Name ~= "Glow"
end
-- The visible things that belong to a part: itself, its model, what hangs on it, or what stands inside it
function Usable.things(part) -- also for a finger (Client/Taps)
	local list = seen[part]
	if list and list[1] and list[1].Parent then
		return list
	end
	list = {}
	local model = part:FindFirstAncestorOfClass("Model")
	if visible(part) then
		list[1] = model and model:FindFirstChild("Lying") and model or part
	elseif model and model:GetExtentsSize().Magnitude < 9 then
		list[1] = model
	else
		for _, d in part:GetDescendants() do
			if visible(d) and #list < 3 then
				table.insert(list, d)
			end
		end
		local around, near = OverlapParams.new(), {}
		around.FilterType, around.FilterDescendantsInstances, around.MaxParts = Enum.RaycastFilterType.Exclude, { part, table.unpack(View.actors()) }, 40
		for _, d in workspace:GetPartBoundsInBox(part.CFrame, part.Size + Vector3.one, around) do
			local at = part.CFrame:PointToObjectSpace(d.Position)
			local half = part.Size / 2 + Vector3.one * 0.6
			if visible(d) and math.abs(at.X) < half.X and math.abs(at.Y) < half.Y and math.abs(at.Z) < half.Z and d.Size.Magnitude < part.Size.Magnitude * 1.5 then
				table.insert(near, d)
			end
		end
		table.sort(near, function(a, b)
			return a.Size.Magnitude > b.Size.Magnitude
		end)
		for i = 1, math.min(#near, 4 - #list) do
			table.insert(list, near[i])
		end
	end
	seen[part] = list
	return list
end

local function find(root, him)
	table.clear(wanted)
	local at = prompt and prompt.Parent
	at = at and at:IsA("Attachment") and at.Parent or at
	if at and at:IsA("BasePart") and prompt.Enabled and prompt:GetAttribute("ForRole") == View.role() then
		wanted[at] = 1
	end
	local near = {}
	for _, part in him and {} or CollectionService:GetTagged("Near") do
		if part:IsA("BasePart") then
			local d = (part.Position - root.Position).Magnitude
			if d < (part:GetAttribute("Far") or 26) and not wanted[part] then
				table.insert(near, { part, d })
			end
		end
	end
	table.sort(near, function(a, b)
		return a[2] < b[2]
	end)
	for i = 1, math.min(#near, MANY) do
		wanted[near[i][1]] = 0.7
	end
end

function Usable.step(dt)
	local char = View.char()
	local root = char and char.PrimaryPart
	local him = View.role() == "Cryptid" -- he only gets the edge of what his own prompt is about (Client/Hud), never of what is there for the others
	local on = root and View.playing() and (him or View.role() == "Survivor") and not char:GetAttribute("Hiding") and not View.menu
	if not on then
		table.clear(wanted)
	elseif os.clock() > asked then
		asked = os.clock() + 0.15
		find(root, him)
	end
	for part, k in on and not him and View.pulls or {} do
		wanted[part] = k
	end
	for part in wanted do
		if not (on and View.pulls and View.pulls[part]) and CollectionService:HasTag(part, "Pull") then
			wanted[part] = nil -- it lies behind them by now
		end
	end
	for part in wanted do
		if not shown[part] then
			local lines = {}
			local pull = part:GetAttribute("Index") ~= nil
			local color = pull and RED or EDGE
			for _, d in pull and { part } or Usable.things(part) do -- a part and all that hangs in it: one line round the whole of it
				table.insert(lines, View.make("Highlight", { Adornee = d, FillColor = color, FillTransparency = 1, OutlineColor = color, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded }, gui))
			end
			shown[part] = { lines = lines, k = 0 }
		end
	end
	for part, s in shown do
		local aim = part.Parent and wanted[part] or 0
		local k = View.ease(s.k, aim, FADE, dt)
		if aim == 0 and k < 0.02 then
			for _, l in s.lines do
				l:Destroy()
			end
			shown[part] = nil
		elseif math.abs(k - s.k) > 0.001 then
			s.k = k
			for _, l in s.lines do
				l.OutlineTransparency, l.FillTransparency = math.max(0.02, 1 - 0.75 * k), 1 - (l.OutlineColor == RED and 0.2 or 0.1) * k
			end
		end
	end
end

return Usable
