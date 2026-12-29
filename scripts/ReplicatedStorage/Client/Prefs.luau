--[[ What a player has set for themself (Brady, 28 Dec 2026: a settings menu). Nothing here decides anything in the game:
       Loud     0 to 100  how loud every sound is: steps, his whistle, breath, work, weather, voices, the narrator
       Music    0 to 100  how loud the music is (Brady, 29 Dec: "allow u to lower sound, and music separately"). What counts as music: Client/Sounds
       Voices   on, off   whether what people call out is heard (Client/Sounds.voice). The marks on the screen stay
       Mouse    1 to 10   how fast the mouse turns the view, 5 is Roblox's own speed
       Shake    2, 1, 0   full, less, none (Client/Eyes reads Prefs.shake())
       Low      on, off   for phones that stutter: no shadows from the sky and no glow
     The page that sets them is in Client/Purse, the two sliders are in Client/Volume, which also shows them during a round. They are kept in
     the player's record (Game/Purse, Asks.Prefs), sent two seconds after the last change so that dragging a slider is one write. Needs
     nothing but services: every script may require it. ]]
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Prefs = { Loud = 100, Music = 100, Voices = true, Mouse = 5, Shake = 2, Low = false }
local KEYS = { "Loud", "Music", "Voices", "Mouse", "Shake", "Low" }
local loaded, dirty = false, nil
local shadows = Lighting.GlobalShadows -- as the place has them

local function apply()
	UserInputService.MouseDeltaSensitivity = math.clamp(Prefs.Mouse / 5, 0.2, 2)
	Lighting.GlobalShadows = shadows and not Prefs.Low
	for _, e in Lighting:GetChildren() do
		if e:IsA("BloomEffect") then
			e.Enabled = not Prefs.Low
		end
	end
end

function Prefs.shake() -- what Client/Eyes multiplies its shake with
	return Prefs.Shake / 2
end

-- What a fader gets. An ear hears half as loud at a third of the volume, so 50 is a third and not a half: otherwise nothing happens until the last bit.
function Prefs.volume(key)
	return math.clamp(Prefs[key] / 100, 0, 1) ^ 1.6
end

function Prefs.set(key, value)
	if Prefs[key] ~= value and table.find(KEYS, key) then
		Prefs[key] = value
		dirty = os.clock()
		apply()
	end
end

-- From the record, once: what comes later is older than what they have set since.
function Prefs.load(t)
	if loaded then
		return
	end
	loaded = true
	if type(t) == "table" then
		if type(t.Sound) == "number" and t.Loud == nil then -- until 29 Dec 2026 there was one row from 0 to 10 for everything
			Prefs.Loud, Prefs.Music = math.clamp(t.Sound, 0, 10) * 10, math.clamp(t.Sound, 0, 10) * 10
		end
		for _, key in KEYS do
			if type(t[key]) == type(Prefs[key]) then
				Prefs[key] = t[key]
			end
		end
	end
	apply()
end

function Prefs.step()
	if dirty and os.clock() - dirty > 2 then
		dirty = nil
		local t = {}
		for _, key in KEYS do
			t[key] = Prefs[key]
		end
		ReplicatedStorage.Remotes.Purse:FireServer("Prefs", t)
	end
end

return Prefs
