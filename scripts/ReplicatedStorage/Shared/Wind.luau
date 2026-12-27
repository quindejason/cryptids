--[[ The wind of a map (method/light-and-life.md). One field for everything that moves in it: lamps, cloth, plants, smoke. It is worked out from
     the server's clock, so everybody sees the same gust cross the same field, and it costs nothing to send.
       Wind.wear(id, look)   Client/Night calls it when the place or the weather changes. look.wind (Shared/Weather) blows harder
       Wind.at(p, t)         how hard it blows at p: 0 = dead calm, 1 = a gale. t = workspace:GetServerTimeNow(), or leave it out
       Wind.flutter(seed, t, fast)   -1 to 1, for whatever shakes by itself in it. Every seed has its own timing, so nothing moves in step
       Wind.dir              where it blows to, flat
     Gusts are fronts that travel downwind at SPEED studs a second: you see one come over the reeds before it reaches you.
     The Wendigo's blizzard is Shared/Storm's: its gusts decide how far a voice carries, so here they are the same for the whole map at once. ]]
local Storm = require(script.Parent.Storm)
local Wind = {}

-- calm = what always blows, gusts = what a front adds. Where the snow and the mist of Client/Night drift to is the same direction on every map
local DRIFT = Vector3.new(0.936, 0, 0.351)
local MAPS = {
	Wendigo = { storm = true, dir = Storm.WIND.Unit },
	Yeti = { calm = 0.42, gusts = 0.5 }, -- a pass at 4,000 metres
	ElSilbon = { calm = 0.2, gusts = 0.42 }, -- rain coming over the plain
	Double = { calm = 0.2, gusts = 0.4 },
	Bigfoot = { calm = 0.12, gusts = 0.3 }, -- the trees take most of it
	Krampus = { calm = 0.05, gusts = 0.12 }, -- big flakes that take their time: hardly any
	Mothman = { calm = 0.18, gusts = 0.35 },
	Chupacabra = { calm = 0.22, gusts = 0.4 },
	LochNess = { calm = 0.1, gusts = 0.25 },
}
local SPEED, LONG, WIDE = 15, 95, 150 -- of a front: studs a second, and how long and wide one is
local now = { calm = 0.06, gusts = 0.1, dir = DRIFT, across = Vector3.new(-DRIFT.Z, 0, DRIFT.X) }
Wind.dir = DRIFT

function Wind.wear(id, look)
	local m = MAPS[id] or { calm = 0, gusts = 0 }
	local more = look and look.wind or 1
	local dir = m.dir or DRIFT
	now = { storm = m.storm, calm = (m.calm or 0) * (0.6 + 0.4 * more), gusts = math.min(0.9, (m.gusts or 0) * more), dir = dir, across = Vector3.new(-dir.Z, 0, dir.X) }
	if look and look.indoors then
		now.calm, now.gusts, now.storm = 0, 0, nil
	end
	Wind.dir = dir
end

function Wind.at(p, t)
	t = (t or workspace:GetServerTimeNow()) % 86400
	local along, across = p:Dot(now.dir), p:Dot(now.across)
	local ripple = math.noise((along - 24 * t) / 21, across / 27, 7.1) -- small, quick, never the same for two neighbours
	if now.storm then
		return math.clamp(0.2 + 0.95 * Storm.gust(t) + 0.14 * ripple, 0, 1.25)
	end
	local front = math.clamp(0.5 + 1.25 * math.noise((along - SPEED * t) / LONG, across / WIDE, 0.5), 0, 1)
	return math.max(0, now.calm + now.gusts * front * front * (3 - 2 * front) + 0.3 * ripple * (now.calm + 0.5 * now.gusts))
end

function Wind.flutter(seed, t, fast)
	return math.clamp(2 * math.noise((t or os.clock()) * (fast or 1), seed * 3.71, seed * 0.37), -1, 1)
end

return Wind
