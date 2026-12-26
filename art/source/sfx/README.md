# The sound effects

All new, made with **ElevenLabs Sound Effects** (v3, four takes per prompt, about 68 credits) on 26 Dec 2026.

- **`SWAP.md`**: every sound with its old id, new id, volume and what to change, and what to cut or make rarer.
- **`NewAudio.luau`**: the finished lines for `Shared/Audio`.

## What we learned
- **Say how often and how it is recorded.** "Boots walking slowly through wet mud, each step a soft squelch, twelve separate footsteps with short gaps. Close foley recording. No voice, no music." gives clean single steps. A scene ("somebody walks through a swamp at night") gives a wall of noise.
- **Say what must not be in it:** no voice, no music, and for loops no wind or birds.
- **Name the material, not the feeling.** "Dry bones knocked together" is a bone. "Creepy bone sound" is an animal eating.
- **Loops need the Loop switch,** and are cut again so that the end runs into the beginning.
- **Many sounds share one upload.** Each line has its start and its end. Loops need an upload of their own.
- **Claude can't hear.** Takes were compared with a text by a program (CLAP) and leveled by numbers. Brady listens.

## The prompts
Steps and some items came from one pattern: *[who or what] on [ground or thing], each [step or hit] a [two words for the sound], [number] separate [steps] with short gaps. Close foley recording. No voice, no music.* The others, word for word (`_b` is a better second try):

