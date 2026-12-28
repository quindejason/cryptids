--[[ Everything a player can unlock, and how it is put on. Looks only: no light shines further than the plain one or gives more light (even,
     and Looks.shape: a wider beam is as much dimmer), and no monster is smaller, quieter or harder to see. So nobody buys an advantage,
     and nobody is asked to.
       Looks.Lights[name], Looks.Monsters[name]     Looks.list = both, in the order they are shown
         { Name, Line (one short sentence), Cost or Level (never both), light things or For (which monster) and tint }
       Looks.wear(body, name)     puts a monster's look on a body (the server on the real one, the screens on their pictures)
       Looks.beam(name)           colour and how strong, so that every colour is as bright to the eye as the plain one
       Looks.shape(name)          how wide its beam is (degrees), how much dimmer for that, and whether it is a flame that flickers
     To add one: a line here. Names (the keys) are saved with the players, so never change a key and never give one away twice. ]]
local rgb = Color3.fromRGB
local M = Enum.Material
local Looks = {}

local PLAIN = rgb(255, 236, 204)
Looks.Plain = { body = rgb(74, 76, 78), dark = rgb(38, 38, 40), head = rgb(84, 86, 88), metal = M.Metal, beam = PLAIN }

-- body, dark (the rings), head: the colours of the lamp. kit: a model out of CinemaKit or ForgeKit.HandLamps instead, hanging from the
-- hand. long: how tall it is. hold: it is held by its body, so far down from its top (0 to 1), not by a handle on top.
-- cone: how wide its beam is (the plain one: 46). flame: it burns, and flickers a little.
-- Brady, 28 Dec 2026: "Cosmetics, flashlights for example, need more work". The last three are shapes of their own (art/source/archive/lamps.py).
Looks.Lights = {
	Ranger = { Order = 1, Name = "Ranger green", Line = "Standard issue, Bluff Creek, 1967.", Cost = 60, body = rgb(62, 78, 52), dark = rgb(28, 32, 24), head = rgb(80, 96, 66), metal = M.Metal, beam = rgb(255, 238, 200) },
	Signal = { Order = 2, Name = "Signal red", Line = "So they can find you. So can it.", Cost = 90, body = rgb(140, 32, 26), dark = rgb(30, 28, 28), head = rgb(160, 44, 34), metal = M.SmoothPlastic, beam = rgb(255, 226, 206) },
	Brass = { Order = 3, Name = "Miner's brass", Line = "Polished by somebody who didn't come back for it.", Level = 5, body = rgb(172, 130, 62), dark = rgb(88, 62, 30), head = rgb(196, 152, 78), metal = M.Metal, beam = rgb(255, 222, 168) },
	Ice = { Order = 4, Name = "North face", Line = "Cold to hold.", Cost = 160, body = rgb(150, 170, 184), dark = rgb(62, 78, 92), head = rgb(186, 206, 218), metal = M.Metal, beam = rgb(222, 238, 255) },
	Camp = { Order = 5, Name = "Camp lantern", Line = "The cook hung it by the door every night.", Level = 10, kit = "Lantern", long = 1.05, beam = rgb(255, 214, 158) },
	Ship = { Order = 6, Name = "Ship's lantern", Line = "Found on the shore. No ship was missing.", Level = 20, kit = "LochLantern", long = 1.25, beam = rgb(255, 224, 176) },
	Service = { Order = 7, Name = "Service light", Line = "Clips to a belt. It was on somebody's, once.", Cost = 220, kit = "AngleLamp", long = 1.1, hold = 0.62, cone = 38, beam = rgb(246, 244, 216) },
	Watchman = { Order = 8, Name = "Watchman's lantern", Line = "Six volts. He left it burning.", Cost = 300, kit = "BoxLamp", long = 1.15, cone = 56, beam = rgb(255, 246, 222) },
	Carbide = { Order = 9, Name = "Carbide lamp", Line = "It burns. Keep it off your sleeve.", Level = 15, kit = "CarbideLamp", long = 0.95, cone = 50, flame = true, beam = rgb(255, 204, 138) },
}

