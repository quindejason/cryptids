--[[ Everything a player can unlock, and how it is put on. Looks only: no light shines further than the plain one or gives more light (even,
     and Looks.shape: a wider beam is as much dimmer), and no monster is smaller, quieter or harder to see. So nobody buys an advantage,
     and nobody is asked to.
       Looks.Lights[name], Monsters, Catches, Titles     Looks.list = all of them, in the order they are shown
         { Name, Line (one short sentence), About (what it is, plainly: on the sheet when it is opened), and one of: Cost (Evidence), Level, or Robux (price) with Id (the developer product, 0: not made yet,
           offered in Studio only) }   light things, or For (which monster), tint and air
       Looks.Packs[name] = { Name, Line, Robux, Id, Of = { keys }, Less }     several at once. Only offered while it is the cheaper way. Less[so many are
                                  missing] = { Robux, Id }: what it costs whoever has some of it (Brady, 29 Dec 2026: "a pack gets cheaper if they already
                                  own one of the skins in it"). A product on Roblox has one price for everybody, so each is a product of its own.
                                  While that isn't on sale, the whole pack's price counts as long as it is cheaper than one by one
       Looks.missing(pack, owns)  the keys they don't have, the cheapest first
       Looks.offer(pack, owns, sells)     { Robux, Id } of what this player can buy, or nil. sells(one of Less) = is it on sale
       Looks.slot(look)           where it is worn: "Light", "Catch", "Title" or the monster
       Looks.wear(body, name)     puts a monster's look on a body (the server on the real one, the screens on their pictures)
                                  A skin's Color can't go above 1, so a pale coat can only be made red by taking the other colours away, and then it is darker.
                                  Looks with such a coat have it as `rich`: its owner, everybody within arm's reach, the films and the shop see that one,
                                  the others in the hunt the one that is as bright as the plain one (tag TwoCoats, Client/Living)
       Looks.body(id, name)       the body to copy for this monster in this look: one of its own (ReplicatedStorage.LookBodies, tag LivingLook, alive in
                                  Client/Living), or the plain one, on which Looks.wear lays the colours
       Looks.beam(name)           colour and how strong, so that every colour is as bright to the eye as the plain one
       Looks.shape(name)          how wide its beam is (degrees), how much dimmer for that, and whether it is a flame that flickers
     Nothing here has to do with being the monster or its odds: that is the odds menu at the left (Brady, 28 Dec 2026, Client/Odds). The pass that
     lets you pick your monster stands in both (Brady, 29 Dec 2026); its card is made by Client/Purse, its rules are Game/Choice.
     To add one: a line here. Names (the keys) are saved with the players, so never change a key and never give one away twice. ]]
local rgb = Color3.fromRGB
local M = Enum.Material
local Looks = {}

local PLAIN = rgb(255, 236, 204)
Looks.Plain = { body = rgb(74, 76, 78), dark = rgb(38, 38, 40), head = rgb(84, 86, 88), metal = M.Metal, beam = PLAIN }

-- body, dark (the rings), head: the colours of the lamp. kit: a model out of CinemaKit or ForgeKit.HandLamps instead, hanging from the
-- hand. long: how tall it is. hold: it is held by its body, so far down from its top (0 to 1), not by a handle on top.
-- cone: how wide its beam is (the plain one: 46). flame: it burns, and flickers a little.
-- Brady, 28 Dec 2026: "Cosmetics, flashlights for example, need more work". The last six are shapes of their own (art/source/archive/lamps.py).
Looks.Lights = {
	Ranger = { Order = 1, Name = "Ranger green", Line = "Standard issue, Bluff Creek, 1967.", About = "The plain flashlight in forest green, with a warm yellow beam.", Cost = 60, body = rgb(62, 78, 52), dark = rgb(28, 32, 24), head = rgb(80, 96, 66), metal = M.Metal, beam = rgb(255, 238, 200) },
	Signal = { Order = 2, Name = "Signal red", Line = "So they can find you. So can it.", About = "The plain flashlight in worn signal red, with a reddish beam.", Cost = 90, body = rgb(140, 32, 26), dark = rgb(30, 28, 28), head = rgb(160, 44, 34), metal = M.SmoothPlastic, beam = rgb(255, 226, 206) },
	Brass = { Order = 3, Name = "Miner's brass", Line = "Polished by somebody who didn't come back for it.", About = "The plain flashlight in old brass, with a golden beam. You get it at level 5.", Level = 5, body = rgb(172, 130, 62), dark = rgb(88, 62, 30), head = rgb(196, 152, 78), metal = M.Metal, beam = rgb(255, 222, 168) },
	Ice = { Order = 4, Name = "North face", Line = "Cold to hold.", About = "The plain flashlight in pale steel, with a cold blue beam.", Cost = 160, body = rgb(150, 170, 184), dark = rgb(62, 78, 92), head = rgb(186, 206, 218), metal = M.Metal, beam = rgb(222, 238, 255) },
	Camp = { Order = 5, Name = "Camp lantern", Line = "The cook hung it by the door every night.", About = "An oil lantern you carry by its handle. It lights a warm orange. You get it at level 10.", Level = 10, kit = "Lantern", long = 1.05, beam = rgb(255, 214, 158) },
	Ship = { Order = 6, Name = "Ship's lantern", Line = "Found on the shore. No ship was missing.", About = "A heavy lantern off a boat, with a warm yellow light. You get it at level 20.", Level = 20, kit = "LochLantern", long = 1.25, beam = rgb(255, 224, 176) },
	Service = { Order = 7, Name = "Service light", Line = "Clips to a belt. It was on somebody's, once.", About = "An angled army light. Its beam is narrow, and brighter in the middle to make up for it.", Cost = 220, kit = "AngleLamp", long = 1.1, hold = 0.62, cone = 38, beam = rgb(246, 244, 216) },
	Watchman = { Order = 8, Name = "Watchman's lantern", Line = "Six volts. He left it burning.", About = "A big square lantern with a handle. Its beam is wide, and softer to make up for it.", Cost = 300, kit = "BoxLamp", long = 1.15, cone = 56, beam = rgb(255, 246, 222) },
	Carbide = { Order = 9, Name = "Carbide lamp", Line = "It burns. Keep it off your sleeve.", About = "A miner's lamp with a real flame that flickers. You get it at level 15.", Level = 15, kit = "CarbideLamp", long = 0.95, cone = 50, flame = true, beam = rgb(255, 204, 138) },
	-- the three for Robux: shapes nobody can earn, and no better at lighting anything. glass: see Client/HandLamp
	Fireflies = { Order = 10, Name = "Jar of fireflies", Line = "Holes in the lid. Somebody was kind.", About = "Ten fireflies live in it. They crawl up the glass, fly across and blink, and when you run they all take off. Green light.", Robux = 149, Id = 3755016910, kit = "FireflyJar", long = 1.2, lift = 0.8, cone = 58, glass = { 0.262, 0.06, 0.95 }, beam = rgb(226, 255, 150) },
	Grave = { Order = 11, Name = "Grave lantern", Line = "It was lit when they dug it up.", About = "Somebody is still in there. They swim round in the blue light, and now and then they notice you and come up to the glass.", Robux = 199, Id = 3755019746, kit = "WispLantern", long = 1.45, lift = 0.8, cone = 54, flame = true, beam = rgb(168, 220, 255) },
	Specimen = { Order = 12, Name = "The specimen", Line = "Don't tap the glass.", About = "Something with seven arms, and it is awake. Its eye follows you, it slaps the glass, and it holds on when you run.", Robux = 249, Id = 3755020610, kit = "Specimen", long = 1.35, hold = 0.8, cone = 44, glass = { 0.235, 0.28, 1.22 }, beam = rgb(178, 255, 226) },
}

-- tint: how much of red, green and blue is left, for the fur, the skin and the head. The picture underneath stays, so eyes and every hair do too.
Looks.Monsters = {
	RedYeti = { Order = 1, For = "Yeti", Name = "The red one", Line = "There are two kinds. This is the one that eats yaks.", About = "Rust red fur and dark skin for the Yeti.", Cost = 250, tint = { Fur = { 0.86, 0.56, 0.4 }, Skin = { 0.88, 0.62, 0.48 }, Head = { 0.92, 0.68, 0.55 } }, rich = { Fur = { 1, 0.58, 0.38 }, Skin = { 1, 0.7, 0.54 }, Head = { 1, 0.74, 0.6 } } },
	OldGrey = { Order = 2, For = "Bigfoot", Name = "Old grey", Line = "Older than the road, and he remembers the trees.", About = "Bigfoot with a coat gone grey and a grey face.", Cost = 250, tint = { Fur = { 0.8, 1.06, 1.42 }, Skin = { 0.88, 1.06, 1.3 }, Head = { 0.88, 1.06, 1.3 } } },
	Frozen = { Order = 3, For = "Wendigo", Name = "Heart of ice", Line = "They say its heart is ice. This winter the rest followed.", About = "The Wendigo in icy blue, down to the antlers.", Cost = 250, tint = { Fur = { 0.82, 0.94, 1.1 }, Skin = { 0.74, 0.9, 1.08 }, Head = { 0.8, 0.92, 1.08 } }, rich = { Fur = { 0.62, 0.84, 1 }, Skin = { 0.56, 0.8, 1 }, Head = { 0.68, 0.87, 1 } } },
	Postcard = { Order = 4, For = "Krampus", Name = "Postcard red", Line = "How they drew him on the cards, 1903.", About = "Krampus in the bright red of the old Christmas cards.", Cost = 250, tint = { Fur = { 1.3, 0.72, 0.6 }, Skin = { 1.25, 0.66, 0.55 }, Head = { 1.2, 0.74, 0.64 } }, rich = { Fur = { 1, 0.42, 0.34 }, Skin = { 1, 0.68, 0.58 }, Head = { 1, 0.7, 0.6 } } },
	Dust = { Order = 5, For = "ElSilbon", Name = "Dry season", Line = "The dust of the plains, and nobody left to brush it off.", About = "El Silbón covered in yellow dust, hat to boots.", Cost = 250, tint = { Fur = { 1.12, 0.98, 0.8 }, Skin = { 1.15, 1.0, 0.8 }, Head = { 1.06, 0.98, 0.86 } } },
	OldHide = { Order = 5.5, For = "Double", Name = "Old hide", Line = "Worn too long, and left out in the sun.", About = "The Skinwalker in dried out, yellowed skin.", Cost = 250, tint = { Fur = { 1.2, 1.02, 0.78 }, Skin = { 1.25, 0.95, 0.54 }, Head = { 1.22, 0.96, 0.6 } } },
}
-- The ones for Robux don't only change the colour: something hangs in the air around them (air, see Looks.breathe). Small and dim on purpose: it is
-- no light, and it is no help and no harm to anybody who looks for them.
local function look(t)
	Looks.Monsters[t.Key] = t
end
look({ Key = "Ember", Order = 6, For = "Wendigo", Name = "Ember heart", Line = "It ate somebody who was still warm.", About = "Its chest is open, and a heart of fire beats behind the ribs. It beats faster when it runs, and flares up when it screams. Whoever it catches burns instead of freezing.", Robux = 199, Id = 3755010920, tint = { Fur = { 0.36, 0.33, 0.33 }, Skin = { 0.5, 0.4, 0.37 }, Head = { 0.62, 0.5, 0.44 } }, air = "Ember" })
look({ Key = "Ghost", Order = 7, For = "Bigfoot", Name = "The white one", Line = "Seen twice, both times in fog.", About = "White fur, and nobody inside it. Cold fog pours out of the hollow chest and the eyes, and sometimes the light in there goes out for a moment.", Robux = 199, Id = 3755011598, tint = { Fur = { 1.75, 1.85, 1.95 }, Skin = { 1.5, 1.45, 1.45 }, Head = { 1.6, 1.62, 1.68 } }, air = "Mist" })
look({ Key = "Coal", Order = 8, For = "Krampus", Name = "Coal sack", Line = "Someone was very bad this year.", About = "There's a stove in his belly with a fire in it, and somebody in there shakes the bars. His horns are stovepipes, and they smoke.", Robux = 199, Id = 3755014520, tint = { Fur = { 0.3, 0.3, 0.33 }, Skin = { 0.42, 0.36, 0.36 }, Head = { 0.5, 0.42, 0.4 } }, air = "Soot" })
look({ Key = "BlackIce", Order = 9, For = "Yeti", Name = "Black ice", Line = "You don't see it until you're on it.", About = "A Yeti made of broken black ice. A climber is frozen in his belly, with the headlamp still on.", Robux = 199, Id = 3755015287, tint = { Fur = { 0.34, 0.42, 0.56 }, Skin = { 0.42, 0.5, 0.66 }, Head = { 0.46, 0.54, 0.7 } }, air = "Frost" })
look({ Key = "Straw", Order = 10, For = "ElSilbon", Name = "The scarecrow", Line = "Nobody took him down from the pole.", About = "A scarecrow in El Silbón's hat, sewn up out of his own sack. A fire burns behind the stitches and flares up when he whistles. The crow on his back isn't scared of him, but it leaves when he strikes.", Robux = 199, Id = 3755016000, tint = { Fur = { 0.95, 0.8, 0.56 }, Skin = { 1.0, 0.84, 0.6 }, Head = { 1.0, 0.86, 0.6 } }, air = "Ember" })
look({ Key = "Drowned", Order = 11, For = "Double", Name = "The drowned one", Line = "Pulled out of the quarry. Then it stood up.", About = "Someone chained him to the bottom of a quarry. The eels in his ribs stood him up again, and one looks out where his eye was.", Robux = 199, Id = 3755016402, tint = { Fur = { 0.7, 0.92, 0.88 }, Skin = { 0.66, 0.9, 0.86 }, Head = { 0.68, 0.9, 0.86 } }, air = "Drips" })

-- What happens around somebody the monster has caught, once it is over (Client/Catches). Whatever monster you are. It lies on top of the
-- monster's own finisher and changes nothing about it.
Looks.Catches = {
	Pages = { Order = 1, Name = "Torn pages", Line = "Their notes go everywhere.", About = "Their notebook is torn apart. The pages fly up and rain down.", Cost = 350 },
	Moths2 = { Order = 2, Name = "Moths", Line = "They were inside all along.", About = "A cloud of pale moths bursts out of them and flies off.", Cost = 450 },
	Closed = { Order = 3, Name = "Case closed", Line = "One stamp, straight on the body.", About = "A huge case file rises under them and slams shut. They push against the cover from inside. Then the hot iron comes down.", Robux = 99, Id = 3755021459 },
	Burnt = { Order = 4, Name = "Burnt to ash", Line = "Embers first. Then nothing.", About = "A ring of fire runs out, and what's left of them gets up, burnt black. It reaches for you, and falls apart from that hand on.", Robux = 149, Id = 3755024586 },
	Crows = { Order = 5, Name = "A murder of crows", Line = "They have been waiting for this.", About = "A flock of crows drops on them, tears at them and bursts away. The old one stays a moment longer and calls right at you.", Robux = 199, Id = 3755024851 },
}
-- A line over your head in the hall, under your level
Looks.Titles = {
	Night = { Order = 1, Name = "Night shift", Line = "Over your head in the hall.", Cost = 40 },
	Believer = { Order = 2, Name = "Believer", Line = "You saw it. Nobody listened.", Cost = 80 },
	Agent = { Order = 3, Name = "Field agent", Line = "Sent out more than once.", Cost = 150 },
	Folklorist = { Order = 4, Name = "Folklorist", Line = "You know all their names.", Cost = 250 },
	Alive = { Order = 5, Name = "Still alive", Line = "Against the odds.", Cost = 400 },
	Prey = { Order = 6, Name = "Nobody's prey", Line = "Let them try.", Cost = 600 },
}
Looks.Packs = {
	Cast = { Name = "All six monsters", Line = "Every monster look on this page that costs Robux.", Robux = 799, Id = 3755025094, Of = { "Ember", "Ghost", "Coal", "BlackIce", "Straw", "Drowned" } },
	Lamps = { Name = "Three odd lights", Line = "The jar, the grave lantern and the specimen.", Robux = 449, Id = 3755025433, Of = { "Fireflies", "Grave", "Specimen" } },
	Ends = { Name = "Every last moment", Line = "Case closed, Burnt to ash and A murder of crows.", Robux = 349, Id = 3755025683, Of = { "Closed", "Burnt", "Crows" } },
}

-- Always less than the missing ones cost one by one, also if those are the cheapest (tools/shop_test.py)
Looks.Packs.Cast.Less = { [5] = { Robux = 669, Id = 3755890409 }, [4] = { Robux = 535, Id = 3755891338 }, [3] = { Robux = 399, Id = 3755891538 }, [2] = { Robux = 269, Id = 3755891869 } }
Looks.Packs.Lamps.Less = { [2] = { Robux = 299, Id = 3755892119 } }
Looks.Packs.Ends.Less = { [2] = { Robux = 235, Id = 3755892354 } }

Looks.list = {}
for _, kind in { "Lights", "Monsters", "Catches", "Titles" } do
	local rows = {}
	for key, look in Looks[kind] do
		look.Key, look.Kind = key, kind
		look.About = look.About or kind == "Titles" and "Everybody in the lobby sees it under your level, over your head." or nil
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
	return Looks.Lights[key] or Looks.Monsters[key] or Looks.Catches[key] or Looks.Titles[key]
end
function Looks.slot(look)
	return look.For or look.Kind == "Catches" and "Catch" or look.Kind == "Titles" and "Title" or "Light"
end
function Looks.missing(pack, owns)
	local out = {}
	for i, key in pack.Of do
		if not owns[key] then
			table.insert(out, { key, Looks.get(key).Robux * 100 + i })
		end
	end
	table.sort(out, function(a, b)
		return a[2] < b[2]
	end)
	for i, o in out do
		out[i] = o[1]
	end
	return out
end
-- What the pieces of a pack that are still missing would cost one by one. The pack is offered while that is more than the pack
function Looks.worth(pack, owns)
	local sum = 0
	for _, key in Looks.missing(pack, owns) do
		sum += Looks.get(key).Robux
	end
	return sum
end
function Looks.offer(pack, owns, sells)
	local less = pack.Less[#Looks.missing(pack, owns)]
	local one = less and sells(less) and less or pack
	return Looks.worth(pack, owns) > one.Robux and one or nil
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
	return HEAD[name] and "Head" or (string.find(name, "Fur") or string.find(name, "Hair") or name == "Mane" or name == "Scalp" or name == "Trunk") and "Fur" or "Skin"
end
-- What hangs in the air around the looks that have `air`. Few, small, and lit by the place they are in, or they would give the monster away.
local SMOKE, SPARK = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local Airs = {
	Ember = { Texture = SPARK, Color = ColorSequence.new(rgb(255, 150, 60), rgb(150, 40, 20)), LightEmission = 0.6, LightInfluence = 0, Rate = 7, Lifetime = NumberRange.new(0.8, 1.9), Speed = NumberRange.new(0.5, 1.8), Acceleration = Vector3.new(0, 2.2, 0), Size = NumberSequence.new(0.13, 0.03) },
	Mist = { Texture = SMOKE, Color = ColorSequence.new(rgb(196, 204, 210)), LightInfluence = 1, Rate = 4, Lifetime = NumberRange.new(1.6, 3), Speed = NumberRange.new(0.2, 0.8), Acceleration = Vector3.new(0, -0.5, 0), Size = NumberSequence.new(1, 2.8), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.82), NumberSequenceKeypoint.new(1, 1) }) },
	Soot = { Texture = SMOKE, Color = ColorSequence.new(rgb(26, 24, 24)), LightInfluence = 1, Rate = 9, Lifetime = NumberRange.new(1, 2.2), Speed = NumberRange.new(0.4, 1.4), Acceleration = Vector3.new(0, -2.4, 0), Size = NumberSequence.new(0.16, 0.08), Transparency = NumberSequence.new(0.15, 0.7) },
	Frost = { Texture = SPARK, Color = ColorSequence.new(rgb(206, 226, 244)), LightInfluence = 1, Rate = 9, Lifetime = NumberRange.new(1.2, 2.4), Speed = NumberRange.new(0.2, 0.9), Acceleration = Vector3.new(0, -1.8, 0), Size = NumberSequence.new(0.12, 0.05) },
	Drips = { Texture = SMOKE, Color = ColorSequence.new(rgb(120, 146, 144)), LightInfluence = 1, Rate = 8, Lifetime = NumberRange.new(0.5, 0.9), Speed = NumberRange.new(0, 0.4), Acceleration = Vector3.new(0, -22, 0), Size = NumberSequence.new(0.11, 0.09), Transparency = NumberSequence.new(0.25, 0.4) },
}
function Looks.breathe(body, air)
	local at = body:FindFirstChild("UpperTorso", true) or body:FindFirstChild("Torso", true) or body:IsA("Model") and body.PrimaryPart
	local old = body:FindFirstChild("LookAir", true)
	if old then
		old:Destroy()
	end
	if not (air and Airs[air] and at and at:IsA("BasePart")) then
		return
	end
	local e = Instance.new("ParticleEmitter")
	e.Name = "LookAir"
	e.Shape, e.ShapeStyle, e.SpreadAngle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume, Vector2.new(180, 180)
	for k, v in Airs[air] do
		e[k] = v
	end
	e.Parent = at
