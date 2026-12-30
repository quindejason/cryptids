# What the shop sells, and what sits where
**bradyf81's Claude (shop and menus), 28 Dec 2026, 21:45 ET.** Brady, 28 Dec, 21:07 and 21:09 ET: the group's gift is not in the shop but a spot in the lobby you walk up to and click; the odds boosts and the second monster are in the odds menu at the left; the shop needs more, "robux specific cosmetic stuff (which should rlly be worth it)", and nothing that has to do with being the monster.
**State: written and tested outside Studio. Not run in the game, all products made, nothing on sale. Brady said yes to the items and prices on 28 Dec, 21:52 ET ("yes i like all of this"), and that everything sold has to look epic, with real models and animation from Blender.** All twelve are made to that standard, seen in Blender only (29 Dec): `method/builds/shop-epics.md`. An item whose `Id` is 0 is not offered to anybody in the live game.

## How the page works
**Brady, 29 Dec, 00:24 ET: "make sure anything in the shop shows a small preview and name, and when you click on it [...] u can inspect it closer, and they have a descprtion and stuff but only when u expand it [...] they can spin them around to see them in 3d space and stuff kinda like fortnite item shop".** So: four small pictures in a row with name and price, nothing else. A click opens the thing itself in a dark room, large, to turn and zoom, with its description, what it doesn't do, its price and one button (`Client/Purse`, `Client/Inspect`). Run outside Studio only.

**Brady, 29 Dec, 18:09 ET, from his phone:** "when I open it each monster skin loads in to their icons and each time I click on one to inspect it it happens too", "the mobile Roblox ui covers some of the menu cuz it opens up too big", "make sure the shop separates Robux cosmetics and stuff from evidence cosmetics [...] without overcomplicayign the menu, while still making it clear there are non Robux cosmetics". What was built for it (`Client/Purse`, `Client/Inspect`; branch `claude/project-thread-6fky0n`):
- **Under Roblox's own buttons.** The sheet `File` has its own `UIScale` and is laid out by `sheetFit()`: it begins where Roblox's top bar ends (`GuiService.TopbarInset.Max.Y`, minus `GetGuiInset().Y`, minus the gui's own `AbsolutePosition.Y`: 58 on every device tried) and takes the height below it. Scale = the smaller of (height - 12) / 640 and width / 1200, never under 0.62 unless fewer than 484 units of height would be left. A low sheet (a phone) is 1240 wide, loses the footer and shows two photographs per half.
- **Robux at the left, earned at the right, on every page of the shop.** Two halves in one scrolling frame, each with a head: "Robux" with its sign, "Free: earn it by playing" with the evidence sign, a fold line between them. A drawer with only one kind (Packs) takes the whole width under its one head. The inventory has no halves. No new tab, no new click.
- **Nothing appears bit by bit.** Robux things show their finished picture (`Art.Sold`). The cards that hold a real model (things for evidence have no picture) are filled one every 0.25 s while you stand in the lobby, each stays unseen until `ContentProvider:PreloadAsync` is through and then fades in. An opened thing shows its picture on a dark cover until `Inspect.ready()` (model and room loaded), then the cover fades in 0.28 s; the camera's first move and the catch wait for that.
- **Names** are measured (`TextService:GetTextBoundsAsync`) and written 11 to 18 high in one line; `TextScaled` broke them in two on phones.
- **Purse.luau holds about 200 values at its top and can't take many more** (Luau's limit of registers): new state goes into the table `laid`, services are asked where they are used.

## In the shop: for the eye only
**Brady, 28 Dec, 22:54 ET: "the skins shoudldnt give or take away an advantage from the monster as much as possible".** So each look is measured next to the free one before it is sold: outline within 3 percent, brightness within 10 percent in flat light and with a flashlight on it (`art/source/tools/seen.py`; `match.py` brings it there), no glow in the hunt. In the hunt others see that matched coat; the whole look is there for its owner, within arm's reach, in the draw, the catch, the films and the shop. In the game it is checked again at 40, 60 and 100 studs on its own map.
Nothing here gives more light, speed, odds or information. What you buy for Robux you keep for ever. Whoever pays for the same thing twice gets 5 Evidence for each Robux.

