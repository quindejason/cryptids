# Build and test guide for Claude

Companion to [the brief](START-HERE.md) and [casebook](CASEBOOK.md). This is a design contract, not executable code. Check current Creator Hub documentation and the actual place before selecting APIs. Use Luau with strict types for shared contracts. Avoid introducing a framework or a second source of truth until the team agrees on its workflow.

## 1. Collaboration before construction

Make an inventory with one row per map, rig, animation, sound, texture, script and UI package. Record owner, editable source, version, Roblox ID, uploader, permission status, scale, orientation, dependencies, completion, known issues and who changes it next. Get a snapshot before any migration. Keep unreviewed imported scripts disabled in staging. Inspect the creator’s intended scale and pivot. Supply adapters instead of requiring a rebuild whenever possible.

| Area | Proposed responsibility | Handoff |
|---|---|---|
| Creative direction and release | Owner | Selects tone, approves reference sheet and final footage, owns live price and publishing decisions |
| Existing maps and creatures | Friend, subject to actual scope | Exports original mesh and editable source, skeleton and pivot notes, collision sketch, animation list and IDs |
| Integration | Claude when authorized | Implements runtime, tools, interaction sockets, UI and tests in copies. Reports precise art gaps. |
| Case approval | Both creators | Walkthrough in both roles on phone and desktop with recorded defects |

If the friend has only a monster, prioritize its matching world after research. If only a map, establish which local legend fits before attaching a monster. If multiple pairs exist, score each 0–2 on map readiness, rig readiness, evidence quality, playable objective and technical risk reversed. Start with the highest total, breaking ties in favor of lower integration cost. Do not spread implementation across the remaining pairs.

Keep one editor per asset branch. If using Team Create, assign separate staging folders and a named integrator. If the team already uses Rojo, map ownership explicitly so a sync cannot replace Studio-only art. Use the intended experience owner for asset publication and verify playback in a private published test using a non-owner account. Keep test saves and products separate from production.

### Art acceptance checklist

- Map supplied as one Model with a documented pivot, clean anchored shell, separated props, simple collisions and marked interactive pieces. Document stud scale, streaming boundaries, spawn elevations, no-go volumes and playable bounds. Can the largest creature turn in the doorway and traverse both sides of every required loop?
- Creature supplied with neutral pose, consistent forward direction, stable root, named bones or joints, camera anchor, foot contacts, attack sockets, audio emitter and selection pose. Separate visual mesh from authoritative collision shape. Check rig height against the environment. Preserve intended asymmetry and gait.
- Require idle, alert idle, walk, run or equivalent traversal, turn, start, stop, attack windup/contact/recovery, miss, each ability, stun or interrupted state, reveal, execution, victory and defeat. Include water, flight, crawl, landing or split-form transitions only when used. Author a matching victim pose or camera for each elimination. No generic replacement left in a released case.
- Name animation markers consistently, e.g. FootL, FootR, Windup, Impact, Release, Recover, CameraCut. Use them for synchronized sound, dust, UI and camera. The server uses authored timing windows and validates contact independently. Test speed changes, interrupted tracks, death during an ability, transition blending and varying frame rates.
- Export a low-detail mesh or rendered plate for the reel. Keep readable eyes, limbs and profile at thumbnail scale. Compare the silhouette with the research sheet in neutral light before hiding it in fog. Check skin deformation, foot sliding, floating props, reversed normals, camera clipping, audio falloff and texture memory.

## 2. Suggested Studio layout

```text
Workspace
  Lobby                       persistent social space
  ActiveRound                 one disposable map and live actors
ReplicatedStorage
  Shared
    Contracts                 types, phase names, result enums, input actions
    PublicCases               names, reveal art, caption keys, public timing
    Presentation              reusable UI, audio cues, camera curves
  Remotes                     narrow request and notification channels
ServerStorage
  Cases/<CaseId>
    Map, HunterRig, Props, ServerDefinition, Objectives, Abilities
  Staging                     reviewed imports excluded from live registry
ServerScriptService
  Bootstrap
  Services
    Round, Roster, RoleDraw, CaseRegistry, MapRuntime, Objective
    Combat, Ability, Extraction, Profile, Purchase, Reward, Metrics
StarterPlayer/StarterPlayerScripts
  ClientBootstrap
  Controllers
    Phase, Input, Camera, Reveal, Story, HUD, Audio, Spectate, Settings
StarterGui
  LobbyUI, RoundUI, ResultsUI, AccessibilityUI
SoundService
  Music, Ambience, Effects, Speech, Interface
```

