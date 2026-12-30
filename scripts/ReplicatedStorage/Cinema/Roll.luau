--[[ Puts the glass-bay roll (Reel) into the game. It answers to the same names as the old corridor did
     (step, name, Cut, File, Stamp, PickedAt), so nothing else has to know which of the two is running.
     Client/Roll only hands over to this. The corridor is in ServerStorage.Backup_2026-12-24_Rollable. ]]
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Client = ReplicatedStorage:WaitForChild("Client")
local View = require(Client:WaitForChild("View"))
local Bodies = require(Client:WaitForChild("Bodies"))
local Eyes = require(Client:WaitForChild("Eyes"))
local Film = require(Client:WaitForChild("Film"))
local Sounds = require(Client:WaitForChild("Sounds"))
local Living = require(Client:WaitForChild("Living"))
local Looks = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Looks"))
local Reel = require(script.Parent:WaitForChild("Reel"))
local State, Config = View.State, View.Config

local CASES = 8 -- how many there will be; the ones that aren't ready yet (Config.Ready) are sealed bays
local Call = { ElSilbon = "Whistle", Wendigo = "Call", Bigfoot = "Beat" } -- the rest roar
local Small = { LochNess = 0.72 } -- 36 studs are too long for a bay
local Coil = { LochNess = 30 } -- and its tail lies around it, this many degrees a joint
local Waits = { Double = "Wait" } -- how they stand until they are chosen, if not "Still"
local Roll = { Cut = Reel.Cut, PickedAt = 2.2 }

local function body(id)
	local b = Looks.body(id, State:GetAttribute("Look")) -- the one who was picked shows what they wear
	if not b then
		return nil
	end
	b = b:Clone()
	if b:FindFirstChild("Hull") then
		b.Hull:Destroy()
	end
	if Small[id] then
		b:ScaleTo(b:GetScale() * Small[id])
	end
	b.PrimaryPart.Anchored = true
	b:SetAttribute("Pose", Waits[id] or "Still")
	b:SetAttribute("Coil", Coil[id])
	b.Parent = workspace
	Bodies.extra[b] = true
	return b
end

local reel, clock, chosen
local function raise()
	local ids = Config.pool(State:GetAttribute("OnlyPlaytest"))
	task.spawn(function() -- or they stand there white until their pictures have come in. Only the ones that can be drawn tonight: a body that stands in no tube needs no memory
		local list = { ReplicatedStorage:WaitForChild("ReelHall") }
		local all = ReplicatedStorage:WaitForChild("Cryptids")
		for _, id in ids do
			table.insert(list, all:FindFirstChild(id))
		end
		ContentProvider:PreloadAsync(list)
	end)
	return Reel.new({
		hall = ReplicatedStorage:WaitForChild("ReelHall"),
		at = Vector3.new(70, -90, 0), -- right under the lobby, where the light is worked out before we get there
		chosen = ids[1], ids = ids, closed = math.max(0, CASES - #ids),
		info = function(which)
			return Config.Cryptids[which]
		end,
		body = body,
		anew = function(id)
			local look = State:GetAttribute("Look")
			if look then
				task.spawn(ContentProvider.PreloadAsync, ContentProvider, { Looks.body(id, look) })
			end
			return look ~= nil
		end,
		stand = function(b)
			return b:FindFirstChildOfClass("Humanoid").HipHeight + b.PrimaryPart.Size.Y / 2
		end,
		head = function(b)
			local root = b.PrimaryPart
			return b.Head.Position.Y - root.Position.Y + root.Size.Y / 2 + b:FindFirstChildOfClass("Humanoid").HipHeight
		end,
		pose = function(b, name)
			b:SetAttribute("Pose", name == "Still" and Waits[b:GetAttribute("CryptidId")] or name)
		end,
		act = function(b, which)
			Bodies.play(b, Call[which] or "Roar")
			Living.flare(b, 1)
		end,
		drop = function(b)
			Bodies.extra[b] = nil
			b:Destroy()
		end,
		sound = Sounds, still = GuiService.ReducedMotionEnabled,
		gui = View.player:WaitForChild("PlayerGui"),
	})
end

function Eyes.direct(camera)
	if reel and chosen then
		reel:step(clock, camera)
		if clock >= Reel.Cut then -- black: the lamps of the film need time to come on
			Film.ahead(camera)
		end
	end
end

-- The names stand on the bays, so nothing has to be written over the picture.
function Roll.name()
	return nil
end

-- While somebody is being picked, the lamps of the lobby struggle and then go out.
local house, power, dipAt = nil, 1, 0
local rng = Random.new()
local function setHouse(p)
	if not house then
		house = {}
		local lobby = workspace:FindFirstChild("Lobby")
		for _, d in lobby and lobby:GetDescendants() or {} do
			if d:IsA("Light") then
				local at = d.Parent
				local neon = at:IsA("BasePart") and at.Material == Enum.Material.Neon and at.Transparency < 0.9
				table.insert(house, { light = d, full = d.Brightness, part = neon and at or nil, color = neon and at.Color, fire = at.Name == "FireGlow" })
			end
		end
	end
	if p == power then
		return
	end
	power = p
	for _, h in house do
		h.light.Brightness = h.full * (h.fire and 0.35 + 0.65 * p or p)
		if h.part and not h.fire then
			h.part.Material = p > 0.05 and Enum.Material.Neon or Enum.Material.Glass
			h.part.Color = p > 0.05 and h.color or Color3.fromRGB(50, 42, 34)
		end
	end
end
local function outage(t)
	if t >= Roll.PickedAt then
		return setHouse(0)
	end
	if os.clock() > dipAt then
		dipAt = os.clock() + rng:NextNumber(0.42, 0.8)
		Sounds.play("Static", 0.18)
	end
	setHouse(dipAt - os.clock() < 0.12 and 0.25 or 1 - 0.18 * t / Roll.PickedAt)
end

function Roll.step()
	local phase = View.phase()
	if phase == "Countdown" or phase == "Pick" then -- built while everybody still looks at the lobby
		reel = reel or raise()
		reel:warm()
		if phase == "Pick" then
			outage(Config.Times.Pick - View.left())
		end
	elseif phase == "Roll" and View.info() then
		reel = reel or raise()
		if not chosen then
			chosen = State:GetAttribute("Cryptid")
			reel:choose(chosen, math.floor(State:GetAttribute("PhaseEnds") or 1))
		end
		clock = Config.Times.Roll - View.left()
	else
		if reel then
			reel:destroy()
			reel, clock, chosen = nil, nil, nil
		end
		if house then
			setHouse(1)
			house = nil
		end
	end
end

return Roll
