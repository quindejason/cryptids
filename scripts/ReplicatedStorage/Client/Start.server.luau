-- Starts every client module and runs them in a fixed order each frame.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
if not game:IsLoaded() then
	game.Loaded:Wait()
end
local Client = script.Parent
require(Client:WaitForChild("Keys"))
local View = require(Client:WaitForChild("View"))
local Bodies = require(Client:WaitForChild("Bodies"))
local Boxes = require(Client:WaitForChild("Boxes"))
local Work = require(Client:WaitForChild("Work"))
local Burrow = require(Client:WaitForChild("Burrow"))
local Calls = require(Client:WaitForChild("Calls"))
local Chain = require(Client:WaitForChild("Chain"))
local Charms = require(Client:WaitForChild("Charms"))
local FlareThrow = require(Client:WaitForChild("FlareThrow"))
local Breath = require(Client:WaitForChild("Breath"))
local Chill = require(Client:WaitForChild("Chill"))
local Controls = require(Client:WaitForChild("Controls"))
local Cues = require(Client:WaitForChild("Cues"))
local Dev = require(Client:WaitForChild("Dev"))
local Disguise = require(Client:WaitForChild("Disguise"))
local Dive = require(Client:WaitForChild("Dive"))
local Effects = require(Client:WaitForChild("Effects"))
local Eyes = require(Client:WaitForChild("Eyes"))
local Film = require(Client:WaitForChild("Film"))
local Herd = require(Client:WaitForChild("Herd"))
local Hud = require(Client:WaitForChild("Hud"))
local Lens = require(Client:WaitForChild("Lens"))
local Naughty = require(Client:WaitForChild("Naughty"))
local Night = require(Client:WaitForChild("Night"))
local Noises = require(Client:WaitForChild("Noises"))
local Odds = require(Client:WaitForChild("Odds"))
local Prompts = require(Client:WaitForChild("Prompts"))
local Menu = require(Client:WaitForChild("Menu"))
require(Client:WaitForChild("Choice"))
local Catches = require(Client:WaitForChild("Catches"))
local Living = require(Client:WaitForChild("Living"))
local Swarm = require(Client:WaitForChild("Swarm"))
local Kept = require(Client:WaitForChild("Kept"))
local Pounce = require(Client:WaitForChild("Pounce"))
local Purse = require(Client:WaitForChild("Purse"))
local Helpers = require(Client:WaitForChild("Helpers"))
local Held = require(Client:WaitForChild("Held"))
local Hides = require(Client:WaitForChild("Hides"))
local Drag = require(Client:WaitForChild("Drag"))
local Roll = require(Client:WaitForChild("Roll"))
local Score = require(Client:WaitForChild("Score"))
local Seen = require(Client:WaitForChild("Seen"))
local Far = require(Client:WaitForChild("Far"))
local Senses = require(Client:WaitForChild("Senses"))
local Sounds = require(Client:WaitForChild("Sounds"))
local Steamer = require(Client:WaitForChild("Steamer"))
local Steps = require(Client:WaitForChild("Steps"))
local Story = require(Client:WaitForChild("Story"))
local Topples = require(Client:WaitForChild("Topples"))
require(Client:WaitForChild("Alive"))
require(Client:WaitForChild("Scent"))
local Teach = require(Client:WaitForChild("Teach"))
local Cards = require(Client:WaitForChild("Cards"))
require(Client:WaitForChild("Staff"))
local Truck = require(Client:WaitForChild("Truck"))
local Vault = require(Client:WaitForChild("Vault"))
local Usable = require(Client:WaitForChild("Usable"))
local Taps = require(Client:WaitForChild("Taps"))
local Pulls = require(Client:WaitForChild("Pulls"))
local Unseen = require(Client:WaitForChild("Unseen"))
local Warn = require(Client:WaitForChild("Warn"))

-- What a survivor carries is held in view, since their own body is hidden. Low on the left and never more than a quarter of the picture:
-- a big thing is held further off. It rocks with your steps.
local Arms = require(Client:WaitForChild("Arms"))
local held, middle, size, stride = nil, nil, nil, 0
-- It hangs on your root part meanwhile, on your own screen only. On the hand it moved along with every move of the arm that came after this was worked out: over a window sill,
-- where the arm swings through, it flew out of the picture (Brady, 29 Dec 2026: "when u vault with a bone it glitches out of hand")
local lent -- { weld, hand, C0 }
local function giveBack()
	if lent then
		if lent.weld.Parent and lent.hand.Parent then
			lent.weld.Part0, lent.weld.C0 = lent.hand, lent.at
			lent.weld:SetAttribute("Own", nil)
		end
		lent, held = nil, nil
	end
