--[[ The hall, on the screen: sitting down, and the chess table (the server's side and the rules of who may: Game/Hall).
     Hall.step(dt, quiet) every frame, from Client/Purse.step. quiet: a file lies on the screen, nothing is asked meanwhile.
     Hall.busy: somebody sits at the board. The hall's edges (Client/Purse, Client/Odds) are put away meanwhile.

     Sitting down: close to a free seat one line says so, with its key (E, X on a gamepad, a tap on a phone). Getting up is a jump.
     Nobody is asked while they watch a round or are picked for one.

     The notices (tag HallSign, attribute Ask: "Group" or "Plus"; the words are Shared/Files.Signs). Close to one the same line asks.
     "Join the group" shows Roblox's own question; whether they are in it, and what they get for it, the server finds out by itself.
     Whoever is in the group, or is a member of Roblox Plus already, is not asked.

     The glass cases (tag HallKnock): "Knock on the glass". Everybody near hears it. After three knocks something may knock back.
     The typewriter (tag HallType): "Type a line". Everybody near hears the keys; whoever typed reads the line on a slip of paper:
     one of the archive's own notes, or the warning of a monster that is in the draw (Config's Case, so it is never out of date).

     The board. The men are not in the place: every screen sets them up from ReplicatedStorage.ChessMen and moves them when the table's
     attribute Board changes, so a move glides, and whoever only walks by sees the game too. Whoever sits at it looks down at the board
     (Eyes.shot, the same hook as the last picture of a round, so the round's screen is off meanwhile) and plays with a click or a tap:
     first the man, then where to. On a gamepad the cross moves a frame over the squares, X takes and sets down, B gets up.
     What is allowed comes from the server (attribute Moves). Nothing is decided here. ]]
local CollectionService = game:GetService("CollectionService")
local GroupService = game:GetService("GroupService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local View = require(script.Parent.View)
local Eyes = require(script.Parent.Eyes)
local Sounds = require(script.Parent.Sounds)
local Files = require(ReplicatedStorage.Shared.Files)

local Hall = { busy = false }
local V3, CF = Vector3.new, CFrame.new
local NEAR = 7 -- studs: so close to a seat it is offered
local GLIDE = 0.32 -- seconds a man takes from square to square
local NAMES = { P = "Pawn", N = "Knight", B = "Bishop", R = "Rook", Q = "Queen", K = "King" }
local ORDER = "QRBNP" -- how the taken men are laid out, the heavy ones first
local FULL = { P = 8, N = 2, B = 2, R = 2, Q = 1 }
local EYE = { V3(0, 3.3, -2.3), V3(0, 0, -0.8) } -- where white's eyes are over the board, and what they look at. Black's: the other side.
-- Close: the board fills the height between the upper edge and the line at the bottom, or a finger on a phone cannot hit a square

local remote
local gui = View.screen("Hall", 6)

-- One line at the bottom: what can be done here, and its key. The whole line can be tapped.
-- It stands over the hall's waiting card (Client/Hud: 128 high times its scale, 30 from the lower edge), on a phone too: measured 28 Dec 2026
local ask = View.group(gui, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0.785, -36), UDim2.fromOffset(320, 48), 0.8)
ask.Visible = false
local askButton = View.make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, ask)
View.shade(View.frame(askButton, { Size = UDim2.fromScale(1, 1) }), "Both", 22, 0.25)
local askRow = View.frame(askButton, { Size = UDim2.fromScale(1, 1) })
View.make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, askRow)
local askCap, askKey = View.key(askRow, 26, {})
local askWords = View.say(askRow, 22, { LayoutOrder = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30), TextWrapped = false })

-- At the board: whose move it is
local says = View.group(gui, Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0.785, -32), UDim2.fromOffset(560, 70), 0.8) -- under the line that says how to get up: above the board the far men stand
says.Visible = false
View.shade(View.frame(says, { Size = UDim2.fromScale(1, 1) }), "Both", 22, 0.25)
local saysBig = View.say(says, 30, { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 36), TextWrapped = false })
local saysSmall = View.tag(says, 15, { Position = UDim2.fromOffset(0, 44), Size = UDim2.new(1, 0, 0, 18), TextTransparency = 0.3, TextWrapped = false })

