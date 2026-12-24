-- The camera of the films: local rail = require(Cinema.Rail)(f), then shot.cam = rail({ keys }).
-- A long smooth rail. keys = { { seconds, eye, at, fov, rest = true }, .. }: rest = it comes to a stop there.
-- For people who get sick from a moving camera it stands still and goes from key to key (the ones with rest).
local GuiService = game:GetService("GuiService")
local max, min = math.max, math.min

return function(f)
	return function(keys)
		local n = #keys
		local function speed(i, j)
			if keys[i].rest then
				return keys[i][j] * 0
			end
			local a, b = keys[max(i - 1, 1)], keys[min(i + 1, n)]
			return (b[j] - a[j]) / (b[1] - a[1])
		end
		return function(t)
			local i = 1
			while i < n - 1 and t >= keys[i + 1][1] do
				i += 1
			end
			local a, b = keys[i], keys[i + 1]
			local h = b[1] - a[1]
			local u = math.clamp((t - a[1]) / h, 0, 1)
			if GuiService.ReducedMotionEnabled then
				local k = a.rest and i or 1
				for m = 1, i do
					k = keys[m].rest and m or k
				end
				return CFrame.lookAt(f.c + keys[k][2], f.c + keys[k][3]), keys[k][4]
			end
			local function at(j)
				local u2, u3 = u * u, u * u * u
				return a[j] * (2 * u3 - 3 * u2 + 1) + speed(i, j) * h * (u3 - 2 * u2 + u) + b[j] * (3 * u2 - 2 * u3) + speed(i + 1, j) * h * (u3 - u2)
			end
			return CFrame.lookAt(f.c + at(2), f.c + at(3)), at(4)
		end
	end
end
