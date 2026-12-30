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

**Whoever has a piece of a pack isn't offered the pack any more** (Brady, 30 Dec 2026, 15:28 ET: *"We can lowk scrap the packs for players that own one btw. Packs can js go away like they did before"*). This replaces the cheaper packs for people who own a part (29 Dec, 20:30 ET). The six products made for them stay off sale for good (`ROBUX-PRODUCTS.md`). Version 786 still shows All six monsters at the full 799 to whoever owns exactly one of them; the version with branch `claude/shop-try-6fky0n` (30 Dec) doesn't.

- **Nobody pays twice:** what is owned isn't offered, what was just paid counts as owned for 25 s until it is written down, and if two devices buy at the same moment, what was paid too much comes back as Evidence (5 for each Robux).

| For Evidence | Items | Price |
|---|---|---|
| Lights | Ranger green 60, Signal red 90, North face 160, Service light 220, Watchman's lantern 300 (three more come with levels 5, 10, 15, 20) | |
| Monster looks | The red one (Yeti), Old grey (Bigfoot), Heart of ice (Wendigo), Postcard red (Krampus), Dry season (El Silbón), Old hide (Skinwalker, new) | 250 each |
| What happens round somebody you caught (new) | Torn pages 350, Moths 450 | |
| A line under your name in the hall (new) | Night shift 40, Believer 80, Field agent 150, Folklorist 250, Still alive 400, Nobody's prey 600 | |

A round pays about 60 to 80 Evidence, so the dearest is eight to ten rounds away.

## The owner sees the hands and the weapon most: that is where a skin has to be strongest
**Brady, 30 Dec 2026, 17:11 ET:** *"make sure if they don't alr that all cosmetic skins have the biggest effect on the weapon cuz that's what the player playing their monster see the most, tho the catch is in third person so it's lowk fine they gets to see it"*. And cosmetics have to show in bot hunts too (branch `hunt-looks`).

In first person the owner sees a copy of their own body, only the arms (`Cinema/Hands`, model `MonsterHands`), and what hangs in the fist. So claws, hands, forearms, El Silbón's sack and Krampus's chain (`Client/Chain`, a thing of its own that no look changes) count more than head, chest and back. What costs the most work today, the heart, the stove, the climber, the eels, is hardly ever seen by its owner in a round.

**How strong it is now.** Only the scarecrow was looked at in first person for this table (30 Dec, 00:15 ET). The rest is read from the colours in `Shared/Looks` and the paint scripts in `art/source/`, so look first, then build.

| Skin | Hands and claws, first person | Weapon | What would make it strong |
|---|---|---|---|
| **Krampus, Postcard red** (Evidence) | a little: colour only | **not at all:** the plain chain | red enamel claws, the chain in gold like the old cards, a little bell on it |
| **Krampus, Coal sack** | a little to strong: cast iron, claws of their own | **not at all:** the plain chain | links that glow from the fist outwards while he throws, soot off the hands, embers when it hits |
| **Yeti, The red one** (Evidence) | a little: colour only | his claws | dark claws, blood red fur that ends in black at the wrist |
| **Bigfoot, Old grey** (Evidence) | a little: colour only | his fists | scars and white hair on the backs of the hands, cracked nails |
| **Wendigo, Heart of ice** (Evidence) | a little: colour only | its claws | claws of clear ice, frost creeping up the forearm at each hit |
| **El Silbón, Dry season** (Evidence) | a little: colour only | the sack: colour at the most | cracked mud on the hands that crumbles at a strike, dust out of the sack at each swing |
| **Skinwalker, Old hide** (Evidence) | a little: colour only | his claws | skin that has split open over the knuckles, loose strips that move |
| **Skinwalker, The drowned one** | a little: wet, pale skin | his claws | an eel that winds round the forearm, a piece of the chain on the wrist, drops at each strike |
| **Bigfoot, The white one** | a little to strong: yellowed hide, black claws | his fists | laces down the forearm with the cold light between them, fog out of the cuffs at the slam |
| **Yeti, Black ice** | strong on paper: arms and claws of ice | his claws | cracks that light up at a hit and freeze over again |
| **Wendigo, Ember heart** | strong on paper: fire in the claws | its claws | the claws flare up at each strike. The flames on its body are left out of its own view on purpose, they hung loose in the air there |
| **El Silbón, The scarecrow** | **strong, seen:** sleeves of straw, fingers of twigs | the sack is his own too | nothing now |

**Order:** the two chains first (not at all), then the six for Evidence and the drowned one, then a look at the four that should be strong. **Show Brady first-person pictures, before and after, same place and same light, for each.** Keep the rule of 28 Dec: no advantage and no disadvantage, so nothing larger, brighter or in front of the view, and what the others see stays as it was measured.

## In the odds menu at the left
- **Four boosts:** 5, 15, 39, 99 Robux ([`MONSTER-ODDS.md`](MONSTER-ODDS.md)). They follow you to every server until you have been the monster; then it starts at 5 again.
- **Pick your monster, 299 Robux (our price), a pass, for good** (Brady, 29 Dec, 04:07 ET: *"on the odds menu area it should have a button liek pick your monster and if you click it it prompts u to buy the gamepass and if u own it u get a menu that lets u pick, but also put it in the Robux shop as a gamepass"*). The six monsters of the draw and Random, which stays free and is what everybody begins with. It changes nothing about how often you are the monster. In the shop it is the first card among the monsters.
- **A second monster: scrapped for now** (Brady, 29 Dec, 04:06 ET: "its rly hard to implement"). Its product stays off sale. All of the code: commit `45f06e13`.

## The group's sign in the lobby
Walk up and click it, or press the key: Roblox's own question. **100 Evidence** (was 50; enough for the first light at once) **and 1.5 times the tickets until you have been the monster, once for each account.** The sign says both, with your real odds before and after.

## To make before the publish that sells them
**Made on 29 Dec, 02:30 ET, all sixteen, off sale, with icons.** Twelve products (six looks, three lights, three endings), three packs, the second monster. Ids, prices and the steps for the publish: [`ROBUX-PRODUCTS.md`](ROBUX-PRODUCTS.md).
