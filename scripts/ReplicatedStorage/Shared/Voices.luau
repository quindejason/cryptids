--[[ Everybody who speaks: players with a button (so nobody needs voice chat), the lost people of the Wendigo's night, and
     the train's conductor. For quindejason to plug in. The buttons, who hears it, who says what when and what the Wendigo
     may copy are his; this only knows the voices. When each line is meant: plan/our-four/1-wendigo.md, "Voices".
       Voices.Lines                          { { id, text } .. } everything that was ever recorded for players
       Voices.Own                            the twelve a player can have on the wheel. A new one: record it, then add it here
       Voices.wheel(player or character)     the six on theirs. They choose in the lobby (Client/Lines), Game/Calls checks and saves
       Voices.check(list)                    the list, if it is allowed, or nil
       Voices.of(player or character)        "ManA" .. "WomanC": the attribute Voice if there is one
       Voices.Lost                           { { id, who, age } .. } twelve people from the train
       Voices.LostLines, Voices.CrewLines    { { id, text } .. }
       Voices.sound(voice, line)             the name of the recording, for anybody: ("WomanA", "Dig"), ("Clara", "Help"),
                                             ("Conductor", "One")
     Everybody hears it: Effect:FireAllClients("Voice", Voices.sound(who, line), position, under, wrong)
       under = the attribute Muffle of the place (0 in the open, 1 deep in snow), wrong = true when the Wendigo says it.
     On one screen only: Sounds.voice(name, where, { under =, wrong =, range =, volume = })
       Voices.guess(player)                  on the server, once when somebody joins. It waits for the catalogue:
                                             task.spawn(function() player:SetAttribute("Voice", Voices.guess(player)) end)
     Roblox doesn't tell anybody's gender, and it can't be seen for sure. The guess reads the names of what the avatar
     wears, so everybody needs a way to pick another voice.
     The recordings: art/source/wendigo/people.py. Nobody's own voice is ever recorded. ]]
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Voices = {
	Lines = {
		{ "Here", "Over here!" }, { "Where", "Where are you?" }, { "Help", "Help me!" }, { "Run", "Run!" },
		{ "Wait", "Wait for me!" }, { "Found", "I found something!" }, { "Behind", "Behind you!" }, { "Way", "This way!" },
		{ "Anybody", "Is anybody out there?" }, { "Dig", "Dig here!" }, { "Rope", "Follow the rope!" }, { "Train", "Get to the train!" },
		-- from here on: 26 Dec 2026. Until 27 Dec every monster had its own eight. Recorded and kept, but only those in Own are used
		{ "Marco", "Marco!" }, { "Promise", "It's me, I promise!" }, { "Human", "I'm definitely human!" },
		{ "Part", "Found a part!" }, { "Coming", "He's coming, hide!" }, { "Bear", "That is NOT a bear." }, { "Smell", "Is that smell him or you?" }, { "Feet", "Nice feet!" }, { "Slow", "Too slow, big guy!" },
		{ "Dynamite", "Got dynamite!" }, { "Fire", "Fire in the hole!" }, { "Face", "I can't feel my face." }, { "Invited", "Who invited him?" }, { "Chill", "Chill out!" }, { "Snowball", "Missed me, snowball!" },
		{ "Bone", "Found a bone!" }, { "Still", "Don't move!" }, { "Whistling", "Was that you whistling?" }, { "Nope", "Nope. Nope. Nope." }, { "Dog", "Somebody get the dog!" }, { "Skinny", "Can't catch me, skinny!" },
		{ "Boots", "These boots are empty!" }, { "Costume", "That costume just moved." }, { "Good", "I was good this year, I swear!" }, { "Basket", "Not the basket!" }, { "Ugly", "Merry Christmas, ugly!" }, { "HasFeet", "That one has feet!" },
		{ "Box", "Found the box!" }, { "Bridge", "The bridge is going!" }, { "Lights", "Lights off!" }, { "Moth", "Is that a really big moth?" }, { "Wings", "Nice wings, bug boy!" }, { "Lamp", "Go find a lamp!" },
		{ "Paint", "Found some paint!" }, { "Hand", "Which hand is your lamp in?" }, { "Twins", "Why are there two of you?" },
		{ "Goat", "Got a goat!" }, { "Shh", "Shh, goat." }, { "Hiss", "Did it just hiss?" }, { "BadDog", "Bad dog!" }, { "Owes", "That goat owes me one." }, { "Down", "Down, boy!" },
	},
	-- What a player can put on their wheel, the same on every map (Brady, 27 Dec 2026: "keep voicelines consistent for players across all maps").
	-- The first six are on it until they choose. Every one of them has to make sense against every monster, and on the Wendigo's night as a call
	-- to the lost and as a lie in his mouth: so nobody asks for help, that is what lost people and the Wendigo say.
	Own = { "Here", "Behind", "Run", "Found", "Where", "Nope", "Way", "Wait", "Coming", "Still", "Human", "Invited" },
	Slots = 6,
	Names = { "ManA", "WomanA", "ManB", "WomanB", "ManC", "WomanC" },
	Titles = { ManA = "Man A", ManB = "Man B", ManC = "Man C", WomanA = "Woman A", WomanB = "Woman B", WomanC = "Woman C" },
	Lost = {
		{ "Clara", "a teacher on her way home", 28 }, { "George", "sells farm machines", 45 }, { "Edith", "visiting her grandchildren", 68 },
		{ "Ben", "a student", 19 }, { "Nora", "a nurse", 28 }, { "Frank", "a carpenter", 45 }, { "Agnes", "a retired baker", 68 },
		{ "Leo", "looking for work", 19 }, { "Maggie", "a singer", 28 }, { "Henry", "a doctor", 45 }, { "Mabel", "has never missed a train", 68 },
		{ "Arthur", "his first trip alone", 19 },
	},
	-- More people than voices, for a full lobby: { name, whose voice, whose looks }
	More = {
		{ "Rose", "Clara", "Nora" }, { "Lucy", "Nora", "Maggie" }, { "Grace", "Maggie", "Clara" }, { "Martha", "Edith", "Agnes" },
		{ "Florence", "Agnes", "Mabel" }, { "Harriet", "Mabel", "Edith" }, { "Albert", "George", "Frank" }, { "Samuel", "Frank", "Henry" },
		{ "Edgar", "Henry", "George" }, { "Peter", "Ben", "Leo" }, { "Jack", "Leo", "Arthur" }, { "Will", "Arthur", "Ben" },
	},
	LostLines = {
		{ "Help", "HELP!" }, { "HelpMe", "Help me!" }, { "Here", "I'm over here!" }, { "OverHere", "Over here!" }, { "Snow", "I'm under the snow!" },
		{ "Hello", "Hello? Is somebody there?" }, { "Hands", "I can't feel my hands." }, { "Leave", "Don't leave me!" }, { "Way", "Which way?" },
		{ "Light", "I can see the light!" }, { "Thanks", "Thank you. Oh, thank you." },
	},
	-- The Wendigo borrows the voices of the passengers they came for. A player's own call only once in so many seconds (Brady, 26 Dec 2026)
	Friend = 60,
	-- what the Wendigo may say with a lost person's voice: everything but "Thank you"
	Copied = { "Help", "HelpMe", "Here", "OverHere", "Snow", "Hello", "Hands", "Leave", "Way", "Light" },
	CrewLines = {
		{ "Back", "Bring them back to the train!" }, { "Warm", "Come in, quick, get warm." }, { "One", "That's one safe." }, { "Two", "That's two safe." },
		{ "Three", "That's three safe." }, { "Four", "That's four safe." }, { "Last", "Only one more!" },
		{ "Board", "That's everybody we can wait for! Get on board!" }, { "NotOurs", "That wasn't one of ours." }, { "Worse", "The storm's getting worse." },
	},
}

local Kind, Speaks = { Conductor = "Crew" }, {}
for _, who in Voices.Lost do
	Kind[who[1]] = "Lost"
end
for _, who in Voices.More do
	Kind[who[1]], Speaks[who[1]] = "Lost", who[2]
end
function Voices.sound(voice, line)
	return (Kind[voice] or "Call") .. (Speaks[voice] or voice) .. line
end

-- list, if it is a full wheel: six different lines out of Voices.Own. Otherwise nil. The screens and the saved records both go through here.
function Voices.check(list)
	if type(list) ~= "table" or #list ~= Voices.Slots then
		return nil
	end
	local out = {}
	for i = 1, Voices.Slots do
		local line = list[i]
		if type(line) ~= "string" or not table.find(Voices.Own, line) or table.find(out, line) then
			return nil
		end
		out[i] = line
	end
	return out
end

-- The six on somebody's wheel, in their order: the attribute Lines of the player ("Here,Behind,..") if there is one.
function Voices.wheel(who)
	local player = who:IsA("Player") and who or Players:GetPlayerFromCharacter(who)
	local told = player and player:GetAttribute("Lines")
	return type(told) == "string" and Voices.check(string.split(told, ",")) or table.move(Voices.Own, 1, Voices.Slots, 1, {})
end

function Voices.of(who)
	local player = who:IsA("Player") and who or Players:GetPlayerFromCharacter(who)
	local told = who:GetAttribute("Voice") or player and player:GetAttribute("Voice")
	if table.find(Voices.Names, told) then
		return told
	end
	return Voices.Names[(player and player.UserId or who:GetAttribute("UserId") or 0) % #Voices.Names + 1]
end

local Words = {}
for word in string.gmatch("woman women womans girl girls lady ladies female feminine her princess queen skirt dress gown ponytail pigtail pigtails braids lashes eyelashes bra heels goddess mermaid witch", "%a+") do
	Words[word] = 1
end
for word in string.gmatch("man men mans boy boys male masculine guy dude his prince king beard mustache moustache goatee stubble gentleman tuxedo wizard", "%a+") do
	Words[word] = -1
end

function Voices.guess(player)
	local score = 0
	local ok, d = pcall(function()
		return Players:GetHumanoidDescriptionFromUserIdAsync(player.UserId)
	end)
	if ok and d then
		local ids = { d.Torso, d.LeftArm, d.LeftLeg, d.Head, d.Face, d.Shirt, d.Pants }
		for _, list in { d.HairAccessory, d.FaceAccessory, d.HatAccessory } do
			for id in string.gmatch(list, "%d+") do
				table.insert(ids, tonumber(id))
			end
		end
		local left = 0
		for _, id in ids do
			if id > 0 and left < 12 then
				left += 1
				local found, info = pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, id, Enum.InfoType.Asset)
				if found and info and info.Name then
					for word in string.gmatch(string.lower(info.Name), "%a+") do
						score += Words[word] or 0
					end
				end
			end
		end
	end
	if score == 0 then
		return Voices.Names[player.UserId % #Voices.Names + 1]
	end
	return (score > 0 and "Woman" or "Man") .. string.sub("ABC", player.UserId % 3 + 1, player.UserId % 3 + 1)
end

return Voices
