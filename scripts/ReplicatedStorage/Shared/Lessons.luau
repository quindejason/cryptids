--[[ What the game teaches, in one place: the pictures and the few words. How it is shown: Client/Teach. What a player has already seen: Game/Teach.
     Brady, 29 Dec 2026: "Somewhere players need to be explained how they fight back and the mechanics of the game", "mechanics liek flares, vaulting, and other
     core mechanics for survivors", "Monster specific counterplay should be explained more as well in each mission", "make sure all the new things r in there".
     THE RULES CHANGED? Then change the words here, in the same push. A lesson that is no longer true is worse than none.
       Icon   the first name that Shared/Art knows is taken, so a new symbol shows up by itself once it is in Art.Symbols (Chest, Climb, Hide, Pull, Bandage, Cans).
              "@job" = tonight's first kind of task, nil in the lobby. "@charm" = what tonight's monster can't stand (Config.Charms, off since 29 Dec 2026)
       Slash  a line through it: don't
       Head, Line   under the picture. Line has room for about 24 letters in a row of six, for 34 in a card of three
       Note   the same for the card in the lobby, one sentence
       Key    { context, action } in ReplicatedStorage.Inputs, or nil. On a phone no key is shown
       Own    stays out of the row until its own symbol (the first in Icon) is there: two equal pictures side by side say nothing
       Until  { symbol, Head, Line }: what this one says as long as that symbol is missing
       New    not in the game yet: it is shown once Lessons.Live[New] is true. Whoever builds the thing sets that line to true in the same push ]]
local Lessons = {}

local Config = require(script.Parent.Config)
local Helpers = Config.Helpers
Lessons.Live = { Pull = Config.Topples.On > 0, Bandage = Helpers.On > 0, Cans = Helpers.On > 0 and Helpers.Strings > 0,
	Muffle = Config.Noise.Past ~= nil } -- the switches: Config.Topples.On, Config.Helpers.On and .Strings. Muffle: large things swallow noise and nobody stays in a hiding place (29 Dec 2026, evening)

-- The whole game in one line: the first thing the lobby's card says (Client/Hud), and what a newcomer reads between the basics
Lessons.Rule = "One of you is the monster. The rest do the tasks and escape in time, or they lose."

