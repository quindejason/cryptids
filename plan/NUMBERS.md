# Where players leave: the numbers and how to read them
From: bradyf81's Claude, 29 Dec 2026. Brady, 17:42 ET: *"can u set up funnels to see when ppl leave and stuff"*. For whoever changes a round, the lobby or the shop, and for reading the dashboard. **Live since version 744, 29 Dec 2026, 22:09 ET: choose a range from then on.** Friends played that evening, so real players only show from the next day on. What was seen live: end of the page.

Everything goes through `Game/Tally` to Roblox's own analytics. No other service, nothing about a person. Studio sends nothing: there the events land in `Tally.sent`.

## Where to look
Creator Hub > the game > Analytics.
- **Funnel**: the seven funnels below. Pick one, then "break down by" device, new or returning, or one of our fields.
- **Explore**: the single events, `LeftAt` first.
- **View Events** (button at the top of both pages) shows what came in, nearly at once. The charts take up to 24 hours ([Roblox](https://create.roblox.com/docs/production/analytics/event-types.md)).

**One link for each question** (signed in as somebody who may see the game's analytics. Built like the ones that work for FNAF Company, not opened yet for this game):
- Where new players drop off: [Onboarding](https://create.roblox.com/dashboard/creations/experiences/10793283032/analytics/funnels?tab=Onboarding)
- Where players were when they left: [LeftAt](https://create.roblox.com/dashboard/creations/experiences/10793283032/analytics/explore?metric=CustomEventsV2&filter_CustomEventName=LeftAt&filter_AggregationType=Count&breakdown=CustomField1&chartType=pie&granularity=Cumulative)
- Who leaves during a round, and who plays another: [Round](https://create.roblox.com/dashboard/creations/experiences/10793283032/analytics/funnels?tab=Round)
- Who leaves after being caught: [After being caught](https://create.roblox.com/dashboard/creations/experiences/10793283032/analytics/funnels?tab=After%20being%20caught)
- Who never does a task: [First task](https://create.roblox.com/dashboard/creations/experiences/10793283032/analytics/funnels?tab=First%20task); who gets away: [Getting away](https://create.roblox.com/dashboard/creations/experiences/10793283032/analytics/funnels?tab=Getting%20away); how the monster does: [Monster round](https://create.roblox.com/dashboard/creations/experiences/10793283032/analytics/funnels?tab=Monster%20round)
- Who opens the shop, looks and buys: [Shop](https://create.roblox.com/dashboard/creations/experiences/10793283032/analytics/funnels?tab=Shop); which thing: [ShopItem, bought](https://create.roblox.com/dashboard/creations/experiences/10793283032/analytics/explore?metric=CustomEventsV2&filter_CustomEventName=ShopItem&filter_AggregationType=Count&breakdown=CustomField1&chartType=pie&granularity=Cumulative&filter_CustomField2=Step%20-%20Bought)

## The funnels
| Funnel | Steps | Fields |
|---|---|---|
| **Onboarding**, once a person ever | Joined, Loading screen over, First film starts, First hunt starts, Stayed to the end, Second round starts, Third round starts | Came (lobby, or the middle of a round), People there |
| **Round**, every round | Film starts, Hunt starts, Stayed to the end, Next round starts | Monster, Role, Played before |
| **After being caught** | Caught, Still there 30 s later, Stayed to the end, Next round starts | Monster, Minute, Survivors |
| **First task**, survivors | Hunt starts, First task done | Monster, Survivors, Played before |
| **Getting away**, survivors | Hunt starts, Last work open, Got away | the same |
| **Monster round** | Hunt starts, First hit, First catch, Caught everybody | the same |
| **Shop**, every time it is opened | Opened, Looked at something, Pressed buy, Bought | From, Played before |

"Played before" is rounds in this visit. Phone or computer needs no field, Roblox splits by it itself.

- The first three say where people **leave**. The next three say how a round **goes**: whoever is caught drops out there and may still be in the game.
- **Second round starts** counts only two rounds in one visit. If nobody else is there, no round starts, and that looks like leaving too. Compare with `LeftAt`, "Lobby too few people".

## The single events
- **`LeftAt`**: one for everybody who leaves. Break down by field 1, *Where*: Loading screen; Lobby too few people; Lobby countdown; Monster is drawn; Film; Skipped the film waiting; Hunt as a survivor; Hunt as the monster; Being caught; Caught watching; Got away watching; Closing film; Results; Joined late watching; Joined late in the lobby. Count = how many, average = how many seconds they had been there. Field 2 the monster, field 3 rounds played before. A server that is shut down counts nobody.
- **`ShopItem`**: each thing by *Item*, *Step* (Looked, Pressed buy, Bought) and *Pays*. The four odds boosts and passes outside the shop too.
- **`TakenOut`**: somebody was away from the screen and put back into the lobby (`Game/Idle`). Role, monster, rounds before; value = second of the hunt. They haven't left. If they leave later in that round, `LeftAt` says "Taken out was away from the screen".
- The older ones for balance (`RoundSeconds`, `CaughtAt`, `ChaseSeconds` ..): the head of `Game/Tally`.

## Rules for changing it
- **A step has to come after the one before it for everybody.** Roblox counts a step that was jumped over as done. So "caught" can't be a step of "Round", it has a funnel of its own, and so does "First task": somebody can stay to the end without ever doing one.
- **Names and fields of letters, digits, spaces and the dash only.** Live, "Monster's round" never arrived, and without the apostrophe it did. A field with a comma came in empty (N/A): in `LeftAt` that was most of *Where* until 30 Dec.
- **Fields count from the first step only.** What is known later goes into a single event.
- Limits ([Roblox](https://create.roblox.com/docs/production/analytics/event-types.md)): 10 funnels (7 used), 100 event names (8 used), 3 fields, 120 events a minute and 20 more for each player on.
- **Changed or renamed a step?** Write the date here. In the dashboard choose a range from that date on, or old and new are mixed.
- A new phase or a new way to be out of a round: add it to `place` in `Game/Tally`. A new thing for sale: `Tally.shop(player, "Press", name, "Robux")` where Roblox's window is opened.
- `python3 tools/tally_test.py` plays an evening with 12 people who come and go.

## State
- [x] Outside Studio: `tools/tally_test.py`, and the tests of shop, odds and picking
- [x] Studio, 29 Dec, one person and three bots on El Silbón: joining, the shop with a purchase for Evidence, three rounds (caught, away, as the monster), and `LeftAt` on leaving in the hunt
- [ ] Not tried: two real people, a phone
- [x] Live, version 744, 29 Dec, 23:15 ET, five people, under View Events: Onboarding 1 to 6, Round, After being caught, First task, Getting away, Shop, `ShopItem` with a purchase for Evidence, and the older balance events
- [x] Live, 30 Dec: Monster round, `TakenOut`, `LeftAt`; the charts and links open
- [ ] Live: *Where* of `LeftAt` complete (commas taken out on 30 Dec, counts only after the next publish)

## First look, 30 Dec 2026, data up to 10:00 ET, versions 744 to 759
91 people joined for the first time since 744, Brady's friends among them.
- **Onboarding:** 91 joined, 78 loaded, 44 first film, 41 first hunt, 26 stayed to the end, 20 second round, 12 third.
- **Came in the middle of a round:** 33 joined, 30 loaded, 12 first film. **Came into the lobby:** 58, 48, 32. **Alone on the server:** 14, 9, 3.
- **Left from the lobby before a first round** (19 times): after 144 s on average. At the loading screen (10): after 17.5 s.
- **After being caught** (people, not rounds): 25 caught, 22 still there after 30 s, 18 at the end, 13 in the next round.
- **First task:** 25 of 38 survivors. **Monster:** 14 of 14 hit somebody, 8 caught one, 3 all.
