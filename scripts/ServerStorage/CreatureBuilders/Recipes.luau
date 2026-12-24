-- How each cryptid is painted, where its fur grows, and how its head and mouth are built.
-- Positions are in studs from the creature's root part, before it is scaled up; forward is -Z.
--
-- For every creature: paint -> see Paint, grow -> see Fur, head and mouth -> see Maw, extras -> see
-- Extras; tones and hair = the four colours of its coat and how they are painted, match = how much brighter
-- those are than its skin -> see Fur; throat = the dark lump that closes the neck when the head tips back.
local rgb = Color3.fromRGB
local V3 = Vector3.new
local abs, max, min, sqrt, clamp, noise = math.abs, math.max, math.min, math.sqrt, math.clamp, math.noise
local sin, cos, rad, deg, atan2 = math.sin, math.cos, math.rad, math.deg, math.atan2
local UPPER, LOWER = { 1, 0, 0 }, { 0, 1, 0 } -- what a tooth is rooted in: skull or jaw

local function smooth(a, b, x) -- 0 at a, 1 at b
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- Distance from the closest of two mirrored eyes.
local function eye(left, right, x, y, z)
	local e = x < 0 and left or right
	local dx, dy, dz = x - e.x, y - e.y, z - e.z
	return e, dx, dy, dz, sqrt(dx * dx + dy * dy + dz * dz)
end

local function shade(floor, power, dirt, scale)
	return function(p, open)
		return (floor + (1.08 - floor) * open ^ power) * (1 - dirt * 0.5 + dirt * noise(p.X * scale, p.Y * scale, p.Z * scale + 7))
	end
end

local R = {}

---------------------------------------------------------------- Mothman
do
	-- each eye is a dome: the middle of its rim, the way it faces, the rim's radius and the dome's height
	local function dome(at, face, r, high)
		face = face.Unit
		local ball = (r * r + high * high) / (2 * high)
		local side = face:Cross(Vector3.yAxis).Unit
		return { at = at, face = face, r = r, core = at + face * (high - ball), side = side, up = side:Cross(face) }
	end
	local left = dome(V3(-0.6545, 1.8685, -0.7560), V3(-0.784, 0.199, -0.588), 0.452, 0.21)
	local right = dome(V3(0.6681, 1.8803, -0.7859), V3(0.729, 0.199, -0.654), 0.436, 0.227)
	local function rim(p) -- how far from the nearest eye's middle, in rims; and how far in front of its rim
		local e = p.X < 0 and left or right
		local d = p - e.at
		local h = d:Dot(e.face)
		return (d - e.face * h).Magnitude / e.r, h, e
	end
	local dark = shade(0.2, 1.4, 0.28, 2.1)
	-- 0 at the edge of the collar, growing towards the top of the skull
	local function skull(p) return ((p.Y - 1.23) - 0.715 * (p.Z + 0.78)) / 1.229 end
	R.Mothman = {
		throat = { at = V3(0, 1.28, -0.10), size = V3(1.5, 1.25, 1.5), color = rgb(58, 51, 45) },
		tones = { rgb(50, 39, 30), rgb(78, 63, 50), rgb(104, 89, 74), rgb(150, 132, 112) },
		hair = { tips = 1.4, root = 0.2, curve = 1.05 }, match = 0.78,
		look = { glow = rgb(255, 34, 14), strength = 3 },
		density = 120,
		paint = {
			grade = { sat = 0.45, gain = 0.40, gamma = 1.15, tint = { 1, 0.94, 0.87 }, cap = 0.30 },
			lift = { gain = { 2.6, 2.15, 1.75 }, gamma = 1.18, least = { 46, 35, 26 } },
			relief = 3.2, reach = 0.45, glows = true,
			rough = function(l) return 0.95 - 0.12 * l end,
			vertex = function(p, n, open, part)
				local k = dark(p, open)
				if part:find("Leg") or part:find("Foot") or part:find("Hand") or part:find("Lower") then
					k *= 0.75
				elseif part == "Head" then
					k *= 1 - 0.35 * smooth(0, 0.12, skull(p)) -- dark against the pale collar
				end
				return k, k * 0.97, k * 0.93
			end,
			texelParts = { Head = true },
			-- Eyes like a real moth's: hundreds of facets, brightest where they look.
			texel = function(x, y, z, r, g, b)
				local p = V3(x, y, z)
				local out, h, e = rim(p)
				if out > 1.22 or h < -0.12 then
					return r, g, b
				end
				local eye = 1 - smooth(0.955, 1.0, out)
				local lash = 1 - 0.75 * (1 - smooth(1.0, 1.2, out)) -- the skin sinks into shadow around it
				r, g, b = r * lash, g * lash, b * lash
				if eye <= 0 then
					return r, g, b
				end
				local d = (p - e.core).Unit
				local turn = math.acos(clamp(d:Dot(e.face), -1, 1))
				local a, c = d:Dot(e.side), d:Dot(e.up)
				local len = max(1e-4, sqrt(a * a + c * c))
				local u, v = a / len * turn * 21, c / len * turn * 21
				local row = math.floor(v / 0.866 + 0.5)
				local cx = math.floor(u - row * 0.5 + 0.5) + row * 0.5
				local hx, hy = u - cx, v - row * 0.866
				local cell = clamp((0.5 - sqrt(hx * hx + hy * hy)) / 0.16, 0, 1)
				local core = 0.14 + 0.86 * clamp(1 - (turn / 0.98) ^ 2, 0, 1)
				local q = (0.35 + 0.65 * cell) * core
				local k = 1 - eye
				return r * k + (96 * q + 8) * eye, g * k + (7 * q + 2) * eye, b * k + (6 * q + 2) * eye, 0.13, (0.1 + 0.9 * cell) * core * eye, eye
			end,
		},
		-- The head turns on its own inside the collar.
		head = { whole = function(p) return smooth(-0.22, 0.05, skull(p)) end },
		extras = function(rig, Extras, preview)
			Extras.wings(rig, { color = "rbxassetid://135923623496380", relief = "rbxassetid://71095419570015", tint = rgb(150, 138, 128), size = 7.2, root = V3(0.35, 1.0, 1.05), preview = preview })
			Extras.feelers(rig, { curve = { V3(0.24, 2.34, -0.98), V3(0.42, 2.95, -1.45), V3(1.05, 3.65, -1.05), V3(1.75, 3.35, -0.25) }, wide = 0.42, count = 52, stem = rgb(24, 19, 16), barb = rgb(58, 47, 38), preview = preview })
		end,
		grow = function(p, n, part, r, g, b, rng)
			local limb = part:find("Arm") or part:find("Leg")
			local h = part == "Head" and skull(p) or 0
			if h > 0.02 then
				-- dark fuzz over the skull, combed back from the eyes; none on the eyes themselves
				local out, front = rim(p)
				if out < 1.09 and front > -0.14 then
					return nil
				elseif h < 0.26 and rng:NextNumber() < 0.75 then -- a pale beard that closes the collar under the chin
					return { length = rng:NextNumber(0.6, 1.05), width = rng:NextNumber(0.13, 0.22), lift = 0.26, down = V3(p.X * 0.3, -1, -0.2), bright = 9, times = 3 }
				end
				local near = 1 - 0.55 * smooth(1.5, 1.1, out) -- shorter around the eyes
				return { length = rng:NextNumber(0.16, 0.42) * near, width = rng:NextNumber(0.045, 0.09), lift = 0.42, down = V3(p.X * 0.7, 0.1, 1), bright = 1.6, most = 2 }
			elseif not limb and p.Y > 0.2 and r + g + b > 0.24 then -- the pale collar
				if rng:NextNumber() < 0.4 then
					return nil
				end
				return { length = rng:NextNumber(0.42, 0.82), width = rng:NextNumber(0.12, 0.22), lift = 0.42, bright = 1.1 }
			elseif part:find("Hand") or part:find("Foot") or part == "Head" then
				return nil
			end
			return { length = rng:NextNumber(0.16, 0.34), width = rng:NextNumber(0.035, 0.075), lift = 0.26, bright = 0.45, most = 2 }
		end,
	}
