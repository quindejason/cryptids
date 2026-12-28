--!nocheck
--[[ The case sheets on the hall's end wall say what Shared/Config says now.
     Runs only while editing, on a hall that is already laid, whenever a monster's Name, Place or Case line has changed:
       require(ServerStorage.CinemaBuilders.HallSheets:Clone())()
     CinemaBuilders/Archive writes the sheets once, when the hall is laid. After that they kept old words: on 28 Dec 2026 El Silbón's sheet still said his
     whistle sounds far when he is close (Brady's rule of that day says the opposite), and its name and place had broken letters ("EL SILBÃ³N").
     This changes three lines of text on each sheet, the room the last of them has, and where the stamp sits, and nothing else. It returns what it changed, one line a sheet. ]]
local Config = require(game:GetService("ReplicatedStorage").Shared.Config:Clone())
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
			for _, i in gui:GetChildren() do
				if i:IsA("ImageLabel") and i.Rotation == -8 then -- the stamp OPEN, a little lower: clear of the words
					i.Position = UDim2.fromOffset(222, 453)
				end
			end
			if #changed > 0 then
				table.insert(done, id .. ": " .. table.concat(changed, " | "))
			end
		end
	end
	return done
end
