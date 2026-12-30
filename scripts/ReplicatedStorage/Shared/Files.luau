--[[ The written case files, one for each monster (Brady, 28 Dec 2026: "see all the case files for the diff monsters which describes their
     abilities, passives, unique characteristics, the setting and a brief overview of their lore, and the objective of the survivors to win.
     It should be in our style and aesthetic and formatted like a real case file and each one has one u can read").
     Client/Purse shows them: the page "Cases" of the lobby's file, and the same page for whoever only watches a round.

     What the game's numbers already say is NOT written here a second time, so it can't go stale: the name, the place and the year, the names of
     both abilities and how long they rest (Config.Cryptids[id].Ability and .Second).
     Here is only what no number says. An ability is looked up by its NAME: give Config a second ability called "Hunger" and its line below
     shows up by itself; an ability without a line here is listed by its name alone. So a line for something that is planned may stand here
     before it is built (plan/PLAYTEST-RULES-2026-12-28.md, section 11): nobody sees it until Config has the ability.

       Setting   where and when, what is wrong there tonight           Lore     what it is, in two or three sentences
       Attack    what it strikes with, if somebody has seen it and can say so (the two hits are the same for all, Files.Hits)
       Abilities { [name] = what the survivors notice of it }           Passive  what it always does
       Unique    the one thing that is true of no other
       Note      the one line of warning, where the one in Config (Case) says something that is no longer so
       Goal      what the survivors do to win, in order: two or three short lines
       Live      what works against it, without any thing in the hand: the first line also stands on its card (Brady, 29 Dec 2026)

     Every line is for somebody who reads it on a phone: one or two short sentences. The monster's own thread keeps its file right.
     Files.of(id) = the file, or nil: then the page shows only what Config says. ]]
local Files = {}

Files.Hits = "The first hit hurts you. The second one is the end."

Files.Wendigo = {
	Setting = "A train stands snowed in at a siding in northern Ontario. Some of its passengers walked into the blizzard for help. None of them came back.",
	Lore = "It was a person once, in a winter when the food ran out. It has been starving ever since. It keeps the voices of everybody it took, and calls with them.",
	Abilities = {
		Voices = "It calls from somewhere else with the voice of one of you.",
		Hunger = "It shrieks. For a few seconds it is faster and sees every breath you let out. A flare ends it.",
	},
	Passive = "The harder the storm blows, the faster it is.",
	Unique = "It never speaks where you can see it. Whoever sees it call knows what it is.",
	Live = {
		"When it shrieks, hold your breath.",
		"Ask who is calling before you go there. A flare ends its hunger.",
	},
	Goal = {
		"Call out. The lost answer: dig them out. Or light the signal fires. In any order.",
		"Then leave: get steam up in the engine, or pump the handcar.",
		"Not every voice that answers is a person.",
	},
}

Files.ElSilbon = {
	Setting = "A village on the plains of Venezuela. In the morning there are bones on a doorstep, and at night somebody whistles in the dark.",
	Lore = "He killed his father. For that he was whipped, cursed, and made to carry the bones for ever: his father's, and those of everybody he has taken since. The sack never gets empty.",
	Abilities = {
		Count = "He stops and counts his bones. You get a moment to freeze. Then whoever moves is marked, and he sees them through every wall.",
		["Chilling Whistle"] = "A cold whistle. Whoever is close and in the open is slow for a moment. A wall between you stops it.",
	},
	Passive = "He whistles seven notes, the same tune, all night.",
	Unique = "The tallest of them all. He has to bend down to look into a window.",
	Live = {
		"Stand still while he counts. A faint whistle means he is close.",
		"A wall between you stops the cold whistle.",
	},
	Goal = {
		"Carry his father's bones from the doorsteps to a grave, or ring a chime and give him back a note. In any order.",
		"Then play his whole tune, in the chapel or behind the school.",
		"He has to stop and count. His father is missing, and he is dust.",
	},
}

Files.Krampus = {
	Setting = "A village in the Alps on 5 December, the night before Saint Nicholas. Seven straw costumes stand in the streets.",
	Lore = "Krampus may take somebody from every house the saint has not been to. Tonight the saint is not coming.",
	Abilities = {
		Chain = "He whirls his chain, throws it where he looks and reels you in. A wall or a tree in the way snaps it.",
		["The Naughty List"] = "For a few seconds he sees everybody who has just made a mistake at their work. His bells ring loudly meanwhile.",
	},
	Passive = "When he stands still his bells are silent, and he looks like one of the costumes.",
	Unique = "Seven costumes stand in the village. If you count eight, run.",
	Live = {
		"Keep a wall or a tree between you and his chain.",
		"Count the costumes. There are seven.",
	},
	Goal = {
		"Do the saint's work: fill the boots at the doors, or light his shrines. In any order.",
		"Then ring one of the two big bells, at the church or at the mine.",
		"That calls the saint, and Krampus has to go.",
	},
}

Files.Double = {
	Setting = "One town over, something was taking people. The rest packed their trucks and ran to Sallow Fork. Twenty-one left. Twenty-two arrived.",
	Lore = "It learns a face by looking at it, and then it wears it. It stands in the crowd with everybody else. Nobody counted.",
	Abilities = {
		["Borrowed face"] = "It looks at somebody until it knows them, and stands up as them. To strike it has to tear out of that skin.",
		Lunge = "It drops low and springs at you. If it misses, it is slow for a moment.",
	},
	Passive = "It carries its lamp in the left hand, whoever it looks like.",
	Unique = "It can be any of you, or any of the townspeople.",
	Live = {
		"Ask who they are. It never answers, and its lamp is in the left hand.",
		"After its lunge it is slow. That is when you run.",
	},
	Goal = {
		"Board up the front doors, or dig up the ones it buried. In any order.",
		"A boarded door holds it back. Find a grave, and that face is gone for it.",
		"Then start a truck at one of the gates, and get on.",
	},
}

Files.Bigfoot = {
	Setting = "A logging camp in the redwoods of California. Something has dammed the creek, and the road out is under water.",
	Lore = "The loggers found prints sixteen inches long, and trees broken off higher than a man can reach. It was here before the camp, and it wants the valley back.",
	Abilities = {
		["Ground slam"] = "It strikes the ground, and nobody near it can run for a while. Anything solid between you stops it.",
		Scent = "It finds your footprints, a minute old and more. From a single one it can smell your whole way, up to where you are now. Creep, climb or wade, and you leave none.",
	},
	Passive = "It hears anyone who runs, and any engine.",
	Live = {
		"Get behind something solid before he strikes the ground.",
		"Creep, climb or wade, and he has no prints to follow.",
	},
	Goal = {
		"Winch the log jams loose, or put the pumps right. In any order. The water falls with every one.",
		"When it is gone: crank the truck, or let down the boards of the rope bridge.",
		"Whoever reaches an open way out has got away.",
	},
}

Files.Yeti = {
	Setting = "A high pass in Nepal. The survey crew packed both tunnels with dynamite, and then the rockslides tore the wires.",
	Lore = "The porters would not sleep above the last village. The ice around what the crew found up there never melted, and now it is awake.",
	Abilities = {
		Whiteout = "He breathes in, roars, and a wall of snow takes your sight.",
		["Snow Burrow"] = "He dives under the snow. Only a moving ridge shows, until he comes up beside you. Not under houses or rock.",
	},
	Passive = "He follows fresh footprints in the snow.",
	Unique = "Running downhill his hair falls over his eyes. Go down, not up.",
	Live = {
		"Run downhill. His hair falls over his eyes.",
		"When the snow moves, get onto rock or into a house.",
	},
	Goal = {
		"Blast the slides off the line, or join the torn wires on the poles. In any order.",
		"Then push the plunger at one of the two tunnels.",
		"Run through before it comes down.",
	},
}

-- The signs that stand in the hall (Brady, 28 Dec 2026: physical signs, not UI, big and with few words: join the group, like the game, Roblox Plus,
-- with a reward only where Roblox's rules allow). Built by CinemaBuilders/HallSigns, asked for by Client/Hall, checked by Game/Hall.
-- Only the group can be checked by a game, so only the group pays. Nobody can read whether somebody liked a game: that notice only asks.
Files.Group = 965559933 -- the group the game belongs to
Files.GroupGift = 100 -- Evidence, once ever, for whoever is in the group: enough for the first flashlight at once
Files.Signs = {
	-- Brady, 28 Dec 2026, 21:09: "when you go to join the group it should tell u how much evidence u get and what ur odds exactly get boosted to".
	-- So this card is written by the screen of whoever reads it (Client/Hall, live): what stands here is only what a card says without one.
	-- Press: the words on the button on the sign itself, Done: once there is nothing left to ask (Brady, 29 Dec 2026: "a big button ON THE SIGN")
	Group = { Title = "JOIN THE GROUP", Live = true, Ask = "Join the group", Press = "JOIN", Done = "JOINED" },
	Like = { Title = "LEAVE A LIKE", Line = "IF YOU HAD FUN" }, -- it only asks: no reward and no pressure
	-- 30 Dec 2026: private servers are to be free for everybody (Brady), so they are no reason to join any more. Roblox gives members 10% off, and 20% from the third month
	Plus = { Title = "ROBLOX PLUS", Line = "10% OFF ROBUX ITEMS", Small = "FOR MEMBERS", Ask = "See Roblox Plus", Press = "SEE PLUS", Done = "YOU'RE A MEMBER" },
	-- Brady, 29 Dec 2026: "advertise that u can play chess". The house plays for an empty chair (Game/Hall).
	-- 20:13 the same day: "Let ppl click on the play chess button and it teleports them to the chess tanle". So it has a button like the two
	-- that give something, and stays the small size (Size): it stands 3 studs from a glass case. The words around the button are Claude's
	Chess = { Line = "PLAY CHESS", Small = "OR FOUR IN A ROW", Ask = "Take a seat", Press = "TAKE A SEAT", Done = "TABLES FULL", Size = 1 },
}

function Files.of(id)
	local f = Files[id]
	return type(f) == "table" and f or nil
end

function Files.live(id)
	local f = Files.of(id)
	return f and f.Live
end

-- The one line of warning of a file, if it has its own.
function Files.note(id)
	local f = Files.of(id)
	return f and f.Note
end

return Files
