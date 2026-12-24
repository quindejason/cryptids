--!native
--!optimize 2
-- Paints the dirt that makes a house look lived in and left: damp, mould, torn wallpaper,
-- filthy and broken glass, rags, cobwebs. Only runs while editing: Grime.paint(name) makes a
-- picture, uploads it and returns its id. The finished ones are kept in Grime.Ids.
local ServerStorage = game:GetService("ServerStorage")
local Grime = {}

Grime.Ids = {
	Wall = "rbxassetid://73021088704004",
	Streak = "rbxassetid://126167661703926",
	Adobe = "rbxassetid://90022365377719",
	Lath = "rbxassetid://79837072590683",
	Paper = "rbxassetid://131647019181075",
	Floor = "rbxassetid://108845470642546",
	Damp = "rbxassetid://102683730461310",
	Glass = "rbxassetid://122696846845318",
	Shards = "rbxassetid://131934097873945",
	Rag = "rbxassetid://88634502225692",
	Web = "rbxassetid://127116742012917",
	News = "rbxassetid://123677980515068",
	Portrait = "rbxassetid://116492722132986",
	Straw = "rbxassetid://128096136865597", -- on ArtKit.HayBale
	Stripes = "rbxassetid://97225600359933",
}

local noise, floor, clamp, exp, abs = math.noise, math.floor, math.clamp, math.exp, math.abs
local sin, cos, sqrt, max, min = math.sin, math.cos, math.sqrt, math.max, math.min
local readu8, writeu8, writeu32 = buffer.readu8, buffer.writeu8, buffer.writeu32
local TAU = math.pi * 2

local clock = os.clock()
local function breathe()
	if os.clock() - clock > 0.1 then
		task.wait()
		clock = os.clock()
	end
end

local function smooth(a, b, x)
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- Noise that comes back to itself every 1 in u, so a wall has no seams. f = blobs across.
local function tile(u, v, f, seed)
	local r = f / TAU
	return noise(cos(u * TAU) * r + seed * 1.7, sin(u * TAU) * r - seed, v * f + seed * 0.31)
end
local function cloud(u, v, f, seed)
	return tile(u, v, f, seed) + tile(u, v, f * 2.3, seed + 5) * 0.5 + tile(u, v, f * 5.1, seed + 9) * 0.25
end

local function canvas(size, r, g, b, a)
	local buf = buffer.create(size * size * 4)
	for i = 0, size * size - 1 do
		writeu32(buf, i * 4, r + g * 256 + b * 65536 + (a or 0) * 16777216)
	end
	return { size = size, buf = buf }
end

-- Mould: soft specks that crowd together where the wall is wettest.
local function mould(u, v, seed)
	local wet = smooth(0.1, 0.48, tile(u, v, 2.1, seed) + 0.25 * tile(u, v, 6, seed + 3))
	local specks = tile(u, v, 58, seed + 1) * 0.35 + tile(u, v, 120, seed + 2) * 0.75 + tile(u, v, 230, seed + 6) * 0.6 + tile(u, v, 19, seed + 4) * 0.55
	return wet * (0.3 + 0.7 * smooth(-0.2, 0.5, specks + wet * 0.22 - 0.1))
end

-- One touch of paint over what is there.
local function lay(c, x, y, r, g, b, k)
	local s = c.size
	if k < 0.004 or y < 0 or y >= s then
		return
	end
	if c.wrap then
		x = x % s
	elseif x < 0 or x >= s then
		return
	end
	k = min(k, 1)
	local buf, i = c.buf, (y * s + x) * 4
	local rest = readu8(buf, i + 3) / 255 * (1 - k)
	local out = k + rest
	writeu8(buf, i, (r * k + readu8(buf, i) * rest) / out)
	writeu8(buf, i + 1, (g * k + readu8(buf, i + 1) * rest) / out)
	writeu8(buf, i + 2, (b * k + readu8(buf, i + 2) * rest) / out)
	writeu8(buf, i + 3, out * 255)
end
local function cut(c, x, y, k) -- takes paint away
	local i = (y * c.size + x) * 4 + 3
	writeu8(c.buf, i, readu8(c.buf, i) * (1 - clamp(k, 0, 1)))
end

