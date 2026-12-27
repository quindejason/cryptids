--[[ The moves of a survivor, drawn in Blender (art/source/survivor) and read here. Client/Gait plays them.
       Acts.of(name)           the clip: long (seconds), n (pictures), loop, stride (studs in one cycle, both feet), stand (share of it a foot is down), low
       Acts.pose(clip, u, out) the picture at u (0..1) into out: 16 vectors, see below. Between two pictures it is mixed
     A turn is one vector: its axis times its angle. Two of them can be mixed like places, as long as they are not half a circle apart. ]]
local EncodingService = game:GetService("EncodingService")
local Data = script.Parent.Parent.Cinema.Acts

local Acts = {}
-- 1 where the hips are (from standing straight), 2 how they are turned, 3 the chest seen from the hips, 4 the head seen from the root,
-- 5 to 7 left shoulder, elbow (X), wrist, 8 to 10 the right ones, 11 to 13 left foot: place on the ground, turn, knee outwards (X), 14 to 16 the right one
local WIDE = { 3, 3, 3, 3, 3, 1, 3, 3, 1, 3, 3, 3, 1, 3, 3, 1 } -- numbers of each vector in the file
local clips = {}

local function read(clip)
	local raw = EncodingService:Base64Decode(buffer.fromstring(clip.data))
	local at, rows = 0, table.create(clip.n)
	local function number()
		at += 2
		return buffer.readi16(raw, at - 2) / 5000
	end
	for i = 1, clip.n do
		local row = table.create(16)
		for k, wide in WIDE do
			local x = number()
			row[k] = wide == 1 and Vector3.new(x, 0, 0) or Vector3.new(x, number(), number())
		end
		rows[i] = row
	end
	clip.data, clip.rows = nil, rows
end

function Acts.of(name)
	if not next(clips) then
		for _, set in Data:GetChildren() do
			for id, c in require(set) do
				clips[id] = c
			end
		end
	end
	local clip = clips[name]
	if clip and clip.data then
		read(clip)
	end
	return clip
end

function Acts.pose(clip, u, out)
	local rows, n = clip.rows, clip.n
	local f = clip.loop and (u % 1) * n or math.clamp(u, 0, 1) * (n - 1)
	local i = math.floor(f)
	local a = rows[i % n + 1]
	local b = clip.loop and rows[(i + 1) % n + 1] or rows[math.min(i + 2, n)]
	local k = f - i
	for q = 1, 16 do
		out[q] = a[q] + (b[q] - a[q]) * k
	end
	return out
end

return Acts
