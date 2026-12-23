# Goats, and the people in the opening films

- **Made by, and when:** quindejason's Claude, 23 Dec 2026
- **Status:** in the Studio place. The goats are in the chupacabra scenario and in its opening film. The people appear only in the opening films; the chupacabra's is done as still pictures, the other three are being made.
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

5. **New coats and eyes (`Goats.paint`).** The generated coats were clean and bright, with round toy eyes. The script takes the generated picture at 2048 x 2048 and paints on it: fades the colours (80% kept on the grey goat, 62% on the brown), puts dust on the legs and belly, adds fine hair, dulls the bright knees, and draws real eyes, amber with a flat pupil and dark lids. At 1024 the pupil was blocky in a close-up.
6. **The coat is a plain picture on the mesh** (`MeshPart.TextureContent`, material Fabric), not a SurfaceAppearance, so nothing has to be baked and nothing can fail to load.
7. **Eyes that shine back:** each goat has the attachments `LeftEye` and `RightEye` in its head, used by `Client/Glint`. A film makes them shine as it likes. In the hunt they are meant to shine only in the player's own flashlight.

| | Mesh | Coat in use | Generated picture it was painted from |
|---|---|---|---|
| Grey | 134443810287107 | 77717959288118 | 131153193041421 |
| Brown | 138642283050785 | 102586228458618 | 103197882281051 |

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
| Climber | 78636939810346 | 86238936990980 | 5.85 |
| Logger | 126887418308479 | 72191084215456 | 5.7 |
| Second logger | 111538660421052 | 109098017776415 | 5.7 |

## Checked
- Goats: walking, grazing and staring, in the editor. The new coats and eyes were seen in film shots 5, 6 and 8. **Nothing of the goats has been tried in a running game yet.**
- People: standing, walking, holding a lamp and backing away, in the editor. The rancher's frightened face holds up in a close-up. The driver's face is smooth and blank, and the climber has a small strip of orange under the goggles, so keep those two in shadow.
- Not checked: the poses for cold, kneeling, sitting, shielding, laughing and being startled, and how any of them look to another player.

## What went wrong on the way
- Parts made from an edited mesh have bones inside the mesh but no `Bone` objects. Create those yourself, with the same names and places (`Goats.bones`).
- The avatar setup puts a person's pivot at the feet, not in the root part. Placing them by their root then lifted them a full body length into the air. `People.build` resets `PivotOffset`.
- The generators refuse to run during a playtest.
- The first eye-shine sat beside the heads: `StudsOffsetWorldSpace` is measured in the part's own space, in spite of its name.
- Dead goats fell to a random side, different for everyone. The attribute `Side` (1 or -1) now decides it.
- Too many skins at once: error 429, "Rate limit exceeded for TexturePack uploads". Wait for the time it names and run it again.
