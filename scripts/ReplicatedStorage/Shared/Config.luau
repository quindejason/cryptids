-- Every number and word a designer might want to change lives here.
local RunService = game:GetService("RunService")

local Config = {}

Config.MaxPlayers = 10
Config.MinPlayers = 2

-- In Studio, bots fill the empty places so one person can try a whole round.
-- Live servers never get bots.
Config.BotsInStudio = true
Config.StudioSurvivorBots = 3

-- Seconds
Config.Times = {
	Countdown = 20,
	Pick = 4.6,
	Roll = 13.6, -- the corridor; its moments are listed in Client/Roll
	HeadStart = 25,
	Hunt = 720,
	Results = 12,
}
if RunService:IsStudio() then
	Config.Times.Countdown = 6
	Config.Times.HeadStart = 10
	Config.Times.Results = 8
end

Config.Survivor = {
	Walk = 10,
	Sprint = 17,
	SprintSeconds = 7, -- a full sprint
	RecoverSeconds = 11, -- from empty to full
	RecoverDelay = 1.2,
	CarrySlow = 0.92,
	EscapeBoost = 6, -- extra speed after a teammate saves you
	EscapeBoostSeconds = 3,
}

Config.Kill = {
	Seconds = 2, -- a teammate can still save the victim during this
	Cooldown = 4,
	MissCooldown = 1.6,
}

Config.Stun = {
	Range = 26,
	Seconds = 4.5,
	Immunity = 7, -- after a stun ends
	FlaresPerSurvivor = 0.9, -- how many flares are on the map
	MinFlares = 3,
}

Config.Order = { "Chupacabra", "Mothman", "Bigfoot", "Yeti" }

Config.Cryptids = {
	Chupacabra = {
		Name = "Chupacabra",
		Place = "Ranch village, Mexico",
		Year = 1940,
		Speed = 18,
		Scale = 1.3,
		Reach = 8.2, -- how far away it can grab somebody
		Wide = 2.6, -- how wide a gap it needs
		Camera = { Back = 12.5, Up = 1.4 },
		Ability = { Name = "Pounce", Cooldown = 12, Tip = "Leap forward and grab whoever you reach" },
		Sense = "Drain goats to run faster. Everyone will hear it.",
		Case = "A drought, and something is draining the herd.",
		Win = "The sun came up over the ranch. The village lived.",
		Lose = "By morning, the well was dry and the ranch was silent.",
		Shots = {
			{ Cam = "1", To = "2", Seconds = 5, Text = "No rain for two hundred days." },
			{ Cam = "3", To = "4", Seconds = 4, Text = "Then the goats went quiet." },
			{ Cam = "5", To = "6", Seconds = 5, Text = "", Event = "Fall" },
		},
	},
	Mothman = {
		Name = "Mothman",
		Place = "River town, West Virginia",
		Year = 1966,
		Speed = 17.5,
		Scale = 1.12,
		Reach = 8.9,
		Wide = 3,
		Camera = { Back = 15, Up = 1.6 },
		Ability = { Name = "Glide", Cooldown = 16, Tip = "Rise over walls and cover ground fast" },
		Sense = "You can see every flashlight, however far away.",
		Case = "The bridge is going to fall, and nobody will listen.",
		Win = "The bridge fell at midnight. There was no one on it.",
		Lose = "The bridge fell at midnight.",
		Shots = {
			{ Cam = "1", To = "2", Seconds = 5, Text = "They kept calling about red eyes by the river." },
			{ Cam = "3", To = "4", Seconds = 4, Text = "Nobody checked the bridge." },
			{ Cam = "5", To = "6", Seconds = 5, Text = "", Event = "Fall" },
		},
	},
	Bigfoot = {
		Name = "Bigfoot",
		Place = "Logging camp, northern California",
		Year = 1958,
		Speed = 17.5,
		Scale = 1.28,
		Reach = 9.5,
		Wide = 3.8,
		Camera = { Back = 15, Up = 1.8 },
		Ability = { Name = "Ground slam", Cooldown = 20, Tip = "Slow everyone near you" },
		Sense = "You can hear anyone who runs, and any engine.",
		Case = "A landslide has cut the camp off from the world.",
		Win = "The road opened at dawn. Nobody ever went back for the tools.",
		Lose = "The road crew found the camp empty in the spring.",
		Shots = {
			{ Cam = "1", To = "2", Seconds = 5, Text = "The tracks were sixteen inches long." },
			{ Cam = "3", To = "4", Seconds = 4, Text = "The crew laughed about it." },
			{ Cam = "5", To = "6", Seconds = 5, Text = "", Event = "Fall" },
		},
	},
	Yeti = {
		Name = "Yeti",
		Place = "Climbing camp, Himalayas",
		Year = 1951,
		Speed = 17,
		Scale = 1.1,
		Reach = 9.6,
		Wide = 3.8,
		Camera = { Back = 15.5, Up = 2 },
		Ability = { Name = "Whiteout", Cooldown = 32, Tip = "Blind the climbers with a wall of snow" },
		Sense = "You can follow fresh footprints in the snow.",
		Case = "A blizzard is burying the camp, and the fires are dying.",
		Win = "The plane saw the light. They never flew that pass again.",
		Lose = "The tents were found cut open from the inside.",
		Shots = {
			{ Cam = "1", To = "2", Seconds = 5, Text = "Day nine of the storm." },
			{ Cam = "3", To = "4", Seconds = 4, Text = "Something has been walking around the tents." },
			{ Cam = "5", To = "6", Seconds = 5, Text = "", Event = "Fall" },
		},
	},
}

function Config.cutsceneSeconds(id)
	local total = 3 -- the title card at the end
	for _, shot in Config.Cryptids[id].Shots do
		total += shot.Seconds
	end
	return total
end

return Config