-- What the typewriter wrote: a slip of paper over the bottom line
local slip = View.group(gui, Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0.66, -40), UDim2.fromOffset(540, 96), 0.62)
slip.Visible = false
local slipPaper = View.image(slip, View.Art.Scrap, { Size = UDim2.fromScale(1, 1), Rotation = -0.6 })
local slipWords = View.text(slipPaper, 17, {
	Position = UDim2.fromOffset(34, 14), Size = UDim2.new(1, -68, 1, -28), TextColor3 = View.Ink, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, TextWrapped = true, Text = "",
})
local NOTES = { -- the archive's own (the broken case and the wet feet stand in the hall: CinemaBuilders/Archive)
	"PLEASE DO NOT KNOCK ON THE GLASS.",
	"CASE 8 WAS LOCKED FROM THE OUTSIDE. IT IS OPEN.",
	"CASE 6 IS EMPTY. NOBODY SIGNED FOR IT.",
	"THE FLOOR BY THE MIDDLE CASE IS WET AGAIN.",
	"NIGHT WATCH: NOBODY HAS SIGNED OUT.",
}
local typing = 0 -- counts up with every line, so an old one stops
local lastNote = 0
local function typeLine() -- which line comes out: first the warnings about tonight's monsters, then the notes, and round again
	local lines = {}
	for _, id in View.Config.pool() do
		local info = View.Config.Cryptids[id]
		if info and info.Case then
			table.insert(lines, (string.gsub(string.upper(info.Name), utf8.charpattern, { ["ñ"] = "Ñ", ["ó"] = "Ó" })) .. ". " .. info.Case) -- string.upper leaves ó small
		end
	end
	for _, note in NOTES do
		table.insert(lines, note)
	end
	lastNote = lastNote % #lines + 1
	return lines[lastNote]
end
local function typed(where, mine) -- somebody types: the keys for everybody, the paper for whoever did it
	local text = mine and typeLine() or nil
	local long = text and utf8.len(text) or 40
	local took = math.clamp(long / 24, 1.2, 4)
	local keys = math.floor(took / 0.11)
	local rng = Random.new()
	for i = 0, keys - 1 do
		if rng:NextNumber() < 0.82 then -- a typist is never even
			task.delay(i * 0.11 + rng:NextNumber(0, 0.04), Sounds.at, "Type", where, 0.5, 42, rng:NextNumber(0.94, 1.08))
		end
	end
	if not text then
		return
	end
	typing += 1
	local mineNow = typing
	slip.Visible, slipWords.Text, slipWords.MaxVisibleGraphemes = true, text, 0
	task.spawn(function()
		local t0 = os.clock()
		while typing == mineNow and os.clock() - t0 < took do
			slipWords.MaxVisibleGraphemes = math.floor((os.clock() - t0) / took * long)
			task.wait()
		end
		if typing == mineNow then
			slipWords.MaxVisibleGraphemes = -1
			task.wait(5)
		end
		if typing == mineNow then
			slip.Visible = false
		end
	end)
end

local context = View.make("InputContext", { Name = "HallKeys", Enabled = false, Priority = 20 }, script)
local function action(name, ...)
	local a = View.make("InputAction", { Name = name }, context)
	for _, key in { ... } do
		View.make("InputBinding", { KeyCode = key }, a)
	end
	return a
end
local doIt = action("Do", Enum.KeyCode.E, Enum.KeyCode.ButtonX) -- sit down, or at the board: take and set down
local getUp = action("Up", Enum.KeyCode.ButtonB)
local cross = {
	{ action("Left", Enum.KeyCode.DPadLeft), -1, 0 }, { action("Right", Enum.KeyCode.DPadRight), 1, 0 },
	{ action("Ahead", Enum.KeyCode.DPadUp), 0, 1 }, { action("Back", Enum.KeyCode.DPadDown), 0, -1 },
}

