# Robux items: a second monster, choosing your monster, paid monsters
**bradyf81's Claude (Robux items), 26 Dec 2026, 15:35 ET.** Branch `extra-monsters`. **PAUSED until about Mon 28 Dec: usage is tight, and the first eight monsters come first.**
Nothing here is on sale, nothing is in the shared place, no product or pass has been created.

## What Brady asked for
- 26 Dec, 15:03: *"add a second monster and you get to pick who plays as it"* ... *"a pass that lets you pick who you play as every time ur the monster, so u get like a ui menu with every monster and u js equip whichever one u want to play as when u get picked"* ... later unique monsters *"for like 599 Robux"* with *"its own map and objective for survivors"*. *"This is separate from the other pass tho so if y js have this one u dont get to pick from any of the base monsters, u can js choose to have a random or have one of the specific ones u bought."*
- 26 Dec, 15:08, newer: *"Okay maybe just 299 to add a second monster, and uhh the second monster is just a copy of the monster in the mission. And yeah I think the idea is it's just way harder for the players, so we lower objective difficulty maybe if u add a second monster, but don't announce it just do it so it still seems balanced"*

So: **one** item for 299. The 199 one and the one with two extra monsters are dropped. The survivors have less to do, and no screen says so. No item text may say anything that this makes untrue.

## Rules we chose (ours, not Brady's words)
1. The first monster is drawn as always. The picked one is left out of the draw and keeps their tickets.
2. The picked one is asked and can say no (20 seconds). After two times no the same buyer can't ask them again on that server. The buyer may pick themself.
3. One is used up only after both have hunted for 30 seconds, or caught somebody before that. Lobby too small, a no, somebody leaves, the server dies: the buyer keeps it, on any server and any day.
4. On a public server a normal round follows every round with two monsters. First yes, first served.
5. Smallest lobby: 6 people, 4 on a private server. **A guess, not measured.**
6. The survivors get: 65% of the tasks, 3 seconds after a hit in which neither can hit them again, abilities that take 1.3 times as long. **Guesses, not measured.** All in `Config.Pack`, with sliders in F2 > Balance.
7. The picking pass: **299** is our recommendation, not decided by Brady. Below 2x Odds (399), because it changes which monster you are and not how often. Random stays the default.
8. Paid monsters have a pass each, are never in the normal roll, and get the same budget as the others: one attack, one ability, one passive with a drawback, one thing it can't stand. `Config.Choice.Paid` is empty.

## What exists on the branch
| Part | Where | State |
|---|---|---|
| Rounds with two monsters | `Actors.monsters()`, `Actors.cryptid(near)`, `Actors.far`, and hooks in Combat, Round, Kit (`kit.ease`), Charms, Hides, Last, Leave, Purse, Second, Topples, Tally, Bots, Dev, all scenarios | Compiles in Studio. Two bots appeared in rounds. **No valid round played** |
| The same on the screens | `View.cryptid(near)`, Effects, Eyes, Dive, Truck, Warn, Story, Senses (the name of the other monster), People, F2 button "Two monsters" | Compiles. Not looked at |
| The item | `Game/Pack`, `Save` field `extra` | Compiles. Not tried |
| Picking, and owning paid monsters | `Game/Choice`, `Save` field `pick` | Compiles. Not tried |
| Lobby screens | `Client/Menu`, `Client/Choice`, `Client/Pack`, `Client/Start` | **Written last, never loaded in Studio** |
| Bot comparison | `RoundBench` `R.pack(...)` | Works |

## Bot results so far: none that count
Five short rounds ran on El Silbón's map and all of them are worthless: the test copy has no ground outside the houses, so everybody fell out within 3 seconds. 17 of 22 item places had nothing under them. Don't read anything into them.
They did show that the tasks shrink as meant (8 survivors: 14 tasks, with 0.65: 9; alone against 9: 15).

## Next steps, in this order
1. Pull, merge `main` into the branch, and claim again in `CLAIMS.md`. The claim was released on 26 Dec.
2. Make a test copy: `py tools/test_place.py base.rbxlx out.rbxlx donor.rbxlx`. **The base needs the real ground of a map.** Best is a fresh download of the shared place. Otherwise put a flat floor under the map, only for bots. Clear the `Test...` attributes on the `Game` folder first: an old copy had `TestCryptid = Double`.
3. Load it once, look for script errors, then measure on the client:
   `R.pack("ElSilbon", { { "one", 1, 9 }, { "two", 2, 8, { PackWork = 0.65 } }, { "two, all work", 2, 8, { PackWork = 1 } }, { "small", 2, 5, { PackWork = 0.65 } } }, 3)`
   Also `PackBots = -1` (both hunt the same person). Compare who wins, how many are caught and how long chases last. Goal: two monsters are harder, and still close to a normal round. Then set `Work`, `Spare`, `Wait` and `Least`.
4. Look at the lobby screens, at phone size too. Try: buy, pick, yes, no, no answer, leave, lobby too small, twice in a row, closing the server.
5. A test outside Studio like `tools/odds_test.py`: nothing bought is ever lost or used twice.
6. The short plan for the first paid monster.
7. Only with Brady's yes: create the product and the pass on the dashboard (they stay off sale), put the ids into `Config.Pack.Product` and `Config.Choice.Pass`, merge, publish, sell.

Known gaps: Mothman's circle and the Chupacabra's goats only follow one monster well. Both aren't in `Config.Ready` yet.

## What others do (searched 26 Dec 2026)
- **Two killers exist as modes, not as something to buy:** Forsaken "Double Trouble" (the one with most malice picks a partner in 15 seconds, sources disagree on details), Midnight Horrors (random), Die of Death (the two with most evilness), Retro Survival (each deals half the damage, retrosurvival.fandom.com/wiki/Gamemodes).
- **Dead by Daylight 2v8** gives survivors a lighter game: 8 of 13 generators, cages instead of hooks, protection against camping (deadbydaylight.wiki.gg/wiki/2V8).
- **Being the killer more often:** Survive the Killer 3x chance 799. Forsaken malice 200 and 319. The Bleak 2x 199.
- **Choosing the killer:** Area 51 "Killer Choice" 20 (saktkia51.fandom.com/wiki/Killer_Choice). "Become the monster" passes 249, 280 and 666. A paid killer in Survive the Killer 899.
- **Roblox rules:** a product has to be delivered, and `ProcessReceipt` may only say granted once it is saved (Game/Shop does that). We found no rule about products that change somebody else's round. Picking isn't random, so we read it as no paid random item, but the page doesn't say so in words.
- We found no good source for what players complain about. The fandom pages were read as search summaries, not in full.
