# Robux items: a second monster, choosing your monster, paid monsters
> **Newest, 29 Dec 2026, 04:06 and 04:07 ET (Brady): the second monster is scrapped for now; picking your monster is built and comes with the shop** (`SHOP.md`, pass 2134501775, off sale). What this page says about the second monster is kept for later.
> **Newer, 28 Dec 2026, 21:45 ET: what is sold where, with prices, is in [`SHOP.md`](SHOP.md).** The second monster is merged into the newest version on branch `claude/project-thread-6fky0n` and sits in the odds menu, not in the shop. It stays off sale until whole rounds with two were played on every map.

**bradyf81's Claude (Robux items), 27 Dec 2026, 01:15 ET.** Branch `extra-monsters`, merged with `main` of 27 Dec 01:05 ET (all six new missions). **On hold since 27 Dec, 01:25 ET, until the fixes from Brady's playtest are in: the tasks get much shorter, so bot numbers from before that are worth nothing.** Merge `main` first when it goes on.
Nothing here is on sale, nothing is in the shared place, no product or pass has been created. Brady said yes to selling on 26 Dec, 23:56 ET: *"Put the Robux items on sale as well, make sure the game is fully set up how it will be when we fully publish it"*. **He has not named a price for the picking pass, so that one stays off sale.**

## What Brady asked for
- 26 Dec, 15:03: *"add a second monster and you get to pick who plays as it"* ... *"a pass that lets you pick who you play as every time ur the monster, so u get like a ui menu with every monster and u js equip whichever one u want to play as when u get picked"* ... later unique monsters *"for like 599 Robux"* with *"its own map and objective for survivors"*. *"This is separate from the other pass tho so if y js have this one u dont get to pick from any of the base monsters, u can js choose to have a random or have one of the specific ones u bought."*
- 26 Dec, 15:08, newer: *"Okay maybe just 299 to add a second monster, and uhh the second monster is just a copy of the monster in the mission. And yeah I think the idea is it's just way harder for the players, so we lower objective difficulty maybe if u add a second monster, but don't announce it just do it so it still seems balanced"*

So: **one** item for 299. The 199 one and the one with two extra monsters are dropped. The survivors have less to do, and no screen says so. No item text may say anything that this makes untrue.

## Rules we chose (ours, not Brady's words)
1. The first monster is drawn as always. The picked one is left out of the draw and keeps their tickets.
2. The picked one is asked and can say no (20 seconds). After two times no the same buyer can't ask them again on that server. The buyer may pick themself.
3. One is used up only after both have hunted for 30 seconds, or caught somebody before that. Lobby too small, a no, somebody leaves, the server dies: the buyer keeps it, on any server and any day.
4. On a public server a normal round follows every round with two monsters. First yes, first served.
5. Smallest lobby: 6 people of 8, 4 on a private server. **A guess, not measured.**
   The Skinwalker, Mothman and the Chupacabra are never drawn for a round with two (`Config.Pack.Alone`): their missions follow one monster only. If the first monster has the Skinwalker equipped, the roll decides that one time.
6. The survivors get: 65% of the tasks, 3 seconds after a hit in which neither can hit them again, abilities that take 1.3 times as long. **Guesses, not measured.** All in `Config.Pack`, with sliders in F2 > Balance.
7. The picking pass: **299** is our recommendation, not decided by Brady. Below 2x Odds (399), because it changes which monster you are and not how often. Random stays the default.
8. Paid monsters have a pass each, are never in the normal roll, and get the same budget as the others: one attack, one ability, one passive with a drawback, one thing it can't stand. `Config.Choice.Paid` is empty.

