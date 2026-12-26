-- Starts every client module and runs them in a fixed order each frame.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
if not game:IsLoaded() then
	game.Loaded:Wait()
end
local Client = script.Parent
local View = require(Client:WaitForChild("View"))
local Bodies = require(Client:WaitForChild("Bodies"))
local Calls = require(Client:WaitForChild("Calls"))
local Chain = require(Client:WaitForChild("Chain"))
local Controls = require(Client:WaitForChild("Controls"))
local Dev = require(Client:WaitForChild("Dev"))
local Effects = require(Client:WaitForChild("Effects"))
local Eyes = require(Client:WaitForChild("Eyes"))
local Film = require(Client:WaitForChild("Film"))
local Herd = require(Client:WaitForChild("Herd"))
local Hud = require(Client:WaitForChild("Hud"))
local Lens = require(Client:WaitForChild("Lens"))
local Night = require(Client:WaitForChild("Night"))
local Odds = require(Client:WaitForChild("Odds"))
local Roll = require(Client:WaitForChild("Roll"))
local Score = require(Client:WaitForChild("Score"))
local Senses = require(Client:WaitForChild("Senses"))
local Sounds = require(Client:WaitForChild("Sounds"))
local Steamer = require(Client:WaitForChild("Steamer"))
local Steps = require(Client:WaitForChild("Steps"))
local Story = require(Client:WaitForChild("Story"))
local Truck = require(Client:WaitForChild("Truck"))
local Vault = require(Client:WaitForChild("Vault"))
local Warn = require(Client:WaitForChild("Warn"))

-- What a survivor carries is held in view, since their own body is hidden.
local function hands()
	local char = View.char()
	local name = char and char:GetAttribute("Carrying")
	local item = name and char:FindFirstChild(name)
	if not (item and item.PrimaryPart and View.playing()) then
		return
	end
	local weld = item.PrimaryPart:FindFirstChildOfClass("Weld")
	if weld and weld.Part0 then
		weld.C0 = weld.Part0.CFrame:Inverse() * workspace.CurrentCamera.CFrame * CFrame.new(-0.85, -1.4, -2.5) * CFrame.Angles(0, math.rad(20), 0)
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
	Eyes.step(dt)
	hands()
	Night.step(dt)
	Story.step(dt)
	Warn.step(dt)
	Hud.lower = Warn.shown -- the sign has the middle, the news go below it
	Hud.step(dt)
	Odds.step()
	Calls.step()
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
RunService:BindToRenderStep("CryptidsChain", Enum.RenderPriority.Camera.Value + 8, Chain.step) -- after Cinema/Hands (+6) and KillCam (+7) have put the camera where he really looks from
RunService.PreSimulation:Connect(function(dt)
	Film.move()
	Bodies.step(dt)
	Herd.step(dt)
end)
