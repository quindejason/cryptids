-- Pictures used by the screens and the lobby. The files are in the repo under
-- art/ui, with the program that draws them.
local Art = {
	Logo = "rbxassetid://131707955066121", -- 1024 x 320: WHO'S HUNTING YOU TONIGHT?, the name of the game (Brady, 27 Dec). Its colours are in the picture (art/ui/logo.py). Before: CRYPTIDS, 81184187581495
	Paper = "rbxassetid://71541428546734", -- 768 x 1024
	Scrap = "rbxassetid://80882381335759", -- 768 x 256
	Evidence = "rbxassetid://70835317746690", -- 256 x 256: the sign for Evidence, a red question mark on a torn scrap (Brady, 27 Dec; art/ui/evidence.py)
	Clip = "rbxassetid://99916354740918", -- 96 x 240
	Claws = "rbxassetid://118374481826685", -- 512 x 512
	Vignette = "rbxassetid://104579300187518",
	Shade = "rbxassetid://101710799233832", -- 256 x 256, white, falls away over the outer 96 on every side: darkness behind words with no edge (art/source/tools/soft_shade.py, View.shade)
	Flame = "rbxassetid://81631362874625", -- 16 pictures of a flame, 4 by 4 (art/ui/flame.py)
	Hair = "rbxassetid://135029112998528", -- 1024 x 512, the Yeti's own (art/ui/hair.py)
	Frost = { "rbxassetid://99534452909114", "rbxassetid://140341894753588", "rbxassetid://113046589184621" }, -- 1024 x 576: ice that grows in from the edges
	Grain = "rbxassetid://131777081310696", -- 256 x 256, tiles
	StampOpen = "rbxassetid://101694792904221", -- 512 x 224
	StampClosed = "rbxassetid://140688948401680", -- 1024 x 208
	StampUnsolved = "rbxassetid://139904315522020", -- 800 x 208
	Icons = "rbxassetid://140375739851912", -- 4 x 4 cells of 128
	Signs = "rbxassetid://129311621425573", -- 4 x 2 cells of 256, white: the signs over the doors in Krampus's village. See Art.sign
	LegendMaps = "rbxassetid://95989105738369", -- 1024 x 600, 3 x 2 cells of 340 x 300: the maps on the first leaf of the case files (art/ui/legend_maps.png)
	Glint = "rbxassetid://129573834545264", -- 128 x 128, white: an eye that throws the light back
	Dive = "rbxassetid://106541155614794", -- 512 x 512, white: the circle where Mothman comes down (art/ui/dive.py)
	Moth = "rbxassetid://80589259720352", -- 2 by 2, white: a small moth, four moments of a wing beat (art/ui/moth.py)
	Shaft = "rbxassetid://100371202870290", -- 128 x 128, white: a beam seen in fog, for Beam.Texture
	Photos = { -- 768 x 512
		Chupacabra = "rbxassetid://100562554607850",
		Mothman = "rbxassetid://122234303116304",
		Bigfoot = "rbxassetid://120146293996263",
		Yeti = "rbxassetid://135419881855456",
		ElSilbon = "rbxassetid://131700981358576", -- look for him
		Wendigo = "rbxassetid://104011936603157", -- and for it
		Krampus = "rbxassetid://102777328631209", -- one of them has feet
		Double = "rbxassetid://139432272326538", -- look at the lamps
		LochNess = "rbxassetid://71520395846691", -- the last thing his flash saw
	},
}