end

---------------------------------------------------------------- Chupacabra
do
	local left = { x = -0.1963, y = 0.4000, z = -1.8127, r = 0.1232 }
	local right = { x = 0.2185, y = 0.4000, z = -1.8154, r = 0.1196 }
	local dark = shade(0.12, 1.5, 0.45, 3.4)
	local claws = { -- last knuckle to tip, for both hands
		{ V3(1.56, -1.92, -0.98), V3(1.36, -2.00, -0.93) }, { V3(1.60, -1.97, -0.90), V3(1.34, -2.01, -0.91) },
		{ V3(1.59, -1.92, -0.80), V3(1.41, -2.03, -0.82) }, { V3(1.46, -1.63, -1.15), V3(1.49, -1.92, -1.12) },
	}
	-- how far along a claw a point is: 0 at the knuckle, 1 at the tip
	local function claw(x, y, z)
		local best, along = 0.13, -1
		local p = V3(abs(x), y, z)
		for _, c in claws do
			local axis = c[2] - c[1]
			local t = (p - c[1]):Dot(axis) / axis:Dot(axis)
			local d = (p - c[1] - axis * clamp(t, 0, 1)).Magnitude
			if d < best and t > -0.4 then
				best, along = d, t
			end
		end
		return along
	end
	R.Chupacabra = {
		throat = { at = V3(0, 0.15, -0.46), size = V3(0.56, 0.6, 0.8), color = rgb(20, 17, 16) },
		tones = { rgb(16, 14, 13), rgb(34, 29, 26), rgb(58, 50, 44), rgb(92, 82, 72) },
		hair = { tips = 1.3, root = 0.14, curve = 1.15 }, match = 0.7,
		look = { glow = rgb(255, 26, 10), strength = 4 },
		density = 26,
		paint = {
			grade = { sat = 0.5, gain = 0.66, gamma = 1.3, tint = { 1, 0.93, 0.87 }, cap = 0.5 },
			lift = { gain = { 1.5, 1.12, 0.94 }, gamma = 1.2, blotch = 0.85, scale = 3.2, least = { 44, 27, 19 } }, -- raw, mangy patches
			relief = 3.4, reach = 0.35,
			rough = function(l) return 0.74 - 0.26 * l end, -- leathery hide, damp where it is pale
			vertex = function(p, n, open, part)
				local k = dark(p, open)
				k *= 1 - 0.35 * clamp(n.Y, 0, 1) -- darker along the back
				if part:find("Hand") or part:find("Foot") then
					k *= 1.35
				end
				-- a raw, reddish tinge where the skin is thin
				return k, k * (0.93 + 0.07 * open), k * (0.90 + 0.10 * open)
			end,
			texelParts = { Head = true, LeftHand = true, RightHand = true },
			-- Raw gums and sore skin around the eyes; the eyeballs themselves are part of the mouth's mesh.
			texel = function(x, y, z, r, g, b, part)
				if part ~= "Head" then
					local t = claw(x, y, z)
					local horn = smooth(-0.3, 0.05, t)
					-- split, dirty horn: yellow at the knuckle, black at the tip
					local streak = 0.72 + 0.55 * noise(x * 7 + y * 9, z * 34, y * 6) + 0.25 * noise(x * 30, y * 30, z * 60)
					local k = streak * (1 - 0.72 * smooth(0.25, 1, t))
					return r + (88 * k - r) * horn, g + (66 * k - g) * horn, b + (44 * k - b) * horn, 0.92 - 0.3 * horn, 0, 0.35 * horn
				end
				local e, dx, dy, dz, d = eye(left, right, x, y, z)
				-- a wet black nose
				local tip = smooth(-2.075, -2.115, z + 0.02 * noise(x * 20, y * 20)) * smooth(0.035, 0.065, y)
				if tip > 0 then
					local hole = min(sqrt((x - 0.044) ^ 2 + ((y - 0.135) * 0.8) ^ 2), sqrt((x + 0.044) ^ 2 + ((y - 0.135) * 0.8) ^ 2))
					local pit = smooth(0.030, 0.018, hole)
					local grain = 0.8 + 0.5 * noise(x * 90, y * 90, z * 90)
					local k = (1 - pit) * grain
					local damp = clamp(0.5 + 0.55 * noise(x * 90, y * 90, z * 90) + 0.4 * pit, 0.34, 0.95) -- glistens in spots, not in one white patch
					return r + (17 * k - r) * tip, g + (14 * k - g) * tip, b + (14 * k - b) * tip, damp, 0, tip * 0.8
				end
				-- the muzzle: the picture had it in bright patches
				local muzzle = smooth(-1.45, -1.62, z) * 0.75
				if muzzle > 0 then
					local l = 0.3 * r + 0.59 * g + 0.11 * b
					l = l / (1 + l / 60)
					r, g, b = r + (l * 1.04 - r) * muzzle, g + (l * 0.92 - g) * muzzle, b + (l * 0.86 - b) * muzzle
				end
				-- the gums above the teeth: wet and raw
				local gum = z > -1.8 and 0.165 + (z + 1.6) * 0.65 or max(-0.04, 0.035 + (z + 1.8) * 0.36)
				if z < -1.58 and y < gum + 0.10 then
					local k = (1 - smooth(gum + 0.05, gum + 0.10, y)) * smooth(-1.58, -1.66, z)
					return r * (1 - 0.35 * k), g * (1 - 0.62 * k), b * (1 - 0.62 * k), 0.34, 0, k
				end
				if d < e.r * 1.7 and dz < e.r then
					local near = 0.30 + 0.70 * smooth(e.r * 1.1, e.r * 1.65, d)
					return r * near, g * near * 0.9, b * near * 0.88
				end
				return r, g, b
			end,
		},
		-- A long neck bends in two places. The model had no lower jaw at all, so it gets one.
		head = {
			skull = { at = V3(0, 0.42, -1.32), weight = function(p) return smooth(1.12, 1.42, -p.Z + 0.35 * (p.Y - 0.42)) end },
			jaw = { at = V3(0, 0.30, -1.45), weight = function() return 0 end },
		},
		mouth = {
			skull = V3(0, 0.42, -1.32), jaw = V3(0, 0.30, -1.45), tongue = V3(0, 0.02, -1.78),
			build = function(b, _, _, Maw)
				local rows = { -- z, height of the lip, half width, depth, how much it follows the jaw
					{ -1.28, 0.330, 0.100, 0.050, 0 }, { -1.38, 0.265, 0.128, 0.075, 0.30 }, { -1.47, 0.232, 0.150, 0.112, 0.75 }, { -1.55, 0.196, 0.157, 0.138, 1 }, { -1.63, 0.138, 0.158, 0.146 },
					{ -1.70, 0.085, 0.155, 0.142 }, { -1.80, 0.028, 0.150, 0.130 }, { -1.90, -0.008, 0.138, 0.118 }, { -2.00, -0.038, 0.118, 0.105 }, { -2.08, -0.048, 0.090, 0.092 }, { -2.14, -0.048, 0.055, 0.070 }, { -2.17, -0.046, 0.020, 0.040 },
				}
				local function at(z)
					for i = 1, #rows - 1 do
						local a, c = rows[i], rows[i + 1]
						if z <= a[1] and z >= c[1] then
							local t = (z - a[1]) / (c[1] - a[1])
							return a[2] + (c[2] - a[2]) * t, a[3] + (c[3] - a[3]) * t
						end
					end
					return rows[#rows][2], rows[#rows][3]
				end
				b:mandible(rows)
				b:tongue({ from = V3(0, 0.115, -1.58), to = V3(0, -0.045, -2.10), wide = 0.14, thick = 0.045, arch = 0.01 })
				for _, e in { left, right } do
					local s = e.x < 0 and -1 or 1
					b:ball(UPPER, V3(e.x, e.y, e.z), e.r * 1.05, V3(s * 0.62, 0.0, -0.78), Maw.Eyes.black)
				end
				local rng = b.rng
				for _, s in { -1, 1 } do
					local z = -1.66
					while z > -2.09 do
						local y, w = at(z)
						local fang = z < -1.985 and z > -2.05
						b:tooth(UPPER, V3(s * (w + 0.002), y + 0.03, z), V3(s * 0.20, -1, -0.12 + rng:NextNumber(-0.12, 0.12)), V3(s, 0, 0), { long = fang and 0.20 or rng:NextNumber(0.065, 0.115), wide = fang and 0.046 or rng:NextNumber(0.026, 0.036), hook = -0.12 })
						local y2, w2 = at(z - 0.028)
						local low = z < -2.0
						b:tooth(LOWER, V3(s * w2 * 0.80, y2 - 0.012, z - 0.028), V3(s * 0.12, 1, -0.1 + rng:NextNumber(-0.12, 0.12)), V3(s, 0, 0), { long = low and 0.15 or rng:NextNumber(0.055, 0.095), wide = low and 0.04 or 0.028, hook = -0.1 })
						z -= rng:NextNumber(0.045, 0.062)
					end
					for i = 0, 3 do
						local y, w = at(-1.55 - i * 0.032)
						b:strand(V3(s * w * 0.93, y + 0.05, -1.55 - i * 0.032), V3(s * w * 0.9, y - 0.015, -1.56 - i * 0.036), 0.017 - i * 0.003)
					end
				end
				for i = -2, 2 do
					b:tooth(UPPER, V3(i * 0.029, -0.012, -2.135 + abs(i) * 0.006), V3(i * 0.05, -1, -0.25), V3(0, 0, -1), { long = rng:NextNumber(0.05, 0.075), wide = 0.024, hook = -0.1 })
					b:tooth(LOWER, V3(i * 0.022, -0.06, -2.12 + abs(i) * 0.008), V3(i * 0.05, 1, -0.2), V3(0, 0, -1), { long = rng:NextNumber(0.04, 0.06), wide = 0.02, hook = -0.1 })
				end
			end,
		},
		lids = {
			skull = V3(0, 0.42, -1.32), skin = true,
			build = function(b)
				for _, e in { left, right } do
					local s = e.x < 0 and -1 or 1
					b:lids(UPPER, V3(e.x, e.y, e.z), e.r * 1.05, V3(s * 0.62, 0.0, -0.78), -s, { -24, 7, 4 }, { -24, -33, 4 }, 0.09, 0.15)
				end
			end,
		},
		-- Mange: a few stiff bristles along the spine and neck, bald everywhere else.
		grow = function(p, n, part, r, g, b, rng)
			if part == "UpperTorso" and n.Y > 0.25 and abs(p.X) < 0.34 then
				return { length = rng:NextNumber(0.22, 0.5), width = rng:NextNumber(0.06, 0.12), lift = 1.1, down = Vector3.new(0, -0.25, 1), bright = 0.7 }
			elseif part == "Head" and n.Y > 0.1 and p.Z > -1.35 and p.Y < 0.75 then
				return { length = rng:NextNumber(0.1, 0.24), width = rng:NextNumber(0.05, 0.09), lift = 0.8, down = Vector3.new(0, -0.2, 1), bright = 0.7 }
			elseif (part:find("UpperArm") or part == "LowerTorso" or part:find("UpperLeg")) and rng:NextNumber() < 0.22 then
				return { length = rng:NextNumber(0.08, 0.2), width = rng:NextNumber(0.04, 0.08), lift = 0.5, bright = 0.8 }
			end
			return nil
		end,
	}
end

---------------------------------------------------------------- Bigfoot
do
	local left = { x = -0.2307, y = 1.5100, z = -1.318, r = 0.075 }
	local right = { x = 0.2534, y = 1.5073, z = -1.320, r = 0.075 }
	local dark = shade(0.14, 1.5, 0.4, 1.7)
	R.Bigfoot = {
		throat = { at = V3(0, 0.88, -0.36), size = V3(1.15, 1.35, 1.32), color = rgb(20, 14, 10) },
		tones = { rgb(54, 29, 12), rgb(86, 48, 22), rgb(118, 70, 35), rgb(152, 98, 54) },
		hair = { tips = 1.35, root = 0.22, curve = 1 }, match = 0.7,
		look = { glow = rgb(255, 130, 36), strength = 5 },
		density = 92,
		paint = {
			grade = { sat = 0.30, gain = 0.27, gamma = 1.2, tint = { 1, 0.89, 0.78 }, cap = 0.24 },
			lift = { gain = { 1.4, 1.05, 0.78 }, least = { 58, 34, 18 } },
			relief = 3, reach = 0.5,
			rough = function(l) return 0.96 - 0.22 * l end,
			vertex = function(p, n, open, part)
				local k = dark(p, open)
				if part:find("Foot") or part:find("LowerLeg") then -- mud up to the knees
					local mud = clamp((-2.6 - p.Y) / 1.0, 0, 1) * 0.5
					return k * (1 - 0.35 * mud), k * (1 - 0.45 * mud), k * (1 - 0.6 * mud)
				end
				if part == "Head" then
					-- the face stays in the dark of its own hood, bare leather only a little lighter than the coat
					k *= p.Z < -0.9 and abs(p.X) < 0.5 and p.Y < 1.95 and 0.74 or 0.6
				end
				return k, k, k
			end,
			texelParts = { Head = true },
			texel = function(x, y, z, r, g, b)
				-- the model's mouth hangs open; the picture had lips painted over the inside of it
				local inside = smooth(0.205, 0.172, abs(x)) * smooth(-1.06, -1.10, z) * smooth(-1.565, -1.525, z) * smooth(0.845, 0.875, y) * smooth(1.255, 1.215, y)
				if inside > 0 then
					local k = (0.04 + 0.96 * smooth(-1.16, -1.46, z)) * (0.8 + 0.6 * noise(x * 26, y * 26, z * 26)) -- black at the back
					local o = 1 - inside
					return r * o + 34 * k * inside, g * o + 10 * k * inside, b * o + 10 * k * inside, 0.95, 0, inside
				end
				local e, dx, dy, dz, d = eye(left, right, x, y, z)
				local hollow = 0.36 + 0.64 * smooth(e.r * 0.8, e.r + 0.15, d) -- deep under the brow
				return r * hollow, g * hollow, b * hollow
			end,
		},
		head = {
			whole = function(p) return max(smooth(1.15, 1.5, p.Y), smooth(-0.92, -1.06, p.Z) * smooth(0.55, 0.68, p.Y)) end,
			jaw = { at = V3(0, 1.08, -0.95), weight = function(p)
				local dy, dz = 1.08 - p.Y, -0.95 - p.Z
				local a = deg(atan2(dy, dz))
				return smooth(0, 15, a) * (1 - smooth(55, 85, a)) * smooth(0.10, 0.24, sqrt(dy * dy + dz * dz)) * (1 - smooth(0.27, 0.33, abs(p.X)))
			end },
		},
		mouth = {
			jaw = V3(0, 1.08, -0.95), tongue = V3(0, 0.95, -1.30), tint = rgb(206, 184, 150),
			build = function(b, _, _, Maw)
				local rng = b.rng
				-- Animal eye-shine: small brown eyes far back under the brow that throw light back.
				for _, e in { left, right } do
					local s = e.x < 0 and -1 or 1
					b:ball(UPPER, V3(e.x, e.y, e.z + 0.042), 0.080, V3(s * 0.10, -0.07, -1), Maw.Eyes.brown)
				end
				local upper, lower = {}, {}
				local function high(a) return V3(0.188 * sin(rad(a)), 1.200, -1.20 - 0.275 * cos(rad(a))) end
				local function low(a)
					local z = -1.19 - 0.305 * cos(rad(a))
					return V3(0.168 * sin(rad(a)), 0.985 + (z + 1.2) / 0.3 * 0.1, z)
				end
				for a = -84, 84, 12 do
					table.insert(upper, high(a) + V3(0, 0.012, 0))
					table.insert(lower, low(a) - V3(0, 0.006, 0))
				end
				b:ridge(UPPER, upper, 0.036, 0.040, Vector3.yAxis)
				b:ridge(LOWER, lower, 0.032, 0.036, Vector3.yAxis)
				b:tongue({ from = V3(0, 1.0, -1.14), to = V3(0, 0.935, -1.43), wide = 0.21, thick = 0.055, arch = 0.025 })
				for a = -78, 78, 12 do
					local out = V3(sin(rad(a)), 0, -cos(rad(a)))
					local fang, back = abs(a) == 30, abs(a) > 45
					b:tooth(UPPER, high(a) - V3(0, 0.016, 0), V3(0, -1, 0) + out * 0.10, out, { long = fang and 0.20 or rng:NextNumber(0.072, 0.095), wide = fang and 0.062 or 0.047, thick = back and 0.055 or 0.032, hook = fang and -0.18 or 0, blunt = not fang })
				end
				for a = -75, 75, 12.5 do
					local out = V3(sin(rad(a)), 0, -cos(rad(a)))
					local fang, back = abs(a) == 25, abs(a) > 45
					b:tooth(LOWER, low(a) + V3(0, 0.014, 0), V3(0, 1, -0.18) + out * 0.10, out, { long = fang and 0.17 or rng:NextNumber(0.062, 0.085), wide = fang and 0.056 or 0.042, thick = back and 0.05 or 0.030, hook = fang and -0.18 or 0, blunt = not fang })
				end
				for _, s in { -1, 1 } do
					for i = 0, 2 do
						b:strand(V3(s * (0.195 - i * 0.012), 1.185, -1.155 - i * 0.03), V3(s * (0.185 - i * 0.012), 0.985, -1.165 - i * 0.03), 0.020 - i * 0.004)
					end
				end
			end,
		},
		lids = {
			skin = true,
			build = function(b)
				for _, e in { left, right } do
					local s = e.x < 0 and -1 or 1
					b:lids(UPPER, V3(e.x, e.y, e.z + 0.042), 0.080, V3(s * 0.10, -0.07, -1), -s, { -16, 14, -3 }, { -16, -28, -3 }, 0.15, 0.9)
				end
			end,
		},
		grow = function(p, n, part, r, g, b, rng)
			if part:find("Hand") or part:find("Foot") then
				return nil
			elseif part == "Head" then
				local face = abs(p.X) < 0.52 and p.Z < -0.75 and p.Y < 1.95
				if face and p.Y < 0.80 and n.Y < 0.35 then -- a matted beard under the chin
					return { length = rng:NextNumber(0.45, 0.95), width = rng:NextNumber(0.09, 0.16), lift = 0.12, down = Vector3.new(p.X * 0.5, -1, 0.12) }
				elseif face then
					return nil
				end
				return { length = rng:NextNumber(0.4, 0.8), width = rng:NextNumber(0.09, 0.16), lift = 0.3, down = Vector3.new(p.X * 0.8, -1, 0.1) }
			elseif part:find("UpperArm") then
				return { length = rng:NextNumber(0.5, 0.95), width = rng:NextNumber(0.10, 0.19), lift = 0.3 }
			elseif part:find("LowerArm") then
				return { length = rng:NextNumber(0.4, 0.85), width = rng:NextNumber(0.09, 0.16), lift = 0.32, down = Vector3.new(0, -1, 0.35) }
			elseif part == "UpperTorso" then
				return { length = rng:NextNumber(0.45, 0.9), width = rng:NextNumber(0.10, 0.19), lift = 0.28 }
			end
			return { length = rng:NextNumber(0.35, 0.7), width = rng:NextNumber(0.09, 0.16), lift = 0.28 }
		end,
	}
end

---------------------------------------------------------------- Yeti
do
	-- the edges of its eye sockets, traced from the front
	local sockets = {
		{ V3(0.340, 3.145, -1.031), V3(0.282, 3.148, -1.027), V3(0.207, 3.123, -1.047), V3(0.129, 3.103, -1.054), V3(0.054, 3.075, -1.051), V3(0.043, 3.045, -1.045), V3(0.075, 2.998, -1.046),
			V3(0.132, 2.964, -1.052), V3(0.207, 2.950, -1.050), V3(0.281, 2.959, -1.051), V3(0.330, 2.985, -1.043), V3(0.350, 3.035, -1.026), V3(0.354, 3.099, -1.020) },
		{ V3(-0.041, 3.054, -1.055), V3(-0.103, 3.095, -1.056), V3(-0.182, 3.121, -1.042), V3(-0.258, 3.135, -1.034), V3(-0.287, 3.117, -1.032), V3(-0.306, 3.061, -1.028), V3(-0.303, 2.998, -1.033),
			V3(-0.269, 2.954, -1.046), V3(-0.204, 2.946, -1.051), V3(-0.116, 2.965, -1.052), V3(-0.062, 3.003, -1.054) },
	}
	local embers = { V3(0.200, 3.045, -0.90), V3(-0.185, 3.042, -0.90) }
	local dark = shade(0.10, 1.6, 0.34, 1.6)
	local hinge = V3(0, 2.80, -0.68)
	local function around(p) return deg(atan2(p.X, -(p.Z + 0.8))) end
	local function jawShare(p, below)
		if p.Y > 2.95 then
			return 0
		end
		local dy, dz = hinge.Y - p.Y, hinge.Z - p.Z
		local a = deg(atan2(dy, dz))
		local throat = 1 - smooth(80, 100, a)
		local cheek = smooth(40, 52, a) * throat * smooth(0.03, 0.15, sqrt(dy * dy + dz * dz))
		local cut = p.Z < -0.8 and 1 - smooth(60, 76, abs(around(p))) or 0
		return cheek + ((below and throat or 0) - cheek) * cut
	end
	R.Yeti = {
		extras = function(rig, Extras, preview)
			Extras.spine(rig, { from = V3(0.05, -0.75, 0.75), to = V3(0.09, 0.95, 0.85), radius = 0.2, count = 6, preview = preview })
			Extras.gut(rig, { middle = V3(0.07, -0.95, 0.46), top = 1.75, low = { 0.62, 0.48 }, waist = { 0.5, 0.36 }, high = { 0.9, 0.6 }, color = Color3.fromRGB(58, 55, 52), preview = preview })
		end,
		throat = { at = V3(0, 1.88, -0.10), size = V3(1.05, 1.25, 1.3), color = rgb(16, 15, 17) },
		tones = { rgb(88, 88, 90), rgb(118, 119, 123), rgb(148, 151, 156), rgb(180, 185, 193) },
		hair = { tips = 0.95, root = 0.14, curve = 1.15 },
		look = { glow = rgb(96, 176, 255), strength = 4 },
		density = 82,
		paint = {
			grade = { sat = 0.5, gain = 0.66, gamma = 1.35, tint = { 0.97, 0.98, 1 }, cap = 0.6 },
			relief = 1.7, reach = 0.5,
			rough = function(l) return 0.94 - 0.2 * l end,
			vertex = function(p, n, open, part)
				local k = dark(p, open)
				local frost = 0.18 * clamp(n.Y, 0, 1) -- snow settles on what faces up
				if part == "Head" or part == "UpperTorso" and n.Z < -0.2 or part == "LowerTorso" then
					return k * 1.12, k * 1.06, k * 0.96 -- old bone
				end
				return k + frost, k + frost, k + frost * 1.1
			end,
			texelParts = { Head = true },
			-- The nose is a hole, and there is nothing but dark between the teeth.
			texel = function(x, y, z, r, g, b)
				local nose = smooth(-1.045, -0.96, z) * smooth(0.17, 0.12, abs(x - 0.02)) * smooth(2.57, 2.62, y) * smooth(2.95, 2.88, y)
				if nose > 0 then
					local k = 1 - 0.93 * nose
					return r * k, g * k, b * k
				end
				local p = V3(x, y, z)
				local gap = z < -0.84 and smooth(2.35, 2.41, y) * smooth(2.64, 2.59, y) * smooth(84, 74, abs(around(p))) * 0.94 or 0
				if gap > 0 then
					local k = 1 - gap
					return r * k + 15 * gap, g * k + 7 * gap, b * k + 6 * gap, 0.6, 0, gap * 0.5
				end
				return r, g, b
			end,
		},
		-- The skull is modelled shut, so the mouth is cut open between the two rows of teeth.
		head = {
			holes = sockets,
			whole = function(p)
				local front = ((p.Z + 0.637) * -0.849 + (p.Y - 2.865) * 0.233) / 0.88 -- in front of the back edge of the jawbone
				return max(smooth(2.75, 2.95, p.Y), smooth(-0.12, 0.03, front) * smooth(1.8, 1.95, p.Y))
			end,
			jaw = { at = hinge, weight = jawShare, line = 2.52, open = function(p) return p.Z < -0.84 and abs(around(p)) < 76 end },
		},
		mouth = {
			jaw = hinge, tongue = V3(0, 2.35, -0.98), tint = rgb(226, 222, 212),
			build = function(b, lips, feel, Maw)
				local rng = b.rng
				table.sort(lips, function(p, q) return around(p) < around(q) end)
				b:pouch(lips, { at = V3(0, 2.50, -0.62), wide = 0.17, high = 0.13 }, 0.06, 0.16, function(p) return jawShare(p, true) end)
				b:tongue({ from = V3(0, 2.42, -0.80), to = V3(0, 2.42, -1.08), wide = 0.26, thick = 0.05, arch = 0.02 })
				-- Empty sockets, with something cold still burning at the back.
				for i, outline in sockets do
					b:socket(UPPER, outline, 0.27)
					b:ball(UPPER, embers[i], 0.027, V3(0, 0, -1), Maw.Eyes.ember)
				end
				local function skin(a, y)
					local d = V3(sin(rad(a)), 0, -cos(rad(a)))
					local o = V3(0, y, -0.8)
					return feel(o + d * 0.8, -d * 0.8) or o + d * 0.32, d
				end
				-- black, frozen gums that hold the teeth
				local upper, lower = {}, {}
				for a = -75, 75, 7.5 do
					local p, out = skin(a, 2.578)
					table.insert(upper, p - out * 0.012 + V3(0, 0.014, 0))
					local q, out2 = skin(a, 2.425)
					table.insert(lower, q - out2 * 0.012 - V3(0, 0.012, 0))
				end
				b:ridge(UPPER, upper, 0.026, 0.022, Vector3.yAxis)
				b:ridge(LOWER, lower, 0.026, 0.022, Vector3.yAxis)
				for a = -70, 70, 10 do
					local fang = abs(a) == 40
					local at, out = skin(a, 2.572)
					local front = 1 - smooth(25, 50, abs(a))
					b:tooth(UPPER, at + out * (fang and 0.012 or 0.001), V3(0, -1, 0) + out * (fang and 0.16 or 0.05), out, fang
						and { long = 0.27, wide = 0.076, thick = 0.066, hook = -0.12, root = 0.08, cuff = 0.75 }
						or { long = 0.055 + 0.042 * front + rng:NextNumber(-0.012, 0.012), wide = 0.062 + rng:NextNumber(-0.006, 0.003), thick = 0.044, blunt = true })
				end
				for a = -65, 65, 10 do
					local fang = abs(a) == 25
					local at, out = skin(a, 2.435)
					b:tooth(LOWER, at + out * (fang and 0.010 or 0.001), V3(0, 1, 0) + out * (fang and 0.10 or 0.04), out, fang
						and { long = 0.20, wide = 0.070, thick = 0.062, hook = -0.10, root = 0.08, cuff = 0.75 }
						or { long = 0.070 + rng:NextNumber(-0.012, 0.012), wide = 0.056 + rng:NextNumber(-0.006, 0.003), thick = 0.042, blunt = true })
				end
				for _, s in { -1, 1 } do
					for i = 0, 3 do
						local p, out = skin(s * (76 - i * 5), 2.545)
						local q = skin(s * (77 - i * 5), 2.47)
						b:strand(p - out * 0.012, q - out * 0.012, 0.022 - i * 0.004)
					end
				end
			end,
		},
		-- Icicles under the cheekbones and the chin.
		ice = {
			jaw = hinge, material = Enum.Material.Glass, color = rgb(118, 146, 164), clear = 0.45,
			build = function(b, _, feel)
				local rng = b.rng
				local function hang(share, x, z, from, long, wide)
					local p = feel(V3(x, from, z), V3(0, 0.9, 0)) -- the first thing above this point
					if p and p.Y < 2.93 then
						b:icicle(share, p + V3(0, 0.01, 0), long, wide)
					end
				end
				for _, s in { -1, 1 } do
					for i = 0, 4 do
						hang(UPPER, s * (0.20 + i * 0.042), -0.99 + i * 0.022 + rng:NextNumber(-0.012, 0.012), 2.72, rng:NextNumber(0.07, 0.19), rng:NextNumber(0.026, 0.044))
					end
				end
				for i = -5, 5 do
					hang(LOWER, i * 0.055 + rng:NextNumber(-0.015, 0.015), -1.17 + abs(i) * 0.028, 1.6, rng:NextNumber(0.12, 0.38) * (1.1 - abs(i) * 0.09), rng:NextNumber(0.034, 0.066))
				end
			end,
		},
		grow = function(p, n, part, r, g, b, rng)
			if part == "Head" then
				-- a mane around the skull: from behind the ears to the jaw
				if p.Y > 2.92 or p.Z < -1.0 or (abs(p.X) < 0.36 and p.Z < -0.62) then
					return nil
				end
				return { length = rng:NextNumber(0.45, 1.0), width = rng:NextNumber(0.10, 0.18), lift = 0.2, down = Vector3.new(p.X * 0.7, -1, 0.15), bright = 0.9 }
			elseif part:find("Hand") or part:find("Foot") then
				return nil
			elseif part == "UpperTorso" then
				if n.Z < 0 and abs(p.X) < 1.0 and p.Y < 2.0 then -- the bare chest and ribs
					return nil
				end
				local low = p.Y < 1.1 -- the cape on its back hangs over the gap at the waist
				if low and p.Z < 0.4 then -- nothing pokes out between the ribs
					return nil
				end
				return { length = low and rng:NextNumber(1.0, 1.7) or rng:NextNumber(0.6, 1.1), width = rng:NextNumber(0.11, 0.22), lift = 0.26, bright = 0.95 }
			elseif part == "LowerTorso" then
				if p.Y > -0.62 and n.Z < 0.1 then -- the open waist
					return nil
				end
				return { length = rng:NextNumber(0.7, 1.25), width = rng:NextNumber(0.10, 0.19), lift = 0.25 }
			elseif part:find("LowerArm") then
				return { length = rng:NextNumber(0.6, 1.25), width = rng:NextNumber(0.10, 0.19), lift = 0.3, down = Vector3.new(0, -1, 0.3) }
			elseif part:find("UpperArm") then
				return { length = rng:NextNumber(0.6, 1.1), width = rng:NextNumber(0.11, 0.20), lift = 0.3 }
			end
			return { length = rng:NextNumber(0.4, 0.8), width = rng:NextNumber(0.10, 0.18), lift = 0.28 }
		end,
	}
end

return R