end
local function hands(dt)
	local char = View.char()
	local name = char and char:GetAttribute("Carrying")
	local item = name and char:FindFirstChild(name)
	if not (item and item.PrimaryPart and View.playing()) or char:GetAttribute("BeingKilled") or char:GetAttribute("Working") == "Fill" then -- Fill: it lies in the grave (Client/Work)
		giveBack()
		return
	end
	local weld = item.PrimaryPart:FindFirstChildOfClass("Weld")
	if weld and weld.Part0 and weld.Part0.Name ~= "HumanoidRootPart" and char:FindFirstChild("HumanoidRootPart") then
		giveBack()
		lent = { weld = weld, hand = weld.Part0, at = weld.C0 }
		weld:SetAttribute("Own", true)
		weld.Part0 = char.HumanoidRootPart
	end
	if weld and weld.Part0 then
		if held ~= item then
			held = item
			local box, extents = item:GetBoundingBox()
			middle, size = box:ToObjectSpace(item.PrimaryPart.CFrame), extents
		end
		local root = char:FindFirstChild("HumanoidRootPart")
		local speed = root and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude or 0
		stride += speed * dt * 0.55
		local rock = math.min(speed / 16, 1) * 0.06
		local far = 2.1 + size.Magnitude * 0.5
		local turn = size.X < size.Z * 0.5 and 78 or 28 -- a wheel shows its side, not its edge
		local dip = FlareThrow.dips() -- that hand throws a flare
		weld.C0 = weld.Part0.CFrame:Inverse() * workspace.CurrentCamera.CFrame * CFrame.new(0, -0.9 * far * dip, 0)
			* CFrame.new(-0.43 * far + math.sin(stride) * rock, -0.33 * far - size.Y / 2 - math.abs(math.cos(stride)) * rock, -far)
			* CFrame.Angles(0, math.rad(turn), math.sin(stride) * rock * 0.5) * middle
		if dip == 0 then -- your left hand is under it
			local low = math.max(-0.33 * far - size.Y, -0.6 * far)
			local eye = workspace.CurrentCamera.CFrame
			Arms.put("Left", (eye * CFrame.new(-0.43 * far + math.sin(stride) * rock, low - math.abs(math.cos(stride)) * rock, -far * 0.97)).Position, (eye * CFrame.new(-0.95 * far, -1.5 * far, -0.2 * far)).Position, 0.24 * far)
		end
	end
	for _, p in item:GetChildren() do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = 0
		end
	end
end

require(game:GetService("ReplicatedStorage"):WaitForChild("Cinema"):WaitForChild("Hands")).start(View, Bodies) -- first person for a monster that has hands of its own
require(script.Parent:WaitForChild("KillCam"))
Controls.start()
Effects.start()
RunService:BindToRenderStep("CryptidsTruck", Enum.RenderPriority.Camera.Value - 5, function(dt) -- before the camera, which may sit in it
	if Film.shot == 0 then -- a film moves it by itself
		Truck.step(dt, View, Sounds)
	end
end)
RunService:BindToRenderStep("CryptidsCamera", Enum.RenderPriority.Camera.Value + 5, function(dt)
	Roll.step()
	Work.look()
	Eyes.step(dt)
	Dive.step(dt)
	Charms.turn(dt)
	Hides.step(dt)
	Drag.aim()
	Topples.aim()
	hands(dt)
end)
-- Everything that asks where you look from comes after Cinema/Hands (+6) and KillCam (+7), which put a monster's camera into its eyes. Before
-- that it still hangs 15 studs behind the body: the edge marks said 10 m for somebody right in front of the claws, what was behind the monster
-- counted as in front of it, and its own light hung behind its back (28 Dec 2026).
RunService:BindToRenderStep("CryptidsSees", Enum.RenderPriority.Camera.Value + 8, function(dt)
	Night.step(dt)
	Story.step(dt)
	Warn.step(dt)
	Hud.lower = Warn.shown -- the sign has the middle, the news go below it
	Seen.step()
	Far.step()
	Hud.step(dt)
	Teach.step(dt)
	Cues.step(dt)
	Purse.step()
	Menu.step((View.phase() == "Waiting" or View.phase() == "Countdown") and not Purse.open)
	Cards.step(dt, Purse.open or Menu.open)
	Odds.step(Purse.open or Menu.open or Cards.open, dt)
	Calls.step(dt)
	Boxes.step()
	Work.step(dt)
	Lens.step(dt)
	Senses.step()
	Noises.step()
	Chill.step()
	Effects.step(dt)
	Catches.step(dt)
	Living.step(dt)
	Swarm.step(dt)
	Kept.step(dt)
	Burrow.step(dt)
	Controls.step()
	Vault.step(dt)
	Breath.step(dt)
	Prompts.step()
	Pulls.step(dt)
	Usable.step(dt)
	Taps.step()
	Unseen.step(dt)
	Steps.step(dt)
	Steamer.step(Sounds)
	Score.step(dt)
	Sounds.step(dt)
	Dev.step(dt)
	Drag.under()
	Chain.step(dt)
	Naughty.step(dt)
	Charms.step()
	FlareThrow.step(dt)
	Helpers.step(dt)
	Held.step(dt)
end)
RunService:BindToRenderStep("CryptidsDisguise", Enum.RenderPriority.Camera.Value + 9, Disguise.step)
RunService.PreSimulation:Connect(function(dt)
	Film.move()
	Drag.move()
	Bodies.step(dt)
	Pounce.shake()
	Herd.step(dt)
end)
