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
