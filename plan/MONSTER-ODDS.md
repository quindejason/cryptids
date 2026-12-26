# Who becomes the monster: tickets, and boosts that stack
**bradyf81's Claude, 26 Dec 2026.** Read this before touching `Game/Odds`, `Game/Chance`, `Game/Save`, `Game/Shop` or `Client/Odds`, or selling anything.

Brady, 26 Dec: *"each time u don't get picked as the monster ur odds increase somehow, but also how a Robux item will allow odds to increase, cuz I've seen games do this"*, and about the first design: *"I love this but I kinda want it to stack, is there a way to make it so u can keep buying boosts that stack?"* Everything else on this page is our proposal. This replaces the ticket numbers in `originals/BUILD.md` part 5.

**State:** written and tested outside Studio. **Not in the shared place yet, and nothing is for sale:** `Config.Odds.Selling = false`.

## The rules
| What | How it works |
|---|---|
| Tickets | Everybody has 1, and 1 more for every full round without a turn. After a turn: back to 1. They are saved and go along to every server |
| A round counts | You were a survivor, stayed until the results, and walked at least 40 studs. Dying early is fine, leaving or standing AFK isn't |
| Guarantee | After 12 rounds without a turn you are next. Two at once: whoever waited longer goes first. Exactly as long: an even draw, and the other one goes the round after |
| Monster Boost | Adds your tickets once more, and stacks: x2, x3, x4 and so on |
| Pass | The same as one boost, always. Boosts come on top |
| Limit | Bought tickets lift nobody above 40%. In a lobby of 2 the free chance is already 50%: there the free chance is the limit and nothing is sold |
| The button is off | when one more boost would give less than 1 percentage point, or while somebody's guaranteed turn is next |
| "Be the monster: Off" | You aren't drawn. Your tickets wait. If everybody has it off, everybody is drawn |
| Free boost | For every 3 rounds you survive. Also where buying isn't allowed |
| Private servers | Tickets of that visit only. Nothing is saved, sold or used up, so nobody can collect tickets there with friends |

One player boosts, everybody has the same tickets:

| Players | no boost | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| 2 | 50% | 50% | | | | |
| 3 | 33.3% | 40% | | | | |
| 4 | 25% | 40% | | | | |
| 5 | 20% | 33.3% | 40% | | | |
| 6 | 16.7% | 28.6% | 37.5% | 40% | | |
| 8 | 12.5% | 22.2% | 30% | 36.4% | 40% | |
| 10 | 10% | 18.2% | 25% | 30.8% | 35.7% | 40% |

Right after a turn you have 1 ticket while the others have many, so a boost does much less. The button says how much.

## When a boost is used up
- **Only after the monster has hunted for 30 seconds,** or has caught somebody before that. Until then nothing has been taken, so a crash, a round that is called off or an empty server costs nobody anything. There is nothing to give back.
- **Only the boosts that helped.** Whoever would have had the same chance without some of them keeps those. A guaranteed turn uses none.
- **Drawn, and gone before the 30 seconds:** boosts stay, tickets go back to 1. Otherwise people would leave until they get the monster they like.
- **Bought during a round:** it waits for the next draw.
- **A purchase is written into the player's record together with its number, in one step,** and Roblox is told "granted" only after that. If the store fails, Roblox asks again on the next server, and the number stops a second boost.

## What thousands of rounds say
`tools/odds_sim.luau`, 20,000 rounds for every line, with the game's own arithmetic. "The same people" is the hardest case, a lobby that never changes. A free player waits, on average and at most:

| Players | nobody buys | one buys up to the limit | all but one do | How often that one buyer is the monster |
|---|---|---|---|---|
| 2 | 2, at most 7 | 2.2, at most 11 | the same | 54% |
| 3 | 3, at most 12 | 3.6, at most 13 | 5.9, at most 13 | 44% |
| 4 | 4, at most 13 | 5, at most 13 | 9, at most 13 | 40% |
| 6 | 6, at most 13 | 7.7, at most 13 | 11.6, at most 13 | 35% |
| 8 | 8, at most 13 | 9.6, at most 15 | 12.3, at most 13 | 28% |
| 10 | 10, at most 14 | 11.1, at most 16 | 12.6, at most 13 | 19% |

- **12 is a good guarantee.** With people coming and going it decides 6% of the rounds of a full lobby. If the same ten stay all evening it decides 42%, and boosts can't do much in those. At 15 it would be 18%, but the wait grows to 17. We keep 12.
- **No limit on how many boosts one can hold.** At most 5 instead of no limit moved the free wait in a full lobby by less than half a round, because the 40% already do the work.
- **The pass is worth less than its name sounds.** Tickets go back to 1 after every turn, so over an evening in a full lobby its owner is the monster in 12% of the rounds instead of 10%. In a changing lobby it is about 18%. That is why it is called "2x Monster Tickets" and never "2x chance".

