# The Mongolian Death Worm: "Red Sand"
Gobi Desert, June 1925. **Proposed, not approved.**

**In one line:** the floor is the monster.

**Scrapped by quindejason, 28 Dec 2026, 07:56 ET ("scrap this guy"). Don't build him.** Everything stays here in case he comes back. Body: [`method/builds/death-worm.md`](../../../method/builds/death-worm.md).

## Brought up to the rules of 28 Dec (proposed by quindejason's Claude, wins over the older parts below)
| | Now | Why |
|---|---|---|
| **Moving** | Always under the sand, one steady speed of about 17, only a ridge shows. Can't cross rock or boards. He comes up only to strike or spit | No sprint for monsters |
| **Passive** | Footfall, as below: runners on sand 120 studs, walkers 40, standing still none | |
| **Ability 1, finds: Lie Still** | He stops for 3 s, his ridge sinks away, and then he sees every step taken on sand in the last 8 s as fading rings. While he lies still he can't strike | One ability to find, one to catch |
| **Ability 2, catches: Spit** | As below. It makes standing on a rock for ever a bad idea | |
| **What he can't stand** | The hammering post: a survivor hits it and he hears nothing else for 6 s | |
| **Getting onto rock** | Low ledges are climbed like a vault, slowly without stamina | Nobody jumps |
| **Job 1, anywhere** | Dig up the crew's buried crates. Loud, on sand | Two kinds of task, any order, one spare of each |
| **Job 2, anywhere** | Nail down boards over gaps in the sand. Every finished one is quiet floor for the rest of the round | It keeps "build your own floor" |
| **Last place, one of two** | Wind up a hoist on the cliff and ride the basket out. Heard across the map. On rock, so he can only spit | Not a truck: the Skinwalker already ends with one |

**Too close to the Yeti:** his Snow Burrow is also a moving ridge and a burst out of the ground. For the Yeti it is a short trick, for the worm it is how he always moves. Brady and quindejason should know that before the map is built.

**Biggest risk:** he isn't shaped like a person, so moving, hitting, his own view and the kill all need new code. Try that with plain blocks before anything else.