local function each(c, make)
	local s = c.size
	for y = 0, s - 1 do
		local v = (y + 0.5) / s
		for x = 0, s - 1 do
			make((x + 0.5) / s, v, x, y)
		end
		breathe()
	end
end

-- A line from one place to another (0-1), w0 and w1 pixels thick, k0 and k1 strong.
local function stroke(c, x0, y0, x1, y1, w0, w1, r, g, b, k0, k1)
	local s = c.size
	x0, y0, x1, y1 = x0 * s, y0 * s, x1 * s, y1 * s
	local dx, dy = x1 - x0, y1 - y0
	local long = max(dx * dx + dy * dy, 1e-6)
	local w = max(w0, w1) + 1
	for y = floor(min(y0, y1) - w), floor(max(y0, y1) + w) do
		for x = floor(min(x0, x1) - w), floor(max(x0, x1) + w) do
			local t = clamp(((x - x0) * dx + (y - y0) * dy) / long, 0, 1)
			local d = sqrt((x - x0 - dx * t) ^ 2 + (y - y0 - dy * t) ^ 2)
			local cover = clamp((w0 + (w1 - w0) * t) / 2 - d + 0.5, 0, 1)
			if cover > 0 then
				lay(c, x, y, r, g, b, cover * (k0 + ((k1 or k0) - k0) * t))
			end
		end
	end
end

-- A run of dirty water: starts wide, thins out.
local function drip(c, rng, x, y, long, wide, r, g, b, k)
	local s = c.size
	local wobble = rng:NextNumber(0, 50)
	for py = floor(y * s), min(s - 1, floor((y + long) * s)) do
		local t = (py / s - y) / long
		local mid = (x + noise(t * 2.5, wobble) * 0.006) * s
		local w = wide * s * (1 - t * 0.55) * (1 + noise(t * 9, wobble, 3) * 0.6)
		local strong = k * (1 - t) ^ 0.7 * (0.75 + noise(t * 14, wobble, 8) * 0.5)
		for px = floor(mid - w - 1), floor(mid + w + 1) do
			local d = abs(px - mid) / max(w, 0.5)
			lay(c, px, py, r, g, b, strong * (0.55 * smooth(1.1, 0.2, d) + 0.45 * exp(-((d - 0.85) / 0.16) ^ 2)))
		end
	end
end

local Pictures = {}

-- Damp from above, splashes from below, tide marks and mould in between. Wraps sideways.
function Pictures.Wall()
	local c = canvas(1024, 40, 32, 24)
	c.wrap = true
	local rng = Random.new(5)
	each(c, function(u, v, x, y)
		lay(c, x, y, 52, 43, 32, 0.13 + 0.2 * cloud(u, v, 5, 30))
		local t = cloud(u, v, 2.6, 1)
		lay(c, x, y, 78, 56, 32, smooth(0.1, 0.24, t) * 0.26)
		lay(c, x, y, 50, 34, 19, (exp(-((t - 0.13) / 0.022) ^ 2) * 0.34 + exp(-((t - 0.2) / 0.014) ^ 2) * 0.16) * (0.6 + tile(u, v, 9, 33)))
		local edge = 0.85 + 0.16 * tile(u, 0.3, 6, 9) + 0.07 * tile(u, v, 26, 4)
		lay(c, x, y, 34, 27, 20, smooth(edge - 0.13, 1, v) * 0.9)
		local top = 0.15 + 0.2 * tile(u, 0.1, 5, 12) + 0.05 * tile(u, v, 30, 5)
		lay(c, x, y, 33, 27, 20, smooth(top, -0.02, v) * 0.72)
		lay(c, x, y, 21, 24, 17, mould(u, v, 20) * 0.84)
	end)
	for _ = 1, 54 do
		drip(c, rng, rng:NextNumber(), rng:NextNumber(0, 0.03), rng:NextNumber(0.1, 0.62), rng:NextNumber(0.002, 0.011), 30, 23, 15, rng:NextNumber(0.2, 0.62))
	end
	return c
end

