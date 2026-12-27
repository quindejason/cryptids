--[[ Your own hands. A survivor's body is hidden from their own eyes, so torch, bone and spanner used to float in the air. Now there is an arm on them:
     a small copy of your avatar's own, with your skin and your sleeve.
       Arms.put(side, at, from, size)   every frame, for as long as it holds something: side = "Right" or "Left", at = where the palm is (world),
                                        from = where the arm comes from (world), size = 1 is as big as your real arm
                                        long = studs from your eyes to the work: then `from` is the shoulder, outside the picture, and the arm goes all the
                                        way there with a bent elbow. A real avatar's arm is a stub this close, and looked cut off (27 Dec 2026)
       Arms.step()                      after everything else has moved the camera. An arm nobody asked for in this frame is gone
     Only parts that stand still: no joints, no physics, no shadows. Clothes in layers (jackets as models) are left out, shirts are on. ]]
local View = require(script.Parent.View)
local Arms = {}
local CF, V3 = CFrame.new, Vector3.new
local built -- { char, box, shirt, Right = { hand, lower, upper }, Left = .. }
local asked = {}

local function joint(part, name)
	local a = part:FindFirstChild(name .. "RigAttachment")
	return a and a.Position
end

local function build(char)
	if built then
		built.box:Destroy()
		built = nil
	end
	local box = Instance.new("Model")
	box.Name = "OwnArms"
	local b = { char = char, box = box }
	for _, side in { "Right", "Left" } do
		local arm = {}
		for i, name in { "Hand", "LowerArm", "UpperArm" } do
			local from = char:FindFirstChild(side .. name)
			if not (from and from:IsA("MeshPart")) then
				box:Destroy()
				return
			end
			local p = from:Clone()
			for _, d in p:GetChildren() do
				if not (d:IsA("SurfaceAppearance") or d:IsA("Attachment")) then
					d:Destroy()
				end
			end
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.LocalTransparencyModifier = true, false, false, false, false, 0
			p.Color = from.Color:Lerp(Color3.new(), 0.5)
			p.Parent = box
			arm[i] = { part = p, size = from.Size }
		end
		local h, l, u = arm[1].part, arm[2].part, arm[3].part
		arm.wrist, arm.wrist2 = joint(h, side .. "Wrist") or V3(0, h.Size.Y / 2, 0), joint(l, side .. "Wrist") or V3(0, -l.Size.Y / 2, 0)
		arm.elbow, arm.elbow2 = joint(l, side .. "Elbow") or V3(0, l.Size.Y / 2, 0), joint(u, side .. "Elbow") or V3(0, -u.Size.Y / 2, 0)
		b[side] = arm
	end
	-- a shirt is only drawn on a body with a Humanoid
	local hum = Instance.new("Humanoid")
	hum.EvaluateStateMachine, hum.RequiresNeck, hum.BreakJointsOnDeath = false, false, false
	hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.Parent = box
	for _, d in char:GetChildren() do
		if d:IsA("Shirt") then
			local s = d:Clone()
			s.Color3 = d.Color3:Lerp(Color3.new(), 0.55) -- the torch is right behind it and would burn it white
			s.Parent = box
		end
	end
	local shirt = char:FindFirstChildOfClass("Shirt")
	b.shirt, b.skin = shirt and shirt.ShirtTemplate, char.RightHand.Color
	built = b
end

function Arms.put(side, at, from, size, long)
	asked[side] = { at = at, from = from, size = size, long = long }
end

local function set(arm, i, k, cf, tall) -- tall: so many times as long as it is by nature
	local a = arm[i]
	tall = tall or 1
	if a.k ~= k or a.tall ~= tall then
		a.k, a.tall = k, tall
		a.part.Size = a.size * k * V3(1, tall, 1)
	end
	a.part.CFrame = cf
end
-- From the hand to a shoulder outside the picture. Both bones keep their length, only the elbow moves.
local function whole(side, arm, a, eye)
	local k, way = a.size, a.from - a.at
	local far, low, high = way.Magnitude, a.long * 0.42, a.long * 0.72
	far = math.clamp(far, high - low + 0.05, high + low - 0.02)
	way = way.Unit
	local along = (low * low - high * high + far * far) / (2 * far)
	local out = -eye.UpVector * 0.75 + eye.RightVector * (side == "Right" and 0.65 or -0.65)
	out = (out - way * out:Dot(way)).Unit
	local elbow = a.at + way * along + out * math.sqrt(math.max(0, low * low - along * along))
	local shoulder = a.at + way * far
	local function turned(up)
		local z = -eye.UpVector
		if math.abs(up:Dot(z)) > 0.97 then
			z = eye.LookVector
		end
		local x = up:Cross(z).Unit
		return CFrame.fromMatrix(Vector3.zero, x, up, x:Cross(up))
	end
	local palm = CF(a.at) * turned((elbow - a.at).Unit)
	set(arm, 1, k, palm)
	local wrist = palm * (arm.wrist * k)
	local nature = (arm.elbow.Y - arm.wrist2.Y) * k
	set(arm, 2, k, CF((wrist + elbow) / 2) * turned((elbow - wrist).Unit), math.floor((elbow - wrist).Magnitude / nature * 20 + 0.5) / 20 * 1.06)
	nature = arm[3].size.Y * k
	set(arm, 3, k * 1.04, CF((elbow + shoulder) / 2) * turned((shoulder - elbow).Unit), math.floor(high / nature * 20 + 0.5) / 20 * 1.1)
	arm.gone = false
end

function Arms.step()
	local char = View.char()
	if next(asked) == nil or not char then
		if built and built.box.Parent then
			built.box.Parent = nil
		end
		if built and built.char ~= char then
			built.box:Destroy()
			built = nil
		end
		return
	end
	local shirt, hand = char:FindFirstChildOfClass("Shirt"), char:FindFirstChild("RightHand")
	if hand and (not built or built.char ~= char or built.shirt ~= (shirt and shirt.ShirtTemplate) or built.skin ~= hand.Color) then -- clothes come a moment after the body
		build(char)
	end
	if not built then
		table.clear(asked)
		return
	end
	local eye = workspace.CurrentCamera.CFrame
	for _, side in { "Right", "Left" } do
		local arm, a = built[side], asked[side]
		if a and a.long then
			whole(side, arm, a, eye)
		elseif a then
			local k = a.size
			local up = (a.from - a.at).Unit -- a hand's fingers point down its Y
			local z = -eye.UpVector -- the thumb is on top
			local x = up:Cross(z).Unit
			local turn = CFrame.fromMatrix(Vector3.zero, x, up, x:Cross(up))
			local palm = CF(a.at) * turn
			set(arm, 1, k, palm)
			local lower = palm * CF((arm.wrist - arm.wrist2) * k)
			set(arm, 2, k, lower)
			-- the upper arm bends down out of the picture
			set(arm, 3, k, lower * CF(arm.elbow * k) * CFrame.Angles(math.rad(-50), 0, 0) * CF(-arm.elbow2 * k))
			arm.gone = false
		elseif not arm.gone then
			arm.gone = true
			for i = 1, 3 do
				arm[i].part.CFrame = CF(0, -5000, 0)
			end
		end
	end
	if built.box.Parent ~= workspace.CurrentCamera then
		built.box.Parent = workspace.CurrentCamera
	end
	table.clear(asked)
end

return Arms
