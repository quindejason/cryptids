--[[ The closing film: how the night ended, in a few seconds, on the map as it is (Brady, 26 Dec 2026: "a closing cinematic that shows the resolution, but it should
     be p short"). It comes between the hunt and the results. Everybody sees it, the monster too; Hud is off meanwhile (Eyes.shot).
     To give a monster one:
       1. Config.Cryptids.<Id>.Closing = 7, the seconds. Without that line the round goes straight on to the results
       2. the module Client/Closings/<Id>: returns { <how> = function(stage) .. end, Lost = function(stage) .. end }
          how = kit.closing, set by the scenario before it ends ("Out" if it sets nothing), "Dawn" = the last one held out until first light (the film
          "Out" if there is no "Dawn"), "Lost" = nobody got out
       To look at one without playing the round, on the server: game.ReplicatedStorage.Remotes.Effect:FireAllClients("Closing", id, how)
     stage.at(x, y, z)               a place on the map, from its middle
     stage.each(fn)                  fn(t) every frame until it is over, t = seconds. It returns the camera's CFrame. Call it last
     stage.riders(seats, floor)      pictures of whoever got away (the real ones are out of sight). seats = CFrames as in stage.at with height 0, floor = the height
                                     of the ground under them. Gives { { model, cframe }, .. }: move them with r[1]:PivotTo(..)
     stage.monster(at, facing)       a picture of tonight's monster standing there, or nil
     stage.point(size, at)           an unseen part, for smoke and sound        stage.cloud(part, color, rate, size, speed, life)    smoke or snow
     stage.own(thing)                is gone when the film is over ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Looks = require(game:GetService("ReplicatedStorage").Shared.Looks)
local V3, CF = Vector3.new, CFrame.new
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local Closing = {}

local function point(size, at)
	return (View.make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = size, Position = at }, workspace))
end
local function cloud(p, color, rate, size, speed, life)
	return View.make("ParticleEmitter", { Texture = SMOKE, Color = ColorSequence.new(color), LightInfluence = 1, Rate = rate, Lifetime = NumberRange.new(life * 0.6, life), Speed = NumberRange.new(speed * 0.5, speed), SpreadAngle = Vector2.new(26, 26), Drag = 1,
		EmissionDirection = Enum.NormalId.Top, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20), Size = NumberSequence.new(size * 0.35, size),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.5, 0.62), NumberSequenceKeypoint.new(1, 1) }) }, p)
end

----------------------------------------------------------------
local playing = 0
function Closing.play(id, how)
	local map, films = View.map(), script.Parent.Closings:FindFirstChild(id)
	films = films and require(films)
	local film = films and (films[how] or how ~= "Lost" and films.Out)
	if not map or not film then
		return
	end
	playing += 1
	local mine, things = playing, {}
	local long, from = View.Config.Cryptids[id].Closing, nil
	local stage = { map = map }
	function stage.at(x, y, z)
		return map.WorldPivot.Position + V3(x, y, z)
	end
	function stage.own(thing)
		table.insert(things, thing)
		return thing
	end
	function stage.point(size, at)
		return stage.own(point(size, at))
	end
	stage.cloud = cloud
	function stage.monster(at, facing)
		local body = Looks.body(id, View.State:GetAttribute("Look"))
		if not body then
			return nil
		end
		local m = stage.own(body:Clone())
		for _, d in m:GetDescendants() do
			if d:IsA("BaseScript") or d:IsA("Sound") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.CanCollide, d.CanQuery = false, false
			end
		end
		m.Name = "Shape"
		m.PrimaryPart.Anchored = true
		local hum = m:FindFirstChildOfClass("Humanoid")
		local up = V3(0, (hum and hum.HipHeight or 0) + m.PrimaryPart.Size.Y / 2, 0)
		m:PivotTo(CFrame.lookAt(at + up, V3(facing.X, at.Y + up.Y, facing.Z)))
		m.Parent = workspace
		return m
	end
	function stage.riders(seats, floor)
		local out = {}
		for _, char in View.actors("Survivor") do
			local seat = seats[#out + 1]
			if seat and (char:GetAttribute("Out") or how == "Dawn" and char:GetAttribute("Alive")) and char:FindFirstChildOfClass("Humanoid") then
				char.Archivable = true
				local m = char:Clone()
				for name in m:GetAttributes() do -- or the other scripts take it for a player
					m:SetAttribute(name, nil)
				end
				for _, d in m:GetDescendants() do
					if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("Light") then
						d:Destroy()
					elseif d:IsA("BasePart") then
						d.LocalTransparencyModifier, d.CanCollide, d.CanQuery = 0, false, false
					end
				end
				m.Name = "Rider"
				m.PrimaryPart.Anchored = true
				m.Parent = workspace
				local at = stage.at(0, 0, 0)
				table.insert(out, { stage.own(m), CF(at.X, floor + m:FindFirstChildOfClass("Humanoid").HipHeight + m.PrimaryPart.Size.Y / 2, at.Z) * seat })
			end
		end
		return out
	end
	-- words and keys of the hunt have no place in it. Hud goes by itself (Eyes.shot)
	local screens = {}
	for _, name in { "Calls", "Cues", "Senses", "Warn", "WarnEdge", "Faces" } do
		local gui = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild(name)
		if gui then
			table.insert(screens, gui)
		end
	end
	local function show(on)
		for _, gui in screens do
			gui.Enabled = on
		end
	end
	function stage.each(fn)
		from = os.clock()
		RunService:BindToRenderStep("CryptidsClosing", Enum.RenderPriority.Camera.Value - 2, function()
			local t = os.clock() - from
			if mine ~= playing or not map.Parent or t > long + 0.6 or View.phase() ~= "Hunt" and View.phase() ~= "Results" then
				if mine == playing then
					RunService:UnbindFromRenderStep("CryptidsClosing")
					Eyes.shot = nil
					show(true)
				end
				for _, d in things do
					d:Destroy()
				end
				return
			end
			show(false)
			Eyes.shot = fn(t)
		end)
	end
	film(stage)
end

return Closing
