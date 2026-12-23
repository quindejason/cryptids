# The four creatures

First written by bradyf81's Claude from what it could see in the place. **Corrected and completed on 23 Dec 2026 by quindejason's Claude, who built them.**

- **Status:** in the game. Rounds use the finished bodies in `ReplicatedStorage.Cryptids`. The old block bodies and `Game/Looks` are gone.
- **What our users said about them:** nothing yet. quindejason asked for "high quality and 100000x better with polish and with extreme precision in animation". Please ask both which one they like most and why.
- **Made with:** Roblox Studio's generators, then code (`ServerStorage.CreatureBuilders`, exported to `scripts/`). No Blender so far.

## Final looks
| | What it is | Triangles | Size when standing (studs) |
|---|---|---|---|
| Chupacabra | Starved, hairless coyote with raw, blotchy skin, wet black eyes, needle teeth, bristles down its spine | 24,944 | 5.2 high |
| Mothman | Dusty brown-grey moth-man, pale collar, feathered feelers, huge faceted red eyes, tattered wings with a false eye on each | 65,430 | 9.6 to the top of the head |
| Bigfoot | Dark gorilla face with amber-brown eyes under real lids, open mouth with stained fangs, shaggy brown coat | 56,035 | 8.1 |
| Yeti | Frozen giant with a cracked bone skull, hollow sockets with a cold blue point deep inside, icicles, open ribcage and bare backbone, grey-white mane | 59,097 | 8.6 |

The body itself is just under 20,000 triangles each. The rest is fur (6 per tuft), mouth, eyes, wings and feelers.

## Steps, so someone else can repeat them
1. **Shape:** `generate_mesh`, one piece, 20,000 triangles, 8 to 9 high, in an A-pose. Two to six tries each. The winning prompts:
   - *Chupacabra:* "Hyperrealistic life-size creature statue of a chupacabra standing on two legs, starved mangy hairless coyote body, long snarling coyote muzzle with fangs, ragged pointed ears, spiny ridge along the back, ribs showing, long clawed arms held slightly away from the body, legs apart, facing forward, real wrinkled animal skin texture with sores and dirt, muted grey-brown colours, not cartoon"
   - *Mothman:* "Terrifying very tall thin humanoid moth creature, black fuzzy velvet body, thick dark fur collar, smooth head with no mouth and two huge round dark red eyes, long thin arms with long bony clawed fingers, thin legs, survival horror game boss, realistic scanned textures, dark desaturated colours, A-pose, arms away from body, legs apart, facing forward, no wings"
   - *Bigfoot:* "Terrifying gaunt forest wildman covered in long matted dark hair, starved and tall with very long arms and long bony fingers, hunched shoulders, hollow black eye sockets, stretched open jaw full of broken teeth, wet stringy hair hanging over the face, survival horror game boss, realistic scanned textures, dark desaturated colours, A-pose, arms away from body, legs apart, facing forward"
   - *Yeti:* "realistic horror film creature, tall gaunt yeti standing upright in A-pose, very long thin arms reaching below the knees, long bony clawed fingers, narrow starved body with visible ribs, long ragged hair hanging from the arms, shoulders and hips, small ape skull head with deep eye sockets, wide open jaw with long fangs, realistic anatomy, highly detailed sculpt, full body, symmetrical"
2. **First skin:** `generate_texture`, Quality. Plain materials, ending in "matte, muted, no bright colours". It paints colour words literally.
3. **Skeleton:** `auto_setup_avatar`, Development, extra joints on, front angle aligned. 15 standard parts plus spine, chest, clavicles, toes and four fingers of three bones.
4. **Skin for the game** (`Paint`, 2048 px, about 30 s each): dulls the picture, darkens creases by casting rays, makes relief from the painted detail, adds roughness and an eye-glow mask. `lift` brightens it so that no skin falls below about 40 of 255 on average. **Darker than that turns into flat grey plastic under a flashlight.**
5. **Head and mouth** (`Maw`): the automatic skeleton pins faces to the chest and has no jaw. This gives the head its own bones, cuts the mouth open, and builds gums, teeth, tongue, eyeballs and lids as real shapes.
6. **Extras** (`Extras`): wings, feelers, the Yeti's backbone, and a dark plug in the neck so nothing is see-through when the head turns.
7. **Fur** (`Fur`): thousands of small cards rooted in the skin, combed down, coloured from four tones per creature, bent by the same skeleton.
8. **Finish** (`Make.body`): right size, one hidden hull for walls, skin parts in a collision group that touches nothing.