The names above describe responsibilities. Start small and split modules when a second case needs a reusable boundary. Never put unrevealed draw data, private monster choice, receipt handling or authoritative combat in replicated modules. Any replicated content may be inspected. Keep surprise details server-side until needed.

### Case interface

- Stable lowercase case ID and schema version, enabled flag, supported player range, measured memory tier, duration, location, year, localized display name and release revision.
- Art references include map template, hunter template, collider dimensions, rig adapter, movement profile, animation catalog, ability cue assets, reveal plate, unique sting, environment settings and fallback art.
- Story references include ordered camera sockets, shot duration, narration asset, caption timecodes, objective summary, rule cards, conditional beats and ending variants.
- Gameplay data includes spawn sets, required socket counts, item types, objective graph, interaction range and hold duration, active ability definitions, counterplay, extraction and resolution logic.
- Lifecycle methods conceptually cover validate, prepare, intro, start, player exit, objective change, resolve and destroy. Pass a round context containing the ID, participants, server clock, cleanup registry, scoped events and interfaces. No case can directly grant currency, alter the role queue or leave persistent Lighting changes.
- Validate IDs, assets, graphs and sockets on startup. Reject cycles in required objectives, missing outcomes, unsupported rigs, duplicate IDs, impossible role counts or out-of-bounds points. Disable just the broken case and surface a development report. At zero valid cases keep the lobby safe, disable purchases and report why.

### World authoring conventions

Use CollectionService tags and attributes or a documented equivalent. A socket is an invisible author-marked position or volume. Give each a stable unique ID. Set anchor, collision, query and visibility intentionally. Keep a developer-only overlay to draw IDs, reach radii, paths and zone borders.

| Tag | Required data | Validation |
|---|---|---|
| CrewSpawn / HunterSpawn | SpawnId, Group | Enough distinct safe spaces, no immediate mutual sight |
| StoryCamera | ShotId, aim target, field of view | Clear framing and fallback when streamed out |
| ItemSocket | SocketId, ItemKind, Region | On reachable floor and compatible with the correct item |
| Workstation | NodeId, Region, interaction radius | Matches graph and usable from a legal standing point |
| ExitZone | ExitId, capacity, facing | All supported avatars fit, multiple approaches |
| AmbienceZone | ZoneId, cue, priority | Boundaries crossfade without restarting loops |
| HunterAction | ActionId, ability type | Validated landing, no critical route lock |
| RecoveryPoint | Region, safe transform | Dropped objective items recover here if unreachable |

Keep world markers relative to the map pivot. No literal Workspace paths buried in ability code. Validate after cloning. Run map preflight before role commitment. If content fails later, abort cleanly, restore reserved entitlements, remove broken content from rotation and show a short neutral explanation.

## 3. Round orchestration and networking

**Single authority.** One server loop owns phase transitions and deadlines. Every transition has an entry action, expected events, timeout, cancellation and exit cleanup. A fresh unique round ID scopes every message, timer, animation callback and spawned object. Reject stale requests. Use a deterministic test clock for boundary tests.

1. Wait for loaded profiles, active players and valid cases. Players can opt out before lock. Do not allow a profile load failure to create a blank replacement. Mid-round joins wait in the lobby. Only queued players can be selected.
2. Lock participants and available cases. Snapshot eligible weights and outstanding credits. Choose one human on the server. Offer the private choice from validated content only. Resolve the case and prepare its cloned map. Delay the shared start briefly if needed, with a timeout and compensation path.
3. Send the whole strip order, index, case revision and an absolute server start time slightly in the future. Use Workspace:GetServerTimeNow() for common presentation timing. Keep the outcome independent of frame rate. A late client samples the current pose and skips expired sounds. Show a fallback still if a model fails. Never let a client veto the result.
4. Stage characters and stream the opening area while the reel runs. Keep the physical map away from the lobby. Freeze gameplay until the shared deadline. A player skipping narration gets captions and waits for the same start. Do not reveal the hunter's spawn through camera shots.
5. During the hunt keep a server table of live states, installed items, assignments, cooldowns, extraction deadlines and outcome flags. Check victory after each relevant change and timeout. Resolve once. Queue persistent rewards once per participant. Return characters to the lobby even if a client ignores results.
6. Disconnect signals, cancel delayed work, stop sound and tracks, release input and camera locks, restore cursor, field of view, zoom, avatar visibility, UI and environmental state. Destroy the disposable world and reset tracking. Repeat a 20-round soak with no accumulating listeners, maps, UI or audio.

