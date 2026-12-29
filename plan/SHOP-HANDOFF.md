# The shop: tested in the game, ready for step 3 (29 Dec 2026, 11:10 ET)
**Tested commit: `45c1c4f6`** on `claude/project-thread-6fky0n`. **Never merge this branch into `main`:** ten older commits carry a private address. Step 3 already has everything up to 431c9e9e; what is left are five files (`Client/Catches`, `Client/KillCam`, `Client/Night`, `Shared/Looks`, `CinemaBuilders/HallSigns`), as a patch that fits `step3` at 3c204019: `cryptids-shop/work/shop-late-for-step3.patch` in the project's shared folder. With it, the shop's files are the same as the tested ones.

**Everything is off sale and stays off sale until Brady publishes** (`Selling` is false). In Studio every item can be bought for nothing until you leave.

## The steps in Edit for the real place, in this order
| Step | Asset |
|---|---|
| Backup of `ReplicatedStorage.Cryptids.Double` in `ServerStorage`, then `Body("Double", asset)` | 74151800100957 |
| `StepTwo` (already in the shared place since version 713) | see `method/builds/step-two.md` |
| `Forge.sort(asset, "PullKit")` | 119167627605937 |
| `HelperKit(asset)` | 104197188084739 |
| Per map: `PullDowns(map)` | none |
| `ShopThings()`, last and once: signs, lights, the plain flashlight, endings, six looks | `CinemaBuilders/ShopIds` |

A builder that is cloned must be **parented in `CinemaBuilders`** before `require`, or it stops at once: it looks for its neighbours. `ShopThings` says for each thing whether it worked.

**Changed on 29 Dec, evening (Brady):** the Skinwalker is quindejason's hairless body again, and the drowned look is made for it (kelp instead of hair). `CinemaBuilders/StepThree` on `phone` and `step3` puts it in, so the first row of the table above no longer counts: don't run `Body("Double", 74151800100957)` after it.

## Seen working, in our own copy with El Silbón's map
- **Shop:** five drawers, small moving previews, prices, large view that turns. All six skins, three odd lights, four painted flashlights, three catch effects. Buying gives it and puts it on at once.
- **Odds menu:** 42.9 % > 48.4 % > 58.4 % with two boosts, and at the limit it says so. **Your monster** without the pass (price, opens after buying) and with it (six moving monsters, picking works).
- **Lobby:** the group's spot says what you get and from how much to how much the odds go; four signs, all readable from where you come in, none behind the menu; chess alone, the house answers.
- **Watching:** late card > Watch > back to the lobby > the eye on the waiting card (click and B) > back, never a black picture.
- **A round as El Silbón** in the scarecrow's skin with Case closed and Burnt to ash; **a round as a survivor** with each of the three odd lights, in your own hand and in other people's.

## What the test turn found, all fixed
Pale colors on everything that glows (22 color pictures uploaded again), torn glass, a floating burnt body, an empty stage for the painted flashlights, signs behind the menu, lights cut off by the picture's lower edge, and a catch effect that its own buyer couldn't see: the camera now stays outside for up to 2.6 s after the kill, any step or click ends it. **Brady's odds were so high because Roblox says the game's maker owns every pass**, so the old 2x pass doubled them. It counts for nobody any more.

## Not tested, please look at it in the six-map rounds
- The other five monsters in a round with their skin, and the camera after their kill with a catch effect.
- Every skin beside the free one from 40, 60 and 100 studs (outline and brightness were measured from the files only).
- Boosts three and four (needs a larger lobby), phone and gamepad, two real people, the real purchase window (nothing is for sale).

## For whoever has the place open
In our copy four texts had broken accents: RADIO TÉCNICO, ESCUELA RURAL Nº 7, EL SILBÓN and Caño Callado on his case in the hall. The scripts are right, so it may be only our copy. Please look at the radio shop's sign once in the shared place.

## Waits for Brady
- Whether the four odds boosts go on sale before the next publish. Nothing goes on sale without his yes. Steps: `plan/ROBUX-PRODUCTS.md`.