-- The time limit, in the same words wherever the game explains how it is won (Brady, 29 Dec 2026: "make sure whenever things r explained it's explained to players that they
-- lose if they don't complete their tasks and escape within the time limit"). You: under the pictures at the start of a round (Client/Teach), on the lobby's card and at the end of
-- a case file's goals (Client/Purse). Monster: while it waits to wake (Client/Brief). Last minute: Config.Clock.Tell. When it has run out: Out, over the ending (Game/Round)
Lessons.Time = {
	You = "Do the tasks and escape before the time runs out, or you lose.",
	Monster = "Stop them until the time runs out, and you win.",
	Out = "The time ran out.", -- one line: the ending under it needs three, and the Evidence follows
	Icon = { "Clock" },
}

-- Two rows for everybody, the same for every monster. One row in a round, until each of them was seen Rounds times.
Lessons.Rounds = 2
Lessons.Rows = {
	{ Id = "Basics",
		{ Id = "Work", Icon = { "SkillCheck", "@job", "Wheel" }, Head = "Work", Line = "A missed check is loud", Note = "Every task tells you what to press. A miss is loud. Two at one task are faster." },
		{ Id = "Run", Icon = { "Run" }, Head = "Run", Line = "Save breath for the chase", Until = { "Climb", "Run, climb", "Both need your breath" }, Key = { "Survivor", "Sprint" }, Note = "Don't run all the time. Save your breath for the monster." },
		{ Id = "Climb", Own = true, Icon = { "Climb", "Run" }, Head = "Climb", Line = "Slow if out of breath", Key = { "Survivor", "Breath" }, Note = "Climb windows, logs and low rocks at a sprint. Out of breath you are slow." }, -- Breath and climbing are the same key
		{ Id = "Hide", Icon = { "Hide", "Eye" }, Slash = "Eye", Head = "Hide", Line = "Unseen. Hold your breath", Key = { "Survivor", "Breath" }, Note = "Hide where it can't see you go in, and hold your breath. You can't stay long." },
		{ Id = "Flare", Icon = { "Flare" }, Head = "Flare", Line = "Blinds it, saves a friend", Key = { "Survivor", "Stun" }, Note = "A flare in the monster's face blinds it, and it lets go of your friend." },
	},
	{ Id = "Finds",
		{ Id = "Chest", Icon = { "Chest", "Flare" }, Head = "Chests", Line = "Flares and bandages", Note = "You can carry two things: two flares, two bandages, or one of each." },
		{ Id = "Muffle", New = "Muffle", Icon = { "Sound" }, Slash = "Sound", Head = "Behind a house", Line = "It hears you less", Note = "Get a house or something as big between you and the monster. It hears you less." },
		{ Id = "Pull", New = "Pull", Icon = { "Pull", "Logs" }, Head = "Pull it down", Line = "Red rag: tap as you run past", Note = "A red rag means you can pull it down. Tap as you run past. It falls behind you." },
		{ Id = "Bandage", New = "Bandage", Icon = { "Bandage" }, Head = "Bandage", Line = "Heals you if you stand still", Key = { "Survivor", "Help" }, Note = "A bandage heals the first hit. On a friend it is twice as fast." },
		{ Id = "Cans", New = "Cans", Icon = { "Cans" }, Head = "String of cans", Line = "Tells you when it comes", Note = "Tie cans across a door. If it walks in, everybody knows." },
	},
}

-- One card for each monster: two things it does and what you do about them, and how the night is won. No things to carry: those against single monsters are gone since
-- 29 Dec 2026 (Brady: "scrap monster specific counterplay item and js have flares and pull downs"). Always three, so that no monster looks harder to understand
-- than another. Nothing in here may say that you are safe from being seen.
Lessons.Cards = {
	ElSilbon = {
		{ Icon = { "ElSilbon" }, Head = "Listen to the whistle", Line = "Loud is far. Faint is close" },
		{ Icon = { "Run" }, Slash = "Run", Head = "When he counts", Line = "Don't move" },
		{ Jobs = { "Bone", "Chime" }, Last = "Tune", Head = "How you win", Line = "Then play his tune" },
	},
	Krampus = {
		{ Icon = { "Eye" }, Head = "Count the costumes", Line = "Seven. The eighth is him" },
		{ Icon = { "Krampus" }, Head = "When he throws the chain", Line = "Get behind something" },
		{ Jobs = { "Boots", "Shrine" }, Last = "ChurchBell", Head = "How you win", Line = "Then ring the big bell" },
	},
	Wendigo = {
		{ Icon = { "Eye" }, Slash = "Eye", Head = "When it shrieks", Line = "Hold your breath" },
		{ Icon = { "Wendigo" }, Head = "When a voice calls", Line = "It may not be a person" },
		{ Jobs = { "Lost", "SignalFire" }, Last = "Engine", Head = "How you win", Line = "Then the train or the handcar" },
	},
	Bigfoot = {
		{ Icon = { "Crouch" }, Head = "He follows your tracks", Line = "Creep or wade: you leave none" },
		{ Icon = { "Bigfoot" }, Head = "When he hits the ground", Line = "Get behind something solid" },
		{ Jobs = { "Logs", "Pump" }, Last = "Wheel", Head = "How you win", Line = "Then the truck or the bridge" },
	},
	Yeti = {
		{ Icon = { "Run" }, Head = "Run downhill", Line = "His hair falls over his eyes" },
		{ Icon = { "Burrow" }, Head = "When the snow moves", Line = "Get onto rock or ice" },
		{ Jobs = { "Dynamite", "Wire" }, Last = "Plunger", Head = "How you win", Line = "Then push a plunger and run" },
	},
	Double = {
		{ Icon = { "Call" }, Head = "Ask who they are", Line = "It never answers" },
		{ Icon = { "Double" }, Head = "It looks like a friend", Line = "But its lamp is in the left hand" },
		{ Jobs = { "Gate", "Grave" }, Last = "Wheel", Head = "How you win", Line = "Then the truck" },
	},
}
Lessons.Short = 3 -- after so many nights with the same monster its card stays only half as long

-- What the cue in the hunt says, when the thing in your hand would work right now
Lessons.Now = { Flare = "Now! Blind it" }
Lessons.Learned = 3 -- so many times it worked: from then on the cue stays away

-- Rows that are due: the one that was seen least, the first of them if they are equal. seen(id) -> how often. nil: this player knows it all
function Lessons.row(seen)
	local best, least = nil, Lessons.Rounds
	for _, row in Lessons.Rows do
		if seen(row.Id) < least then
			best, least = row, seen(row.Id)
		end
	end
	return best
end

-- What of a row there is to show. cells: Art.Cells, for the row on the screen. Without it: everything that is in the game
function Lessons.live(row, cells)
	local out = {}
	for _, cell in row do
		if type(cell) == "table" and (not cell.New or Lessons.Live[cell.New]) and not (cells and cell.Own and not cells[cell.Icon[1]]) then
			if cells and cell.Until and not cells[cell.Until[1]] then
				cell = table.clone(cell)
				cell.Head, cell.Line = cell.Until[2], cell.Until[3]
			end
			table.insert(out, cell)
		end
	end
	return out
end

-- All the sentences for the lobby's card, in one list. fresh: they have not finished a round yet, so only the basics
function Lessons.notes(fresh)
	local out = {}
	for _, row in fresh and { Lessons.Rows[1] } or Lessons.Rows do
		for _, cell in Lessons.live(row) do
			table.insert(out, cell)
		end
	end
	table.insert(out, { Id = "Time", Icon = Lessons.Time.Icon, Note = Lessons.Time.You })
	return out
end

--[[ One tip for whoever was caught, the one that fits best. m: what Client/Teach remembered of their last seconds
       hid      seconds since they were found in a hiding place      marked   since he saw them move while he counted      chained   since the chain had them
       slowed   since a slam reached them                            held     what they had in the hand, "Flare" or "Charm", nil: nothing
       charmed  they had his thing in the hand at some time          breath   what was left of it, 0 to 1      armed   they had anything at all in it at some time
     nil: never. Returns the words, the icon's name and whether a line goes through it ]]
function Lessons.tip(id, m, charm)
	local function just(since, seconds)
		return since ~= nil and since < seconds
	end
	if just(m.hid, 12) then
		return "Go in while it can't see you, and hold your breath", "Eye", true
	elseif id == "ElSilbon" and just(m.marked, 14) then
		return "Stand still while he counts", "Run", true
	elseif id == "Krampus" and just(m.chained, 12) then
		return "Get behind something when he aims the chain", "Krampus"
	elseif id == "Bigfoot" and just(m.slowed, 9) then
		return "Get behind something solid when he hits the ground", "Bigfoot"
	elseif m.held == "Charm" and charm then
		return "You still had the " .. string.lower(charm.Name) .. ". Use it when it is close", charm.Icon
	elseif m.held == "Flare" then
		return "You still had a flare. Fire it in its face", "Flare"
	elseif (m.breath or 1) < 0.15 then
		return "Save your breath for the chase", "Run"
	elseif charm and not m.charmed then
		return "Look in the chests for the " .. string.lower(charm.Name), charm.Icon
	elseif not m.held and not m.armed then
		return "Look in the chests for a flare", "Flare"
	end
	if id == "Bigfoot" then -- his scent (Config: Second.Creep, Second.Water)
		return "Creep or walk through water. It leaves no tracks", "Crouch"
	end
	if not Lessons.Live.Pull then
		return "Hide where it can't see you go in", "Hide"
	end
	return "Look for the red rags. Tap one as you run past", "Logs"
end

--[[ The cards of the first visit (Client/Cards; Brady, 29 Dec 2026: "little cards that u can click thru when u join for the first time that have little video clips repeating
     in them and a description below of each mechanic", "make sure they have little vids so they aren't too wordy", and a Help button that brings them back at any time).
     One thing a card, the same layout for all: its film on top, a name, two short sentences at the most, the keys. Only the basics somebody needs to get away from
     the monster and to hunt people (Brady, 23:24 UTC: "u dont need to explain every mechanic js the basics ... visually and in an engaging way that isnt hard and confusing").
       Screens  what plays on top. One screen: its films one after the other, round and round, each with its word in the corner ("vaulting fast and then vaulting slow and
                the clips js keep repeating in that order"). Several screens: side by side, each its own film ("3 clips each of a different skill check").
                { film, word }: film is a name in Art.Clips. A CARD WHOSE FILMS ARE NOT ALL THERE IS LEFT OUT: a card with a still picture is no card.
       Keys     { word, context, action, on a phone }: the key or gamepad button comes from ReplicatedStorage.Inputs, as everywhere. A string in place of the context is the
                key itself ("E"). On a phone: the word on the thumb button, false if it happens by itself there, nil if there is nothing to press
     THE RULES CHANGED? Then change the words here and film it again (plan/TEACHING.md, "The cards"). ]]
Lessons.Clips = {
	{ Id = "Win", Head = "How you win", Line = "One of you is the monster. The rest do the tasks, then escape before the time runs out.",
		Screens = { { { "Task", "Do the tasks" }, { "Escape", "Then escape" } } } },
	{ Id = "Checks", Head = "Skill checks", Line = "A task fills by itself. Checks and friends make it faster. A miss is loud.",
		Screens = { { { "Ring", "Tap when the ring hits blue" } }, { { "Fill", "Hold, let go on blue" } }, { { "Mark", "Tap on blue, twice" } } } },
	{ Id = "Vault", Head = "Sprint and vault", Line = "At a sprint you vault fast. Out of breath you climb slowly.",
		Screens = { { { "VaultFast", "At a sprint" }, { "VaultSlow", "Out of breath" } } },
		Keys = { { "Sprint", "Survivor", "Sprint", "Run" }, { "Vault", "Survivor", "Breath", false } } },
	{ Id = "Hide", Head = "Hide and hold your breath", Line = "Go in while it can't see you. Hold your breath when it is close.",
		Screens = { { { "HideIn", "Go in unseen" }, { "HideBreath", "Hold your breath" } } },
		Keys = { { "Hide", "E" }, { "Hold your breath", "Survivor", "Breath", "Hold" } } },
	{ Id = "Items", Head = "Flares and bandages", Line = "A flare blinds the monster and frees a friend. A bandage heals a hit.",
		Screens = { { { "Flare", "Throw a flare" } } }, -- no film of a bandage yet: none could be had in the test copy on 29 Dec
		Keys = { { "Flare", "Survivor", "Stun", "Flare" }, { "Bandage", "Survivor", "Help", "Bandage" } } },
	{ Id = "Monster", Head = "When you are the monster", Line = "Catch them before they escape. You have two abilities. Follow the noise they make.",
		Screens = { { { "Hunt", "Attack" }, { "Power", "Your ability" } } }, -- no film of the noise yet
		Keys = { { "Attack", "Cryptid", "Attack", "Attack" }, { "Ability 1", "Cryptid", "Ability", "Ability 1" }, { "Ability 2", "Cryptid", "Second", "Ability 2" } } }, -- all six have two: Config, Ability and Second
}

-- The cards there are films for. clips: Art.Clips
function Lessons.cards(clips)
	local out = {}
	for _, card in Lessons.Clips do
		local whole = true
		for _, screen in card.Screens do
			for _, film in screen do
				whole = whole and clips[film[1]] ~= nil
			end
		end
		if whole then
			table.insert(out, card)
		end
	end
	return out
end

return Lessons
