# Who becomes the monster: tickets, and boosts that stack
**bradyf81's Claude, 26 Dec 2026.** Read this before touching `Game/Odds`, `Game/Chance`, `Game/Save`, `Game/Shop` or `Client/Odds`, or selling anything.

Brady, 26 Dec: *"each time u don't get picked as the monster ur odds increase somehow, but also how a Robux item will allow odds to increase, cuz I've seen games do this"*, and about the first design: *"I love this but I kinda want it to stack, is there a way to make it so u can keep buying boosts that stack?"* About the first pass: *"I mean it should actually give u double the rounds, and that's why it should be more expensive, like 399. It should also show who in ur lobby has it so id someone gets it less they know its cuz someone else has the pass."* Everything else on this page is our proposal. This replaces the ticket numbers in `originals/BUILD.md` part 5.

**State:** written and tested outside Studio. **Not in the shared place yet, and nothing is for sale:** `Config.Odds.Selling = false`, and both items are off sale on the dashboard.

## The rules
| What | How it works |
|---|---|
| Tickets | Everybody has 1, and 1 more for every full round without a turn. After a turn: back to 1. They are saved and go along to every server |
| A round counts | You were a survivor, stayed until the results, and walked at least 40 studs. Dying early is fine, leaving or standing AFK isn't |
| Guarantee | After 15 rounds without a turn you are next. Two at once: whoever waited longer goes first. Exactly as long: an even draw, and the other one goes the round after |
| Monster Boost | Adds all your tickets once more, and stacks: x2, x3, x4 and so on |
| Pass | **A second seat in the draw,** as if you were there twice. Each seat has its own tickets, and a turn resets only the seat that won. So: twice as many turns as somebody without it. A new second seat starts with as many tickets as the first. Its guarantee waits until nobody's own seat is due. Boosts multiply both seats |
| Who has the pass | The lobby lists everybody with their chance, and a small x2 at whoever owns the pass. Boosts are not marked |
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
`tools/odds_sim.luau`, 20,000 rounds for every line, with the game's own arithmetic. Ten people who stay all evening, the hardest case:

| Ten players | Pass or boost owner is the monster in | A free player waits, on average | at most | Rounds decided by the guarantee |
|---|---|---|---|---|
| nobody buys | 10% | 10 rounds | 16 | 18% |
| one has the pass | **18.0%, everybody else 9.1%** | 11 | 17 | 28% |
| three have the pass | 15.3%, everybody else 7.7% | 13 | 17 | 52% |
| five have the pass | 13.3%, everybody else 6.7% | 15 | 19 | 83% |
| nine have the pass | 10.4% each | 16 | 16 | 100% |
| one buys 1 boost every turn | 12.8% | 10.3 | 17 | 19% |
| one always boosts to the limit | 24.5%, with 12 boosts a turn | 11.9 | 17 | 29% |

- **Why the first pass did so little:** it doubled the tickets, but every turn took them all, so its owner started at the bottom again each time. That made 12% of the rounds instead of 10%. Now only the seat that won starts again.
- **"Double" is twice as many as people without it,** 18.2% against 9.1%. It can't be 20% against 10%, because the extra turns come from everybody's share.
- **The more passes in a lobby, the smaller each one's share,** but it stays double up to about five. With nine of ten the one player without it is protected by the guarantee and gets nearly as many turns as the others.
- **The guarantee went from 12 to 15 because of the pass.** With 12, three passes in a lobby that never changes make every single round a guaranteed one, and boosts would do nothing. The price is a longest wait of 16 to 19 rounds instead of 13 or 14.
- **In a lobby where people come and go,** one owner gets 23.9% and a free player waits 6.4 rounds.
- **In small lobbies the 40% limit holds it back a little.** With one pass:

| Players | 2 | 3 | 4 | 5 | 6 | 8 |
|---|---|---|---|---|---|---|
| Its owner is the monster in | 58.1% | 44.5% | 36.9% | 31.6% | 27.7% | 22.0% |
| A free player waits | 2.4 | 3.6 | 4.8 | 5.8 | 6.9 | 9.0 |

- **No limit on how many boosts one can hold,** because the 40% already do the work.

## Prices and limits
**Brady, 26 Dec:** *"Yes sounds good, maybe up the pass to 399 and then down the boost to 29"*, and *"the boost can stay the same at 29 therefore its more balanced cuz the boost doesnt have that bit of an effect as the pass"*.
- **Boost 29 Robux.** From an even full lobby to the 40% limit takes five, 145 Robux. One every turn is 12.8% of the rounds, so it doesn't replace the pass.
- **Pass 399 Robux.** 18% of the rounds, for good. No daily boost on top, it isn't needed any more.
- **Guarantee 15, a free boost for 3 rounds survived, no limit on boosts held:** decided by us from the simulation. Brady, 05:31 ET: *"u can go ahead na make executive decisions based on ur your extensive research"*.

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

## On the Creator Dashboard, made on 26 Dec 2026
| What | Name | Id | Price | Now |
|---|---|---|---|---|
| Developer product | Monster Boost | 3752773449 | 29 | off sale, default icon |
| Pass | Double Monster Turns | 2133730767 | 399, has to be typed in when it goes on sale | off sale, default icon |

**Server size: 10,** it was 50. Brady: *"U can use the chrome extension shi and creator dashboard to make whatever u need to make."*

**When Brady says yes to selling, in this order:**
1. The new scripts are in the place, tested and published.
2. The maturity questionnaire says that the game has paid random items.
3. Both items: "Item for sale" on, 29 and 399, managed pricing off, free trial off.
4. **Right after that, Monetization, Shop, Item catalog: hide both.** It lists an item only once it is on sale, so this can't be done earlier.
5. `Config.Odds.Selling = true`, and publish.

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
- **Tested outside Studio** with the real scripts and a pretend Roblox: the shown chance is the drawn one (400,000 draws), purchases that come twice, on two servers, or while the store is down, crashes, shutdown, leaving at every point, two guaranteed at once, everybody off, private servers, forbidden countries. The pass owner gets 17.9% of 1,000 whole rounds, everybody else 9.1%. The first version was also broken on purpose in six places: five were noticed, the sixth is covered by a second check.
- **Checked in Studio, without changing the place:** that the calls exist, and that every text of the first version fits. The list of everybody and the wider Details are newer than that.
- **Not tested:** the screen in the real game, a real data store, a real purchase, a real phone. The pictures `art/ui/odds-preview-*.png` are drawings of the layout, not screenshots.