-- tint: how much of red, green and blue is left, for the fur, the skin and the head. The picture underneath stays, so eyes and every hair do too.
Looks.Monsters = {
	RedYeti = { Order = 1, For = "Yeti", Name = "The red one", Line = "The herders say there are two kinds. This is the one that eats yaks.", Cost = 250, tint = { Fur = { 0.86, 0.56, 0.4 }, Skin = { 0.88, 0.62, 0.48 }, Head = { 0.92, 0.68, 0.55 } } },
	OldGrey = { Order = 2, For = "Bigfoot", Name = "Old grey", Line = "Older than the road, and he remembers the trees.", Cost = 250, tint = { Fur = { 1.0, 1.12, 1.24 }, Skin = { 1.02, 1.1, 1.2 }, Head = { 1.02, 1.08, 1.16 } } },
	Frozen = { Order = 3, For = "Wendigo", Name = "Heart of ice", Line = "They say its heart is ice. This winter the rest followed.", Cost = 250, tint = { Fur = { 0.82, 0.94, 1.1 }, Skin = { 0.74, 0.9, 1.08 }, Head = { 0.8, 0.92, 1.08 } } },
	Postcard = { Order = 4, For = "Krampus", Name = "Postcard red", Line = "How they drew him on the cards, 1903.", Cost = 250, tint = { Fur = { 1.3, 0.72, 0.6 }, Skin = { 1.25, 0.66, 0.55 }, Head = { 1.2, 0.74, 0.64 } } },
	Dust = { Order = 5, For = "ElSilbon", Name = "Dry season", Line = "The dust of the plains, and nobody left to brush it off.", Cost = 250, tint = { Fur = { 1.12, 0.98, 0.8 }, Skin = { 1.15, 1.0, 0.8 }, Head = { 1.06, 0.98, 0.86 } } },
}

Looks.list = {}
for _, kind in { "Lights", "Monsters" } do
	local rows = {}
	for key, look in Looks[kind] do
		look.Key, look.Kind = key, kind
		table.insert(rows, look)
	end
	table.sort(rows, function(a, b)
		return a.Order < b.Order
	end)
	for _, look in rows do
		table.insert(Looks.list, look)
	end
end

-- What the townspeople of Sallow Fork carry (Game/Crowd). Not for sale, so it comes after the list. glow: light all around it, and no beam
Looks.Lights.Town = { Name = "Lantern", kit = "Lantern", long = 1.3, glow = true, beam = rgb(255, 214, 158) }

function Looks.get(key)
	return Looks.Lights[key] or Looks.Monsters[key]
end

function Looks.atLevel(level) -- what this level brings, or nil
	for _, look in Looks.list do
		if look.Level == level then
			return look
		end
	end
	return nil
end

function Looks.nextLevel(level) -- the next look that a level brings
	local best
	for _, look in Looks.list do
		if look.Level and look.Level > level and (not best or look.Level < best.Level) then
			best = look
		end
	end
	return best
end

local function seen(c) -- how bright a colour is to the eye
	return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
end
function Looks.beam(key)
	local look = key and Looks.Lights[key] or Looks.Plain
	return look.beam, seen(PLAIN) / seen(look.beam)
end

local CONE = 46 -- the plain flashlight's beam, degrees
function Looks.shape(key)
	local look = key and Looks.Lights[key] or Looks.Plain
	local cone = look.cone or CONE
	return cone, (CONE / cone) ^ 2, look.flame == true -- twice the circle, half the light on each spot
end

local HEAD = { Head = true, Horns = true, Antlers = true }
local function group(name)
	return HEAD[name] and "Head" or (string.find(name, "Fur") or string.find(name, "Hair") or name == "Mane" or name == "Trunk") and "Fur" or "Skin"
end
-- key nil: back to how it was made
function Looks.wear(body, key)
	local look = key and Looks.Monsters[key]
	for _, skin in body:GetDescendants() do
		if skin:IsA("SurfaceAppearance") then
			local made = skin:GetAttribute("Made")
			if not made then
				made = skin.Color
				skin:SetAttribute("Made", made)
			end
			local t = look and look.tint[group(skin.Parent.Name)] or { 1, 1, 1 }
			skin.Color = Color3.new(made.R * t[1], made.G * t[2], made.B * t[3])
		end
	end
end

return Looks
