# A hit that you can feel
Brady, 27 Dec 2026: "Make sure there's some sort of impact when a player is hit vs not being hit ... the player stumbles (even if standing still) recoils or something else, it should feel Like the hit has real Impact."

Until then a first hit was a sound, a scream, a random shake and a red edge. Nobody's body did anything, and from the outside a hit and a miss looked the same.

## What was learned, and what we took from it
| Learned | Where | Here |
|---|---|---|
| A stop at contact, sound and camera only work **together**; without careful tuning of all three a blow feels weak | [University of Washington paper on impact feel](https://faculty.washington.edu/zkwen/articles/lin22features.pdf) | all of them start in the same frame, on `Hurt` |
| Hit stop is a very short pause that makes a blow pop | [PC Gamer on Avowed's combat](https://www.pcgamer.com/games/rpg/if-youve-been-worried-about-avowed-not-looking-punchy-enough-obsidians-combat-designer-has-a-hitstop-animation-superpower-that-might-reassure-you) | the victim's body **and** the arm that hit it, 0.045 to 0.1 s, longer for heavier monsters |
| Some players want hit stop off | [Space Marine 2 forum](https://community.focus-entmt.com/focus-entertainment/space-marine-2/ideas/7565-add-in-game-setting-to-disable-hit-stop-effect) | only poses stand still. Nobody's legs, speed, keys or mouse stop |
| A reaction laid on top of the running animation, in the direction of the blow | [The role of animations in hit effects](https://gamedeveloper.com/programming/the-role-of-animations-in-hit-effects) | `Impact.pose` is laid over whatever the body is doing |
| Camera shake makes some people sick, so it has to be possible to turn it off | [Xbox guideline 117](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/117) | one throw in one direction that comes back to where it was, little random shake, and with Roblox's "Reduce Motion" on hardly anything |

**Our own guesses, not from a source:** every number in `Shared/Impact`.

## How it works
1. **Server,** `Game/Combat.hurt`: works out the way of the blow with `Impact.aim`: away from the monster, plus the way its hand was moving in the row of `Shared/Swings` that touched them. So a sack throws you sideways and two fists from above make your knees give way, without a line for each monster. It goes along with the `Hurt` effect.
2. **Every screen,** `Bodies.hit` and `stepPerson`: the chest is thrown in 0.05 s, the head comes after it, both hold for the stop, swing back a little too far and settle. One arm flies out, the other goes to where it hurts.
   - **Standing:** two steps out, two back. The feet are solved with hip and knee (`stumble`), so they step instead of sliding, whatever the avatar's proportions.
   - **Running:** the legs keep running, chest, head and arms are thrown.
   - **Crouching or climbing:** chest, head and arms only.
3. **The victim's eyes,** `Eyes.hit`: thrown the same way, plus two dips for the two steps. The ears are dull for half a second.
4. **The monster:** its arm stops in them for the same moment (`halt`), and the shock runs into its own view (`Cinema/Hands`).
5. **A miss:** the server sends `Missed`. The body falls after the arm (`over`), the view is pulled along, and there is only air to hear.

**It never moves anybody's real place.** The stumble is only drawn: up to 1.1 studs and back, less at a wall, none at an edge. So speed, escape, reach and hit boxes are what they were.

## Numbers for each monster (`Shared/Impact`)
`power` how far everything goes, `long` seconds until it is over, `stop` hit stop, `step` studs of stumble, `low` dull thump, `air` speed of the whoosh of a miss, `side` how much the way of the arm counts.
| Monster | power | long | stop | step | What it looks like |
|---|---|---|---|---|---|
| Bigfoot | 1.3 | 1.1 | 0.1 | 1 | both fists from above, the knees give way |
| Yeti | 1.25 | 1.1 | 0.09 | 1.1 | run into, bent over backwards |
| El Silbón | 1.2 | 1.1 | 0.09 | 1.1 | the sack sweeps them aside |
| Loch Ness Monster | 1.25 | 1.1 | 0.09 | 1.05 | bent over backwards |
| Wendigo | 0.95 | 0.9 | 0.06 | 0.75 | claws across the body, turned |
| Skinwalker (`Double`) | 0.9 | 0.95 | 0.06 | 0.75 | pulled to the side by the hook |
| Mothman | 0.95 | 0.9 | 0.06 | 0.75 | pushed back and down |
| Chupacabra | 0.85 | 0.8 | 0.05 | 0.6 | small and quick |
| Krampus | 0.75 | 0.7 | 0.045 | 0.45 | the birch stings: sharp and over soon |

## What was tested (27 Dec 2026, my own test copy, El Silbón's map, a bot against me or another bot)
- **The escape is the same.** Four blows, running off at once: after 1.8 s I was 0.5 to 0.9 studs behind the full speed the game allows (27.5), all of it lost in the first 0.2 s while getting up to speed. An earlier run came only 36 studs in 2 s instead of 53. It didn't happen again in the four traced runs and its cause isn't known.
- **Standing still:** the real place moved 0.00 studs.
- **Wall and edge:** at 1.5 studs from a wall 0.2 studs of stumble are left, at 2 studs 0.7, at 4 all 1.1. Towards an edge 0.
- **First person:** thrown about 7 degrees in all, over after 0.4 s, back where it was after 1.2 s.
- **Seen in recordings:** hit and miss from the side, from the victim's eyes and from El Silbón's eyes; a crouching victim; running off right after the hit.
- **The other eight monsters:** only their numbers, played on a standing bot without the monster. Not a real blow by each of them.
- **No errors from our scripts** in the console.

**Not tested:** how it sounds, a phone, Reduce Motion switched on, a victim at a task or in a hiding place, two real players, and this code together with what came into `main` after 00:25 ET.

## For whoever tests this again
- Code run from the Studio tool gets its **own copy** of every module. Swapping a function there changes nothing in the running game, so an "on against off" test made that way compares the same thing twice.
- Without damage: fire `Effect` with `Hurt`, a stand-in model that has a `PrimaryPart` and `CryptidId`, the victim and a direction.
