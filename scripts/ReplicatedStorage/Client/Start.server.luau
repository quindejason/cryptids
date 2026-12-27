-- Starts every client module and runs them in a fixed order each frame.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
if not game:IsLoaded() then
	game.Loaded:Wait()
end
local Client = script.Parent
local View = require(Client:WaitForChild("View"))
local Bodies = require(Client:WaitForChild("Bodies"))
local Boxes = require(Client:WaitForChild("Boxes"))
local Work = require(Client:WaitForChild("Work"))
local Calls = require(Client:WaitForChild("Calls"))
local Chain = require(Client:WaitForChild("Chain"))
local Charms = require(Client:WaitForChild("Charms"))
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
local Night = require(Client:WaitForChild("Night"))
local Odds = require(Client:WaitForChild("Odds"))
local Menu = require(Client:WaitForChild("Menu"))
require(Client:WaitForChild("Choice"))
require(Client:WaitForChild("Pack"))
local Purse = require(Client:WaitForChild("Purse"))
local Hides = require(Client:WaitForChild("Hides"))
local Roll = require(Client:WaitForChild("Roll"))
local Score = require(Client:WaitForChild("Score"))
local Senses = require(Client:WaitForChild("Senses"))
local Sounds = require(Client:WaitForChild("Sounds"))
local Steamer = require(Client:WaitForChild("Steamer"))
local Steps = require(Client:WaitForChild("Steps"))
local Story = require(Client:WaitForChild("Story"))
require(Client:WaitForChild("Topples"))
local Truck = require(Client:WaitForChild("Truck"))
local Vault = require(Client:WaitForChild("Vault"))
local Warn = require(Client:WaitForChild("Warn"))

-- What a survivor carries is held in view, since their own body is hidden. Low on the left and never more than a quarter of the picture:
-- a big thing is held further off. It rocks with your steps.
local Arms = require(Client:WaitForChild("Arms"))
local held, middle, size, stride = nil, nil, nil, 0
local function hands(dt)
	local char = View.char()
	local name = char and char:GetAttribute("Carrying")
	local item = name and char:FindFirstChild(name)
	if not (item and item.PrimaryPart and View.playing()) then
		return
	end
	local weld = item.PrimaryPart:FindFirstChildOfClass("Weld")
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
		weld.C0 = weld.Part0.CFrame:Inverse() * workspace.CurrentCamera.CFrame
			* CFrame.new(-0.43 * far + math.sin(stride) * rock, -0.33 * far - size.Y / 2 - math.abs(math.cos(stride)) * rock, -far)
			* CFrame.Angles(0, math.rad(turn), math.sin(stride) * rock * 0.5) * middle
		if not View.working then -- your left hand is under it
			local low = math.max(-0.33 * far - size.Y, -0.6 * far)
			local eye = workspace.CurrentCamera.CFrame
			Arms.put("Left", (eye * CFrame.new(-0.43 * far + math.sin(stride) * rock, low - math.abs(math.cos(stride)) * rock, -far * 0.97)).Position, (eye * CFrame.new(-0.95 * far, -1.5 * far, -0.2 * far)).Position, 0.24 * far)
		end
	end
	for _, p in item:GetChildren() do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = View.working and 1 or 0 -- Client/Work shows its own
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
	Eyes.step(dt)
	Dive.step(dt)
	Charms.turn(dt)
	Hides.step(dt)
	hands(dt)
	Night.step(dt)
	Story.step(dt)
	Warn.step(dt)
	Hud.edge = Odds.edge
	Hud.lower = Warn.shown -- the sign has the middle, the news go below it
	Hud.step(dt)
	Cues.step(dt)
	Purse.step()
	Menu.step(View.phase() == "Waiting" or View.phase() == "Countdown", Purse.open)
	Odds.step(Purse.open or Menu.open)
	Calls.step()
	Boxes.step()
	Work.step(dt)
	Lens.step(dt)
	Senses.step()
	Effects.step(dt)
	Controls.step()
	Vault.step()
	Steps.step(dt)
	Steamer.step(Sounds)
	Score.step(dt)
	Sounds.step(dt)
	Dev.step(dt)
end)
RunService:BindToRenderStep("CryptidsChain", Enum.RenderPriority.Camera.Value + 8, function(dt)
	Chain.step(dt)
	Charms.step()
end) -- after Cinema/Hands (+6) and KillCam (+7) have put the camera where he really looks from
RunService:BindToRenderStep("CryptidsDisguise", Enum.RenderPriority.Camera.Value + 9, Disguise.step)
RunService.PreSimulation:Connect(function(dt)
	Film.move()
	Bodies.step(dt)
	Herd.step(dt)
end)