-- What runs down from a window sill. The top edge is the sill.
function Pictures.Streak()
	local c = canvas(512, 30, 24, 17)
	local rng = Random.new(8)
	for i = 1, 40 do
		local x = i < 9 and rng:NextNumber(0.02, 0.12) or i < 17 and rng:NextNumber(0.88, 0.98) or rng:NextNumber(0.03, 0.97)
		local rust = rng:NextNumber() < 0.25
		drip(c, rng, x, 0, rng:NextNumber(0.3, 1), rng:NextNumber(0.006, 0.026), rust and 84 or 30, rust and 48 or 24, rust and 24 or 17, rng:NextNumber(0.25, 0.75))
	end
	return c
end

-- Plaster that has come off the wall. under(u, v) gives the colour of what is behind it.
local function fallen(blobs, seed, under)
	local c = canvas(1024, 60, 46, 34)
	local rng = Random.new(seed)
	for _, b in blobs do -- cracks running out of the holes
		for _ = 1, 5 do
			local a, x, y = rng:NextNumber(0, TAU), b[1], b[2]
			x += cos(a) * b[3] * 0.8
			y += sin(a) * b[3] * 0.8
			for i = 1, rng:NextInteger(4, 9) do
				a += rng:NextNumber(-0.7, 0.7)
				local nx, ny = x + cos(a) * 0.035, y + sin(a) * 0.035
				stroke(c, x, y, nx, ny, 3.4 - i * 0.3, 3 - i * 0.3, 24, 18, 13, 0.8, 0.7)
				x, y = nx, ny
			end
		end
	end
	local function open(u, v)
		local t = -1
		for _, b in blobs do
			t = max(t, 1 - sqrt(((u - b[1]) / b[3]) ^ 2 + ((v - b[2]) / (b[3] * b[4])) ^ 2))
		end
		return t + noise(u * 5, v * 5, seed) * 0.6 + noise(u * 14, v * 14, seed + 2) * 0.28 + noise(u * 40, v * 40, seed + 4) * 0.12
	end
	each(c, function(u, v, x, y)
		local t = open(u, v)
		if t > -0.12 then
			lay(c, x, y, 40, 31, 22, smooth(-0.12, 0, t) * 0.4) -- soiled round the hole
		end
		if t > 0 then
			local r, g, b = under(u, v)
			local shade = 0.42 + 0.58 * smooth(0, 0.2, min(t, open(u - 0.012, v - 0.016))) -- shadow of the edge above
			lay(c, x, y, r * shade, g * shade, b * shade, 1)
			if t < 0.045 then
				lay(c, x, y, 176, 164, 142, 0.85 * smooth(0.045, 0.02, t) * (0.7 + noise(u * 60, v * 60, 1) * 0.5))
			end
		end
	end)
	return c
end
function Pictures.Adobe() -- mud bricks behind the plaster
	return fallen({ { 0.34, 0.4, 0.27, 0.9 }, { 0.78, 0.74, 0.16, 1.1 }, { 0.8, 0.2, 0.09, 1 } }, 3, function(u, v)
		local row = floor(v * 13)
		local col = u * 7 + (row % 2) * 0.5
		local fx, fy = col % 1, v * 13 % 1
		local own = noise(floor(col) * 3.7, row * 2.9, 4) * 0.4
		local grain = 0.86 + own + noise(u * 50, v * 50, 6) * 0.3
		if min(fx, 1 - fx) * 1.9 < 0.09 or min(fy, 1 - fy) < 0.1 then
			return 70 * grain, 54 * grain, 40 * grain
		end
		return 104 * grain, 80 * grain, 58 * grain
	end)
end
function Pictures.Lath() -- thin slats with the dark between them
	return fallen({ { 0.62, 0.34, 0.26, 1 }, { 0.2, 0.72, 0.15, 1.2 }, { 0.16, 0.18, 0.08, 1 } }, 11, function(u, v)
		local row = floor(v * 24)
		local fy = v * 24 % 1
		if fy < 0.24 then
			return 14, 11, 9
		end
		local grain = 0.8 + noise(row * 5.1, 2) * 0.4 + noise(u * 9, row * 3.3, 7) * 0.4 + noise(u * 60, v * 200, 5) * 0.2
		return 106 * grain, 82 * grain, 58 * grain
	end)
end

