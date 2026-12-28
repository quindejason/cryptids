--[[ What everybody sees when the Skinwalker throws itself at somebody (rules: Game/Pounce).
       Pounce.tears(char)        it wears somebody and is about to jump out: the borrowed body shakes, its arms are flung wide, the head goes back
       Disguise.burst(char)      it tears: the empty skin takes the place of the borrowed body and falls over backwards, and its own body jumps out of it
       Pounce.crouches(char)     the Lunge: down on all fours (Client/Effects, On.Second)
       Pounce.leaps(char, how)   it is in the air. My own body is moved from here (Shared/Spring)
       Pounce.shake(dt)          every frame, after Client/Bodies
     The empty skin (quindejason, 28 Dec 2026: "i was to see the empty skin carcass on the ground and its like looks like loose skin") is ReplicatedStorage.EmptySkin, made by
     CinemaBuilders/EmptySkin. It moves as a real piece of cloth did in Blender (Cinema/EmptySkin, art/source/skinwalker/skin.py). It gets the colours, the hair and the hat of
     whoever it was. Eyes and mouth are holes. ]]
local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local View = require(script.Parent.View)
local Bodies = require(script.Parent.Bodies)
local Disguise = require(script.Parent.Disguise)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local Spring = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Spring"))

local Pounce = {}
local FLAT = Vector3.new(1, 0, 1)
local LIES, MOST = 80, 4 -- seconds an empty skin stays, and how many at once
local deg = function(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end

---------------------------------------------------------------- what colour they are
local closed = {} -- pictures this game may not read: asked once
local function average(content, x, y, w, h) -- of a piece of a picture, or nil if this game may not read it
	if closed[content] then
		return nil
	end
	local ok, image = pcall(AssetService.CreateEditableImageAsync, AssetService, Content.fromUri(content))
	if not ok or not image then
		closed[content] = true
		return nil
	end
	local size = image.Size
	local from = Vector2.new(math.floor(size.X * x), math.floor(size.Y * y))
	local wide = Vector2.new(math.max(1, math.floor(size.X * w)), math.max(1, math.floor(size.Y * h)))
	local got, pixels = pcall(image.ReadPixelsBuffer, image, from, wide)
	image:Destroy()
	if not got then
		return nil
	end
	local r, g, b, n = 0, 0, 0, 0
	for i = 0, buffer.len(pixels) - 4, 4 * 37 do -- every 37th is enough
		if buffer.readu8(pixels, i + 3) > 120 then
			r, g, b, n = r + buffer.readu8(pixels, i), g + buffer.readu8(pixels, i + 1), b + buffer.readu8(pixels, i + 2), n + 1
		end
	end
	return n > 20 and Color3.fromRGB(r / n, g / n, b / n) or nil
end
local Kinds = { Jacket = "Top", Sweater = "Top", Shirt = "Top", TShirt = "Top", Pants = "Bottom", Shorts = "Bottom", DressSkirt = "Bottom" }
local Plain = { Color3.fromRGB(92, 78, 64), Color3.fromRGB(70, 80, 92), Color3.fromRGB(104, 62, 54), Color3.fromRGB(78, 88, 70) } -- if nothing can be read
local colors = setmetatable({}, { __mode = "k" })
local function look(mask)
	local c = colors[mask]
	if c then
		return c
	end
	local head = mask:FindFirstChild("Head")
	c = { Skin = head and head.Color or Color3.fromRGB(200, 160, 130), Top = mask:GetAttribute("Top"), Bottom = mask:GetAttribute("Bottom"), Shoes = mask:GetAttribute("Shoes") or Color3.fromRGB(44, 36, 32) }
	colors[mask] = c
	if c.Top and c.Bottom then
		return c
	end
	local plain = Plain[(mask:GetAttribute("FaceId") or 1) % #Plain + 1]
	local top, bottom = c.Top, c.Bottom
	c.Top, c.Bottom = top or plain, bottom or Color3.fromRGB(52, 50, 54)
	task.spawn(function() -- a player: their real clothes
		for _, a in mask:GetChildren() do
			local kind = a:IsA("Accessory") and Kinds[a.AccessoryType.Name]
			local handle = kind and a:FindFirstChild("Handle")
			if handle then
				local skin = handle:FindFirstChildOfClass("SurfaceAppearance")
				local found = average(skin and (skin.ColorMapContent.Uri or "") or handle.TextureID, 0, 0, 1, 1)
				if found and (kind == "Bottom" or a.AccessoryType.Name == "Jacket" or not c.jacket) then
					c[kind], c.jacket, c.layered = found, c.jacket or a.AccessoryType.Name == "Jacket", true
				end
			end
		end
		if c.layered then
			return
		end
		local shirt, pants = mask:FindFirstChildOfClass("Shirt"), mask:FindFirstChildOfClass("Pants")
		local function dyed(found, by)
			return found and Color3.new(found.R * by.R, found.G * by.G, found.B * by.B)
		end
		c.Top = top or shirt and dyed(average(shirt.ShirtTemplate, 0.4, 0.13, 0.21, 0.22), shirt.Color3) or c.Top -- the front of the classic template
		c.Bottom = bottom or pants and dyed(average(pants.PantsTemplate, 0.37, 0.64, 0.1, 0.16), pants.Color3) or c.Bottom
	end)
	return c
end

---------------------------------------------------------------- the empty skin
local clip
local function read(data)
	local raw = require(data)
	local all, rest = EncodingService:Base64Decode(buffer.fromstring(raw.data)), EncodingService:Base64Decode(buffer.fromstring(raw.rest))
	clip = { n = raw.n, bones = raw.bones, fps = raw.fps, rows = {} }
	local function num(b, i)
		return buffer.readi16(b, i * 2) / 32000
	end
	local home = {}
	for k = 0, raw.bones - 1 do
		home[k] = CFrame.new(-num(rest, k * 3) * 10, -num(rest, k * 3 + 1) * 10, -num(rest, k * 3 + 2) * 10)
	end
	for f = 0, raw.n - 1 do
		local row = {}
		for k = 0, raw.bones - 1 do
			local i = (f * raw.bones + k) * 7
			row[k] = CFrame.new(num(all, i) * 10, num(all, i + 1) * 10, num(all, i + 2) * 10, num(all, i + 4), num(all, i + 5), num(all, i + 6), num(all, i + 3)) * home[k]
		end
		clip.rows[f] = row
	end
end

local ground = RaycastParams.new()
ground.FilterType, ground.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local skins = {}
local HEAD = CFrame.new(0, 3.36 + 1, 0) * deg(16) * CFrame.new(0, 0.6, 0.1) -- where the head is in the first picture

local function drop(mask)
	local master = ReplicatedStorage:FindFirstChild("EmptySkin")
	local root = mask and mask.PrimaryPart
	local data = ReplicatedStorage.Cinema:FindFirstChild("EmptySkin")
	if not master or not root or not data then
		return
	end
	if not clip then
		read(data)
	end
	ground.FilterDescendantsInstances = View.actors()
	local floor = workspace:Raycast(root.Position, Vector3.new(0, -12, 0), ground)
	if not floor then
		return
	end
	local way = (root.CFrame.LookVector * FLAT).Unit
	local up = floor.Normal
	local right = way:Cross(up).Unit
	local origin = CFrame.fromMatrix(floor.Position, right, up)
	local c = look(mask)
	local m = master:Clone()
	local s = { model = m, from = os.clock(), bones = {}, hats = {}, origin = origin }
	local nearest, far
	for _, p in m:GetChildren() do
		local at = p:GetAttribute("At")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.CFrame = origin * at
		if p.Name ~= "Inside" then
			p.Color = p.Name == "Top" and c.Top or p.Name == "Legs" and c.Bottom or p.Name == "Shoes" and c.Shoes or c.Skin
		end
		for _, b in p:GetChildren() do
			if b:IsA("Bone") then
				local k = tonumber(b.Name:match("%d+$"))
				local home = at * b.CFrame
				table.insert(s.bones, { bone = b, k = k, home = home, back = home:Inverse() })
				if p.Name == "Head" then -- the one that moves with the crown of the head carries the hair
					local d = (clip.rows[0][k] * home.Position - HEAD * Vector3.new(0, 0.45, 0)).Magnitude
					if not far or d < far then
						nearest, far = k, d
					end
				end
			end
		end
	end
	local head = mask:FindFirstChild("Head")
	if head and nearest then
		for _, a in mask:GetChildren() do
			local h = a:IsA("Accessory") and a:FindFirstChild("Handle")
			if h and (a.AccessoryType == Enum.AccessoryType.Hat or a.AccessoryType == Enum.AccessoryType.Hair or a.AccessoryType == Enum.AccessoryType.Face or a.AccessoryType == Enum.AccessoryType.Unknown) then
				local p = h:Clone()
				for _, d in p:GetDescendants() do
					if not d:IsA("SurfaceAppearance") and not d:IsA("SpecialMesh") then
						d:Destroy()
					end
				end
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.LocalTransparencyModifier = true, false, false, false, 0
				p.Parent = m
				table.insert(s.hats, { part = p, k = nearest, size = p.Size, at = clip.rows[0][nearest]:Inverse() * HEAD * head.CFrame:ToObjectSpace(h.CFrame), hat = a.AccessoryType == Enum.AccessoryType.Hat })
			end
		end
	end
	m.Parent = workspace
	table.insert(skins, s)
	if #skins > MOST then
		table.remove(skins, 1).model:Destroy()
	end
	return s
end

local function fall(s, now) -- true: it lies still
	local f = math.min((now - s.from) * clip.fps, clip.n - 1)
	local i = math.floor(f)
	local a, b, k = clip.rows[i], clip.rows[math.min(i + 1, clip.n - 1)], f - i
	local row = {}
	for q = 0, clip.bones - 1 do
		row[q] = a[q]:Lerp(b[q], k)
	end
	for _, o in s.bones do
		o.bone.Transform = o.back * row[o.k] * o.home
	end
	local flat = math.clamp(f / (clip.n - 1) * 1.6 - 0.4, 0, 1)
	for _, h in s.hats do -- hair lies down with what was under it, a hat keeps its shape
		h.part.Size = h.size * Vector3.new(1, 1, 1 - (h.hat and 0.15 or 0.5) * flat)
		h.part.CFrame = s.origin * row[h.k] * h.at * CFrame.new(0, 0, 0.35 * flat)
	end
	return f >= clip.n - 1
end

RunService.PreRender:Connect(function()
	local now = os.clock()
	for i = #skins, 1, -1 do
		local s = skins[i]
		if not s.still then
			s.still = fall(s, now)
		elseif now - s.from > LIES or View.map() == nil then
			table.remove(skins, i)
			local v = Instance.new("NumberValue")
			v.Changed:Connect(function(x)
				for _, p in s.model:GetChildren() do
					p.LocalTransparencyModifier = x
				end
			end)
			local t = TweenService:Create(v, TweenInfo.new(2), { Value = 1 })
			t.Completed:Once(function()
				s.model:Destroy()
				v:Destroy()
			end)
			t:Play()
		end
	end
end)

---------------------------------------------------------------- it is about to tear
local shaking, last
function Pounce.tears(char)
	local mask = char:FindFirstChild("Mask")
	if not mask then
		return
	end
	shaking = { char = char, mask = mask, from = os.clock(), long = View.Config.Cryptids.Double.Burst.Windup, joints = {} }
	for _, d in mask:GetDescendants() do
		if d:IsA("AnimationConstraint") or d:IsA("Motor6D") then
			shaking.joints[d.Name] = d
		end
	end
	local clone = mask:Clone() -- the server takes the borrowed body away a moment before anybody hears why
	clone.Parent = nil
	last = clone
	colors[clone] = look(mask)
	if mask.PrimaryPart then
		Sounds.at("DoubleFold", mask.PrimaryPart, 1, 80, 1.7)
		Sounds.at("SheetPull", mask.PrimaryPart, 1, 80, 0.8)
	end
end

local Torn = { RightShoulder = deg(12, 0, 52), LeftShoulder = deg(12, 0, -52), Neck = deg(18), Waist = deg(6), RightElbow = deg(8), LeftElbow = deg(8), RightHip = deg(0, 0, 7), LeftHip = deg(0, 0, -7) }
function Pounce.shake()
	local mask = View.mask()
	if mask then
		look(mask) -- its colours are read long before they are needed
	end
	local s = shaking
	if not s then
		return
	end
	local t = (os.clock() - s.from) / s.long
	if t > 1.4 or not s.mask:IsDescendantOf(workspace) then
		shaking = nil
		return
	end
	local k = math.min(t, 1) ^ 1.7
	local wild = 14 * math.min(1, t * 2)
	for name, joint in s.joints do
		local x, y = math.noise(os.clock() * 17, #name * 3.1), math.noise(os.clock() * 19, #name * 5.7)
		joint.Transform = joint.Transform:Lerp(Torn[name] or joint.Transform, k) * deg(x * wild, y * wild * 0.6, y * wild)
	end
	if mask == View.face() then
		Eyes.shake = math.max(Eyes.shake, 0.5 * k)
	end
	last.PrimaryPart.CFrame = s.mask.PrimaryPart.CFrame
end

function Disguise.burst(char)
	shaking = nil
	local root = char.PrimaryPart
	local mask = last
	last = nil
	if mask then
		mask:PivotTo(root.CFrame * mask.PrimaryPart.CFrame:ToObjectSpace(mask:GetPivot()))
		local s = drop(mask)
		if s then
			fall(s, s.from)
		end
		task.delay(1, mask.Destroy, mask)
	end
	Bodies.cut(char)
	Bodies.play(char, "Burst")
	if root then
		Sounds.at("DoubleUnfold", root, 1, 110, 1.25)
		Sounds.at("SheetPull", root, 1, 110, 1.3)
		Sounds.at("DoubleRoar", root, 1, 230)
		local far = (workspace.CurrentCamera.CFrame.Position - root.Position).Magnitude
		Eyes.shake = math.max(Eyes.shake, 1.2 * math.clamp(1 - far / 45, 0, 1))
	end
end

function Pounce.crouches(char)
	Bodies.play(char, "Lunge", 0.35 / View.Config.Cryptids.Double.Second.Windup) -- it was made for 0.35 s
	if char.PrimaryPart then
		Sounds.at("DoubleIdle", char.PrimaryPart, 0.9, 60, 1.15)
	end
end

function Pounce.leaps(char, how)
	local root = char.PrimaryPart
	if not root then
		return
	end
	if how == "Lunge" then
		Sounds.at("DoubleAttack", root, 1, 110)
	end
	if char == View.char() then
		local info = View.info()
		local o = info and (how == "Lunge" and info.Second or info.Burst)
		if o then
			Spring.go(root, workspace.CurrentCamera.CFrame.LookVector, o, function()
				if char:GetAttribute("Killing") or char:GetAttribute("Stunned") then
					return true
				end
				for _, s in View.actors("Survivor") do -- there they are: it doesn't push them along
					local d = (s.PrimaryPart.Position - root.Position) * FLAT
					if d.Magnitude < 4.2 and s:GetAttribute("Alive") and d.Unit:Dot(root.CFrame.LookVector) > 0.3 then
						return true
					end
				end
				return false
			end)
		end
	end
end

return Pounce