-- Each cryptid's name is also the icon of its ability.
local cells = { "Flashlight", "Flare", "Run", "Drop", "Attack", "Chupacabra", "Mothman", "Bigfoot", "Yeti", "Person", "Cross", "Eye", "Flame", "Mouse", "Check", "Clock" }
-- What is sold, 512 x 512: the same pictures the products have on Roblox (art/ui/products). The claw burns hotter with each boost
Art.Shop = {
	Boost = "rbxassetid://125573727165085",
	Boost2 = "rbxassetid://103707128951216",
	Boost3 = "rbxassetid://116543516652506",
	Boost4 = "rbxassetid://77820428651536",
	Second = "rbxassetid://99107674782006",
	Choose = "rbxassetid://115688156137968", -- art/ui/game/shop_choose.png
}
Art.Sold = { -- the finished picture of a card. What is sold for Robux, by its key in Shared/Looks: the pictures the products have on Roblox (art/ui/products). tools/products_check.py compares them
	Fireflies = "rbxassetid://117357178269883",
	Grave = "rbxassetid://80826963935086",
	Specimen = "rbxassetid://138055514914688",
	Ember = "rbxassetid://136670682277212",
	Ghost = "rbxassetid://76272361627472",
	Coal = "rbxassetid://87680270537376",
	BlackIce = "rbxassetid://107147762915730",
	Straw = "rbxassetid://136959449902615",
	Drowned = "rbxassetid://104903863068095",
	Closed = "rbxassetid://126525404247658",
	Burnt = "rbxassetid://91019544840113",
	Crows = "rbxassetid://108473181523183",
	Cast = "rbxassetid://125139164166374",
	Lamps = "rbxassetid://86361676995230",
	Ends = "rbxassetid://88001343728120",
	-- and the earned coats, so that every monster's card is a finished picture (a ViewportFrame draws fur pale and full of dots)
	RedYeti = "rbxassetid://128993572107538",
	OldGrey = "rbxassetid://136322633967053",
	Frozen = "rbxassetid://132103404604678",
	Postcard = "rbxassetid://139527874421450",
	Dust = "rbxassetid://139130511820291",
	OldHide = "rbxassetid://106036716467394",
}
Art.CellSize = Vector2.new(128, 128)
-- Art.sign("Bell") = where that picture is on the sheet Art.Signs, for ImageRectOffset
Art.SignSize = Vector2.new(256, 256)
local signs = { "Star", "Moon", "Heart", "Fish", "Key", "Bell", "Boot", "Tree" }
function Art.sign(name)
	local i = (table.find(signs, name) or 8) - 1
	return Vector2.new(i % 4 * 256, i // 4 * 256)
end
Art.Cells = {}
for i, name in cells do
	Art.Cells[name] = Vector2.new((i - 1) % 4, (i - 1) // 4) * 128
end
-- The second sheet (art/ui/icons2.png, made by art/source/timber/charms.py): what the monsters can't stand, and a few that had only a stand-in
Art.Second = "rbxassetid://138928246257814"
Art.Sheet = {} -- name -> which picture, where it isn't Art.Icons
for i, name in { "HandBell", "Whip", "HotFat", "Juniper", "Camera", "Crouch", "ElSilbon", "Wendigo", "Krampus", "StormLamp", "Salt", "Bucket" } do
	Art.Cells[name], Art.Sheet[name] = Vector2.new((i - 1) % 4, (i - 1) // 4) * 128, Art.Second
end
-- At the lobby's menu entries (art/ui/icons_menu.png, drawn by icons_menu.py): the shop, the case files, the settings, the invitation
for i, name in { "Tag", "Folder", "Gear", "People" } do
	Art.Cells[name], Art.Sheet[name] = Vector2.new((i - 1) * 128, 0), "rbxassetid://135862002569558"
end
-- How loud: the two sliders (art/ui/icons_volume.png)
for i, name in { "Sound", "Music" } do
	Art.Cells[name], Art.Sheet[name] = Vector2.new((i - 1) * 128, 0), "rbxassetid://71038923466606"
end
-- The Yeti's two (art/ui/icons_khangri.png)
for i, name in { "Dynamite", "Wire", "Burrow" } do
	Art.Cells[name], Art.Sheet[name] = Vector2.new((i - 1) * 128, 0), "rbxassetid://130937241667418"
end
-- The third (art/ui/icons_fork.png): what there is to do on Bigfoot's map
Art.Fork = "rbxassetid://79247625987932"
for i, name in { "Logs", "Pump", "Wheel", "Bridge" } do
	Art.Cells[name], Art.Sheet[name] = Vector2.new((i - 1) * 128, 0), Art.Fork
end
-- The third sheet (art/ui/icons3.py), one row
for i, name in { "Boots", "Present", "Candle", "Shrine" } do
	Art.Cells[name], Art.Sheet[name] = Vector2.new((i - 1) * 128, 0), "rbxassetid://92076174493204"
end
-- The fourth (art/ui/icons_pueblo.png): what there is to do in El Silbón's village
Art.Pueblo = "rbxassetid://113506925120764"
for i, name in { "Bone", "Chime", "Grave", "Tune" } do
	Art.Cells[name], Art.Sheet[name] = Vector2.new((i - 1) * 128, 0), Art.Pueblo
end
Art.Cells.LochNess = Art.Cells.Drop -- until its dive has an icon of its own
-- Brady's own symbols (ChatGPT, 27 Dec 2026), two sheets of 4 x 6 cells, cut by art/ui/symbols.py. They take the place of the ones above with
-- the same name. "Person", "Flame", "Cross", "Mouse", "Check" and "Clock" stay the plain signs of the first sheet.
Art.Symbols = { "rbxassetid://111037349075903", "rbxassetid://133510723396181" }
for sheet, names in {
	{
		"Flashlight", "Flare", "Run", "Drop", "Crouch", "Call", "Eye", "Attack", "Bigfoot", "Yeti", "Wendigo", "ElSilbon",
		"Krampus", "Mothman", "Chupacabra", "Double", "HandBell", "Whip", "Torch", "Juniper", "Camera", "StormLamp", "Salt", "Bucket",
	},
	{
		"Logs", "Pump", "Wheel", "Bridge", "Lost", "SignalFire", "Engine", "Handcar", "Boots", "Present", "Shrine", "ChurchBell",
		"Bone", "Chime", "Grave", "Tune", "Dynamite", "Wire", "Plunger", "Tunnel", "Paint", "Nest", "Gate", "Escape",
	},
} do
	for i, name in names do
		Art.Cells[name], Art.Sheet[name] = Vector2.new((i - 1) % 4, (i - 1) // 4) * 128, Art.Symbols[sheet]
	end
end
-- The third sheet (Brady, 29 Dec 2026), 4 x 2 cells, the last two are free: fighting back and what is new for it (Shared/Lessons)
Art.Third = "rbxassetid://91514943365184" -- art/ui/symbols3.png
for i, name in if Art.Third == "" then {} else { "Chest", "Climb", "Hide", "Pull", "Bandage", "Cans" } do
	Art.Cells[name], Art.Sheet[name] = Vector2.new((i - 1) % 4, (i - 1) // 4) * 128, Art.Third
end

-- Until the sheet with the new symbols is here (plan/ART-PROMPTS.md): something that says nearly the same
for name, like in { Bandage = "Person", Cans = "HandBell" } do
	if not Art.Cells[name] then
		Art.Cells[name], Art.Sheet[name] = Art.Cells[like], Art.Sheet[like]
	end
end

-- The films on the cards of the first visit (Client/Cards, Lessons.Clips): small pictures of real play in rows, shown one after the other. A picture costs nothing to upload,
-- a video 2,000 Robux. Cell: one picture. Across: how many in a row. Frames: in all. Rate: a second. Then the sheets, in order (each at most 1024 x 1024: Roblox makes
-- larger ones smaller). Made by tools/clip_sheet.py from a recording, the sheets are in art/ui/clips. A film that is missing here takes its card out (Lessons.cards).
Art.Clips = {
	Ring = { Cell = Vector2.new(256, 256), Across = 4, Frames = 24, Rate = 15, "rbxassetid://86899250534001", "rbxassetid://126575251720332" },
	Mark = { Cell = Vector2.new(256, 256), Across = 4, Frames = 32, Rate = 15, "rbxassetid://83868615475848", "rbxassetid://127229610529369" },
	Fill = { Cell = Vector2.new(256, 256), Across = 4, Frames = 24, Rate = 15, "rbxassetid://106407696283559", "rbxassetid://114008357538914" },
	Task = { Cell = Vector2.new(512, 256), Shape = 16 / 9, Across = 2, Frames = 40, Rate = 15, "rbxassetid://71353381748674", "rbxassetid://112166670823239", "rbxassetid://122367110663855", "rbxassetid://84671467549883", "rbxassetid://80439466947871" },
	Escape = { Cell = Vector2.new(512, 256), Shape = 16 / 9, Across = 2, Frames = 48, Rate = 15, "rbxassetid://113639973164290", "rbxassetid://120785084314327", "rbxassetid://83763696691903", "rbxassetid://106294066231187", "rbxassetid://93050387032829", "rbxassetid://135620779329245" },
	VaultFast = { Cell = Vector2.new(512, 256), Shape = 16 / 9, Across = 2, Frames = 24, Rate = 15, "rbxassetid://123455901238040", "rbxassetid://116306217537201", "rbxassetid://77740107792971" },
	VaultSlow = { Cell = Vector2.new(512, 256), Shape = 16 / 9, Across = 2, Frames = 48, Rate = 15, "rbxassetid://79174655415057", "rbxassetid://121094967091000", "rbxassetid://91060299938150", "rbxassetid://76125074935998", "rbxassetid://127124145826096", "rbxassetid://84126953598085" },
	HideIn = { Cell = Vector2.new(512, 256), Shape = 16 / 9, Across = 2, Frames = 40, Rate = 15, "rbxassetid://95770273857143", "rbxassetid://83564644173855", "rbxassetid://95219887895989", "rbxassetid://87288514877460", "rbxassetid://127853500113846" },
	HideBreath = { Cell = Vector2.new(512, 256), Shape = 16 / 9, Across = 2, Frames = 56, Rate = 15, "rbxassetid://103049217669057", "rbxassetid://84553988800871", "rbxassetid://98290146398837", "rbxassetid://120549342228653", "rbxassetid://113674327988486", "rbxassetid://103025786929493", "rbxassetid://118159050741788" },
	Flare = { Cell = Vector2.new(512, 256), Shape = 16 / 9, Across = 2, Frames = 48, Rate = 15, "rbxassetid://78428469149792", "rbxassetid://118292379473569", "rbxassetid://140724076748922", "rbxassetid://101250807323146", "rbxassetid://89398697031553", "rbxassetid://75955031181413" },
	Power = { Cell = Vector2.new(512, 256), Shape = 16 / 9, Across = 2, Frames = 48, Rate = 15, "rbxassetid://94480736225414", "rbxassetid://72334726024560", "rbxassetid://76960481274496", "rbxassetid://93218745505188", "rbxassetid://71499520971861", "rbxassetid://111870930237617" },
	Hunt = { Cell = Vector2.new(512, 256), Shape = 16 / 9, Across = 2, Frames = 40, Rate = 15, "rbxassetid://73351128691259", "rbxassetid://124722111670605", "rbxassetid://89780259280660", "rbxassetid://131576795026958", "rbxassetid://101156631165314" },
}

return Art