end
function Looks.body(id, key)
	local store = game:GetService("ReplicatedStorage")
	local own = key and Looks.Monsters[key] and Looks.Monsters[key].For == id and store:FindFirstChild("LookBodies")
	return own and own:FindFirstChild(key) or store:WaitForChild("Cryptids"):FindFirstChild(id)
end
-- key nil: back to how it was made
-- A colour neither hides a monster nor gives it away (Brady, 28 Dec 2026): whatever its tint, the coat stays as bright to the eye as the plain one
local function even(t)
	local lum = 0.2126 * t[1] ^ 2.2 + 0.7152 * t[2] ^ 2.2 + 0.0722 * t[3] ^ 2.2
	return lum ^ (-1 / 2.2)
end
function Looks.wear(body, key)
	if body:HasTag("LivingLook") then -- it was made like this
		return
	end
	Looks.breathe(body, key and Looks.Monsters[key] and Looks.Monsters[key].air)
	local look = key and Looks.Monsters[key]
	local rich, picture = look and look.rich, game:GetService("RunService"):IsClient() -- the screens dress only pictures and films
	for _, skin in body:GetDescendants() do
		if skin:IsA("SurfaceAppearance") then
			local made = skin:GetAttribute("Made")
			if not made then
				made = skin.Color
				skin:SetAttribute("Made", made)
			end
			local t = look and look.tint[group(skin.Parent.Name)] or { 1, 1, 1 }
			local k = even(t)
			local fair = Color3.new(math.min(1, made.R * t[1] * k), math.min(1, made.G * t[2] * k), math.min(1, made.B * t[3] * k))
			local r = rich and rich[group(skin.Parent.Name)]
			local whole = r and Color3.new(made.R * r[1], made.G * r[2], made.B * r[3])
			skin.Color = picture and whole or fair
			skin:SetAttribute("Rich", whole)
			skin:SetAttribute("Fair", whole and fair)
		end
	end
	if rich and not picture then
		body:AddTag("TwoCoats")
	else
		body:RemoveTag("TwoCoats")
	end
end

return Looks
