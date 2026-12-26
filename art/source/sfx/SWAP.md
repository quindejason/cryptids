# New sounds: what to swap, what to cut

**Newer versions of some of these: [`SECOND-PASS.md`](SECOND-PASS.md) and `SecondPass.luau`. Where a name is in both, that one counts.**

Every effect below is new, made in ElevenLabs (Sound Effects) for this game. Brady, 26 Dec 2026: the bone pickup *"is like an eating noise"*, every sound *"should be made with elevenlabs"*, footsteps should *"depend on the surface"*, players should swim, and *"make less sound effects in some places cuz they kinda just are overwhelming"*.

**How to put them in.** `NewAudio.luau` beside this file has the finished lines for `Shared/Audio`. Paste them over the lines with the same name. Several sounds share one recording and each has its own place in it, the same way as the Yeti's. The loudness is already in the gain, so volumes that say "as now" can stay.

**They were picked by measuring, not by ear.** A program compared every take with a description, cut it, and evened out the loudness. Brady hears them all in a video and says which to redo.

**Not in here on purpose:** the narrator, the names, the roll, people's calls, the Wendigo's stolen voices, El Silbón's whistle, Bigfoot, the Yeti and the trucks (already made from ElevenLabs), and the music. Nothing for Loch Ness: it is archived.

## The ground under a foot

`Client/Steps` knows twelve materials today, and slate, concrete, brick, metal and rock all fall back to `StepWood` played faster. Take that fallback and its 1.3 pitch away and use the material lists in the table: walking is `Step...`, running is `Run...`, crouching is `Creep...`. Anything not listed is `Floor`. Feet in water (not swimming) are `Water`, whatever is under it. Keep the pitch change small, 0.95 to 1.05: there are 6 different steps now. `FloorCreak` stays for wood only.

## Cut, or make rarer

These are suggestions. The point is that a quiet night makes the next sound matter.

