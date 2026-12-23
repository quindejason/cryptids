# NIGHT REGISTER
## Roblox creative and implementation brief for Claude

Working title • production plan only • read this first, then [Casebook](CASEBOOK.md) and [Build and test guide](BUILD.md). Keep these three files together. The owner wants a Roblox game that feels like stepping inside a short, narrated monster survival video. Use [the supplied TikTok](https://www.tiktok.com/@nullnuclearbr/video/7712187195389431073) for rhythm. This document gives you enough direction if playback is unavailable.

### Instructions for Claude at the start of every session

1. Read the project instructions, inspect the actual Studio place, repository and collaborator inventory. State which case, milestone and acceptance test you are tackling. If asked only to plan, stop at planning. When authorized to build, demonstrate one playable increment at a time.
2. Assume an empty baseplate only until inspection. A second creator is already building maps and monsters. Find their work, preserve it, and agree on who owns each asset. Never overwrite, resize, re-rig or replace their originals silently. Keep a private staging copy. If unavailable, use labeled proxies with matching sockets. Never claim an asset was integrated without opening and testing it.
3. Build **one case at a time**. A case ships a researched creature, rig, animations, location, plot, narrated introduction, rules, objectives, counterplay, scares, selection presentation and ending as a unit. Finish one before starting production on the next. The twenty concepts are a backlog. Shared systems exist to serve the active case.
4. Preserve the decisions below. The remaining numbers, names, years, balancing values, art treatments and team assignments are starting recommendations. Change them with evidence from playtests. Record changes and why. Never silently turn a fictional rule into a claim about a culture.
5. At session end update a short production log recording changed paths and Studio instances, test player counts, results, open defects, missing IDs, collaborator handoff and the next test. Distinguish a local test from a published-server test. Leave publishing, Robux prices and live purchases to an authorized release step.

## The experience to protect

**The promise** — A room full of friends watches the same impossible lineup. The marker passes the thing you feared, the reel nearly stops, then it violently pulls back. One friend becomes that creature. Everyone else has to live through its particular story.

**Owner decisions** — Shared social lobby. Everyone eligible in that server enters together. Exactly one human monster. Increasing personal chances after missed rounds. Stackable paid chances retained until a monster turn, plus a paid choice for the selected player, subject to platform review. Coins for cosmetics. Levels and public gameplay stats. Realistic horror with some stylization. First-person survivors. Place and year, spoken backstory, a reason to be there and a concrete goal. Keep monster exposition out of the opening. Local folklore informs the complete case.

**Recommended defaults** — One place per server, 10 slots, 4 to start in public, 2 in a private test, target 6–8 minutes of active play, 8-minute limit for the first case. No bot pretending to be a friend. Third-person monster with a close over-shoulder camera, first-person survivors, one possible rescue before elimination. No classes or stat upgrades at launch. Support mouse, touch and controller from the first prototype.

### The lobby — a mountain relay station after closing

A storm rattles the glass of a concrete listening station. Warm bulbs light a circular map table. Beyond a thick observation window a row of dark glass cells continues into the rock. Every 20 seconds a relay clicks and one distant cell briefly fogs over. A reel-to-reel deck spools up when enough players arrive. The reel in the window and the full-screen selection should feel like the same machine.

- Face arriving players toward the observation glass. Place the countdown and their current chance above the table. On small screens mirror both in the HUD. Keep spawn to any station under eight seconds walking.
- One side has lockers for outfits, torch finishes and emotes. The opposite wall has player files and an archive of encountered cases. Public player cards are also reachable from the player list. Put optional purchases in a separate clearly marked desk. No purchase window on spawn.
- The map board shows discovered regions, case records and friends' best escape times. It never votes away a monster's intended setting. The waiting room stays accessible to late arrivals with a spectate button and an estimated time to next round.
- Use recognizable materials, believable human proportions, slightly simplified silhouettes, stylized faces and strong color separation. Charcoal steel, amber practical lights, dark pine and cold mist. Save warning red for imminent danger, the reel lock and critical failures. Keep shadow detail visible on a dim phone. Avoid generic neon shops and walls of floating text.

## Beat sheet for one round

| Phase | Starting duration | What each person sees |
|---|---:|---|
| Waiting | Until minimum | Current players, eligibility, AFK toggle, odds preview, cosmetics |
| Intermission | 25 s | Countdown, round info and exact current free weights. Lock AFK and roster at zero. |
| Private assignment | 10 s | Server chooses the role. Selected player gets a private monster menu. Others hear the tape deck prime and receive their survivor role privately. |
| Shared selection | 9.6 s | One authoritative reel for all players. Never identify the human hunter publicly. |
| Case opening | 16–22 s | Location, year, atmospheric shots, story and objective. Monster gets private controls in the final shot. |
| Head start | 12 s | Survivors orient and take first actions. Hunter sees its own lair, cannot scan, damage or move out. |
| Hunt | Case timer | Team progresses, hunter interferes. Timer begins on release. |
| Resolution | 8 s | Show the actual outcome, case-specific last shot, then reveal the hunter's player name. |
| Results | 12 s | Individual outcomes, objectives, rescues, XP, coin breakdown, next chance. Return everyone to the same lobby. |

Use the same phase durations for a paid choice and a random outcome. If a player chose directly, label the sequence “Case reveal” and avoid presenting that result as a fair spin. Keep the monster player's identity secret until results. A public creature reveal and mysterious narration coexist because the audience knows the threat while the characters do not.

## Signature sequence — art, sound and motion specification

The reference uses a **horizontal row of lit glass enclosures**, a fixed central gold line with opposing triangular tips, names above the subjects and a dark red header. The monster glides past center and returns. Later it cuts into a narrated snowy scenario, presents simple survival rules, and pays off a false dawn. Carry over that visual grammar. Build original models, framing, textures, lettering, sound recordings and story beats. The times here are a proposed choreography, not measurements of the source.

**Composition.** Temporarily hide inventory, chat overlay where supported, cursor hints, shop and odds. Use a full-width cinematic stage with a client-only camera. Center the marker at 50% width. On desktop show three complete bays and slivers of neighbors, on portrait one full bay plus both neighbors. Keep subject faces clear of the marker by offsetting poses. Top center carries a restrained embossed NIGHT REGISTER title. Tiny etched case codes sit above localized names. The reveal must be legible on a 360-pixel-wide screen.

**Lighting.** Each chamber has a cold ceiling slit, thin white reflections along curved glass, condensation at the floor, a nearly black backing and a dim side light to outline fur, feathers or wet skin. The center illuminates as a subject approaches. Adjacent bays receive about a third as much fill. Show eyes sparingly. Never use an opaque fog screen to hide missing detail. Test a real local 3D stage against pre-rendered transparent creature plates on mobile. Use baked highlights on plates so the fallback preserves the dark edge and bright silhouette.

**Motion.** The world moves left under a stationary pointer. Express position in chamber spacings. Let W be the winning index on an unwrapped strip. These are control points for a continuous curve.

| Seconds | Strip position | Direction and sound |
|---|---|---|
| 0–0.55 | W−15 | Dim room, breaker clack, tubes ignite in sequence |
| 0.55–1.55 | W−12 | Motor grabs, accelerate from rest to 6 bays/s |
| 1.55–2.55 | W−6 | Hold 6 bays/s, dry metal tick per center crossing |
| 2.55–4.55 | W−0.45 | Slow strongly. Let the winning silhouette become readable. |
| 4.55–5.85 | W+0.72 | Drift past the winner. The next bay seems about to lock. |
| 5.85–6.30 | W+0.72 | Hold just short. Motor dies. Leave only air and glass creak. |
| 6.30–6.58 | W−0.055 | Fast reverse with a pitched mechanical pull and a heavy latch at center |
| 6.58–6.85 | W | One small rebound, then dead still |
| 6.85–8.65 | W | Side bays black out. Hard overhead light reveals the face, one unique idle and signature call. |
| 8.65–9.60 | W | Push in slightly. Match cut the call to a similar sound in the map. |

Use piecewise cubic Hermite interpolation with shared slopes 0, 6, 6, 1.35, 0, 0, 0, 0 at the successive motion keys. Check monotonicity on each leg. Derive the current pose from elapsed server time every frame. No chains of waits, per-frame remotes or random tweens. Place bay i at (i − position) × spacing. Pool five visible bays plus two buffers. Pin the winner and both neighbors before animation. Preload the adjacent subjects first. Prevent consecutive duplicates when possible. With only one finished case use clearly sealed, unnamed archive bays around it and label it a case introduction. Never suggest unavailable cases can win. With two, alternate. With three or more, shuffle bags and rotate their seams to avoid repeats.

**Sound direction.** Layer a low motor, distinct steel detents, glass tension, a brief vacuum before reversal, one latch impact and one creature-specific sting. Pitch ticks gently upward with speed, vary timbre slightly and drop the bass before the latch. Drive each detent by a crossing of an integer in either direction. Suppress extra ticks during the final rebound. If frames skip, play one current tick instead of a burst. Duck ambience beneath speech, keep the latch audible on phone speakers and limit peaks. Caption essential noises with direction. Original or licensed recordings only. Track uploader, asset ID, rights and permissions.

**Accessibility.** Reduced motion replaces travel with sequential illuminated stills, the false stop and one reverse light change. Keep the timing and information identical. Offer reduced scare intensity, individual music/effects/voice sliders, subtitles, larger text and persistent rule cards. No rapid flashes, forced volume spikes, sustained camera shake or forced first-person roll.

## How the story becomes gameplay

Show an understated location and year on black, then a wide landmark, an interrupted ordinary activity, a close-up of what's wrong and a final shot that hands the player control looking toward the first objective. Voice is calm, in the second person, about 35–45 words. One unsettling detail suffices. Localize captions with authored timings. Never force players to decode lore while dying.

Each case needs a different **verb**, a **rule the hunter can exploit**, a **recognizable warning**, and a **decision under pressure**. Teach a rule safely once, then make following it costly. A warning should predict a real mechanic. If the monster can imitate it, give attentive players a second way to tell. A dramatic scripted beat must respect actual player positions, casualties and completed objectives. No cutscene that forces a competent team to lose.

Atmosphere should escalate through changed conditions and sound. Start quiet with a clear sightline to safety. Let the first objective expose something. At midpoint remove a convenience or alter a route. In the final minute force a choice between escaping early and returning for a teammate. Make endings short and specific to survivors, casualties and the case. Keep the next round within reach.
