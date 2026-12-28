--[[ What a player has set for themself (Brady, 28 Dec 2026: a settings menu). Five things, and nothing here decides anything in the game:
       Sound    0 to 10   how loud all of it is (Client/Sounds reads it for its last fader)
       Voices   on, off   whether what people call out is heard (Client/Sounds.voice). The marks on the screen stay
       Mouse    1 to 10   how fast the mouse turns the view, 5 is Roblox's own speed
       Shake    2, 1, 0   full, less, none (Client/Eyes reads Prefs.shake())
       Low      on, off   for phones that stutter: no shadows from the sky and no glow
     The page that sets them is in Client/Purse. They are kept in the player's record (Game/Purse, Asks.Prefs), sent two seconds after
     the last change so that dragging through a row is one write. Needs nothing but services: every script may require it. ]]
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Prefs = { Sound = 10, Voices = true, Mouse = 5, Shake = 2, Low = false }
local KEYS = { "Sound", "Voices", "Mouse", "Shake", "Low" }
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