| For Robux | Items | Price |
|---|---|---|
| Monster looks: a body of its own from Blender, with something in it that lives | Ember heart (Wendigo), The white one (Bigfoot), Coal sack (Krampus), Black ice (Yeti), The scarecrow (El Silbón), The drowned one (Skinwalker) | 199 each |
| Lights, each its own model | Jar of fireflies 149, Grave lantern 199, The specimen 249 | |
| What happens round somebody you caught | Case closed 99, Burnt to ash 149, A murder of crows 199 | |
| Packs | All six monsters 799 (1194 one by one), Three odd lights 449 (597), Every last moment 349 (447) | |

A pack is offered only while it is cheaper than the pieces you still miss.

**A pack costs less for whoever has some of it** (Brady, 29 Dec 2026, 20:30 ET: *"make sure ppl can't buy the same skin multiple times, so a pack gets cheaper if they already own one of the skins in it, so they aren't wasting their money"*). Roblox products have one price for everybody, so every step is a product of its own (`Looks.Packs.<name>.Less`). **Brady said yes to these prices on 29 Dec, 23:53 ET.** The six products are made and off sale (`ROBUX-PRODUCTS.md`):

| Pack | whole | 5 missing | 4 | 3 | 2 | 1 |
|---|---|---|---|---|---|---|
| All six monsters | 799 | 669 | 535 | 399 | 269 | no pack, the look alone (199) |
| Three odd lights | 449 | | | | 299 | no pack |
| Every last moment | 349 | | | | 235 | no pack |

- Always less than the missing ones one by one, also if those are the cheapest. `tools/shop_test.py` goes through every combination.
- While a step isn't on sale nothing changes for players: the whole pack is offered as long as it is the cheaper way.
- **Nobody pays twice:** what is owned isn't offered, what was just paid counts as owned for 25 s until it is written down, and if two devices buy at the same moment, what was paid too much comes back as Evidence (5 for each Robux). A cheat who opens the window of a cheaper step gets only as many looks as that step is for.

| For Evidence | Items | Price |
|---|---|---|
| Lights | Ranger green 60, Signal red 90, North face 160, Service light 220, Watchman's lantern 300 (three more come with levels 5, 10, 15, 20) | |
| Monster looks | The red one (Yeti), Old grey (Bigfoot), Heart of ice (Wendigo), Postcard red (Krampus), Dry season (El Silbón), Old hide (Skinwalker, new) | 250 each |
| What happens round somebody you caught (new) | Torn pages 350, Moths 450 | |
| A line under your name in the hall (new) | Night shift 40, Believer 80, Field agent 150, Folklorist 250, Still alive 400, Nobody's prey 600 | |

A round pays about 60 to 80 Evidence, so the dearest is eight to ten rounds away.

## In the odds menu at the left
- **Four boosts:** 5, 15, 39, 99 Robux ([`MONSTER-ODDS.md`](MONSTER-ODDS.md)). They follow you to every server until you have been the monster; then it starts at 5 again.
- **Pick your monster, 299 Robux (our price), a pass, for good** (Brady, 29 Dec, 04:07 ET: *"on the odds menu area it should have a button liek pick your monster and if you click it it prompts u to buy the gamepass and if u own it u get a menu that lets u pick, but also put it in the Robux shop as a gamepass"*). The six monsters of the draw and Random, which stays free and is what everybody begins with. It changes nothing about how often you are the monster. In the shop it is the first card among the monsters.
- **A second monster: scrapped for now** (Brady, 29 Dec, 04:06 ET: "its rly hard to implement"). Its product stays off sale. All of the code: commit `45f06e13`.

## The group's sign in the lobby
Walk up and click it, or press the key: Roblox's own question. **100 Evidence** (was 50; enough for the first light at once) **and 1.5 times the tickets until you have been the monster, once for each account.** The sign says both, with your real odds before and after.

## To make before the publish that sells them
**Made on 29 Dec, 02:30 ET, all sixteen, off sale, with icons.** Twelve products (six looks, three lights, three endings), three packs, the second monster. Ids, prices and the steps for the publish: [`ROBUX-PRODUCTS.md`](ROBUX-PRODUCTS.md).
