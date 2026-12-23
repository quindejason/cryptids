--!native
--!optimize 2
-- Grows real fur on a creature: thousands of small cards with hair painted on them,
-- rooted in the skin, combed downward, tinted by the skin below and bent by the same
-- skeleton. One extra mesh per body part. Only runs while editing.
local AssetService = game:GetService("AssetService")
local Fur = {}
-- how the hair catches the light, from Fur.surface
Fur.Relief = "rbxassetid://137431873741727"
Fur.Gloss = "rbxassetid://78010079207384"

local function pixels(uri)
	local img = AssetService:CreateEditableImageAsync(Content.fromUri(uri))
	local size, buf = img.Size, img:ReadPixelsBuffer(Vector2.zero, img.Size)
	img:Destroy()
	return function(uv)
		local j = (math.clamp(math.floor(uv.Y * size.Y), 0, size.Y - 1) * size.X + math.clamp(math.floor(uv.X * size.X), 0, size.X - 1)) * 4
		return buffer.readu8(buf, j) / 255, buffer.readu8(buf, j + 1) / 255, buffer.readu8(buf, j + 2) / 255
	end
end

local function publish(mesh, name)
	for try = 1, 4 do
		local ok, result = pcall(function()
			return AssetService:CreatePlatformContentAsync(mesh, Enum.AssetType.Mesh, { Name = name })
		end)
		if ok then
			return result
		end
		warn("Fur: upload failed", name, type(result) == "table" and tostring(result.Code) .. " " .. tostring(result.Message) or result)
		task.wait(type(result) == "table" and result.RetryAfter or 4 * try)
	end
	error("could not upload " .. name)
end

local function upload(pixels, size, name)
	-- One see-through pixel is always different, so this is never the same picture twice:
	-- Studio remembers a texture that failed to load and keeps showing it white.
	buffer.writeu32(pixels, 0, Random.new():NextInteger(0, 0xFFFFFF))
	local img = AssetService:CreateEditableImage({ Size = Vector2.new(size, size) })
	img:WritePixelsBuffer(Vector2.zero, img.Size, pixels)
	local result = AssetService:CreatePlatformContentAsync(img, Enum.AssetType.Image, { Name = name })
	img:Destroy()
	return "rbxassetid://" .. string.match(result.Uri, "(%d+)")
end

