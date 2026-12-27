# The strategic check of a map

From 26 Dec 2026. Brady: "look at each map From a strategic standpoint to ensure that they all allow for fair gameplay between hunter and survivor and there's no issue with struggling to find survivors or struggling to find ur task."
**Do it before you place any work, and again when it stands.** The first map it was done for is the Wendigo's; the numbers are below as an example. All of it can be measured in Edit with a few lines.

## The eight questions
Distances are walked ones (`PathfindingService` with his size), not straight lines. Speeds are in `Config`: he walks about 17 to 18 studs a second.

| | Question | Good | If not |
|---|---|---|---|
| 1 | **Where is there nothing to do?** Draw rings around the middle and count task places in each | Every ring between the middle and the edge has some. No ring is empty | Move work inwards. An empty middle is where he walks and meets nobody |
| 2 | **How far from one place to the next of the same kind?** | 130 to 200 studs. Nearer: he guards two at once. Further: walking instead of playing | Move them, or play on fewer neighbours in small lobbies |
| 3 | **How far from the start to the nearest open work?** | 50 to 160 studs, 5 to 15 s of running, for every start place | Choose tonight's places near tonight's start |
| 4 | **What does he see from each place?** Free line of sight in 32 directions, capped at 130 | 60 to 90 on average, and more than his weather lets him see in at least a few directions | Cut plants, or lift the place |
| 5 | **What can a survivor do there when he comes?** Within 65 studs: hiding places, things to topple, windows, doors too small for him | At least two ways to answer at every place, and never all of one kind | Add one. A place with none is a trap |
| 6 | **How does somebody new find it?** | A line on the ground leads there (rope, wire, road, stream, lamps) **and** a picture shows through the weather | Never only text, never only a marker |
| 7 | **How far apart are the two final places?** | 280 to 340 studs, 16 to 20 s for him, against about 20 s of work that stays done | Nearer: he holds both. Further: nobody can change over |
| 8 | **What does he know?** | He sees the open places too, hears each finished one, and gets a scent after 45 s with nobody near (`Game/Anywhere`) | "I felt lost" was his side of the same problem |

Then **place it and look**: stand where the player stands and take a picture. Flat ground, no rope or branch in front of the work, nothing inside anything else. Measuring to the *posts* of the rope wasn't enough: five of seven fires had the rope itself across the wood. Measure to every piece.

**Play is the last check.** Bots from both sides, 3 and 8 players, and write down how long he went without seeing anybody.

## The Wendigo's map (524 x 524)
| What | Before | Now |
|---|---|---|
| Task places | All on the outer edge, the ring from 60 to 130 studs out was empty | Seven signal fires 120 to 200 studs out, the lost between them |
| Neighbours | 144 to 261 straight, up to 286 walked | 130 to 207 |
| Sight from a place (capped at 130) | 66 to 84 | about the same |
| Answers within 65 studs | 1 to 4 hiding places, 0 to 2 trees to topple | same, plus houses he can't enter |
| Finals | one way out, at the train | engine and handcar, 296 studs |
| What he sees in the storm | 7 % thinner air than survivors | 40 % thinner, half the snow |

Small lobbies play on neighbours only: 3 fires with 3 or 4 players, so the round uses about half of the map. **The map didn't get smaller, the round did.**

## Lines to copy
```lua
-- free line of sight at eye height
local sum = 0
for i = 0, 31 do
	local way = Vector3.new(math.cos(i * math.pi / 16), 0, math.sin(i * math.pi / 16))
	local hit = workspace:Raycast(at + Vector3.new(0, 5, 0), way * 130)
	sum += hit and hit.Distance or 130
end
print(sum / 32)
-- walked distance
local path = game:GetService("PathfindingService"):CreatePath({ AgentRadius = 3, AgentHeight = 8.3, AgentCanJump = false })
path:ComputeAsync(a, b)
local d, last = 0, a
for _, w in path:GetWaypoints() do d += (w.Position - last).Magnitude last = w.Position end
print(path.Status, d)
```

**Before any round: does everybody start on free ground?** On the Wendigo's map three starts stood inside a boulder. A bot sat in it for a whole round, a player would have too.
```lua
-- in Edit: every start, waiting place and search place with something solid in it
for _, p in map.Points:GetDescendants() do
	if p:IsA("BasePart") then
		local down = workspace:Raycast(p.Position + Vector3.new(0, 30, 0), Vector3.new(0, -40, 0)) -- a rock is closed at the top: compare with the ground
		if down and down.Position.Y > p.Position.Y + 2 then print(p:GetFullName(), down.Instance.Name, down.Position.Y - p.Position.Y) end
	end
end
```
Under a roof it reports the roof. Look at those by hand.