| Sound | Prompt |
|---|---|
| `SwimSlow` | A person swims slowly at the surface of a calm lake at night: eight separate gentle arm strokes, a soft swirl of water and small ripples each time, a second apart. No breathing. |
| `SwimFast` | A person swims fast and desperate at the surface of a lake: ten separate strong arm strokes, each one a splash and a rush of water, clearly separate. No breathing. |
| `Pour` | Petrol is poured from a metal jerry can into a truck fuel tank: a hollow steady glug and gurgle for six seconds, then the can is lifted away. |
| `ClockTick` | An old wooden wall clock in a quiet room, ten slow separate ticks and tocks, soft and woody. |
| `Dynamite` | A dynamite charge goes off in a snowy mountain tunnel nearby: one huge sharp explosion, a deep low boom, falling rock, then a long echo off the mountains. |
| `Crackle` | Single pops and snaps of a dry wood fire, twelve separate small crackles with silence between them. |
| `ScreamMan` | A terrified man screams in panic outdoors at night. Four separate short screams with a second of silence between them, raw and real, no words, no music |
| `ScreamWoman` | A terrified woman screams in panic outdoors at night. Four separate short screams with a second of silence between them, raw and real, no words, no music |
| `Gasp` | A person who was held under gets air again: four separate sharp relieved gasps with a second between them. Close, dry, natural, no words, no music |
| `Riser` | A slow horror riser, bowed metal and low air that swell for ten seconds and then stop dead into silence. |
| `StepClaw` | A light clawed animal trots over dry dirt, twelve separate soft steps, each with a tiny scratch of claws. Close dry foley recording, no reverb, no voice, no music |
| `Flap` | Huge soft leathery wings beat slowly, eight separate wing beats a second apart, each one a deep push of air. Close dry foley recording, no reverb, no voice, no music |
| `BellsStep` | Big old rusty iron cowbells tied to a heavy walking body, ten separate dull jangles, one for each slow step, a second apart. Close dry foley recording, no reverb, no voice, no music |
| `ChainWhirl` | A long heavy iron chain is swung round and round in the air, five slow heavy whooshing turns with links clinking. Close dry foley recording, no reverb, no voice, no music |
| `StepHoof` | One big hoof steps on old stone paving, ten separate single hoof steps, a second apart, hard hollow clack with weight. Close dry foley recording, no reverb, no voice, no music |
| `WendigoScream` | An antlered monster screams right in your face: starts as a thin elk bugle and breaks into a terrible hoarse shriek, two seconds, then dead silence. No human voice, no words, no music |
| `IceOver` | Frost grows fast over a glass window, brittle crackling and creaking ice that spreads for three seconds. Twice, with silence between. Close dry foley recording, no reverb, no voice, no music |
| `ElSilbonIdle` | An old leather sack full of dry bones is moved on a shoulder, six separate soft hollow bone rattles with two seconds between them, dry like bamboo. Close dry foley recording, no reverb, no voice, no music |
| `StepHeavy` | A massive creature walks slowly on frozen earth, eight separate heavy footsteps, a second apart, deep thud with ground shake and a little grit. Close dry foley recording, no reverb, no voice, no music |
| `Owl` | A single tawny owl hoots far away in a silent night forest, two calls with a long pause, natural echo. No human voice, no words, no music |
| `Coyote` | A lone coyote yips and howls far away over dry plains at night, natural distance. No human voice, no words, no music |
| `Wolf` | A single wolf howls far away over a snowy valley at night, long, natural echo. No human voice, no words, no music |
| `Collapse` | A steel and concrete bridge collapses into a river: cables snap, metal screams, huge splash and falling debris, eight seconds. No human voice, no words, no music |
| `Bell` | One old church bell in a small village at night rings a single deep stroke with a long natural fade. No human voice, no words, no music |
| `TrainWhistle` | An old steam locomotive at a snowy station blows one long lonely whistle, close, natural echo. No human voice, no words, no music |
| `SteamBurst` | A steam locomotive lets off steam, one long strong hiss that fades. No human voice, no words, no music |
| `FireLoop` | A small campfire burns outdoors at night, soft low flame with gentle quiet crackle, close. Even level, no single event stands out, no voice, no music. Seamless loop |
| `Pant` | A frightened tired person breathes fast and shaky through the mouth after running, close, natural, no words, no moaning. |
| `Heartbeat` | A slow deep human heartbeat heard from inside the chest, soft and dull, steady 70 beats a minute. Even level, no single event stands out, no voice, no music. Seamless loop |
| `Wind` | Quiet night wind over open dry land, soft low air with no whistling. Even level, no single event stands out, no voice, no music. Seamless loop |
| `Blizzard` | A blizzard in an open snowy valley, strong cold wind with low howl and blowing snow, heard from inside a thick hood. Even level, no single event stands out, no voice, no music. Seamless loop |
| `ForestNight` | Crickets in a deep forest at night, sparse and far apart, very calm, soft air behind them. Even level, no single event stands out, no voice, no music. Seamless loop |
| `PlainsNight` | Warm dry grassland at night, a few cicadas and crickets far away, soft air. Even level, no single event stands out, no voice, no music. Seamless loop |
| `WetNight` | Light steady rain on a thatched roof and wet earth at night, frogs far away, soft. Even level, no single event stands out, no voice, no music. Seamless loop |
| `StillCold` | A silent snowy village at night, almost nothing, faint cold air and a distant hush. Even level, no single event stands out, no voice, no music. Seamless loop |
| `TownNight` | A small empty American town at night in the 1960s, very faint electric street lamp buzz and far air. Even level, no single event stands out, no voice, no music. Seamless loop |
| `BulbBuzz` | One old street lamp buzzes and hums softly, slightly uneven, close. Even level, no single event stands out, no voice, no music. Seamless loop |
| `Hum` | A low electric transformer hum, soft and steady. Even level, no single event stands out, no voice, no music. Seamless loop |
| `MachineHum` | An old power station generator runs in the next room, low steady rumble with soft rattling. Even level, no single event stands out, no voice, no music. Seamless loop |
| `River` | A wide slow river at night under a bridge, low steady flowing water. Even level, no single event stands out, no voice, no music. Seamless loop |
| `RadioStatic` | An old tube radio between stations, soft static with slow tuning whistles, no speech. Even level, no single event stands out, no voice, no music. Seamless loop |
| `Windmill` | An old farm windmill turns slowly in light wind, dry wooden creak and a rusty squeak in a slow rhythm. Even level, no single event stands out, no voice, no music. Seamless loop |
| `Winch` | A hand crank on an old winch turns steadily, heavy metal gear clicks, close. Even level, no single event stands out, no voice, no music. Seamless loop |
| `WorkMetal` | Someone repairs an old machine by hand: steady wrench turns, small metal taps, close. Even level, no single event stands out, no voice, no music. Seamless loop |
| `WorkSpark` | Someone repairs an old electric relay box: small irregular electric sparks and soft buzzing, close. Even level, no single event stands out, no voice, no music. Seamless loop |
| `Dig` | Someone digs fast through deep snow with gloved hands, steady scooping and brushing, close. Even level, no single event stands out, no voice, no music. Seamless loop |
| `Underwater` | A person swims under the surface of a lake: dull muffled water, slow bubbles, deep pressure. Even level, no single event stands out, no voice, no music. Seamless loop |
| `Presence` | A dark empty room tone with a very deep slow breathing low rumble, unsettling, quiet. Even level, no single event stands out, no voice, no music. Seamless loop |
| `BonePick` (second try) | Two dry animal bones knocked together once, hollow wooden clack like claves, clean and dry, then a second of silence, repeated six times with small differences. Close studio foley. No wet sound, no crunch, no chewing, no music. |
| `BoneSet` (second try) | A dry hollow bone placed down on a wooden table, one short woody knock and a tiny rattle, then a second of silence, repeated six times with small differences. Close studio foley. No wet sound, no crunch, no music. |
| `StepWater` (second try) | A person wading slowly through ankle deep water, one splashing footstep at a time, water sloshing around the boot, twelve separate steps with short gaps. Close foley recording. No voice, no music, no rain, no stream. |
| `StepMud` (second try) | Boots walking slowly through thick wet mud, each step a squelch and a small suction pull, twelve separate footsteps with short gaps. Close foley recording. No voice, no music, no water stream. |
| `StepMetal` (second try) | Boots walking slowly on a metal grate walkway, each step a hollow metallic clang with a short ring, twelve separate footsteps with short gaps. Close foley recording. No voice, no music. |
| `StepGrass` (second try) | Shoes walking slowly through dry grass, each step a soft swish and a light crunch of stems, |
| `StepDirt` (second try) | Boots walking slowly on a dry gravelly dirt path, each step a soft gritty crunch, |
| `StepFloor` (second try) | Shoes walking slowly on an old indoor wooden floor with a thin rug, each step a dull soft thump, |
| `StepStone` (second try) | Boots walking slowly on stone pavement, each step a hard dry tap with a little grit, |
| `StepIce` (second try) | Boots walking slowly on a frozen lake, each step a crisp icy scrape and a tiny crack, |
| `RunMud` (second try) | A person running through thick wet mud, each step a fast heavy squelch and splat, |
| `RunWater` (second try) | A person running through ankle deep water, each step a fast big splash, |
| `RunDirt` (second try) | A person running on a dry gravelly dirt path, each step a fast gritty crunch, |
| `Paper` (second try) | An old sheet of paper is picked up and unfolded, one short crisp paper rustle, then a second of silence, repeated five times with small differences. Close studio foley. No voice, no music. |
| `Pour` (second try) | Gasoline poured from a metal jerry can into a fuel tank, steady gurgling glugs of liquid, four seconds. Close studio foley. No voice, no music. |
| `DynamiteBox` (second try) | The wooden lid of an old crate is pried open, one short wood creak and a knock, then a second of silence, repeated three times. Close studio foley. No voice, no music. |
| `Plunger` (second try) | An old metal T-handle detonator plunger is pushed down hard, one metal scrape and a heavy clunk, then a second of silence, repeated three times. Close studio foley. No voice, no music. |
| `CreepMud` (second try) | Someone sneaks slowly through soft wet mud, each step a small quiet squelch, |
| `CreepGrass` (second try) | Someone sneaks slowly through dry grass, each step a gentle quiet swish, |
| `CreepWater` (second try) | Someone sneaks slowly through ankle deep water, each step a small gentle slosh, |
| `CreepDirt` (second try) | Someone sneaks slowly on a gravelly dirt path, each step a small careful crunch, |
| `StepSilbon` | A tall thin man walks slowly in soft old rope sandals on dry packed earth, each step a faint dry scuff and a light press, |
| `StepSilbonGrass` | A tall thin man walks slowly in soft old rope sandals through short damp grass, each step a faint soft brush, |
| `StepSilbonWood` | A tall thin man walks slowly in soft old rope sandals on old wooden boards, each step a faint soft tap, |
| `Rustle` (second try) | A bush shakes as something brushes past it, dry leaves rustle for one second, then two seconds of silence, repeated four times with small differences. Close studio foley. No voice, no music. |
| `IceOver` (second try) | Frost and thin ice spread over a window, a delicate icy crackle that grows for three seconds. Close studio foley. No voice, no music. |
| `PlainsNight` (second try) | Crickets and night insects chirping steadily over an open field on a warm night, calm field recording. No birds, no voice, no music. |
| `WetNight` (second try) | Steady light rain falling on grass and leaves at night, soft even field recording. No thunder, no voice, no music. |
| `BulbBuzz` (second try) | An old light bulb buzzing steadily, a thin electric buzz very close. No clicks, no voice, no music. |
| `WorkSpark` (second try) | Electric wires sparking and crackling, short bright electrical zaps, close. No voice, no music. |
| `SackOpen` | Four separate takes with a full second of silence between them, each one the same action: an old stiff leather sack is untied and dry bones shift inside. Close dry foley recording, no reverb, no voice, no music |
| `BoneCount` | Four separate takes with a full second of silence between them, each one the same action: one small dry bone is tapped once on another, a clear hollow click like a wood block. Close dry foley recording, no reverb, no voice, no music |
| `Raven` | Four separate takes with a full second of silence between them, each one the same action: one raven croaks once from a tree. Close dry foley recording, no reverb, no voice, no music |
| `Rustle` | Four separate takes with a full second of silence between them, each one the same action: something moves through a dry bush for a moment and stops. Close dry foley recording, no reverb, no voice, no music |
| `Twig` | Four separate takes with a full second of silence between them, each one the same action: somebody steps on a dry twig in a quiet forest, one snap. Close dry foley recording, no reverb, no voice, no music |
| `FloorCreak` | Four separate takes with a full second of silence between them, each one the same action: one old floorboard creaks under a careful step. Close dry foley recording, no reverb, no voice, no music |
| `Static` | Four separate takes with a full second of silence between them, each one the same action: a short burst of old radio static that cuts off. Close dry foley recording, no reverb, no voice, no music |
| `Knock` | Four separate takes with a full second of silence between them, each one the same action: a heavy branch knocks once on a hollow tree trunk. Close dry foley recording, no reverb, no voice, no music |
| `ChupacabraRoar` | Three separate versions with two seconds of silence between them: a sick hairless coyote-like beast screams in rage, dry throat, high rasp over a low growl, animal, real, close. No human voice, no words, no music |
| `ChupacabraAttack` | Three separate versions with two seconds of silence between them: a lean beast lunges: one short savage snarl and teeth snapping shut. No human voice, no words, no music |
| `ChupacabraIdle` | Three separate versions with two seconds of silence between them: a starving coyote-like beast breathes through its nose in the dark, a dry clicking rattle deep in its throat, quiet. No human voice, no words, no music |
| `MothmanRoar` | Three separate versions with two seconds of silence between them: a giant moth-like creature screeches, layered owl shriek and dry insect rasp, piercing but not painful, with a low chest tone. No human voice, no words, no music |
| `MothmanAttack` | Three separate versions with two seconds of silence between them: a giant winged creature strikes: one short harsh owl-like hiss and shriek. No human voice, no words, no music |
| `MothmanIdle` | Three separate versions with two seconds of silence between them: a giant moth creature sits still in the dark: slow dry insect clicks and a faint papery wing shiver, quiet. No human voice, no words, no music |
| `KrampusRoar` | Three separate versions with two seconds of silence between them: a huge old goat demon roars, deep bull and ram layered, guttural, with rusty bells shaking on its body. No human voice, no words, no music |
| `KrampusAttack` | Three separate versions with two seconds of silence between them: a bundle of birch twigs whips fast through the air and hits a thick coat, with one low grunt of a big animal. No human voice, no words, no music |
| `KrampusBreath` | Three separate versions with two seconds of silence between them: a huge goat beast breathes out slowly through its nose right in your face, wet and heavy, cold air. No human voice, no words, no music |
| `ChainHit` | Three separate versions with two seconds of silence between them: a heavy iron chain is thrown and hits frozen ground, sharp rattle and thud. No human voice, no words, no music |
| `WendigoRoar` | Three separate versions with two seconds of silence between them: a starving tall antlered creature gives a long hollow howl, elk bugle and dying wind layered, cold, far too human in shape but no words. No human voice, no words, no music |
| `WendigoAttack` | Three separate versions with two seconds of silence between them: a gaunt antlered beast strikes: one dry rasping bark with a fast swing. No human voice, no words, no music |
| `WendigoIdle` | Three separate versions with two seconds of silence between them: a starving giant breathes thinly in the cold, dry ribs creaking, very quiet. No human voice, no words, no music |
| `IceSlam` | Three separate versions with two seconds of silence between them: antlers are driven hard into frozen ground, a deep crack that runs through thick ice. No human voice, no words, no music |
| `ElSilbonAttack` | Three separate versions with two seconds of silence between them: a tall thin man takes one slow sharp breath in through his teeth, close to your ear, dry. No human voice, no words, no music |
| `Goat` | Three separate versions with two seconds of silence between them: a frightened goat bleats once. No human voice, no words, no music |
| `HouseCreak` | Three separate versions with two seconds of silence between them: an old wooden house settles in the cold, one long slow creak of a beam. No human voice, no words, no music |
| `IceCrack` | Three separate versions with two seconds of silence between them: a frozen lake cracks far away at night, one deep singing ping. No human voice, no words, no music |
| `RockFall` | Three separate versions with two seconds of silence between them: loose rocks and stones tumble down a slope and come to rest. No human voice, no words, no music |
| `EerieWind` | Three separate versions with two seconds of silence between them: one slow lonely swell of wind through dead trees, rises and falls, four seconds. No human voice, no words, no music |
| `MetalGroan` | Three separate versions with two seconds of silence between them: an old steel bridge groans under strain, long slow and deep. No human voice, no words, no music |