-- Wallpaper: faded flowers between stripes, stained, coming off in strips. Wraps sideways.
function Pictures.Paper()
	local c = canvas(1024, 160, 148, 120)
	c.wrap = true
	local torn = { { 0, 0.55, 0.03 }, { 0.25, 0, 0 }, { 0.5, 0.26, 0.01 }, { 0.75, 0, 0 } } -- each roll: how far it has come down
	each(c, function(u, v, x, y)
		local roll = floor(u * 4)
		local ru = u * 4 % 1
		local down = torn[roll + 1][2]
		local ragged = noise(ru * 5, roll * 9, 2) * 0.14 + noise(ru * 17, roll * 9, 6) * 0.05
		local side = noise(v * 9, roll * 5, 3) * 0.12 + 0.1
		local edge = down > 0 and min((v - down - ragged) * 1.2, 1) or 1
		if down > 0 and (ru < side or ru > 1 - side * 0.6) and v < down * 1.05 then
			edge = 0.03 + noise(v * 30, ru * 20, 4) * 0.03 -- strips left standing at the seams
		end
		local hole = 0.46 - abs(cloud(u, v, 2.2, 44))
		edge = min(edge, hole)
		if edge < 0 then
			return
		end
		local du, dv = u * 16 % 1 - 0.5, (v * 14 + (floor(u * 16) % 2) * 0.5) % 1 - 0.5
		local shade = floor(u * 16) % 2 == 0 and 1 or 0.9
		local far, turn = sqrt(du * du + dv * dv), math.atan2(dv, du)
		if far < 0.2 + 0.07 * cos(turn * 5) then
			shade *= far < 0.07 and 1.1 or 0.7
		elseif abs(du) < 0.02 and abs(dv) > 0.2 or abs(abs(du) - 0.47) < 0.018 then
			shade *= 0.76
		end
		shade *= 0.88 + 0.26 * cloud(u, v, 4, 50) + 0.08 * noise(u * 220, v * 220, 1)
		if ru < 0.012 then
			shade *= 0.6 -- the seam between two rolls
		end
		lay(c, x, y, 168 * shade, 154 * shade, 122 * shade, 1)
		if edge < 0.012 then
			lay(c, x, y, 206, 196, 170, 0.9) -- white torn edge
		elseif down > 0 and edge < 0.075 and ru > side and ru < 1 - side * 0.6 then -- the strip hanging over, its back to the room
			local k = 0.62 + edge * 6
			lay(c, x, y, 178 * k, 166 * k, 140 * k, 1)
		elseif down > 0 and edge < 0.12 and ru > side then
			lay(c, x, y, 20, 15, 10, 0.55 * smooth(0.12, 0.075, edge))
		end
		local t = cloud(u, v, 2.4, 61)
		lay(c, x, y, 92, 64, 34, smooth(0.08, 0.3, t) * 0.4)
		lay(c, x, y, 60, 40, 20, exp(-((t - 0.11) / 0.014) ^ 2) * 0.5)
		lay(c, x, y, 38, 29, 20, smooth(0.8 + 0.12 * tile(u, 0.3, 7, 9), 1, v) * 0.8 + smooth(0.13 + 0.16 * tile(u, 0.1, 5, 12), 0, v) * 0.6)
		lay(c, x, y, 23, 26, 18, mould(u, v, 20) * 0.78)
	end)
	return c
end

