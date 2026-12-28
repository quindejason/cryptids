--[[ Four in a row, for a table in the lobby (Brady, 28 Dec 2026: "connect 4 that ppl can actually play with their friends and if no
     one sits on the other side u can play with a bot"). Nothing of Roblox in here: the server asks it what is allowed (Game/Hall),
     the screens only show what the server says (Client/Hall).

       Four.new()                a game with an empty rack. White drops first
       Four.can(game, column)    may a disc be dropped there now?
       Four.find(game, column)   the move for that column, or nil for anything that is not a column with room (the same shape as Chess.find)
       Four.move(game, move)     drops it
       Four.over(game)           nil, or "four" (whoever moved last has won: game.line are their four cells), "draw" (the rack is full)
       Four.pick(game)           a move for whoever is to move, for the empty chair
       Four.text(game)           the rack as 42 letters, the lowest row first, column 1 first: "W", "B", "." empty, then who is to
                                 move: "w" or "b"

     A column is 1 to 7, a row 1 (the bottom) to 6. A cell is a number: (row - 1) * 7 + column. A move is { column, cell }.
     game.white: white is to move. game.made: how many discs lie in the rack. game.last: the cell of the last disc.

     The house is beatable on purpose (Brady: for people who are waiting). It takes a win when it sees one, stops a row of three it
     sees, and never drops the disc that lets you win right above it. Beyond that it only likes the middle, and now and then it
     does not look at all: a fork two moves ahead beats it. ]]
local Four = {}

local COLUMNS, ROWS = 7, 6
local SLEEPY = 0.14 -- how often the house drops a disc without looking
local WAYS = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, -1 } }
Four.Columns, Four.Rows = COLUMNS, ROWS

local function at(column, row)
	return (row - 1) * COLUMNS + column
end
Four.at = at
function Four.where(cell) -- column, row
	return (cell - 1) % COLUMNS + 1, (cell - 1) // COLUMNS + 1
end

function Four.new()
	return { cells = table.create(COLUMNS * ROWS, 0), high = table.create(COLUMNS, 0), white = true, made = 0 }
end

function Four.text(game)
	local out = table.create(COLUMNS * ROWS + 1)
	for i, c in game.cells do
		out[i] = c == 1 and "W" or c == -1 and "B" or "."
	end
	out[COLUMNS * ROWS + 1] = game.white and "w" or "b"
	return table.concat(out)
end

function Four.can(game, column)
	return type(column) == "number" and column == math.floor(column) and column >= 1 and column <= COLUMNS and game.high[column] < ROWS and not game.won
end

function Four.find(game, column)
	if not Four.can(game, column) then
		return nil
	end
	return { column, at(column, game.high[column] + 1) }
end

-- The four cells through that cell that belong to one side, if there are four in a line
local function line(cells, cell, who)
	local column, row = Four.where(cell)
	for _, way in WAYS do
		local found = { cell }
		for _, turn in { 1, -1 } do
			local c, r = column + way[1] * turn, row + way[2] * turn
			while c >= 1 and c <= COLUMNS and r >= 1 and r <= ROWS and cells[at(c, r)] == who do
				table.insert(found, at(c, r))
				c, r = c + way[1] * turn, r + way[2] * turn
			end
		end
		if #found >= 4 then
			table.sort(found)
			return found
		end
	end
	return nil
end

function Four.move(game, move)
	local column, cell = move[1], move[2]
	local who = game.white and 1 or -1
	game.cells[cell] = who
	game.high[column] += 1
	game.made += 1
	game.last = cell
	game.line = line(game.cells, cell, who)
	game.won = game.line ~= nil
	game.white = not game.white
end

function Four.over(game)
	return game.won and "four" or game.made >= COLUMNS * ROWS and "draw" or nil
end

-- Would a disc of that side in that column make four?
local function wins(game, column, who)
	if game.high[column] >= ROWS then
		return false
	end
	local cell = at(column, game.high[column] + 1)
	game.cells[cell] = who
	local found = line(game.cells, cell, who)
	game.cells[cell] = 0
	return found ~= nil
end

function Four.pick(game, random)
	random = random or math.random
	local open = {}
	for column = 1, COLUMNS do
		if Four.can(game, column) then
			table.insert(open, column)
		end
	end
	if #open == 0 then
		return nil
	end
	local me = game.white and 1 or -1
	local function drop(column)
		return { column, at(column, game.high[column] + 1) }
	end
	if random() < SLEEPY then
		return drop(open[math.floor(random() * #open) + 1])
	end
	for _, column in open do -- four of its own
		if wins(game, column, me) then
			return drop(column)
		end
	end
	for _, column in open do -- or the hole in the other side's three
		if wins(game, column, -me) then
			return drop(column)
		end
	end
	-- not the disc the other side needs to stand on
	local safe = {}
	for _, column in open do
		game.high[column] += 1
		game.cells[at(column, game.high[column])] = me
		local gives = wins(game, column, -me)
		game.cells[at(column, game.high[column])] = 0
		game.high[column] -= 1
		if not gives then
			table.insert(safe, column)
		end
	end
	local from = #safe > 0 and safe or open
	-- the middle counts for more, and its own neighbours a little
	local best, weight = {}, -math.huge
	for _, column in from do
		local row = game.high[column] + 1
		local w = (4 - math.abs(4 - column)) * 2 + random() * 3
		for dc = -1, 1 do
			for dr = -1, 1 do
				local c, r = column + dc, row + dr
				if (dc ~= 0 or dr ~= 0) and c >= 1 and c <= COLUMNS and r >= 1 and r <= ROWS and game.cells[at(c, r)] == me then
					w += 1
				end
			end
		end
		if w > weight then
			best, weight = { column }, w
		elseif w == weight then
			table.insert(best, column)
		end
	end
	return drop(best[math.floor(random() * #best) + 1])
end

return Four
