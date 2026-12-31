--[[ Which button, now: the tutorials show it being pressed (Brady, 30 Dec 2026, 19:38 ET: "make the buttons pulse on mobile, and on computer or console a pop up shows with the button u need to press
     to do the thing the tutorial is asking u to do and it shows an [animation] of like the button clicking with a lil pulse").
       Press.ask(name, code, verb, words, action)   every frame, from Client/HuntUi; nil = nothing. Computer and controller: the key in the middle, pressed over and over. View.pops = it is there: the small
                                                    hint for the same key goes meanwhile (Client/Breath, Client/Vault, Client/Cues)
       View.press = name                            which button that is. "Use" = whatever is offered right now, its own key does it (Client/Hud)
       Press.key(cap, on, long, down)               a key that is pressed over and over. long: held. down: they are pressing it themselves
       Press.pulse(button, on)                      a round button on a phone swells, with a ring going out from it ]]
local View = require(script.Parent.View)

local Press = {}
local EVERY, LONG = 1.15, 2.3 -- seconds from press to press, and from hold to hold
local DOWN = Color3.fromRGB(122, 108, 84)
local rings, sizes = {}, {}

local function ring(holds, round, thick)
	local r = rings[holds]
	if not r then
		r = View.frame(holds, { Name = "Ring", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Visible = false })
		View.make("UICorner", { CornerRadius = round }, r)
		View.make("UIStroke", { Name = "Line", Color = View.Bone, Thickness = thick, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, r)
		rings[holds] = r
	end
	return r
end
local function size(holds)
	local s = sizes[holds]
	if not s then
		s = View.make("UIScale", { Name = "Presses" }, holds)
		sizes[holds] = s
	end
	return s
end
local function goesOut(r, k, much) -- k: 0 = at the edge, 1 = gone
	r.Visible = k > 0 and k < 1
	r.Size = UDim2.fromScale(1 + much * k, 1 + much * k)
	r.Line.Transparency = 0.15 + 0.85 * k
end

function Press.key(cap, on, long, down)
	if not on then
		if sizes[cap] and sizes[cap].Scale ~= 1 or rings[cap] and rings[cap].Visible then
			sizes[cap].Scale, rings[cap].Visible, cap.BackgroundColor3 = 1, false, View.Black
		end
		return
	end
	local every = long and LONG or EVERY
	local t = os.clock() % every
	local last = long and 1.6 or 0.3 -- until then it is down
	local k = down and 1 or t < 0.1 and t / 0.1 or t < last and 1 or math.max(0, 1 - (t - last) / 0.14)
	size(cap).Scale = 1 - 0.15 * k
	cap.BackgroundColor3 = View.Black:Lerp(DOWN, k)
	goesOut(ring(cap, UDim.new(0.2, 0), 2), (t - 0.08) / 0.6, 0.75)
end

function Press.pulse(button, on)
	if not on then
		if sizes[button] and sizes[button].Scale ~= 1 or rings[button] and rings[button].Visible then
			sizes[button].Scale, rings[button].Visible = 1, false
		end
		return
	end
	local t = os.clock() % EVERY / EVERY
	size(button).Scale = 1 + 0.12 * math.sin(math.min(t / 0.45, 1) * math.pi)
	local corner = button:FindFirstChildOfClass("UICorner")
	goesOut(ring(button, corner and corner.CornerRadius or UDim.new(1, 0), 3), (t - 0.1) / 0.75, 0.5)
end

local gui = View.screen("Press", 61)
local group = View.group(gui, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.665), UDim2.fromOffset(380, 92), 0.72)
group.Name, group.Visible = "Pop", false
View.shade(group, "Soft")
local row = View.frame(group, { Size = UDim2.fromScale(1, 1) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 20),
	SortOrder = Enum.SortOrder.LayoutOrder }, row)
local holder = View.frame(row, { Size = UDim2.fromOffset(58, 58) }) -- keeps its place while the key goes down
local cap, setKey = View.key(holder, 58, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
local both = View.frame(row, { Size = UDim2.fromOffset(0, 58), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1 })
View.make("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Left, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, both)
local verb = View.say(both, 17, { Size = UDim2.fromOffset(0, 20), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, TextTransparency = 0.25 })
local what = View.say(both, 28, { Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false, LayoutOrder = 1 })
local shows, since

function Press.ask(name, code, how, words, action)
	View.press = name
	local pops = name ~= nil and name ~= "Use" and code ~= nil and not View.touch() or false
	View.pops = pops or nil
	group.Visible = pops
	if not pops then
		shows = nil
		Press.key(cap, false)
		return
	end
	if shows ~= name then
		shows, since = name, os.clock()
	end
	verb.Text, what.Text = how .. " to", words
	setKey(code)
	holder.Size = cap.Size
	local k = math.clamp((os.clock() - since) / 0.2, 0, 1) -- it comes up from below
	group.Position = UDim2.new(0.5, 0, 0.665, 18 * (1 - k) ^ 2)
	Press.key(cap, true, how == "Hold", action ~= nil and action.Type == Enum.InputActionType.Bool and action:GetState() == true)
end

return Press
