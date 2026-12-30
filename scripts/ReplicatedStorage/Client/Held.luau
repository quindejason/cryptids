--[[ What you have, and what it does (Brady, 29 Dec 2026: "make sure every item has a description on ur screen somewhere when u have it equipped"). One row for each
     thing: its picture, its name, one line, and the key that uses it. For everything: flares (Q), bandages (R), how many of them you have (two at the most, Shared/Pack), and
     what you carry in your hands (G puts it down). It stands there as long as you have the thing. New things come in bright, and then step back a little.
     Bottom left, over the row of pictures (Client/Hud). Not the top left: Roblox's chat and Discord lie there. On a phone it is in the middle of the left side, over
     the stick, and nothing in it takes a touch.
     The lines: Config.Stun.Tip, Config.Charms.<Id>.Tip, Config.Helpers.<Thing>.Tip, Config.Carries. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Helpers = require(script.Parent.Helpers)
local Config, Art = View.Config, View.Art
local Inputs = ReplicatedStorage:WaitForChild("Inputs")
local WIDE, HIGH, FRESH = 372, 52, 7

local Held = {}
local gui = View.screen("Held", 3)
local box = View.group(gui, Vector2.new(0, 1), UDim2.new(0, 28, 1, -138), UDim2.fromOffset(WIDE, HIGH * 3), 0.74, 0.88)
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, box)
local rows = {}
for i, key in { "Drop", "Help", "Stun" } do
	local r = View.frame(box, { Size = UDim2.fromOffset(WIDE, HIGH), LayoutOrder = i, Visible = false })
	local _, cloud = View.shade(r, "Right", 12, 1)
	local pic = View.icon(r, "Flare", 32, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0) })
	local head = View.frame(r, { Position = UDim2.fromOffset(44, 5), Size = UDim2.new(1, -44, 0, 20) })
	View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, head)
	local name = View.say(head, 18, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 20), TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left })
	local cap, set = View.key(head, 18, { LayoutOrder = 1 }, true)
	local tip = View.tag(r, 14, { Position = UDim2.fromOffset(44, 26), Size = UDim2.new(1, -44, 0, 20), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = false })
	rows[key] = { box = r, cloud = cloud, pic = pic, name = name, cap = cap, set = set, tip = tip, at = 0, k = 1 }
end

local function fill(key, name, icon, text, dt, glow)
	local r = rows[key]
	r.box.Visible = name ~= nil
	if not name then
		r.was = nil
		return
	end
	if r.was ~= name then
		r.was, r.at = name, os.clock()
		r.name.Text = name
		r.pic.Visible = icon ~= nil and Art.Cells[icon] ~= nil
		if r.pic.Visible then
			View.setIcon(r.pic, icon)
		end
	end
	if r.text ~= text then
		r.text, r.tip.Text = text, text
	end
	r.cap.Visible = not View.touch() -- there the button itself says it
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	r.set(Inputs.Survivor[key][pad and "Gamepad" or "Keyboard"].KeyCode)
	r.k = View.ease(r.k, (glow or os.clock() - r.at < FRESH) and 0 or 1, 4, dt)
	r.name.TextTransparency, r.tip.TextTransparency, r.pic.ImageTransparency = 0.1 * r.k, 0.05 + 0.2 * r.k, 0.25 * r.k
	r.tip.TextColor3 = glow and Color3.fromRGB(255, 226, 170) or View.Bone
	r.cloud.ImageTransparency = 0.35 + 0.2 * r.k
end

function Held.step(dt)
	local char = View.char()
	local on = View.playing() and View.role() == "Survivor" and View.alive() and not View.menu and not View.searching and not View.tapping and not View.State:GetAttribute("Ending")
		and not (View.calling and View.touch())
		and not (char:GetAttribute("BeingKilled") or char:GetAttribute("Seat") or char:GetAttribute("Aboard") or char:GetAttribute("Taken"))
	gui.Enabled = on
	if not on then
		return
	end
	local touch = View.touch()
	box.AnchorPoint, box.Position = Vector2.new(0, touch and 0.5 or 1), touch and UDim2.new(0, 18, 0.5, 0) or UDim2.new(0, 28, 1, -138)
	local K = char:GetAttribute("Charm") and Config.charm(View.State:GetAttribute("Cryptid")) or nil
	if K then
		local left = char:GetAttribute("Shots")
		fill("Stun", K.Name, K.Icon, K.Tip .. (left and " (" .. left .. " left)" or ""), dt)
	else
		local flares = char:GetAttribute("Flares") or 0
		fill("Stun", flares > 1 and flares .. " flares" or flares > 0 and "Flare" or nil, "Flare", Config.Stun.Tip, dt)
	end
	local helper = char:GetAttribute("Helper")
	local H = helper == Config.Helpers.Bandage.Name and Config.Helpers.Bandage or helper == Config.Helpers.Cans.Name and Config.Helpers.Cans or nil
	local now = false -- it can be used right here
	local text = H and H.Tip
	if H == Config.Helpers.Cans then
		now = Helpers.span ~= nil or char:GetAttribute("Helping") ~= nil
		text = now and H.Tip or H.Where
	elseif H then
		now = char:GetAttribute("Hurt") == true or View.mate ~= nil
		text = View.mate and "Bandage " .. (View.mate:GetAttribute("DisplayName") or "your friend") or now and H.Tip or H.Idle
	end
	fill("Help", H and ((char:GetAttribute("Helpers") or 1) > 1 and "2 " .. string.lower(H.Short) .. (H.Short:sub(-1) == "s" and "" or "s") or H.Name), H and H.Icon, text, dt, now)
	local thing = char:GetAttribute("Carrying")
	fill("Drop", thing, thing and Art.Cells[thing] and thing or "Drop", thing and (Config.Carries[thing] or "Bring it to where it belongs"), dt)
end

return Held
