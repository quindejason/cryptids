--!native
--!optimize 2
-- Turns a generated skin into one for the game: darker and drier, shaded in the
-- creases, with real surface relief and glowing eyes. Only runs while editing; the
-- finished pictures are uploaded and their ids are stored on the creature.
local AssetService = game:GetService("AssetService")
local Paint = {}
Paint.Size = 2048

local function breathe(clock)
	if os.clock() - clock[1] > 0.12 then
		task.wait()
		clock[1] = os.clock()
	end
end

local function load(content, size)
	local src = AssetService:CreateEditableImageAsync(content)
	local dst = AssetService:CreateEditableImage({ Size = Vector2.new(size, size) })
	dst:DrawImageTransformed(Vector2.zero, Vector2.new(size / src.Size.X, size / src.Size.Y), 0, src, {
		CombineType = Enum.ImageCombineType.Overwrite, PivotPoint = Vector2.zero,
	})
	local pixels = dst:ReadPixelsBuffer(Vector2.zero, dst.Size)
	src:Destroy()
	dst:Destroy()
	return pixels
end

Paint.load = load

local function save(pixels, size, name)
	local img = AssetService:CreateEditableImage({ Size = Vector2.new(size, size) })
	img:WritePixelsBuffer(Vector2.zero, img.Size, pixels)
	for try = 1, 4 do
		local ok, result = pcall(function()
			return AssetService:CreatePlatformContentAsync(img, Enum.AssetType.Image, { Name = name })
		end)
		if ok then
			img:Destroy()
			return "rbxassetid://" .. string.match(result.Uri, "(%d+)")
		end
		warn("Paint: upload failed", name, type(result) == "table" and result.Code or result)
		task.wait(type(result) == "table" and result.RetryAfter or 4 * try)
	end
	error("could not upload " .. name)
end
Paint.save = save

-- Every body part's mesh, in the space of the creature's root part.
function Paint.meshes(rig)
	local root = rig.HumanoidRootPart.CFrame
	local out = {}
	for _, part in rig:GetChildren() do
		if part:IsA("MeshPart") and part:FindFirstChildWhichIsA("SurfaceAppearance") and not (part:GetAttribute("Extra") or part:GetAttribute("Fur")) then
			table.insert(out, {
				part = part,
				name = part.Name,
				mesh = AssetService:CreateEditableMeshAsync(part.MeshContent),
				cf = root:ToObjectSpace(part.CFrame),
				scale = part.Size / part.MeshSize,
			})
		end
	end
	return out
end

-- How open the surface is around a point: 1 in the open, near 0 deep in a crease.
local rays = {}
do
	local rng = Random.new(4)
	for i = 1, 14 do
		rays[i] = rng:NextUnitVector()
	end
end
local function openness(mesh, p, n, reach)
	local hit = 0
	for _, r in rays do
		local d = r + n * 1.02
		if d.Magnitude > 0.05 then
			local face, point = mesh:RaycastLocal(p + n * 0.012, d.Unit * reach)
			if face and face ~= 0 and point then
				hit += 1 - math.min(1, (point - p).Magnitude / reach)
			end
		end
	end
	return 1 - hit / #rays
end

--[[ o.source   the textured mesh before it was rigged (its pictures are larger)
     o.grade    { sat, gain, gamma, tint = {r, g, b}, cap }
     o.relief   how deep the painted detail is pressed into the surface
     o.rough    function(light 0-1) -> roughness 0-1
     o.glows    true when the skin itself has light in it
     o.vertex   function(p, n, open, partName) -> r, g, b multipliers
     o.lift     { gain = {r, g, b}, gamma, blotch = how strong, scale = blotches per stud, least = {r, g, b} }. Under a
                flashlight Roblox adds a grey sheen of about 33 of 255 to everything, so skin darker than that looks like
                grey plastic: least is the colour no skin falls below, apart from its creases.
     o.texel    function(x, y, z, r, g, b, partName) -> r, g, b, rough, glow, how smooth (0-1), for the parts in o.texelParts ]]
