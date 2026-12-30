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
| Three notices on brass stands | model `Notices` in the lobby, built by `CinemaBuilders/HallSigns`; prop `Placard` of the same kit; the words in `Shared/Files.Signs` | See "The notices" below |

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

## The notices
Brady, 28 Dec 2026 (section 8 of the playtest rules): small physical signs, not UI: join the group, like the game, Roblox Plus, with a reward only where Roblox's rules allow.

| Notice | What stands on it | What it does | Why |
|---|---|---|---|
| Group | FRIENDS OF THE ARCHIVE / Join the group. / 50 EVIDENCE, ONCE | Close to it the line at the bottom says "Join the group" (E, X, a tap): Roblox's own question whether to join. The server then asks Roblox whether they are in the group (at once, after 15 s, after another 45 s), and pays `Files.GroupGift` Evidence once ever (`Game/Purse.gift`, saved under `gifts.Group`). Whoever is in the group already gets it when they come. The player's attribute `InGroup` stops the asking | Being in a group is the one such thing a game can check (`Player:IsInGroupAsync`), and a gift for it is the accepted way |
| Like | ENJOYED YOUR VISIT? / Leave a like on your way out. / IT KEEPS THE LIGHTS ON | Nothing. It only stands there | No game can read whether somebody liked or favourited it, and Roblox's rules, as creators quote them, don't allow anything "in exchange for a thumb up" ([DevForum](https://devforum.roblox.com/t/is-rewarding-players-for-liking-favoriting-a-game-allowed/2926286), read 28 Dec 2026; Roblox's own page was not found). So no reward, and none promised |
| Roblox Plus | ROBLOX PLUS / Members open a private server for nothing. / ASK HERE | "See Roblox Plus" shows Roblox's own page for its membership (`MarketplaceService:PromptRobloxSubscriptionPurchase`, from the server), unless they are a member (`Player.HasRobloxSubscription`) or `PolicyService` says they may not buy one. Nothing is given by the game | [Roblox's page for creators](https://create.roblox.com/docs/production/monetization/roblox-plus), read 28 Dec 2026: members get paid private servers free, and 10 to 20 % off; a game is paid up to 750 Robux for each new member who joins through its own prompt. **The line about private servers is only true once private servers are switched on for the game** (playtest rules, section 9: 99 R$) |

- **The numbers and the wording are the polish pass's own**, not Brady's: 50 Evidence (less than the cheapest flashlight, 60), the three texts, and that the third notice opens Roblox's membership page at all. He sees them with the pictures.
- No check of how old an account is: the gift is 50 Evidence once per account and can't be traded.

## How it plugs in
- `Game/Purse.start` calls `Hall.start()` (one line), because `Main` never comes back from `Round.start`.
- `Client/Purse.step` calls `Hall.step(dt, open)`. Nothing in `Client/Start` or `Client/Controls` changed.
- At the board the eyes go through `Eyes.shot`, the hook the last picture of a round uses. Nothing in `Client/Eyes` changed for it. The round's screen (`Client/Hud`) is off while it is set, as in a closing film.
- `Game/Purse.start` hands `Purse.gift` to `Hall.start`; `Game/Save` keeps one more table, `gifts`.
- `Remotes.Hall`: `Sit` with a seat, `Up`, `Move` with two squares, `Joined`, `Plus`. Each is checked on the server: the type of what came, that the seat is one of the hall's, that the player is not in a round, alive, not seated and within 12 studs, and for a move that it is their turn and the rules allow it. One ask per 0.15 s and player.
- The men are not in the place. The server copies them from `ServerStorage.ForgeKit.ArchiveGames` to `ReplicatedStorage.ChessMen` when it starts.

## To put it into a place, once, in Edit
1. Bring the kit in: `game:GetObjects("rbxassetid://93847528444758")`, then `Forge.sort(model, "ArchiveGames")` as for every kit ([`method/MAPS-REMAKE.md`](../MAPS-REMAKE.md)). Twelve men, the table and the notice's stand. (An earlier upload without the stand is 127774536465674: not needed.)
2. `require(ServerStorage.CinemaBuilders.ChessTable:Clone())()`. It builds only the model `ChessTable` in the lobby and takes away an older one. Nothing else of the hall is touched.
3. `require(ServerStorage.CinemaBuilders.HallSigns:Clone())()`. It builds only the model `Notices`, three stands where `SPOTS` in the builder says.

## What is not in it
- No clock, no choice of colour by anything but the chair, no giving up but getting up, no way to choose what a pawn becomes.
- The house is weak on purpose: it should be beaten by somebody who waits three minutes.
- A file for the Skinwalker, Mothman and the Chupacabra: not written. Their pages show what `Shared/Config` says and nothing else. The Skinwalker is quindejason's.

## Where the first Studio run stopped (28 Dec 2026, 05:45 ET, out of usage)
Seen in a test copy, in Edit only: both kits come in and sort (`ArchiveGames` 14 props, `HandLamps` 3), the chess table builds in the hearth's corner with its two chairs and nothing is missing, the three notices build. Nothing was played yet.
- The hall's own kit is not kept in the place, so chairs and glass cases are now found by the solid block under each (sizes from `ArchiveThings`), not by mesh. Unrun.
- The chess table builder also needs the kit `Archive` in `ForgeKit` (asset 71667971565110, `Forge.sort(model, "Archive")`) for its chairs.
- The notices' first card was wrong (title cut off, the card looked like grey wood). The card is rewritten on the game's paper at 200 pixels a stud; the new one was built but not yet looked at. Their spots are now beside the entrance carpet, turned to whoever comes in.
- A test copy that holds the kits and the table is staged the usual way with `stage_copy.sh` from a saved copy of itself.
Next: look at the new card, then play: sit, chess against the house, knock on a case, the notices' prompts, the case files on PC and phone, the three lamps.

## The first Play run (28 Dec 2026, 09:27 to 09:37 ET, ten minutes, then the slot went to the Yeti)
**Seen working, in a test copy, lobby held open with `RoundBench`:**
- The notices' new card: paper, title, one line, the red line with the Evidence scrap. Reads from the entrance. The card part has to be the paper itself; the kit's board lies behind it.
- The server finds 17 chairs, 6 glass cases and 1 typewriter by their solid blocks, the chess men (12) and lamps (6) are in `ReplicatedStorage`, the table carries its attributes, no error on either side while standing in the hall.
- The case files: C opens the row, a press on a card opens the file, all three leaves of the Wendigo's file read well on PC (2047 x 904) and at phone size (666 x 374, simulated iPhone 7). Sealed files stay sealed.

**Three errors it found, all fixed in the repo:**
- `Client/Purse`: the late joiner's card was a local named `card`, and further down the looks page has a function `card`. Lua took the function, and `card.Visible` failed every frame as soon as a round ran, which took the whole edge of the hall away. The check does not see this (both are defined). It is `lateCard` now.
- `Client/HandLamp.kit`: the old lanterns of one piece (`Lantern`, `LochLantern`) carry `At` as a Vector3, the new kits as a CFrame. The builder took any `At`. It asks for a CFrame now, and the callers fall back to the old way as before.
- The file's name stood larger than everything else on a phone: `TextScaled` with a `UITextSizeConstraint` counts screen pixels and ignores the page's `UIScale`. A fixed size now, smaller on a narrow page. The small headings got 3 pixels of air.

**Not seen yet (second run):** the file while watching a round and the late joiner's choice, sitting down and getting up, chess against the house, knocking, the typewriter's slip, the notices' prompts, the three lamps in the hand and on the looks page, the shop page with the four steps, a gamepad.

**Small finds in the hall, written but not played:** a prompt "Knock on the glass" at every whole glass case (three knocks and after a moment something knocks back, at most every 25 seconds a case), and "Type a line" at the desk's typewriter (everybody hears the keys, whoever typed reads one line on a slip: the warning of a monster in the draw, or one of four notes of the archive, which are Claude's wording, not Brady's).

For clicking in a capture: the picture is 1920 wide, the window may be wider (2047 here). Multiply both numbers by window width / 1920, then take 58 off y.

## The second Play run (28 Dec 2026, 12:13 to about 13:05 ET, test copy, main merged in; stopped by the usage limit)
**Seen working:** chess against the house from the real module on PC and at phone size (board closer, light move dots, own body hidden, words under the stand-up line, waiting card hidden); sitting on a chair and standing up; the typewriter's slip; "Knock on the glass"; the three new lamps on the Looks page; the Cases row and both open files, also while watching a round (key C); the late joiner's card ("A round is running", both choices pressed, with the role taken away on the client only: a real late joiner needs two players); the empty sixth case; `R.errors()` clean throughout.

**Found and fixed:**
- Sitting with your back to a wall the camera went through it into the dark behind the hall: the walls are pictures in front of unseen `Solid` blocks, and Roblox's camera stops only at what is seen. `Client/Hall` now stops the eyes at `Solid` blocks of six studs and more (RenderStep `HallEyes`). Seen.
- The wall sheets kept old words: El Silbón's name and place had broken letters and its line still said the whistle sounds far when he is close. New builder `CinemaBuilders/HallSheets` brings the sheets of a laid hall up to date with `Shared/Config`; `Archive` writes capitals with accents, lets the case line shrink to fit and keeps it clear of the stamp. Seen in Edit.
- The prompt line and the typed slip lay over the lobby's waiting card, the card showed under an open file, El Silbón's four-line card ran into "READ THE FILE >", the shop page gave two reasons at once. Seen fixed.
- Every lantern (the old two as well) hung in the air in front of the fist in your own hand. `Client/Night` (the max quality thread's file, one hook): the hand closes on the lamp. Seen for the Service light (held by its body). For lanterns with a handle on top the first try hid the lantern behind the arm, the second showed the arm's cut end; the third (arm from `2.2, -1.2, 0.4`, fist at 0.27) is in the repo and **not seen yet**.

**Not seen:** the third lantern hold; Watchman's and Carbide lamps with the new hold; lamps in other players' hands; two people at the chess board, check and mate words, black's side; gamepad; the signs' cards in Play; knock-back; the shop with products on sale.

**For the shared place, once in Edit with a backup:** insert and sort the kits (93847528444758 `ArchiveGames`, 123642204831879 `HandLamps`, 71667971565110 `Archive`), run `ChessTable`, `HallSigns`, `HallSheets`, and `EmptyCase` only after Brady has said yes to its picture.

## The third Play run (28 Dec 2026, 14:07 to 14:21 ET, two short windows, the newest main merged in)
**Seen working:**
- **Every lamp in your own hand:** the flashlight (unchanged), the Service light (held by its body), and the four that hang from a handle (Camp, Ship, Watchman's, Carbide). For those the arm now comes from below right (`camera * (2.6, -3.3, 0)`) and leaves the picture through the lower edge, with the lantern in sight beside it. Tuned live through a workspace attribute, then written into `Client/Night` as plain numbers (same sum as the repo).
- **The wall sheets:** OPEN for the Wendigo and El Silbón, SEALED for the other five, in Edit and from `Game/Hall` when the server starts.
- **The group's notice** asks "Join the group" in Play (with `InGroup` taken away on the client; this account is a member). The like notice asks nothing, on purpose.
- **The shop page with the group's slip:** before the draw speaks ("Join the group, 1.5x tickets while you are in it", FREE), with numbers ("Your chance: 12.5% > 17.6%"), and as a member ("Group reward", stamp YOURS). The numbers were made up and sent from the server's side by hand.
- `R.errors()` clean but for one error of my own made-up message (it had no `all`; the real server always sends it).

**Not seen:** the Ship lantern is so long that half of it hangs below the picture's edge (it did before; where a lantern hangs is `Client/Night`'s). The join window itself (only on a real server). Lamps in other players' hands. Everything on the list of the second run that needs two people.

## Board games: more tables and four in a row (28 Dec 2026, from 14:22 ET)
Brady, 28 Dec, 14:04 ET: "Add chess boards in the lobby and connect 4 that ppl can actually play with their friends and if no one sits on the other side u can play with a bot for ppl who r waiting". On screen the second game is called **four in a row**: the other name is a trademark.

| Piece | Where | What it does |
|---|---|---|
| Any number of tables | `Game/Hall` (`games`), `Client/Hall` (`look`) | Every model in the lobby with two `Seat`s named `White` and `Black`, a part `Board` and the attribute `Play` ("Chess" or "Four") is a game of its own. The server tags it `HallGame` and writes the position on the model; every screen sets up the men of every table. Nothing has to be registered anywhere |
| Rules of four in a row | `Shared/Four` | Seven columns, six rows, same shape as `Shared/Chess` (`new`, `find`, `move`, `over`, `text`, `pick`). The house takes a win, stops a win, does not set one up for you, and otherwise likes the middle. One move in seven it does not look at all (`SLEEPY`): that is what makes it beatable |
| The rack on the screen | `Client/Hall` | Whoever sits looks straight at the rack. A disc of your colour hangs over the column the mouse is on; a click or a tap anywhere in the column drops it. The last disc carries a dot, the four that won a light each. On a phone the eyes come closer so that a column is 46 points wide (666 by 374), the words go to the lower edge and "Stand up" beside the rack |
| The tables | `CinemaBuilders/HallGames` (list `SPOTS`), `ChessTable`, `FourTable` | Chess at (-45, 0, -11.8) and (45, 0, -11.8), by the hearth and across from it by the desk. Racks at (-37, 0, 15) and (37, 0, 15), on the open floor between the outer cases and the spiral stairs. Each table has a small warm light of its own |
| The rack's model | `art/source/archive/four.py`, kit `ArchiveFour`; notes and pieces beside the builders | Built on the chess table's carcass: felt, a walnut rack with 42 round windows between two turned posts with brass knobs, spare discs at each player's hand. Discs: boxwood and red-stained, 512 faces each. **Uploaded 28 Dec, 16:02 ET, to the group: 81803902429878** (Brady's yes in the thread at 14:38 ET; the upload cannot be undone) |

Blender: `blender -b --factory-startup -t 3 --python-exit-code 1 -P archive/four.py -- <out folder> [look]` from `art/source` (with `look` it renders pictures, without it writes `ArchiveFour.glb`, `ArchiveFourNotes.luau`, `ArchiveFourPieces.luau`).

**To put it into a place, once, in Edit** (kit `ArchiveGames` is already there):
1. `require(ServerStorage.CinemaBuilders.HallGames:Clone())("Chess")`: builds `ChessTable` again in its place, with its light, and `ChessTable2` across the hall. Nothing else is touched.
2. `game:GetObjects("rbxassetid://81803902429878")`, then `Forge.sort(model, "ArchiveFour")` (nine parts: the table, `DiscW`, `DiscB`), then `...HallGames:Clone())("Four")`: builds `FourTable` and `FourTable2`. Or `HallGames:Clone())()` for all four tables at once.

**Played, one person, my test copy (critic-wendigo, 14:38 to 15:25 ET, PC 2047 by 904 and phone 666 by 374):**
- Four in a row with **stand-in discs and a rack of plain blocks made only in that copy** (not in the repo): sit down by key and by tap, a click and a tap drop a disc in the column pointed at, from both chairs; the house answers in about a second; a random game ends in "Four in a row. You lose." with the four lit; 8 seconds later the rack is empty and the house has begun; nonsense sent as a move (99, not a number, a text, 4.5) changes nothing; getting up empties the rack.
- Chess after the rewrite: e2 to e4 by two clicks at the first table, the house answers; black against the house at the second table.
- Round begins while I sit at a rack: stood up at "Pick", words gone, the phone's stick back.
- `R.errors()` empty on both sides in every run.

**Not tried:** two people at one table (three Studio windows were open and under 2 GB of memory free, a server with two clients needs three more), a gamepad (none connected, so the game never chose that layout), the real model in the hall, a draw in four in a row.

**With the real model (28 Dec, 16:04 to 16:22 ET, the same test copy, staged anew from `main`):** kit brought in and sorted, `HallGames()` built all four tables. Looked at in the hall: a pedestal table with felt, the rack between its posts, spare discs on the felt; it reads as the chess table's sister. Played against the house at both racks, PC and phone size: the discs sit in the rack's windows, a tap on the first and on the seventh column drops a disc there, a lost game lights the four that won. The lights were too big at first: at 0.42 of a disc their glow hid whose discs they were, now 0.24. `R.errors()` empty. Still not tried: two people, a gamepad, a draw.

## The three signs, new (28 Dec 2026, 21:45 ET)
Brady wants them bigger, more legible and drawing attention (`ART_DIRECTION.md`). Kit `ArchiveSigns` out of `art/source/archive/signs.py`: `SignStand` with the marks `card` and `hook`, and `SignGroup`, `SignLike`, `SignPlus`, each hanging from (0, 0, 0). `Placard` of the kit `ArchiveGames` is no longer used.
- **Into a place, once, in Edit:** upload `ArchiveSigns.glb`, `Forge.sort(model, "ArchiveSigns")`, then `require(ServerStorage.CinemaBuilders.HallSigns:Clone())()`. It takes the old notices away itself, and stops before that if the kit is missing.
- **The lamps** are models with the tag `HallSwing`; `Client/Hall` swings them on every screen by itself, the server does nothing. Nobody closer than 110 studs, or reduced motion switched on: they hang still.
- **A fourth one, PLAY CHESS** (Brady, 29 Dec, 04:20 ET: "advertise that u can play chess"): `SignChess`, a knight cut out of one flat outline (`KNIGHT` in `signs.py`), blue glass. It stands left of the group's sign, asks for nothing, and says that you can play alone. The backs of all four lamps were closed with brass by mistake (the rim was a turned piece with lids); `lathe(..., caps=False)` leaves a ring open. Kit uploaded again: 105626073459237.
- **Two of them are large and carry a button (29 Dec 2026, 18:30 ET; Brady: "have a big button ON THE SIGN ... Rather than a thing on ur screen").** A sign with `Ask` in `Files.Signs` (the group, Roblox Plus) is raised with `{ s = BIG }`, 1.6; its lamp is scaled piece by piece, the attribute `At` of every piece with it, or the swing in `Client/Hall` pulls the pieces back together. On the card, two more parts: `Button` (dark metal, a `SurfaceGui` "Face" with `Fill`, `Words` and the key cap `Key`, attribute `Home` = where it rests) and `Press`, an unseen plate as large as the board, 0.08 studs in front of the stand's collision block.
- **Why `Press`:** the stand's `Solid` lies in front of card and button and took every click. A see-through part that doesn't collide is still found by the mouse when `CanQuery` is on, so the plate carries the `ClickDetector`. `Client/Hall` makes the detector (`clickable`), 32 studs (`FAR`) while there is something to ask and 0 when not, and writes the button's face: the words, the key E or X within 12 studs for people with keys, dim when nothing is left to do. E, X and the click all end in `hit`. The line on the screen stays away at a sign with a `Button` (`onSign`).
- **Where the four stand now** (`SPOTS`, since 29 Dec 2026, 22:28 ET; Brady: nothing in the way in front of the spawns): the group at (-17.5, 9.5) and Plus at (17.5, 9.5), turned toward the back row of spawns, 5 studs from the cases of Krampus and the Chupacabra, 26 free between them; further out the menus of a computer's screen would cover them from the far spawns. Chess at (-7.8, 41.5) and the like at (7.8, 41.5), behind the camera of whoever comes in, before the locked doors, turned to the spawns, half a stud from the filing cabinets; closer together one's own body hides them for whoever turns round. A sign can be pressed from 36 studs (`FAR`): the last spawn is 31.4 from the farther one. **Seen in a Studio test copy, 29 Dec, 22:49 to 22:54 ET,** computer and iPhone 17 Pro in the simulator: from the middle and both outer spawns nothing stands in the way and no menu lies over a sign on the computer; all three buttons pressed (the group's from the farthest spawn); the edge at the chess table. **On a phone** the menu covers the Plus sign from the spawns at the far left until one turns.
- **Seen in a Studio test copy, 29 Dec, 18:40 to 18:56 ET, computer, 2047 x 904:** all four from the back-row middle spawn, every line readable, no menu over a large board from there; a click on each button from 17 to 21 studs, also from the side, opened Roblox's own window (the Roblox Plus sheet with its price, the group's window), E within 12 studs too; the button moved in and out; no line on the screen; no errors. **Not seen:** a finger on a phone, a controller (the tool's `ButtonX` did not arrive as a gamepad), the board of somebody who has both rewards ("JOINED"), a Plus member's board.
- **The games' sign has a button too (29 Dec 2026, 20:13 ET; Brady: "Let ppl click on the play chess button and it teleports them to the chess tanle").** `Files.Signs.Chess` has `Ask`, `Press`, `Done` and `Size = 1`: `Size` keeps a sign with a button small (`k = sign.Size or sign.Ask and BIG or 1`). The card carries `Ask = "Chess"`; `Client/Hall` treats it like the other two (`wanted(kind)`: a chair at a table with a game is free), and `hit` sends `"Table"` to `Remotes.Hall`. `Game/Hall`, `asks.Table`: the same checks as sitting down, without the reach; it picks the free chair with the lowest count (somebody across 4, four in a row 2, black 1; the nearer one on a tie), puts the body over the chair and calls `Seat:Sit`. **The tables' edge:** `glow` in `Client/Hall`, one `Highlight` per table model in the ScreenGui `HallEdges`, with `Client/Usable`'s colour. First it was strong and seen from everywhere (outline fully opaque, fill 0.8); Brady at 22:28 ET: "make the chairs and chess table and stuff glow less". Now it begins at 20 studs (`SEEN`), is a line of 0.55 at 12 (`FULL`) and 0.3 at the table whose chair is offered, without a filling. Run `HallSigns` once again in Edit for the new board: a small board with a button has no title line, two lines over a button of 40 % of its height (three lines could not be read from the spawns). **On a phone** the plate "Stand up" lay over one's own king at the chess board; it now stands at the right edge there as at four in a row (`tight`).
- **Where they stand** (`SPOTS`): worked out on paper so that all three are free of each other from the middle spawn at 16:9. Not checked: whether they hide a glass case, what stands at x 13 to 21, and the round tubes' view.
- **The tables' rim, 29 Dec 2026:** `mould` in `archive/words.py` makes the upper faces of the rim look down (the profile runs outwards and back), so from the chair the rim was only a thin black frame round the board. `DoubleSided = true` on the table's own meshes closes it (`ChessTable`, `FourTable`); the mesh itself is unchanged. With a new export: turn the profile's top.
