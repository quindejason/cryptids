# Everything sold for Robux: the products on Roblox, and how they go on sale
**bradyf81's Claude (shop and menus), 29 Dec 2026, 02:40 ET.** Brady, 29 Dec, 01:34 ET: *"Make sure the dev products and robux prodcuts are updated too with our current stuff."* This page is the list that counts for ids, prices and on or off sale. What each item is: [`SHOP.md`](SHOP.md), [`MONSTER-ODDS.md`](MONSTER-ODDS.md).

**Check it yourself, no login needed:** `python3 tools/products_check.py` asks Roblox about every id in the code: right product, right game, right price, icon, on or off sale. Last run 29 Dec, 17:50 ET, with `--onsale`: 19 products and the pass on sale at the prices below, every picture approved, only Second monster off, as it should be. It also compares the pictures of the shop's cards (`Art.Sold`) with the ones on Roblox.

**Buying gives the right thing:** `tools/shop_test.py` buys each of the 15 looks, lights, endings and packs by its own id for somebody who has nothing yet: exactly what it says and nothing else. `tools/odds_test.py` does the same for the four boosts.

| Product | Id | Price | Now | Goes on sale |
|---|---|---|---|---|
| Boost Odds 1 | 3754230382 | 5 | **on** | since 29 Dec, 17:50 ET |
| Boost Odds 2 | 3754230713 | 15 | **on** | since 29 Dec, 17:50 ET |
| Boost Odds 3 | 3754230820 | 39 | **on** | since 29 Dec, 17:50 ET |
| Boost Odds 4 | 3754230931 | 99 | **on** | since 29 Dec, 17:50 ET |
| Ember heart (Wendigo) | 3755010920 | 199 | **on** | since 29 Dec, 17:50 ET |
| The white one (Bigfoot) | 3755011598 | 199 | **on** | since 29 Dec, 17:50 ET |
| Coal sack (Krampus) | 3755014520 | 199 | **on** | since 29 Dec, 17:50 ET |
| Black ice (Yeti) | 3755015287 | 199 | **on** | since 29 Dec, 17:50 ET |
| The scarecrow (El Silbón; called Moth-eaten until 29 Dec, never sold) | 3755016000 | 199 | **on** | since 29 Dec, 17:50 ET |
| The drowned one (Skinwalker) | 3755016402 | 199 | **on** | since 29 Dec, 17:50 ET |
| Jar of fireflies | 3755016910 | 149 | **on** | since 29 Dec, 17:50 ET |
| Grave lantern | 3755019746 | 199 | **on** | since 29 Dec, 17:50 ET |
| The specimen | 3755020610 | 249 | **on** | since 29 Dec, 17:50 ET |
| Case closed | 3755021459 | 99 | **on** | since 29 Dec, 17:50 ET |
| Burnt to ash | 3755024586 | 149 | **on** | since 29 Dec, 17:50 ET |
| A flock of crows (in the shop: A murder of crows) | 3755024851 | 199 | **on** | since 29 Dec, 17:50 ET |
| All six monsters | 3755025094 | 799 | **on** | since 29 Dec, 17:50 ET |
| Three odd lights | 3755025433 | 449 | **on** | since 29 Dec, 17:50 ET |
| Every last moment | 3755025683 | 349 | **on** | since 29 Dec, 17:50 ET |
| All six monsters, the other 5 | 3755890409 | 669 | off | once the version with them is live (Brady said yes to the prices, 29 Dec, 23:53 ET). **Unlisted in Item catalog:** outside the game it would be sold to people it isn't for |
| All six monsters, the other 4 | 3755891338 | 535 | off | once the version with them is live (Brady said yes to the prices, 29 Dec, 23:53 ET). **Unlisted in Item catalog:** outside the game it would be sold to people it isn't for |
| All six monsters, the other 3 | 3755891538 | 399 | off | once the version with them is live (Brady said yes to the prices, 29 Dec, 23:53 ET). **Unlisted in Item catalog:** outside the game it would be sold to people it isn't for |
| All six monsters, the other 2 | 3755891869 | 269 | off | once the version with them is live (Brady said yes to the prices, 29 Dec, 23:53 ET). **Unlisted in Item catalog:** outside the game it would be sold to people it isn't for |
| Three odd lights, the other 2 | 3755892119 | 299 | off | once the version with them is live (Brady said yes to the prices, 29 Dec, 23:53 ET). **Unlisted in Item catalog:** outside the game it would be sold to people it isn't for |
| Every last moment, the other 2 | 3755892354 | 235 | off | once the version with them is live (Brady said yes to the prices, 29 Dec, 23:53 ET). **Unlisted in Item catalog:** outside the game it would be sold to people it isn't for |
| Pick your monster (a **pass**) | 2134501775 | 299 (our price) | **on** | since 29 Dec, 17:50 ET |
| Second monster | 3755025911 | 299 | off | not at all for now (Brady, 29 Dec, 04:06 ET) |
| Boost Odds (the old one) | 3752773449 | 29 | off | since 29 Dec, 17:50 ET. No server since version 683 offers it. Never delete it |
| 2x Odds (a pass) | 2133730767 | 399 | off | never again (Brady, 28 Dec) |
| Private server | | 99 a month | **on** | to become free for now (Brady, 30 Dec 2026), not switched yet, see `method/PUBLISHING.md`. Admins of Animatronic Co. get one for free (`Game/Staff`, not live yet) |

