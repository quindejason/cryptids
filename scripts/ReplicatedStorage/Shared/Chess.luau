--[[ The rules of chess, for the table in the lobby (Brady, 27 Dec 2026: "Add a chess table to somewhere in the lobby"; a real game for
     two while they wait). Nothing of Roblox in here: the server asks it what is allowed (Game/ChessTable), the screens ask it what
     to light up (Client/ChessTable).

       Chess.new()                 a game at its first position
       Chess.moves(game, from?)    every allowed move, or only those of the piece on that square
       Chess.find(game, from, to)  the allowed move between two squares, or nil
       Chess.play(game, move)      makes it. Returns what Chess.undo needs
       Chess.undo(game, undone)
       Chess.check(game)           whoever is to move is in check
       Chess.over(game)            nil, or "mate", "stalemate", "draw" (fifty moves without a pawn or a capture, the same position
                                   a third time, or too little wood left to mate with)
       Chess.pick(game)            a move for whoever is to move, for the empty chair: looks two half moves ahead, no more
       Chess.text(game)            the board as 64 letters, a1 first: PNBRQK white, pnbrqk black, "." empty
       Chess.count(game, depth)    how many games of that length there are from here: 20, 400, 8902 from the start. For testing

     A square is a number, 1 = a1, 2 = b1, 9 = a2, 64 = h8. A piece is a number: 1 pawn, 2 knight, 3 bishop, 4 rook, 5 queen,
     6 king, white above nothing and black below. A pawn that reaches the far side becomes a queen: nobody is asked.
     A move: { from, to, queen = true, rook = { from, to }, passed = square of the pawn taken in passing, leap = square leapt over }. ]]
local Chess = {}

