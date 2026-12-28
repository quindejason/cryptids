--!nocheck
--[[ The case sheets on the hall's end wall say what Shared/Config says now.
     Runs only while editing, on a hall that is already laid, whenever a monster's Name, Place or Case line has changed:
       require(ServerStorage.CinemaBuilders.HallSheets:Clone())()
     CinemaBuilders/Archive writes the sheets once, when the hall is laid. After that they kept old words: on 28 Dec 2026 El Silbón's sheet still said his
     whistle sounds far when he is close (Brady's rule of that day says the opposite), and its name and place had broken letters ("EL SILBÃ³N").
     This changes three lines of text on each sheet, the room the last of them has, and the stamp: where it sits, and OPEN or SEALED by whether the monster is in the draw (Config.pool). Nothing else. It returns what it changed, one line a sheet. ]]
local Config = require(game:GetService("ReplicatedStorage").Shared.Config:Clone())
local TYPE, RED = "rbxasset://fonts/families/SpecialElite.json", Color3.fromRGB(146, 30, 24) -- as in CinemaBuilders/Archive
local CAPITALS = { ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ñ"] = "Ñ", ["ó"] = "Ó", ["ú"] = "Ú", ["ü"] = "Ü" } -- string.upper leaves these small

return function()
	local hall = workspace.Lobby.Hall
	local done = {}
	for id, info in Config.Cryptids do
		local sheet = hall:FindFirstChild("Case" .. id)
		local gui = sheet and sheet:FindFirstChildWhichIsA("SurfaceGui")
		if gui then
			local changed = {}
			local function set(y, text, fit)
				for _, l in gui:GetChildren() do
					if l:IsA("TextLabel") and math.abs(l.Position.Y.Scale - y) < 0.004 then
						if l.Text ~= text then
							l.Text = text
							table.insert(changed, text)
						end
						if fit and not l:FindFirstChildWhichIsA("UITextSizeConstraint") then -- as in Archive: smaller letters before anything is cut off
							local c = Instance.new("UITextSizeConstraint")
							c.MaxTextSize, c.MinTextSize = l.TextSize, 13
							c.Parent = l
							l.TextScaled = true
							table.insert(changed, "(fits now)")
						end
						if fit then
							l.Size = UDim2.fromScale(0.86, 0.135) -- ends where the stamp begins
						end
					end
				end
			end
			set(0.163, (string.gsub(string.upper(info.Name), utf8.charpattern, CAPITALS)))
			set(0.25, info.Place)
			set(0.745, info.Case, true)
			local open = false -- in the draw? If not, the sheet is stamped SEALED like its file in the menu (Client/Purse)
			for _, k in Config.pool() do
				open = open or k == id
			end
			for _, i in gui:GetChildren() do
				if i:IsA("ImageLabel") and i.Rotation == -8 then -- the stamp OPEN, a little lower: clear of the words
					i.Name, i.Position = "Open", UDim2.fromOffset(222, 453)
					if i.Visible ~= open then
						i.Visible = open
						table.insert(changed, open and "(open now)" or "(sealed now)")
					end
				end
			end
			local sealed = gui:FindFirstChild("Sealed")
			if sealed and sealed.Size ~= UDim2.fromOffset(142, 50) then -- an older size: drawn again
				sealed:Destroy()
				sealed = nil
			end
			if not sealed then -- as CinemaBuilders/Archive draws it. Always there; Game/Hall shows one of the two when a server starts
				local f = Instance.new("Frame")
				f.Name, f.BackgroundTransparency, f.Position, f.Size, f.Rotation = "Sealed", 1, UDim2.fromOffset(222, 456), UDim2.fromOffset(142, 50), -8
				local stroke = Instance.new("UIStroke")
				stroke.Color, stroke.Transparency, stroke.Thickness, stroke.Parent = RED, 0.3, 3, f
				local corner = Instance.new("UICorner")
				corner.CornerRadius, corner.Parent = UDim.new(0, 4), f
				local l = Instance.new("TextLabel")
				l.BackgroundTransparency, l.Size, l.FontFace, l.TextSize, l.TextColor3, l.TextTransparency, l.Text = 1, UDim2.fromScale(1, 1), Font.new(TYPE, Enum.FontWeight.Bold), 33, RED, 0.22, "SEALED"
				l.Parent = f
				f.Parent = gui
				sealed = f
				table.insert(changed, "(has a SEALED stamp now)")
			end
			sealed.Visible = not open
			if #changed > 0 then
				table.insert(done, id .. ": " .. table.concat(changed, " | "))
			end
		end
	end
	return done
end