-- Years of dust: thick along the walls, a trodden path through the middle, leaves and crumbs.
function Pictures.Floor()
	local c = canvas(1024, 40, 32, 24)
	local rng = Random.new(21)
	each(c, function(u, v, x, y)
		local n = noise(u * 5, v * 5, 1) * 0.5 + noise(u * 13, v * 13, 2) * 0.25 + noise(u * 40, v * 40, 3) * 0.14
		local edge = min(u, 1 - u, v, 1 - v)
		lay(c, x, y, 58, 48, 36, 0.3 + n * 0.5)
		lay(c, x, y, 34, 27, 20, smooth(0.17 + n * 0.16, 0, edge) * 0.88)
		local t = noise(u * 2.7, v * 2.7, 12) + n * 0.5
		lay(c, x, y, 24, 18, 13, smooth(0.2, 0.42, t) * 0.62)
		lay(c, x, y, 18, 13, 9, exp(-((t - 0.24) / 0.014) ^ 2) * 0.5)
	end)
	for _ = 1, 900 do -- crumbs of plaster and splinters
		local a = rng:NextNumber()
		local near = rng:NextNumber() ^ 2.2 * 0.3
		local x, y = a, near
		local side = rng:NextInteger(1, 4)
		if side == 2 then y = 1 - near elseif side == 3 then x, y = near, a elseif side == 4 then x, y = 1 - near, a end
		local k = rng:NextNumber(0.5, 1)
		stroke(c, x, y, x + rng:NextNumber(-0.004, 0.004), y + rng:NextNumber(-0.004, 0.004), rng:NextNumber(1, 5), 1, 150 * k, 138 * k, 116 * k, 0.8)
	end
	for _ = 1, 150 do -- leaves blown in
		local x, y, a = rng:NextNumber(), rng:NextNumber(), rng:NextNumber(0, TAU)
		if rng:NextNumber() < 0.75 then
			if rng:NextNumber() < 0.5 then x = x < 0.5 and x * 0.35 or 1 - (1 - x) * 0.35 else y = y < 0.5 and y * 0.35 or 1 - (1 - y) * 0.35 end
		end
		local long, k = rng:NextNumber(0.008, 0.016), rng:NextNumber(0.6, 1.1)
		local mx, my = x + cos(a) * long, y + sin(a) * long
		stroke(c, x + 0.002, y + 0.003, mx + 0.002, my + 0.003, 3, 8, 10, 8, 6, 0.4)
		stroke(c, x, y, mx, my, 2, 8, 96 * k, 66 * k, 34 * k, 1)
		stroke(c, mx, my, mx + cos(a) * long, my + sin(a) * long, 8, 1, 88 * k, 60 * k, 30 * k, 1)
	end
	breathe()
	return c
end

-- Damp that has come through a ceiling: rings inside rings.
function Pictures.Damp()
	local c = canvas(512, 46, 32, 19)
	each(c, function(u, v, x, y)
		local n = noise(u * 3, v * 3, 5) * 0.8 + noise(u * 8, v * 8, 6) * 0.3 + noise(u * 24, v * 24, 7) * 0.12
		local t = 1 - sqrt((u - 0.42) ^ 2 + (v - 0.55) ^ 2) / 0.42 + n * 0.7
		local t2 = 1 - sqrt((u - 0.8) ^ 2 + (v - 0.2) ^ 2) / 0.17 + n * 0.6
		t = max(t, t2)
		local fade = smooth(0, 0.08, min(u, 1 - u, v, 1 - v))
		lay(c, x, y, 82, 58, 33, smooth(0, 0.5, t) * 0.55 * fade)
		for _, at in { 0.03, 0.2, 0.42 } do
			lay(c, x, y, 48, 31, 16, exp(-((t - at) / 0.022) ^ 2) * 0.62 * fade)
		end
		lay(c, x, y, 20, 22, 15, smooth(0.35, 0.95, t) * (0.35 + 0.65 * smooth(-0.1, 0.4, noise(u * 40, v * 40, 9) * 0.7 + noise(u * 90, v * 90, 8) * 0.7)) * 0.8 * fade)
	end)
	return c
end

-- A film of dirt on glass, rubbed thin in one place, with a crack.
function Pictures.Glass()
	local c = canvas(512, 74, 68, 54)
	local rng = Random.new(31)
	each(c, function(u, v, x, y)
		local n = noise(u * 4, v * 4, 1) * 0.5 + noise(u * 12, v * 12, 2) * 0.3 + noise(u * 60, v * 60, 3) * 0.18
		local pane = min(u % 0.5, 0.5 - u % 0.5, v % 0.5, 0.5 - v % 0.5)
		local k = 0.38 + n * 0.4 + 0.5 * smooth(0.1, 0, pane) + 0.2 * v - 0.28 * smooth(0.2, 0, sqrt((u - 0.66) ^ 2 + (v - 0.4) ^ 2) + n * 0.1)
		lay(c, x, y, 78, 70, 54, clamp(k, 0.06, 0.94))
	end)
	for _ = 1, 26 do
		drip(c, rng, rng:NextNumber(), rng:NextNumber(0, 0.5), rng:NextNumber(0.2, 0.5), rng:NextNumber(0.003, 0.012), 44, 37, 27, rng:NextNumber(0.2, 0.5))
	end
	for i = 1, 7 do
		local a, x, y = i * 0.9 + rng:NextNumber(-0.3, 0.3), 0.27, 0.68
		for _ = 1, rng:NextInteger(3, 8) do
			local nx, ny = x + cos(a) * 0.05, y + sin(a) * 0.05
			stroke(c, x, y, nx, ny, 1.8, 1.4, 196, 202, 194, 0.7)
			x, y, a = nx, ny, a + rng:NextNumber(-0.35, 0.35)
		end
	end
	return c
