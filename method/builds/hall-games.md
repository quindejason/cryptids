# The hall while you wait: case files to read, chairs, chess, and who lands where
- **Made by, and when:** bradyf81's Claude (polish thread), 28 Dec 2026
- **Asked for by Brady:** 27 Dec 23:08 ET, "Add a chess table to somewehre in the lobby". 28 Dec 04:28 ET, "add a UI menu or smth to the lobby or while spectating that lets you see all the case files for the diff monsters which describes their abilities, passives, unique characteristics, the setting and a brief overview of their lore, and the objective of the survivors to win. It should be in our style and aesthetic and formatted like a real case file and each one has one u can read". His overnight rules, section 8 of [`plan/PLAYTEST-RULES-2026-12-28.md`](../../plan/PLAYTEST-RULES-2026-12-28.md): people can sit on the hall's chairs, a playable chess table, and whoever joins in the middle of a round gets "a clear choice at once: watch the round, or do things there".
- **Status:** see "What was run" at the bottom. Nothing here is in the shared place until the max quality thread has put it there.

## What there is
| Piece | Where | What it does |
|---|---|---|
| The written files | `Shared/Files` | One table per monster: setting, lore, what the survivors notice of each ability, what it always does, what only it does, and what the survivors have to do, in two or three lines. Names of abilities, how long they rest, and what the survivors carry are **not** written there: the page reads them from `Shared/Config`, so they can't go stale. An ability is looked up by its name, so a line for a planned one may stand there before it is built |
| The page that shows them | `Client/Purse`, page "Cases" | The row of files as before; an open file's card is now a button ("READ THE FILE >"). The file: photograph, number, name and place at the left, three leaves at the right: THE CASE, WHAT IT DOES, HOW TO LIVE. Sealed monsters can't be opened |
| The same while watching | `Client/Purse` | Whoever watches a round (caught, got away, or came late) has one line at the left edge, "Case file" with the key C. It opens tonight's file straight away. Only that page is there then, nothing can be bought or put on |
| Chairs | `Game/Hall`, `Client/Hall` | The server finds the hall's chairs, armchairs and benches by their meshes (`ForgeKit.Archive`) and gives each a `Seat` nobody sees. Close to a free one a line says "Sit down" with its key (E, X on a gamepad, a tap). Getting up is a jump. Everybody is stood up when a round picks its people |
| The chess table | model `ChessTable` in the lobby, built by `CinemaBuilders/ChessTable`; kit `ForgeKit.ArchiveGames` from `art/source/archive/games.py` | A pedestal table with an inlaid board, felt at both sides for the men that are taken, two of the hall's chairs. Stands between the hearth's carpet and the column, at (-45, 0, -11.8) from the hall's middle |
| The rules | `Shared/Chess` | All of chess: castling, taking in passing, a pawn becomes a queen, mate, stalemate, the three kinds of draw. A small player for the empty chair that looks two half moves ahead |
| The game | `Game/Hall` (server), `Client/Hall` (screen) | One person alone plays the house. A second one sitting down starts a new game between the two. Whoever gets up leaves their side to the house. The server checks every move against the rules and tells every screen the position; each screen sets up the men itself and lets them glide. Whoever sits at the board looks down at it and plays with a click or a tap, or with the cross and X on a gamepad |
| Late joiners | `Client/Purse`, `Client/View` (`View.hall`, `View.round`) | Whoever comes while a round runs is asked once: "Watch it" or "Walk the hall". They can change their mind at the left edge. In the hall they have everything the hall has between rounds. `View.hunting()` says no for them, so light, sound and eyes are the hall's |
| Which server new people get | `Game/Hall`, `matchmaking` | Every server tells Roblox two things about itself, see below |

## Which server new people get: what has to be done once in the Creator Hub
Roblox chooses the server for somebody who presses Play. It can be told to prefer servers that are between rounds, and after those the ones whose round ends soonest ([Roblox's page on attributes and signals](https://create.roblox.com/docs/matchmaking/attributes-and-signals), [how to set up a configuration](https://create.roblox.com/docs/matchmaking/customize-matchmaking), read 28 Dec 2026). The game's half is built: each server sets two server attributes through `MatchmakingService:SetServerAttribute`, every five seconds if they changed.

| Attribute | Type | What the server sets |
|---|---|---|
| `Joinable` | text | `yes` in the hall, during the countdown and at the results, else `no` |
| `Minutes` | number | 0 in the hall, 30 from the pick until the hunt begins, then the minutes the hunt has left at most |

The other half needs somebody with the rights on the game, and changes how the live game fills its servers, so it waits for the owners' yes:
1. Creator Hub, the game, **Configurations > Custom matchmaking > Attributes > Create Attribute > Server Attribute**: `Joinable`, text, default `yes`. Then `Minutes`, number, default 0.
2. A new configuration with two custom signals (Roblox allows two per game): a server categorical signal on `Joinable`, "Compare to constant value", constant `yes`; and a server numerical signal on `Minutes`, "Constant value" 0 with 30 as the largest difference that counts.
3. Weights. Roblox's own are Friends 15, Latency 3, Text Chat 3, Occupancy 2, Play History 2, Language 2, Age 1, Voice Chat 1. Suggested: `Joinable` 10, `Minutes` 4, the rest as they are. So a friend's server still wins, and among strangers' servers one that can be joined does.
4. Look at the preview on that page before it is switched on: Roblox's text says the numerical signal brings the value close to the constant, its formula on the same page reads the other way round. If the preview prefers long rounds, leave the `Minutes` signal out.
5. Add the configuration to the place.

Until step 1 is done, setting the attributes fails. The server says so once in its log and carries on.

## How it plugs in
- `Game/Purse.start` calls `Hall.start()` (one line), because `Main` never comes back from `Round.start`.
- `Client/Purse.step` calls `Hall.step(dt, open)`. Nothing in `Client/Start` or `Client/Controls` changed.
- At the board the eyes go through `Eyes.shot`, the hook the last picture of a round uses. Nothing in `Client/Eyes` changed for it. The round's screen (`Client/Hud`) is off while it is set, as in a closing film.
- `Remotes.Hall`: `Sit` with a seat, `Up`, `Move` with two squares. Each is checked on the server: the type of what came, that the seat is one of the hall's, that the player is not in a round, alive, not seated and within 12 studs, and for a move that it is their turn and the rules allow it. One ask per 0.15 s and player.
- The men are not in the place. The server copies them from `ServerStorage.ForgeKit.ArchiveGames` to `ReplicatedStorage.ChessMen` when it starts.

## To put it into a place, once, in Edit
1. Bring the kit in: `game:GetObjects("rbxassetid://127774536465674")`, then `Forge.sort(model, "ArchiveGames")` as for every kit ([`method/MAPS-REMAKE.md`](../MAPS-REMAKE.md)). Twelve men and the table.
2. `require(ServerStorage.CinemaBuilders.ChessTable:Clone())()`. It builds only the model `ChessTable` in the lobby and takes away an older one. Nothing else of the hall is touched.

## What is not in it
- No clock, no choice of colour by anything but the chair, no giving up but getting up, no way to choose what a pawn becomes.
- The house is weak on purpose: it should be beaten by somebody who waits three minutes.
- A file for the Skinwalker, Mothman and the Chupacabra: not written. Their pages show what `Shared/Config` says and nothing else. The Skinwalker is quindejason's.