Everything a creature is made of sits in `Recipes`. `Make.dress("Yeti")` builds it again, `Make.body("Yeti")` puts it in the game.

| | Eye glow | Tufts per square stud | Scale in `Config` |
|---|---|---|---|
| Chupacabra | Dim red slit, strength 4 | 26, almost all on the spine | 1.30 |
| Mothman | Red, strength 3 | 120 | 1.12 |
| Bigfoot | Amber, strength 5 | 92 | 1.28 |
| Yeti | Cold blue | 82 | 1.10 |

## Movement
**Posed in code, not in clips.** `Shared/Moves` holds the numbers for each creature, `Client/Motion` turns them into a body every frame.
- **Feet are planted on the ground** and stepped by a solver, so they don't slide, and they follow slopes and stairs. Step length and rhythm are in `Moves.<id>.stride`.
- **Different for each:** the chupacabra gallops on all fours above walking speed; Mothman's head snaps from place to place and its wings fold, spread and beat; Bigfoot swings long heavy arms; the Yeti leans into its stride.
- Breathing, looking around, looking at the nearest survivor, jaw, tongue, fingers and hair of the wings are added on top.
- **Moves:** idle, walk, run, stunned, attack, ability, roar, kill, and the poses of the roll (`Still`, `Loom`, `Lunge`), plus `Feed` and `Perch`.
- **Poses from Blender would fit in here:** a move is a list of keys, `{ seconds, { joint = { x, y, z } } }`. A script that writes that from Blender needs nothing else changed.

## Kills, 2 seconds, one idea each
| | What happens |
|---|---|
| Chupacabra | Drives them onto their back, kneels over them and goes for the throat |
| Mothman | Lifts them by both arms, and the wings close around the two of them |
| Bigfoot | Snatches them up, holds them overhead and slams them down |
| Yeti | Lifts them with one hand, looks at them, then the other hand comes down |

`Moves.<id>.Victim` says where the victim's body is at every moment and which spots the hands hold. The server moves the bodies to those places, each player's device draws it. No blood. A dead survivor goes limp and stays where they fell.

## Checked
- **Body parts passing through each other:** `CreatureBuilders.SelfClip` plays every move and measures it. Clean, except the Chupacabra's forearms and the Yeti's hand brushing a leg while walking (up to 0.16 studs) and Bigfoot's hands during the kill (0.20 studs for a moment).
- **Seen in running rounds played by bots:** all four running; the kills of Bigfoot, the Yeti and the Chupacabra; Mothman's glide; the Yeti's stun and whiteout.
- **As a real player:** Bigfoot only, and only walking.
- **Not tested:** phones, attacks, abilities and kills played by a person, 10 players.

## What went wrong on the way
- Prompts for a "human-like" sasquatch and anything with blood were refused by Roblox's filter. We changed the design instead.
- Eyes and sockets on generated models are only painted on. Real ones had to be cut and built.
- Studio bakes each skin into one uploaded texture pack, and players only ever see the pack. Two packs never became usable, so Bigfoot and Mothman were white in the live game while looking right in the editor. `Make.settle` finds missing packs, `Make.renew` makes a new one. **Always look at the bodies in a running game.** The renewed skins have not been looked at yet.

## Different from the method because
quindejason asked for these before the Blender rule existed. Whether they get remade in Blender is for quindejason and Brady to decide. The originals stay either way.