-- The table
local chess -- { model, board, square, men = { [square] = man }, lying = {}, marks = {} }
local folder
local function world()
	if not folder or not folder.Parent then
		folder = View.make("Folder", { Name = "ChessMenHere" }, workspace)
	end
	return folder
end
local function squareAt(square) -- where a man on that square stands
	local file, rank = (square - 1) % 8 + 1, (square - 1) // 8 + 1
	return chess.board.CFrame * CF((4.5 - file) * chess.square, 0.01, (rank - 4.5) * chess.square)
end
local function set(man, cf)
	man.cf = cf
	for part, at in man.parts do
		part.CFrame = cf * at
	end
end
local function make(letter, scale) -- one man of the kit, standing nowhere yet
	local kit = ReplicatedStorage:FindFirstChild("ChessMen")
	local from = kit and kit:FindFirstChild(NAMES[string.upper(letter)] .. (letter == string.upper(letter) and "W" or "B"))
	if not from then
		return nil
	end
	local model = View.make("Model", { Name = from.Name })
	local parts = {}
	for _, p in from:GetChildren() do
		local at = p:IsA("BasePart") and p:GetAttribute("At")
		if typeof(at) == "CFrame" then
			local c = p:Clone()
			c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch = true, false, false, false
			if scale then
				c.Size, at = p.Size * scale, CF(at.Position * scale) * at.Rotation
			end
			parts[c] = at
			c.Parent = model
		end
	end
	model.Parent = world()
	return { letter = letter, model = model, parts = parts }
end
local function plate(name, size, color, clear, round) -- something flat that lies on a square
	local p = View.make("Part", {
		Name = name, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.SmoothPlastic,
		Color = color, Transparency = 1, Size = round and V3(0.012, size, size) or V3(size, 0.012, size), Shape = round and Enum.PartType.Cylinder or Enum.PartType.Block,
	}, world())
	return { part = p, clear = clear, round = round }
end
local function lay(mark, square) -- nil takes it away
	mark.part.Transparency = square and mark.clear or 1
	if square then
		mark.part.CFrame = squareAt(square) * CF(0, 0.008, 0) * (mark.round and CFrame.Angles(0, 0, math.pi / 2) or CF())
	end
end

