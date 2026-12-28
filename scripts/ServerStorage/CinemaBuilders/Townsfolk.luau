--[[ The people who fled to Sallow Fork, Kentucky, October 1962, as whole avatars, ready to be cloned by the server (Game/Crowd):

         require(ServerStorage.CinemaBuilders.Townsfolk:Clone())()      -- while editing. Makes ServerStorage.Townsfolk

     Dressed like the people in Cinema/People, from Roblox's own catalogue. Everybody differs in more than one thing, hat or hair and the colour of what
     they wear: whoever finds a grave has to know who that was. Nobody wears the pale hat of the opening film, that one is his.
     Attributes: Woman = how they scream. They are made the size of every survivor (Game/Avatars), or he would stand out as one of them. ]]
local T = Enum.AccessoryType
local rgb = Color3.fromRGB
local PANTS, SHIRT, JACKET, CAP, SKIRT, BLOUSE = 115116498363723, 130659623784466, 8648380153, 75068237690215, 9240776381, 9240752338
local BOOTS = rgb(66, 50, 40)

local function man(o)
	local wear = { { PANTS, T.Pants, true }, { SHIRT, T.Shirt, true } }
	if o.jacket then
		table.insert(wear, { JACKET, T.Jacket, true })
	end
	table.insert(wear, { o.on or CAP, o.kind or T.Hat })
	if o.beard then
		table.insert(wear, { 13631062181, T.Face })
	end
	return { skin = o.skin, legs = BOOTS, top = o.jacket or o.shirt, bottom = o.pants, wear = wear, plain = { Pants = o.pants, Hat = o.hat }, dye = { Shirt = o.shirt, Jacket = o.jacket } }
end
local function woman(o)
	local wear = { { SKIRT, T.DressSkirt, true }, { BLOUSE, T.Shirt, true }, { o.hair, T.Hair } }
	if o.jacket then
		table.insert(wear, { JACKET, T.Jacket, true })
	end
	if o.scarf then
		table.insert(wear, { 76488224214653, T.Neck })
	end
	return { skin = o.skin, legs = BOOTS, woman = true, top = o.jacket or o.shirt, bottom = o.skirt, wear = wear, plain = { Hair = o.grey, Neck = o.scarf }, dye = { DressSkirt = o.skirt, Shirt = o.shirt, Jacket = o.jacket } }
end

local Folk = {
	Earl = man({ skin = 4, hat = rgb(92, 70, 52), shirt = rgb(150, 66, 54), pants = rgb(52, 58, 74) }),
	Vernon = man({ skin = 1, hat = rgb(48, 58, 44), shirt = rgb(170, 158, 130), jacket = rgb(84, 100, 78), pants = rgb(62, 56, 48) }),
	Dewey = man({ skin = 2, on = 94099636613860, kind = T.Hair, shirt = rgb(82, 104, 128), pants = rgb(118, 100, 74) }),
	Virgil = man({ skin = 4, hat = rgb(40, 40, 46), beard = true, shirt = rgb(150, 140, 122), jacket = rgb(70, 74, 92), pants = rgb(48, 46, 50) }),
	Otis = man({ skin = 3, hat = rgb(156, 132, 92), shirt = rgb(128, 122, 110), jacket = rgb(120, 74, 44), pants = rgb(70, 60, 48) }),
	Amos = man({ skin = 2, hat = rgb(112, 50, 42), beard = true, shirt = rgb(108, 118, 88), pants = rgb(60, 62, 70) }),
	Loretta = woman({ skin = 4, hair = 120133353046905, skirt = rgb(150, 60, 56), shirt = rgb(178, 166, 148) }),
	Opal = woman({ skin = 1, hair = 118410743444986, skirt = rgb(92, 104, 124), shirt = rgb(160, 148, 128), jacket = rgb(110, 90, 66) }),
	Hazel = woman({ skin = 2, hair = 15988497472, grey = rgb(150, 145, 140), skirt = rgb(96, 84, 100), shirt = rgb(170, 158, 144), scarf = rgb(150, 52, 44) }),
	Dottie = woman({ skin = 4, hair = 134988931540034, skirt = rgb(176, 134, 60), shirt = rgb(150, 142, 128), jacket = rgb(78, 96, 84) }),
	Maeve = woman({ skin = 3, hair = 82886779385755, skirt = rgb(70, 92, 74), shirt = rgb(176, 160, 138) }),
	Lenora = woman({ skin = 2, hair = 112621019410051, skirt = rgb(66, 60, 70), shirt = rgb(150, 138, 130), jacket = rgb(116, 58, 74), scarf = rgb(170, 160, 140) }),
}

return function()
	local ReplicatedStorage, ServerStorage = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
	local copy = ReplicatedStorage.Cinema.People:Clone() -- it looks for its neighbours, so it needs a place among them
	copy.Name, copy.Parent = "PeopleNow", ReplicatedStorage.Cinema
	local People = require(copy)
	copy:Destroy()
	local Avatars = require(game:GetService("ServerScriptService").Game.Avatars:Clone())
	local folder = Instance.new("Folder")
	folder.Name = "Townsfolk"
	local left, all, faults = 0, 0, {}
	for name, look in Folk do
		left, all = left + 1, all + 1
		local at = all
		task.spawn(function()
			local ok, err = pcall(function()
				People.Looks[name] = look
				local m = People.make(name)
				m.Name = name
				m:SetAttribute("Woman", look.woman)
				m:SetAttribute("Top", look.top) -- the colours of their empty skin (Client/Pounce)
				m:SetAttribute("Bottom", look.bottom)
				m:SetAttribute("Shoes", BOOTS)
				m:PivotTo(CFrame.new(at * 6, 700, 0))
				m.PrimaryPart.Anchored = true
				m.Parent = workspace -- the rules for the size only work in here
				Avatars.fit(m)
				local hum = m:FindFirstChildOfClass("Humanoid")
				hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
				for _, d in m:GetDescendants() do
					if d:IsA("BaseScript") or d:IsA("Sound") then
						d:Destroy()
					elseif d:IsA("BasePart") then
						d.CanQuery, d.CanTouch = false, false -- nobody hides behind them, and no ray stops at them
						if d.Name == "Band" then -- nothing moves while editing: put where its joint holds it later
							d.CFrame = d.Parent.CFrame * d.Weld.C0
						end
					end
				end
				m.Parent = folder
			end)
			if not ok then
				table.insert(faults, name .. ": " .. tostring(err))
			end
			left -= 1
		end)
	end
	local t0 = os.clock()
	while left > 0 and os.clock() - t0 < 90 do
		task.wait(0.1)
	end
	local old = ServerStorage:FindFirstChild("Townsfolk")
	if old then
		old:Destroy()
	end
	folder.Parent = ServerStorage
	return #folder:GetChildren() .. " of " .. all .. " " .. table.concat(faults, "; ")
end