-- The drawing of the hair at half size: how light each spot is, and how much hair covers it.
local function drawing(hair)
	local src = AssetService:CreateEditableImageAsync(Content.fromUri(hair))
	local W, N = src.Size.X, src.Size.X // 2
	local inp = src:ReadPixelsBuffer(Vector2.zero, src.Size)
	src:Destroy()
	local light, cover = buffer.create(N * N * 4), buffer.create(N * N * 4)
	for y = 0, N - 1 do
		for x = 0, N - 1 do
			local l, a = 0, 0
			for i = 0, 3 do
				local j = ((y * 2 + i // 2) * W + x * 2 + i % 2) * 4
				local solid = buffer.readu8(inp, j + 3) / 255
				l += buffer.readu8(inp, j) / 255 * solid
				a += solid
			end
			buffer.writef32(light, (y * N + x) * 4, a > 0 and l / a or 0)
			buffer.writef32(cover, (y * N + x) * 4, a / 4)
		end
		if y % 64 == 0 then
			task.wait()
		end
	end
	return N, light, cover
end

local function blur(src, N, rx, ry)
	local across, out = buffer.create(N * N * 4), buffer.create(N * N * 4)
	local function pass(from, to, r, step, line)
		for i = 0, N - 1 do
			local sum = 0
			for k = -r, r do
				sum += buffer.readf32(from, (i * line + (k % N) * step) * 4)
			end
			for k = 0, N - 1 do
				buffer.writef32(to, (i * line + k * step) * 4, sum / (2 * r + 1))
				sum += buffer.readf32(from, (i * line + ((k + r + 1) % N) * step) * 4) - buffer.readf32(from, (i * line + ((k - r) % N) * step) * 4)
			end
		end
		task.wait()
	end
	pass(src, across, rx, 1, N)
	pass(across, out, ry, N, 1)
	return out
end

-- Paints the hair sheet in four tones of one creature's coat: eight clumps across, two rows.
-- o.tips = how much lighter than its tone a hair may get at the end, o.root = how dark it is at
-- the skin (0-1), o.curve = how fast it gets lighter on the way.
function Fur.sheet(name, hair, tones, o)
	local N, light, cover = drawing(hair)
	local S = 2 * N
	local out = buffer.create(S * S * 4)
	local noise, clamp = math.noise, math.clamp
	for t = 0, 3 do
		local tone = tones[t + 1]
		local ox, oy = (t % 2) * N, (t // 2) * N
		for x = 0, N - 1 do
			-- every few pixels the roots start at another height, so no card shows a straight top edge
			local start = (0.5 + 0.5 * noise(x * 0.42, t * 9.1, 0.3)) * 0.16 + (0.5 + 0.5 * noise(x * 1.8, 4, t)) * 0.12
			for y = 0, N - 1 do
				local i, j = (y * N + x) * 4, ((oy + y) * S + ox + x) * 4
				local v, k = buffer.readf32(light, i), y / N
				v = clamp((v - 0.42) * 1.9 + 0.42, 0.03, 1) -- more difference from strand to strand
				local lit = v * (o.root + (1 - o.root) * k ^ o.curve) * o.tips * 255
				buffer.writeu8(out, j, clamp(tone.R * lit, 0, 255))
				buffer.writeu8(out, j + 1, clamp(tone.G * lit, 0, 255))
				buffer.writeu8(out, j + 2, clamp(tone.B * lit, 0, 255))
				buffer.writeu8(out, j + 3, buffer.readf32(cover, i) * 255 * clamp((k - start) / 0.05, 0, 1))
			end
		end
		task.wait()
	end
	return upload(out, S, name .. " fur")
end

-- The surface of the hair: every lock is round and leans its own way, and is nearly dull: under a
-- flashlight a gloss of 0.6 already covers the colour of the coat with a grey shine.
-- All coats share these two pictures (Fur.Relief, Fur.Gloss); run this again if the drawing changes.
function Fur.surface(hair)
	local N, light, cover = drawing(hair)
	local lock, strand = blur(cover, N, 4, 5), blur(light, N, 1, 5)
	local S = 2 * N
	local relief, gloss = buffer.create(S * S * 4), buffer.create(S * S * 4)
	local noise, clamp, floor, sqrt = math.noise, math.clamp, math.floor, math.sqrt
	for t = 0, 3 do
		local ox, oy = (t % 2) * N, (t // 2) * N
		for y = 0, N - 1 do
			for x = 0, N - 1 do
				local a, b = (y * N + (x - 2) % N) * 4, (y * N + (x + 2) % N) * 4
				local slope = 5 * (buffer.readf32(lock, b) - buffer.readf32(lock, a)) + 3 * (buffer.readf32(strand, b) - buffer.readf32(strand, a))
				local lean = noise(x * 0.11, y * 0.006, 3.1 + t) + 0.6 * noise(x * 0.31, y * 0.01, 8.7 + t)
				local dip = noise(x * 0.09, y * 0.012, 21.3 + t) + 0.5 * noise(x * 0.27, y * 0.02, 5.5 + t)
				local nx, ny = clamp(lean * 1.1 - slope, -2.2, 2.2), clamp(dip * 0.8, -1.5, 1.5)
				local k = 127.5 / sqrt(nx * nx + ny * ny + 1)
				local j = ((oy + y) * S + ox + x) * 4
				buffer.writeu32(relief, j, 0xFF000000 + floor(127.5 + k) * 0x10000 + floor(127.5 + ny * k) * 0x100 + floor(127.5 + nx * k))
				local rough = clamp(1 - 0.16 * y / N + 0.10 * noise(x * 0.2, y * 0.01, 12 + t), 0.6, 1)
				buffer.writeu32(gloss, j, 0xFF000000 + floor(rough * 255) * 0x10101)
			end
			if y % 64 == 0 then
				task.wait()
			end
		end
	end
	return upload(relief, S, "Fur relief"), upload(gloss, S, "Fur gloss")
end

-- Dresses all the fur in one appearance, made once and copied: every new combination of
-- pictures is an upload of its own, and Roblox only allows a few of those a minute.
function Fur.wear(rig, hair)
	local look = Instance.new("SurfaceAppearance")
	look.ColorMap = hair
	look.NormalMap = Fur.Relief
	look.RoughnessMap = Fur.Gloss
	look.AlphaMode = Enum.AlphaMode.Transparency
	for _, part in rig:GetChildren() do
		if part:GetAttribute("Fur") then
			local old = part:FindFirstChildWhichIsA("SurfaceAppearance")
			if old then
				old:Destroy()
			end
			look:Clone().Parent = part
		end
	end
end

--[[ o.skin     colour map the fur takes its colour from
     o.tones    the four colours the hair sheet was painted in
     o.density  cards per square stud, before the creature is scaled up
     o.hair     the creature's hair sheet, from Fur.sheet
     o.match    how much brighter the tones are than the skin they grow on
     o.only     { PartName = true } to grow it again on those parts only
     o.grow     function(p, n, partName, r, g, b, rng) -> nil, or { length, width, lift, down = Vector3?, bright, most = palest tone allowed,
                times = how many hairs start from this one point } ]]
function Fur.run(rig, o)
	local look = pixels(o.skin)
	local root = rig.HumanoidRootPart.CFrame
	local rng = Random.new(o.seed or 7)
	local total = 0
	for _, old in rig:GetChildren() do
		if old:GetAttribute("Fur") and (not o.only or o.only[old.Name:sub(4)]) then
			old:Destroy()
		end
	end
	for _, part in rig:GetChildren() do
		if not (part:IsA("MeshPart") and part:FindFirstChildWhichIsA("SurfaceAppearance")) or part:GetAttribute("Extra") or part:GetAttribute("Fur") or (o.only and not o.only[part.Name]) then
			continue
		end
		local body = AssetService:CreateEditableMeshAsync(part.MeshContent)
		local cf, scale = root:ToObjectSpace(part.CFrame), part.Size / part.MeshSize
		local cards = {}
		local carry = rng:NextNumber()
		for fi, face in body:GetFaces() do
			local vs, us, ns = body:GetFaceVertices(face), body:GetFaceUVs(face), body:GetFaceNormals(face)
			local a, b, c = body:GetPosition(vs[1]), body:GetPosition(vs[2]), body:GetPosition(vs[3])
			local area = (b - a):Cross(c - a).Magnitude / 2
			carry += area * o.density
			while carry >= 1 do
				carry -= 1
				local u, v = rng:NextNumber(), rng:NextNumber()
				if u + v > 1 then
					u, v = 1 - u, 1 - v
				end
				local w = 1 - u - v
				local uv = body:GetUV(us[1]) * w + body:GetUV(us[2]) * u + body:GetUV(us[3]) * v
				local p = a * w + b * u + c * v
				local n = body:GetNormal(ns[1]) * w + body:GetNormal(ns[2]) * u + body:GetNormal(ns[3]) * v
				n = n.Magnitude > 0.05 and n.Unit or (b - a):Cross(c - a).Unit
				local r, g, bl = look(uv)
				local g0 = o.grow(cf * (p * scale), cf:VectorToWorldSpace(n), part.Name, r, g, bl, rng)
				if g0 then
					local near = w > u and (w > v and 1 or 3) or (u > v and 2 or 3)
					for _ = 1, g0.times or 1 do
						table.insert(cards, { p = p, n = n, grow = g0, r = r, g = g, b = bl, bones = body:GetVertexBones(vs[near]), weights = body:GetVertexBoneWeights(vs[near]) })
					end
				end
			end
			if fi % 400 == 0 then
				task.wait()
			end
		end
		if #cards < 6 then
			body:Destroy()
			continue
		end
		-- Keep the skeleton, throw away the skin, then add the cards.
		for i, face in body:GetFaces() do
			body:RemoveFace(face)
		end
		body:RemoveUnused()
		local SEG = 3
		for ci, card in cards do
			local g0, n, p = card.grow, card.n, card.p
			local down = cf:VectorToObjectSpace(g0.down or Vector3.new(0, -1, 0))
			local flow = down - n * down:Dot(n)
			if flow.Magnitude < 0.15 then
				flow = n:Cross(Vector3.xAxis)
			end
			flow = (flow.Unit + rng:NextUnitVector() * 0.28).Unit
			local side = flow:Cross(n)
			side = side.Magnitude > 0.01 and side.Unit or Vector3.xAxis
			local dir = (flow + n * g0.lift).Unit
			local at = p - n * 0.02
			local step = g0.length / SEG
			-- the tone closest to the skin right here, with a little disorder
			local tone, best = 1, math.huge
			for i, c in o.tones do
				if g0.most and i > g0.most then
					break
				end
				local d = math.abs((c.R + c.G + c.B) - (card.r + card.g + card.b) * (g0.bright or 1) * (o.match or 1)) + rng:NextNumber(0, 0.10)
				if d < best then
					tone, best = i, d
				end
			end
			tone -= 1
			local column = (tone % 2) * 4 + rng:NextInteger(0, 3)
			local v0 = (tone // 2) * 0.5
			local u0, u1 = (column + 0.02) / 8, (column + 0.98) / 8
			if rng:NextNumber() < 0.5 then
				u0, u1 = u1, u0
			end
			local left, right = {}, {}
			for i = 0, SEG do
				local t = i / SEG
				local half = side * g0.width * 0.5 * ((i == 0 and 0.4 or 1) - 0.25 * t)
				for k, q in { at - half, at + half } do
					local id = body:AddVertex(q)
					body:SetVertexBones(id, card.bones)
					body:SetVertexBoneWeights(id, card.weights)
					local e = { id, body:AddUV(Vector2.new(k == 1 and u0 or u1, v0 + 0.005 + 0.485 * t)), body:AddNormal((n + dir * 0.25).Unit) }
					if k == 1 then
						left[i] = e
					else
						right[i] = e
					end
				end
				at += dir * step
				dir = (dir + down * 0.32).Unit -- hangs more toward the tip
			end
			for i = 0, SEG - 1 do
				for _, tri in { { left[i], right[i], left[i + 1] }, { right[i], right[i + 1], left[i + 1] } } do
					local f = body:AddTriangle(tri[1][1], tri[2][1], tri[3][1])
					body:SetFaceUVs(f, { tri[1][2], tri[2][2], tri[3][2] })
					body:SetFaceNormals(f, { tri[1][3], tri[2][3], tri[3][3] })
				end
			end
			if ci % 120 == 0 then
				task.wait()
			end
		end
		local center = body:GetCenter()
		local content = o.preview and Content.fromObject(body) or publish(body, rig.Name .. " fur " .. part.Name)
		local fur = AssetService:CreateMeshPartAsync(content, { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise })
		fur.Name = "Fur" .. part.Name
		fur:SetAttribute("Fur", true)
		fur.Size = fur.MeshSize * scale
		fur.CFrame = part.CFrame * CFrame.new(center * scale)
		fur.CanCollide, fur.CanQuery, fur.CanTouch, fur.Massless = false, false, false, true
		fur.Anchored = part.Anchored
		fur.DoubleSided = false -- double-sided cards are lit from the wrong side and turn black or white
		fur.CastShadow = false
		fur.Material = Enum.Material.Fabric
		local weld = Instance.new("Weld")
		weld.Part0, weld.Part1 = part, fur
		weld.C0 = part.CFrame:ToObjectSpace(fur.CFrame)
		weld.Parent = fur
		fur.Parent = rig
		total += #cards
		if not o.preview then
			body:Destroy()
		end
	end
	Fur.wear(rig, o.hair)
	return total
end

return Fur
