--[[ The real legend behind each monster, for the first leaf of its case file (Brady, 29 Dec 2026: "Make sure case files show the real life
     story or lore of a mosnter and pretty detailed too", "not too wordy but enogyh to give ppl smth to look at").
     Client/Legend lays it on the page. What our own monster does and what happened at our made-up place stays in Shared/Files.

     EVERY LINE HERE HAS A SOURCE: plan/CASE-FILE-LEGENDS.md says which. Change a line only together with its row there. Three kinds of
     knowledge stay apart in the words: a legend ("people say", "the stories"), a report ("says", "report"), and what is proven ("tested").
     Living cultures: say whose story it is, tell no sacred one, name no real victim.

       Stamp   in red over the photograph: what kind of story it is
       Where   under the map. Map: its place on the picture Art.LegendMaps, 0 to 5, in the order of art/ui/legend_maps.py
       Story   the core of it, about 45 words
       Dates   three or four, { year, a few words }
       Voice   somebody's words or report; By: who, when. Only words in Quote are a real quotation, those get quotation marks
       Odd     the one thing people tell a friend
       Game    how it shows up in our game, and what we made up; Icon: a name from Art.Cells ]]
local Legends = {}

Legends.ElSilbon = {
	Stamp = "OLD LEGEND", Where = "The plains of Venezuela", Map = 0,
	Story = "On the plains of Venezuela and Colombia, people tell of a young man who killed his father. His grandfather had him whipped and cursed him. Now he walks for ever with a sack of bones, whistling. Some say he is 20 feet tall.",
	Dates = { { "1800s", "The story is said to begin near Guanarito" }, { "1966", "A man from there writes it down" }, { "1975", "A music festival takes his name" } },
	Voice = "The writer's own father got lost while hunting, and heard the whistle.", By = "Told in Guanarito, Venezuela",
	Odd = "He sits by a house and counts his bones. If somebody hears him, nothing happens. If nobody does, one of them won't wake up.",
	Game = "The whistle is the real legend: loud means far away, faint means close. So is the whip he can't stand.", Icon = "ElSilbon",
}

Legends.Krampus = {
	Stamp = "COMES EVERY YEAR", Where = "The Alps of Austria", Map = 1,
	Story = "Saint Nicholas visits children on 6 December. The night before, Krampus walks with him: horns, chains, birch twigs, and a basket for the bad ones. The custom is alive. People in fur and carved masks still run through the towns.",
	Dates = { { "1500s", "The first traces of him" }, { "1885", "Krampus cards go in the mail" }, { "1953", "A leaflet in Vienna: \"Krampus Is an Evil Man\"" }, { "Today", "He still runs, every December" } },
	Voice = "He carries children off in a big basket, to feed them to bears.", By = "What a newspaper in Arkansas told its readers, 1907",
	Odd = "People sent each other Krampus greeting cards. On some of them he is in love.",
	Game = "He is the saint's servant. That is why the big bell ends the night: it calls the saint.", Icon = "Krampus",
}

Legends.Wendigo = {
	Stamp = "STILL TOLD TODAY", Where = "Northern Canada", Map = 2,
	Story = "The windigo belongs to the stories of the Ojibwe, the Cree and their neighbors. In a hungry winter, greed turns a person into one. Each meal makes it bigger, and hungrier. The stories teach people to share, and to leave nobody alone.",
	Dates = { { "Long ago", "Told for centuries before Europeans came" }, { "1636", "A missionary in Quebec writes about it" }, { "Today", "Still told, also as a word for greed" } },
	Voice = "gaunt to the point of emaciation", Quote = true, By = "How Basil Johnston, an Ojibwe writer, describes it",
	Odd = "The deer's head is mostly modern. Many old stories tell of a starving giant with a heart of ice, and some say only fire melts it.",
	Game = "Fire is your weapon here too. The train, the antlers and the stolen voices are our version.", Icon = "Wendigo",
}

Legends.Yeti = {
	Stamp = "NEVER PROVEN", Where = "Near Mount Everest", Map = 3,
	Story = "People in the Himalayas told of a wild man in the snow long before climbers came. In November 1951 three climbers near Everest found big fresh tracks on a glacier and followed them for about a mile. Their photograph went round the world.",
	Dates = { { "1832", "Guides in Nepal report a tall, hairy thing on two legs" }, { "1921", "A bad translation: \"abominable snowman\"" }, { "1951", "The photograph" }, { "2017", "Yeti samples are tested: bears, and one dog" } },
	Voice = "The Wild Man of the Snows", Quote = true, By = "What guides called some tracks near Everest, 1921. Their leader thought: a wolf",
	Odd = "In 1959 Nepal had rules for Yeti hunters: pay 5,000 rupees, and shoot only in self-defense.",
	Game = "In real life people follow his footprints. Here he follows yours.", Icon = "Yeti",
}

Legends.Double = {
	Stamp = "INTERNET STORY", Where = "Appalachian Mountains", Map = 4,
	Story = "The word comes from the Navajo, far away in the Southwest, and their stories are not ours to tell. This is the other one, told online: something in the Appalachian woods looks almost like a person, and calls you with a voice you know.",
	Dates = { { "1943", "A book prints an old mountain tale: witches who come as cats" }, { "2010s", "Skinwalker stories fill message boards" }, { "2020s", "Videos move them to the Appalachians" } },
	Voice = "A camper says she heard her husband's own joke behind her. Nobody stood there.", By = "Told in a video, 2023",
	Odd = "In the mountain tale, Jack hurts a cat's paw at night. In the morning the mill owner's wife hides her hand.",
	Game = "Online they say: never answer it. Ours never answers you. The lamp in the wrong hand is our idea.", Icon = "Double",
}

Legends.Bigfoot = {
	Stamp = "NEVER PROVEN", Where = "Bluff Creek, California", Map = 5,
	Story = "In August 1958 a road crew in the woods of California found bare footprints around their bulldozer, 16 inches long. A newspaper made the name Bigfoot famous. The older name, Sasquatch, comes from a First Nations language in Canada.",
	Dates = { { "1924", "Miners say \"ape-men\" threw rocks at their cabin" }, { "1958", "The footprints" }, { "1967", "59 seconds of film, at Bluff Creek" }, { "2026", "A documentary calls that film a hoax" } },
	Voice = "The hairs are of deer family origin.", Quote = true, By = "The FBI, 1977, after testing hairs sent in as Bigfoot's",
	Odd = "In 2002 the road boss's family said the footprints were his prank, made with carved wooden feet.",
	Game = "Our camp stands in the same woods, in the same year. The dam and the flood are ours.", Icon = "Bigfoot",
}

function Legends.of(id)
	local l = Legends[id]
	return type(l) == "table" and l or nil
end

return Legends