local PAWN, KNIGHT, BISHOP, ROOK, QUEEN, KING = 1, 2, 3, 4, 5, 6
local WORTH = { 100, 305, 320, 500, 900, 0 }
local LETTERS = ".PNBRQK"
local KNIGHTS = { { 1, 2 }, { 2, 1 }, { 2, -1 }, { 1, -2 }, { -1, -2 }, { -2, -1 }, { -2, 1 }, { -1, 2 } }
local AROUND = { { 1, 0 }, { 1, 1 }, { 0, 1 }, { -1, 1 }, { -1, 0 }, { -1, -1 }, { 0, -1 }, { 1, -1 } }
local SLANT = { { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 } }
local STRAIGHT = { { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }

local function at(file, rank)
	return (rank - 1) * 8 + file
end
Chess.at = at
function Chess.where(square) -- file, rank
	return (square - 1) % 8 + 1, (square - 1) // 8 + 1
end

function Chess.new()
	local b = table.create(64, 0)
	for file, piece in { ROOK, KNIGHT, BISHOP, QUEEN, KING, BISHOP, KNIGHT, ROOK } do
		b[at(file, 1)], b[at(file, 2)], b[at(file, 7)], b[at(file, 8)] = piece, PAWN, -PAWN, -piece
	end
	local game = { board = b, white = true, castle = { true, true, true, true }, passing = nil, quiet = 0, made = 0, seen = {} }
	game.seen[Chess.text(game)] = 1
	return game
end

function Chess.text(game)
	local out = table.create(65)
	for i = 1, 64 do
		local p = game.board[i]
		local letter = LETTERS:sub(math.abs(p) + 1, math.abs(p) + 1)
		out[i] = p < 0 and letter:lower() or letter
	end
	out[65] = game.white and "w" or "b"
	return table.concat(out)
end

-- Does a piece of that side attack this square?
local function attacked(b, square, byWhite)
	local file, rank = (square - 1) % 8 + 1, (square - 1) // 8 + 1
	local s = byWhite and 1 or -1
	local from = rank - s -- a pawn stands one row behind what it attacks
	if from >= 1 and from <= 8 then
		if file > 1 and b[at(file - 1, from)] == s * PAWN then
			return true
		end
		if file < 8 and b[at(file + 1, from)] == s * PAWN then
			return true
		end
	end
	for _, d in KNIGHTS do
		local x, y = file + d[1], rank + d[2]
		if x >= 1 and x <= 8 and y >= 1 and y <= 8 and b[at(x, y)] == s * KNIGHT then
			return true
		end
	end
	for _, d in AROUND do
		local x, y = file + d[1], rank + d[2]
		if x >= 1 and x <= 8 and y >= 1 and y <= 8 and b[at(x, y)] == s * KING then
			return true
		end
	end
	for i, lines in { SLANT, STRAIGHT } do
		local other = s * (i == 1 and BISHOP or ROOK)
		for _, d in lines do
			local x, y = file + d[1], rank + d[2]
			while x >= 1 and x <= 8 and y >= 1 and y <= 8 do
				local p = b[at(x, y)]
				if p ~= 0 then
					if p == other or p == s * QUEEN then
						return true
					end
					break
				end
				x, y = x + d[1], y + d[2]
			end
		end
	end
	return false
end

local function king(b, white)
	local k = white and KING or -KING
	for i = 1, 64 do
		if b[i] == k then
			return i
		end
	end
	return nil
end

function Chess.check(game)
	local k = king(game.board, game.white)
	return k ~= nil and attacked(game.board, k, not game.white)
end

function Chess.play(game, move)
	local b, c = game.board, game.castle
	local piece = b[move.from]
	local undone = { move = move, piece = piece, taken = b[move.to], takenAt = move.to, castle = { c[1], c[2], c[3], c[4] }, passing = game.passing, quiet = game.quiet }
	if move.passed then
		undone.taken, undone.takenAt = b[move.passed], move.passed
		b[move.passed] = 0
	end
	b[move.to] = move.queen and (piece > 0 and QUEEN or -QUEEN) or piece
	b[move.from] = 0
	if move.rook then
		b[move.rook[2]], b[move.rook[1]] = b[move.rook[1]], 0
	end
	if piece == KING then
		c[1], c[2] = false, false
	elseif piece == -KING then
		c[3], c[4] = false, false
	end
	for i, corner in { 8, 1, 64, 57 } do -- a rook that has moved or was taken castles no more
		if move.from == corner or move.to == corner then
			c[i] = false
		end
	end
	game.passing = move.leap
	game.quiet = (math.abs(piece) == PAWN or undone.taken ~= 0) and 0 or game.quiet + 1
	game.white = not game.white
	game.made += 1
	return undone
end

function Chess.undo(game, undone)
	local b, move = game.board, undone.move
	b[move.from] = undone.piece
	b[move.to] = 0
	b[undone.takenAt] = undone.taken
	if move.rook then
		b[move.rook[1]], b[move.rook[2]] = b[move.rook[2]], 0
	end
	game.castle, game.passing, game.quiet = undone.castle, undone.passing, undone.quiet
	game.white = not game.white
	game.made -= 1
end

-- Every move the pieces can make, whether or not it leaves the own king in check. only: one square, or nil
local function reach(game, only)
	local b, out = game.board, {}
	local s = game.white and 1 or -1
	for from = only or 1, only or 64 do
		local p = b[from] * s
		if p > 0 then
			local file, rank = (from - 1) % 8 + 1, (from - 1) // 8 + 1
			if p == PAWN then
				local far = rank + s
				if far >= 1 and far <= 8 then
					local queen = far == (game.white and 8 or 1) or nil
					if b[at(file, far)] == 0 then
						table.insert(out, { from = from, to = at(file, far), queen = queen })
						if rank == (game.white and 2 or 7) and b[at(file, far + s)] == 0 then
							table.insert(out, { from = from, to = at(file, far + s), leap = at(file, far) })
						end
					end
					for _, dx in { -1, 1 } do
						local x = file + dx
						if x >= 1 and x <= 8 then
							local to = at(x, far)
							if b[to] * s < 0 then
								table.insert(out, { from = from, to = to, queen = queen })
							elseif to == game.passing then
								table.insert(out, { from = from, to = to, passed = at(x, rank) })
							end
						end
					end
				end
			elseif p == KNIGHT or p == KING then
				for _, d in p == KNIGHT and KNIGHTS or AROUND do
					local x, y = file + d[1], rank + d[2]
					if x >= 1 and x <= 8 and y >= 1 and y <= 8 and b[at(x, y)] * s <= 0 then
						table.insert(out, { from = from, to = at(x, y) })
					end
				end
				if p == KING and file == 5 and rank == (game.white and 1 or 8) and not attacked(b, from, not game.white) then
					local c = game.castle
					local short, long = c[game.white and 1 or 3], c[game.white and 2 or 4]
					if short and b[from + 1] == 0 and b[from + 2] == 0 and b[from + 3] == s * ROOK and not attacked(b, from + 1, not game.white) then
						table.insert(out, { from = from, to = from + 2, rook = { from + 3, from + 1 } })
					end
					if long and b[from - 1] == 0 and b[from - 2] == 0 and b[from - 3] == 0 and b[from - 4] == s * ROOK and not attacked(b, from - 1, not game.white) then
						table.insert(out, { from = from, to = from - 2, rook = { from - 4, from - 1 } })
					end
				end
			else
				for i, lines in { SLANT, STRAIGHT } do
					if p == QUEEN or p == (i == 1 and BISHOP or ROOK) then
						for _, d in lines do
							local x, y = file + d[1], rank + d[2]
							while x >= 1 and x <= 8 and y >= 1 and y <= 8 do
								local q = b[at(x, y)] * s
								if q <= 0 then
									table.insert(out, { from = from, to = at(x, y) })
								end
								if q ~= 0 then
									break
								end
								x, y = x + d[1], y + d[2]
							end
						end
					end
				end
			end
		end
	end
	return out
end

function Chess.moves(game, from)
	local out = {}
	for _, move in reach(game, from) do
		local undone = Chess.play(game, move)
		local k = king(game.board, not game.white) -- the side that has just moved
		if k and not attacked(game.board, k, game.white) then
			table.insert(out, move)
		end
		Chess.undo(game, undone)
	end
	return out
end

function Chess.find(game, from, to)
	if type(from) ~= "number" or type(to) ~= "number" or from ~= from or to ~= to or from < 1 or from > 64 or from % 1 ~= 0 then
		return nil
	end
	for _, move in Chess.moves(game, from) do
		if move.to == to then
			return move
		end
	end
	return nil
end

-- A move that counts for the game: Chess.play, and the position is remembered for the third time it comes.
function Chess.move(game, move)
	Chess.play(game, move)
	local key = Chess.text(game)
	game.seen[key] = (game.seen[key] or 0) + 1
	game.last = { move.from, move.to }
end

function Chess.over(game)
	if #Chess.moves(game) == 0 then
		return Chess.check(game) and "mate" or "stalemate"
	end
	if game.quiet >= 100 or (game.seen[Chess.text(game)] or 0) >= 3 then
		return "draw"
	end
	local small = 0 -- knights and bishops; anything else can still mate
	for i = 1, 64 do
		local p = math.abs(game.board[i])
		if p == PAWN or p == ROOK or p == QUEEN then
			return nil
		elseif p == KNIGHT or p == BISHOP then
			small += 1
		end
	end
	return small <= 1 and "draw" or nil
end

function Chess.count(game, depth)
	if depth == 0 then
		return 1
	end
	local n = 0
	for _, move in Chess.moves(game) do
		local undone = Chess.play(game, move)
		n += Chess.count(game, depth - 1)
		Chess.undo(game, undone)
	end
	return n
end

-- How good the board is for white: the wood, and a little for standing near the middle and for pawns that have come far.
local function weigh(b)
	local sum = 0
	for i = 1, 64 do
		local p = b[i]
		if p ~= 0 then
			local kind = math.abs(p)
			local file, rank = (i - 1) % 8 + 1, (i - 1) // 8 + 1
			local middle = 3.5 - math.max(math.abs(file - 4.5), math.abs(rank - 4.5))
			local worth = WORTH[kind] + (kind == PAWN and (p > 0 and rank - 2 or 7 - rank) * 6 or kind == KING and -middle * 8 or middle * 6)
			sum += p > 0 and worth or -worth
		end
	end
	return sum
end
local function look(game, depth, low, high) -- the best that whoever is to move can get, seen from them
	if depth == 0 then
		return (game.white and 1 or -1) * weigh(game.board)
	end
	local moves = Chess.moves(game)
	if #moves == 0 then
		return Chess.check(game) and -100000 - depth or 0
	end
	for _, move in moves do
		local undone = Chess.play(game, move)
		local score = -look(game, depth - 1, -high, -low)
		Chess.undo(game, undone)
		if score > low then
			low = score
			if low >= high then
				break
			end
		end
	end
	return low
end
function Chess.pick(game)
	local best, bestScore = nil, -math.huge
	for _, move in Chess.moves(game) do
		local undone = Chess.play(game, move)
		local score = -look(game, 1, -math.huge, math.huge) + math.random() * 12 -- not the same game every time
		Chess.undo(game, undone)
		if score > bestScore then
			best, bestScore = move, score
		end
	end
	return best
end

return Chess