end

-- What is left in the frame of a smashed window.
function Pictures.Shards()
	local c = canvas(512, 120, 130, 126)
	local rng = Random.new(17)
	local n, rim = 19, {}
	for i = 1, n do
		rim[i] = i % 2 == 0 and rng:NextNumber(0.42, 0.62) or rng:NextNumber(0.2, 0.42)
	end
	local function hole(u, v)
		local a = math.atan2(v - 0.47, u - 0.52) / TAU % 1 * n
		local i = floor(a)
		local t = a - i
		return rim[i % n + 1] * (1 - t) + rim[(i + 1) % n + 1] * t
	end
	each(c, function(u, v, x, y)
		local out = sqrt((u - 0.52) ^ 2 + (v - 0.47) ^ 2) - hole(u, v)
		if out > 0 then
			local dirt = noise(u * 6, v * 6, 2) * 0.3 + noise(u * 30, v * 30, 3) * 0.2
			lay(c, x, y, 92, 98, 92, 0.4 + dirt + 0.3 * smooth(0.08, 0, min(u, 1 - u, v, 1 - v)))
			lay(c, x, y, 206, 214, 208, 0.85 * smooth(0.012, 0.002, out))
		end
	end)
	for i = 1, n, 2 do
		local a = (i + 0.0) / n * TAU
		local r = rim[(i % n) + 1]
		stroke(c, 0.52 + cos(a) * r, 0.47 + sin(a) * r, 0.52 + cos(a) * 0.9, 0.47 + sin(a) * 0.9, 1.6, 1.2, 190, 198, 192, 0.6)
	end
	return c
end

-- A pair of curtains nobody has touched for years.
function Pictures.Rag()
	local c = canvas(512, 96, 88, 74)
	each(c, function(u, v, x, y)
		local left = u < 0.5
		local w = left and u or 1 - u
		local wide = 0.4 - 0.15 * sin(min(v * 1.5, 1) * math.pi * 0.9) + noise(v * 4, left and 1 or 9) * 0.1 + noise(v * 22, left and 2 or 8) * 0.025
		local low = (left and 0.93 or 0.72) + noise(u * 9, 3, left and 1 or 6) * 0.22 + noise(u * 34, 5) * 0.07
		local slit = noise(u * 26, v * 1.3, 15) - 0.52 + 0.4 * v
		local moth = noise(u * 11, v * 11, 21) + noise(u * 28, v * 28, 22) * 0.4 - 0.42
		if w < wide and v < low and slit < 0.1 and moth < 0 then
			local fold = 0.62 + 0.3 * sin((w / wide) * 24 + noise(v * 3, 7) * 3) + 0.16 * noise(u * 120, v * 120, 2)
			fold *= 1 - 0.45 * smooth(low - 0.4, low, v)
			if moth > -0.04 or slit > 0.07 then
				fold *= 0.55
			end
			lay(c, x, y, 138 * fold, 126 * fold, 104 * fold, 0.98)
			lay(c, x, y, 54, 38, 22, smooth(0.05, 0.4, noise(u * 4, v * 4, 33)) * 0.5)
		end
	end)
	stroke(c, 0, 0.012, 1, 0.02, 9, 9, 40, 32, 24, 1)
	return c
end