local function taken(text) -- the men that are gone lie beside the board, on the side of whoever took them
	local key = {}
	for _, white in { true, false } do
		for i = 1, #ORDER do
			local letter = ORDER:sub(i, i)
			local on = select(2, text:sub(1, 64):gsub(white and letter or string.lower(letter), ""))
			table.insert(key, math.max(0, FULL[letter] - on))
		end
	end
	local now = table.concat(key, ",")
	if now == chess.lyingKey then
		return
	end
	chess.lyingKey = now
	for _, man in chess.lying do
		man.model:Destroy()
	end
	table.clear(chess.lying)
	for s, white in { true, false } do -- white's lost men lie on black's side
		local strip = chess.model:FindFirstChild(white and "TakenBlack" or "TakenWhite")
		local list = {}
		for i = 1, #ORDER do
			for _ = 1, key[(s - 1) * #ORDER + i] do
				table.insert(list, white and ORDER:sub(i, i) or string.lower(ORDER:sub(i, i)))
			end
		end
		local step = math.min(0.2, (strip and strip.Size.Z - 0.2 or 2.4) / math.max(#list, 1))
		for i, letter in list do
			local man = strip and make(letter, 0.7)
			if man then
				set(man, strip.CFrame * CF(0, 0.01, (i - (#list + 1) / 2) * step))
				table.insert(chess.lying, man)
			end
		end
	end
end

local function sync() -- the men, as the table's attribute Board says. Whoever only has to change squares glides there
	local text = chess.model:GetAttribute("Board")
	if type(text) ~= "string" or #text < 65 or not ReplicatedStorage:FindFirstChild("ChessMen") then
		return
	end
	local loose, wanted = {}, {}
	for square = 1, 64 do
		local letter, man = text:sub(square, square), chess.men[square]
		if man and man.letter ~= letter then
			chess.men[square] = nil
			table.insert(loose, man)
			man = nil
		end
		if letter ~= "." and not man then
			table.insert(wanted, square)
		end
	end
	local moved = false
	for _, square in wanted do
		local letter, man = text:sub(square, square), nil
		for i, l in loose do
			if l.letter == letter then
				man = table.remove(loose, i)
				break
			end
		end
		if man then
			man.from, man.to, man.t = man.cf, squareAt(square), 0
			moved = true
		else
			man = make(letter)
			if man then
				set(man, squareAt(square))
			end
		end
		chess.men[square] = man
	end
	for _, man in loose do
		man.model:Destroy()
	end
	if moved and chess.seen then
		Sounds.at("StepWood", chess.board.Position, 0.35, 28, 1.5) -- wood on wood, for whoever stands near
	end
	chess.seen = true
	taken(text)
	local from, to = tostring(chess.model:GetAttribute("Last") or ""):match("^(%d+),(%d+)$")
	lay(chess.marks.from, tonumber(from))
	lay(chess.marks.to, tonumber(to))
end

local function find() -- the table, once it is there
	local lobby = workspace:FindFirstChild("Lobby")
	local model = lobby and lobby:FindFirstChild("ChessTable", true)
	local board = model and model:FindFirstChild("Board")
	if not board then
		return
	end
	chess = { model = model, board = board, square = board:GetAttribute("Square") or 0.33, men = {}, lying = {}, marks = {}, dots = {} }
	local warm, red = Color3.fromRGB(232, 190, 120), Color3.fromRGB(150, 34, 26)
	chess.marks.from, chess.marks.to = plate("From", chess.square, warm, 0.82), plate("To", chess.square, warm, 0.7)
	chess.marks.picked = plate("Picked", chess.square, warm, 0.45)
	chess.marks.frame = plate("Frame", chess.square * 0.92, Color3.fromRGB(236, 228, 208), 0.5)
	for i = 1, 28 do -- more squares than one man can go to
		chess.dots[i] = { plate("Dot", chess.square * 0.36, Color3.fromRGB(244, 236, 216), 0.12, true), plate("Ring", chess.square * 0.9, red, 0.55, true) }
	end
	model:GetAttributeChangedSignal("Board"):Connect(sync)
	sync()
end

-- Playing
local side -- "White" or "Black" while I sit at the board
local picked, frame -- the square of the man I have taken up, and where a gamepad's frame lies
local shotFrom, shotT -- the way of the eyes to the board
local function mySeat()
	local hum = View.char() and View.char():FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	return seat and seat:HasTag("HallSeat") and seat or nil, hum
end
local function allowed(from) -- where the man on that square may go: { [to] = true }, or nil
	local moves, out = chess.model:GetAttribute("Moves") or "", nil
	for i = 1, #moves - 1, 2 do
		if moves:byte(i) - 32 == from then
			out = out or {}
			out[moves:byte(i + 1) - 32] = true
		end
	end
	return out
end
local function myMove()
	local text = chess.model:GetAttribute("Board") or ""
	return side ~= nil and chess.model:GetAttribute("Over") == "" and text:sub(65, 65) == (side == "White" and "w" or "b")
end
local function show() -- what I have taken up, and the squares it may go to
	local text = chess.model:GetAttribute("Board") or ""
	local to = picked and allowed(picked) or {}
	lay(chess.marks.picked, picked)
	local n = 0
	for square in to do
		n += 1
		if chess.dots[n] then
			local takes = text:sub(square, square) ~= "."
			lay(chess.dots[n][1], not takes and square or nil)
			lay(chess.dots[n][2], takes and square or nil)
		end
	end
	for i = n + 1, #chess.dots do
		lay(chess.dots[i][1], nil)
		lay(chess.dots[i][2], nil)
	end
	lay(chess.marks.frame, side and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and frame or nil)
end
local function press(square) -- a click, a tap or a gamepad's X on a square
	if not (square and myMove() and remote) then
		return
	end
	if picked and (allowed(picked) or {})[square] then
		remote:FireServer("Move", picked, square)
		picked = nil
	elseif square ~= picked and allowed(square) then
		picked = square
		Sounds.play("Type", 0.3)
	else
		picked = nil
	end
	show()
end
local function under(position) -- the square under a point of the screen
	local ray = workspace.CurrentCamera:ScreenPointToRay(position.X, position.Y)
	local up = chess.board.CFrame.UpVector
	local down = ray.Direction:Dot(up)
	if math.abs(down) < 1e-4 then
		return nil
	end
	local hit = ray.Origin + ray.Direction * ((chess.board.Position + up * 0.01 - ray.Origin):Dot(up) / down)
	local here = chess.board.CFrame:PointToObjectSpace(hit)
	local file, rank = math.round(4.5 - here.X / chess.square), math.round(here.Z / chess.square + 4.5)
	return file >= 1 and file <= 8 and rank >= 1 and rank <= 8 and (rank - 1) * 8 + file or nil
end
local function body(clear) -- at the board the eyes hang over my own head: my body would fill the lower edge of the picture
	local char = View.char()
	for _, d in char and char:GetDescendants() or {} do
		if d:IsA("BasePart") or d:IsA("Decal") then
			d.LocalTransparencyModifier = clear
		end
	end
end
local function up()
	local seat, hum = mySeat()
	if seat then
		hum.Sit = false
		hum.Jump = true
		if remote then
			remote:FireServer("Up")
		end
	end
end

local offered -- the seat that is offered right now
local notice -- or the notice: "Group" or "Plus" (tag HallSign, attribute Ask), "Knock": a glass case (tag HallKnock), "Type": the typewriter
local knockOn
local joining = false
local function act() -- the one key: sit down, read a notice, or at the board take and set down
	if side then
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then -- with a mouse or a finger the square itself is pressed
			press(frame)
		end
	elseif offered and remote then
		remote:FireServer("Sit", offered)
	elseif notice == "Group" and remote and not joining then
		joining = true
		task.spawn(function() -- Roblox's own question. What it answers here counts for nothing: the server looks itself
			pcall(GroupService.PromptJoinAsync, GroupService, Files.Group)
			remote:FireServer("Joined")
			local odds = ReplicatedStorage.Remotes:FindFirstChild("Odds") -- the draw counts members too (Game/Odds): a hint to look again now
			if odds then
				odds:FireServer("Group")
			end
			task.wait(2)
			joining = false
		end)
	elseif notice == "Plus" and remote then
		remote:FireServer("Plus")
	elseif (notice == "Knock" or notice == "Type") and remote and knockOn then
		remote:FireServer(notice, knockOn)
	end
end
doIt.Pressed:Connect(function()
	if not UserInputService:GetFocusedTextBox() then
		act()
	end
end)
askButton.Activated:Connect(function()
	if mySeat() and not notice then -- at the desk the line types, and a jump still gets up
		up()
	else
		act()
	end
end)
getUp.Pressed:Connect(up)
for _, c in cross do
	c[1].Pressed:Connect(function()
		if side and frame then
			local way = side == "White" and 1 or -1 -- black sees the board from the other side
			local file, rank = (frame - 1) % 8 + 1 + c[2] * way, (frame - 1) // 8 + 1 + c[3] * way
			frame = (math.clamp(rank, 1, 8) - 1) * 8 + math.clamp(file, 1, 8)
			show()
		end
	end)
end
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not (side and chess) then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		press(under(input.Position))
	end
end)

-- The hall's walls, shelves and cases are pictures in front of blocks nobody sees (CinemaBuilders/Forge), and Roblox's own camera stops
-- only at what can be seen. With your back to a wall the eyes went through it, into the dark between the hall and its shell
-- (seen 28 Dec 2026, sitting on a chair by the door). So in the hall the eyes stop at those blocks as well. Chairs and other small
-- things do not stop them: only blocks of six studs and more.
local solids
local stops = RaycastParams.new()
stops.FilterType = Enum.RaycastFilterType.Include
RunService:BindToRenderStep("HallEyes", Enum.RenderPriority.Camera.Value + 1, function()
	local camera = workspace.CurrentCamera
	local char = View.char()
	local head = char and char:FindFirstChild("Head")
	if not head or camera.CameraType ~= Enum.CameraType.Custom or Eyes.shot then
		return
	end
	if not solids then
		local lobby = workspace:FindFirstChild("Lobby")
		local list = {}
		for _, d in lobby and lobby:GetDescendants() or {} do
			if d:IsA("BasePart") and d.Name == "Solid" and d.CanCollide and math.max(d.Size.X, d.Size.Y, d.Size.Z) >= 6 then
				table.insert(list, d)
			end
		end
		if #list == 0 then
			return
		end
		solids = list
		stops.FilterDescendantsInstances = list
	end
	local from = head.Position
	local way = camera.CFrame.Position - from
	if way.Magnitude < 1 then
		return
	end
	local hit = workspace:Raycast(from, way + way.Unit * 0.6, stops)
	if hit then
		camera.CFrame = camera.CFrame.Rotation + (from + way.Unit * math.max((hit.Position - from).Magnitude - 0.6, 0.4))
	end
end)

local looked = 0
local function plus(player) -- are they a member already? Then that notice asks nothing
	local ok, has = pcall(function()
		return player.HasRobloxSubscription
	end)
	return ok and has == true
end
function Hall.step(dt, quiet)
	if not remote then
		remote = ReplicatedStorage.Remotes:FindFirstChild("Hall")
		if remote then
			remote.OnClientEvent:Connect(function(what, a, b)
				if what == "Up" then -- a round begins
					up()
				elseif what == "Knock" and typeof(a) == "Vector3" then -- somebody knocked on a glass case, or something in it knocked back
					if b then
						for i = 0, 2 do
							task.delay(i * 0.46, Sounds.at, "Knock", a, 0.9, 60, 0.72)
						end
					else
						Sounds.at("Knock", a, 0.55, 45, 1)
					end
				elseif what == "Type" and typeof(a) == "Vector3" then
					typed(a, b == Players.LocalPlayer.UserId)
				end
			end)
		end
	end
	if not chess then
		looked += dt
		if looked > 1 then
			looked = 0
			find()
		end
	end
	if chess then
		if not chess.seen then -- the men of the kit were not there yet
			looked += dt
			if looked > 1 then
				looked = 0
				sync()
			end
		end
		for _, man in chess.men do -- whoever is on the way
			if man.t then
				man.t = math.min(1, man.t + dt / GLIDE)
				local k = man.t * man.t * (3 - 2 * man.t)
				set(man, man.from:Lerp(man.to, k) + V3(0, math.sin(k * math.pi) * 0.14, 0))
				if man.t >= 1 then
					man.t = nil
				end
			end
		end
	end

	local seat, hum = mySeat()
	local kind = seat and seat:GetAttribute("Kind")
	local now = chess and (kind == "White" or kind == "Black") and kind or nil
	if now ~= side then -- sat down at the board, or got up from it
		side, picked = now, nil
		if side then
			frame = side == "White" and 13 or 53 -- on the pawn before their king
			shotFrom, shotT = workspace.CurrentCamera.CFrame, 0
			GuiService.TouchControlsEnabled = false
		else
			Eyes.shot = nil
			GuiService.TouchControlsEnabled = true
			body(0)
		end
		if chess then
			show()
		end
	end
	Hall.busy = side ~= nil
	if side then
		local mirror = side == "White" and 1 or -1
		local goal = CFrame.lookAt(chess.board.CFrame * (EYE[1] * V3(1, 1, mirror)), chess.board.CFrame * (EYE[2] * V3(1, 1, mirror)))
		shotT = math.min(1, shotT + dt / 0.6)
		Eyes.shot = shotFrom:Lerp(goal, shotT * shotT * (3 - 2 * shotT))
		body(shotT)
		if not myMove() and picked then
			picked = nil
			show()
		end
		local over, mine = chess.model:GetAttribute("Over") or "", myMove()
		local other = chess.model:GetAttribute(side == "White" and "Black" or "White") or 0
		if over == "mate" then -- whoever would have to move has lost
			local text = chess.model:GetAttribute("Board") or ""
			saysBig.Text = text:sub(65, 65) == (side == "White" and "w" or "b") and "Checkmate. You lose." or "Checkmate. You win."
		elseif over ~= "" then
			saysBig.Text = over == "stalemate" and "Stalemate. A draw." or "A draw."
		else
			saysBig.Text = (chess.model:GetAttribute("Check") and "Check. " or "") .. (mine and "Your move." or other == 0 and "The house is thinking." or "Their move.")
		end
		saysSmall.Text = over ~= "" and "A NEW GAME IN A MOMENT" or "YOU PLAY " .. string.upper(side)
	end
	says.Visible = side ~= nil and not quiet

	-- the one line at the bottom
	offered = nil
	local char = View.char()
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local phase = View.phase()
	local free = root and hum and hum.Health > 0 and not View.role() and not Eyes.watching and not quiet and phase ~= "Pick" and phase ~= "Roll" and phase ~= "Cutscene"
	if free and not seat and remote and not View.skipped() then -- out of the film early: the server seats nobody while the others still watch, so nothing is offered
		local best = NEAR
		for _, s in CollectionService:GetTagged("HallSeat") do
			local d = (s.Position - root.Position).Magnitude
			if d < best and not s.Occupant then
				best, offered = d, s
			end
		end
	end
	notice = nil
	if free and not seat and not offered and remote then -- a notice that has something to ask
		local me, best = Players.LocalPlayer, NEAR
		for _, s in CollectionService:GetTagged("HallSign") do
			local kind = s:GetAttribute("Ask")
			local d = (s.Position - root.Position).Magnitude
			if d < best and (kind == "Group" and not me:GetAttribute("InGroup") or kind == "Plus" and not plus(me)) then
				best, notice = d, kind
			end
		end
	end
	if free and not seat and not offered and not notice and remote then -- or a glass case to knock on
		local best = 6
		for _, g in CollectionService:GetTagged("HallKnock") do
			local d = (g.Position - root.Position) * V3(1, 0, 1)
			if d.Magnitude < best then
				best, notice, knockOn = d.Magnitude, "Knock", g
			end
		end
	end
	local sitting = seat ~= nil and not side and root and hum and hum.Health > 0 and not View.role() and not Eyes.watching and not quiet
	if (free or sitting) and remote and not notice then
		-- or the typewriter: from the desk's own chair too, and from in front of the desk before that chair is offered
		local near = offered and (offered.Position - root.Position).Magnitude or 6.5
		for _, g in CollectionService:GetTagged("HallType") do
			local d = (g.Position - root.Position).Magnitude
			if d < near then
				near, notice, knockOn, offered = d, "Type", g, nil
			end
		end
	end
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	ask.Visible = free and (offered ~= nil or seat ~= nil or notice ~= nil) or false
	if notice then
		askWords.Text = notice == "Knock" and "Knock on the glass" or notice == "Type" and "Type a line" or Files.Signs[notice].Ask
		askKey(pad and Enum.KeyCode.ButtonX or Enum.KeyCode.E)
	elseif offered then
		local k = offered:GetAttribute("Kind")
		askWords.Text = k == "White" and "Play white" or k == "Black" and "Play black" or "Sit down"
		askKey(pad and Enum.KeyCode.ButtonX or Enum.KeyCode.E)
	elseif seat then
		askWords.Text = "Stand up"
		askKey(pad and Enum.KeyCode.ButtonB or Enum.KeyCode.Space)
	end
	askCap.Visible = not View.touch()
	context.Enabled = free and (offered ~= nil or seat ~= nil or notice ~= nil) or false
end

return Hall