## The legend
| What the sources say | Status | What we do with it |
|---|---|---|
| *Olgoi-khorkhoi*, ["large intestine worm"](https://en.wikipedia.org/wiki/Mongolian_death_worm). Mongolia's prime minister described it to the explorer Roy Chapman Andrews: like a sausage, about two feet long, no head or legs, deadly to touch. | Attested, published 1926. Andrews didn't believe in it. | No face and no eyes, both ends nearly alike |
| Dark red, [1 to 1.6 m long, as thick as an arm, no visible mouth or eyes](https://www.goodreads.com/author_blog_posts/2809348-the-mongolian-death-worm-a-shocking-surprise-in-the-gobi). Some accounts give one end a set of long points. | Attested in accounts collected by Ivan Mackerle, retold by Karl Shuker | Colour, skin, and the points as its warning |
| Lives under the sand and comes up mostly [in June and July, or after rain](https://www.dawn.com/news/783026) | Attested | The month, and the storm at the end |
| Kills from a distance, by [spitting venom](https://www.livescience.com/46450-mongolian-death-worm.html) or by electric shock | Attested | Venom is its ability. The shock is only a flicker on its skin. |
| Searchers in 1990 and 1992 used a [motor "thumper"](https://skeptoid.com/episodes/344) to draw it out, an idea taken from *Dune* | Attested, modern | The decoy post |
| People shown a Tartar sand boa in 1983 said [it was the same animal](https://en.wikipedia.org/wiki/Mongolian_death_worm) | Likely explanation | Real movement to study |

**We invented:** its giant size, the crew, the sense and every number. **How the story covers the size:** the crew finds two-foot ones, just as the accounts say. Those were the young.

## Why it is fun
Every child already knows the rule from "the floor is lava". It makes strong clips: a friend standing on a crate in the middle of nowhere, refusing to come down.

## Model
- **Outline:** a thick, blind, blunt column rising out of the ground. No jaws on show, no petals, nothing like *Dune* or *Tremors*.
- **Real animal first:** a sand boa's muscle and an earthworm's rings. Then the wrong part: the blunt end **turns inside out like a sleeve**, showing pale folds lined with small hooks. Some real worms push out a mouthpart this way.
- **Skin:** deep, clean blood-red with a few large dark blotches. Smooth, tight rings like muscle under thin skin, with pale sand dusted only in the folds. The inside is pale, almost white, so the turn-out is a shock. Keep brown out of it, or it will look like an old game. A ring of dull bony points lies flat behind the tip.
- **Glow:** it has no eyes, so a faint yellow-white spark between the points is its only light. This bends the "eyes are the only glow" rule, so please approve it.
- **Size:** 26 studs long, 4.5 thick. Usually only 8 to 10 studs show.
- **Rig:** one mesh, 14 bones in a chain, 6 for the mouth, 6 for the points. No fur, so it is our cheapest body to draw. **It isn't human-shaped, so it needs its own movement code.**

## Animation
| Clip | Beat by beat |
|---|---|
| **Burrow** | A low ridge of sand races forward with dust off the top. Tent ropes shiver as it passes under. This is its walk and run. |
| **Surface crawl** | The rings squeeze from back to front in a wave, and only then does the body move. Slow and heavy. |
| **Idle** | A third of it stands upright, swaying, tip tilting like a dog that hears something |
| **Attack: breach** | The sand dimples and sinks in a ring (0.9 s), it bursts out, curls over at the top, drops back in. A slow, high shower of sand. |
| **Spit** | Rises, points stand up one after another (1.0 s), the throat swells, whips forward, sags |
| **Stunned** | Goes rigid and falls like a tree, twitching |
| **Kill, 2 s: "The hole in the sky"** | **0–0.3** the ground drops and you are waist-deep. **0.3–1.2** the points rise all round you like a fence, with stars above. The flare saves you here: it spits you out. **1.2–2.0** the fence closes and the circle of sky shrinks to a coin, then nothing. |
| **What the others see** | A ring of sand sinks, one red loop arches over and slides under. A hat is left on smooth sand. |
| **Reel jumpscare** | **Still:** the bay is empty, just sand. **Loom:** the sand slides down against the glass by itself. **Lunge:** the blunt end hits the pane and turns itself inside out. |

## Abilities
| | What it does | How you know | What you do |
|---|---|---|---|
| **Sense: Footfall** | While buried, it feels anyone **running on sand** within 120 studs and walking within 40, as spreading rings | Loose pebbles start to jump | Stand still, or get on rock, planks or crates. Those are silent. |
| **Attack: Breach** | Comes up under a spot 8 studs wide | The sinking ring, 0.9 s | Step out of the ring |
| **Ability: Spit** | From the surface, an arc of yellow venom up to 45 studs, at people on rocks. 14 s wait. Counts as one hit. | Points stand up, 1.0 s, with a rattle | Move, or get behind something. Rock is never safe for ever. |

Buried it is fast (20) but can't cross rock. On the surface it is slow (11) and easy to flare.

## Map: the red cliffs camp (made up)
A fossil dig below red-orange cliffs, inspired by the [Flaming Cliffs](https://www.amnh.org/explore/ology/paleontology/going-gobi2/going-gobi-roy-chapman-andrews), where 1920s expeditions brought cars, camel caravans and cameras. About 420 x 360 studs.
```text
                     NORTH
     red cliffs ===== the pass (way out) ===== red cliffs
         |                 |  open pan             |
   DIG PIT (giant skull) --+-- rock spine ---- old well
         |                 |                       |
   camp (tents, ger) -- buried truck ------ saxaul grove
                     SOUTH
```
- **Landmark:** a huge half-dug dinosaur skull, lit by two lamps.
- **Mood:** huge sky, violet dusk, lantern-lit canvas, wind, dry lightning far away. It rains only in the last minutes.
- **Islands of rock** 15 to 25 studs apart, with loops round the spine and the pit. The dig pit has wooden walkways.

## Objectives: build your own floor
1. **Find.** Collect the expedition's wooden boards and lay them over three gaps, so there is a quiet road between the rocks.
2. **Fix.** Dig out the buried truck. Digging is loud. A teammate can hammer the **decoy post** far away to pull the worm off, but then the worm goes to them.
3. **Finish.** The rain comes and the worm no longer has to hide. Start the truck and cross the open pan to the pass. The boards you laid decide how much bare sand is left.

**It exploits:** every job makes you step on sand. **Choice under pressure:** boards are limited, so do you pull up the road behind you, with friends still on it? **Alone:** it still works. The truck can be dug by one person, more slowly.

## Opening, about 20 seconds
A camel caravan leaves at sunset, fast, without looking back. A photographer sets a tripod on the sand. A cup trembles on a table. We look back: the tripod is gone, and the sand is smooth.
> "The Gobi. June, 1925. The guides left this morning. They said the summer rain was coming, and that something comes up with it. Your truck is buried, and the pass is north. Stay on the rock. Stay on the boards. Do not run on the sand."

**Ending, last detail:** the truck stops on solid stone and everyone climbs down. A two-foot red worm drops out of the wheel arch and slides away.

## Before modelling
- **Find a Mongolian-language source.** All of ours are in English and retell what local people said. This is the biggest gap on this page.
- Ask a Mongolian speaker to check the name and the guides' names and clothes. The guides are the experts here, never victims or jokes.
- Read the passage in Andrews's 1926 book itself. The scan I opened didn't show it.
- No real expedition members or company names in the game.
