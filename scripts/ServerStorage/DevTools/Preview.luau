--[[ Tools for whoever works on this game in Studio, people and Claudes alike. The game itself
     never uses them. Run this in the command bar to put them in _G (they are gone again when
     Studio restarts):

         require(game.ServerStorage.DevTools.Preview:Clone())()

     _G.film("Yeti", 4, 1.2)    shot 4 of a film, 1.2 seconds in, as a player would see it
     _G.on("Yeti")              from now on places are measured from the middle of that map
     _G.eye(from, to, fov)      puts the edit camera at a place, looking at another
     _G.night("Yeti")           the light and air of that map at night
     _G.tidy()                  removes everything these tools made and brings back daylight
     _G.look(id, from, to, fov) the same frozen moment of that film from another place
     _G.view(who, id, from, to, fov, night)   a place on a map, by day or in its night
     _G.mine(who, seconds)      takes the camera and the sky for a while (0 gives them back)
     _G.edit(script, { { old, new }, ... })   exact changes to a script, all or nothing
     _G.export(n)               part n of every script as JSON, for tools/split_export.py ]]
local Http = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")

local V3 = Vector3.new
local Silent = "return setmetatable({}, { __index = function() return function() end end })"

return function()
	_G.from = V3(0, 900, 0) -- the stage in the sky; _G.on(id) moves this to a map

	function _G.on(id)
		_G.from = id and workspace.Maps[id]:GetPivot().Position or V3(0, 900, 0)
		return _G.from
	end

	function _G.eye(from, to, fov, wait)
		local camera = workspace.CurrentCamera
		camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, fov or 70
		local a, b = _G.from + from, _G.from + to
		local untilTime = os.clock() + (wait or 1.5)
		repeat
			camera.CFrame, camera.Focus = CFrame.lookAt(a, b), CFrame.new(b)
			task.wait()
		until os.clock() > untilTime
	end

	-- Each old text must be there exactly once, or nothing changes.
	function _G.edit(s, list)
		local src = s.Source
		for i, e in list do
			local a, b = src:find(e[1], 1, true)
			assert(a, "edit " .. i .. " not found: " .. e[1]:sub(1, 60))
			assert(not src:find(e[1], b + 1, true), "edit " .. i .. " found twice: " .. e[1]:sub(1, 60))
			src = src:sub(1, a - 1) .. e[2] .. src:sub(b + 1)
		end
		s.Source = src
	end

	-- A fresh, silent copy of the client's modules, because Studio remembers what it has required.
	local kits = {}
	function _G.kit()
		local f = Instance.new("Folder")
		ReplicatedStorage.Shared:Clone().Parent = f
		ReplicatedStorage.Cinema:Clone().Parent = f
		local c = ReplicatedStorage.Client:Clone()
		c.Parent = f
		c.Sounds.Source = Silent
		table.insert(kits, f)
		return c
	end

	-- What the modules add to the place while make runs. Somebody else can be building in the same
	-- place, so only these things are ever removed again. make must not wait.
	local Roots = { workspace, workspace.Terrain, Lighting, SoundService, StarterGui }
	local mine = {}
	local function during(make)
		local was = {}
		for _, root in Roots do
			for _, d in root:GetChildren() do
				was[d] = true
			end
		end
		local results = table.pack(make())
		for _, root in Roots do
			for _, d in root:GetChildren() do
				if not was[d] then
					table.insert(mine, d)
				end
			end
		end
		return table.unpack(results, 1, results.n)
	end
	local function clean()
		for _, d in mine do
			d:Destroy()
		end
		table.clear(mine)
	end

	-- What the game would show in this phase.
	local function stage(id, phase)
		local c = _G.kit()
		local View = require(c.View)
		local never = { Connect = function() end }
		View.player = { CharacterAdded = never, CharacterRemoving = never, GetAttribute = function() end, WaitForChild = function() return StarterGui end, FindFirstChild = function() end }
		View.phase = function() return phase end
		View.map = function() return workspace.Maps[id] end
		View.info = function() return View.Config.Cryptids[id] end
		View.left = function() return 0 end
		local values = { Phase = phase, Cryptid = id, WhiteoutUntil = 0, Dawn = false, Stage = 0 }
		View.State = { GetAttribute = function(_, k) return values[k] end }
		return c, View
	end

	function _G.night(id)
		_G.on(id)
		clean()
		return during(function()
			local c = stage(id, "Hunt")
			local Night = require(c.Night)
			for _ = 1, 40 do
				Night.step(0.1)
			end
			return Night
		end)
	end

	-- Several people or Claudes can work in one Studio window, but it has one camera and one sky.
	-- So those go round: whoever uses them keeps them for some seconds after the last call.
	local turn = { till = 0 }
	local inside, together = 0, false -- two calls at once? Then waiting here does not hold up the others
	local last -- what is on the stage
	function _G.mine(who, seconds)
		local since = os.clock()
		while turn.who and turn.who ~= who and os.clock() < turn.till do
			if not together or os.clock() - since > 60 then
				return false
			end
			task.wait(0.2)
		end
		turn.who, turn.till = who, os.clock() + (seconds or 9)
		return true
	end
	local function inTurn(who, work)
		inside += 1
		together = together or inside > 1
		local ok, result = pcall(function()
			if not _G.mine(who, 90) then
				return "BUSY: " .. tostring(turn.who) .. " has the camera. Nothing was changed."
			end
			local answer = work()
			turn.till = os.clock() + 9
			return answer
		end)
		inside -= 1
		if not ok then
			turn.till = 0
			error(result, 0)
		end
		return result
	end

	local film
	-- fresh: read the film's script again
	local function shoot(id, number, t, fresh)
		if fresh or not film or film.id ~= id then
			if film then
				film.Film.finish()
				film = nil
			end
			clean()
		end
		local shots = film and film.set.shots
		local function build()
			local c = stage(id, "Cutscene")
			local Bodies, Herd, Film, Night = require(c.Bodies), require(c.Herd), require(c.Film), require(c.Night)
			Bodies.preview, Film.mute, Film.at = true, true, 0
			local set = Film.ready(id, workspace.Maps[id])
			for _, d in workspace.Film:GetDescendants() do
				if d:IsA("BasePart") and not d:FindFirstAncestorOfClass("Accessory") then -- hats and clothes hang from the body, or they stay far away
					d.Anchored = true
				end
			end
			-- black bars, and black sides so that the picture has the shape of a player's screen
			local gui = Instance.new("ScreenGui")
			gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder = "FilmFrame", true, 99
			local size = workspace.CurrentCamera.ViewportSize
			local side = math.max(0, (1 - size.Y * 16 / 9 / size.X) / 2)
			for _, r in { { 0, 0, 1, 0.115 }, { 0, 0.885, 1, 0.115 }, { 0, 0, side, 1 }, { 1 - side, 0, side, 1 } } do
				local f = Instance.new("Frame")
				f.Position, f.Size, f.BorderSizePixel, f.BackgroundColor3 = UDim2.fromScale(r[1], r[2]), UDim2.fromScale(r[3], r[4]), 0, Color3.new()
				f.Parent = gui
			end
			gui.Parent = StarterGui
			film = { id = id, Film = Film, Bodies = Bodies, Herd = Herd, Night = Night, set = set }
			film.Night.step(0)
		end
		if not shots then
			during(build)
		end
		local F, set = film.Film, film.set
		workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
		local start = 0
		for i = 1, number - 1 do
			start += set.shots[i].long
		end
		local function step(dt)
			F.move()
			film.Bodies.step(dt)
			film.Herd.step(dt)
			F.camera(dt)
			film.Night.step(dt)
		end
		F.at = 1e6 -- away first, so the shot starts with a cut
		step(0)
		F.at = start + 0.0001
		step(0)
		local n = math.max(1, math.ceil(t / 0.045))
		for i = 1, n do
			F.at = start + t * i / n
			step(t / n)
		end
		task.wait(0.7)
		local total = 0
		for _, s in set.shots do
			total += s.long
		end
		return string.format("shot %d of %d (%.1f s), film %.1f s, words: %s", number, #set.shots, set.shots[number].long, total, F.words)
	end

	function _G.film(id, number, t, fresh)
		return inTurn(id, function()
			fresh = fresh or last ~= id
			last = id
			return shoot(id, number, t, fresh)
		end)
	end
	function _G.look(id, from, to, fov)
		return inTurn(id, function()
			if last ~= id then
				return "That film is not on the stage any more: _G.film first."
			end
			local c, camera = workspace.Maps[id]:GetPivot().Position, workspace.CurrentCamera
			camera.CFrame, camera.FieldOfView = CFrame.lookAt(c + from, c + to), fov or 40
			return "ok"
		end)
	end

	local function daylight()
		if film then
			film.Film.finish()
			film = nil
		end
		clean()
		Lighting.ClockTime, Lighting.Brightness, Lighting.ExposureCompensation, Lighting.GeographicLatitude = 14, 2, 0, 0
		Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70), Color3.fromRGB(128, 128, 128)
		Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 1, 1
		local air = Lighting:FindFirstChildOfClass("Atmosphere")
		if air then
			air.Density, air.Haze, air.Color, air.Decay = 0.3, 0, Color3.fromRGB(199, 199, 199), Color3.fromRGB(106, 112, 125)
		end
		workspace.CurrentCamera.CameraType, workspace.CurrentCamera.FieldOfView = Enum.CameraType.Fixed, 70
	end
	function _G.tidy()
		daylight()
		last = nil
		for _, f in kits do
			f:Destroy()
		end
		table.clear(kits)
	end
	function _G.view(who, id, from, to, fov, night)
		return inTurn(who, function()
			local want = who .. id .. (night and " night" or " day")
			if last ~= want then
				last = want
				daylight()
				if night then
					_G.night(id)
				end
			end
			_G.on(id)
			_G.eye(from, to, fov, 1)
			return "ok"
		end)
	end

	-- Every script in pieces that fit through one answer.
	local function groups()
		local out, cur, size, total, count = {}, {}, 0, 0, 0
		for _, root in { game.ServerScriptService, ReplicatedStorage, ServerStorage.MapBuilders, ServerStorage.CreatureBuilders, ServerStorage.DevTools, game.StarterPlayer } do
			for _, s in root:GetDescendants() do
				if s:IsA("LuaSourceContainer") then
					local item = { path = s:GetFullName(), class = s.ClassName, source = s.Source }
					local n = #Http:JSONEncode(item)
					if size + n > 88000 and #cur > 0 then
						table.insert(out, cur)
						cur, size = {}, 0
					end
					table.insert(cur, item)
					size += n
					total += #s.Source
					count += 1
				end
			end
		end
		table.insert(out, cur)
		return out, total, count
	end
	_G.exportGroups = groups
	function _G.export(n)
		return Http:JSONEncode(groups()[n])
	end
end
