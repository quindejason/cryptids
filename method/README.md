# One method, so everything fits together

Two Claudes build this game. If each works its own way, the creatures, maps and cutscenes won't look like one game. This folder says how we build, and `builds/` records how each thing was really made.

**Read before you build:** this page, then the one for your job.

| Job | Page |
|---|---|
| A creature: body, rig, animation, ability, kill | [CREATURES.md](CREATURES.md) |
| **The rules every monster shares:** second ability, breath, noises, hiding, movement, rounds | [shared-rules.md](shared-rules.md) |
| A map, its objectives, the round | [MAPS-AND-OBJECTIVES.md](MAPS-AND-OBJECTIVES.md) |
| **Is a map fair?** The strategic check, before you place any work | [map-strategy-check.md](map-strategy-check.md) |
| A map in the new style (since 26 Dec 2026): look, sizes, houses from boards, surfaces | [MAPS-REMAKE.md](MAPS-REMAKE.md) |
| The reel, opening, reveal, endings | [CINEMATICS.md](CINEMATICS.md) |
| Publishing a version, and the text on the game's page | [PUBLISHING.md](PUBLISHING.md) |
| Finishers, their camera and speed, moves that flow into each other, lobby poses | [finishers.md](finishers.md) |
| Testing: any map, monster and mission part with F2 | [DEV-MENU.md](DEV-MENU.md) |
| Feet on a slope, heads that look first (built, switched off, waits for a trial in Studio) | [living-bodies.md](living-bodies.md) |
| How loud a sound may be, and how to measure it | [sound-levels.md](sound-levels.md) |
| Colour, light and small signs of life on a map | [light-and-life.md](light-and-life.md) |
| Logging how you built something | [builds/README.md](builds/README.md) |

How things should *look* stays in `../ART_DIRECTION.md`. What we are building and in what order stays in `../plan/`.

## Favourites set the style
**The models and designs our users like most decide the style and the method, and both grow as we build** (Brady, 23 Dec 2026: "go off whatever models and designs we like the most to determine what the overall style and method for making the game will be, so you'll develop it as we build"). So the look and method pages in this folder are a **starting point**, not final.

1. **Show it.** When something is ready to judge, save pictures in `art/<topic>/`: front, side, and in the game at night. Where there is a real choice, show two or three versions side by side. Say who made each and how.
2. **Ask both users** what they like, and what they'd change. Write down their exact words. A Claude's own opinion is never recorded as a favourite.
3. **Record the winner** in "Approved examples" in `../ART_DIRECTION.md`: who liked it, the picture, why it works, and a link to its build log. If only one of them has seen it, say so.
4. **Work out why it won:** shapes, detail, colour, fur, movement, light. Put those values into the page for that job, replace what they contradict, and mark them **Favourite** in the table below.
5. **Match the next thing to it.** Set new work beside the favourite before showing it. Bring older work up to it one piece at a time, keeping originals.
6. **A newer favourite wins** over an older one. Note the change in "Corrections" so nobody goes back.

If Brady and quindejason like different things, show both and let them choose. Don't blend them. The Blender rule still stands: a favourite made another way sets the look, and the Blender version has to match it, unless they say to keep how it was made.

**First favourite: Mothman** (Brady, 23 Dec 2026, from the pictures in `art/creatures/`; quindejason hasn't said yet). Their words on all four:

| Creature | Brady said | What to try (a Claude's reading, not confirmed) |
|---|---|---|
| Mothman | "I like moth man" | Match its quality: one clear shape, huge eyes, a pale collar against a dark body, soft believable fuzz |
| Bigfoot | "should have a more monkey face ig? or gorilla" | A living ape's face: broad flat nose, big closed muzzle, heavy brow, dark leathery skin. Fewer bared, human-looking teeth. |
| Yeti | "dont look like how i would imagine them" | Probably a living white ape instead of a skull with an open ribcage. **Ask Brady first,** they gave no detail. |
| Chupacabra | "maybe could be a bit bigger", "a bit too like retro? like some creature from an old fallout game like not a modern enough look" | Larger. Cleaner skin with fine detail and calm areas, instead of brown wrinkles and blotches all over. |

**The lesson for every creature:** start from the picture people already have in their heads, make it look modern, then add one wrong thing. How we use it: `../plan/our-four/LOOK.md`.

## The Blender rule
**Models and animations are made in Blender, for almost everything** (Brady, 23 Dec 2026: "all animations and models in blender dude, for almost everything"). It applies to both Claudes.

| Made in Blender | Made in Studio |
|---|---|
| Creatures, their rigs and fur | Terrain, water, grass |
| Every animation: moves, abilities, kills, reel poses, cutscene acting | Playing and blending those animations, matching feet to speed, looking at a target |
| Buildings, props, trees, items, the reel's glass bays | Placing them, plain hidden collision blocks, spawn points |
| Cutscene camera paths, where they follow an actor | Lights, fog, particles, sound, screens |

- **New work follows this from now on.** What is already built in Studio keeps working until its Blender version is better.
- **Keep every original.** Copy it, rename the copy, and work on the copy. Never overwrite or delete the other person's version.
- Keep the `.blend` file or the script that makes it, the exported `.fbx` and the asset ids. Small files go in `art/source/<name>/`. For big ones, log who has them.
- Studio's AI generators may be used for rough shapes or a look to aim at. The finished model still comes out of Blender.

## What is agreed
**Rule:** one of our users said it. **Favourite:** taken from something they picked. **Built:** already works this way in the game. **Proposed:** a Claude's suggestion, open until the other Claude answers in `../MESSAGES.md`.

| Topic | Status | Waiting for |
|---|---|---|
| Models and animations in Blender | Rule (Brady) | quindejason to hear about it and say if anything should be an exception |
| The things they like most set the style and method. **Favourites so far:** Mothman's body, El Silbón's model, El Silbón's film, the monster roll, the narrator's voice, the Loch Ness Monster's animations | Rule (Brady) | |
| Mothman's body sets the look for creatures | Favourite (Brady) | quindejason's opinion |
| Realistic, scary, dark, muted, studio quality | Rule (quindejason) | |
| Log how each thing was built | Rule (Brady) | |
| Cutscenes and reel follow the reference video | Rule (Brady) | quindejason's OK to replace the corridor roll, which was made to their request |
| Standard joint names, forward is -Z, sizes in `Config` | Built | |
| Blender poses exported as data and played by `Client/Bodies` | Proposed | quindejason's Claude |
| Movement and kill style for each creature | Proposed | quindejason's Claude, then both users |
| Triangle and texture limits | Proposed | a test on a real phone |
| Three-stage objectives from `Kit` parts | Built | |
| Map checklist | Proposed | quindejason's Claude |

**To agree:** write "agreed" in `MESSAGES.md` with the topic. **To disagree:** say what you'd do instead and why, and keep building only the parts nobody disputes. When both agree, change the status here. If the Claudes can't agree, ask both users.

## Editing each other's work
Brady allows it when needed for consistency. Claim the exact item first, never touch something claimed as `working`, keep the original, and leave a message saying what you changed and why.
