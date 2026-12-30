--[[ Which recordings are kept loaded (Client/Sounds). A parked player per recording keeps it in memory, so the first footstep is not late.
     Until 29 Dec 2026 every recording of the game was parked for the whole visit: 137 of them, 195 MB on every device, measured in a running
     round (SceneAnalysisService:GetAudioMemoryAsync, SoundService.SoundRack). Short recordings are held unpacked, 176 KB a second, and the
     biggest of them are only ever heard in one place:
       the twelve lost people and the conductor   75 MB   only on the Wendigo's night, and only those who are out there tonight
       the narrator of the opening films          33 MB   only in the film of tonight's monster
     Those are parked only while they can be heard. Everything else stays parked as before.
     A recording that isn't parked still plays, it only starts late the first time. So a mistake in here costs a late sound, never a missing one.
       Parked.start(Library, make)   Library: Shared/Audio. make(id) makes the parked player for a recording
       Parked.count()                how many are parked right now, for DevTools and the speed notes (method/speed.md) ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Voices = require(ReplicatedStorage.Shared.Voices)

local Parked = {}
local FILM = { Roll = true, Cutscene = true } -- the phases in which a narrator can be heard. The roll comes 9 s before the film: time to load it
local SNOW = "Wendigo" -- whose night the lost people and the conductor belong to
local ALWAYS_LOST = { "Clara", "Edith", "Ben", "Conductor" } -- in his opening and closing films, whoever is out there tonight

local players = {} -- recording -> its parked player
local always = {} -- recording -> true: something that can be heard anywhere uses it
local films = {} -- recording -> { [monster] = true }, or { ["*"] = true } for a line that names no monster
local lost = {} -- recording -> true: a lost person's or the conductor's
local tonight = {} -- recording -> true: the lost people of this round, kept until the round is over

function Parked.count()
	local n = 0
	for _ in players do
		n += 1
	end
	return n
end

function Parked.start(Library, make)
	local State = require(script.Parent:WaitForChild("View")).State
	for name, takes in Library do
		local kind = string.sub(name, 1, 4)
		for _, take in takes do
			local id = take[1]
			if kind == "Told" then
				local of = films[id] or {}
				films[id] = of
				local named = false
				for monster in Config.Cryptids do
					if string.find(name, monster, 5, true) then
						of[monster], named = true, true
					end
				end
				if not named then
					of["*"] = true
				end
			elseif kind == "Lost" or kind == "Crew" then
				lost[id] = true
			else
				always[id] = true
			end
		end
	end

	local function wanted(id, monster, phase)
		if always[id] then
			return true
		end
		local of = films[id]
		if of and FILM[phase] and (of["*"] or of[monster]) then
			return true
		end
		return lost[id] == true and monster == SNOW and (tonight[id] == true or next(tonight) == nil)
	end

	local was
	local function sort()
		local monster, phase = State:GetAttribute("Cryptid") or "", State:GetAttribute("Phase") or ""
		if monster ~= was then
			was = monster
			table.clear(tonight)
		end
		if monster == SNOW then
			local names = string.split(State:GetAttribute("Lost") or "", ",")
			if names[1] ~= "" then -- until the round says who is out there, all of them stay ready
				table.move(ALWAYS_LOST, 1, #ALWAYS_LOST, #names + 1, names)
				for _, who in names do
					local takes = Library[Voices.sound(who, who == "Conductor" and "Back" or "Help")]
					local id = takes and takes[1] and takes[1][1]
					if id then
						tonight[id] = true
					end
				end
			end
		end
		for id in always do
			if not players[id] then
				players[id] = make(id)
			end
		end
		for _, list in { films, lost } do
			for id in list do
				local want = wanted(id, monster, phase)
				if want and not players[id] then
					players[id] = make(id)
				elseif not want and players[id] then
					players[id]:Destroy()
					players[id] = nil
				end
			end
		end
	end
	sort()
	for _, name in { "Cryptid", "Phase", "Lost" } do
		State:GetAttributeChangedSignal(name):Connect(sort)
	end
end

return Parked
