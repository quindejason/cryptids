--[[ How every monster's arm goes when it strikes, and the leap that goes with it.
     Game/Combat hits whoever the arm touches on this way and nobody else, so the attack is what everybody sees.
       Swings.path(id, low, second, sack)  { speed, strike, contact, to, act, path = { { time, shoulder, claws }, ... } } from the middle of the
                                  body at scale 1. Times are in the animation's own seconds. nil = no arm (yet): Combat measures. And if it is so:
                                  deep = true    crouching doesn't help: it fills the whole height, from the high way to the low one
                                  pace = 0.6     so much of his own speed is left while the arm winds up. That is what lets a sprint get out of its way
                                  sack           how many are in his sack: every one makes it wider, never slower (Config.Cryptids.<Id>.Sack)
                                  both = true    the other arm does the same on its side
                                  wide = studs   thicker than an arm
                                  part = 0.75    it gets only so much of Reach
                                  fixed = true   it leaps where it looked at the click, and can't turn any more
                                  slide = secs   if it hits nobody it goes on sliding for so long
                                  again = true   if it hits nobody the second blow follows by itself: ARMS.<Id>2
       Swings.turn(id, t, sack)   how far his body and the sack are turned out further than with an empty one, t seconds into the blow. In radians, + = to his right.
                                  Client/Motion and Cinema/Hands turn them by it, and the arm above goes round by the same, so what hits is what is seen
       Swings.low(root, them)     true = the one in front crouches or stands lower: it bends down for them ("SwingLow", low = true everywhere here)
       Swings.push(root, id, them, S, look)  one frame of the leap (server, for a bot)
       Swings.throw(root, id, them, S, done)  the whole leap (Client/Controls, for a player). done: the arm is furthest out.
                                  Swings.stop() ends it early
       Swings.slide(root, look, t)  one frame of sliding on, t = 0..1 of the way through it
     The numbers were read from the running animation (ServerStorage.DevTools.ArmPath, method/attacks.md). Whoever changes a Swing in Cinema/Moves reads them again. ]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(ReplicatedStorage.Shared.Config)
local Curve = require(ReplicatedStorage.Shared.Curve)
local V3 = Vector3.new

local Swings = { touch = 2.1 } -- half an arm, half a person, and a little kindness
local SPRINT_LEFT = 1 -- somebody who runs gains about this much more than the monster's own legs do before the arm is there

-- size: the body these were read from. strike: seconds from the click until the arm is furthest out.
local ARMS = {
	Double = { -- the long arm goes out past their shoulder first and touches nobody. The hook catches on the way back, across the front
		size = 1, strike = 0.6, contact = 0.6,
		path = { -- read from the second body, 28 Dec 2026
			{ 0.55, V3(0.7, 0.4, -2.7), V3(-3.4, 0.3, -6.5) },
			{ 0.567, V3(0.8, 0.5, -2.7), V3(-3.2, 0.1, -6.6) },
			{ 0.6, V3(1, 0.8, -2.4), V3(-1.3, -0.5, -7.2) },
			{ 0.617, V3(1.1, 1.1, -2.2), V3(0.2, -0.4, -7.3) },
			{ 0.633, V3(1.2, 1.3, -1.9), V3(1.8, -0.1, -7.1) },
			{ 0.65, V3(1.2, 1.5, -1.6), V3(3.2, 0.5, -6.5) },
			{ 0.667, V3(1.2, 1.7, -1.4), V3(4.2, 1.2, -5.8) },
			{ 0.7, V3(1.1, 1.9, -1.2), V3(4.9, 1.9, -4.9) },
		},
		low = {
			{ 0.55, V3(0.7, -0.5, -2.8), V3(-3.5, -1.7, -6.4) },
			{ 0.567, V3(0.7, -0.5, -2.8), V3(-3.2, -1.9, -6.5) },
			{ 0.6, V3(1, -0.1, -2.6), V3(-1.3, -2.5, -6.9) },
			{ 0.617, V3(1.1, 0.2, -2.4), V3(0.2, -2.5, -7) },
			{ 0.633, V3(1.2, 0.5, -2.2), V3(1.8, -2.1, -6.9) },
			{ 0.65, V3(1.2, 0.8, -2), V3(3.2, -1.4, -6.5) },
			{ 0.667, V3(1.2, 1, -1.8), V3(4.2, -0.6, -5.9) },
			{ 0.7, V3(1.1, 1.2, -1.6), V3(4.9, 0.3, -5.2) },
		},
	},
	Bigfoot = { -- both fists together, like a hammer. Long to see coming, and no way out from under it. x = 0: two arms, one blow
		size = 1.15, strike = 0.5, contact = 0.533, wide = 0.6,
		path = {
			{ 0.475, V3(0.0, 2.6, -1.2), V3(0.5, 5.2, -5.6) },
			{ 0.483, V3(0.0, 2.5, -1.4), V3(0.4, 4.5, -6.1) },
			{ 0.492, V3(-0.0, 2.4, -1.6), V3(0.3, 3.7, -6.5) },
			{ 0.500, V3(-0.0, 2.3, -1.8), V3(0.2, 2.8, -6.9) },
			{ 0.508, V3(-0.1, 2.2, -2.0), V3(0.1, 1.9, -7.1) },
			{ 0.517, V3(-0.1, 2.0, -2.1), V3(0.0, 1.0, -7.1) },
			{ 0.525, V3(-0.1, 1.9, -2.2), V3(-0.0, -0.0, -6.9) },
			{ 0.533, V3(-0.2, 1.8, -2.3), V3(-0.1, -0.9, -6.7) },
			{ 0.542, V3(-0.2, 1.7, -2.4), V3(-0.2, -1.5, -6.4) },
		},
		low = {
			{ 0.475, V3(0.0, 1.9, -1.5), V3(0.5, 3.9, -6.2) },
			{ 0.483, V3(0.0, 1.8, -1.7), V3(0.4, 3.1, -6.6) },
			{ 0.492, V3(-0.0, 1.7, -1.9), V3(0.3, 2.3, -7.0) },
			{ 0.500, V3(-0.1, 1.6, -2.1), V3(0.2, 1.4, -7.2) },
			{ 0.508, V3(-0.1, 1.4, -2.2), V3(0.1, 0.5, -7.3) },
			{ 0.517, V3(-0.1, 1.3, -2.4), V3(0.0, -0.4, -7.2) },
			{ 0.525, V3(-0.2, 1.2, -2.5), V3(-0.0, -1.4, -6.9) },
			{ 0.533, V3(-0.2, 1.0, -2.5), V3(-0.1, -2.2, -6.5) },
			{ 0.542, V3(-0.2, 0.9, -2.6), V3(-0.2, -2.8, -6.2) },
		},
	},
	Yeti = { -- he throws himself at you, both paws first, and slides on if you are not there any more
		size = 1.22, strike = 0.4, contact = 0.425, both = true, wide = 0.4, fixed = true, slide = 0.6,
		path = {
			{ 0.358, V3(1.9, 1.6, -2.7), V3(4.5, -4.1, -4.5) },
			{ 0.375, V3(1.9, 1.4, -2.9), V3(4.1, -4.3, -5.5) },
			{ 0.392, V3(1.9, 1.2, -3.2), V3(3.6, -4.4, -6.6) },
			{ 0.4, V3(1.9, 1.1, -3.4), V3(3.3, -4.3, -7.2) },
			{ 0.408, V3(1.9, 1, -3.5), V3(2.9, -4.2, -7.8) },
			{ 0.417, V3(1.9, 0.8, -3.7), V3(2.5, -4, -8.5) },
			{ 0.425, V3(1.9, 0.8, -3.7), V3(2.3, -3.9, -8.7) },
			{ 0.45, V3(1.9, 0.7, -3.7), V3(2.3, -4, -8.7) },
		},
		low = {
			{ 0.358, V3(1.9, 0.8, -2.8), V3(4.5, -5, -4.2) },
			{ 0.375, V3(1.9, 0.6, -3), V3(4.2, -5.3, -5.1) },
			{ 0.392, V3(1.9, 0.4, -3.3), V3(3.6, -5.4, -6.2) },
			{ 0.4, V3(1.9, 0.3, -3.4), V3(3.3, -5.4, -6.8) },
			{ 0.408, V3(1.9, 0.2, -3.6), V3(2.9, -5.3, -7.5) },
			{ 0.417, V3(1.9, 0, -3.7), V3(2.5, -5.2, -8.1) },
			{ 0.425, V3(1.9, 0, -3.8), V3(2.3, -5.1, -8.4) },
			{ 0.45, V3(1.9, -0.1, -3.8), V3(2.4, -5.2, -8.3) },
		},
	},
	ElSilbon = { -- his sack: slow, heavy and very wide. You don't get under it: you run out of its way while it winds up (Brady, 26 Dec 2026)
		size = 1, strike = 0.95, contact = 0.725, deep = true, pace = 0.6,
		-- where the sack is, in degrees to his right: read from the rows below, and before and after them from the animation. A fuller sack goes further out by a part of this
		turn = { { 0, 0 }, { 0.2, 14 }, { 0.42, 60 }, { 0.56, 78 }, { 0.667, 74.6 }, { 0.692, 36.9 }, { 0.717, 4.4 }, { 0.75, -17.6 }, { 0.8, -51.5 }, { 0.87, -74 }, { 1, -76 }, { 1.15, -60 }, { 1.45, 0 } },
		path = { -- the shoulder 0.8 lower than read: right in front of him it would pass over people's heads
			{ 0.667, V3(0.9, 0.9, -1.6), V3(6.9, -0.4, -1.9) },
			{ 0.675, V3(0.9, 0.7, -1.8), V3(6.8, -0.7, -3.6) },
			{ 0.683, V3(0.8, 0.5, -2.1), V3(6.2, -1, -5.3) },
			{ 0.692, V3(0.7, 0.3, -2.3), V3(5.1, -1.3, -6.8) },
			{ 0.7, V3(0.6, 0.1, -2.5), V3(3.8, -1.6, -7.9) },
			{ 0.708, V3(0.4, -0.2, -2.7), V3(2.2, -1.8, -8.6) },
			{ 0.717, V3(0.2, -0.4, -2.9), V3(0.7, -2, -9) },
			{ 0.733, V3(-0.1, -0.6, -3), V3(-1.3, -1.9, -8.9) },
			{ 0.75, V3(-0.3, -0.7, -3), V3(-2.7, -1.7, -8.5) },
			{ 0.767, V3(-0.5, -0.8, -3), V3(-4.2, -1.4, -7.9) },
			{ 0.783, V3(-0.6, -0.8, -2.9), V3(-5.7, -1.1, -6.9) },
			{ 0.8, V3(-0.7, -0.8, -2.9), V3(-6.8, -1, -5.4) },
		},
		low = {
			{ 0.667, V3(1, 0.3, -2.2), V3(7, -2.2, -2.4) },
			{ 0.675, V3(0.9, 0.1, -2.4), V3(6.8, -2.7, -3.8) },
			{ 0.683, V3(0.8, -0.2, -2.5), V3(6.2, -3.2, -5.3) },
			{ 0.692, V3(0.7, -0.4, -2.7), V3(5.1, -3.7, -6.5) },
			{ 0.7, V3(0.5, -0.7, -2.8), V3(3.8, -4.1, -7.3) },
			{ 0.708, V3(0.4, -1, -2.9), V3(2.3, -4.4, -7.8) },
			{ 0.717, V3(0.1, -1.3, -3), V3(0.7, -4.6, -8.1) },
			{ 0.733, V3(-0.2, -1.5, -3), V3(-1.2, -4.6, -7.9) },
			{ 0.75, V3(-0.4, -1.6, -2.9), V3(-2.7, -4.3, -7.5) },
			{ 0.767, V3(-0.6, -1.6, -2.9), V3(-4.2, -3.9, -7) },
			{ 0.783, V3(-0.7, -1.6, -2.9), V3(-5.8, -3.6, -6.1) },
			{ 0.8, V3(-0.8, -1.6, -2.8), V3(-6.9, -3.3, -4.8) },
		},
	},
	Wendigo = { -- a short claw, quick. If it hits nobody the long one comes out of the same turn
		size = 1, strike = 0.28, contact = 0.325, part = 0.75, again = true,
		path = {
			{ 0.283, V3(1, 1.6, -0.3), V3(4.6, 2.9, -3.1) },
			{ 0.292, V3(0.9, 1.6, -0.4), V3(4.2, 2.5, -3.8) },
			{ 0.3, V3(0.9, 1.5, -0.6), V3(3.7, 1.9, -4.6) },
			{ 0.308, V3(0.8, 1.4, -0.8), V3(2.9, 1.3, -5.3) },
			{ 0.317, V3(0.7, 1.3, -1), V3(1.9, 0.6, -5.8) },
			{ 0.325, V3(0.6, 1.2, -1.2), V3(0.5, -0.2, -6.1) },
			{ 0.333, V3(0.4, 1.1, -1.4), V3(-1, -0.9, -5.9) },
			{ 0.342, V3(0.2, 1, -1.5), V3(-2.5, -1.4, -5.3) },
			{ 0.358, V3(0.1, 1, -1.5), V3(-3.7, -1.3, -4.4) },
		},
		low = {
			{ 0.283, V3(1, 0.7, -0.7), V3(4.6, 1, -3.8) },
			{ 0.292, V3(0.9, 0.7, -0.9), V3(4.2, 0.3, -4.4) },
			{ 0.3, V3(0.9, 0.6, -1), V3(3.7, -0.4, -4.9) },
			{ 0.308, V3(0.8, 0.4, -1.2), V3(2.9, -1.2, -5.4) },
			{ 0.317, V3(0.7, 0.3, -1.4), V3(1.9, -2, -5.7) },
			{ 0.325, V3(0.5, 0.2, -1.5), V3(0.5, -2.9, -5.7) },
			{ 0.333, V3(0.4, 0, -1.7), V3(-1, -3.5, -5.3) },
			{ 0.342, V3(0.2, -0.1, -1.8), V3(-2.4, -3.8, -4.5) },
			{ 0.358, V3(0, -0.2, -1.8), V3(-3.6, -3.5, -3.7) },
		},
	},
	Wendigo2 = { -- the other arm, all of it
		size = 1, strike = 0.38, contact = 0.358,
		path = {
			{ 0.325, V3(-1, 1.4, -0.6), V3(-6.2, -0.1, -1.8) },
			{ 0.333, V3(-1, 1.3, -0.8), V3(-5.6, -0.9, -3.1) },
			{ 0.342, V3(-0.9, 1.1, -1.1), V3(-4.5, -1.8, -4.2) },
			{ 0.35, V3(-0.7, 1, -1.4), V3(-3, -2.7, -4.9) },
			{ 0.358, V3(-0.5, 0.8, -1.6), V3(-1.1, -3.5, -5.2) },
			{ 0.367, V3(-0.3, 0.7, -1.8), V3(1, -3.9, -4.9) },
			{ 0.375, V3(0, 0.5, -2), V3(3, -3.9, -3.8) },
			{ 0.392, V3(0.3, 0.4, -2), V3(4.6, -3.2, -2.2) },
		},
		low = {
			{ 0.325, V3(-1, 0.5, -1), V3(-6.2, -1.5, -1.6) },
			{ 0.333, V3(-1, 0.3, -1.2), V3(-5.6, -2.6, -2.5) },
			{ 0.342, V3(-0.9, 0.1, -1.4), V3(-4.5, -3.7, -3.3) },
			{ 0.35, V3(-0.7, -0.1, -1.7), V3(-3, -4.8, -3.8) },
			{ 0.358, V3(-0.5, -0.3, -1.9), V3(-1.2, -5.5, -3.8) },
			{ 0.367, V3(-0.3, -0.5, -2), V3(0.8, -5.9, -3.3) },
			{ 0.375, V3(0, -0.7, -2.1), V3(2.8, -5.6, -2.3) },
			{ 0.392, V3(0.3, -0.8, -2.1), V3(4.4, -4.5, -0.9) },
		},
	},
	Mothman = { -- one claw, down in front of him. The shortest of all: he hunts from the air (Game/Dive)
		size = 1, strike = 0.37, contact = 0.367,
		path = {
			{ 0.333, V3(1, 1.5, -0.7), V3(1.9, 4.4, -4.2) },
			{ 0.342, V3(1, 1.4, -0.7), V3(1.8, 3.7, -4.9) },
			{ 0.35, V3(1, 1.4, -0.8), V3(1.7, 2.7, -5.5) },
			{ 0.358, V3(1, 1.4, -0.8), V3(1.6, 1.6, -5.9) },
			{ 0.367, V3(1, 1.4, -0.9), V3(1.3, 0.3, -5.9) },
			{ 0.375, V3(0.9, 1.5, -1), V3(0.9, -1, -5.7) },
			{ 0.383, V3(0.9, 1.5, -1.1), V3(0.5, -1.7, -5.3) },
			{ 0.4, V3(0.8, 1.5, -1.1), V3(0.2, -1.7, -5.2) },
		},
		low = {
			{ 0.333, V3(1, 0.8, -0.9), V3(1.9, 3.2, -4.8) },
			{ 0.342, V3(1, 0.8, -0.9), V3(1.8, 2.4, -5.4) },
			{ 0.35, V3(1, 0.8, -1), V3(1.7, 1.4, -5.8) },
			{ 0.358, V3(1, 0.8, -1), V3(1.6, 0.2, -6.1) },
			{ 0.367, V3(1, 0.8, -1.1), V3(1.3, -1.1, -5.9) },
			{ 0.375, V3(0.9, 0.8, -1.2), V3(0.9, -2.3, -5.5) },
			{ 0.383, V3(0.9, 0.8, -1.3), V3(0.5, -2.9, -5.1) },
			{ 0.4, V3(0.9, 0.8, -1.3), V3(0.2, -2.9, -5) },
		},
	},
	Krampus = { -- the birch, straight down in front of him. Its twigs count, so it reaches far and hits nobody beside him
		size = 1, strike = 0.36, contact = 0.417,
		path = {
			{ 0.392, V3(1.4, 1.7, -1.6), V3(2.3, 8.9, -2.8) },
			{ 0.4, V3(1.3, 1.4, -2.1), V3(1.9, 6.9, -6.9) },
			{ 0.408, V3(1.2, 1.1, -2.4), V3(0.9, 3.2, -9.1) },
			{ 0.417, V3(1.1, 0.8, -2.7), V3(0.2, 0.5, -9.3) },
			{ 0.425, V3(1, 0.6, -2.8), V3(-0.1, -0.5, -9.3) },
			{ 0.433, V3(0.9, 0.4, -2.9), V3(-0.2, -2, -9.3) },
			{ 0.45, V3(0.9, 0.2, -3), V3(-0.3, -4.8, -8.3) },
			{ 0.467, V3(0.8, 0.1, -3), V3(-0.3, -4.9, -8.2) },
		},
		low = {
			{ 0.392, V3(1.4, 1.3, -2.1), V3(2.2, 8, -5.2) },
			{ 0.4, V3(1.3, 1, -2.4), V3(1.8, 4.9, -8.6) },
			{ 0.408, V3(1.1, 0.6, -2.7), V3(0.8, 0.7, -9.7) },
			{ 0.417, V3(1, 0.2, -2.9), V3(0.1, -2, -9.2) },
			{ 0.425, V3(1, 0, -3), V3(-0.2, -2.9, -8.9) },
			{ 0.433, V3(0.9, -0.2, -3), V3(-0.2, -4.3, -8.5) },
			{ 0.45, V3(0.8, -0.4, -3.1), V3(-0.2, -6.7, -6.8) },
			{ 0.467, V3(0.8, -0.5, -3.1), V3(-0.2, -6.8, -6.7) },
		},
	},
}
local function ready(a, path)
	local S = { pace = a.pace or 1, both = a.both, wide = a.wide or 0, part = a.part or 1, fixed = a.fixed, slide = a.slide, again = a.again, size = a.size, strike = a.strike, contact = a.contact, speed = a.contact / a.strike, path = path, far = 0, to = path[#path][1] }
	for _, k in path do
		S.far = math.max(S.far, -k[3].Z)
		k[2] /= a.size
		k[3] /= a.size
	end
	return S
end
for id, a in ARMS do
	a.high, a.low = ready(a, a.path), ready(a, a.low)
	a.high.act = id:sub(-1) == "2" and "Swing2" or "Swing"
	a.low.act = a.high.act .. "Low"
	if a.deep then -- both ways have the same times, row by row
		a.high.other, a.low.other = a.low.path, a.high.path
	end
end

local keys = {} -- the turns above, as Shared/Curve wants them
function Swings.turn(id, t, sack)
	local full = Config.Cryptids[id] and Config.Cryptids[id].Sack
	local turn = full and sack and sack > 0 and ARMS[id].turn
	if not turn then
		return 0
	end
	if not keys[id] then
		keys[id] = {}
		for i, k in turn do
			keys[id][i] = { k[1], { Turn = { k[2] } } }
		end
	end
	return math.rad(Curve.value(Curve.at(keys[id], t), "Turn", { 0 }, 1)) * full.Wider * math.min(sack, full.Most)
end

local function widen(id, path, n)
	local out = {}
	for i, k in path do
		local round = CFrame.Angles(0, -Swings.turn(id, k[1], n), 0)
		out[i] = { k[1], round * k[2], round * k[3] }
	end
	return out
end
local wider = {} -- worked out once for every number of bodies
function Swings.path(id, low, second, sack)
	local a = ARMS[second and id .. "2" or id]
	local S = a and (low and a.low or a.high)
	local full = S and Config.Cryptids[id].Sack
	if not full or not sack or sack < 1 then
		return S
	end
	local n = math.min(sack, full.Most)
	local key = S.act .. n
	if not wider[key] then
		local W = table.clone(S)
		W.path = widen(id, S.path, n)
		W.other = S.other and widen(id, S.other, n)
		wider[key] = W
	end
	return wider[key]
end

local function flat(v)
	return v * V3(1, 0, 1)
end
-- The nearest survivor in front, how far away, and how much of that straight ahead. them: actors on the server, models on the client.
local function nearest(root, them)
	local look, best, near, ahead = flat(root.CFrame.LookVector).Unit, nil, math.huge, math.huge
	for _, s in them do
		local model = typeof(s) == "Instance" and s or s.role == "Survivor" and s.alive and s.char
		local body = model and model.PrimaryPart
		if body and model:GetAttribute("Alive") and not model:GetAttribute("Out") and math.abs(body.Position.Y - root.Position.Y) < 14 then -- whoever is out waits 60 studs under the way out (Game/Leave): the leap stopped short for them
			local to = flat(body.Position - root.Position)
			if to.Magnitude < near and (to.Magnitude < 2 or to.Unit:Dot(look) > 0.5) then
				best, near, ahead = model, to.Magnitude, to:Dot(look)
			end
		end
	end
	return best, near, ahead
end

-- Does it strike low, because the one in front of it crouches, or stands further down a slope?
local function ground(body)
	local hum = body.Parent:FindFirstChildOfClass("Humanoid")
	return body.Position.Y - body.Size.Y / 2 - (hum and hum.HipHeight or 0)
end
function Swings.low(root, them)
	local s, far = nearest(root, them)
	return s ~= nil and far < 16 and (s:GetAttribute("Crouch") == true or ground(root) - ground(s.PrimaryPart) > 1)
end

-- Setting the body's velocity isn't enough: a Humanoid that stands still brakes it away within the same frame (the Yeti got 0.5
-- of its 2.6 studs). A constraint is stronger. Whoever isn't asked for again is let go.
-- And it is so strong that against a woodpile, a stump or a rock it went up instead of on: 9 studs into the air, and over everything that
-- should stop a monster (Brady, 27 Dec 2026: "the wendigo just like flies up into the air"). So the part of the push that goes into something
-- steep is taken out, it slides along it, and nothing here lifts it faster than its own small hop.
local driven = {}
local RISE = math.sqrt(2 * workspace.Gravity * 0.5)
local front = RaycastParams.new()
front.RespectCanCollide, front.IgnoreWater = true, true
local function past(root, v)
	local hull = root.Parent:FindFirstChild("Hull") or root
	front.FilterDescendantsInstances, front.CollisionGroup = { root.Parent }, hull.CollisionGroup
	local foot = ground(root) + Config.Hop.Step + 0.15 -- what is lower than a step it walks over
	local high = math.max(1, hull.Position.Y + hull.Size.Y / 2 - foot)
	-- A blockcast doesn't see what it touches when it begins. The monster is round there (Game/Actors, shins), and a box nearly as wide had its corners inside a fence he ran along: so the fence
	-- wasn't there, the push went into it, and the only way left was up and over (Brady, 30 Dec 2026: "running alongside a fence an i attack, as el silbon i can hop over"). Now the corners
	-- of a thin slab go out from his middle
	local round = math.min(hull.Size.X, hull.Size.Z) / 2
	local wide = round * 1.3
	for _ = 1, 2 do -- twice: a corner has two sides
		if v.Magnitude < 0.1 then
			return Vector3.zero
		end
		local at = Vector3.new(root.Position.X, foot + high / 2, root.Position.Z)
		local hit = workspace:Blockcast(CFrame.lookAlong(at, v.Unit), Vector3.new(wide, high, 0.2), v.Unit * (round + v.Magnitude * 0.06 + 0.35), front)
		local who = hit and hit.Instance:FindFirstAncestorOfClass("Model")
		local side = hit and flat(hit.Normal)
		if not hit or hit.Normal.Y > 0.7 or side.Magnitude < 0.01 or who and who:FindFirstChildOfClass("Humanoid") then
			return v
		end
		v -= side.Unit * math.min(0, v:Dot(side.Unit))
	end
	return v
end
local function drive(root, v)
	v = past(root, v)
	local force = root:FindFirstChild("Leap")
	if not force then
		local at = Instance.new("Attachment")
		at.Name, at.Parent = "LeapAt", root
		force = Instance.new("LinearVelocity")
		force.Name, force.Attachment0, force.RelativeTo = "Leap", at, Enum.ActuatorRelativeTo.World
		force.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
		force.PrimaryTangentAxis, force.SecondaryTangentAxis = Vector3.xAxis, Vector3.zAxis
		force.Parent = root
	end
	force.MaxForce = root.AssemblyMass * 6000
	force.PlaneVelocity, force.Enabled = Vector2.new(v.X, v.Z), true
	driven[force] = os.clock() + 0.05
end
RunService.PostSimulation:Connect(function()
	for force, over in driven do
		local root, v = force.Parent, nil
		if root then
			v = root.AssemblyLinearVelocity
			local most = RISE
			if v.Y > 0 then -- higher than a step he never gets by it: whatever is under him by then is a fence, not a stair
				front.FilterDescendantsInstances = { root.Parent }
				local soles = ground(root)
				local under = workspace:Raycast(root.Position, Vector3.new(0, soles - root.Position.Y - Config.Hop.Step - 0.3, 0), front)
				most = under and RISE or 0
			end
			if v.Y > most then
				root.AssemblyLinearVelocity = Vector3.new(v.X, most, v.Z)
			end
		end
		if os.clock() > over then
			force.Enabled = false
			if os.clock() > over + 0.4 or not root then
				driven[force] = nil
			end
		end
	end
end)

local function short(root, id) -- almost blind in the smoke (Game/Charms), he doesn't throw himself far
	local K = Config.Charms[id]
	return K and K.Leap and (root.Parent:GetAttribute("Smoked") or 0) > workspace:GetServerTimeNow() and K.Leap or 1
end

-- One moment of the leap. It is as long as the Reach slider in the F2 menu says, and stops where the arm reaches them well: it
-- never runs past anybody, and somebody right in front of it isn't jumped over.
function Swings.push(root, id, them, S, look)
	local hum = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
	if not hum or root.Anchored or hum.FloorMaterial == Enum.Material.Air or flat(root.CFrame.LookVector).Magnitude < 0.01 then
		return
	end
	look = S.fixed and look or flat(root.CFrame.LookVector).Unit
	local _, _, ahead = nearest(root, them)
	if ahead < S.far * 0.75 then
		drive(root, Vector3.zero)
		return
	end
	local legs = math.max(0, hum.MoveDirection:Dot(look)) * hum.WalkSpeed * S.pace
	local leap = math.max(0, Config.Cryptids[id].Reach * S.part - S.far - Swings.touch + SPRINT_LEFT) / S.strike * short(root, id)
	drive(root, look * (legs + leap))
end

local SLIDE = 21
function Swings.slide(root, look, t)
	if not root.Anchored then
		drive(root, look * SLIDE * (1 - t) ^ 1.4 * short(root, root.Parent:GetAttribute("CryptidId")))
	end
end

local going
function Swings.stop()
	if going then
		going:Disconnect()
		going = nil
	end
end

function Swings.throw(root, id, them, S, done)
	Swings.stop()
	local ends, look, over = os.clock() + S.strike, flat(root.CFrame.LookVector).Unit, nil
	going = RunService.PreSimulation:Connect(function()
		local char = root.Parent
		if not char or char:GetAttribute("Stunned") or char:GetAttribute("Killing") then
			Swings.stop()
			return
		end
		if over then -- until the server says that it hit somebody (Client/Effects stops it), or it is slow again
			local t = (os.clock() - ends) / S.slide
			if t >= 1 then
				Swings.stop()
			else
				Swings.slide(root, look, t)
			end
			return
		end
		if os.clock() > ends then
			over = S.slide ~= nil
			if not over then
				Swings.stop()
			end
			done()
			return
		end
		Swings.push(root, id, them, S, look)
	end)
end

return Swings
