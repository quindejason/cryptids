# The developers' menu (F2)

Brady, 25 Dec 2026: *"Make sure cryptids has a dev menu that admins of zesty bacon studios can use and u press f2 to access it and it should uhh allow us to test out the diff maps and monsters and test anything that needs to be tested"*.

**Who:** the admin rank (254 and up) of the Roblox group Zesty Bacon Studios, group 607989950, and anybody who plays in Studio. The server asks Roblox for the rank when somebody joins, and checks every request (`ServerScriptService/Game/Dev`). The screen is `ReplicatedStorage/Client/Dev`. On a phone there is a small DEV button at the top.

| Page | What it does |
|---|---|
| Next round | Any map and monster, play as survivor, monster or watcher, 1 to 9 survivors, bots (also on a live server), without the film, quick start, monster stands still, wait in the lobby. **Start it now** drops what is running, for everybody on that server |
| This round | **Do this part for us**, survivors or monster win, time left, can't be caught, everything ready, back to life, a flare, the next thing in your hands, stop the monster, use its ability, show a kill, get caught, go to goals, things, people, the monster |
| Cosmetics | (29 Dec 2026, Brady: *"can i get all cosmetics for free so i can test them in game"*) Every monster coat, light, ending and title to wear, bought or not. **Borrowed:** only in the server's memory (`Purse.try`), nothing is owned, saved, paid or counted, and it is gone when you leave. The shop doesn't know about it, so buying can be tried at the same time; what is really bought or put on there wins. Lights and endings change at once, a coat with the next round. The big button starts a round as the monster of the coat you pressed last, or as a survivor after a light. **Show me a kill** plays the ending |
| Look around | Free camera, put me there, bright, names through walls, no words for pictures |

At the bottom: frames a second and the slowest one, ping, memory, draws, triangles, and how long the server works.

**For Claude, in a play test:** the same things without the mouse, from the Client:
```lua
local dev = game.ReplicatedStorage.Remotes.Dev
dev:FireServer("Set", "TestCryptid", "Yeti") -- also TestRole, TestSurvivors, TestBots, TestSkipCutscene, TestQuick, TestPeace, TestWatch, TestHold
dev:FireServer("Start")                      -- 13 seconds later the hunt runs
dev:FireServer("Look", "Ember")             -- wear any look (the keys of Shared/Looks). Again: off. Without a key: back to your own
dev:FireServer("Part")                       -- plays one part of the mission
```
In Studio, attributes with the same names on `ServerScriptService.Game` still work. The menu wins over them.

**What to know when you build a mission**
- **"Do this part for us" plays the real mission** the way a bot does, only without the walking: it asks `kit:options`, takes what lies about, brings it, and finishes stations. So a mission made from `Game/Kit` works with it by itself. It can't walk goats or wait for a steamer.
- **`Kit:station` finishes at once when its task has `finish = true`.**
- `safe = true` on an actor: nothing can catch them. `View.menu`: the menu is open. `View.free`: the camera flies alone.
- **When the last developer leaves a server, everything they chose is forgotten.**

**Tested on 25 Dec 2026 in Studio:** the mouse and F2, every button of "This round" on the Wendigo's map, and all missions that exist from the first part on: Bigfoot, El Silbón, Mothman and Loch Ness were won with it, Yeti and Chupacabra got to their last part and were still running after 75 seconds. The rank check said yes to Brady and to the owner of the group, and no to a stranger. **Untested:** a live server, a phone, two developers at once.
