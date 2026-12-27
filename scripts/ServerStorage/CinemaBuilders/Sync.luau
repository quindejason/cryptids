--!nocheck
--[[ Brings scripts from the repo into the place. art/source/tools/push.py packs them into one model file, which is uploaded; this puts each
     one where its name says. A script that was changed in Studio in the meantime is left alone and reported.
     Runs only while editing:   require(this:Clone())(folder, "2026-12-24_what")   with folder = the uploaded model. ]]
local ServerStorage = game:GetService("ServerStorage")

local function sum(t)
	t = t:gsub("\r\n", "\n"):match("^%s*(.-)%s*$")
	local v = 0
	for i = 1, #t do
		v = (v * 31 + t:byte(i)) % 2147483648
	end
	return v
end

return function(pack, backup)
	local out, kept = {}, nil
	for _, m in pack:GetDescendants() do
		local file, old, class = m.Name:match("^(.-)|(%S+) (%S+)$") -- the file, what the place should have now, what it is
		if not (file and m:IsA("ModuleScript")) then
			continue
		end
		local path = file:gsub("%.server%.luau$", ""):gsub("%.client%.luau$", ""):gsub("%.luau$", "")
		local at, names = game, path:split("/")
		for i = 1, #names - 1 do
			local nextOne = at == game and game:GetService(names[i]) or at:FindFirstChild(names[i])
			if not nextOne then
				nextOne = Instance.new("Folder")
				nextOne.Name, nextOne.Parent = names[i], at
			end
			at = nextOne
		end
		local s = at:FindFirstChild(names[#names])
		if s and sum(s.Source) == sum(m.Source) then
			table.insert(out, "same     " .. path)
		elseif s and tostring(sum(s.Source)) ~= old then
			table.insert(out, "CHANGED IN STUDIO, left alone: " .. path)
		else
			if s then
				if not kept then
					kept = ServerStorage:FindFirstChild("Backup_" .. backup) or Instance.new("Folder")
					kept.Name, kept.Parent = "Backup_" .. backup, ServerStorage
				end
				local name = path:gsub("/", ".")
				if not kept:FindFirstChild(name) then
					local copy = Instance.new("ModuleScript")
					copy.Name, copy.Source, copy.Parent = name, s.Source, kept
				end
			else
				s = Instance.new(class)
				s.Name, s.Parent = names[#names], at
			end
			s.Source = m.Source
			table.insert(out, "written  " .. path)
		end
	end
	return table.concat(out, "\n")
end
