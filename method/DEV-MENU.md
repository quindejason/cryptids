# The developers' menu (F2)

Brady, 25 Dec 2026: *"Make sure cryptids has a dev menu that admins of zesty bacon studios can use and u press f2 to access it and it should uhh allow us to test out the diff maps and monsters and test anything that needs to be tested"*.

**Who:** the admin rank (254 and up) of the Roblox group Zesty Bacon Studios, group 607989950, and anybody who plays in Studio. The server asks Roblox for the rank when somebody joins, and checks every request (`ServerScriptService/Game/Dev`). The screen is `ReplicatedStorage/Client/Dev`. On a phone there is a small DEV button at the top.

| Page | What it does |
|---|---|
| Next round | Any map and monster, play as survivor, monster or watcher, 1 to 9 survivors, bots (also on a live server), without the film, quick start, monster stands still, wait in the lobby. **Start it now** drops what is running, for everybody on that server |
| This round | **Do this part for us**, survivors or monster win, time left, can't be caught, everything ready, back to life, a flare, the next thing in your hands, stop the monster, use its ability, show a kill, get caught, go to goals, things, people, the monster |
| Cosmetics | (29 Dec 2026, Brady: *"can i get all cosmetics for free so i can test them in game"*) Every monster coat, light, ending and title to wear, bought or not. **Borrowed:** only in the server's memory (`Purse.try`), nothing is owned, saved, paid or counted, and it is gone when you leave. The shop doesn't know about it, so buying can be tried at the same time; what is really bought or put on there wins. Lights and endings change at once, a coat with the next round. The big button starts a round as the monster of the coat you pressed last, or as a survivor after a light. **Show me a kill** plays the ending |
| Balance | The numbers of a chase: survivors, all monsters, and for each monster its normal speed, both abilities with their speeds and waits, reach. Try one on this server, or save it for the whole game (below) |
| Results | How the rounds ended (`Game/Tally`) |
| Look around | Free camera, put me there, bright, names through walls, no words for pictures |

## Balance: change speeds for the whole game without publishing
Brady, 30 Dec 2026: *"add to the dev menu a way to modify mosnter base speeds and theri ability speeds for the entire game without needing to publisha neew version every time"*.

1. **Try it here.** Drag the slider, press - and + or type the number. It counts at once, only on this server, until it closes or the last developer leaves. It is orange. A press on the name puts it back.
2. **"Use in the whole game".** The button turns red and shows the old and the new number, the second press within 5 seconds saves it. Every running server has it a few seconds later, in the middle of a round too, and every new one when it starts. "Whole game. Back to 16.2" takes it away again, also with two presses.
3. **Changed** lists everything that differs from the published version, with who and when, and has "Whole game: everything as published".

Above the lines of a monster stands what he really walks with 2, 4 and 7 survivors (`Config.group("Pace")`, never over `Config.Fastest`), the most he ever gets to, and Brady's speed rule worked out from the sprint as it is now. Orange = outside the rule. It is a hint, nothing is locked. The light part of the slider is where the rule wants the normal speed.

**On a phone** there are no sliders, because a finger that pushes the list would change numbers: - , + and typing.

**How it works:** `Game/Everywhere` (its head says it all), layers in `Shared/Balance`. Data store "Balance", key "All". If the store fails, the game plays as published. A server checks who asks, which number it is and its limits; at most 40 saves in 10 minutes on a server. Switches of things that are off for now (monster items, pull-downs, second chance) can only be tried on one server.

**BEFORE YOU PUBLISH: a saved number counts only as long as `Shared/Config` still says the number it was saved against.** Change that number in Config and yours wins, and Brady's setting is dropped (the menu says "no longer counts"). So leave those numbers alone, or ask for what stands under Changed and write exactly that into Config. A number you didn't touch keeps its setting through any publish.

**In Studio** nothing is read or saved: the page says TEST COPY and keeps it in memory. **Results** adds up all rounds since the last publish, also across a change made here; a round with a number that is only tried isn't counted. Test without Studio: `python3 tools/balance_test.py`.

**A new number in the list:** one line in `Balance.List`. Allowed when the code reads it from Config each time it needs it. An `id` never changes, it is the name in the store.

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
