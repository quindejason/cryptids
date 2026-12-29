# Who becomes the monster: tickets, and boosts that stack
> **Newer, 28 Dec 2026, 21:45 ET: what is sold where, with prices, is in [`SHOP.md`](SHOP.md).** The boosts and the second monster sit in the odds menu at the left. The group's 1.5x is no longer for as long as you are a member: it is one gift for each account and ends when you have been the monster (field `group` in the save). Boosts and that gift are read again 12 seconds after joining, so nothing is lost when the old server saves late.

> **Replaced by Brady on 28 Dec 2026, section 9 of [the playtest rules](PLAYTEST-RULES-2026-12-28.md):** four boosts bought in order that stack, 5 R$ = tickets x1.25, 15 = x1.5, 39 = x2, 99 = x2, all reset when you become the monster, and the change in your odds is shown before buying. The 2x Odds pass goes off sale, owners keep it. Prices, the pass and the single 29 boost below are history. Free tickets and the guarantee stand.

**bradyf81's Claude, 26 Dec 2026.** Read this before touching `Game/Odds`, `Game/Chance`, `Game/Save`, `Game/Shop` or `Client/Odds`, or selling anything.

> ## The ladder (Brady, 28 Dec 2026). Where anything below differs, this part counts.
> Brady: *"The first odds boost should cost 5 robux ... the next one is 15 robux and it 1.5x ur tickets again, and the next one is 39 robux and it doubles your tickets, and the last one is 99 robux and it doubles ur tickets again ... as they stack, and onc eu become the monster it all resets. Also make it so u can see how much a boost will change ur odds. also i changed my mind the 5 robux boost should do 1.25x tickets."*
>
> **State:** built and tested outside Studio, in `scripts/`. **Not in the shared place, not live, nothing of it on sale.** The live game still sells the old Boost Odds (29).
>
> | Boost | Robux | Tickets | All so far | Product | Offered only if it adds at least |
> |---|---|---|---|---|---|
> | 1 | 5 | x1.25 | x1.25 | 3754230382 | 1 point |
> | 2 | 15 | x1.5 | x1.875 | 3754230713 | 2 points |
> | 3 | 39 | x2 | x3.75 | 3754230820 | 4 points |
> | 4 | 99 | x2 | x7.5 | 3754230931 | 5 points |
>
> **What the button shows:** "Boost Odds 2/4" and the real chance in this lobby, now and after, for example `15.2% > 21.1%`. Below it "Stacks until you are the monster". If a step isn't offered, it says why.
>
> **One player buys, everybody has the same tickets** (a dash: not offered):
>
> | Players | free | 1 | 2 | 3 | 4 |
> |---|---|---|---|---|---|
> | 3 | 33.3% | 38.5% | 48.4% | 60% | - |
> | 4 | 25% | 29.4% | 38.5% | 55.6% | - |
> | 5 | 20% | 23.8% | 31.9% | 48.4% | 60% |
> | 6 | 16.7% | 20% | 27.3% | 42.9% | 60% |
> | 8 | 12.5% | 15.2% | 21.1% | 34.9% | 51.7% |
>
> **Tickets stay on the server (Brady, 29 Dec 2026, 01:30 ET: *"make sure tickets reset to 1 when u leave a server and join a new one, but fi u paid for boosts those stay like i specified earlier"*).** A new server starts everybody at 1 ticket. Until version 683 the missed rounds were saved and came along. Now `Game/Odds` keeps them in memory only (`waited`); whoever loses the connection and comes back to the same server still has them. Bought boosts and the group's bonus are saved and come along as before. The sure turn after 15 missed rounds counts on one server too.
>
> **Our decisions, Brady hasn't signed them off one by one:**
> - **The limit goes from 40% to 60%.** With 40% the 99 Robux step would do next to nothing in most lobbies.
> - **Boosts belong to the player, not to the lobby.** They go along to every server until their owner has been the monster. In a bigger lobby the same boosts are a smaller chance, in a smaller one a bigger chance, 60% at most. The number on the screen is always the one for this lobby.
> - **"Reset" is a turn that really happened:** 30 seconds of hunting, or somebody caught. A crash or a round that is called off takes nothing. Leaving after the draw takes nothing either.
> - **Bought after the draw:** kept for the next draw as one boost of the old kind (x2).
> - **Three rounds survived** give the first boost for free, if you hold none.
> - **Old boosts** that somebody still holds keep working (each adds all tickets once more), and a late purchase of the old product still counts.
> - **Private servers** neither sell nor use boosts.
>
> **The group's bonus** (Brady, 28 Dec, 14:03 ET: *"if u join the group u get an odds of being the monster boost, and it 1.5x ur tickets and it says under the rewards that ur odds go from this to that"*). Members of the game's group have 1.5 times the tickets, for as long as they are in it. Free, never used up, multiplied with the boosts, under the same 60%. In the lobby it stands below the boost: "Join the group, 1.5x tickets while you are in it, 12.5% > 17.6%". Whoever is a member reads "Group reward, 1.5x tickets, yours" and the same two numbers: without the group and with it. If the limit already holds them: "Your chance is already as high as it goes in this lobby".
>
> One member, everybody else is none and has the same tickets. Without the group > with it (a star: the next boost isn't offered any more):
>
> | Players | no boost | 1 | 2 | 3 | 4 |
> |---|---|---|---|---|---|
> | 3 | 33.3 > 42.9 | 38.5 > 48.4 | 48.4 > 58.4* | 60 > 60 | |
> | 4 | 25 > 33.3 | 29.4 > 38.5 | 38.5 > 48.4 | 55.6 > 60* | |
> | 5 | 20 > 27.3 | 23.8 > 31.9 | 31.9 > 41.3 | 48.4 > 58.4* | |
> | 6 | 16.7 > 23.1 | 20 > 27.3 | 27.3 > 36 | 42.9 > 52.9 | 60 > 60 |
> | 8 | 12.5 > 17.6 | 15.2 > 21.1 | 21.1 > 28.7 | 34.9 > 44.6 | 51.7 > 60 |
>
> - **If everybody in a lobby is a member, all are even again.** That is fine here, it is free and nobody paid for it.
> - **The server asks Roblox who is a member,** when somebody comes in, every 60 seconds, and at once after they join in Roblox's own window (`PromptJoinAsync`), so nobody has to come back in. `GetGroupsAsync`, because `IsInGroupAsync` remembers its answer for a minute. Whoever leaves the group loses the bonus.
> - **Roblox's rules:** we found no rule against a reward in the game for joining a group, and Roblox has the join window for it. What is forbidden is Robux or things worth money as a prize. Roblox's own post advises against big rewards, because people can join and leave again: ours ends when they leave. ([window](https://devforum.roblox.com/t/prompt-players-to-join-communities-from-in-experience/4135599), [Community Standards](https://about.roblox.com/en-nz/community-standards), read 28 Dec 2026)
>
> **Is it fair?** 20,000 rounds for each line (`tools/odds_sim.luau`), 8 people who stay all evening:
>
> | Who buys | The buyer is the monster in | A free player waits, on average | at most |
> |---|---|---|---|
> | nobody | 12.5% | 8.0 rounds | 16 |
> | one, the first boost every time | 13.5% | 8.1 | 16 |
> | one, all four every time | 24.7%, about 153 Robux a turn | 9.3 | 16 |
> | half of them, all four | 16.4% | 11.7 | 16 |
> | everybody but one, all four | 13.2% | 12.8 | 16 |
>
> So a buyer gets about twice as many turns, and nobody ever waits longer than 16 rounds, however much the others buy. If many buy at once, each gets less for the money, and the button says so before they pay.
>
> **Switching over, in this order, with the publish that Brady approves** (newer, for everything that is sold: [`ROBUX-PRODUCTS.md`](ROBUX-PRODUCTS.md)):
> 1. The new scripts go into the shared place: `Game/Chance`, `Game/Odds`, `Game/Save`, `Client/Odds`, the `Odds` block of `Shared/Config`.
> 2. Test one round in Studio, on phone size too. Studio opens only test purchases.
> 3. Publish.
> 4. **Right after it,** on the dashboard: the four products on sale at 5, 15, 39, 99, managed pricing off. Then hide them in Monetization, Shop. **The prices aren't stored yet:** a product that is off sale has none, so type them in.
> 5. Old product 3752773449 off sale. Never delete it. Servers with the old version just stop offering it.
>
> **2x Odds pass: off sale since 28 Dec 2026, 05:30 ET, Brady's decision,** because in a lobby where everybody owns it the odds are the same again. Nobody had bought it by 04:00 ET (dashboard, 28 days). Its button in the lobby disappears by itself in every new server. Anybody who does own it keeps it, so the code for it stays.

Brady, 26 Dec: *"each time u don't get picked as the monster ur odds increase somehow, but also how a Robux item will allow odds to increase, cuz I've seen games do this"*, and about the first design: *"I love this but I kinda want it to stack, is there a way to make it so u can keep buying boosts that stack?"* About the first pass: *"I mean it should actually give u double the rounds, and that's why it should be more expensive, like 399. It should also show who in ur lobby has it so id someone gets it less they know its cuz someone else has the pass."* Everything else on this page is our proposal. This replaces the ticket numbers in `originals/BUILD.md` part 5.

**What the player sees: their percentage, the pass, the boost. Nothing else.** Brady, 26 Dec, 13:58 ET, about the panel with tickets, "Details", a list of everybody and an off switch: *"this like thing that shows too much stuff is so dam complicated, js show the player their percentage on the side, and then have the two things below: the gamepass, and the dev product boost."* Tickets, seats, limit and guarantee work in the background and are never explained on the screen.

**The words on the buttons** (Brady, 14:09 ET): **"2x Odds"**, below it *"Double the odds of being the monster, forever"*, without percentages, *"cuz that's not what it gives u forever"*. **"Boost Odds"**, below it the chance now and after, `10% > 18.2%`, and "Stacks: buy more to go higher", or "Stacks: you have 2" (Brady, 14:11: *"make sure it's clear that the boost stacks"*). The items on the dashboard have the same names.

**State:** the first version is in the shared place since version 366, without anything for sale. **The simple panel is only on the branch so far.** `Config.Odds.Selling = false`, and both items are off sale on the dashboard.

## The rules
| What | How it works |
|---|---|
| Tickets | Everybody has 1, and 1 more for every full round without a turn. After a turn: back to 1. They stay on the server they were earned on; a new server starts at 1 (29 Dec 2026) |
| A round counts | You were a survivor, stayed until the results, and walked at least 40 studs. Dying early is fine, leaving or standing AFK isn't |
| Guarantee | After 15 rounds without a turn you are next. Two at once: whoever waited longer goes first. Exactly as long: an even draw, and the other one goes the round after |
| Monster Boost | Adds all your tickets once more, and stacks: x2, x3, x4 and so on |
| Pass | **A second seat in the draw,** as if you were there twice. Each seat has its own tickets, and a turn resets only the seat that won. So: twice as many turns as somebody without it. A new second seat starts with as many tickets as the first. Its guarantee waits until nobody's own seat is due. Boosts multiply both seats |
| Who has the pass | A small "2x Odds" over their head in the lobby. Boosts are not marked |
| Limit | Bought tickets lift nobody above 40%. In a lobby of 2 the free chance is already 50%: there the free chance is the limit and nothing is sold |
| The boost button is off | when one more boost would give less than 1 percentage point, or while somebody's guaranteed turn is next |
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

## What others do, looked up on 26 Dec 2026
| Game | How the role is drawn | What is sold for it |
|---|---|---|
| Murder Mystery 2 | The lobby [shows one percentage. It rises every round you aren't picked](https://bloop.gg/blog/what-is-mm2) and [goes back to about 2% after a turn](https://devforum.roblox.com/t/how-do-chance-of-murderer-percentages-work/825298) (a player's account, not the maker's) | We found nothing that raises it. They sell knives, pets, a radio and Elite |
| Survive the Killer | [Plain luck every round, waiting doesn't help](https://en.namu.wiki/w/Survive%20the%20Killer!) | Pass ["3x Killer Chance"](https://www.rolimons.com/gamepass/8067562), 799 Robux |
| Flicker | Not found | [Seven passes that double a role](https://robloxflicker.fandom.com/wiki/Gamepasses), 249 to 599. "2x Murderer & Investigator Chance" is 599 |
| Forsaken | [Whoever has the most "Malice"](https://www.forsakenhub.com/faq), earned by playing | ~~Nothing for it~~ Corrected 28 Dec 2026: "Killer Chance" +15 for 200 Robux, +30 for 319 ([shop](https://allthings.how/forsaken-how-to-buy-with-robux-in-the-in-game-shop/)) |
| Smaller games: [Puppet](https://www.rolimons.com/gamepass/9380998), [Dog](https://www.rolimons.com/gamepass/29555697), [Escape The Darkness](https://www.rolimons.com/gamepass/35192441) | Not found | Pass "x2 Killer Chance", 125 to 149 |

- **Ours is Murder Mystery's percentage with Survive the Killer's pass:** it climbs until you are picked, and a pass doubles it for good.
- **399 for double fits:** big games take 599 to 799, small ones 125 to 149.
- **A boost that stacks is our own.** We found no game that sells one, so nobody has proven yet that it sells.
- **A lesson from both:** they show a number and a name, never how it is worked out.

## Roblox's rules, read on 26 Dec 2026
[Paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items) names "luck boosts" but no player roles, so whether this counts isn't written anywhere. **We build as if it does:**
- **What a boost changes is a number on the button** before buying, and it follows every change of the lobby. The pass says "2x" and "Double": in a full lobby 1 seat in 10 becomes 2 in 11. It can be bought at any time, also when it changes nothing for the very next draw.
- **There are only two outcomes,** you or somebody else, so the one percentage says both. There was a "Details" page with a table until Brady found it too much. If Roblox ever asks for more, a button with the word "Details" is what their page accepts.
- **Where `ArePaidRandomItemsRestricted` is true, or Roblox doesn't answer, nothing is offered,** and the server opens no purchase. The free boosts are the free way.
- **Everything bought does something.** That is why the button goes off.
- **What doesn't fit perfectly:** the chance can still move between buying and the draw, when somebody joins or boosts. And a boost bought in the last moment counts for the next draw.
- **Listed products are also sold outside the game,** where no odds are shown. So both must stay **unlisted**.
- **The maturity questionnaire** is not needed for 16 and older: the game is rated "Content May Vary" and open to players of 16+ (seen on the dashboard, 27 Dec 2026). The full one opens the game to younger players, asks about digital purchases, and can only be started once the game has a description. Whoever fills it in should name the boost and the pass under randomized items.

## On the Creator Dashboard, made on 26 Dec 2026
| What | Name | Id | Price | Now |
|---|---|---|---|---|
| Developer product | Boost Odds (old, goes off sale with the ladder) | 3752773449 | 29 | **on sale since 27 Dec 2026, 00:21 ET**, unlisted in Roblox's Shop |
| Pass | 2x Odds | 2133730767 | 399 | **off sale since 28 Dec 2026, 05:30 ET**, was on sale from 27 Dec, 00:20 ET, always listed in Roblox's Shop |

**Server size: 10,** it was 50. Brady: *"U can use the chrome extension shi and creator dashboard to make whatever u need to make."*

**Brady said yes on 26 Dec 2026, 23:56 ET:** *"Put the Robux items on sale as well"*, with the playtest publish. In this order:
1. The new scripts are in the place, tested and published.
2. Server size on the dashboard from 10 to 8 (`Config.MaxPlayers`), together with the publish.
3. Both items: "Item for sale" on, 29 and 399, managed pricing off, free trial off.
4. **Right after that, Monetization, Shop, Item catalog: hide both.** (Done 27 Dec: only the product can be hidden, a pass is always listed.) It lists an item only once it is on sale, so this can't be done earlier.
5. `Config.Odds.Selling = true`, and publish.

**Icons:** `art/ui/item_boost.png` (one skull) and `art/ui/item_double.png` (two), cut by `art/ui/item_icons.py` from Brady's Wendigo sheet.

## Files
| File | What |
|---|---|
| `Game/Chance` | The arithmetic. No Roblox services |
| `Game/Odds` | Draw, when a turn counts, what the lobby is told |
| `Game/Save` | One record per player. **Coins, XP and anything else that is saved belong in here too** |
| `Game/Shop` | The only `ProcessReceipt`. New products: `Shop.on(id, fn)` |
| `Client/Odds` | The lobby's right edge |
| `Config.Odds` | Every number |
| `tools/odds_test.py`, `tools/odds_sim.luau`, `tools/countdown_test.py` | Tests and simulation, outside Studio. The last one: the wait in the lobby |

`Odds.give(player, id, many)` gives boosts as a reward.

## Tested and not tested
- **Tested outside Studio** with the real scripts and a pretend Roblox: the shown chance is the drawn one (400,000 draws), purchases that come twice, on two servers, or while the store is down, crashes, shutdown, leaving at every point, two guaranteed at once, private servers, forbidden countries. The pass owner gets 17.9% of 1,000 whole rounds, everybody else 9.1%. The first version was also broken on purpose in six places: five were noticed, the sixth is covered by a second check.
- **Checked in Studio, without changing the place:** that the calls exist, and that every text of the first version fits. The simple panel and the sign over the head are newer than that.
- **Not tested:** the screen in the real game, a real data store, a real purchase, a real phone. The picture `art/ui/odds-preview-phone.png` is a drawing over an older screenshot of the lobby.