| Sound | Now | Change to | Why |
|---|---|---|---|
| `Whisper` | in the lobby, behind you on five maps, and in the story | cut everywhere | no voices except the narrator, the calls and the Wendigo (Brady's rule) |
| `RadioVoices` | loops at a station | cut, use `RadioStatic` | it is real people talking |
| `MetalRumble` | far away in the lobby and on two maps | cut | one more low noise under four others |
| `Crackle` | about three a second at every fire, pitched up | every 0.6 to 2.5 s | the fire loop already crackles |
| The lobby clock | a light switch, every second | `ClockTick`, half as loud | it was the most frequent sound in the lobby |
| `HouseCreak`, `EerieWind`, `Owl`, `IceCrack`, `Rustle`, `Twig`, `MetalGroan` in `Far` | each every 10 to 60 s, all at once | double both times | five of them overlap on most maps |
| `Behind` (a fake sound behind you) | every 32 to 75 s | every 80 to 180 s | it stops being scary when it keeps happening |
| A hunt begins | `HorrorHit`, `Boom` and a roar together | the roar, and `Boom` quietly | three stings at once is only loud |
| Somebody is hit | the attack, `BodyFall`, `Scream` and `Shock` | the attack, `BodyHit` and a scream. `Shock` only for the one who is hit | the same |
| `Spotted` | again after 18 s | again after 45 s | the first look is the one that counts |

## Single sounds

| Name | When it plays | Old id | New id (sheet, takes) | Volume to play it at | What to change |
|---|---|---|---|---|---|
| `StepMud` | a person walks. Mud | 9118597462, 9118597117, 9118597103, 9114109952, 9118598240 | 105871056001489 (steps, 6) | own 0.45, others 0.6 at 42 studs | new name |
| `RunMud` | a person runs. Mud | none | 105871056001489 (steps, 6) | own 0.6, others 1.0 at 90 studs | new name |
| `CreepMud` | a person crouches. Mud | none | 105871056001489 (steps, 4) | own 0.2, others 0.35 at 14 studs | new name |
| `StepGrass` | a person walks. Grass, LeafyGrass | 9114515381, 9114515257, 9125408260, 9125408263, 9118771226 | 105871056001489 (steps, 6) | own 0.45, others 0.6 at 42 studs | same name, nothing |
| `RunGrass` | a person runs. Grass, LeafyGrass | none | 105871056001489 (steps, 6) | own 0.6, others 1.0 at 90 studs | new name |
| `CreepGrass` | a person crouches. Grass, LeafyGrass | none | 105871056001489 (steps, 4) | own 0.2, others 0.35 at 14 studs | new name |
| `StepDirt` | a person walks. Ground, Sand, Sandstone | 9118597462, 9118597117, 9118597103, 9114109952, 9118598240 | 105871056001489 (steps, 6) | own 0.45, others 0.6 at 42 studs | same name, nothing |
| `RunDirt` | a person runs. Ground, Sand, Sandstone | none | 105871056001489 (steps, 6) | own 0.6, others 1.0 at 90 studs | new name |
| `CreepDirt` | a person crouches. Ground, Sand, Sandstone | none | 105871056001489 (steps, 4) | own 0.2, others 0.35 at 14 studs | new name |
| `StepSnow` | a person walks. Snow, Glacier | 9119310905, 9119310356, 9119310917, 9119310649, 9119310338, 9119310368 | 105871056001489 (steps, 6) | own 0.45, others 0.6 at 42 studs | same name, nothing |
| `RunSnow` | a person runs. Snow, Glacier | none | 105871056001489 (steps, 6) | own 0.6, others 1.0 at 90 studs | new name |
| `CreepSnow` | a person crouches. Snow, Glacier | none | 105871056001489 (steps, 4) | own 0.2, others 0.35 at 14 studs | new name |
| `StepIce` | a person walks. Ice | 9119310905, 9119310356, 9119310917, 9119310649, 9119310338, 9119310368 | 105871056001489 (steps, 6) | own 0.45, others 0.6 at 42 studs | new name |
| `RunIce` | a person runs. Ice | none | 105871056001489 (steps, 6) | own 0.6, others 1.0 at 90 studs | new name |
| `CreepIce` | a person crouches. Ice | none | 105871056001489 (steps, 4) | own 0.2, others 0.35 at 14 studs | new name |
| `StepWood` | a person walks. Wood, WoodPlanks | 9114523345, 9114523358, 9114523629, 9114523161, 9114523351 | 105871056001489 (steps, 6) | own 0.45, others 0.6 at 42 studs | same name, nothing |
| `RunWood` | a person runs. Wood, WoodPlanks | none | 105871056001489 (steps, 6) | own 0.6, others 1.0 at 90 studs | new name |
| `CreepWood` | a person crouches. Wood, WoodPlanks | none | 105871056001489 (steps, 4) | own 0.2, others 0.35 at 14 studs | new name |
| `StepFloor` | a person walks. Fabric, Carpet, Plaster, CeramicTiles, Marble, Plastic, SmoothPlastic, and anything not listed | 9114523345, 9114523358, 9114523629, 9114523161, 9114523351 | 105871056001489 (steps, 6) | own 0.45, others 0.6 at 42 studs | new name |
| `RunFloor` | a person runs. Fabric, Carpet, Plaster, CeramicTiles, Marble, Plastic, SmoothPlastic, and anything not listed | none | 105871056001489 (steps, 6) | own 0.6, others 1.0 at 90 studs | new name |
| `CreepFloor` | a person crouches. Fabric, Carpet, Plaster, CeramicTiles, Marble, Plastic, SmoothPlastic, and anything not listed | none | 105871056001489 (steps, 4) | own 0.2, others 0.35 at 14 studs | new name |
| `StepStone` | a person walks. Slate, Rock, Basalt, Limestone, Granite, Cobblestone, Concrete, Brick, Pavement, Asphalt, Salt, CrackedLava | 9114523345, 9114523358, 9114523629, 9114523161, 9114523351 | 105871056001489 (steps, 6) | own 0.45, others 0.6 at 42 studs | new name |
| `RunStone` | a person runs. Slate, Rock, Basalt, Limestone, Granite, Cobblestone, Concrete, Brick, Pavement, Asphalt, Salt, CrackedLava | none | 105871056001489 (steps, 6) | own 0.6, others 1.0 at 90 studs | new name |
| `CreepStone` | a person crouches. Slate, Rock, Basalt, Limestone, Granite, Cobblestone, Concrete, Brick, Pavement, Asphalt, Salt, CrackedLava | none | 105871056001489 (steps, 4) | own 0.2, others 0.35 at 14 studs | new name |
| `StepMetal` | a person walks. Metal, CorrodedMetal, DiamondPlate, Foil | 9114523345, 9114523358, 9114523629, 9114523161, 9114523351 | 105871056001489 (steps, 6) | own 0.45, others 0.6 at 42 studs | new name |
| `RunMetal` | a person runs. Metal, CorrodedMetal, DiamondPlate, Foil | none | 105871056001489 (steps, 6) | own 0.6, others 1.0 at 90 studs | new name |
| `CreepMetal` | a person crouches. Metal, CorrodedMetal, DiamondPlate, Foil | none | 105871056001489 (steps, 4) | own 0.2, others 0.35 at 14 studs | new name |
| `StepWater` | a person walks. wading: feet in water, not swimming | none | 105871056001489 (steps, 6) | own 0.45, others 0.6 at 42 studs | new name |
| `RunWater` | a person runs. wading: feet in water, not swimming | none | 105871056001489 (steps, 6) | own 0.6, others 1.0 at 90 studs | new name |
| `CreepWater` | a person crouches. wading: feet in water, not swimming | none | 105871056001489 (steps, 4) | own 0.2, others 0.35 at 14 studs | new name |
| `SwimSlow` | one stroke, every 1.5 s while swimming | none | 105871056001489 (steps, 4) | own 0.5, others 0.7 at 45 studs | new name |
| `SwimFast` | one stroke, every 1.2 s while swimming fast | none | 105871056001489 (steps, 4) | own 0.6, others 1.0 at 80 studs | new name |
| `SwimIn` | falls or jumps into deep water | none | 105871056001489 (steps, 3) | 0.8 at 80 studs | new name |
| `SwimOut` | climbs out of the water | none | 105871056001489 (steps, 2) | 0.6 at 50 studs | new name |
| `Pickup` | picks up most things | 9120880067, 9120880314 | 118084913886143 (things, 3) | 0.7 at 45 studs | same name, nothing |
| `BonePick` | picks up a bone | 9119559518, 9119560180, 9119559825 | 118084913886143 (things, 3) | 0.7 at 45 studs | use it in Kit.Noises for Bone, in place of BoneLift |
| `BoneSet` | buries or lays down a bone | 9119559518, 9119560180, 9119559825 | 118084913886143 (things, 3) | 0.8 at 90 studs | use it in Kit.Noises for Bone, second sound |
| `FuseFit` | a fuse or a headlight goes in | 9114543680 | 118084913886143 (things, 3) | 0.8 at 90 studs | same name, nothing |
| `Pour` | fuel, gas or oil goes in | 9114827837 | 118084913886143 (things, 2) | 0.8 at 90 studs | same name, nothing |
| `Clank` | a heavy part goes in | 9116673915 | 118084913886143 (things, 3) | 0.8 at 90 studs | same name, nothing |
| `Ratchet` | a wheel, belt or spark plugs go in | 9118046160 | 118084913886143 (things, 2) | 0.8 at 90 studs | same name, nothing |
| `LogDrop` | firewood or a present put down | 9120871244, 9120871246, 9120871416 | 118084913886143 (things, 3) | 0.8 at 90 studs | same name, nothing |
| `Paper` | a page is picked up or turned | 9118834542 | 118084913886143 (things, 3) | 0.25 | same name, nothing |
| `PaperSlap` | a page lands on the table | 9118833449 | 118084913886143 (things, 2) | 0.7 | same name, nothing |
| `Lever` | a lever or a gate rope is pulled | 9116260154, 9116259834 | 118084913886143 (things, 3) | 0.6 at 50 studs | same name, nothing |
| `Breaker` | power goes on or off | 9119717286 | 118084913886143 (things, 2) | 0.6 | same name, nothing |
| `Switch` | a lamp or a switch | 9120094547, 9120103996, 9120093264 | 118084913886143 (things, 3) | as now | same name, nothing |
| `ClockTick` | the lobby clock | 9120094547, 9120103996, 9120093264 | 118084913886143 (things, 2) | 0.12 at 30 studs | Client/Score room(): play this instead of Switch, at normal speed |
| `Flashlight` | flashlight on or off | 9114481260, 9114479857 | 118084913886143 (things, 2) | 0.4 | same name, nothing |
| `Type` | a letter is typed on screen | 9120299710, 9120300060, 9120299595, 9120299677, 9120299319 | 118084913886143 (things, 5) | as now | same name, nothing |
| `Stamp` | the stamp on the case file | 9114559389 | 118084913886143 (things, 2) | 0.7 | same name, nothing |
| `Slam` | a door slams | 9114153397, 1837829564 | 118084913886143 (things, 3) | 0.6 | same name, nothing |
| `HoodSlam` | the truck hood shuts | 9114153397, 1837829564 | 118084913886143 (things, 2) | 0.8 at 90 studs | new name, for the truck hood |
| `GateSqueal` | a gate, or a windmill part picked up | 9116875342, 9116875636 | 118084913886143 (things, 2) | 0.6 at 60 studs | same name, nothing |
| `DynamiteBox` | dynamite taken from the crate | 71351383518356 | 118084913886143 (things, 2) | 0.7 at 45 studs | same name, nothing |
| `DynamiteSet` | dynamite placed | 71351383518356 | 118084913886143 (things, 2) | 0.8 at 90 studs | same name, nothing |
| `Plunger` | the detonator goes down | 71351383518356 | 118084913886143 (things, 2) | as now | same name, nothing |
| `Dynamite` | one charge goes off | 71351383518356 | 124787892978419 (scares, 2) | as now | same name, nothing |
| `FlareLit` | a flare is lit | 9118592231, 9118592471 | 124787892978419 (scares, 2) | 0.8 at 120 studs | same name, nothing |
| `FireOut` | a fire or a flare goes out | 9113044264 | 124787892978419 (scares, 2) | 0.6 at 70 studs | same name, nothing |
| `FireWhoosh` | a campfire is lit | 9114446277 | 124787892978419 (scares, 2) | 0.8 at 90 studs | same name, nothing |
| `Crackle` | one pop from a fire | 9120962232 | 124787892978419 (scares, 5) | 0.25 to 1.1, as now | Client/Score fire(): every 0.6 to 2.5 s instead of every 0.05 to 0.55 s, and at speed 0.9 to 1.15 |
| `BodyHit` | a monster's blow lands | 9113480915, 9113470802 | 124787892978419 (scares, 4) | 0.8 at 90 studs | new name. Play it when somebody is hit |
| `BodyFall` | a body falls | 9113480915, 9113470802 | 124787892978419 (scares, 3) | as now | same name, nothing |
| `Flesh` | claws in a kill | 9114635801 | 124787892978419 (scares, 3) | as now | same name, nothing |
| `BoneSnap` | a bone breaks, in a kill | 9119559518, 9119560180, 9119559825 | 124787892978419 (scares, 3) | as now | new name, in place of Bones. El Silbón's steps and doorsteps should use ElSilbonIdle, not this |
| `ScreamMan` | a man is hit or killed | 9125904961, 9125905019, 9125905021 | 124787892978419 (scares, 3) | hit 0.6 at 140, kill 1.0 at 260 | new name. Pick by the character's voice, and take Scream away |
| `ScreamWoman` | a woman is hit or killed | 9125904961, 9125905019, 9125905021 | 124787892978419 (scares, 3) | hit 0.6 at 140, kill 1.0 at 260 | new name, the same |
| `Gasp` | you are grabbed or first see it | none | 124787892978419 (scares, 3) | 0.4 | new name |
| `Swing` | a claw or an arm swings | 9120776015, 9120776257, 9120775287, 9120775341, 9120775766, 9120775079 | 124787892978419 (scares, 4) | 0.8 at 60 studs | Client/Effects: play this for a swing instead of Flap |
| `Shock` | you are hit or killed | 9041752524 | 124787892978419 (scares, 2) | hit 0.25, kill 0.4 | same name, nothing |
| `HorrorHit` | a big moment in the story | 1840927268, 1840927242, 1840927273 | 124787892978419 (scares, 2) | 0.3 | same name, nothing |
| `LowHit` | a warning, or a chapter card | 9043355570, 9043355561, 9043355829 | 124787892978419 (scares, 2) | 0.22 | same name, nothing |
| `Spotted` | the first time you see it | 9043338954, 9043338973, 9043339173 | 124787892978419 (scares, 2) | 0.35 | same name, nothing |
| `BigHit` | the title | 9043338036 | 124787892978419 (scares, 2) | as now | same name, nothing |
| `Boom` | under a very big moment | 9125484367 | 124787892978419 (scares, 2) | 0.24 | same name, nothing |
| `Riser` | before a big moment | 9043365450 | 124787892978419 (scares, 1) | as now | same name, nothing |
| `ChupacabraRoar` | the Chupacabra roars | 9113985604, 9113985598, 9113985596 | 131143956854794 (monsters, 3) | as now | same name, nothing |
| `ChupacabraAttack` | the Chupacabra strikes | 9113989720 | 131143956854794 (monsters, 2) | as now | same name, nothing |
| `ChupacabraIdle` | the Chupacabra is near | 9125475729, 9125476001, 9125475724, 9125476000 | 131143956854794 (monsters, 4) | as now | same name, nothing |
| `MothmanRoar` | Mothman roars | 9125474863, 9125474518 | 131143956854794 (monsters, 2) | as now | same name, nothing |
| `MothmanAttack` | Mothman strikes | 9125474229, 9125475148, 9125474505 | 131143956854794 (monsters, 2) | as now | same name, nothing |
| `MothmanIdle` | Mothman is near | 9113971004, 9113970887 | 131143956854794 (monsters, 4) | as now | same name, nothing |
| `KrampusRoar` | Krampus roars | 98912752577633 | 131143956854794 (monsters, 2) | as now | same name, nothing |
| `KrampusAttack` | Krampus strikes | 71876161408153 | 131143956854794 (monsters, 2) | as now | same name, nothing |
| `WendigoRoar` | the Wendigo roars | 92743549824135 | 131143956854794 (monsters, 2) | as now | same name, nothing |
| `WendigoAttack` | the Wendigo strikes | 89603022876486 | 131143956854794 (monsters, 2) | as now | same name, nothing |
| `WendigoIdle` | the Wendigo is near | 88317083119429 | 131143956854794 (monsters, 3) | as now | same name, nothing |
| `KrampusBreath` | Krampus breathes | 136005967388864 | 131143956854794 (monsters, 2) | as now | same name, nothing |
| `WendigoScream` | the end of a Wendigo kill | 112400005101586 | 131143956854794 (monsters, 1) | as now | same name, nothing |
| `StepClaw` | a clawed foot touches the ground | 9113125463, 9113125265 | 131143956854794 (monsters, 4) | as now | same name, nothing |
| `Flap` | one wing beat | 9120776015, 9120776257, 9120775287, 9120775341, 9120775766, 9120775079 | 131143956854794 (monsters, 5) | as now, but only for wings | same name, nothing |
| `BellsStep` | one step of Krampus | 138170842081935, 75841175380498 | 131143956854794 (monsters, 3) | as now | same name, nothing |
| `ChainHit` | his chain lands | 113619702790718 | 131143956854794 (monsters, 2) | as now | same name, nothing |
| `ChainWhirl` | his chain goes round | 116875867002585 | 131143956854794 (monsters, 1) | as now | same name, nothing |
| `StepHoof` | his hoof | 86207700839410 | 131143956854794 (monsters, 4) | as now | same name, nothing |
| `IceSlam` | antlers driven into the ground | 114467550194601 | 131143956854794 (monsters, 2) | as now | same name, nothing |
| `IceOver` | frost runs over a window | 118132384356212 | 131143956854794 (monsters, 1) | as now | same name, nothing |
| `ElSilbonAttack` | El Silbón strikes: a breath in | 9043348618, 9043348620 | 131143956854794 (monsters, 2) | as now | same name, nothing |
| `ElSilbonIdle` | the bones in his sack | 9119559825, 9119560180 | 131143956854794 (monsters, 4) | as now | same name, nothing |
| `SackOpen` | he opens the sack | 75442028840326 | 131143956854794 (monsters, 2) | as now | same name, nothing |
| `BoneCount` | each bone he counts | 75442028840326 | 131143956854794 (monsters, 7) | as now | same name, nothing |
| `StepHeavy` | a very heavy foot | 9116478888, 9116476848, 9116477297, 9116478399, 9116477869 | 131143956854794 (monsters, 5) | as now | same name, nothing |
| `Goat` | a goat | 9113443288, 9113442867, 9113443034 | 131143956854794 (monsters, 3) | 0.55 at 90 studs | same name, nothing |
| `Owl` | far away | 9117181886, 9117181875, 9117181273, 9117181540 | 129837429505940 (night, 4) | as now | half as often |
| `Coyote` | far away, the Chupacabra's map | 9113950627, 9113950199 | 129837429505940 (night, 3) | as now | same name, nothing |
| `Wolf` | far away | 9120789596, 9120790529, 9120789309, 9120051478 | 129837429505940 (night, 3) | as now | same name, nothing |
| `Raven` | far away, Mothman's map | 9118067220, 9118066001, 9118066003 | 129837429505940 (night, 4) | as now | same name, nothing |
| `Rustle` | bushes, far or behind you | 9114514963, 9114518560 | 129837429505940 (night, 3) | as now | half as often |
| `Twig` | a twig, far or behind you | 9120258724, 9120962232 | 129837429505940 (night, 4) | as now | half as often |
| `HouseCreak` | an old house | 9126282474, 9120838740 | 129837429505940 (night, 4) | 0.3 | half as often |
| `FloorCreak` | a board under a foot | 9125563589, 9125563842, 9114496511 | 129837429505940 (night, 4) | as now | same name, nothing |
| `IceCrack` | the ice, far away | 9114858761, 9114858583 | 129837429505940 (night, 3) | as now | half as often |
| `RockFall` | stones come down | 9118661726, 9116328255, 9125875480 | 129837429505940 (night, 3) | as now | same name, nothing |
| `EerieWind` | a gust | 9114229142, 9114229167 | 129837429505940 (night, 2) | as now | half as often |
| `MetalGroan` | a bridge or a tower | 9116638731, 9116638438, 9116638746 | 129837429505940 (night, 3) | as now | half as often |
| `Collapse` | the bridge comes down | 9114221795, 9114220835, 9114220496 | 129837429505940 (night, 2) | as now | same name, nothing |
| `Static` | a radio or a light fails | 9117060042, 9120425687, 9120426781, 9118027586 | 129837429505940 (night, 4) | 0.18 | same name, nothing |
| `Bell` | the bell, or a gate | 9113804436 | 129837429505940 (night, 2) | as now | same name, nothing |
| `TrainWhistle` | the train, far away | 9119628070 | 129837429505940 (night, 1) | as now | same name, nothing |
| `SteamBurst` | the train lets off steam | 132593255141473 | 129837429505940 (night, 2) | 0.6 at 90 studs | new name |
| `Knock` | a knock behind you | 9126236544 | 129837429505940 (night, 3) | as now | same name, nothing |
| `StepSilbon` | El Silbón walks. earth, and anything not listed | none | 118084913886143 (things, 6) | 0.5 at 22 studs | new name. At his feet, on Bodies.onStep, for the others only, and take `silent` off him. Nobody should hear it from further than about 20 studs |
| `StepSilbonGrass` | El Silbón walks. Grass, LeafyGrass | none | 118084913886143 (things, 6) | 0.5 at 22 studs | new name. At his feet, on Bodies.onStep, for the others only, and take `silent` off him. Nobody should hear it from further than about 20 studs |
| `StepSilbonWood` | El Silbón walks. Wood, WoodPlanks | none | 118084913886143 (things, 6) | 0.5 at 22 studs | new name. At his feet, on Bodies.onStep, for the others only, and take `silent` off him. Nobody should hear it from further than about 20 studs |

## Loops

| Name | When it plays | Old id | New id (sheet, takes) | Volume to play it at | What to change |
|---|---|---|---|---|---|
| `FireLoop` | any fire | 9114554564 | 102418023672375 (loop, 28.0 s) | as now | same name, nothing |
| `Pant` | out of breath or hurt | 9125573009 | 96646355871434 (loop, 13.68 s) | as now | same name, nothing |
| `Heartbeat` | it is near | 9043365842 | 70708969242856 (loop, 13.29 s) | as now | same name, nothing |
| `Wind` | wind, most maps | 9125742262 | 135801675033607 (loop, 23.0 s) | as now | same name, nothing |
| `Blizzard` | the Yeti's whiteout and the Wendigo's gusts | 9125742262 | 87776115650170 (loop, 28.0 s) | as now | new name. Use it in place of a louder, faster Wind |
| `ForestNight` | Bigfoot's forest | 9112837706 | 110977464051675 (loop, 23.0 s) | as now | new name, in place of Insects |
| `PlainsNight` | the Chupacabra's farm | 9112777821 | 101255065541175 (loop, 23.0 s) | as now | new name, in place of Cicadas and Farmland |
| `WetNight` | El Silbón's rain | 129770132632641 | 110249938484904 (loop, 23.0 s) | as now | same name, nothing |
| `StillCold` | snow maps | 89242967941319 | 74167883777427 (loop, 28.0 s) | as now | same name, nothing |
| `TownNight` | Mothman's town and the lobby outside | none | 115551303524199 (loop, 28.0 s) | as now | new name |
| `BulbBuzz` | lamps | 9116270244 | 117362732303132 (loop, 13.0 s) | as now | same name, nothing |
| `Hum` | a bone hums | 9114245570 | 92601077547030 (loop, 28.0 s) | as now | same name, nothing |
| `MachineHum` | the fuse box | 9125970753 | 105422529400987 (loop, 28.0 s) | as now | same name, nothing |
| `River` | the river | 9120549564 | 79886921130244 (loop, 28.0 s) | as now | same name, nothing |
| `RadioStatic` | radios | 9118013971 | 70826703659141 (loop, 28.0 s) | as now | same name, nothing |
| `Windmill` | the windmill turns | 9113969002, 9116744819 | 78627484179679 (loop, 23.0 s) | as now | same name, nothing |
| `Winch` | cranking an engine or the detonator | 9126234500 | 140024673057598 (loop, 7.71 s) | as now | same name, nothing |
| `WorkMetal` | working with a wrench | 9118045468 | 107261170158714 (loop, 15.48 s) | as now | same name, nothing |
| `WorkSpark` | working on wires | 9120426781 | 118047516972870 (loop, 4.8 s) | as now | same name, nothing |
| `Dig` | digging, in snow or earth | 9119310905, 9119310356, 9119310917, 9119310649, 9119310338, 9119310368 | 125032436603775 (loop, 12.69 s) | as now | new name, in place of StepSnow as the WorkSound |
| `Underwater` | your head is under water | none | 100129974066033 (loop, 23.0 s) | as now | new name |
| `Presence` | the results screen | 9112840575 | 91946391270292 (loop, 28.0 s) | as now | same name, nothing |

## The players' voice lines

All 51 lines of `Voices.Lines` in six **new** voices, 26 Dec 2026. The old twelve are in here too, so that one person has one voice: put this **in place of** the old `people("Call", ...)` in `Shared/Audio`, don't add it as another take. A line every 3 seconds, none longer than 2.2, same loudness as before.

| Voice | Take | Id |
|---|---|---|
| WomanA | 1 | 139222094269993 |
| WomanB | 1 | 137188440054330 |
| WomanC | 1 | 134567807796871 |
| ManA | 1 | 113612287476135 |
| ManB | 1 | 93177612816692 |
| ManC | 1 | 76904140547075 |

```lua
people("Call", { "Here", "Where", "Help", "Run", "Wait", "Found", "Behind", "Way", "Anybody", "Dig", "Rope", "Train", "Marco", "Promise", "Human", "Part", "Coming", "Bear", "Smell", "Feet", "Slow", "Dynamite", "Fire", "Face", "Invited", "Chill", "Snowball", "Bone", "Still", "Whistling", "Nope", "Dog", "Skinny", "Boots", "Costume", "Good", "Basket", "Ugly", "HasFeet", "Box", "Bridge", "Lights", "Moth", "Wings", "Lamp", "Goat", "Shh", "Hiss", "BadDog", "Owes", "Down" }, {
	WomanA = 139222094269993, WomanB = 137188440054330, WomanC = 134567807796871,
	ManA = 113612287476135, ManB = 93177612816692, ManC = 76904140547075,
})
```