**Request examples.** Client sends InteractBegin(roundId, socketId), InteractEnd(roundId, actionId), AbilityIntent(roundId, slot, aimDirection), ChooseCase(roundId, caseId), or ReadyForPresentation(roundId). Server replies with state snapshots, versioned changes, cue events, private errors and results. Send direction and intent only. Validate participant, phase, role, alive state, elapsed time, request rate, input bounds and finite numbers, distance, line of sight, inventory, ability ownership and cooldown. Never accept a client-supplied target hit, elapsed hold, XP, price, balance, result or chosen human.

**Interactions.** A server-issued action ID reserves a unique item. Recheck distance, obstruction, state and duration during a hold and at completion. Release on movement out of range, down, disconnect, cancellation or phase change. Resolve races once. Carrying an item has one authoritative owner. Drop it on the nearest valid surface on exit. If lost outside bounds or unreachable, move it to a verified recovery point and alert the crew. Never spawn duplicate keys.

**Recovery.** If a hunter leaves before release, void the pending selection, return reservations and restart with the remaining roster. At fewer than four before release cancel. After release a hunter disconnect ends in a no-contest with earned contribution rewards. Never convert a survivor mid-story. After release continue if crew remain, scale future work if necessary, and avoid hard requirements for two living players. Explicit server failure credits a consumed paid benefit once where the game could not deliver the turn. A voluntary quit after a playable release counts as the turn. Prevent repeat claims.

## 4. Movement, combat and controls

| Action | Keyboard/mouse | Controller | Touch |
|---|---|---|---|
| Interact / rescue / board | E | X | Context button with progress |
| Sprint | Shift | Left stick click | Toggle beside movement |
| Crouch | C | B | Crouch toggle |
| Flashlight | F | D-pad up | Torch icon |
| Ping | Q | D-pad left | Tap marker |
| Attack | Primary click | Right trigger | Large attack button |
| Abilities 1 / 2 / 3 | Q / E / R | Left trigger / RB / LB | Three cooldown icons |
| Rules / goals | Tab or remappable journal key if reserved | D-pad down | Objective header |

Only show controls for the current role. Respect system-reserved bindings, safe insets, input switching, remaps and left-handed layouts. Keep jump contextual or disabled unless traversal requires it. No hiding essential controls behind hover.

**Survivor.** First person, clear reticle and limited visible hands. Begin with walk 12, sprint 19 and crouch 7 studs/s. Six seconds of continuous sprint, two-second regeneration delay, eight seconds to full. Walk remains viable at zero stamina. Avoid permanent speed loss on injury. Torch can be dimmed to hide. No compulsory head bob. Contextual pings convey item, danger or assistance without voice chat. Rate limit and expire pings.

**Hunter.** Start with camera 7 studs behind, 2 to the side and 2 above a rig-specific anchor. Allow shoulder swap and use collision checks to pull inward at walls. Validate attacks from the body. Test corners for unfair vision. Keep the head and attack telegraphs visible. Prototype Bigfoot at 15 studs/s pursuit and 10 stalking. Give other cases their own movement curves. Evaluate first-person hunter only after measuring clipping, aiming and nausea on each rig.

**Damage.** Healthy → injured → downed. After a hit allow 1.6 s damage immunity and a brief escape burst. Downed crew can crawl slowly and ping. A teammate can complete a four-second rescue within 25 seconds. Rescue returns the player injured with four seconds of protection that ends on objective use. A second down or first bleed-out eliminates. No indefinite pickup loop. If no active rescuers remain, settle immediately. Tune the bleed clock to slow or pause when the hunter camps within 15 studs with no other mobile crew nearby, with a maximum extension of 15 seconds. Track this in tests.