-- A cobweb whose corner is at the top left.
function Pictures.Web()
	local c = canvas(512, 170, 168, 160)
	local rng = Random.new(44)
	local spokes = {}
	for i = 0, 8 do
		spokes[i] = { a = math.rad(2 + i * 10.7 + (i > 0 and i < 8 and rng:NextNumber(-3, 3) or 0)), long = rng:NextNumber(0.72, 0.98) }
		local s = spokes[i]
		stroke(c, 0, 0, cos(s.a) * s.long, sin(s.a) * s.long, 2.2, 1.4, 178, 176, 166, 0.75, 0.5)
	end
	for ring = 1, 15 do
		local r = 0.05 + ring * 0.052 + rng:NextNumber(-0.008, 0.008)
		for i = 0, 7 do
			local a, b = spokes[i], spokes[i + 1]
			if r < min(a.long, b.long) and rng:NextNumber() < 0.86 then
				local mid, sag = (a.a + b.a) / 2, r * rng:NextNumber(0.86, 0.93)
				local mx, my = cos(mid) * sag, sin(mid) * sag
				stroke(c, cos(a.a) * r, sin(a.a) * r, mx, my, 1.4, 1.3, 172, 170, 160, 0.55)
				stroke(c, mx, my, cos(b.a) * r, sin(b.a) * r, 1.3, 1.4, 172, 170, 160, 0.55)
			end
		end
		breathe()
	end
	each(c, function(u, v, x, y) -- dust caught in it
		local far = sqrt(u * u + v * v)
		lay(c, x, y, 120, 116, 106, smooth(0.62, 0, far) * clamp(0.16 + noise(u * 9, v * 9, 4) * 0.5, 0, 0.42))
	end)
	return c
end

-- An old newspaper page.
function Pictures.News()
	local c = canvas(256, 150, 136, 104)
	local rng = Random.new(3)
	each(c, function(u, v, x, y)
		local edge = min(u, 1 - u, v, 1 - v) - 0.02 - abs(noise(u * 9, v * 9, 2)) * 0.05
		if edge > 0 then
			local k = 0.86 + noise(u * 5, v * 5, 1) * 0.3 - 0.35 * smooth(0.07, 0, edge)
			lay(c, x, y, 176 * k, 160 * k, 122 * k, 1)
		end
	end)
	for i = 0, 9 do
		stroke(c, 0.12 + i * 0.078, 0.1, 0.165 + i * 0.078, 0.1, 13, 13, 30, 26, 20, 0.85)
	end
	stroke(c, 0.1, 0.17, 0.9, 0.17, 1.4, 1.4, 40, 34, 26, 0.8)
	for i = 0, 6 do
		stroke(c, 0.13 + i * 0.11, 0.225, 0.19 + i * 0.11, 0.225, 8, 8, 34, 30, 22, 0.8)
	end
	for col = 0, 2 do
		for row = 0, 22 do
			local y = 0.3 + row * 0.028
			if not (col == 1 and row > 3 and row < 14) then
				stroke(c, 0.1 + col * 0.28, y, 0.1 + col * 0.28 + (row % 6 == 5 and rng:NextNumber(0.08, 0.18) or 0.24), y, 2.4, 2.4, 62, 54, 42, 0.62)
			end
		end
	end
	for y = 100, 176 do
		for x = 98, 160 do
			local dx, dy = (x - 129) / 26, (y - 136) / 34
			lay(c, x, y, 40, 35, 28, dx * dx + dy * dy < 0.5 and 0.55 or 0.85)
		end
	end
	return c
end

