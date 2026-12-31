-- Every number and word a designer might want to change lives here.
local RunService = game:GetService("RunService")

local Config = {}

Config.MaxPlayers = 8 -- him included (Brady, 26 Dec 2026). The size of a public server is a setting of the game itself: change it when we publish
Config.MinPlayers = 3
Config.SmallUpTo = 4 -- so many people, him included, play on a part of the map (Game/Fit). From five on all of it is open: with five he won nearly every round of bots on the small maps

-- In Studio, bots fill the empty places so one person can try a whole round.
-- Live servers never get bots.
Config.BotsInStudio = true
Config.StudioSurvivorBots = 3

-- Seconds
Config.Times = {
	Pick = 4.6,
	Roll = 9.3, -- the row of glass bays; its moments are listed in Cinema/Reel
	HeadStart = 17, -- about as long as the way to the first task (Config.Start.Far). Whoever is the monster reads its card meanwhile, survivors theirs: together those take 16 s
	Hunt = 720, -- set anew for every round, see Config.Length
	Results = 12,
}
-- How long the lobby waits, by people in it (Brady, 29 Dec 2026, 18:14 ET: "a long 75s timer, and it gets shorter the more ppl in the lobby but each time someone joins the timer gets
-- 15 added"). Join: so much for each one who joins, but never more than People gives for that many: a fuller lobby never waits longer. The same before the first round and between two.
-- Full: 10. Below MinPlayers it stops, and starts anew with all of its seconds
Config.Wait = { Join = 15, People = { 75, 75, 75, 65, 55, 45, 35, 10 }, Voted = 3 } -- Voted: so long after the last vote for "Start now" (Game/Vote)
if RunService:IsStudio() then
	Config.Wait.People = { 6, 6, 6, 6, 6, 6, 6, 6 }
	Config.Times.HeadStart = 10
	Config.Times.Results = 8
end

-- Away from the screen (Game/Idle; Brady, 29 Dec 2026, 20:15 ET: out of the round after more than a minute, "For the monster thats a minute AFTER they wake up"). After: seconds without any
-- input. Lobby: the same there, twice the longest countdown: sitting still until it starts is what everybody does. Again: so many of those are left at the least for whoever comes back from watching. Warn: the sign is up for the last so many of them. On = 0: nobody is taken out, nobody sits out
Config.Idle = { On = 1, After = 60, Lobby = 150, Again = 45, Warn = 15 }

-- Seconds that are left, when there were was people a moment ago and are is now. was = 0: it only begins (Game/Round)
function Config.waits(left, was, is)
	local all = Config.Wait.People[math.clamp(is, 1, #Config.Wait.People)]
	return was == 0 and all or is > was and math.min(left + Config.Wait.Join * (is - was), all) or left
end

-- Brady, 29 Dec 2026: "My friends don't like that u can't do tasks while the monster sleeps, so maybe make it so that tasks are placed further from spawn ... because the monster
-- spawns by the time u reach ur first task or pretty close to then". So nobody is refused any more, and tonight's tasks lie at least so many studs from where the survivors start:
-- 9 to 12 s of running. Where a map hasn't got enough of them, the nearest go first (Anywhere.far)
Config.Start = { Far = 140 }

-- How long a hunt may last, by survivors at its start, in minutes (Brady, 28 Dec 2026: equally balanced with 2 and with 7, "without ridiculously long rounds").
-- Meant, limit. At the limit the MONSTER wins. Everybody sees the clock (Brady, 29 Dec 2026, 18:06 ET; until then survivors never did).
-- 29 Dec 2026, from the work there is: 1.5 tasks for each survivor (Brady, 02:11 ET), so 3, 5, 6, 8, 9, 11 for 2 to 7, 23 s each (25 with five, 27, 30 with seven), about 50 s of
-- way to each, then about 140 s for the way there, the final one and getting out. Nobody in the way: everybody does one or two, so 5 minutes, with two as with seven. The limit
-- is that and time to hide, to run and to do the work of whoever is missing: one of two with all three tasks left needs 6 minutes, three of seven with nine left 6.
-- 29 Dec, 18:06 ET (Brady's yes): 10 minutes for two survivors and 11 for three, a larger group never less than a smaller one. 7.5, 8, 9, 9.5, 10.5, 11, 12 before.
Config.Length = { { 4.5, 9.5 }, { 5, 10 }, { 5.5, 11 }, { 6, 11 }, { 6.5, 11 }, { 7, 11.5 }, { 7.5, 12 } }

-- The vote to skip the opening film: how many have to say yes, when it is offered, how it goes dark.
Config.Skip = { Share = 0.9, After = 1.5, Fade = 0.7 }

-- The film at the end of a round (Client/Closing) begins with so many seconds of black, with sounds only: the camera is there already, and the lamps and the ground come in.
Config.ClosingLead = 1.2

-- After the opening film: the card with the year and the name.
Config.Title = 3.4

-- How a chase goes. Shared/Balance lists these numbers for the sliders in the F2 menu, and says what they aim for.
Config.Survivor = {
	Walk = 10.5,
	Sprint = 19.5, -- a fresh sprint beats every monster
	SprintSeconds = 8, -- a full sprint
	Jog = 13.5, -- whoever holds sprint without any breath left still runs, slower than every monster but not much
	SecondWind = 0.35, -- so much breath has to come back before they can sprint again
	Crouch = 6.5,
	Low = 1, -- breath comes back so many times as fast while they crouch. 1 = no faster than standing (Brady, 30 Dec 2026, 00:39 ET: "turn off crouchign regens stamina faster"; it was 1.5 for a day). Not in a hiding place, not on the way over something
	-- Jumping through windows and over things (Client/Vault). Low, High: how high the sill may be. Thick: how thick the wall. Room: how wide and
	-- high the opening has to be. Beyond: how far behind it they land. Drop: how much lower than the opening the ground may lie there. Over: how high the middle of
	-- them passes above the sill. Keep (Brady, 29 Dec 2026, 14:17 ET: "vaulting at sprinting speed should barely be slower than sprinting by like maybe 10%",
	-- "vaulting while walking should be like 10% slower than walking speed"): so much of their speed is left on the way over, sprinting, walking and in between, whatever the height. Tired: seconds, and
	-- Up and Across count only for it: "when out of stamina should be the slow one".  Whoever sprints goes over as fast as they run, however high it is and from whatever side (Brady, 29 Dec 2026: "it should
	-- not slow u down at all"); Fast is never shorter than that. Heard: from how far. As often as they like. Carry: so much longer with something in their hands
	-- Since 29 Dec 2026 (Brady: rocks and fallen trees too): Sill and Thick are for whatever has something above it within Open studs, a window or a counter.
	-- Under the open sky it may be as high as High and as deep as Deep, and every stud more costs Up and Across of the time (Shared/Climb)
	Vault = { Low = 1.5, High = 5.7, Sill = 4.1, Thick = 2.6, Deep = 7.5, Open = 4, Up = 0.28, Across = 0.16, Room = Vector3.new(1.7, 3.1, 0), Beyond = 1.7, Drop = 9, Over = 1.3, Reach = 3.6, Fast = 0.16, Keep = 0.9, Tired = 2.7,
		Heard = { Fast = 140, Medium = 94, Slow = 10, Tired = 70 }, Carry = 1.25 },
	RecoverSeconds = 10, -- from empty to full. While jogging it takes twice as long
	RecoverDelay = 1,
	CarrySlow = 0.92,
	EscapeBoost = 6, -- extra speed after a teammate saves you
	EscapeBoostSeconds = 3,
}

-- Nobody jumps (Brady, 28 Dec 2026: "no jumping", low things "are vaulted, never walked up and over"). Survivor, Monster: studs a hop goes up, 0 = no jump
-- at all. Step: where a monster's shins begin, Knee: where a survivor's do. They walk over what is lower, stairs and roots, and go round everything higher.
-- One line for all of it since 29 Dec 2026: lower than Step = Knee = Vault.Low everybody walks over, from there on survivors climb and monsters go round (Game/Low).
-- A survivor climbs from Vault.Low on (Client/Vault). Whoever is out of breath climbs slowly (Vault.Tired), so one fence helps only as long as the breath lasts.
Config.Hop = { Survivor = 0, Monster = 0, Step = 1.5, Knee = 1.5, Rest = 1.5 }

-- Brady, 28 Dec 2026: "every entrance of basically every building" lets the monster in. A door for people is a little over 7 studs high, a monster about 11: it stoops.
-- Its simple shape ends here above the ground (Game/Actors), and its body bends as far as the roof over it asks for (Client/Motion, pose Stoop)
Config.Stoop = 6.8
-- How wide it is for walls, doors and furniture (Game/Actors). It was 1.8 to 2.2, and the bodies are 4 to 6 wide: heads and arms went into everything
-- beside them. What sticks out leans away from the wall (Client/Motion, keepsOut). Not wider than this: round a tree 4 to 8 thick a survivor without breath
-- (Jog 13.5) has the shorter way, and at 3 wide a monster of 15.4 would never catch up with them
Config.Girth = { Any = 2.2, Krampus = 2.4, Bigfoot = 2.4, Yeti = 2.4 }

-- Water (Brady, 28 Dec 2026: monsters may walk through it, "with the same small slowdown survivors get", nobody swims, no water deeper than a waist).
-- Pace: so much of the speed is left in it, for both. From: studs over the feet at which it counts, less is a puddle. Deep: a map has no deeper water where
-- people go (DevTools/ShoreCheck). Shut: only deeper than this it is closed off (Game/Shore). Between the two they wade on: walls that nobody sees along water one
-- could wade through were the worst of it (Brady, 29 Dec 2026)
Config.Water = { Pace = 0.85, From = 0.7, Deep = 2.9, Shut = 4.6 }

-- Hiding (Brady, 27 and 28 Dec, Game/Hides). Near: so close the monster has to stand to drag somebody out, and Hold: so long it takes. It can only do that once it
-- knows of them: it saw them go in (Saw seconds, longer while it keeps looking there), or it heard them (Knows seconds).
-- Dragging out does no harm, but whoever reacts gets the hit: Rest is how long it can't strike after that, Slow how long it is slower, Stumble how long the survivor staggers, at Pace of their speed,
-- and can't climb, hide or throw anything. (Brady, 30 Dec 2026, 14:17 ET: "its a good way to escape the monster by hiding when its right behind u and then letting it drag u out and running away, so it
-- should be way harder to get away after getting dragged out". And 14:21 ET: "make the player stagger 1.5 but make the monster be able to hit again after 1s". All from the moment it lets go of them, Drag.Hit. Until then 1.4, 1.2 and 0.4.)
-- Brady, 29 Dec 2026: "hiding spots should not show the players avatar until their breathing gives them off or they stay in there for too long". Until it knows, it doesn't
-- see a hider at all, in no place (Client/Unseen). Long: after so many seconds they have to come out. Warn: so many before that they are told. Fades: outside, the time runs
-- back at this pace, so hopping out and in again gains nothing. Holding the breath doesn't stop it. Whoever had to come out can't hide anywhere until all of it has run back
-- (Brady, 29 Dec 2026, 17:25 ET: "after 7 seconds ur forced out of the hiding spot and u can't hide again until it resets like before, but instead of js being visible u should get forced out").
-- 25 / 16: all of it is back after 16 s (Brady, 29 Dec 2026, 18:50 ET: "Lower the can't hide Time to 16s"; 25 s before)
-- Far, Front: going in only counts as seen from so near, so far in front of its eyes (a cosine), with nothing solid in between ("from sooo far away, there should be a range on that").
Config.Hide = { Near = 5.5, Hold = 0.35, Rest = 1, Slow = 0, Stumble = 1.5, Pace = 0.12, Saw = 8, Knows = 6, Long = 25, Warn = 7, Fades = 25 / 16, Far = 30, Front = 0.5,
	-- How far its door stands open while somebody is in there, 0 to 1. The same for everybody, the hider too (Brady, 28 Dec 2026: the cabinet was "open wayyyy too wide ... only
	-- small cracks and only with close looking should u be able to see the hiding player. plus the cabinet has slits in the door anyway"). They look out through the slits.
	-- Crack is a hand's breadth at most. Kinds: a slab you look out under, a curtain that slides
	Crack = 0.04, Cracks = { Tomb = 0.4, Chest = 0.07, Confessional = 0.2 } }

-- Work with your hands (Shared/Jobs, Game/Kit, Client/Beat). The bar of a task fills by itself, and skill checks speed it up: "you dont NEED to do the skill checks, but they
-- speed up ur progress but they are also a lil hard and its a risk" (Brady, 29 Dec 2026, 00:37 ET). "with half goods, 40% fines, 10% perfects, no misses you finish in 23s".
-- Since 03:00 ET a check pops up only now and then: "change quick time events to intermittent, so increase the passive increase of the bar and make the skill checks pop up every
-- like 4-5 seconds but keep the other mechancis js change the numbers". So each one is worth all he first named: 15, 10 and 7.5 %.
-- 29 Dec, 13:13 ET, after playing 713: one that is let go by is a miss as well, and a miss takes nothing away any more (it was 5 %). It is loud and puts them on Krampus's list.
-- Gives: what a check is worth, of the whole bar.
-- Within: how near the middle, in seconds. Touch: the same with a finger on glass, which comes less exactly (Brady, 29 Dec 2026, on his phone: "the area was rly small and I couldn't differentiate
-- perfect from good and good from fine"). Only a quarter more: he asked for zones that are "more clear", rather than easier
-- (29 Dec, 14:17 ET), and that is done by how they are drawn (Client/Beat).
-- 29 Dec, 17:17 ET, taken back: "the area is also too big, make it smaller and a bit harder to hit. Lowk maybe I was wrong abt making it easier I think they should be kinda hard or else no
-- noise is made and krampus ability is kinda bad". So the whole of it is two fifths narrower, and the five bands (fine, good, perfect, good, fine) are equally wide, 1 to 3 to 5:
-- "it seems like the bars aren't proportioned well". What is drawn is what counts. Usual: how often an ordinary player gets which (a guess until people have played it; bots and the length of a job go by it).
-- Ring: the closing ring, so much of its zone is blue, and blue and green together (Brady, 29 Dec, 17:46 ET: yellow the largest, green second, blue quite small).
-- Twice: the bouncing mark is pressed two times, so its zones are wider by that much, only its perfect one is narrower (Heart; Brady, 29 Dec, 17:31 ET: "make the perfect zone smaller on the pull one"), and a check of it is worth as much as any other.
-- Pace: the three parts of a last one, each a little quicker, and Between: the breath between them. Hands: several at the same work, n people do it n ^ 0.6 times as fast.
-- 29 Dec, 17:32 ET, after watching it: "I don't see any constant progress. Make sure the bar has constant progress with intermittent skill checks so they aren't constantly doing skill checks,
-- space it out so there's 3 skill checks per normal task and 5 for an escape task". So Checks instead of one every 4 to 5 seconds, spread over the bar (Client/Work), and three quarters of
-- it come by themselves (it was half: 2 % a second, which nobody saw move). Takes: an ordinary player, a task and a last one. Alone, worked out below: with no check at all.
-- Final: a check of a last one is worth so much of one of a task. Gap: seconds between two checks at the least.
-- Worked out: 24 s for an ordinary player, 17 s for one who never leaves the middle, 32 s and three misses for one who presses nothing. A last one with four alive: 60, 44, 79 s.
-- Escape: a last one takes the first number of seconds with one survivor alive, and the second one more for each of the others: 45 s, 60 with four, 75 with seven (Brady, 29 Dec 2026, 22:11 ET:
-- "the ending task takes too long if u js have one person. Make them a tad bit shorter. But if u have a lobby of like 8 ppl it can be this length or longer ... since hella ppl can all work on it
-- together"). Since 30 Dec 2026, 11:22 ET, all of it 15 % shorter: 38, 51, 64 s (Brady: "shorten exit task a little bit like 15%"). Whoever does it is faster together by Hands on top of that. When somebody dies or leaves, what is done stays and the rest goes quicker (Shared/Jobs). The checks stay five.
Config.Tasks = { Takes = { 24, 60 }, Escape = { 38.25, 4.25 }, Checks = { 3, 5 }, Gap = 2, Gives = { Perfect = 0.15, Good = 0.1, Fine = 0.075, Miss = 0 }, Final = 0.6,
	Within = { Perfect = 0.018, Good = 0.054, Fine = 0.09 }, Touch = { Perfect = 0.022, Good = 0.066, Fine = 0.11 }, Usual = { Perfect = 0.16, Good = 0.37, Fine = 0.26, Miss = 0.21 }, Pace = { 1.05, 0.95, 0.84 }, Between = 1, Hands = 0.6, Twice = 1.25, Heart = 0.7, Ring = { Perfect = 0.14, Good = 0.52 } }
do
	local T, mean = Config.Tasks, 0 -- what a check gives an ordinary player
	for name, often in T.Usual do
		mean += often * T.Gives[name]
	end
	T.Alone = { T.Takes[1] / (1 - T.Checks[1] * mean), T.Takes[2] / (1 - T.Checks[2] * mean * T.Final) }
end

-- Breathing (Brady, 28 Dec, Game/Breath): while somebody hides, and for everybody while the Wendigo hungers. Every, Open, Run: seconds from breath to breath, in a
-- hiding place, outside, and running. Hold: so long the air lasts. Rest: after a gasp, before they can hold it again. Again: after letting go by themselves.
-- Refill: from nothing to full. Pace: outside a hiding place, how much of the walking speed is left meanwhile.
Config.Breath = { First = 2.5, Every = 2.6, Open = 2, Run = 1.1, Hold = 7, Rest = 3, Again = 0.6, Refill = 6, Pace = 0.4 }

-- What a monster hears of somebody (Client/Noises): the word, and from how many studs away. The sound and the sign always have the same range, so what is marked can be
-- heard, and what can be heard is marked. One list for all monsters. Known: sounds of the maps, each with the range it is played with.
-- Ear: in the open a monster hears everything from only so much of its range, sound and sign alike (0.6 until 29 Dec 2026, 17:25 ET, see Past; Brady, 29 Dec 2026: "it seems like onsters hearing is a lil TOO good", and at 02:10
-- "also the sound hearing has crazy range on it icl"; 0.75 in between): running 38 studs, work 50 (60 until 20:52 ET, Brady: "drop doing a task in the open down to 50"), climbing 72, 48, 36, 11, walking 34, creeping 6. Not a slip (110), not the last jobs of a map (Final: everything from Loud studs up is meant for the whole map), not somebody hiding.
-- Rough: the sign stands beside the spot, by up to so much of the way there, at the most Off studs: a direction, no address. Not for machines, last jobs and breath.
-- Stay: seconds a sign is there, from 3.6. Again: seconds from sign to sign of somebody who runs, from 0.9. No more metres under it.
-- Past: what a LARGE thing in between does to that: so much of the range is left with none, one, and two or more of them (Shared/Large, with the list for each map). The same number for the sound
-- and for its sign. Least: what would carry less far than this through one isn't heard at all, so nobody hears somebody breathe through the wall of a house. Brady, 29 Dec 2026: "sounds
-- should be muffled by walls ... if someone is hiding inside a building, a monster the same amount of studs away inside can hear it, but one outside can't ... it's easier to hear
-- running, breathing, any noise when it's out in the open ... multiple large objects in between makes it even fainter". Not for what the whole map hears (Loud).
-- So running carries 38, 23, 15 studs, work 50, 30, 20, a slip 110, 66, 44 (before, always: 29, 45, 90)
Config.Noise = {
	-- Brady, 30 Dec 2026, 00:34 ET, after playing 753: "buff monster hearing across the board serioulsy i dont get visual indicators for anything". In the open (times Ear), before > now: running
	-- 38 > 75, work 50 > 110, a miss 90 to 170 by job > 200, a fast climb 72 > 112. Past one large thing 0.6 > 0.8, past two 0.4 > 0.65. Stay 2.4 > 3.5. Ear, Past and Stay are sliders (Shared/Balance):
	-- read them each time. Ear stays 0.8, or a number that Brady saved in the menu no longer counts.
	Ear = 0.8, Past = { 1, 0.8, 0.65 }, Least = 10, Loud = 400, Rough = 0.22, Off = 40, Stay = 3.5, Creep = 10, -- Creep: real studs, Ear has no part in it, and past a large thing nothing is left (Brady, 00:54 ET: crouch walking "should be close to silent unless very close to the monster"). A slow climb too
	-- Feet and work go on and on, so they are told in turns (Brady, 30 Dec 2026, 01:44 ET: "instead of hte constant tracking of nosie just have the icon and pulsing circle update every like 3-4 seconds ...
	-- lets make it every 3s", "the constant hearing is bad and too easy to track ppl with it"; until then a circle at every foot and a sign that went along). Every: seconds from one turn to the next, for each
	-- person and each place. Most: so many at a time, feet and work together, the nearest ("can hear multiple things at once which isnt necessary"). In between there is no sound either. Whom he sees has the same turns (Brady, 03:53 ET, Client/Cues.due, Client/Noises)
	Every = 2.5, Most = 2, -- 3 until 30 Dec 2026, 02:34 ET (Brady: "okay lets do 2.5 then lowk")
	-- In the open, times Ear, since 30 Dec 2026, 03:55 ET (Brady, in widths of a house of El Silbon's village, 19 studs: "drop running to 3, walking to 1.5 running with no stamina tk 2"): running 58 studs, without
	-- breath 38, walking 29. Before that 75, 56, 45, and 38 for running in version 753. Both are sliders, and a number saved there no longer counts when it changes here. Rough: how far beside the spot, as below but little. Tired: so much of the range for whoever
	-- runs without breath (Survivor.Jog). Creeping: only right beside him
	Run = { "Running", 72, Tired = 0.66, Rough = 0.08 },
	Walk = { "Walking", 36, Rough = 0.08 },
	-- Somebody in a hiding place, by what they do (Brady, 29 Dec 2026: "the normal breathing while hiding is the quietest ... the longer u hold ur breath before releasing it the louder it is when
	-- u release, but never too loud", "running out of breath and gasping should be the loudest"). Go: let go at once, and after holding it all the way. While the Wendigo hungers: Second.Range
	Breath = { "Breathing", 16 },
	Go = { "Breathing out", 19, 27 },
	Gasp = { "A gasp", 34 },
	Climb = { "Somebody climbs" }, -- Config.Survivor.Vault.Heard
	-- Going into a hiding place (Brady, 30 Dec 2026, 00:47 ET: "if you hear someone hide it gives you an indicator for a sound that they just hid"; 00:53 ET: "loud but not TOO loud so that if they get
	-- far enough away they can hide and successfully escape ... a distance that good and decent players will be able to get away from a monster whos player is on the same level as them").
	-- 36 studs in the open, 29 and 23 past one and two large things. 40 until 30 Dec 2026, 02:17 ET: Brady lowers the sprint to 19 in F2 and said "okay set it to 36 then".
	-- Why 36: chased from 30 studs with a sprint of 19, a whole one (8 s) against El Silbon with seven survivors makes 48, and going in costs 5: 43. Whoever wastes a fifth of the sprint has 39 (38 from
	-- the Wendigo), whoever wastes more than half of it 33 or less and is heard. Worked out for all six in tools/hearing_test.py: look there after changing speeds.
	-- These are real studs: Ear has no part in it, or hiding would stop working when "Hears" is turned up. Low: so much of it for whoever creeps in. It gives the area, never the place (Off: at least so many studs beside it), and it is not knowing: he still can't drag them out (Game/Hides)
	Hide = { "Somebody hides", 36, Low = 0.38, Off = 6 },
	Slip = { "Somebody slips up", 250 }, -- a missed check, at every job alike
	-- Every bit of a job, times Ear: a quiet one 76 studs, a loud one (noisy in Shared/Jobs) 114. On every map one kind of task is quiet and the other loud (Brady, 30 Dec 2026, 03:55 ET, in houses of 19 studs:
	-- "diggin and fixing wires ... but tasks like lighting a fire or dynamite", "make one task on a map be 6 and one task on a map be 4"; until then 110 for all).
	Work = { "Somebody works", 95, Noisy = 142.5 }, -- The word: says in Shared/Jobs, or what it sounds like (Game/Kit). The last jobs of a map: Final
	-- Two maps are large and hard to find one's way on for him: steps and jobs carry so many times further there, jobs about 5 and 7 houses (Brady, 30 Dec 2026, 11:42 ET: "keep hearing same besides the exit
	-- task ... set task noise back to 4 and 6 for open clear maps like skinwalker or el silbon ... Up hearing a bit for wendigo and bigfoot cuz those maps r huge and hard to navigate as the monsta").
	-- Not for the last jobs, a miss, or anything about hiding. Config.carries(), read by Client/Steps and Jobs.reach
	Maps = { Wendigo = 1.2, Bigfoot = 1.2 },
	-- The last jobs are an alarm (Brady, 29 Dec 2026: "extraction tasks should ... visually indicate that someone is trying to ring the bell or repair the truck"). It was heard on the whole map until 30 Dec 2026,
	-- 11:22 ET (Brady: "tone down how far u can hear exit task and make it 2 bars"): now as far as somebody runs with Bars whole sprints, 312 studs (Config.final, it goes along with the sprint in F2), whatever is in between.
	-- The work, a miss, its sign, the line on his screen and the bots all ask there. Final is only the mark by which a noise is known as one of a last job (View.ear)
	Final = 1000, Bars = 2,
	-- After: seconds of real work until he knows, so a quick tap fools nobody. Until then it carries like any other job. Stays: he sees the sign so long after the last hand let go.
	-- Forgets: so much of After is lost for each second nobody is at it: stopping and going on doesn't begin from nothing. Game/Kit (hands), Client/Cues
	Alarm = { After = 1.5, Stays = 5, Forgets = 0.25 },
	-- How loud, at the ear (rms of the loudest 0.3 s, method/sound-levels.md; the night is 0.03). Who listens decides (Brady, 29 Dec 2026: "if im the monster and im jsut barely in range to hear a
	-- task be completed i get the visual indicator and i hear it faintly, but if im right next it it i just hear it at like a medium volume ... they dont rlly need to hear it unless they are the one doing the task").
	-- The monster, for everything that has a sign: Near at the most, right beside it, and Edge where the sign ends. Wind: so much more in the worst of a gust or in the whiteout.
	-- Survivors, for work, misses, finished jobs and people climbing: Own beside it, gone Around studs away. The last jobs of a map ring as far as All.
	-- Edge was 0.06, and he hardly heard a difference (Brady, the same day at 14:41): now halfway sounds half as loud as beside it, and the end half as loud again. Wide: the far end of a map, for what
	-- the whole map hears. Call: how much of a call is left at the end of its range. Dip: so much of the wind goes away while a noise from far off plays.
	Level = { Near = 0.15, Edge = 0.026, Wide = 420, Call = 0.17, Dip = 0.5, Wind = 1.2, Own = 0.11, Around = 40, All = 200 },
	-- Feet of survivors, as survivors hear them (Brady, 29 Dec 2026: running "ESP those of the other players shouldnt be allat loud cuz rn its a bit loud and at the start theres js so much running noise").
	-- Volumes: one's own, the others', and how far those carry. Most: only the nearest so many of the others at a time. Before: Step 0.32, 0.6, 42. Creep 0.16, 0.35, 14. Run 0.45, 1, 90, and everybody at once.
	-- His own feet stay as they were (Client/Steps, Weight): they are a warning. He hears people run by the rule above.
	Feet = { Step = { 0.24, 0.25, 22 }, Creep = { 0.14, 0.2, 10 }, Run = { 0.28, 0.35, 28 }, Most = 2 },
	Charm = 130, -- somebody uses the thing against this monster. The word: its Short name
	Done = 330, -- a job is finished (Game/Anywhere). Until 29 Dec 2026 he saw that across the whole map and heard nothing
}
function Config.final() -- studs from which he hears the last jobs
	return Config.Survivor.Sprint * Config.Survivor.SprintSeconds * Config.Noise.Bars
end
function Config.carries() -- how many times further steps and ordinary jobs carry on tonight's map
	local state = game:GetService("ReplicatedStorage"):FindFirstChild("State")
	return state and Config.Noise.Maps[state:GetAttribute("Cryptid")] or 1
end
-- Whoever only hides and never works keeps everybody waiting (Brady, 30 Dec 2026, 11:22 ET: "there needs to be more of a penalty for players js hiding cuz everyone has to wait for them"). Game/Stall.
-- Both have to be true (Brady, 11:38 ET: "u should only be penalized for hiding if the monster hasn't seen u in the last 30s and u haven't done a task in the last minute", "they don't have to complete it
-- just try it"): After seconds without trying a task, and Unseen seconds out of his sight. Warn seconds before that one line says so ("Give them a 20s warning"), and nobody is given away without having had
-- all of them. Then he hears and sees roughly where they are (Rough studs beside it), again every Every seconds until they try one. On = 0: off. The same for everybody, also for the last one alive
Config.Stall = { On = 1, After = 60, Unseen = 30, Warn = 20, Every = 15, Rough = 24 }
-- Using one ability never makes the other one wait (Brady, 30 Dec 2026, 14:14 ET: "does using one ability start a cooldown for the other? if so scrap that"). Until then 8 seconds in between
-- How strong a monster is against how many, by survivors at the start (State "Survivors"), so it doesn't change when somebody dies. The same for every monster, 1 = the numbers
-- below (Brady, 29 Dec 2026: "with 2 survivors i win too fast as the monster", "without making it too hard for them with more ppl, make sure the scaling is fair").
-- After: times the seconds he is slow and can't strike after a hit, a kill and a blow into the air. Pace: times his speed.
-- Small: for those who are still too much for two, three and four (Config.Cryptids.<id>.Group = "Small"). Bot rounds of 29 Dec 2026: Bigfoot and the Wendigo caught both of
-- two every time and were fair against seven, the Skinwalker let three of four go.
-- Brady, 29 Dec 2026, 22:47 ET: "bring back the old speeds from whatever we had released at 5:30 they too slow now". So speeds and pauses are those of version 722 for everybody: only Bigfoot
-- and the Wendigo have Small. In 744 El Silbon and the Skinwalker had it too, and Krampus and the Yeti still milder ones (0.91 of the speed with two, up to 7 s slow after a hit).
-- Rest: times the wait after EVERY ability of every monster (Config.rest), the more survivors the shorter (Brady, the same message: "make their cooldowns get lower the more players there are").
Config.Group = {
	Small = { After = { 1.7, 1.7, 1.4, 1.1, 1, 0.94, 0.88 }, Pace = { 0.94, 0.94, 0.96, 0.985, 1, 1.01, 1.02 } },
	After = { 1.4, 1.4, 1.25, 1, 1, 0.94, 0.88 },
	Pace = { 0.96, 0.96, 0.975, 1, 1, 1.01, 1.02 },
	Rest = { 1.3, 1.3, 1.2, 1.1, 1, 0.9, 0.8 },
}
Config.Fastest = 18.5 -- no monster on its feet is ever faster, whatever adds up (gust, Hunger, the size of the group): a fresh sprint, 19.5, always gets away. Not for the Yeti under the snow and for leaps
function Config.group(what, survivors, id)
	local own = Config.Cryptids[id].Group
	local list = (own and Config.Group[own] or Config.Group)[what]
	return list[math.clamp(survivors or 5, 1, #list)]
end
-- How long his abilities rest, by survivors at the start: Cooldown is the wait with FIVE, Group.Rest does the rest. One list for all monsters, none has its own any more.
-- Server, button and case file all ask here.
function Config.rest(id, seconds, survivors)
	local list = Config.Group.Rest
	return seconds * list[math.clamp(survivors or 5, 1, #list)]
end

Config.Kill = {
	Seconds = 2, -- a teammate can still save the victim during this
	Cooldown = 4,
	MissCooldown = 1.6,
	MissSlow = 1.4, -- seconds a missed swing slows it down: the price of a long reach
	Travel = 0.85, -- a blow into the air never takes it further than so much of the way it would have walked in that time (Combat.spent)
}

-- Two hits: the first one hurts, the second one starts the kill.
Config.Hurt = {
	Boost = 8, -- extra speed right after the first hit
	BoostSeconds = 2.5,
	Stamina = 1, -- they have at least this much of a sprint left
	Slow = 2.5, -- seconds the monster is slowed down after it
	Rest = 3, -- seconds before it can hit again
	Slip = 3.5, -- so long whoever was hit can walk through the monster, and always until it can hit again (Game/Apart): nobody is held in a dead end until the second blow (Brady, 29 Dec 2026)
}

-- A second chance (Game/Second). On: 1, or 0 for the old rule, the second hit is the end. Seconds: how long the others have to find them. Hold: seconds to help
-- somebody up. Far: at least so far from the monster. Near: while he is this close the clock waits. Safe: seconds nothing can hit them after that
Config.Second = { On = 0, Seconds = 60, Hold = 3, Far = 130, Near = 35, Safe = 3 }

Config.Stun = {
	Range = 26,
	Seconds = 4.5,
	Tip = "Blinds it when it is close. Saves a friend it holds", -- the line on the screen while you have one (Client/Held)
	Breath = 0.5, -- whoever fires one gets so much of their breath back
	Immunity = 7, -- after a stun ends
	-- How many lie on the map, for 1 to 7 survivors. Brady, 29 Dec 2026, 14:43 ET: flares, the bandage and pull-downs, no more things of their own against each monster (Config.Charms.On).
	-- Until then there were 3 3 3 4 5 6 7 flares and as many as 3 3 3 3 3 3 4 of those: together the same as now, so that nobody has less to fight back with
	-- 29 Dec 2026, 18:24 ET: "Make flares a bit more prevalent tho like 7 flares for 2 survivors, and then add 2 more flares per survivor after that". 5, 6, 6, 7, 8, 9, 11 before.
	Flares = { 7, 7, 9, 11, 13, 15, 17 },
	Open = 3, -- a third of them lies about in the open, at least so many, the others are in chests and closets
	Gift = 3, -- up to so many survivors, each of them begins with a flare (28 Dec 2026: two of them lost every round of bots)
}

--[[ One thing per monster that it can't stand (Game/Charms). PerSurvivor, Least = how many are on the map. Rest: seconds after one has worked before the next can.
     Flinch: he starts back for so long. Wind: before a throw leaves the hand.
     Name on the screen, Short under the button, Model in CinemaKit and WorkKit, Icon in Shared/Art. Range in studs, Wide = how far off the middle still counts
     (1 = dead ahead, -1 = anywhere), Through = also behind walls. After = seconds from the key until it works. Seconds = how long. Pace = what is left of his speed.
     Still = he can't attack or use his ability. NoAbility = only the second. Throw = it lands on the ground and works Radius studs around. Hides = whoever stands in it can't be found.
     Bars = he can't walk through it at all (Game/Hearth).
     Lingers = in it he is almost blind, sees Sees studs, leaps only Leap times as far and can't dig, and all of it stays for so many seconds after he is out (29 Dec 2026).
     Folklore: El Silbon's whip and the Windigo's fire and hot fat are in the old stories. The bell, the camera and the smoke against these three are our own idea. ]]
Config.Charms = {
	On = 0, -- OFF since 29 Dec 2026 (Brady: "they don't do much more than the flare does"). 1 brings all of it back: things, buttons, chests. Its words in the lessons are in git before that day
	PerSurvivor = 0.5, Least = 3, Rest = 10, Flinch = 0.7, Wind = 0.25,
	Again = 4, -- a miss doesn't use it up: seconds until the next try (Brady, 28 Dec 2026)
	Krampus = {
		Name = "Hand bell", Short = "Bell", Model = "CharmBell", Icon = "HandBell", Range = 38, Wide = -1, Through = true, After = 0.3, Seconds = 5, Pace = 0.45, NoAbility = true,
		Tip = "Ring it when he is close. He can hardly walk or throw", Works = "He can't stand it. Run!", Hit = "The bell! Your legs won't carry you",
		Missed = "He was too far away",
	},
	Chupacabra = {
		Name = "Bucket of water", Short = "Water", Model = "CharmBucket", Icon = "Bucket", Range = 19, Wide = 0.5, After = 0.34, Seconds = 6, Pace = 0.5, NoAbility = true,
		Tip = "Throw the water over him. He can hardly run or leap", Works = "He can't stand water. Run!", Hit = "Water! Your legs won't carry you",
	},
	ElSilbon = {
		Name = "Whip", Short = "Whip", Model = "CharmWhip", Icon = "Whip", Range = 27, Wide = 0.1, After = 0.3, Seconds = 6, Pace = 0.4, Flinch = 1.1, Still = true,
		Tip = "Crack it at him. He can hardly walk, strike or count", Works = "He remembers the whip. Run!", Hit = "The whip! You can't lift the sack",
	},
	Wendigo = {
		-- before 26 Dec 2026: Name = "Pot of hot fat", Short = "Hot fat", Model = "CharmFat", Icon = "HotFat". Put these four back and it is a pot again
		Name = "Pine torch", Short = "Torch", Model = "CharmTorch", Icon = "Torch", Range = 28, Wide = 0.55, Throw = true, Radius = 8.5, Seconds = 9, Pace = 0.38, Bars = true,
		Tip = "Throw it in its way. It hates the fire", Works = "It hates the fire. Run!", Hit = "Fire! Go around it",
	},
	Yeti = {
		Name = "Burning juniper", Short = "Smoke", Model = "CharmSmoke", Icon = "Juniper", Range = 26, Wide = 0.55, Throw = true, Radius = 20, Seconds = 9, Pace = 0.45, Hides = true, Lingers = 3, Sees = 8, Leap = 0.35,
		Tip = "Throw it at him. In the smoke he is slow and almost blind", Works = "He can hardly see. Run!", Hit = "Smoke in your eyes! Get out of it",
	},
	Bigfoot = {
		Name = "Flash camera", Short = "Flash", Model = "CharmCamera", Icon = "Camera", Range = 34, Wide = 0.5, After = 0.35,
		Shots = 3, Seconds = 2.6, Pace = 0.7, Rest = 5, Flinch = 0, Flash = 0.85, Blind = 1.3, -- three weak ones in one camera (Brady, 26 Dec 2026). Flash = how white his screen goes, Blind = seconds in which he hits nobody
		Tip = "Take his picture. The flash blinds him", Works = "Got him! Now run", Hit = "The flash! You can't see",
	},
	Mothman = { -- Draws: a dive within so many studs of it goes to the lamp, and his eyes turn to it
		Name = "Storm lamp", Short = "Lamp", Model = "CharmLamp", Icon = "StormLamp", Range = 30, Wide = 0.55, Throw = true, Radius = 20, Seconds = 9, Pace = 0.45, Draws = 38,
		Tip = "Throw it away from you. He has to go to the light", Works = "He can't leave the light alone. Run!", Hit = "The light! You can't look away",
	},
	Double = { -- salt over the doorsill keeps out what isn't a neighbour: an old belief of these mountains. It does nothing to a friend, so it is also a test
		Name = "Bag of salt", Short = "Salt", Model = "CharmSalt", Icon = "Salt", Range = 26, Wide = 0.55, Throw = true, Radius = 9, Seconds = 9, Pace = 0.4,
		Tip = "Throw it in its way, or at a friend you don't trust", Works = "It can't stand the salt. Run!", Hit = "Salt! It burns. Go around it",
	},
}

-- How far to each side the cold goes, so far ahead of him
function Config.chillWide(far)
	local A = Config.Cryptids.ElSilbon.Second
	return A.Wide[1] + (A.Wide[2] - A.Wide[1]) * math.clamp(far / A.Range, 0, 1)
end

-- How far ahead it goes there. side: 0 in the middle, -1 and 1 at the edges. The end is round: Range in the middle, Round studs less at the edges (Brady, 30 Dec 2026, 20:33 ET: "shorter on the
-- edges like any spread ability in a video game, so the end is a curve")
function Config.chillFar(side)
	local A = Config.Cryptids.ElSilbon.Second
	return A.Range - A.Round * (1 - math.sqrt(math.max(0, 1 - side * side)))
end

-- El Silbón's cold: from is where he whistled, ahead the flat way he looked. Returns how far along that line a place is, and whether it lies in the cold's way
function Config.chill(from, ahead, at)
	local off = (at - from) * Vector3.new(1, 0, 1)
	local along = off:Dot(ahead)
	local side = (off - ahead * along).Magnitude / Config.chillWide(along)
	return along, along > 0 and side <= 1 and along <= Config.chillFar(side)
end

function Config.charm(id) -- what tonight's monster can't stand, nil as long as that is off
	return Config.Charms.On > 0 and Config.Charms[id or ""] or nil
end

-- What a survivor can bring down behind them (Game/Topples, Client/Topples, Client/Pulls). THE SWITCH: On = 0 (F2 > Balance too, from the next round on): nothing can be pulled down, nothing of it stands on the map, dead trees are only trees, and the lessons don't speak of it. Falls: seconds a tree takes, and
-- everything smaller. Half: from this part of the fall on it stops blows and hits him, Catch: until so long after it landed, Shut: and so long no blow goes over it.
-- Stun: seconds; it shares Config.Stun.Immunity with the flare. Smash: so long he stands there until it is gone for good, by monster (Brady, 29 Dec 2026: before that a
-- fallen tree closed the way for him for the rest of the night), After: and so long until he can strike.
-- Tap: one tap counts from so many studs ahead of it to so many behind; Wait: seconds until it is forgotten; Reach: how near they pass it.
-- Light: it lights up for somebody who runs towards it, so many SECONDS ahead (Brady, 29 Dec 2026: "highlighted when ur running towards them and have sum time to plan")
Config.Topples = {
	On = 0, -- nothing falls until the next update (Brady, 29 Dec 2026, 15:12 ET: "we can do pull downs in the next update but if we do that remove the pushing over trees thats in the game rn. And make sure
	-- its not in the tutorial"). 0.5 = only the dead trees, 1 = everything
	Falls = { 0.7, 0.5 }, Half = 0.45, Catch = 0.5, Shut = 0.9, Stun = 2.5, Smash = { 2.4, Bigfoot = 1.3 }, After = 0.35,
	Stand = { 3.4, Bigfoot = 3.6, Yeti = 3.4, Krampus = 3.6, Wendigo = 3.8, Double = 3, ElSilbon = 5 }, -- from its near side to his middle while he smashes it: where the blow of his Smash (art/source/*/moves.py) comes down
	Tap = { Before = 17, After = 10, Side = 11, Wait = 1.3, Reach = 14 }, Light = { Seconds = 2.7, Many = 3, Calm = 9 },
	Words = { Tree = "Dead tree", Shelf = "Shelf", Cart = "Cart", Boards = "Boards", Crates = "Crates", Sledge = "Sledge", Logs = "Log stack", Hay = "Haystack" },
}

-- What somebody carries (Shared/Pack): two places, any mix of flares (Q) and bandages (R) (Brady, 29 Dec 2026, 14:17 ET). Each kind has its own key, so there is nothing to choose.
-- Here: the bandage (Game/Helpers, Client/Helpers). Many: bandages in the chests, for 1 to 7 survivors.
-- Tip is the line on the screen for as long as somebody has it (Client/Held). Heard: from how far he hears it (times Config.Noise.Ear).
-- Strings = 0: the string of cans is built and tested, but waits for a later update. Extra: strings in the chests for everybody and so many more.
Config.Helpers = {
	On = 1, Many = { 1, 2, 2, 3, 4, 4, 5 }, Strings = 0, Extra = 0,
	Bandage = { Name = "Bandage", Short = "Bandage", Icon = "Bandage", Alone = 10, Friend = 5, Near = 6.5, Every = 1.6, Heard = 60,
		Tip = "Heals you if you stand still. Twice as fast on a friend", Idle = "For when you are hit, or for a hurt friend" },
	Cans = { Name = "String of cans", Short = "Cans", Icon = "Cans", Tie = 3, Apart = 14, Far = 16, Heard = 40, Shows = 4, Stumble = 1, Pace = 0.3, Still = 15, -- Still: from here he hears it stir, if he stands or walks quietly
		Tip = "Tie it here. When he walks in, all of you see him", Where = "Stand in a door or between two trees, then tie it" },
}
Config.Packed = { Flare = true, [Config.Helpers.Bandage.Name] = true, [Config.Helpers.Cans.Name] = true } -- what goes into one of the two places, not into the hands
-- What stands on the screen for a thing in the hands (Client/Held), by its name
Config.Carries = {
	Bone = "Bring it to the grave", ["Blue paint"] = "Paint a door with it, so that it stays out", Dynamite = "Bring it to the tunnel", Present = "Put it in the boots by a door",
	Firewood = "Put it on the fire", Fuse = "Put it into the box", ["Fuel can"] = "Fill the tank with it", ["Gas can"] = "Fill the tank with it", ["Oil can"] = "Pour it where it is needed",
	["Windmill part"] = "Build it into the windmill", ["Signal part"] = "Build it into the signal", Battery = "It belongs in the truck", Wheel = "It belongs on the truck", ["Fan belt"] = "It belongs in the truck",
	Radiator = "It belongs in the truck", ["Spark plugs"] = "They belong in the truck", Headlight = "It belongs on the truck",
}

-- The last survivor (Game/Last): Seconds are left at the most, Least at the least. Hands: their work goes so many times as fast.
-- Burst: how long they are faster at the start. Task: with much left to do they get more than Seconds, so long for each task that is still open, and Way once for the way out
-- (28 Dec 2026: with 8 tasks for two, one who was alone after 80 seconds had 5 to go and ran out of time with everything done but the way out)
Config.Last = { Seconds = 240, Task = 75, Way = 140, Least = 150, Hands = 1.2, Burst = 3 }

-- The time limit (Game/Clock). Try: at least so many seconds for the last part: a final job takes one ordinary player 45 to 75 s (Config.Tasks.Escape), and somebody has to get there.
-- Out: so long may whoever is getting away at zero still take: the longest final job, so nobody who has just begun it runs out (60 until 29 Dec 2026, when each of them took 60). Tell: what everybody hears, and with how many seconds left
Config.Clock = { Try = 150, Out = 75, Tell = { { 60, "One minute is left. Then the monster wins" }, { 10, "Ten seconds are left" } } }

-- A chase: it sees somebody closer than Near. It has lost them when nothing was to be seen of them for Lose seconds. Then its
-- senses can't find them for Quiet seconds, and their breath comes back twice as fast.
Config.Chase = { Near = 60, Lose = 2.5, Quiet = 8 }
-- In fog, rain and storm every monster sees More times as far as a survivor in the same weather, and never clearly through it (Brady, 27 Dec 2026: "they
-- just see around 33% BETTER than players"). One number for all of them and for every weather (Client/Night).
-- 29 Dec 2026 (Brady: "let players see lsightly better in the night ... make monsters see slightly worse", "i can see someone acrsos the map and they cant see u at all"):
-- More was 1.33. Eyes: so much of what the night of a map gives a monster (Client/Night, eyes) is left, Glow: of the light it carries that nobody else sees.
-- People whose lamp is off, once their eyes are used to it: Dark = how much the picture opens, Moon = moon and sky times, Near = light around them, Soft = less contrast, and
-- Shape = a little moonlight on the monster. Far: from the first number on a monster sees somebody only darkly, at the second not at all; people see its shape as far. Lit: with a
-- lamp that burns they are seen so many times as far (Client/Far)
Config.Sight = { More = 1.2, Eyes = 0.4, Glow = 0.6, Dark = 0.25, Moon = 1.6, Near = 0.35, Soft = 0.09, Shape = 1.1, Far = { 60, 105 }, Lit = 1.6, Torch = 1.4, Lift = { Light = 1, Far = { 45, 75 } }, Around = { Monster = 1, Survivor = 0.7, Air = 1.8, Light = 2.6, Soft = 0.03 } } -- Torch: so many times further survivors see while their flashlight is on (Brady, 28 Dec 2026: "flashlights should be more useful", "enhancing how far u can see in foggy conditions"). The monster sees the light

Config.Cancel = 3 -- seconds until the next try, when a monster cancels an ability that can be cancelled (Game/Combat says which). It never costs the full wait

-- Who becomes the monster (Brady, 26 Dec 2026): tickets, and Monster Boosts that stack. Rules: Game/Chance. Tested with tools/odds_sim.luau.
-- Somebody who has not finished a round yet (level 1, nothing on the bar): the lobby shows them one thing at a time (Brady, 29 Dec 2026: "simple onboarding").
-- Offers: true = the boosts and "Pick your monster" stand beside the chance from the first second. false = from the first finished round on. The shop is open either way
Config.Fresh = { Offers = false }

Config.Odds = {
	Sure = 15, -- after so many full rounds without a turn they are next. Lower, and passes would fill every round with sure turns
	Cap = 0.6, -- bought tickets lift nobody above this chance. 0.4 until 28 Dec 2026: the fourth boost would have done next to nothing
	-- The four boosts, bought in this order. Each makes the tickets so many times as many, and they stack: 7.5 times with all four. After
	-- a turn as the monster all are gone (Brady, 28 Dec 2026). Least: one that would lift the chance by less than this can't be bought.
	-- Id 0: not made on the dashboard yet, so it is offered in Studio only
	Ladder = {
		{ Id = 3754230382, Price = 5, Times = 1.25, Least = 0.01 },
		{ Id = 3754230713, Price = 15, Times = 1.5, Least = 0.02 },
		{ Id = 3754230820, Price = 39, Times = 2, Least = 0.04 },
		{ Id = 3754230931, Price = 99, Times = 2, Least = 0.05 },
	},
	-- Members of the game's group have so many times the tickets, for as long as they are in it. Free, on top of the boosts, under the same Cap
	-- (Brady, 28 Dec 2026: "if u join the group u get an odds of being the monster boost, and it 1.5x ur tickets")
	Group = { Id = 965559933, Times = 1.5, Look = 60 }, -- Look: seconds between two looks at who is a member
	Turn = 30, -- seconds of hunting until a turn counts as used
	Walk = 40, -- studs somebody has to walk in a round for it to count: not for whoever only stands there
	Escapes = 3, -- rounds survived for the first boost free, if they hold none
	Selling = true, -- the two things below are offered in the lobby (on sale since 27 Dec 2026, Brady said yes). false hides both buttons
	Boost = 3752773449, -- the old developer product "Boost Odds" (29). Not offered any more, but a purchase that comes in late still counts
	-- The pass "2x Odds" (2133730767) counts no longer: Brady took it away on 28 Dec 2026 and nobody had bought it. But Roblox says "owned" for whoever made the game, so
	-- Brady's own chance was doubled in every lobby, with a "2x Odds" over the head ("idk why my odds r so high", 29 Dec). 0 = there is none
	Pass = 0,
	StudioPrice = { Pass = 399 }, -- only for trying it out in Studio, like Price above. Players see the price from the dashboard
}

-- Which monster you are when you are the monster (Brady, 26 Dec 2026: "a pass that lets you pick who you play as every time ur the monster"). Rules: Game/Choice.
Config.Choice = {
	Selling = true, -- offered in the odds menu and in the shop (Brady's yes, 29 Dec 2026). While the pass is off sale on the Creator Dashboard players see nothing of it
	Pass = 2134501775, -- the pass "Pick your monster", made 29 Dec 2026, off sale
	StudioPrice = 299, -- only for trying it out in Studio. Players see the price from the dashboard
	Paid = {}, -- monsters with a pass of their own, never in the normal roll: { Id = "JerseyDevil", Pass = 0, StudioPrice = 599 }. plan/PAID-MONSTER.md
}

-- A second monster for one round (Brady, 26 Dec 2026: 299 Robux, a copy of the mission's monster, the buyer picks who plays it). Rules: Game/Pack.
-- The survivors have less to do then, and nothing on the screen says so (Brady). How much less was measured with bots: plan/ROBUX-ITEMS.md.
Config.Pack = {
	Work = 0.65, -- part of the usual number of tasks
	Spare = 3, -- seconds after a hit in which neither of the two can hit the same person again
	Wait = 1.3, -- their abilities take so much longer
	Bots = 1, -- only for tests: 1 = two bots share the people out, -1 = both go for the same one
	Least = 6, Friends = 4, -- so many people have to be on the server. Friends: on a private server
	Answer = 20, -- seconds the picked one has to say yes
	Alone = { "Double", "Mothman", "Chupacabra" }, -- their missions only work with one of them. Never drawn for a round with two
	No = 2, -- after so many times no the same buyer can't ask them again
	Selling = false, -- true: offered in the lobby. Only with Brady's yes, and it has to be on sale on the Creator Dashboard too
	Product = 3755025911, -- the developer product "Second monster" (299), off sale
	StudioPrice = 299, -- only for trying it out in Studio. Players see the price from the dashboard
}

-- What a round pays (Game/Pay does the sum, Game/Purse writes it down, plan/REWARDS.md says why). One number for everything: what you earn also
-- fills your level, and spending never takes a level away. The looks and their prices are in Shared/Looks.
Config.Pay = {
	Money = "Evidence", -- what it is called everywhere
	Part = 20, -- for really playing, won or lost, caught early or not
	Win = 20, -- on top for everybody on the side that won, if they did anything for it
	Job = 20, Jobs = 5, -- each finished job, up to so many. Two people on one job share it
	Rescue = 15, Rescues = 3,
	Held = 5, Holds = 3, -- got away from a chase of Chase seconds, or stopped the monster with a flare or a charm
	Chase = 8,
	Away = 25, -- out of there alive
	Caught = 42, -- the monster's pot for everybody it catches, shared out over the survivors there were at the start
	Hits = 18, -- and for everybody it hits once
	Short = 90, -- seconds: a hunt that ends sooner pays nothing for winning or getting away
	Walk = 40, -- studs somebody has to move to have played at all
	Full = 3, -- real players a round needs to pay in full, private servers too: friends who only play together lose nothing. With fewer: Half
	Half = 0.5,
	Minute = 15, -- at most so much for every minute of the hunt, for each person. Otherwise friends who let themselves be caught earn three times as much as anybody else
	Listed = 180, -- seconds a hunt has to last to count for the lists on the wall. Small groups and private servers count too (Brady, 26 Dec 2026)
	First = 10, Step = 30, Most = 300, -- levels: the first comes with the first round, then 60, 90, 120 ... never more than Most
	Level = 25, -- what every new level pays
	Rows = 5, -- names in each list on the wall
}

Config.Order = { "Chupacabra", "Mothman", "Bigfoot", "Yeti", "ElSilbon", "Wendigo", "Krampus", "Double" }
-- Put away for now (Brady, 26 Dec 2026: "it seems like more work than its worth"). Nothing a player sees names it any more. Its body, map,
-- film and code all stay: to bring it back, add it to Order and Ready. See archive/loch-ness.md.
Config.Archived = { "LochNess" }

-- The ones a normal round can roll. The others still have their old bodies and missions: they are sealed bays in the
-- roll, and only the F2 menu starts them. Add a name here when its monster is finished.
-- Bigfoot was out for one evening (29 Dec 2026): in a test copy Studio stood still for one to two minutes after his map was taken away. In the shared place it never did, 6 of 6 rounds.
Config.Ready = { "Bigfoot", "ElSilbon", "Wendigo", "Krampus", "Double", "Yeti" } -- the Yeti is back with his new mission (27 Dec 2026)
-- For a playtest of only a few (Brady, 27 Dec 2026: "making as many fully max quality playable missions as u can for us to test"). OnlyPlaytest = true
-- draws nobody else, for everybody; the others are sealed bays in the roll. The F2 menu has the same for one server: "Only the playtest ones".
Config.Playtest = { "Wendigo", "ElSilbon" }
Config.OnlyPlaytest = false -- all of Ready since the evening of 28 Dec 2026 (Brady's playtest at 21:00; before that only the two)
-- Hunt while you wait (Game/Hunt, plan/BOT-HUNT.md). Monsters: whose maps have a piece for it. As: speeds and waits as against so many survivors. Next: seconds until the next survivor is out there.
-- Sides, Monsters: what may be chosen. "Survivor" and the other monsters (Wendigo, Krampus, Yeti, Bigfoot) are written but not tested: put them in once they are. Tell: so many seconds before a round is drawn they are told that it starts. Pay: Evidence for each catch, escape or piece of work, Most: in one visit, so nobody hunts bots instead of playing. Back: so many seconds before a round is drawn everybody is back in the hall,
-- Least: with fewer left none begins. Skill: how good the bot is at first, at the most, and more after each success (0 to 1). Brady, 30 Dec 2026: "a fun sandbox .. not frustrating or too difficult"
-- School: the survivor's tutorial (Game/School). false: nobody is offered it, F2 in Studio still starts it. On since 30 Dec 2026, 18:50 ET: played from the hiding place to the way out with a player's controls
Config.HuntWait = { School = true, Sides = { "Cryptid" }, Monsters = { "ElSilbon" }, As = 4, Next = 3, Pay = 5, Most = 50, Tell = 12, Back = 3, Least = 20, Skill = { 0.1, 0.55, 0.06 } }

function Config.pool(here) -- here = the F2 menu's choice on this server
	return (Config.OnlyPlaytest or here) and #Config.Playtest > 0 and Config.Playtest or Config.Ready
end

Config.Cryptids = {
	Chupacabra = {
		Name = "Chupacabra",
		Place = "Pozo Seco, Mexico",
		Year = 1940,
		Speed = 17.5,
		Miss = { Cooldown = 1.1, Slow = 0.9 }, -- quick bites: the shortest reach of all, and the shortest rest after one that went wrong
		Winded = { After = 12, Speed = 12, Seconds = 4, Kill = 6 },
		Scale = 1.3,
		Reach = 7.5, -- how far away somebody who runs from it may be when it strikes (Shared/Swings)
		Wide = 2.6, -- how wide a gap it needs
		Camera = { Back = 12.5, Up = 1.4 },
		-- Three leaps (Shared/Hop). Windup: seconds until the first. Air: how long one lasts, and so how high it goes (0.6 = 8.8 studs). Speed: studs a second over the ground.
		-- Pause: seconds on the ground between two. Land: seconds after the last until he can bite and walk
		Ability = { Name = "Leaps", Cooldown = 18, Windup = 0.5, Leaps = 3, Air = 0.6, Speed = 40, Pause = 0.22, Land = 0.5, Tip = "Three leaps, each where you look. You can't bite until the last one is over" },
		Trail = 14, -- seconds he smells where somebody hurt has walked (Client/Senses)
		Sense = "You smell where somebody hurt has walked. You never go into water, and never over it.",
		Case = "No rain for a year. Something comes at night, but it won't cross water.",
		Win = "The water ran all night. Nothing came over it.",
		Lose = "The ditches stayed dry, and nobody was left to open them.",
		Film = 0, -- no film yet: only the title is shown
	},
	Mothman = {
		Name = "Mothman",
		Place = "Mercer Landing, West Virginia",
		Year = 1966,
		Speed = 16, -- on foot he is one of the slowest, and his arm is short: he hunts from the air
		Miss = { Cooldown = 1.4, Slow = 1.2 },
		Winded = { After = 12, Speed = 12, Seconds = 4, Kill = 6 },
		Scale = 1,
		Reach = 8.5,
		Wide = 2,
		Camera = { Back = 15, Up = 2 },
		-- Windup: seconds until he leaves the ground. Seconds: how long he stays up. High: studs over whatever is below him. Air, Climb, Sink: studs a second ahead, up and down.
		-- Range: how far away, over the ground, he can pick somebody. Lock: as with Krampus. Track: seconds the circle follows them. Fall: and then it stands still,
		-- until he lands in it: somebody who stands still and then runs is just out of it, somebody who walks is not. Radius: how close to its middle he gets them. Miss, Land: seconds he can't move after nobody or somebody was hit
		Ability = { Name = "Dive", Cooldown = 20, Windup = 0.45, Seconds = 7, High = 25, Air = 25, Climb = 30, Sink = 17, Range = 62, Lock = 15, Track = 1.1, Fall = 0.8, Radius = 4, Miss = 2.2, Land = 1,
			Tip = "Rise, look at somebody who has no roof over them, and press again to come down on them" },
		Sense = "You see every light under the open sky. Walls and roofs hide it, and you don't go into water.",
		Case = "The power is out, the river is barred, and by midnight the bridges fall.",
		Win = "The bridges fell at midnight. There was no one on them.",
		Lose = "The bridges fell at midnight. Nobody had come over.",
		Film = 0, -- no film yet: only the title is shown
	},
	Bigfoot = {
		Name = "Bigfoot",
		Called = "Bigfoot",
		Place = "Widow Fork, California",
		Year = 1958,
		-- One steady speed for each monster, and not the same for all (Brady, 28 Dec 2026: a kit that is too strong may be paid for with speed). 17 is the middle: 2.5 slower
		-- than somebody who sprints, 3.5 faster than somebody out of breath. From 10 studs behind over open ground he has them after 17 seconds at 17 and after 20 at 16.4.
		-- 17 until then: his slam stops everybody near him, and of 28 bots in rounds of four one got away, of 14 in rounds of seven six
		-- NOW, all six (Brady, 30 Dec 2026, 02:02 ET: "every monster to have an average speed of el silbon speed. So any mosnter without a movement or speed boosting ability gets el silbon
		-- speed, and any mosnter with a speed boosting speed weight the speed boosted speed 20% and their normal speed 80% and average them and it should equal el silbon current speed". 02:04 ET: "lower el silbon speed slightly and then do the same with the averages"):
		--   El Silbon, Krampus, Bigfoot 16.4   nothing that makes them faster
		--   Wendigo    16    0.8 x 16 + 0.2 x 18 with Hunger. A gust comes on top, Config.Fastest holds it at 18.5
		--   Yeti       15.75 by the rule 15.3 (0.8 x 15.3 + 0.2 x 21 under the snow). Brady, 02:07 ET: "lowk yeti can be a bit faster cuz his burrowing doesnt work everywhere so bump him to 15.75"
		--   Skinwalker 15.9  Claude's reading: its lunge is half a second, 20 % of 44 would leave 9.5. Over the 22 s it rests it brings 0.4 to 0.6 a second (tools/rest_test.py)
		-- Change El Silbon's or an ability's speed, and these want working out again. What follows is how they were until then.
		-- All six side by side, 29 Dec 2026 (Brady: "i think yeti is too fast considering he has a movement ability and a tracking passive plus a trracking ability",
		-- "the skin walker shouldnt be so dam fast since he has his lunge"): whoever has more to catch or to find people with walks slower.
		--   El Silbon 16.7  counts through walls, a whistle that slows for 3 s. Nothing that carries him to anybody
		--   Wendigo   16.2  voices, gusts (up to 1.2 more), and Hunger: 2 faster for 8 s. Never more than Config.Fastest, 18.5
		--   Krampus   16.2  the chain from 34 studs, the list
		--   Bigfoot   15.8  the slam stops everybody near him, hears runners
		--   Yeti      15.3  footprints all the time, Whiteout, a dive at 21, the longest leap
		--   Skinwalker 15.1 the lunge: 22 studs every 18 to 30 s, and nobody knows its face
		-- Since 14:54 ET (Brady: "just drop the guys with movement abilities slightly and drop the guys with slow abilities a bit less than the movement abilities but do only slight drops",
		-- "Make Bigfoot faster than yeti make him about 15.8 since he only has a short range slow while yeti can speed himself up", "Burrow is a bit fast drop that to 21").
		-- 16.4 until then
		Speed = 16.4, -- 30 Dec 2026, see above. 15.8 until then: Brady's number, 29 Dec 2026, 14:54 ET. 16.2 until 12:40 (nobody of two and of four got away from him in six bot rounds), then 15.4. Too strong again: the slam first, not his speed
		Group = "Small", -- Config.Group
		Miss = { Cooldown = 1.9, Slow = 1.7 }, -- a blow into the air: seconds until the next, seconds he walks slowly. Without it: Config.Kill
		Scale = 1,
		Reach = 11.5,
		Wide = 2.2,
		Camera = { Back = 15, Up = 2.2 },
		-- His ability for catching people. Windup: seconds until the fists land. Wave: studs a second along the ground, from his fists. Wide, High: how big a thing has to
		-- be to stop it: whatever one has to climb over does (Brady, 29 Dec 2026: "blocked by any vaulting height prop or object that fully covers the players body"; 2.5 and 4 until then,
		-- so logs, crates and rocks let it through). Slow: seconds they can't run. Somebody 20 studs away has Windup + 20 / Wave = 1.1 s: enough for 10 studs to a trunk at a sprint (0.35 s to
		-- see it, 0.62 s to get behind it), not at a walk. Whoever starts within 30 studs can't run out of Range (Brady, 26 Dec). Somebody 20 away in the open is 8 away after it
		Ability = { Name = "Ground slam", Cooldown = 28, Tip = "Nobody near you can run for a while. Anything solid stops it", Windup = 0.8, Wave = 65, Range = 56, Wide = 2, High = 1.6, Slow = 4.5 },
		-- He tracks people (Game/Scent, Client/Scent). Brady, 29 Dec 2026: "he finds like markers/footprints left by people that stay for quite a while, and when he finds them, he can use
		-- scent on them to get a trail leading to that person following the path they took". Always: two prints together here and there (Gap), from Near studs on. The key, on a print he looks at:
		-- that person's whole way from there. Windup: seconds he sniffs. Seconds: how long he sees the way. Trail: how old prints get. Trail and Near by survivors at the start: with one or two
		-- on a large map he would only search. Hide: the last studs before somebody who hides stay empty, 0 = they don't. Creep, Water: do people leave prints while they creep, and in water?
		-- false = that is how they shake him off. Step: studs between two prints. Lights: along one way at most, the rest as it grows. Nothing: the wait if the way was empty.
		-- Gap (Brady, the same day at 14:31: "his scent ability is broken cuz he sees like every other foot print of ppl so he can js follow those to see the path they took, make the footprints he
		-- can see more sparse so that he cant track someone unless he uses scent"): two prints together, and then none of theirs for Near and by chance 25 to 80 studs more along their way. And no
		-- two pairs, whoever left them, lie closer to each other than Near + Clear: from one he never sees the next. Until then a pair stood every 18 studs
		-- Heard: studs, his sniffing. Cooldown was 32 while it showed everybody on the whole map
		-- Colors: one for each survivor, for the whole round. Far apart for every kind of colour blindness too (worked out: at least 31 in Lab, where 10 is already plain to see): blue, orange, white, pink, yellow, cyan, green
		Second = { Name = "Scent", Icon = "Boots", Cooldown = 20, Tip = "Look at a footprint and sniff: that person's way lights up, all the way to where they are now", Windup = 0.8, Seconds = 8,
			Trail = { 90, 90, 80, 70, 60 }, Near = { 55, 55, 50, 45, 40 }, Gap = { 25, 80 }, Clear = 8, Lights = 80, Hide = 24, Creep = false, Water = false, Step = 3, Nothing = 6, Heard = 100, Colors = {
			Color3.fromRGB(108, 117, 255), Color3.fromRGB(224, 90, 22), Color3.fromRGB(255, 255, 255), Color3.fromRGB(200, 99, 153), Color3.fromRGB(250, 202, 1), Color3.fromRGB(0, 208, 251),
			Color3.fromRGB(150, 186, 119) } },
		Sense = "You hear anyone who runs, and any engine.",
		Case = "Something has dammed the creek, and the road is under water. One truck still stands in the yard.",
		Win = "By morning the creek ran free. Nobody ever went back for the tools.",
		Lose = "The road crew found the camp empty in the spring.",
		Film = 37, -- Cinema/Films/Bigfoot: the print, the drum, the flood, both jobs, both ways out, and him
		Falls = { { 17.4, 1, 1.9 }, { 27.85, 0, 0.3 }, { 28.7, 2, 3 } }, -- when the water moves in the film: { its second, how much is gone by then 0-1, how long it takes }. 2: lower than in the round, or the driver walked out of the water and still stood in it. Game/Round, Game/Flood.sink
		Closing = 7, -- Client/Closings/Bigfoot
		Call = "BigfootBeat", -- what you hear when the roll lands on it. Without it: its roar
	},
	Yeti = {
		Name = "Yeti",
		Place = "Khangri Pass, Nepal",
		Year = 1951,
		-- 17.6 until 28 Dec 2026, from the days when he ran out of breath. Whiteout, burrow and the longest leap on top of that: nobody of eight bots got away in three whole rounds of 2 and 4
		Speed = 15.75, -- see Bigfoot's. 15.3 until 30 Dec 2026, 16.6, then 15.6 until 29 Dec, see Bigfoot's
		Miss = { Cooldown = 2.4, Slow = 2.2 }, -- he lies in the snow. Long enough that throwing himself on and on is slower than walking (Brady, 28 Dec 2026)
		Scale = 1,
		Reach = 16, -- he throws himself at you. A step to the side, late, and he slides past
		Wide = 2.4,
		Camera = { Back = 15.5, Up = 2 },
		-- Only survivors see less in it since 29 Dec 2026 (Brady: "decrease whiteout visibility for players"). Blinds: the air lets them see so many times as far as before, 0.5 is as
		-- thick as it gets. Snow: how hard it blows in their faces, 1 = the Wendigo's storm. Measured together: the Yeti to about 22 studs (40), a person to 27 (45).
		-- Sees: he sees so many times as far as they did before
		Ability = { Name = "Whiteout", Cooldown = 28, Blinds = 0.8, Snow = 1, Sees = 2.2, Tip = "Breathe in, roar, and blind the climbers with a wall of snow" },
		-- Sees: so many times further than the climbers in his own storm. With 1.33 like everywhere it blinded him nearly as much as them
		-- Game/Burrow. Paws: until then he can take it back. Dive: seconds until he is under. Speed and Seconds: all in all no faster than walking there
		-- (0.86 + 5 + 0.45 seconds for 112 studs, on foot 111). Swell, Creep: so long before he bursts out the mound swells, and so fast he goes then. Near, Slow: whoever stands that close when he bursts out. Rest: until he can grab
		Second = { Name = "Snow Burrow", Short = "Burrow", Icon = "Burrow", Cooldown = 26, Paws = 0.5, Dive = 0.86, Speed = 21, Seconds = 5, Least = 0.5, Swell = 0.3, Creep = 12, Near = 9, Slow = 0.9, Stand = 0.45, Rest = 1, Tip = "Dive under the snow and burst out beside somebody" },
		Downhill = { Steep = 0.17, Pace = 0.85, Stay = 0.7 }, -- his weak side, from the old stories: run downhill and his long hair falls over his eyes. Steep = studs down for each stud ahead (0.17 = 10 degrees). Stay: seconds it takes him to shake it off
		Sense = "You can follow fresh footprints in the snow. Downhill your hair falls over your eyes.",
		Case = "The tunnels are packed with dynamite, but the slides tore the wires.",
		Win = "They blew the tunnel and didn't look back.",
		Lose = "The dynamite is still in the rock. Nobody went back for it.",
		Film = 47, -- Cinema/Films/Yeti: 9 + 10.8 + 5.2 + 10 + 12
		Closing = 7, -- Client/Closings/Yeti
	},
}

-- El Silbón. Speed, reach and ability are a first guess from plan/our-four, quindejason's to set.
Config.Cryptids.ElSilbon = {
	Name = "El Silbón",
	Called = "El Silbón", -- how he is called in a sentence. Without it: "The " and the name
	Place = "Caño Callado, Venezuela",
	Year = 1974,
	Speed = 16.4, -- 16.7 until 30 Dec 2026 (Brady, 02:04 ET: "lower el silbon speed slightly"), and the measure for all the others, see Bigfoot's. 16.5 until 28 Dec 2026: with bots six and seven of seven got away from him. 17 until 29 Dec, see Bigfoot's
	-- Until 28 Dec 2026 he ran out of breath in a long chase (Winded). Brady: one steady speed for every monster
	Scale = 1,
	Reach = 11.5, -- he throws himself after his long arm (Brady, 26 Dec: it was too short)
	-- Everybody in the sack makes the swing wider, at the same speed (Brady, 29 Dec 2026: "dont make his sack slower as he gains bodies, just make his swing wider cuz
	-- making it slower makes it worse"; from 26 to 29 Dec it got slower and longer). An empty sack sweeps 126 degrees, every body adds 10, and from five on it is 176: half a circle in front of him.
	-- So stepping aside stops working, sprinting straight away goes on working: while it winds up a fresh sprint gains 19.5 - 0.6 * 17 = 9.3 studs a second on him, whatever is in it.
	-- Wider: how much of the sweep each of them adds. Most: after so many it stays as it is
	Sack = { Wider = 0.08, Most = 5 },
	Wide = 1.8,
	Camera = { Back = 15, Up = 2.2 },
	-- One against seven has to be everywhere: seven got away from him with two hits in 227 seconds, three of four in 375 (bots, 28 Dec 2026). So he counts often
	Ability = { Name = "Count", Cooldown = 13, Pace = 0.35, -- Pace: how much of his speed is left while he counts
		Tip = "Count your bones. Whoever moves while you count is marked, through every wall. Press again to stop" },
	-- The one that helps him catch somebody (Game/Chill). Windup: seconds he whistles, at Pace of his speed. Wave: studs a second the cold runs. Slow: seconds at 55 %.
	-- Range: how far the cold runs, straight ahead of him. Wide: how far to either side of that line it reaches, right in front of him and at the end of it (Config.chill).
	-- Brady, 30 Dec 2026, 01:55 ET: "Increase the range of el silbon slow ability but make it less wide ... a skinner area but longer range so they have to aim it but its not better to js attack".
	-- Until then it ran 38 studs all around him. Somebody who sprints straight away is reached from 47 studs, somebody who runs across at 30 studs has moved 10 when it gets there: he has to aim ahead of them.
	-- Brady, 30 Dec 2026, 18:40 ET, a nerf: 1.75 times the 38 of before, "a slight cone ... about 1.25 the start width at the end", and solid things stop the part they stand in front of (Game/Chill).
	-- Brady, 30 Dec 2026, 20:28 and 20:33 ET: "2.5x silbon normal attack range and have it expand by 1.3x from the starting width": 2.5 times Reach (11.5), 6 studs wide and then 7.8, with a round end (chillFar).
	-- Worked out: somebody at a full sprint gains 7 studs while he whistles and loses 17 after it, so it brings him 10 studs closer. Behind something solid nothing happens.
	Second = { Name = "Chilling Whistle", Short = "Whistle", Icon = "Call", Cooldown = 22, Windup = 0.9, Pace = 0.7, Range = 28.75, Wide = { 3, 3.9 }, Round = 6, Wave = 60, Slow = 3, Stand = 0.3,
		Tip = "A cold whistle, far and narrow. Aim it: whoever it reaches is slowed for three seconds" },
	Whistle = 8, -- seconds. He makes no other sound, and he can't hold it back
	Sense = "You whistle every eight seconds. The closer you are, the fainter they hear it.",
	Case = "He whistles seven notes. If they sound close, he is far away.",
	Win = "They buried his father and gave him back his whistle. He counted once more, and one was missing.",
	Lose = "In the morning there was a new sack of bones to count.",
	Closing = 10.5, -- seconds of the closing film: Client/Closings/ElSilbon
	ClosingLost = 7.6,
	Deed = true, -- nobody leaves, he is driven out: the end screen says "survived", not "escaped"
	Film = 57.6, -- Cinema/Films/ElSilbon: both jobs, the bones and the chimes with his tune
}

-- The Wendigo. Speed, reach and ability are a first guess from plan/our-four, quindejason's to set.
Config.Cryptids.Wendigo = {
	Name = "Wendigo",
	Place = "Siding Nine, Canada",
	Year = 1913,
	Speed = 16, -- 16.2 until 30 Dec 2026, 17, then 16.6 until 29 Dec, see Bigfoot's
	Group = "Small", -- Config.Group
	Gust = 1.2, -- so many studs a second more in the worst of a gust (Shared/Storm), nothing in a lull. In a gust he hunts, in a lull he calls. 1.8 until 29 Dec 2026: gust, Hunger and a big group
	-- together were 20.7, faster than a fresh sprint (Brady: "wendigo felt rlly fast"). Config.Fastest holds everything together now
	Scale = 1,
	Reach = 11, -- its arms are longer than theirs
	Wide = 1.7,
	Camera = { Back = 15, Up = 2.2 },
	Ability = { Name = "Voices", Cooldown = 7.5, Tip = "Call from where you look, with somebody's voice. Hold to choose whose" },
	-- The one that helps it catch somebody (Game/Hunger). Add: so much faster. Range: it sees every breath that is let out within so many studs. Spent, After: so much slower
	-- after it, for so long
	Second = { Name = "Hunger", Icon = "Eye", Cooldown = 26, Windup = 1.3, Seconds = 8, Add = 2, Range = 90, Spent = 4, After = 3,
		Tip = "Shriek, and for eight seconds you are faster and see every breath they let out. A flare ends it" },
	Sense = "The harder it storms, the faster you are. Hide before you call: whoever sees you speak knows what you are.",
	Case = "It copies voices. If somebody calls you from the storm, make sure it's a person.",
	Note = "Windigo stories belong to Algonquian-speaking peoples and are still told. The antlers come from modern horror. This version is ours.",
	Win = "They went back out for people they had never met. Siding Nine is empty now.",
	Lose = "The train was found in spring. Somebody inside was still calling.",
	Closing = 7, -- seconds of the closing film (Client/Closing). A monster without this line has none yet
	Film = 61.6, -- Cinema/Films/Wendigo: both jobs, the lost people and the signal fires, then the engine and the handcar
}

-- Krampus. Speed, reach and ability are a first guess from plan/our-four, quindejason's to set. His scenario is a
-- stand-in ("stay alive") until the parcels are built.
Config.Cryptids.Krampus = {
	Name = "Krampus",
	Called = "Krampus",
	Place = "Glockenau, Austria",
	Year = 1987,
	Speed = 16.4, -- 16.2 until 30 Dec 2026, 17 until 29 Dec, see Bigfoot's
	Scale = 1,
	Reach = 11, -- the birch: far, but narrow. A step to the side is enough
	Wide = 1.9,
	Camera = { Back = 15, Up = 2.2 },
	-- Range: studs, up to there it helps him to aim, all of it from 12 and less and less after that (Chain.share). Far: how much longer the chain is than that, then it falls. Lock: how many degrees beside their body he may be and it still helps. Speed: studs a second. Turn: degrees a second
	-- that it bends after them. Pad: the two of them for a phone and a controller (Shared/Chain). Miss: seconds until he can walk again after nobody was hit.
	-- Then somebody is ON the chain (Combat, "link"; modelled on the Deathslinger of Dead by Daylight, see method/monster-styles.md):
	-- Hold: seconds they can't move at all. Reel: studs a second he pulls them in. Near: closer than this he can't pull them. Pace, Side: what is left of
	-- his walk and of theirs. The chain has a strength of 1. Tension: what it loses each second by itself. Snag: and with something solid
	-- between the two. Heave: with every good heave. Slack: how much of Reel is left with something in between. Stun: how long he staggers when it snaps.
	-- Help: how near a friend has to stand to pull too
	-- Worked out, 28 Dec 2026: he walked at them with half his speed while he pulled (Pace 0.5, Reel 7), 15 studs a second together, so everybody was in reach of
	-- the birch after two seconds, whatever they did. Now it is 10: he needs 3 seconds from 36 studs, 2 from 24. Three good heaves break the chain, and that
	-- takes 2.5 to 3.5 seconds (DevTools/ChainBench). From close by it is a hit, from far away a contest, and a tree or a friend decides it
	-- 12 s since 29 Dec 2026 (Brady), 18 before; Group.Rest makes it 16 with two and 10 with seven. Rest: seconds from the end of a catch to the next throw, 14 before
	Ability = { Name = "Chain", Cooldown = 12, Windup = 0.95, Range = 34, Far = 5, Lock = 4, Speed = 105, Turn = 25, Pad = { Lock = 7, Turn = 50 }, Miss = 0.8,
		-- A phone gets clearly more (Brady, 29 Dec 2026: "on krampus mobile give more auto aim"): Lock degrees beside somebody it still goes for them. Pull: how much of what the
		-- thumb was off is taken away as it leaves his hand, towards where they will be (Lead: how much of that). Least: so much of Lock and Turn is left at the end of its reach. Range, trees, walls and a step to the other side count as for everybody.
		-- Worked out for somebody who runs across, aimed 6 to 10 degrees wrong: 100 % at 12 studs, 70 at 24, 60 at 32. A mouse, 3 degrees wrong: 99, 63, 41. Who turns round in time: 44 and 5, mouse 47 and 16
		Touch = { Lock = 12, Turn = 25, Least = 0.5, Lead = 0.6, Pull = 0.5,
			Square = true }, -- the square that says Hit, Miss or Too far (Client/Chain), measured with DevTools/ChainBench. false: only the brackets
		Link = { Hold = 0.6, Reel = 5.5, Near = 6.5, Pace = 0.25, Side = 0.55, Tension = 0.03, Snag = 0.2, Heave = 0.34, Slack = 0.55, Stun = 2.6, Back = 8, Rest = 7, Help = 8 },
		Tip = "Point at somebody and throw. It reels them in. Too far and it falls short. Walls and trees stop it" },
	Second = { Name = "Naughty list", Short = "List", Icon = "Eye", Window = 30, Seconds = 6, Cooldown = 15, Tip = "Shows you everybody who missed a check in the last 30 seconds, through every wall. Your bells ring while you read" }, -- Game/Naughty
	Sense = "Stand still and your bells are silent. You look like one of the costumes.",
	Case = "Seven costumes stand in the village. If you count eight, run.",
	Note = "Krampus runs are a living custom that families love. The people in costume are friends. This one is ours.",
	Win = "The bell rang in Saint Nicholas Day. The boots were full, and he had to go.",
	Lose = "In the morning the boots stood empty in the snow. Nobody came to fetch them.",
	Film = 35.2,
	Closing = 7.4, -- seconds of the closing film (Client/Closings/Krampus)
	Deed = true, -- he is driven out, nobody leaves
}

-- The Skinwalker (in code: Double). All numbers are our first guess from plan/our-four/5-the-double.md. In the draw since 27 Dec 2026.
Config.Cryptids.Double = {
	Name = "Skinwalker",
	Place = "Sallow Fork, Kentucky",
	Year = 1962,
	Speed = 15.9, -- 15.1 until 30 Dec 2026, 17, then 15.4 until 29 Dec, see Bigfoot's
	Scale = 1,
	Reach = 10,
	Wide = 1.9,
	Camera = { Back = 13, Up = 1.4 },
	Late = 45, -- seconds until the others are told that somebody is missing
	-- Windup: folding. Long, Few: seconds as somebody else, and with three people or fewer. Back: turning back, and Rest: seconds after that until it
	-- can strike. Crawl: studs a second while it turns. See, Learn: from how near and how long it has to look at somebody. Copy: when in the kill it
	-- becomes them, Free: seconds it stays them afterwards. Near: studs, closer than that the real one can meet the borrowed one
	-- Calls: may it say the last call of whoever it copies, once for every disguise? Off since 26 Dec 2026: the Wendigo is only heard, this one is only
	-- seen (plan/DEAD-BY-DAYLIGHT.md). true brings it back, with its button. Then "never answers" in Case isn't true any more
	Ability = { Name = "Borrowed face", Short = "Disguise", Cooldown = 21, Windup = 1.6, Long = 40, Few = 30, Back = 1.2, Rest = 0.5, Crawl = 4, See = 45, Learn = 2.5, Copy = 2.06, Free = 20, Near = 60, Calls = false,
		Tip = "Look at somebody until you know their face, then become them. Attack to tear out of their skin" },
	-- Second (Game/Pounce): down for Windup, then Air seconds and Far studs through the air. Touch: how near is a hit. Rest: seconds slow after a miss
	-- 22 studs: somebody who sprints straight away is hit from up to 11 studs, a tired one from 16. With 17 it was 5, less than his arm
	-- Burst: the same out of a borrowed skin. Its Windup is the warning for whoever stands next to it
	Second = { Name = "Lunge", Icon = "Run", Strikes = true, Cooldown = 22, Windup = 0.3, Air = 0.5, Far = 22, High = 2.2, Touch = 5, Rest = 3, Tip = "Drop low and spring at them. If you miss you are slow for a moment" },
	Burst = { Windup = 0.5, Air = 0.4, Far = 11, High = 1.8, Touch = 5, Rest = 3 },
	Sense = "You are a mirror image: your lamp is in the wrong hand. And you can't get through a boarded door, in no shape.",
	Case = "It can look like any of you, but it never answers. Its lamp is in the left hand, and it can't follow you through a boarded door.",
	Note = "Skinwalkers belong to Navajo stories that are not ours to tell. This one comes from an internet legend about the Appalachians, and we made it up.",
	Win = "This time, somebody counted.",
	Closing = 7,
	Lose = "By morning, the trucks had reached the next town. Twenty-two people got out.",
	Film = 61.4,
}

-- The Loch Ness Monster. Its numbers are a first guess from plan/our-four, quindejason's to set: 14 on land, 24 in the water (Combat's
-- first version of the ability does the rest). It is 36 studs long. Its neck reaches through doors and windows, its body doesn't.
Config.Cryptids.LochNess = {
	Name = "Loch Ness Monster",
	Called = "The Loch Ness Monster",
	Place = "Inverdhu, Scotland",
	Year = 1934,
	Speed = 14.5,
	Swim = 24, -- its speed when it is in the water (Actors.step)
	Scale = 1,
	Reach = 15.5,
	Wide = 4,
	Camera = { Back = 22, Up = 5 },
	Ability = { Name = "Black Water", Cooldown = 18, Tip = "In the water you sink out of sight and swim faster. On land you only hiss" },
	Sense = "Anybody who touches the water, or runs on wet planks, sends out rings that you feel.",
	Case = "It lives in the loch. The loch comes all the way into the village.",
	Note = "People have looked for it since 1933. Nobody has found it. The village, the ruin and this story are ours.",
	Win = "The last steamer took them away. She never called at Inverdhu again.",
	Lose = "In the morning the steamer passed the pier. The lamps were cold, and nobody was there.",
	Film = 61,
}

-- Film = how many seconds the shots in Client/Films take together.
function Config.cutsceneSeconds(id)
	return Config.Cryptids[id].Film + Config.Title
end

-- How many seconds the film at the end of a round runs after its black: Closing, and ClosingLost where the monster has won
function Config.closing(id, how)
	local info = Config.Cryptids[id]
	return how == "Lost" and info.ClosingLost or info.Closing or 0
end

-- How much there is to do: so much for everybody in the round, the monster included (Brady, 26 Dec 2026: 1.5 for each, and spread over the whole map so that people explore it).
-- Game/Kit, Kit:need. Of = "Survivors": only they are counted.
for _, info in Config.Cryptids do
	info.Each = info.Each or 1.5
end

return Config
