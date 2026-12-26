--[[ The Wendigo with somebody else's voice. It sounds like that person, until you see who is speaking (Brady, 25 Dec 2026:
     "ONLY IF YOU SEE HIM it gets creepily distorted"). Decided on every screen by itself: the one who looks at it hears it
     break, the one next to them who doesn't hears a friend.
       Mimic.seen()                  0 I can't see it .. 1 I can. On the picture, nothing solid in between, not lost in the snow
       Mimic.wire(p, into, amount)   p = the AudioPlayer. amount() = 0 as it was recorded .. 1 broken, asked every frame
     Broken = the person is still in there. Two layers of the same recording: one that trembles and slides off its own pitch,
     and one an octave lower, a moment late and torn. The words get dragged out, and it gets stuck on them. ]]
local RunService = game:GetService("RunService")
local View = require(script.Parent.View)
local Storm = require(View.State.Parent.Shared.Storm)

local Mimic = {}
local CLEAR, THICK = 95, 30 -- how far it can be made out in a lull, and in the worst gust
local IN, OUT = 9, 2.6 -- how quickly it breaks, and comes back

local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Exclude
ray.RespectCanCollide = true

local function visible()
	local monster = View.cryptid()
	local head = monster and monster:FindFirstChild("Head")
	if not head or View.role() == "Cryptid" then
		return false
	end
	local camera = workspace.CurrentCamera
	local eye = camera.CFrame.Position
	if (head.Position - eye).Magnitude > CLEAR - (CLEAR - THICK) * Storm.gust() then
		return false
	end
	ray.FilterDescendantsInstances = View.actors()
	for _, name in { "Head", "UpperTorso", "LowerTorso" } do
		local part = monster:FindFirstChild(name)
		if part then
			local at, on = camera:WorldToViewportPoint(part.Position)
			if on and at.Z > 0 and not workspace:Raycast(eye, part.Position - eye, ray) then
				return true
			end
		end
	end
	return false
end

local sight, asked, saw = 0, 0, false
RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	if now - asked > 0.1 then
		asked = now
		saw = View.State:GetAttribute("Cryptid") == "Wendigo" and View.hunting() and visible()
	end
	sight = saw and math.min(1, sight + dt * IN) or math.max(0, sight - dt * OUT)
end)
function Mimic.seen()
	return sight
end

local function wire(from, to)
	local w = Instance.new("Wire")
	w.SourceInstance, w.TargetInstance, w.Parent = from, to, to
end

function Mimic.wire(p, into, amount)
	local home = p.Parent
	local function part(class, props, from)
		local i = View.make(class, props, home)
		wire(from, i)
		return i
	end
	local clean = part("AudioFader", { Volume = 1 }, p)
	wire(clean, into)

	local slide = part("AudioPitchShifter", { Pitch = 0.86 }, p)
	local shiver = part("AudioTremolo", { Frequency = 19, Depth = 0.6 }, slide)
	local double = part("AudioFlanger", { Rate = 0.7, Depth = 0.8, Mix = 0.6 }, shiver)

	local deep = part("AudioPitchShifter", { Pitch = 0.5 }, p)
	local late = part("AudioEcho", { DelayTime = 0.055, Feedback = 0, DryLevel = -80, WetLevel = 0 }, deep)
	local torn = part("AudioDistortion", { Level = 0.5 }, late)
	local under = part("AudioFader", { Volume = 0.5 }, torn)

	local throat = part("AudioReverb", { DecayTime = 1.1, WetLevel = -7, DryLevel = 0 }, double)
	wire(under, throat)
	local broken = part("AudioFader", { Volume = 0 }, throat)
	wire(broken, into)

	local speed, stuck, again, seed = nil, 0, 0, math.random() * 99
	local loop
	loop = RunService.RenderStepped:Connect(function()
		if not p.Parent then
			loop:Disconnect()
			return
		end
		local k, now = math.clamp(amount(), 0, 1), os.clock()
		-- a little of the person stays, so that the words can still be understood. Measured: as loud as the unbroken voice
		clean.Volume, broken.Volume = math.max(math.cos(k * math.pi / 2), 0.3), 0.62 * math.sin(k * math.pi / 2)
		if k <= 0 or not p.IsPlaying then
			if speed then
				p.PlaybackSpeed, speed = speed, nil
			end
			return
		end
		speed = speed or p.PlaybackSpeed
		p.PlaybackSpeed = speed * (1 - 0.24 * k)
		slide.Pitch = 0.86 + 0.13 * math.noise(now * 2.3, seed)
		shiver.Frequency = 17 + 9 * math.noise(now * 1.1, seed + 40)
		if k > 0.6 and now > stuck then -- it gets stuck on a piece of a word, two or three times
			if again > 0 then
				again -= 1
				p.TimePosition = math.max(0, p.TimePosition - 0.085)
				stuck = now + 0.11
			else
				again = math.random(2, 3)
				stuck = now + 0.25 + 0.3 * math.random()
			end
		end
	end)
end

return Mimic