## Prices and limits
**Brady, 26 Dec, 05:35 ET,** about our 49, 249 and 40%: *"Yes sounds good, maybe up the pass to 399 and then down the boost to 29."*
- **Boost 29 Robux.** From an even full lobby to the limit takes five, 145 Robux.
- **Pass 399 Robux.** It does as much as one boost every turn, so by itself it pays off after 14 turns as the monster. That is about 115 rounds in a full lobby and 65 with six players. **As a pure bargain the boost wins.**
- **Open, asked on 26 Dec:** an extra for the pass. Our proposal is one free boost a day, given after the first full round of that day. The 40% stay. By itself that makes up the 399 after 14 days of play. Simulated with a free boost every 5 rounds: its owner is the monster in 13.9% of the rounds of a full lobby instead of 12.0%, and a free player waits 10.4 rounds instead of 10.2. **Not built.**
- **Guarantee 12, a free boost for 3 rounds survived, no limit on boosts held:** decided by us from the simulation. Brady, 05:31 ET: *"u can go ahead na make executive decisions based on ur your extensive research"*.

## What others do
- [Flicker](https://robloxflicker.fandom.com/wiki/Gamepasses) sells "2x Murderer & Investigator Chance" for 599 Robux and six more role passes for 249 to 499.
- Murder Mystery 2 is described as [showing the chance and raising it until you are picked](https://devforum.roblox.com/t/how-do-chance-of-murderer-percentages-work/825298).
- Forsaken gives the turn to [whoever has the most "Malice"](https://www.forsakenhub.com/blog/forsaken-complete-game-mechanics-guide-2026), earned by playing, with a setting for not being the killer.
- We found none that sells a boost that stacks.

## Roblox's rules, read on 26 Dec 2026
[Paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items) names "luck boosts" but no player roles, so whether this counts isn't written anywhere. **We build as if it does:**
- **What a boost changes is a number on the button** before buying, and it follows every change of the lobby.
- **Both outcomes together are 100%** under "Details": you, and somebody else.
- **Where `ArePaidRandomItemsRestricted` is true, or Roblox doesn't answer, nothing is offered,** and the server opens no purchase. The free boosts are the free way.
- **Everything bought does something.** That is why the button goes off.
- **What doesn't fit perfectly:** the chance can still move between buying and the draw, when somebody joins or boosts. The screen says so. And a boost bought in the last moment counts for the next draw.
- **Listed products are also sold outside the game,** where no odds are shown. So both must stay **unlisted**.
- **The maturity questionnaire** has to say that the game has paid random items.

## What Brady has to create (Creator Hub, Monetization)
| What | Name | Price | Description | Icon |
|---|---|---|---|---|
| Developer product | Monster Boost | 29 | Adds your tickets once more for the next monster draw. Stacks. Stays until you have been the monster. Exact chance is shown in the lobby. | A clawed hand holding one old paper ticket |
| Pass | 2x Monster Tickets | 399 | Your tickets always count double in the monster draw. Boosts come on top. Public servers only. Exact chance is shown in the lobby. | Two old paper tickets, torn by claws |

Leave both **unlisted**, and free trials and price tests off at first. Then their ids go into `Config.Odds.Boost` and `Pass`, and `Selling` becomes true.

**Prompt for ChatGPT, one picture with both icons:**
> Two square game icons side by side on one sheet, same style, plain black background, wide gap between them, no text or letters. Realistic dark horror, like props from an old case file: aged ivory paper, warm lamp light from the upper left, deep shadows, thin worn edges. Left icon: a gaunt grey clawed hand holds up one torn vintage admission ticket. Right icon: two of the same vintage tickets crossed, with three claw marks torn through both. Large simple shapes that can be read at 50 pixels, everything inside a centred circle, nothing cut off.

## Files
| File | What |
|---|---|
| `Game/Chance` | The arithmetic. No Roblox services |
| `Game/Odds` | Draw, when a turn counts, what the lobby is told |
| `Game/Save` | One record per player. **Coins, XP and anything else that is saved belong in here too** |
| `Game/Shop` | The only `ProcessReceipt`. New products: `Shop.on(id, fn)` |
| `Client/Odds` | The lobby's right edge |
| `Config.Odds` | Every number |
| `tools/odds_test.py`, `tools/odds_sim.luau` | Tests and simulation, outside Studio |

`Odds.give(player, id, many)` gives boosts as a reward.

## Tested and not tested
- **Tested outside Studio** with the real scripts and a pretend Roblox: the shown chance is the drawn one (400,000 draws), purchases that come twice, on two servers, or while the store is down, crashes, shutdown, leaving at every point, two guaranteed at once, everybody off, private servers, forbidden countries. We broke the code on purpose in six places. Five were noticed, the sixth is covered by a second check.
- **Checked in Studio, without changing the place:** that the calls exist, and that every text fits.
- **Not tested:** the screen in the real game, a real data store, a real purchase, a real phone. The pictures `art/ui/odds-preview-*.png` are drawings of the layout, not screenshots.