-- A framed photograph. Somebody has been at the face.
function Pictures.Portrait()
	local c = canvas(256, 60, 44, 30, 255)
	local rng = Random.new(12)
	each(c, function(u, v, x, y)
		local frame = min(u, 1 - u, v, 1 - v)
		if frame < 0.085 then
			local k = (0.6 + 0.6 * sin(frame / 0.085 * math.pi)) * (0.85 + noise(u * 60, v * 9, 1) * 0.4)
			lay(c, x, y, 66 * k, 46 * k, 30 * k, 1)
			return
		end
		local n = 0.9 + noise(u * 9, v * 9, 4) * 0.4 + noise(u * 90, v * 90, 5) * 0.16
		local oval = sqrt(((u - 0.5) / 0.36) ^ 2 + ((v - 0.5) / 0.4) ^ 2)
		local r, g, b = 134, 114, 82
		if oval < 1 then
			local k = 0.62 - 0.2 * oval
			r, g, b = 146 * k, 124 * k, 90 * k
			if ((u - 0.5) / 0.3) ^ 2 + ((v - 0.98) / 0.33) ^ 2 < 1 then
				r, g, b = 34, 28, 21 -- shoulders in black
			end
			if ((u - 0.5) / 0.115) ^ 2 + ((v - 0.44) / 0.16) ^ 2 < 1 then
				local side = 0.75 + (u - 0.5) * 2.4
				r, g, b = 176 * side, 152 * side, 116 * side
			end
			if ((u - 0.5) / 0.135) ^ 2 + ((v - 0.335) / 0.1) ^ 2 < 1 and v < 0.36 then
				r, g, b = 28, 22, 17
			end
		end
		lay(c, x, y, r * n, g * n, b * n, 1)
	end)
	for i = 1, 26 do -- scratched out
		local a, x, y = rng:NextNumber(-0.6, 0.6), 0.5 + rng:NextNumber(-0.05, 0.05), 0.43 + rng:NextNumber(-0.07, 0.06)
		local l = rng:NextNumber(0.05, 0.13)
		stroke(c, x - cos(a) * l, y - sin(a) * l, x + cos(a) * l, y + sin(a) * l, 2.4, 1, i % 3 == 0 and 200 or 22, i % 3 == 0 and 184 or 17, i % 3 == 0 and 150 or 13, 0.9)
	end
	return c
end

-- Red and white, long ago. Wraps sideways; made for something 4 studs by 0.7.
function Pictures.Stripes()
	local c = canvas(256, 128, 34, 26, 255)
	each(c, function(u, v, x, y)
		local red = (u + v * 0.2) % 0.5 < 0.25
		local n = 0.82 + tile(u, v, 5, 1) * 0.4 + tile(u, v, 26, 2) * 0.22
		lay(c, x, y, (red and 126 or 166) * n, (red and 32 or 156) * n, (red and 24 or 134) * n, 1)
		lay(c, x, y, 74, 42, 24, smooth(0.12, 0.3, tile(u, v, 7, 5) + tile(u, v, 31, 6) * 0.4) * 0.9)
		lay(c, x, y, 34, 27, 20, smooth(0.55, 1, v) * 0.55)
	end)
	return c
end

-- Old straw, for the round bale: thousands of stalks over the dark between them.
function Pictures.Straw()
	local c = canvas(512, 58, 44, 24, 255)
	c.wrap = true
	local r = Random.new(41)
	for i = 1, 5200 do
		local deep = i / 5200 -- the ones on top are the palest
		local x, y = r:NextNumber(), r:NextNumber()
		local turn = r:NextNumber() < 0.75 and r:NextNumber(-0.32, 0.32) or r:NextNumber(-1.5, 1.5)
		local long = r:NextNumber(0.03, 0.12)
		local tone = (0.42 + 0.5 * deep) * r:NextNumber(0.72, 1.12)
		stroke(c, x, y, x + cos(turn) * long, y + sin(turn) * long, r:NextNumber(0.5, 1.3), 0.4, 176 * tone, 148 * tone, 92 * tone, 0.9, 0.7)
		if i % 40 == 0 then
			breathe()
		end
	end
	each(c, function(u, v, x, y) -- rain and mould
		lay(c, x, y, 34, 28, 18, smooth(-0.1, 0.6, cloud(u, v, 3, 61)) * 0.55)
	end)
	return c
end

function Grime.paint(name)
	local c = Pictures[name]()
	return require(ServerStorage.CreatureBuilders.Paint).save(c.buf, c.size, "Dirt " .. name)
end

-- An existing picture in quieter colours. shift(r, g, b, u, v) gets and gives 0-255.
function Grime.tone(from, size, name, shift)
	local Paint = require(ServerStorage.CreatureBuilders.Paint)
	local buf = Paint.load(Content.fromUri(from), size)
	for y = 0, size - 1 do
		for x = 0, size - 1 do
			local i = (y * size + x) * 4
			local r, g, b = shift(readu8(buf, i), readu8(buf, i + 1), readu8(buf, i + 2), x / size, y / size)
			writeu8(buf, i, clamp(r, 0, 255))
			writeu8(buf, i + 1, clamp(g, 0, 255))
			writeu8(buf, i + 2, clamp(b, 0, 255))
		end
		breathe()
	end
	return Paint.save(buf, size, name)
end

return Grime
