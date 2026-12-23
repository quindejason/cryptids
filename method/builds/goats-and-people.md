# Goats, and the people in the opening films

- **Made by, and when:** quindejason's Claude, 23 Dec 2026
- **Status:** in the Studio place. The goats walk around in the chupacabra scenario. The people only appear in the opening films, which are being built now.
- **What our users said about them:** nothing yet. They haven't been shown.
- **Goal:** the game's old goats were blocks, and the films need real actors with faces, clothes of the year and a lantern in their hand.
- **Tools:** Studio's generators, then code (`ServerStorage.CreatureBuilders.Goats` and `.People`, exported to `scripts/`). No Blender.

## Goats
1. `generate_mesh`, one piece, standing on four straight, separated legs with the head up. The two that won:
   - *Grey:* "A realistic thin ranch goat standing straight on all four legs, legs slightly apart and vertical, short rough coat, bony hips and ribs, knobbly knees, split hooves, two backward curved ridged horns, long drooping ears, small beard under the chin, short tail, head raised looking forward, highly detailed, photorealistic"
   - *Brown:* "Realistic brown and white spanish goat, full body, standing still on four straight separated legs, lean body, shaggy hair along the belly and neck, curved horns, floppy ears, goatee beard, detailed face with dark eyes, photorealistic animal model"
2. The avatar setup only knows two legs, so `Goats.build()` gives them bones itself: four legs of two joints, neck, head, ears and tail. The joints were read off the models by hand and are in `Goats.Kinds`.
3. `Client/Herd` moves them: planted hooves, walking, grazing, lying dead.
4. **When the cryptid comes within 52 studs they freeze and all stare at it.** Survivors can use that as a warning. This is our own idea, not something a user asked for.

| | Mesh | Colour | Roughness |
|---|---|---|---|
| Grey | 134443810287107 | 131153193041421 | `Extras.Matte` |
| Brown | 138642283050785 | 103197882281051 | `Extras.Matte` |

## People
A rancher (1940), a driver (1966), two loggers (1958) and a climber (1951), in `ReplicatedStorage.People`.
1. `generate_mesh`, one piece, 20,000 triangles, 4.4 x 6.2 x 1.8. **The wording decides everything.** "Film character", "lumberjack", "hard hat" and "helmet" gave cartoon toys. This frame gave real people:
   > Photorealistic photogrammetry scan of a real (who, year), gaunt face with stubble, small realistic eyes, (clothes), real human anatomy eight heads tall, slim, AAA horror video game character, standing in A-pose, arms straight and away from the body, legs slightly apart, empty open hands
2. `generate_texture`, Quality, on that mesh with its own layout kept: "Realistic photo textures of (who, year): (face), (every piece of clothing and its cloth). Muted natural colours, dirt and wear". For the climber, say "no skin visible anywhere" and name the goggles and scarf, or it paints a face over them.
3. `auto_setup_avatar`, Development, extra joints on, front angle aligned. 3 to 5 minutes each.
4. `People.build("Rancher")` puts the painted skin on the rig, makes it the right height, and marks where a thing sits in each hand.
5. They move with the same engine as the cryptids: `Moves.Person` has the walk and the poses (lantern held, lantern raised, flashlight, cold, fear, sitting, laughing).

| | Colour | Roughness | Height in studs |
|---|---|---|---|
| Rancher | 140266568909479 | 106861764069581 | 5.75, hat included |
| Driver | 86953561945329 | 128384197983544 | 5.95, hat included |
| Climber | see the skin in Studio | | 5.85 |
| Logger | 126887418308479 | 72191084215456 | 5.7 |
| Second logger | 111538660421052 | 109098017776415 | 5.7 |

## Checked
- Goats: walking, grazing and staring, in the editor. **Not yet in a running game.**
- People: standing, walking, holding a lamp and backing away, in the editor.
- Not checked: that players see their skins (some skins are plain white in a running game, see `creatures.md`).

## What went wrong on the way
- Parts made from an edited mesh have bones inside the mesh but no `Bone` objects. Create those yourself, with the same names and places (`Goats.bones`).
- The avatar setup puts a person's pivot at the feet, not in the root part. Placing them by their root then lifted them a full body length into the air. `People.build` resets `PivotOffset`.
- The generators refuse to run during a playtest.
- Too many skins at once: error 429, "Rate limit exceeded for TexturePack uploads". Wait for the time it names and run it again.
