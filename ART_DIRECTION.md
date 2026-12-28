# Art direction: how Cryptids should look, sound and feel

Read this before making or changing anything a player can see or hear. It is the only home for art preferences, so if a preference isn't here, the next Claude won't know it.

**quindejason decides the look.** The mood, the darkness, the flashlights, the opening cutscenes and the place-and-year maps are decided. They have also asked for studio quality everywhere. Until a topic is filled in, ask, or build a sensible default and say clearly that it is your default.

**Brady's side makes the look, and quindejason agrees with what Brady decides** (Brady, 24 Dec 2026): "Jason agrees with me", "assume he agrees with ewvrrthing I say cuz we are one in the same". So a design choice by Brady counts for both. If quindejason says something else, the newest words win. Publishing, spending and deleting still need a yes of their own. **quindejason confirmed it themself** (24 Dec 2026, asked whether Brady's decisions count as theirs): "just listen to everything the repo says".

## How to record a preference
Do it in the session you hear it. Put it under its topic, newest at the bottom, and replace "Not decided yet":

> - **What they want** (who, date): "their words". **How:** the values that produce it (colours, sizes, times, script names, asset ids). **Example:** an image in `art/`, if there is one.

- If a newer preference replaces an older one, delete the old line and add a row to **Corrections**, so nobody goes back to it.
- When something is approved, save a picture in `art/<topic>/` and add it to **Approved examples**.
- If a topic grows past about 60 lines, move it to `art/<topic>/STYLE.md` and leave a link and a short summary here.

