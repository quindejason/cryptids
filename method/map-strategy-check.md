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

## A smaller map for a small lobby
Brady, 26 Dec 2026: "is there a way to make the map grow with the size of the lobby so it's not too big of a map for like 3 ppl?"
**Built, for every map:** `Game/Fit` decides at the start of the round, `CinemaBuilders/SmallMaps` makes the parts. With few players (`Config.SmallUpTo`, him included) one part of the map is open, and something that belongs there closes the rest: snowdrifts for the Wendigo, fallen redwoods for Bigfoot. It never changes during a round. More players: the whole map, as before. A map without parts is always whole, so nothing has to be done before a mission is finished.

**A part needs, all of it inside:** both final places; 4 of each kind of work (3 with 3 or 4 players, 4 with 5: needed plus one spare); a start for the survivors and a lair for him, 200 studs apart or more; about 15 hiding places; for each piece of work the answers of question 5. Two parts are better than one, they take turns.

**How to add your map**
1. Draw the line of the barrier in `MAPS` in `CinemaBuilders/SmallMaps` (its head explains every field). Keep it 20 studs from houses, rope ends and paths on the open side, so that whoever is chased along it gets through. Obtuse corners only: a sharp one is a trap.
2. Pick what closes it, `Banks.<Name>`: tall enough that nobody asks why he can't climb it (12 studs and more), made of what the map already has. `Snow` and `Timber` are there. An invisible wall 160 high stands in it.
3. `require(CinemaBuilders:Clone().SmallMaps)("<Id>")` in Edit. It answers with what is left in every part. **Run it again whenever the map was built again**: standing trees in the way of fallen ones carry a tag that a new map doesn't have.
4. `SmallMaps("<Id>", "<Part>")` shows the barrier on the standing map, `SmallMaps("<Id>", false)` takes it away. Look from the players' side, by night too.
5. F2 > "Map size", or the attribute `TestMap`, forces small, whole or one part by name.

**What your scenario has to know:** nearly nothing. Props outside are gone before it starts, and numbered ones are numbered again without gaps (`Hide1`, `Hide2` ..), the old number is in the attribute `Was`. So
- never write a number of a prop into a scenario, count them;
- pairs with the same number (`Jam3` and `Winch3`) must both be inside or both outside;
- points or lights that carry a prop's number in their own name are not numbered again. Look them up by the nearest one, or by `Was`;
- `Exit..` and other things without a number stay wherever they are;
- a place you choose yourself: ask `kit.fit == nil or kit.fit.inside(position)`.