## What exists on the branch
| Part | Where | State |
|---|---|---|
| Rounds with two monsters | `Actors.monsters()`, `Actors.cryptid(near)`, `Actors.far`, and hooks in Combat, Round, Kit (`kit.ease`), Anywhere (fewer tasks, both hear and smell), Charms, Hides, Last, Leave, Purse, Second, Topples, Tally, Bots, Dev, the scenarios | Whole bot rounds on El Silbón's map, no script errors. The other maps not played |
| The same on the screens | `View.cryptid(near)`, Effects, Eyes, Dive, Truck, Warn, Story, Senses (the name of the other monster), People, F2 button "Two monsters" | Loads without errors. Not looked at |
| The item | `Game/Pack`, `Save` field `extra` | 62 checks pass (`tools/pack_test.py`, run in Studio): leaving, no, no answer, small lobby, called-off rounds, two buyers, the same receipt twice, a store that is down, a server that dies |
| Picking, and owning paid monsters | `Game/Choice`, `Save` field `pick` | In the same checks |
| Lobby screens | `Client/Menu`, `Client/Choice`, `Client/Pack`, `Client/Start` | Load without errors. **Not looked at yet** |
| Bot comparison | `RoundBench` `R.pack(...)` | Works |

## Bot rounds
El Silbón's map with its real ground, 27 Dec, one round each, so far too few to say anything:
| Round | Tasks of each kind | Time | Caught for good | Chases | Hits |
|---|---|---|---|---|---|
| 1 against 7 | 5 | 160 s | 0 | 11 | 2 |
| 2 against 6, work 0.65 | 3 | 139 s | 0 | 10 | 2 |

(The five rounds of 26 Dec don't count: that copy had no ground.)

## Next steps, in this order
1. Test copy: `py tools/test_place.py base.rbxlx out.rbxlx donor.rbxlx`. **The base needs the real ground of a map.** Then in Edit, on the folder `Game`: clear the old `Test...` attributes and set `TestCryptid` to the map that is in the copy, or the roll picks one that isn't there and the rounds stop.
2. More bot rounds, on the client: `R.pack("ElSilbon", { { "two 6 w.65", 2, 6, { PackWork = 0.65 } }, { "one 7", 1, 7 }, { "two 6 w1", 2, 6, { PackWork = 1 } }, { "two 4 w.65", 2, 4, { PackWork = 0.65 } } }, 2, 420)`. Goal: two monsters are harder, and still close to a normal round. Then set `Work`, `Spare`, `Wait` and `Least`.
3. Look at the lobby screens, at phone size too, and play once as the second monster.
4. Create the product (299) on the dashboard, put its id into `Config.Pack.Product`, try the purchase in Studio's test mode.
5. Hand over in `MESSAGES.md` to the tasks' Claude, the only one who saves the shared place and publishes. `Config.Pack.Selling` stays false until the product is on sale and the build is in.
6. The picking pass: waits for Brady's price. The plan for the first paid monster: `PAID-MONSTER.md`, a proposal.

## What others do (searched 26 Dec 2026)
- **Two killers exist as modes, not as something to buy:** Forsaken "Double Trouble" (the one with most malice picks a partner in 15 seconds, sources disagree on details), Midnight Horrors (random), Die of Death (the two with most evilness), Retro Survival (each deals half the damage, retrosurvival.fandom.com/wiki/Gamemodes).
- **Dead by Daylight 2v8** gives survivors a lighter game: 8 of 13 generators, cages instead of hooks, protection against camping (deadbydaylight.wiki.gg/wiki/2V8).
- **Being the killer more often:** Survive the Killer 3x chance 799. Forsaken malice 200 and 319. The Bleak 2x 199.
- **Choosing the killer:** Area 51 "Killer Choice" 20 (saktkia51.fandom.com/wiki/Killer_Choice). "Become the monster" passes 249, 280 and 666. A paid killer in Survive the Killer 899.
- **Roblox rules:** a product has to be delivered, and `ProcessReceipt` may only say granted once it is saved (Game/Shop does that). We found no rule about products that change somebody else's round. Picking isn't random, so we read it as no paid random item, but the page doesn't say so in words.
- We found no good source for what players complain about. The fandom pages were read as search summaries, not in full.