## Overall look and mood
- **Realistic and scary horror** (quindejason, 23 Dec 2026): "realistic and scary, like yea should be dark". **How (Claude's proposal, not confirmed):** believable sizes and materials, worn and dirty surfaces, muted colours, no cartoon shapes. Show the cryptid rarely and let sound and shadow do the work.
- **It should look like a professional studio made it** (quindejason, 23 Dec 2026): "make it look like it was made by a professional studio", said about the maps, the screens and the lobby. **How (Claude's):** no bare coloured blocks. Every surface has a real material, every room has a reason for what is in it, and every scene has one clear light source.
- **Brady's four monsters** (Brady, 23 Dec 2026): match the sheets Brady sent, in `art/our-four/`. On the Wendigo: "i want wendigo to be the classically portrayed one with antlers and creepy and stuff". **How:** the "Model" part of each page in `plan/our-four/`.
- **A million-dollar look** (Brady, 23 Dec 2026): "this game gotta look like a high qualit million dollar budget studio production, 10000x better than any horror game out there. Engaging right off the bat, fun for everyone, and keeps players hooked." **How (Claude's proposal):** finish one case completely before the next, and pass the checklist under "The quality bar" in `plan/our-four/KEEPING-PLAYERS.md`.
- **The small things matter too** (quindejason, 23 Dec 2026): "make sure all the little things look good too, like houses and everything make it all look realistic and horror aesthetic". **How (Claude's):** check each building inside and outside, at night, by flashlight. Weather it, stain it, clutter it.

## Colours
quindejason hasn't chosen any. **Claude's default:** near-black blue nights, warm weak lamps, aged paper `206,196,170`, ink `38,32,28`, and stamp red `146,30,24` kept for danger.

## Cryptids (the creatures)
- **Match Brady's sheets for all eight** (Brady, 23 Dec 2026): `art/our-four/` and `art/other-four/`. The new Bigfoot, Yeti, Mothman and Chupacabra replace the look of the built ones, which stay as originals. Brady on the current game: "we dont love jasons current game its buggy and most animations, models, vibe, cutscenes, all suck".
- **High quality, polished, precisely animated** (quindejason, 23 Dec 2026): "make the models for the cryptids but make them all high quality and 100000x better with polish and with extreme precision in animation and quality". This replaces an earlier "dont polish the entities themselves". **How (Claude's):** sculpted bodies with real skin and fur textures, a full skeleton, feet that never slide, and a different way of moving for each one.
- **Brady on the four built bodies** (23 Dec 2026, from the pictures): "I like moth man, idk if this was the goal but yeti and big foot dont look like how i would imagine them like bigfoot should have a more monkey face ig? or gorilla or smth". On the chupacabra: "maybe could be a bit bigger and ithink he looks a bit too like retro? like some creature from an old fallout game like not a modern enough look like low quality ype". **How (Claude's reading):** the table in `method/README.md`, "Favourites set the style". quindejason decides the look and hasn't answered yet.
- **The way a creature is made** (Brady, 24 Dec 2026, approved with El Silbón's model): sculpted in Blender from Brady's sheet, with the front, side and back laid over it and measured. Real proportions, painted cloth and skin, and hat, hair, clothes and sack as pieces of their own. **Make the other seven the same way.** How: `art/source/el-silbon/`, `method/CREATURES.md`.
- **Claude's picks, built but not approved yet:**
  - **Chupacabra:** a starved, hairless coyote. Dark wrinkled hide with raw, blotchy reddish skin, tall ears, wet black eyes with a dim red slit, needle teeth in a jaw that opens, dirty horn claws, bristles down its spine.
  - **Mothman:** dusty brown-grey, a dark fuzzy skull over a pale collar, feathered feelers, huge faceted red eyes, long curved claws, tattered moth wings with a false red eye on each.
  - **Bigfoot:** a dark gorilla face with real amber-brown eyes under heavy lids, stained fangs, a shaggy brown coat with lighter orange-brown strands.
  - **Yeti:** a frozen giant with a cracked bone skull, hollow sockets with a cold blue point deep inside, long fangs, icicles, an open ribcage and bare backbone, a shaggy grey-white coat and mane.
  - Muted, dirty and dry on all of them. Only eyes, teeth and noses may shine.
- **Skin never darker than about 40 of 255 on average** (Claude's rule): below that, a flashlight turns it into flat grey plastic.
- **The Skinwalker follows the Appalachian stories** (Brady, 26 Dec 2026, passed on by the coordinator, not a quote): like the modern pictures of the Appalachian skinwalker; the first body, pale and bald with a blank face, didn't convince. **How (our reading):** a pale human face that doesn't fit (skin .56 .49 .41, rim round it, 5 degrees crooked), a grin wider than a mouth, pale discs deep in dark eye holes, long black hair over a grey, starved body with an animal's hind legs. No antlers, that is the Wendigo. Build log: `method/builds/double.md`.
- **The Skinwalker, new body** (quindejason, 28 Dec 2026, a long description and a trail camera picture): "closely resemble the pale humanoid captured in the trail camera photograph", "Its horror should come from its uncanny resemblance to a human being", "something that could genuinely be photographed by a trail camera". No antlers, fur, claws, glow or cartoon grin, "Keep the blood subtle". **How:** round bald head, heavy rounded shoulders above it, long arms spread wide, milky eyes without pupils in raw red lids, a small open mouth. Colours and shapes in `art/source/skinwalker/`, log in `method/builds/skinwalker2.md`. **The first version was too smooth for him** (28 Dec): "make it look 1000000000x better and scarier and look at our other creatures for reference". So: cords and creases like the Wendigo's, black sockets, hands and feet that go black, dirt in every fold. **Approved** (28 Dec, 02:52 ET, asked "Is this the look you want?": "yea"). It replaces the haired body of the line above once it is in the game.
- **The townspeople of Sallow Fork carry lanterns, never flashlights, and do no tasks** (quindejason, 28 Dec 2026: "the npcs should[n't] be able to complete tasks or hold flashlights they hold lanterns"). **How:** `Looks.Lights.Town`, `ReplicatedStorage.Lamps.Lantern` 1.3 studs tall, light (255, 186, 104), range 15, brightness 1.1, no beam.
- **Ads are scary from the first to the last second, no jokes and no chat bubbles** (quindejason, 28 Dec 2026, about the reel: "get rid of this corny ahh intro and outro shit is supposed to be scary"). **How:** real pictures of the game, the typewriter letters of the logo, few words, silence before the scare. `method/film-videos.md`.
- **People in a film don't stand in each other** (quindejason, 28 Dec 2026, about the losing film: "are they not all cluttered together"). **How:** at least 4.7 studs from one to the next, more than four in two rows with the back row in the gaps.
- **He jumps out of the skin he wears and it stays on the ground** (quindejason, 28 Dec 2026: "i was to see the empty skin carcass on the ground and its like looks like loose skin"). **How:** `method/builds/skinwalker-lunge.md`: cloth from Blender, all `Leather`, inside (64, 16, 14), 80 s.

## Players and other characters
- **Everyone in a cutscene is a Roblox avatar** (Brady, 23 Dec 2026): "any character shown in a cutscene should be a roblox avatar". **How (Claude's):** normal R15 avatars, the players' own where it fits the story. Monsters keep their designed bodies, El Silbón included. This replaces the modelled actors below in our films.
- **Claude's picks, built but not approved yet:**
  - **Actors in the opening films:** a rancher (1940), a driver (1966), two loggers (1958) and a climber (1951), in worn, dirty clothes of their time. Picture: `art/films/people-lineup.jpg`. The rancher's face can take a close-up. Keep the others' faces in shadow or at a distance.
  - **Goats:** thin ranch goats with faded, dusty coats, dull knees, and amber eyes with a flat pupil. The first coats were clean and bright and looked like toys.

## Maps, buildings and props
- **The Loch Ness map has the water in the middle** (Brady, 25 Dec 2026): "try to make the map water centered so the Koch ness isn't forced to be on land the most of the time, like if the players gotta be on land 50% of the time and on or near water the rest that seems good". Not done yet: `archive/NEXT-2026-12-25.md`, row 5.
- **Each cryptid has its own place and year** (quindejason, 23 Dec 2026): "the cryptid decides the map. like for example chupacabra, mexico 1940". **How:** buildings, clothes, tools and vehicles should fit that place and year. The first cases are in `GAME_GUIDE.md`.

- **The hall is a place to do things while you wait** (Brady, 27 and 28 Dec 2026): "Add a chess table to somewehre in the lobby"; people can sit on the hall's chairs; small physical signs, not UI, for the group, a like and Roblox Plus, "with a reward only where Roblox's rules allow". **How:** a walnut games table of about 1890 with an inlaid board and turned boxwood and ebony men, two of the hall's chairs (`art/source/archive/games.py`, kit ArchiveGames, asset 93847528444758); every chair, armchair and bench can be sat on; three notices on brass stands with a framed card, typewriter in ink, one red line (`Shared/Files.Signs`). Only the group's notice gives something (50 Evidence once: the polish pass's own number). Details: `method/builds/hall-games.md`.

## Lighting, weather and fog
- **Darker maps** (Brady, 23 Dec 2026): "maps need to be darker". **How:** not measured yet. The values go here once Brady has approved a map.
- **Dark, with flashlights** (quindejason, 23 Dec 2026): "should be dark and players should use flashlights". **How (Claude's proposal, not confirmed):** the flashlight is the main light, with a few weak lights from the period, such as lanterns, to guide players. Keep faint moonlight so that a player with no flashlight can still make out shapes. Check it on a phone screen.

## The monster player's view
- **First person** (Brady, 23 Dec 2026): "Monster veiew should be first person". **How (Claude's):** each new body comes with arms that look right from its own eyes, and attack and kill moves made for that view. Built for El Silbón, on since 24 Dec 2026: `Cinema/Hands`. The four older bodies keep the camera behind them until their new bodies come.

## Menus and on-screen text
- **No boxes in the lobby either** (Brady, 26 Dec 2026), about buttons with outlines and dark fills: "they need to be more lowk rn the fucking UI element is js too dam much and too dam blocky, it doesn't fit into our story at all". **How:** `View.say` (18, price paler) and `View.tag` (14, transparency 0.22) straight on the picture, one ivory line of 1 pixel at the edge, brighter under the mouse. Example: `Client/Odds`.
- **Studio quality** (quindejason, 23 Dec 2026): "polish the uI". **How (Claude's default, not confirmed):** an old case file. Typewriter letters (Special Elite), aged paper, red ink stamps, and as little as possible on screen during the hunt.
- **The name of the game is "Who's Hunting You Tonight?"** (Brady, 27 Dec 2026): "Wait the title of the game is Who's hunting you tonight? So fix that", when he saw CRYPTIDS over the lobby. **How:** the picture over the lobby is `Art.Logo` (131707955066121, 1024 x 320, `art/ui/logo.py`): two lines of the typewriter, worn, in ivory (226, 218, 198), the word YOU in red (204, 46, 36), a soft darkness behind the letters so they read in front of the moon. `Client/Hud` shows it 512 x 160 at the top middle for six seconds when you come into the lobby, then it fades in two (the fading is the polish pass's own choice: the name stood across the hall's sign and the moth). Wherever a player reads the game's name it is this one. "Cryptids" stays as the name of the repo and inside the code.

- **Evidence has a sign of its own** (Brady, 27 Dec 2026): "give evidence an icon like a question mark on a small scrap of appe or msth or like a coin with a question mark u pick". **How:** the scrap, because everything else is a case file: a torn piece of the game's paper, a typed red question mark a little askew, a soft shadow. `Art.Evidence` (70835317746690, 256 x 256, `art/ui/evidence.py`), shown wherever a sum of Evidence stands (`View.image(parent, View.Art.Evidence, ...)` in `Client/Purse`), never smaller than 18 pixels.
- **The lobby has menus, each with a picture and its own key** (Brady, 27 Dec 2026: "change the keybinds for lobby menus", "There are like no lobby menus rn? add a lobby menu for robux shop as well and some other thing"; 28 Dec: a settings menu, icons on the buttons, the bottom left smaller). **How:** four lines at the left edge, picture, words, key cap: Looks and voice (Z), Shop (X), Case files (C), Settings (V); the key L is gone. Pictures from `icons.png` and `icons_menu.png` (72259399580921). With a mouse the whole edge is a fifth smaller than on a phone. `Client/Purse`.
- **Every monster has a case file that can be read** (Brady, 28 Dec 2026): "add a UI menu or smth to the lobby or while spectating that lets you see all the case files for the diff monsters which describes their abilities, passives, unique characteristics, the setting and a brief overview of their lore, and the objective of the survivors to win. It should be in our style and aesthetic and formatted like a real case file and each one has one u can read". **How:** on the Case files page an open monster's card opens its file: photograph, case number, name and place at the left, three leaves at the right, THE CASE, WHAT IT DOES, HOW TO LIVE, typewriter in ink on the paper, the one warning in red. Whoever watches a round has "Case file" (C) at the left edge, which opens tonight's. The words are in `Shared/Files`; names, cooldowns and what the survivors carry are read from `Shared/Config`. Sealed monsters can't be opened.
- **A loading screen** (the polish pass's own design, asked for by the coordinator, 27 Dec 2026; Brady has seen pictures and not answered): the night wood `loading_night.png` (103830385863467), fog drifting across it (125820043232057), the game's name, a thin line that fills, one warning line about a monster of tonight's draw. `ReplicatedFirst/Loading`.

## The roll
- **It has to be frightening** (quindejason, 23 Dec 2026): "make the roll actually scary make it 1000000000x better and high studio quality". **How (Claude's):** a row of lit glass bays runs past a thin line, creeps one too far and snaps back (Brady's reference video, `method/CINEMATICS.md`). In the game since 24 Dec 2026. It took the darkness, the silence and the roar from the corridor before it.
- **Only silhouettes until it is chosen** (Brady, 24 Dec 2026, who calls the selection "actually solid"): "make the dudes in the cages silhouette rather than the whole model, and the red claw mark can be gotten rid of". **How:** a lit pane behind each body and no light in front of it, `Cinema/Reel`, `CinemaBuilders/ReelHall`.
- **It lands, stays, and then goes in** (Brady, 24 Dec 2026): "land on it and stay for a second before zooming in". While it zooms in, "it just says the name of the monster nothing else", in huge letters. **How:** latched at 6.6 s, still until 8.0 s, half a second of zoom, and the place and year only come on the case file after it.
- **A narrator, like in the TikToks** (Brady, 24 Dec 2026): it says who will be hunting you tonight while the row spins, and then calls the name, drawn out, "like WENDIIIGOOOOOOOO". **How:** Roblox's own text to speech, lowered, stretched and pitched by `art/source/tools/voice.py`. Our own words and sounds, nothing taken from the video. Brady hasn't heard it yet.
- **ElevenLabs instead of Roblox's own voice** (Brady, 24 Dec 2026): Brady has a plan there and sent a guide: whisper, demon or creepy narrator voices, names written stretched ("KRAM-PUUUUSSSS", "WEN-DI-GOOOOO") and Stability turned down. **How:** six samples were sent the same evening, Brady picks one by ear.

## Cutscenes
- **Every night starts with a cutscene** (quindejason, 23 Dec 2026): "each night starts with a cutscene". **How (Claude's proposal, not confirmed):** about 15 seconds, showing the place, the year and what went wrong. The chupacabra one is described in `GAME_GUIDE.md`.
- **One narrator in every monster's opening** (Brady, 24 Dec 2026, as an idea: "ion think tis bad idea"): a man of about 40, deep and calm, close to the microphone, slightly raspy, a faint European accent, "restrained dread". "The horror comes from how casually he describes terrifying circumstances." No trailer voice, no heavy whispering. **How:** ElevenLabs Voice Design with Brady's own prompt, 125 to 140 words a minute, speed 0.92. Three takes were sent, Brady picks one.
- **One narrator for everything, chosen** (Brady, 25 Dec 2026): "we should use the same narrator for everything. so n1 is the best", and after hearing the roll "keep the narrator voice its perfect". **How:** the ElevenLabs voice "Monster Narrator" (Voice Design, about 40, deep baritone, calm, slightly raspy, a faint European accent). He never sounds excited: "The roulette creates the excitement. The narrator creates the dread."
- **How he says a monster's name** (Brady, 25 Dec 2026): "one continuous utterance", "a subtle upward glide of approximately 2–4 semitones", "Never switch vocal registers", "like the narrator is savoring the name". The first try jumped 20 semitones: "no no no all wrong". The second (about 3 semitones, `art/source/roll/narrator.py`): "names are good for the most part, they are a bit slightly too dragged out and slow". So: nearly the pace he recorded them at.
- **Say every name and place right** (Brady, 25 Dec 2026). KRAHM-puss, WEN-dih-go, YEH-tee, choo-puh-KAH-bruh, lock NESS, tih-ROHL, and el seel-BOHN with a very soft b ([Wiktionary](https://en.wiktionary.org/wiki/silb%C3%B3n): silˈbon). Brady first thought "el seebon" and has both versions to compare.
- **The roll is approved** (Brady, 25 Dec 2026): "the roll is perfect". It ends on the name: "the tik tok copying can stop after KRAMPUSSS", then "just go into the opening cinematic". No date, time, place or case file.
- **Nothing at the start says "One of you is not human" or "Do not get caught"** (Brady, 25 Dec 2026): "thats not what the game is about". **How:** "Tonight's monster" and the player's name.
- **ElevenLabs is for more than voices** (Brady, 25 Dec 2026): "feel free to use it for anything else besides voices that we migth need it for". Credits are limited, so plan a generation before making it.
- **The first line of every film is town, country, year** (Brady, 25 Dec 2026): "Make sure it follows the same format tho at the start of the cinematics like, town, country, year or smth like that". **How:** the first caption of the first shot, `"Caño Callado, Venezuela, <red>1974</red>"`, and the same `Place` in `Shared/Config` for the title at the end. Towns are made up: look the name up first, so that it isn't a real place. So far: Caño Callado (El Silbón), Siding Nine, Canada (Wendigo, after the sign on its map), Glockenau, Austria (Krampus), Inverdhu, Scotland (Loch Ness Monster). The names are Claude's.
- **Follow the reference video** (Brady, 23 Dec 2026): both Claudes should understand "how exactly the cinematics should work" and build them the same way. **How:** `method/CINEMATICS.md`. It differs from the two lines around this one: no creature in the opening. quindejason has not answered yet.
- **Films follow the missions as they are now** (Brady, 26 Dec 2026): "match the new two part objectives and monster skill sets", "u dont need to fully specify the monster abilities, just their core mechanic and what to look out for", "all the new cutscenes need the new maps and sound effexts too". He wants to see them only when they are fully up to date. **How:** both jobs, one rule and one sign in each film, `plan/FILMS.md`. No drafts, no version without the narrator.
- **The style for all openings** (Brady, 24 Dec 2026, on El Silbón's second film): "I love the new el silbon cutscene", "it looks so good". Four long takes in 47 seconds, one idea in each, the players in it as avatars. **Make the other seven like it.**
- **Give people time** (Brady, 24 Dec 2026, on El Silbón's first film): "it's a bit rushed", "give us time to process each thing abt the monster and each task", "Make the cuts smoother overall, seems very abrupt in some parts". **How (Claude's):** few long takes instead of many cuts, one idea in each, about 3 seconds for a line and a pause after it. The camera moves on by itself. Go through black only where the place changes. This replaces "about one cut a second" for our openings.
- **Explain the one rule, not the monster** (Brady, 24 Dec 2026): "sum abilities n stuff dont need to be mentioned", "the edplaianing of the core mechanic which is the whistling and the bones is cool and good". **How:** the film shows what makes this monster different and what the job is. Nothing else.
- **Two sides of a rule need two different people** (Brady, 24 Dec 2026): "that woman is the example for the loud whistle, and someone else is the example for the faint whistle". For the near one: "a tall silhouette behind them that extends off screen so u js see the legs and some of the torso". **How:** the only light is behind them both, his head is always above the picture, and nothing on him can be made out. The outline is still that monster's own: see Corrections, 24 Dec.
- **Nothing stops dead** (Brady, 24 Dec 2026): "The dancing stops too suddenly at the start". **How:** the music finishes its bar, the instruments drop out one by one, and people stop one after another.
- **The players' part must belong to the story** (Brady, 24 Dec 2026): "does being the band have to do with the objective and plot of the map or nah". **How:** the band is who he comes for, because they played past midnight.
- **Show the monster once, where it means something** (Brady, 24 Dec 2026, on the Wendigo's first film): "shows his silhouette too much and at random times, leave the silhouette out unless it's necessary". **How:** one silhouette in the whole film. For the Wendigo: a man carries too much food, antlers look round a tree behind him, it steps out slowly, and his lantern dies as it comes into view. Pale fog behind it, so that it is one clear black shape.
- **Hint at how it kills** (Brady, 24 Dec 2026): "have frost come onto the screen during the opening cutscene a little bit", because its kill ices your screen over. **How:** `ice` in a shot of `Client/Film`. Every monster gets a hint of its own.
- **No black bars** (Brady, 24 Dec 2026): "the black bars cut off krampus a bit on the top so i think we gotta not have those in the game". **How:** films and the roll fill the whole screen, captions have a dark edge of their own.
- **A vote to skip** (Brady, 24 Dec 2026): "u need 90% to vote yes to skip". **How:** `Config.Skip`, a small key and the word "Skip" at the bottom, one mark for each yes it takes.
- **High studio quality horror** (quindejason, 23 Dec 2026): "make the cutscenes loook 100000000x better with high studio quality horro". **How (Claude's plan, being built):** film-style camera moves, horror lighting, tight pacing, sound timed to each shot, silence before the scare, and a real scare at the end.
- **The rules our films follow** (quindejason's Claude's choice, partly taken from `method/CINEMATICS.md`. **Nobody has approved them, and they are not quindejason's preference**):
  - One event and one strong light per shot. Warm means safe, blue means outside, red only for danger.
  - Hard cuts, slow moves inside a shot. Shots of about 1 to 3 seconds.
  - Captions of a few words, with only the word that matters in red. No game screens.
  - Silence before the scare. Its loudest moment lands exactly on the cut to black.
  - Something dark in front, one lamp behind or below, mist in the light. In the dark, show only the eyes.
  - The creature is shown, and the film ends on it. This is where we differ from Brady's line above.

- **The Loch Ness Monster's film has to change** (Brady, 25 Dec 2026): "the Loch Ness is very glitchy and the breaths out is sound dumb. Make the Loch Ness less visible, like in the other ones how u barely get to see the monster". **Rule for all films:** the monster is seen once, far away or as an outline, and everything else is signs of it. **How:** `method/builds/loch-ness.md`, "The film, third version".

## Effects and animation
- **Models and animations in Blender, for almost everything** (Brady, 23 Dec 2026): "all animations and models in blender dude, for almost everything". **How:** `method/README.md`.
- **Extreme precision** (quindejason, 23 Dec 2026): see Cryptids above.
- **The whole body moves, and it has weight** (Brady, 24 Dec 2026): "they need more torso? Head, and arm movement when they walk and run", "incorporations of all limbs, regardless of what they are doing", "it's like he walks but their is no real weight behind it". **How:** `heft` in `Shared/Moves`: the body falls onto each foot, and chest, shoulders, head and arms follow one after another, each a little later.
- **Some walk upright and sprint on all fours** (Brady, 24 Dec 2026): "like the wendigo". **How:** `gallop` in `Shared/Moves`. It goes down on its hands after 0.7 seconds of running.
- **Limbs bend at joints, skin never stretches** (Brady, 25 Dec 2026, on the Loch Ness Monster's flippers): "it looks like the skin stretches rather than actually moving like a real joint or limb". **How:** stiff pieces between real joints, the pivot at the armpit, and the stretch measured in Blender before anything is uploaded (`method/builds/loch-ness.md`). In the same message he approved its neck: "The lockness neck is good".
- **A kill is one motion** (Brady, 24 Dec 2026): "as soon as it's determined that the player is gonna die, they get pulled into an animation", "in the same motion". For the Wendigo: knocked down, the antlers slam into the ground, it roars, and "from the players perspective they get iced out". **How:** `Shared/Curve` carries a move through its keys instead of stopping at each one.
- **It swims in the water, not on it** (Brady, 25 Dec 2026): "It looks like Loch Ness swims on top of the water". **How:** only the neck and a strip of the back are out: `float = -1.45` in `Cinema/Moves/LochNess`, and the ground it feels under it is the bed (`IgnoreWater` in `Client/Serpent`).
- **Claude's rule:** flashes stay at least about 0.34 seconds apart, and players who turn on reduced motion get calmer scares.

## Music and sound
- **All sounds very good and refined, with ElevenLabs where we can** (Brady, 25 Dec 2026): "make sure all sounds r very good and refined, if u can use elevenlabs to make them that'd be great". Not done yet: `archive/NEXT-2026-12-25.md`, row 14.
- **Much better sound effects** (quindejason, 23 Dec 2026): "make sure sound effects are improve by 1000000000x", and later "fix the sound effects when rolling them". They didn't say what sounded wrong in the roll. **How (Claude's):** real recordings only; several takes of each sound so nothing repeats; one growl at a time; full silence before a scare; the loudest moment of the roar lands exactly on the face.
- **Where the sounds come from:** Roblox's free licensed libraries, Pro Sound Effects and APM Music. Don't use anything else without checking its licence.
- **El Silbón makes no sound when he moves** (Brady, 24 Dec 2026): "make sure el silbon is silent when he moves, but he has a forced whistle every 8 seconds, and the faintness is the indicator of how far he is, but u can't tell the direction". **How:** `Config.Cryptids.ElSilbon.Whistle = 8`, on one beat for everybody, played without a direction in `Client/Score`.
- **Spoken calls instead of voice chat** (Brady, 24 Dec 2026): "voice lines that they click a button to say", which the Wendigo can copy, in "2 female ones and 2 male ones depending on if the persons Roblox character is female or male". **How:** `Shared/Voices`, six voices, a wheel in `Client/Calls`. **The same lines on every map, picked by the player** (Brady, 27 Dec 2026, instead of a wheel for each monster): "keep voicelines consistent for players across all maps", "12 good all rounder voicelines", "have 6 be auto equipped", and in the lobby's cosmetics menu players "change their voice and which voicelines they have equipped". **How:** `Voices.Own` (the twelve are Claude's pick, Brady hasn't judged them), `Client/Lines`.

## Corrections: don't do these again
| Date | Who | What was wrong | Do this instead |
|---|---|---|---|
| 23 Dec 2026 | quindejason | The roll wasn't scary | A real scare: see The roll |
| 23 Dec 2026 | quindejason | The roll's sounds needed fixing | See Music and sound. The new mix still needs their ear. |
| 23 Dec 2026 | quindejason | The cutscenes weren't good enough | See Cutscenes |
| 24 Dec 2026 | quindejason | The whole first version: "this looks absoluetly trash", "its also really laggy", "scrap all of the unnecessary changes" | Brady's side makes the look. Keep 60 frames a second. Show small pieces early instead of polishing for hours. |
| 24 Dec 2026 | Brady | El Silbón's shadow in the film: "the silhouette looks rlly thick rather than skinny like he's supposed to be" | A stand-in or a shadow has the monster's own proportions. Lay its outline over the sheet before anybody sees it. Now: narrow waist, thin legs, long hanging arms (`art/films/el-silbon-v3-skinny-shadow.jpg`) |
| 24 Dec 2026 | quindejason | "sound effects r also just terrible" | Ask which ones, then replace them a few at a time and let them listen |
| 24 Dec 2026 | Brady | The Wendigo's first film: "pretty bad rn", "a bit janky in places", its outline "too much and at random times" | One silhouette, in the shot where it matters. See Cutscenes |
| 24 Dec 2026 | Brady | The red claw mark and the fully lit models in the roll | Silhouettes. See The roll |
| 24 Dec 2026 | Brady | Monsters that seem to glide | Weight in every step. See Effects and animation |
| 24 Dec 2026 | Brady | A Wendigo that depends on voice chat: "how is he gonna use ur friends voices if nobody uses voice chat" | Spoken calls on buttons. See Music and sound |
| 27 Dec 2026 | Brady | "El silbon counting looks dumb both from player perspective and monster perspective". No bone was ever seen, his hat hid his hands from the front, the sack hung in front of him like an apron, he himself saw a white lump of cloth | **An ability shows the thing it is about**, from both sides: he holds up one bone at a time. One clear pose, held still, then the next. Look at every ability in frames near, far, from behind and in first person before anybody plays it. See `method/el-silbon-design.md` |
| 27 Dec 2026 | Brady | "In the lobby el silbon doesn’t hold sack with his arm", "el silbon holding his sack and resetting after an attack is a bit glitched" | **What a monster carries never leaves its hand**, also between two moves and when it only stands on show. The way back from an attack is a move of its own: draw it, and look at it in frames |

## Approved examples: match these
These set the style for everything else, and the list grows as we build. How to add one: "Favourites set the style" in `method/README.md`.

| Date | Who | What | Image or location | Why it works |
|---|---|---|---|---|
| 23 Dec 2026 | Brady only. quindejason hasn't said. | Mothman's body | `art/creatures/mothman-front-night.jpg`, built as in `method/builds/creatures.md` | Claude's reading: one clear shape, huge eyes, pale collar against dark body, believable fuzz |
| 24 Dec 2026 | Brady | El Silbón's model | `art/our-four/el-silbon-our-model.png`, made by `art/source/el-silbon/` | It matches the sheet from three sides, and looks real without being bloody |
| 24 Dec 2026 | Brady: "I love the new el silbon cutscene" | El Silbón's opening film | `art/films/el-silbon-v2-1-the-dance.jpg` and the others beside it, `Cinema/Films/ElSilbon` | One idea at a time, slow takes, the band is part of the story |
| 26 Dec 2026 | Brady: "Way better" (passed on by the project's coordinator) | El Silbón's new village, Caño Callado. **The bar for every other map** | `method/builds/el-silbon-map.md`, built by `CinemaBuilders/ElSilbon` from `art/source/pueblo/`, `workspace.Maps.ElSilbon` since version 413 | Claude's reading: every board, tile and wall is a real shape with its own surface, warm lamps lead the way, nothing cuts through anything, every house has a purpose |

## Where the art comes from
- **Trees and plants:** free Creator Store models by Letaij (130515502281374, 127842791600963, 113109119460825) and cube3D (100678529811394, 136401077360766, 109914093904607, 82578726301533, 90939152570883), with their scripts removed.
- **Materials:** ambientCG textures (public domain, CC0) from the free pack 9533411349.
- **Props and creatures:** generated with Roblox Studio's own tools and uploaded to the account that owns the place.
- **Screen pictures:** drawn by a program Claude wrote. They are in `art/ui`.
- **Goats, film actors and light effects** (made with Studio's tools and our own scripts on 23 Dec 2026). Details in `method/builds/goats-and-people.md`:

| What | Asset ids |
|---|---|
| Goats' coats | Grey 77717959288118, Brown 102586228458618 |
| Rancher, colour / roughness | 140266568909479 / 106861764069581 |
| Driver | 86953561945329 / 128384197983544 |
| Climber | 78636939810346 / 86238936990980 |
| Logger | 126887418308479 / 72191084215456 |
| Second logger | 111538660421052 / 109098017776415 |
| Eye that shines back (`Art.Glint`) | 129573834545264 |
| Beam of light in fog (`Art.Shaft`) | 100371202870290, not looked at in a picture yet |

- **Never use** models copied out of other games. The Creator Store pack "MWR - Foliage" is one.

## Questions for quindejason
Answers go under the topics above. Then delete the question.
1. How gory should it be? (Claude suggests little or no blood: shadows, sounds and a cut to black.)
2. Is there a game, film or picture that already has the feeling you want?

## Taste shown in another game (background only)
For the lobby of [fnaf-company](https://github.com/quindejason/fnaf-company/blob/main/ART_DIRECTION.md), quindejason chose a realistic, scary look over a cartoony one: night, thick fog, a few flickering lights, muted colours, and a slow, creepy drone for music. **These are not decisions for Cryptids.** Use them to ask better questions, not to skip asking.

### Lobby centrepiece (26 Dec 2026, Brady)
Brady settled it, told to me by the project's coordinator: **Mothman is the centrepiece of the lobby.** How: his own body at 1.25 of his size, hung on chains at (0, 28.5, -2) under the glass roof, the moon (image 73319876272069) right behind him, the other six in glass cases in a half circle below. The warm look of the hall is my own default, not Brady's word.