**Scares.** An elimination triggers a unique 1–2 second victim-only sequence matched to the actual monster, with a corresponding world animation. No global cutscene or stun for bystanders. A brief killer recovery is server-timed. Use one camera owner at a time with priority elimination, intro, gameplay, lobby. End immediately on cleanup. Survivors spectate living crew only, with no free camera, hunter vision or private objective information. Do not promise external voice chat can be prevented.

**UI.** Top left holds one active goal and a collapsible list. Top center has time and critical event prompts. Bottom left shows injury and stamina. Bottom right holds actions and carried object. A peripheral sound caption can identify direction without giving exact distance. Show the hunter remaining crew, ability cooldowns and only authorized sensory clues. Use text and shape alongside color.

## 5. Role draw and monetization

### Keep the two draws separate

The first draw selects a **person**. The second picks a **case** for that person. A player can earn a turn without spending anything and can roll every enabled monster for free. The choice credit only controls which already-available case runs. Every monster must be balanced as a playable role. Never tie stronger damage, speed, extra lives or better statistics to payments.

**Free draw.** Let m be eligible missed rounds and b be applicable paid stacks. Trial weight w = 10 + 2m + 5b. Free chance is computed with all b set to zero when paid features are disabled. Each player’s probability equals their own weight divided by the sum across the locked roster. Draw one uniform integer from 1 through the total server-side, walk a stable list accumulating weights, select the first cumulative sum reaching the integer. One draw only. No secret rerolls or hidden previous-hunter exclusion. The chance relative to unchanged opponents rises with each miss. Actual percentages can fall when the roster or others’ weights change.

| Example locked roster | Misses | Stacks | Weight | Probability |
|---|---:|---:|---:|---:|
| A | 0 | 0 | 10 | 15.625% |
| B | 2 | 0 | 14 | 21.875% |
| C | 5 | 0 | 20 | 31.25% |
| D | 0 | 2 | 20 | 31.25% |

Total 64. Intervals 1–10, 11–24, 25–44, 45–64. One further stack for A changes A to 15/69, about 21.739%. A stack adds weight, never a flat five percentage points. Show changing odds in the lobby with a clear “current roster” label. Display precise values with an accessible breakdown. Handle rounding consistently.

- On a valid hunt release, clear the selected player's missed count and consume only the applicable stacks in the locked snapshot. Increment other eligible participants once. AFK, lobby spectators, early departures before release and canceled starts earn no change. Rejoining must never reset stored misses or paid stacks.
- Retain stacks across every loss, logout, server hop and ordinary update. No expiry. Purchases confirmed after lock apply to future turns. Use unique credit IDs or a monotonically increasing credited and consumed count. Never zero the live balance to consume a snapshot.
- Proposed soft sales limit of three active stacks per person during testing to evaluate fairness. This is a design option for owner review. Honor every valid paid receipt even if concurrent receipts exceed the shop limit. Never silently discard paid balances. Simulate unrestricted stacking too.
- For random cases, start uniform across playable cases. When three or more are available, omit the previous random result for one free roll. A direct choice can repeat. Publish the actual pool in the UI. With one case remove choice sales and use the introduction sequence.

### Paid odds — launch gate