function Paint.run(rig, o)
	local size = Paint.Size
	local clock = { os.clock() }
	local sa = o.source:FindFirstChildWhichIsA("SurfaceAppearance", true)
	local src = load(sa.ColorMapContent, size)
	local total = size * size
	local color, rough, normal = buffer.create(total * 4), buffer.create(total * 4), buffer.create(total * 4)
	local glow = o.glows and buffer.create(total * 4)
	local light = buffer.create(total)
	local readu8, writeu8, writeu32 = buffer.readu8, buffer.writeu8, buffer.writeu32
	local floor, min, max, clamp, noise, sqrt = math.floor, math.min, math.max, math.clamp, math.noise, math.sqrt

	-- 1. Grade the whole picture.
	local g = o.grade
	local lut = { table.create(256), table.create(256), table.create(256) }
	for c = 1, 3 do
		for i = 0, 255 do
			local v = (i / 255) ^ g.gamma * g.gain * g.tint[c]
			v = v / (1 + (v / g.cap) ^ 4) ^ 0.25 -- eases into the cap instead of clipping
			lut[c][i + 1] = clamp(v * 255, 0, 255)
		end
	end
	local lr, lg, lb = lut[1], lut[2], lut[3]
	local sat = g.sat
	local roughLut = table.create(256)
	for i = 0, 255 do
		roughLut[i + 1] = floor(clamp(o.rough(i / 255), 0, 1) * 255)
	end
	for i = 0, total - 1 do
		local j = i * 4
		local r, gr, b = readu8(src, j), readu8(src, j + 1), readu8(src, j + 2)
		local L = 0.3 * r + 0.59 * gr + 0.11 * b
		writeu8(light, i, L)
		writeu8(color, j, lr[clamp(floor(L + (r - L) * sat), 0, 255) + 1])
		writeu8(color, j + 1, lg[clamp(floor(L + (gr - L) * sat), 0, 255) + 1])
		writeu8(color, j + 2, lb[clamp(floor(L + (b - L) * sat), 0, 255) + 1])
		writeu8(color, j + 3, 255)
		local q = roughLut[floor(L) + 1]
		writeu32(rough, j, 0xFF000000 + q * 0x10101)
		if glow then
			writeu32(glow, j, 0xFF000000)
		end
		if i % 65536 == 0 then
			breathe(clock)
		end
	end

	-- 2. Relief from the painted detail: dark strands sit lower than light ones.
	local relief = o.relief / 255
	for y = 0, size - 1 do
		local up, down = ((y - 1) % size) * size, ((y + 1) % size) * size
		local up3, down3 = ((y - 3) % size) * size, ((y + 3) % size) * size
		local row = y * size
		for x = 0, size - 1 do
			local a, b = (x - 1) % size, (x + 1) % size
			local a3, b3 = (x - 3) % size, (x + 3) % size
			local dx = (readu8(light, row + b) - readu8(light, row + a)) + 0.6 * (readu8(light, row + b3) - readu8(light, row + a3))
			local dy = (readu8(light, down + x) - readu8(light, up + x)) + 0.6 * (readu8(light, down3 + x) - readu8(light, up3 + x))
			local nx, ny = -dx * relief, dy * relief
			local k = 127.5 / math.sqrt(nx * nx + ny * ny + 1)
			writeu32(normal, (row + x) * 4, 0xFF000000 + floor(127.5 + k) * 0x10000 + floor(127.5 + ny * k) * 0x100 + floor(127.5 + nx * k))
		end
		if y % 16 == 0 then
			breathe(clock)
		end
	end

	-- 3. Shade by shape: creases, undersides, dirt, and anything the recipe adds.
	local lift = o.lift
	local function lifted(v, gain)
		v = (v / 255) ^ (lift.gamma or 1) * gain
		return v / (1 + (v / 0.85) ^ 4) ^ 0.25 * 255
	end
	for _, m in Paint.meshes(rig) do
		local mesh, cf, scale = m.mesh, m.cf, m.scale
		local byTexel = o.texel and o.texelParts[m.name]
		local seen = {}
		local function corner(vertex, normalId)
			local key = seen[vertex]
			if key then
				return key
			end
			local p0, n = mesh:GetPosition(vertex), mesh:GetNormal(normalId)
			n = n and n.Magnitude > 0.1 and n.Unit or Vector3.yAxis
			local p = cf * (p0 * scale)
			local open = openness(mesh, p0, n, o.reach or 0.5)
			local r, gr, b = o.vertex(p, cf:VectorToWorldSpace(n), open, m.name)
			key = { r, gr, b, p.X, p.Y, p.Z }
			seen[vertex] = key
			return key
		end
		for fi, face in mesh:GetFaces() do
			local vs, us, ns = mesh:GetFaceVertices(face), mesh:GetFaceUVs(face), mesh:GetFaceNormals(face)
			local A, B, C = corner(vs[1], ns[1]), corner(vs[2], ns[2]), corner(vs[3], ns[3])
			local ua, ub, uc = mesh:GetUV(us[1]), mesh:GetUV(us[2]), mesh:GetUV(us[3])
			if ua and ub and uc then
				local ax, ay, bx, by, cx, cy = ua.X * size, ua.Y * size, ub.X * size, ub.Y * size, uc.X * size, uc.Y * size
				local area = (bx - ax) * (cy - ay) - (cx - ax) * (by - ay)
				if math.abs(area) > 1e-6 then
					local k = 1 / area
					local x0, x1 = max(0, floor(min(ax, bx, cx)) - 1), min(size - 1, floor(max(ax, bx, cx)) + 1)
					local y0, y1 = max(0, floor(min(ay, by, cy)) - 1), min(size - 1, floor(max(ay, by, cy)) + 1)
					local slack = -1.2 * math.max(math.abs(bx - ax), math.abs(by - ay), math.abs(cx - ax), math.abs(cy - ay), 1) * math.abs(k)
					local loose = max(slack, -0.5)
					for y = y0, y1 do
						for x = x0, x1 do
							local px, py = x + 0.5, y + 0.5
							local w1 = ((px - ax) * (cy - ay) - (cx - ax) * (py - ay)) * k
							local w2 = ((bx - ax) * (py - ay) - (px - ax) * (by - ay)) * k
							local w0 = 1 - w1 - w2
							if w0 >= loose and w1 >= loose and w2 >= loose then
								local i = y * size + x
								-- The fourth byte remembers whether this spot is done, so shared edges are not shaded twice.
								local j = i * 4
								local inside = w0 >= 0 and w1 >= 0 and w2 >= 0
								local state = readu8(color, j + 3)
								if state == 255 or (inside and state == 254 and false) then
									writeu8(color, j + 3, inside and 253 or 254)
									local r = readu8(color, j) * (A[1] * w0 + B[1] * w1 + C[1] * w2)
									local gr = readu8(color, j + 1) * (A[2] * w0 + B[2] * w1 + C[2] * w2)
									local b = readu8(color, j + 2) * (A[3] * w0 + B[3] * w1 + C[3] * w2)
									if lift then
										local blot = 1
										if lift.blotch then
											local s = lift.scale
											local x3, y3, z3 = (A[4] * w0 + B[4] * w1 + C[4] * w2) * s, (A[5] * w0 + B[5] * w1 + C[5] * w2) * s, (A[6] * w0 + B[6] * w1 + C[6] * w2) * s
											local n = noise(x3, y3, z3) + 0.5 * noise(x3 * 2.7, y3 * 2.7, z3 * 2.7 + 9) + 0.3 * noise(x3 * 7, y3 * 7, z3 * 7 + 2)
											blot = clamp(1 + n * lift.blotch, 0.15, 2)
										end
										r, gr, b = lifted(r, lift.gain[1]) * blot, lifted(gr, lift.gain[2]) * blot, lifted(b, lift.gain[3]) * blot
										if lift.least then
											local m = clamp(A[1] * w0 + B[1] * w1 + C[1] * w2, 0.3, 1.2) * (0.55 + 0.9 * readu8(light, i) / 255) * blot
											r, gr, b = sqrt(r * r + (lift.least[1] * m) ^ 2), sqrt(gr * gr + (lift.least[2] * m) ^ 2), sqrt(b * b + (lift.least[3] * m) ^ 2)
										end
									end
									if byTexel then
										local q, e, k
										r, gr, b, q, e, k = o.texel(A[4] * w0 + B[4] * w1 + C[4] * w2, A[5] * w0 + B[5] * w1 + C[5] * w2, A[6] * w0 + B[6] * w1 + C[6] * w2, r, gr, b, m.name)
										if q then
											k = k or 1 -- how much of the skin's own surface is left: 1 = none
											writeu32(rough, j, 0xFF000000 + floor(readu8(rough, j) * (1 - k) + q * 255 * k) * 0x10101)
											writeu8(normal, j, readu8(normal, j) * (1 - k) + 127 * k)
											writeu8(normal, j + 1, readu8(normal, j + 1) * (1 - k) + 127 * k)
											writeu8(normal, j + 2, readu8(normal, j + 2) * (1 - k) + 255 * k)
										end
										if glow and e and e > 0 then
											writeu32(glow, j, 0xFF000000 + floor(min(1, e) * 255) * 0x10101)
										end
									end
									writeu8(color, j, clamp(r, 0, 255))
									writeu8(color, j + 1, clamp(gr, 0, 255))
									writeu8(color, j + 2, clamp(b, 0, 255))
								end
							end
						end
					end
				end
			end
			if fi % 20 == 0 then
				breathe(clock)
			end
		end
		mesh:Destroy()
	end
	for i = 0, total - 1 do
		writeu8(color, i * 4 + 3, 255)
		if i % 262144 == 0 then
			breathe(clock)
		end
	end

	local name = rig.Name
	local maps = {
		ColorMap = save(color, size, name .. " skin"),
		NormalMap = save(normal, size, name .. " relief"),
		RoughnessMap = save(rough, size, name .. " roughness"),
		EmissiveMask = glow and save(glow, size, name .. " glow") or nil,
	}
	return maps
end

-- One finished skin, shared by every body part. Setting the maps one at a time on
-- each part makes Studio combine them again and again, and Roblox limits how often.
function Paint.wear(rig, maps, look)
	local skin = Instance.new("SurfaceAppearance")
	skin.ColorMap = maps.ColorMap
	skin.NormalMap = maps.NormalMap
	skin.RoughnessMap = maps.RoughnessMap
	if maps.EmissiveMask then
		skin.EmissiveMaskContent = Content.fromUri(maps.EmissiveMask)
		skin.EmissiveTint = look.glow
		skin.EmissiveStrength = look.strength
	end
	for _, part in rig:GetChildren() do
		local own = not (part:GetAttribute("Fur") or part:GetAttribute("Extra")) or part:GetAttribute("Skin")
		local old = part:IsA("MeshPart") and own and part:FindFirstChildWhichIsA("SurfaceAppearance")
		if old then
			old:Destroy()
			skin:Clone().Parent = part
		end
	end
end

return Paint
