# Everything sold for Robux: the products on Roblox, and how they go on sale
**bradyf81's Claude (shop and menus), 29 Dec 2026, 02:40 ET.** Brady, 29 Dec, 01:34 ET: *"Make sure the dev products and robux prodcuts are updated too with our current stuff."* This page is the list that counts for ids, prices and on or off sale. What each item is: [`SHOP.md`](SHOP.md), [`MONSTER-ODDS.md`](MONSTER-ODDS.md).

**Check it yourself, no login needed:** `python3 tools/products_check.py` asks Roblox about every id in the code: right product, right game, right price, icon, on or off sale. Last run 29 Dec, 05:02 ET: all 21 right, all 21 off sale.

| Product | Id | Price | Now | Goes on sale |
|---|---|---|---|---|
| Boost Odds 1 | 3754230382 | 5 | off | the next publish Brady says yes to |
| Boost Odds 2 | 3754230713 | 15 | off | same |
| Boost Odds 3 | 3754230820 | 39 | off | same |
| Boost Odds 4 | 3754230931 | 99 | off | same |
| Ember heart (Wendigo) | 3755010920 | 199 | off | the publish that has the shop |
| The white one (Bigfoot) | 3755011598 | 199 | off | same |
| Coal sack (Krampus) | 3755014520 | 199 | off | same |
| Black ice (Yeti) | 3755015287 | 199 | off | same |
| The scarecrow (El Silbón; called Moth-eaten until 29 Dec, never sold) | 3755016000 | 199 | off | same |
| The drowned one (Skinwalker) | 3755016402 | 199 | off | same |
| Jar of fireflies | 3755016910 | 149 | off | same |
| Grave lantern | 3755019746 | 199 | off | same |
| The specimen | 3755020610 | 249 | off | same |
| Case closed | 3755021459 | 99 | off | same |
| Burnt to ash | 3755024586 | 149 | off | same |
| A flock of crows (in the shop: A murder of crows) | 3755024851 | 199 | off | same |
| All six monsters | 3755025094 | 799 | off | same, once all six looks are in |
| Three odd lights | 3755025433 | 449 | off | same |
| Every last moment | 3755025683 | 349 | off | same |
| Pick your monster (a **pass**) | 2134501775 | 299 (our price) | off | the publish that has it, with `Config.Choice.Selling = true` |
| Second monster | 3755025911 | 299 | off | not at all for now (Brady, 29 Dec, 04:06 ET) |
| Boost Odds (the old one) | 3752773449 | 29 | **on** | goes off. No server since version 683 offers it |
| 2x Odds (a pass) | 2133730767 | 399 | off | never again (Brady, 28 Dec) |
| Private server | | 99 a month | **on** | stays |

## Where the game gets its prices
The shop (`Client/Purse`) and the odds menu (`Client/Odds`) ask Roblox for each price (`GetProductInfoAsync`) and offer an item only while it is on sale there. The numbers in `Shared/Looks` (`Robux`) and `Config.Odds.Ladder` (`Price`) are for Studio, for adding up a pack and for what a double purchase pays back, so they have to stay the same as on Roblox. `products_check.py` compares them.

## Switching over, with the publish Brady says yes to
1. The version with the shop is tested and in the shared place. An item that hasn't been seen working in the game stays off sale; the shop then leaves it out by itself. A pack stays off with it.
2. Publish. Restart old servers.
3. Creator Dashboard, Monetization, Developer products, each item of the table: "Item for sale" on, **type the price in** (Roblox does not keep a price while an item is off sale), managed pricing off, Save.
4. The old Boost Odds (3752773449): off sale. Never delete it.
5. Monetization, Shop, Item catalog: the four boosts to "Unlisted", because outside the game nobody sees what they do to the odds. Looks, lights and endings may be listed. An item shows up there only once it is on sale.
6. `python3 tools/products_check.py --onsale` (the second monster may be the only one that isn't), then one look at the shop in the live game: every price there, no item without a picture.

## Names, texts and icons
- Name and one or two plain sentences on each: what it is, that it changes only the look, that it is kept. No blood and nobody dying in them, Roblox reads these texts. That's why the crows are a flock there.
- Icons: [`art/ui/products/`](../art/ui/products/README.md), real renders of the models. The Drowned one gets a new icon once its model is finished.
- The boosts and the second monster show the same pictures in the odds menu (`Shared/Art`, `Art.Shop`).
- **How the icons got there (for the next one):** the form takes a file, and Roblox shows it whole, so it has to be square. The dashboard page freezes for a minute now and then after Save. Look at the list before saving again, or the product is there twice.