**Since version 744 (29 Dec, 22:09 ET) the shop hides whatever belongs to a monster that isn't in `Config.Ready`,** and every pack with such a thing in it. In 744 that was Bigfoot: "The white one" (199), "Old grey" (250 Evidence) and "All six monsters" (799). Since version 749 (29 Dec, about 23:50 ET) he is back in the draw and they are in the shop again.

## Where the game gets its prices
The shop (`Client/Purse`) and the odds menu (`Client/Odds`) ask Roblox for each price (`GetProductInfoAsync`) and offer an item only while it is on sale there. The numbers in `Shared/Looks` (`Robux`) and `Config.Odds.Ladder` (`Price`) are for Studio, for adding up a pack and for what a double purchase pays back, so they have to stay the same as on Roblox. `products_check.py` compares them.

## Switching over (done on 29 Dec 2026, 17:35 to 17:50 ET, version 722)
**All steps below are done but the last half of 8:** nobody of us has opened the live game and read the prices there yet. The price of a pass stands on a page of its own (`passes/<id>/sales`). New products came into Item catalog as "Unlisted" by themselves.

**Brady said yes on 29 Dec 2026, 13:09 ET:** everything goes on sale at the prices above as soon as the version with the shop is live, and the old Boost Odds goes off then. Not before: version 713 has no shop. Steps 3 to 8 are done by the shop Claude; look first that the live version really has the shop.

1. **Before publishing**, in the version that has the shop: `Config.Choice.Selling = true`. The pass stays unseen until it is on sale: the screen asks Roblox and shows neither the row nor the card without a price. Everything else needs no change in the code.
2. **Publish**, and restart old servers.
   - **Then, before anything goes on sale, two new icons** (hairless Skinwalker, 29 Dec): The drowned one (3755016402) gets `art/ui/products/Drowned.png`, All six monsters (3755025094) gets `Cast.png`. Names, texts, prices stay. Both must be through Roblox's check, so upload them first and put these two on sale last.
3. **Creator Dashboard, Monetization, Developer products,** each of the 19 (15 for the shop, 4 boosts): "Item for sale" on, **type the price in** from the table (Roblox keeps none while an item is off sale), managed pricing off, Save.
4. **Passes, Pick your monster:** on sale, 299, managed pricing off, Save.
5. **Old Boost Odds (3752773449): off sale.** Never delete it. It is the only product on sale now (29 Robux), unlisted, and no menu offers it.
6. **Stay off sale:** Second monster and the pass 2x Odds.
7. **Monetization, Shop, Item catalog:** the four boosts to "Unlisted", because outside the game nobody sees what they do to the odds. Looks, lights and endings may be listed. An item shows up there only once it is on sale.
8. `python3 tools/products_check.py --onsale` (the second monster may be the only one that isn't). Then join the live game anew and look at the shop, the odds menu and "Pick your monster": every price there. Prices are asked for once, when somebody joins, so whoever was in before has to rejoin.

An item that hasn't been seen working stays off sale; the shop then leaves it out by itself. A pack stays off with it. The five looks besides the scarecrow haven't been worn in a round yet (29 Dec, 11:10 ET).

## Names, texts and icons
- Name and one or two plain sentences on each: what it is, that it changes only the look, that it is kept. No blood and nobody dying in them, Roblox reads these texts. That's why the crows are a flock there.
- Icons: [`art/ui/products/`](../art/ui/products/README.md), real renders of the models.
- The boosts and the second monster show the same pictures in the odds menu (`Shared/Art`, `Art.Shop`).
- **How the icons got there (for the next one):** the form takes a file, and Roblox shows it whole, so it has to be square. The dashboard page freezes for a minute now and then after Save. Look at the list before saving again, or the product is there twice.