[Roblox paid random items guidance](https://create.roblox.com/docs/production/monetization/paid-random-items) addresses probability modifiers such as luck boosts for paid random virtual items. A temporary player role is a classification question. Do not assume it is exempt or that a disclosure alone permits the feature. Build the full free path first. Keep real-money role boosts behind a server-controlled switch defaulting off until current platform guidance establishes how this particular mechanic can be offered.

If applicable, obtain per-player policy information on the server via [PolicyService](https://create.roblox.com/docs/reference/engine/classes/PolicyService). Respect ArePaidRandomItemsRestricted and applicable region rules. On lookup failure or restriction disable the paid random interaction on both ends. Preserve unusable purchased balances. Do not allow alternate currency, gifts or external sales to bypass restrictions. Determine whether mixed lobbies can support the mechanic fairly and lawfully before enabling it. Until answered, run free-only draws for affected lobbies and clearly mark balances as parked.

If permitted and applicable, provide actual numerical outcomes before purchase, show the changed odds after a modifier, and explain what happens on roster changes and when a stack is spent. If stable odds cannot be disclosed with a moving queue, do not sell the boost against speculative odds. Review a locked-roster offer or leave this product off. If blocked, retain free rising chances and sell only approved deterministic products. Do not silently replace the owner's feature with a different paid mechanic.

### Direct choice

Sell a durable single-use “Choose my next monster” credit through the lobby and allow the selected player to buy during private assignment where supported. Show the full price retrieved from Roblox, included cases, current balance and explicit timing. No default spending. Selected player picks a specific thumbnail and confirms. The server rechecks role, case availability, token and deadline, then reserves one credit. If the menu expires without confirmed choice, draw normally and leave the token intact. A late receipt always banks a future credit. Never pause the server indefinitely for checkout. Spend only after the requested hunter becomes playable. Explain these terms before prompting. Disable checkout if the available pool cannot support a meaningful choice.

### Purchase integrity and persistence

Use repeatable [developer products](https://create.roblox.com/docs/production/monetization/developer-products) for consumable credits if cleared. Use one server-side [MarketplaceService.ProcessReceipt handler](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService#ProcessReceipt). A purchase prompt closing is never proof of payment.

1. Resolve an allowlisted product ID and intended player. If delivery cannot safely occur yet, return NotProcessedYet and log the reason. Maintain handlers for retired products. Never acknowledge an unknown product without resolving delivery.
2. In one durable per-profile update, check the receipt purchase ID, grant exactly once and persist its processed marker with the balance. A repeated durable receipt returns PurchaseGranted without granting again. Keep update callbacks free of external effects. Do not erase deduplication history casually. Monitor size and design migration before limits are reached.
3. Return PurchaseGranted only after durable success or confirmed earlier delivery. Test retries, concurrent servers, shutdown, disconnect and failures around each write. Do not mix stale full-profile saves with receipt updates. Use session ownership and a single serialized profile writer. Reference [Roblox player data and purchasing guidance](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing).
4. Reserve paid uses by round ID first. Persist the release decision and reconcile incomplete reservations after crashes. If delivery cannot be established, favor restoring the credit once. Make commits, releases, compensation and result grants independently idempotent. Multiple player keys do not form a single transaction. Simulate partial writes.
5. Show a transparent ledger in the shop with active stacks, future credits, when they apply and the last consumption. Never expose another player's spending. Use mock products until all tests pass, then an authorized private validation path. No real purchases during ordinary testing.

## 6. Progression and public stats

Profile schema should contain schemaVersion, revision, XP, coins, cosmetic inventory and loadout, misses, boost credits, choice credits, receipt records, reservations, processed round results, gameplay totals, per-case records and settings. Store stable IDs. Derive level from XP. Treat lifetime totals as durable and round state as temporary. Use [DataStoreService](https://create.roblox.com/docs/cloud-services/data-stores) with safe retries, staggered autosaves, disconnect and shutdown flushing, tested migrations and a recovery plan. A load failure means a retrying spectator session with spending disabled.

**Trial economy.** A completed active round gives 20 coins and 50 XP. Crew earn 5 coins and 15 XP per distinct objective contribution or rescue, capped at four, plus 20 coins and 40 XP for escaping. Hunter earns 5 coins and 15 XP per distinct downed victim up to four, plus 20 coins and 40 XP for preventing all escapes. Both max at 60 coins and 150 XP. No rewards for toggling the same lever or farming repeated hits. Keep earned elimination rewards available if a player leaves after death. Test AFK detection against legitimate hiding. Never require constant movement.

Level 1 starts at zero. Trial XP to advance from level L is 200 + 50 × (L−1). Level rewards are cosmetic and commemorative. Try starter cosmetics around 150 coins and showcase variants around 900. Review actual earning time. Match silhouette, brightness, footsteps and hitboxes across skins. No camouflage advantage, hidden tells or misleading monster sounds.

**Public file.** Search by current server player list and show level, completed rounds, crew escapes and attempts, hunter wins and turns, rescue count, eliminations, most played case and per-case results. Define a hunter win as zero escapes in a completed contested round. Display denominators and use a dash for zero attempts. Keep balances, purchase history, odds stacks and private settings confidential. Exclude canceled, solo debug and exploit-test rounds from records.

## 7. Build order with exit criteria

| Milestone | Deliverable | Do not advance until |
|---|---|---|
| 0 • Inventory | Collaborator manifest, active case evidence sheet, style frames, scale rig, test place | Ownership, variant, location, objective and main unknowns are documented |
| 1 • Private loop | Gray lobby, roster, weighted draw, one test map, return and reset | Four clients see exactly one hunter and complete three back-to-back rounds |
| 2 • Signature reel | Original stage with proxy art, false stop, snapback, synchronized audio, still fallback | Same winning index across clients, including slow loading and reduced motion |
| 3 • Complete graybox | Active case map, graph, kit, attacks, rescue, extraction, endings | Both sides can win. No stranded items, mandatory duo locks or unavoidable spawn kills |
| 4 • Case art | Friend's reviewed map and rig, custom animation suite, narrative, audio, elimination and lighting | Published private test confirms asset rights, mobile readability, camera and sound on all roles |
| 5 • Persistence | Coins, XP, cosmetics, public stats, free odds and mock paid credits | No duplicate receipts, lost balances, stale saves or double results in failure tests |
| 6 • Next case | Repeat research through acceptance for one additional case | Existing case works unchanged. Only genuine shared needs enter core services |
| 7 • Pilot | Three complete cases, lobby polish, content review, analytics and rollback rehearsal | Each case meets quality gates. Unapproved products remain disabled |

### Verification matrix

- **Math** — Test interval boundaries 1, 10, 11, 24, 25, 44, 45 and 64. Simulate 100,000 fixed-roster draws per sample, compare with expected values and investigate differences beyond four binomial standard errors. Simulate consecutive sessions separately with growth, churn and stacked purchases. Measure median and 95th percentile rounds between turns.
- **Network** — Test 2 in debug, then 4, 6 and 10 players. Add varied latency and late joins at every phase. Confirm no duplicate choice, two hunters, diverging reveals, replayed interactions or late hits. Confirm client clocks converge near the snapback, initially targeting under 150 ms visible difference after preload.
- **Map** — Check every spawn, randomized socket combination and interaction as both smallest and largest supported characters. Test line of sight, last-player paths, blocked exits, recovery, streaming and all endings. Time a competent solo objective run against the case timer.
- **Combat** — Test two targets in one arc, walls, moving doors, high latency, canceled rush, rescue interrupted, immunity, simultaneous lethal damage and boarding, reset and disconnect. Process already-confirmed boarding first, then server event order, then expiration. Never trust client timestamps to backdate an action.
- **Economy** — Replay a receipt, deliver a receipt after selection, fail persistence before acknowledgment, simulate overlapping sessions, cancel before release, crash during release and change eligibility while balances exist. Reconcile each balance against a known ledger.
- **Performance** — Target stable 30 FPS on the chosen low-end phone and 60 on representative desktop. Measure actual device memory, frame time, draw calls and join latency. Use [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) and [instance streaming](https://create.roblox.com/docs/workspace/streaming). Keep only the active case in Workspace. Preload essential assets selectively. Avoid loading twenty hero rigs for a reel. Profile server memory as the catalog grows.
- **Accessibility and content** — Verify no-audio, captions only, reduced motion, lowered jumpscares, touch-only, gamepad-only and high contrast. Review final scares, fear and violence against [Roblox content ratings](https://create.roblox.com/docs/production/promotion/content-ratings). Complete the questionnaire honestly from finished footage. No guaranteed rating. Use stylized non-graphic eliminations.
- **Balance** — Record case version, population bucket, first contact, time to first objective, time to first down, objective bottleneck, rescues, exit fraction, no-contests and hunter wins. Separate a team win from the proportion of individuals escaping. Initial hypothesis 35–55% of crew escape across comparable matches. Break down by skill and party size. Do not tune from a handful of rounds. Change one variable, log the result and retest.
- **Release** — Save a known-good version, asset manifest and reversible config. Test disabling one case and each paid feature without corrupting profiles. Keep a no-purchase fallback. Hold any case with a reproducible softlock, wrong role, inaccessible objective or unlicensed dependency.

## 8. First authorized implementation session

Report the current project state and collaborator inventory. Choose the first case with reasons. Begin its research dossier and a blockout sketch. Define the acceptance test for a four-client loop. When building is authorized, implement only the smallest playable slice that moves toward that test. Return paths, what a tester can do, evidence, remaining gaps and the next step. Do not generate twenty maps, sell products or publish as part of that first session.
