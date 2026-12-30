--[[ A monster's ability has caught somebody: a sign for the monster alone, that is nothing like the mark of a blow (Brady, 30 Dec 2026: "sum sort of indicator u hit someone with it, but not
     the same as the actual damage hit marker cuz then ppl will get confused"). Three things: whoever was caught wears an outline in the ability's look that drains away for exactly as long as it
     lasts, the ability's button says how many it was, and one low sound.
     Only on people it can see at that moment, never through a wall ("make sure it doesn't highlight them thru walls"): the outline is hidden by what stands before it, and goes out behind it.
     It reads what the server already tells everybody (ChilledUntil, SlowedUntil, WhiteoutUntil) and changes nothing in the game. Krampus's chain and the Skinwalker's leap show by themselves. ]]
local View = require(script.Parent.View)
local Sounds = require(script.Parent.Sounds)
local Hud = require(script.Parent.Hud)
local Cryptids, State = View.Config.Cryptids, View.State
local rgb = Color3.fromRGB
local SMOKE, SPARK = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local WAVE = 1.6 -- seconds in which everybody it catches belongs to the same go

-- until: when it ends for this one. full: how long it lasts. fill: how much of the body is tinted. bits: what flies off them
local Kinds = {
	ElSilbon = { button = "Second", full = Cryptids.ElSilbon.Second.Slow, line = rgb(168, 218, 255), fill = rgb(120, 190, 255), much = 0.6, shiver = true, far = 90, ends = function(s) return s:GetAttribute("ChilledUntil") end },
	Bigfoot = { button = "Ability", full = Cryptids.Bigfoot.Ability.Slow, line = rgb(214, 196, 160), fill = rgb(120, 104, 80), much = 0.6, far = 90, bits = { SMOKE, rgb(176, 158, 128), 0.8, 2.6, -3, 0.55 }, ends = function(s) return s:GetAttribute("SlowedUntil") end },
	Yeti = { button = "Ability", line = rgb(236, 246, 255), fill = rgb(214, 232, 250), much = 0.66, far = 60, bits = { SPARK, rgb(240, 248, 255), 0.28, 0.06, -9, 0.1 }, ends = function() return State:GetAttribute("WhiteoutUntil") end },
}

local Caught = {}
local on = {} -- somebody caught -> what they wear
local go = { at = 0, count = 0 }
local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true

local function sees(s, far)
	local eye = workspace.CurrentCamera.CFrame.Position
	if s:GetAttribute("Hiding") or (s.PrimaryPart.Position - eye).Magnitude > far or View.smoked() > 0.3 then
		return false
	end
	for _, up in { 1.4, -0.6 } do
		if not workspace:Raycast(eye, s.PrimaryPart.Position + Vector3.new(0, up, 0) - eye, ray) then
			return true
		end
	end
	return false
end

local function off(s)
	local w = on[s]
	on[s] = nil
	w.skin:Destroy()
	if w.dust then
		w.dust.Enabled = false
		game:GetService("Debris"):AddItem(w.dust, 1.5)
	end
end

local function wear(s, kind, t, ends)
	local w = { ends = ends, full = math.max(kind.full or 0, ends - t), show = 0, at = 0 }
	w.skin = View.make("Highlight", { Name = "Caught", Adornee = s, FillColor = kind.fill, OutlineColor = kind.line, FillTransparency = 1, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false }, s)
	local b = kind.bits
	if b then
		w.dust = View.make("ParticleEmitter", {
			Name = "CaughtBits", Texture = b[1], Color = ColorSequence.new(b[2]), LightInfluence = 0.6, Rate = 0, Lifetime = NumberRange.new(0.6, 1.1), Drag = 3, Speed = NumberRange.new(2, 6),
			SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, b[5], 0), Rotation = NumberRange.new(0, 360), Size = NumberSequence.new(b[3], b[4]),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, b[6]), NumberSequenceKeypoint.new(1, 1) }),
		}, s.PrimaryPart)
	end
	on[s] = w
	return w
end

function Caught.step(dt)
	local id = State:GetAttribute("Cryptid")
	local kind = View.role() == "Cryptid" and View.playing() and View.hunting() and Kinds[id]
	local t, seen, new = workspace:GetServerTimeNow(), {}, 0
	if kind then
		ray.FilterDescendantsInstances = View.actors()
		for _, s in View.actors("Survivor") do
			local ends = kind.ends(s) or 0
			if ends <= t or s:GetAttribute("Alive") ~= true or s:GetAttribute("BeingKilled") then
				continue
			end
			seen[s] = true
			local w = on[s]
			if not w or ends > w.ends + 0.05 then -- caught, or caught again. In the first hunt the cold is made longer bit by bit: that is no new catch
				if not w or ends - t > w.full * 0.9 then
					new += 1
				end
				if w then
					w.ends, w.full = ends, math.max(w.full, ends - t)
				else
					w = wear(s, kind, t, ends)
				end
			end
			if os.clock() > w.at then
				w.at = os.clock() + 0.08
				w.sees = sees(s, kind.far)
			end
			w.show = w.sees and View.ease(w.show, 1, 14, dt) or 0 -- out at once behind a wall
			local left = math.clamp((ends - t) / w.full, 0, 1)
			local pulse = kind.shiver and 0.12 * math.sin(os.clock() * 34) * left or 0
			w.skin.Enabled = w.show > 0.02
			w.skin.OutlineTransparency = 1 - w.show * math.clamp(0.15 + 0.85 * left + pulse, 0, 1)
			w.skin.FillTransparency = 1 - w.show * (1 - kind.much) * left
			if w.dust then
				w.dust.Rate = w.sees and 16 * left or 0
			end
		end
	end
	for s in on do
		if not seen[s] then
			off(s)
		end
	end
	if new > 0 then
		if os.clock() - go.at > WAVE then
			go.at, go.count = os.clock(), 0
			Sounds.hit("Boom", 0.5, { speed = 0.6 }) -- deep and soft, once for all of them: a blow is a sharp one
		end
		go.count += new
		Hud.caught(kind.button, go.count, kind.line)
	end
end

return Caught
