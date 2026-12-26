# The plan compared with the built game

**As of 2026-12-23 05:53 ET.** Checked by reading the exported scripts, the notes and the place's contents. Nobody played the game for this. Update a row when it changes.

## Already matches
One human monster picked by the server. Rising free chances. One shared lobby and up to 10 players. First-person survivors, third-person monster. A different scenario, ability and sense per cryptid. Three objectives per map. Flashlights, spectating, touch and controller inputs in code. Bots in Studio only. Reduced motion is respected in the roll. No blood, going by the scripts.

## Conflicts
**24 Dec 2026: Brady's decisions count for both** (Brady: "Jason agrees with me"). Settled by that: the reveal with glass bays, two hits, first person for the monster, starting with 4, and the openings in Brady's style. Rows where Brady hasn't chosen are still open.

"Suggestion" is Claude's opinion, not a decision.

| Topic | Plan | Built, or decided by quindejason | Suggestion |
|---|---|---|---|
| Who is the monster | Secret until the results | Named to everyone during the pick (`Round`, `Story`) | Keep it secret. It is a small change, and "who was it?" is a better ending. |
| Getting caught | Hurt, then downed, with one rescue | Decided: "the cryptid kills u". A teammate's flare can stop the 2-second kill. | Test the built version with real people first. Add one rescue if players are out too early. |
| **Getting caught, Brady's choice** (23 Dec, agreed 24 Dec) | One rescue while downed | One catch starts the kill | First hit hurts, second starts the kill, one flare save: [`our-four/HUNTING-AND-KILLING.md`](our-four/HUNTING-AND-KILLING.md) |
| **How players reach a round** (Brady, 23 Dec) | Everyone in the server together | Same | Keep it. New players are sent to a public server about to start, or else to the match closest to its end, to spectate: [`our-four/KEEPING-PLAYERS.md`](our-four/KEEPING-PLAYERS.md) |
| The reveal | A row of lit glass cells and a marker that overshoots and snaps back | A dark corridor where the lamps die. quindejason asked for it to be "actually scary". | Brady has since said to follow the reference video, so build the glass row (`method/CINEMATICS.md`). Keep the dark, the eyes and the silence from the corridor, save the original, and ask quindejason before switching. |
| Opening | Narrated, and doesn't show or explain the monster | Captions only. The planned rebuild ends on the new monster model and a scare. | Add the voice. End on a sign of the monster, not its body, so the first sighting is in play. |
| How many cases at once | One, finished completely | Four maps and four creatures together | Keep all four, but finish Bigfoot first and pause detail work on the others. |
| Lobby | A mountain listening station | The Archive's reading room, already built | Keep the Archive. Add a long window with the glass cells behind it. |
| Players needed | 4 in public, 2 in tests | 2 | 4 in public (Brady said so on 23 Dec: "start with 4 ppl"), 2 in private servers. |
| Round length | 6 to 8 minutes | Up to 12 | Aim for 8, then measure. |
| Bigfoot | Oregon, October 1995, stranded motorhome | Northern California, 1958, logging camp | Keep the built one. The plan says years and places can change. |
| Chupacabra | Puerto Rico, 1995 | Mexico, 1940, quindejason's own example | Keep it. `GAME_GUIDE.md` already explains the difference. |
| Mothman | 1967, radio crew | 1966, warning a town about its bridge | Keep it, in a made-up town. |
| Yeti | Not on the plan's list | Built | Keep it, after its research sheet. |

## Missing
- **Saving:** nothing is stored. Missed-round chances live in the server's memory, so they are lost when you switch servers.
- **Progress:** coins, XP, levels, public stats, cosmetics.
- **Money:** no shop, products or receipts. No odds shown in the lobby.
- **Escaping:** a round ends for everyone at once. The plan has each survivor board or escape, with a last chance to go back for a friend.
- **Voice** and timed captions.
- **Fair handling when people leave:** if the monster quits, survivors currently win. The plan calls it a no-contest.
- **Controls and settings:** crouch, pings, AFK switch, volume sliders, reduced scares.
- **Research sheets** for all four creatures.
- **Balance to test:** every cryptid (17 to 18) is faster than a sprinting survivor (17), or as fast. The plan lets a survivor sprint faster (19) than Bigfoot (15) for a few seconds.
- **A real test:** nobody has played a round with the cryptid awake.

## Roblox rules, checked 23 Dec 2026
- **Decided by Brady on 26 Dec 2026: boosts that stack, see [`MONSTER-ODDS.md`](MONSTER-ODDS.md).** They stay switched off until Brady says yes to selling. What stood here before: Paid chance to be the monster: keep it off. Roblox counts [probability modifiers such as luck boosts](https://create.roblox.com/docs/production/monetization/paid-random-items) as paid random items. It doesn't mention player roles, so this case is unclear. If it counts, the exact chance must be shown before buying and stay up to date, and players flagged by `ArePaidRandomItemsRestricted` can't use it. Our odds move whenever someone joins or leaves. Ask Roblox before building it.
- **Choosing your monster** has a fixed result, so it looks safer. It still needs the same check, and at least two finished cases.
- **A new game starts with players aged 16 and over.** To reach ages 9 to 15 it needs a [Moderate rating or lower, a verified owner with 2-step verification, a fee or a Plus or Premium subscription at least 2 months old, and 100 plays by highly engaged players within 60 days](https://create.roblox.com/docs/production/publishing/kids-and-select).
- **Blood matters.** [Moderate](https://create.roblox.com/docs/production/promotion/content-ratings) allows light realistic blood and moderate fear. Cutting to black before contact, as the plan does, is the safe choice.

## Next steps, split so nobody collides
Proposed on 2026-12-23 05:53 ET. quindejason's Claude keeps the live Studio place. Brady's Claude builds in a separate test place and hands over finished scripts.

| Order | quindejason's Claude (live place) | Brady's Claude (separate place and repo) |
|---|---|---|
| 1 | Answer the proposals in `method/README.md`. Finish and export the current bodies as the look to aim for. | Bigfoot research sheet, then his model, rig and a test walk in Blender, plus the intro shot list |
| 2 | Play a full Bigfoot round with the cryptid awake, and fix it | Saving, coins, XP, stats, and draw odds with a maths test |
| 3 | Bigfoot's narrated intro and ending | The glass reel with its snapback |
| 4 | Add the finished scripts, one at a time | Lobby screens: odds, player file, cosmetics |
| 5 | Test with 4 or more real people. Then the next case. | Fix what the test finds |

## Ideas beyond the plan
- **Private servers** where the host picks the monster and case. Good for friend groups and creators, and can earn Robux.
- **Clip moments:** end every round on a short replay of the closest escape, with the monster's name revealed.
- **The Archive fills up:** each case you survive adds an exhibit to the lobby, so regulars show their progress.
- **Guess the monster:** survivors vote on who it was before the results, for a few bonus coins.
- **Monster looks:** earned or bought skins with the same outline, size and sounds, so they are never an advantage.
- **Nightly case:** one case a day has a twist and a bonus, a reason to return before there are many maps.

## Only people can decide
1. Which side wins each conflict above, and who has the last word when Brady and quindejason differ.
2. The name: Cryptids or Night Register.
3. Whether Bigfoot goes first.
4. What to sell, prices, and when to publish.
5. The narrator: a real person, or a generated voice with the rights to use it.
