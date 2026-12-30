# Lessons

Problems that cost time, and what fixed them, so nobody solves the same one twice. Group them by topic. For each one, write:

> **What happened**, the cause, the fix with exact steps or values, who found it and when, and whether the fix was tested.

General Roblox lessons from quindejason's other game are in [fnaf-company](https://github.com/quindejason/fnaf-company/blob/main/roblox/lessons.md). Check there too.

All of these were found by quindejason's Claude on 23 Dec 2026 while building in Studio. The fix was seen working unless the line says otherwise.

## Generated models and textures
- **A creature pipeline that works:** `generate_mesh` (one piece, 20,000 triangles, arms held away from the body) → `generate_texture` (Quality) on that mesh → `auto_setup_avatar` (Development, extra joints on, front angle aligned). Texture before rigging. The result is a skinned body with fingers and toes. Allow 3 to 5 minutes for the rig.
- **`generate_avatar` dresses creatures like people.** It gave Bigfoot and the chupacabra trousers and boots, after more than 15 minutes. Use the pipeline above.
- **The texture tool paints colour words literally.** "Yellowed" gave yellow paint, and "blue-black" gave bright blue. Use plain, matte wording and end with "muted, no bright colours".
- **Gore words are refused by the filter.** Describe the creature without blood.
- **`generate_material` didn't work** for us. We used the ambientCG pack listed in `ART_DIRECTION.md`.
- **Check what a material variant really looks like.** `CaseConcrete` turned out to be cobblestones on 293 parts. Fixed: the variant is gone and both maps were rebuilt.

- **The automatic skeleton pins faces to the chest and knows no jaw.** Turning the head stretched the neck and chin. Give the head its own bones, weigh the skin again, and put a dark plug in the neck so no gap opens (`Maw`, `Extras.throat`).
- **Eyes, sockets and open mouths on generated models are only painted on.** Cut the hole and build real eyeballs, lids, gums and teeth.
- **For people, ask for a "photogrammetry scan of a real" person.** "Film character", "lumberjack" or "helmet" give toys. The full sentence is in `method/builds/goats-and-people.md`.
- **Meshes with bones you added yourself** arrive without `Bone` objects. Create them, with the same names and places.
- **Generators refuse to run during a playtest,** and too many skins at once give error 429. Wait for the time it names.
- **Vertex and face colours are ignored on a part with a SurfaceAppearance.** Paint the texture instead.
- **Try textures without uploading:** `Content.fromObject(editableImage)` on a SurfaceAppearance shows at once while editing. Give all its maps that way, or none.
- **Players see one baked "texture pack" per skin, not its pictures.** Uploading many at once is refused without a word, and those parts are plain in the real game. Build one SurfaceAppearance, copy it to every part, one creature at a time, then run `Make.settle`.
- **Skins that are plain white in your Studio window can be fine everywhere else.** After about 11 hours of work, Bigfoot, Mothman and several props stayed white in ours, in the editor and in a playtest: the pack id was empty, or the upload gave error 429. The same 14 pieces (four creatures, ten props) were all painted in a freshly started Studio. So before you repair a skin, start Studio again and look. (`Make.renew` makes a new pack if one is really broken.)
- **To test skins without touching the shared place:** write a tiny local `.rbxlx` that holds only those parts and open it in a second Studio with `open -n -g -a RobloxStudio <file>`. One account can't have the same shared place open in two windows.
- **A picture that can't fail:** put it straight into `MeshPart.TextureContent` and pick a fitting material (the goats use Fabric). Nothing has to be baked.
- **A neon `MeshPart` does show vertex colours,** and its `Color` multiplies them. The lantern's glass glows and dims that way.
- **Centre an edited mesh before `CreateMeshPartAsync`:** move its points round their own middle, or the part turns up somewhere else.
- **Clone the whole builder folder** when a builder needs its neighbours: `require(ServerStorage.CreatureBuilders:Clone().Goats)`.
- **Thin sheets such as wings and fur cards:** a double-sided sheet is lit from the wrong side. Use two single-sided sheets back to back for wings, and single-sided cards for fur.
- **`EditableMesh:AddBone` needs `Virtual = false`,** and a bone named after a body part has to sit exactly on that part's joint.

## Bodies and animation
- **Humanoids switch torso and head collisions back on.** Setting `CanCollide = false` doesn't last. Put the parts in a collision group that touches nothing.
- **Bodies made by a script fall into loose blocks when they die.** Set `Humanoid.BreakJointsOnDeath = false`. For a limp body, switch off its AnimationConstraints (all but `Root`): the ball sockets underneath do the rest.
- **Carrying a victim during a kill:** the server anchors both, and each player's device moves the visible body through the `Root` joint's Transform. No fight over who owns the physics.
- **Move anchored bodies with `PivotTo`,** or the skin stays behind.
- **A player who picked something up couldn't move at all,** and even hung in the air. The item was built at the middle of the world and put into the character there. Its grip jumped to the hand through the `Weld`, but the pieces on `WeldConstraint`s kept their distance, about 15,900 studs on the Loch Ness map, and that held the body still. Fix, by bradyf81's Claude on 25 Dec 2026: `model:PivotTo(actor.root.CFrame * weld.C0)` before `model.Parent` in `Kit:carry`. **Don't take that line out.** Tested by quindejason's Claude the same day: 11 items walk normally with it, the oil can and the bone freeze without it.
- **To pose a body in the editor, anchor every part of it first.**
- **Rays can hit people you meant to ignore.** Even with `RespectCanCollide`, the ray that looks for the floor hit torsos, because a Humanoid keeps switching their collisions back on, in the editor too. Give the ray a list of everybody (`Bodies.crowd()`).
- **`BillboardGui.StudsOffsetWorldSpace` is measured in the part's own space,** in spite of its name. Convert with `PointToObjectSpace`.
- **Check for parts passing through each other with a program,** not by eye: `CreatureBuilders.SelfClip` found hands 0.7 studs deep in chests during kills that looked fine from the front.

## Flickering surfaces
- **Two surfaces in the same place flicker.** `MapBuilders.Clipping` compares every pair of faces that overlap, found about 3,600 pairs on the maps, lobby and corridor, and moves them apart by a hair. It runs on every rebuild. Tested: 0 left everywhere after the rebuild. **Maps built with `CinemaBuilders/MapKit` never run it.** For those, Brady's Claudes use the newer check in his private vault (`playbooks/no-clipping.md`), which has not run in Studio yet.

- **A floor ends 0.2 before the outer face of its wall.** When both end in one plane, the whole wall flickers.
- **Cloth, paper and leaves are drawn from both sides.** Leave 0.05 of air behind them.
- **`TWIN=1` before a forge run** (`art/source/tools/twin.py`) prints every pair of boards in one model that share a surface.

## Light and dark
- **Very dark surfaces turn grey under a flashlight.** Roblox adds a grey sheen worth about 33 of 255 to everything. Keep skins and fur above about 40, warm-toned and rough.
- **A black, dense `Atmosphere` swallows light.** Set its density to 0 indoors and wherever a lamp has to reach.
- **The same lamp looks different in Soft and in Realistic lighting.** The game is Soft: lamps close to white clothes need about a third of the power, dark mirrors turn into black holes, and nothing throws a sharp shadow. Build and test in Soft.
- **New lights stay dark for a moment.** Shadowed lamps in the roll were late on the first showing. The corridor lamps now have no shadows, and the figures stand in front of the lamp.
- **Night screenshots come out black** if the camera jumps to a spot just for the picture. Hold the editing camera there for 2 to 3 seconds first, then capture without giving a camera position.

## Sound
- **A sound's loudest moment is often late.** Some roars peak more than 2 seconds in, so the scene cut away before the scare was heard. Measure the peak and start the sound early (`Sounds.hit`).
- **Silence makes the scare.** Stop every loop a moment before it.
- **Searching for audio is limited** to about 35 searches a minute.

## Building in Studio
- **`require` keeps the old code while editing.** Clone the module before running it again.
- **Look at one moment of a film without playing:** `ServerStorage.DevTools.Preview`. How: "To look at a film while editing" in `GAME_GUIDE.md`.
- **Screenshots come out tiny** while the Device Simulator or side panels such as the Asset Manager and the AI Assistant are open. Close them first, and open them again afterwards.
- **`tools/split_export.py` deletes every script you don't give it.** If you leave some out on purpose, bring them back with `git checkout -- <path>` before you commit.
- **To check movement from a recording,** turn the video into one sheet of small pictures with a short program. Claude can read that, and can't watch a video. The program isn't in this repo.
- **Grass grows through floors.** `Terrain.GrassLength` is down from 0.7 to 0.25.
- **In BuildKit, the fifth value of `b:light` is on or off,** not shadows. Set `.Shadows = false` on the light it returns.
- **`InputActionLabel` drew nothing** when we tried it. The key hints are our own.
- **Some free foliage looks like a cartoon.** Look at it at night, by flashlight, before planting a map with it.
- **Results of `execute_luau` are cut off at 100,000 characters.** Export scripts in pieces (`tools/export.luau`).
- **Code that contains `]]` can't be sent inside `[[ ]]`.** Use `[==[ ]==]`.
- **`upload_image` only takes web addresses.** Serve the folder on 127.0.0.1 and give it that address.
- **If the Mac's screen locks, Studio stops drawing:** screenshots fail and nothing that waits for a frame runs. Everything else keeps working.

- **A `ViewportFrame` in a `SurfaceGui` only shows from `PlayerGui`,** with `Adornee` set to the part. Inside the world it stays empty. And `PivotTo` on a model also moves the parts inside such a picture.
- **`string.upper` and `string.split(name, "")` work on bytes.** "Silbón" comes out broken. Go through `utf8.codes`.

- **Path finding looks through a wall that is only 0.5 thick.** Make the collision of thin walls 0.9.
- **`calm.py` made boards longer** when it moved them apart (7 studs became 9.8). It scaled all directions by one factor. Fixed 26 Dec: each direction grows by the same small step.
- **An open door leaf is solid too.** Walk every room once after the doors are in, or leave the leaf out.

## Speed
- **Big see-through particles are the most expensive thing we had.** Eleven mist clouds of size 24 cost a third of the graphics time. Use `Atmosphere` for fog.
- **Hiding thousands of small parts changed almost nothing.** Measure before cutting detail.
- **Soft lighting and no terrain grass** saved about as much again as the mist.
- **`Stats.RenderGPUFrameTime` jumps between about 10 and 22 ms by itself** on a Mac, because the graphics chip changes its speed. Never compare two single readings. Switch the thing on, off, on again within a second, at least 16 times, take the middle value, and run a control that switches nothing.
- **When a test puts things back, put back what was there.** Setting `Enabled = true` on every screen effect also switched on the depth of field that `Client/Night` keeps off, and that costs up to 10 ms. It looked like a problem of the game.
- **Lamps, lamp shadows, small shadows and chimney smoke in Krampus's village cost nothing we could measure.** Clouds cost 1.6 ms. All our scripts together take 0.8 ms a frame.
- **Measure with a fixed camera in eight directions.** Looking at the ground gives a false 60. Switch one thing on and off several times, because the numbers drift.
- **Give each mesh one `SurfaceAppearance`.** With two, the wrong one may win, and leaves turn into solid cards.
- **An error in a scenario's setup only leaves an empty objective box.** After changing a map, look for "Part 0 of 3" and read the server's log.
- **A bot that waits until it has reached a path point stops dead at each one.** `Humanoid:MoveTo` ends there, and the next order only comes a tick later. Head for the next point earlier, the faster it moves. And when the way was worked out while it ran, start from the nearest point, or it turns round.
- **A monster that gets stuck on banks and slides back is tripping.** `Humanoid:GetState()` says `FallingDown`. Turn that state off, on the server and on the player's own client. Making the slope gentler did not help.
- **Deep water and `Humanoid` swimming:** in the `Swimming` state a heavy body can't climb out. With `Swimming` off it walks on the bed at full speed and climbs any bank.
- **In Edit, `InsertService:LoadAsset(id)` works for models of the group.** So one `execute_luau` call can fetch the packed scripts, run `Sync` and rebuild a map.
- **`TestPeace` freezes the monster** and a player's monster turns to where the camera looks. In a bite test turn `TestPeace` off, and hold the body's facing every frame, or every try is a miss that says nothing.
- **Footbridges have an invisible railing that blocks sight.** Whatever attacks from below has to look over it (`raised` in `Game/Combat`).
- **Record what was packed right after `Sync` says "written".** Otherwise the next `Sync` believes somebody changed the script in Studio and leaves it alone.
- **A film must not name numbered props of a map that is still changing.** Look for the nearest one to a spot. In Krampus's film the present went to the wrong house after three doors were added.
- **Studio's recorder stops by itself at 30 seconds.** Record a longer film in two halves.
- **`PathfindingService` finds nothing in Edit.** Every path is `NoPath` there, also across an empty field. Test paths in play.
- **Several people who all wait for the same moment speak at the same moment.** Six lost people called at once when the wind dropped. One shared "next one may speak at" fixes it.
- **`PathfindingService` needs about 3.5 studs more headroom than `AgentHeight`, and it works in steps of 4 studs.** A door 13.2 high is shut for an agent 10 high. A gate 9 wide can be shut for a radius of 2.45 and open when the house stands 2 studs further. Large roof parts turned by 45 degrees shut the whole room below them. A path to a point behind a wall may say "Success" and end outside.
- **Never touch ground made of our own terrain slots with `FillBlock`, `ReadVoxels` or `WriteVoxels`** (26 Dec 2026). They only know Roblox's materials: the snow turned into plain grass. Read and write it with `ReadVoxelChannels` and `WriteVoxelChannels` (`SolidOccupancy`, `SolidMaterialIndex`, `LiquidOccupancy`), and don't hand the `Size` it returns back in. `Terrain:CopyRegion` keeps the slots, so it is a good backup. Edit can show the changed piece brown until the next playtest: the data is right.
- **`require` from the command bar or `execute_luau` gets its own copy of a module.** Calling a client module there does nothing you can see. Send the event the game itself listens to.
- **Uploads for the group only work from the Studio window with the shared place open,** and Studio can't fetch files from this PC's own address.
- **A folder cloned for a test disappears if nothing holds it.** `_G.C = CinemaBuilders:Clone()`, then `require(_G.C.X)`.
- **Ground far from the camera looks melted in a quick picture.** Put the camera there, wait 6 seconds, then take it.
- **A copied place keeps `TestCryptid` on `ServerScriptService.Game`.** If that map isn't in your copy, the round hangs at "Pick".
- **A bot hunter stood at a house it can't enter for four minutes.** `Game/Bots` now gives up on somebody after nine seconds close by without a blow, for 25 seconds.
- **Everything that belongs to a hands-on job goes inside the task's own part.** `Client/Work` hides whatever isn't solid between the eyes and the job: the leather of the boots was gone and only the laces hung there, at the belfry only the bolts were left (26 Dec 2026).
- **A note in a model file must not be called `lamp`, `candle`, `flame`, `bell` by accident:** `Forge` gives many names a meaning of its own (list in `CinemaBuilders/Forge`). Use a word it doesn't know, such as `wick`, `hook`, `rope`.
- **Raycasts miss most meshes of a map** (`CanQuery` is off). To see whether something new stands in a wall, compare the boxes themselves with the separating axis test.
- **Pictures from Studio leave out every marker that is always on top.** Ask by script whether it is there.
- **A closing or opening film near many lamps burns out:** snow, bulbs and a cloud of light particles add up to white. Dim the lamps round the shot and use `LightInfluence = 0` for the cloud.
- **A test copy can carry an older body than the shared place** (26 Dec 2026). El Silbón knelt over nothing: his sack had no `Sack0` bone and no open sack. Read mesh ids and bones in the shared place and compare before you judge a pose.
- **A body that turns to dust from the feet up leaves a hat hanging in the air.** Let it sink while it dissolves: `Bodies.crumble` and a `PivotTo` downwards. The feet stay on the ground by themselves, so he collapses.
- **For a film, one bone per `Kit:shelf` name is enough:** `ReplicatedStorage.ItemShelf.Bone` is there on every client as soon as the scenario has called it.

- **`TestPeace` also switches `Combat.live` off** (26 Dec 2026): clawing, waiting at a gate and everything else that asks for it seem broken. Turn it off before you test what a monster can do besides hitting.
- **Record the end of a round once as a video and look at a sheet of stills.** Three faults of the Skinwalker's ending (somebody left behind walked out in the film, a white body, a name listed twice) had passed every test by numbers.

- **Furniture forgets the doors** (27 Dec 2026, the Yeti's houses). Stoves, a wardrobe and a closet stood in doorways and before escape windows, a bunk stuck out through a wall. Walk tests along the paths never noticed. Look into every house from above with the roof cut away: `see.py ... "a:74,70,100.1>74,0,100:28:day:62"`. Draw the leaf of the open door into the plan too.
- **Things in things without Studio:** `see.py ... clash` builds the map in Blender and lists every pair with its depth and spot, and for things in houses the way out. Trees in rocks and stoves in their own chimney are meant.
- **A point on the ground (`b:point`) can land on a roof or on the hill over a cave.** The Yeti started on top of his den. Say the height yourself.
- **Pale dust in the light of a torch is a white screen.** Dark, few and short does it.
- **A monster's own glow drowns the prints right in front of it.** Turn the glow down (`near` in `Client/Night`) before you make the prints brighter.
- **A test lobby can draw a monster whose map isn't in your copy.** The round then hangs at the pick.
- **Look at the frames of your own recording.** The sheet of stills showed a flat blue wall at the end of the tunnel that no test had found.

## Uploading pictures to Roblox without a file picker (27 Dec 2026, tested)
- **Studio's `open_cloud_invoke` uploads files from Brady's PC:** `POST /assets/v1/assets`, `assetType` "Image", the group as creator, then ask `/assets/v1/operations/<id>` for the asset id. The file has to be in a folder Studio may read. Nothing in the open place changes.
- **Icon and thumbnails of the game:** `PATCH /assets/v1/assets/<placeId>?updateMask=icon` or `previews`, `bodyEncoding` "multipart". `previews` replaces the whole list. Read the old ids first and write them down. Look at the operation it returns: "must be open use" means the picture is private and nothing changed. Upload it on the dashboard (Places > the place > Icon or Thumbnails) instead of opening it to everyone. Then `previews` accepts the new ids, and leaving an old one out takes it off the page without deleting it. (28 Dec 2026)
- **"Delete" in the dashboard's thumbnail list is for good.** To take a picture off the page, send `previews` without it, as a JSON object `request` with `assetId` and every picture that stays, each with its `altText`. `GET ...?readMask=previews` gives the list to copy. The home set is separate and needs its own upload. (29 Dec 2026)
- **The dashboard's upload form can take Roblox's own copy of a picture:** upload it as an Image first, wait until `thumbnails.roblox.com/v1/assets` gives the real picture (signed in; signed out it is a placeholder), then hand that to the form. The form only takes a file after its upload button was pressed. (28 Dec 2026)
- **Passes and products** need other permissions there. Use the dashboard.
- **A pass can't be hidden** from Roblox's own Shop, a product can.
- **From 3:2 to 16:9 without cutting heads or feet:** stretch only the outer edges, more and more towards the rim. Mirrored edges look like a pattern.

## A body arrives in pieces (27 Dec 2026)
- **Joints can reach a player's screen before the bones they belong to.** Code that builds something from a copied body waits until everything the template has is there (`Client/Bodies`, `complete`), with a limit in time, never for one part of it.
- **One loop for everybody needs a `pcall` for each.** One faulty body threw an error every frame, and every other body stood still with it.
- **A module that you `require` through Studio's tools is a second copy** with its own state. It doesn't show what the running game's module knows. Test its functions with your own model, and look at the game itself on screen.

## Trying a purchase in Studio (27 Dec 2026, tested)
- A prompt opened in a Studio playtest says **"This is a test purchase. Your account will not be charged."** Read that line before every Buy. The receipt arrives like a real one.
- **The clicks of `user_mouse_input` land 58 pixels below the numbers you give, in Roblox's own windows** (the bar at the top). Under Buy is Roblox's offer for a subscription, so subtract 58, and look at a picture of the window before the click.
- The offers need three people. For a test alone, open the prompt from the server. Lowering `Config.MinPlayers` to 1 breaks a round with yourself as survivor: nobody is left to draw.

## Testing what real players see (27 Dec 2026)
- **Copies of the place that are saved as a file have `Workspace.StreamingEnabled` off, the live game has it on.** Whatever goes missing on a player's device can't show up in such a copy. In Edit, before the test: `workspace.StreamingEnabled = true`. For a weak device also `workspace.StreamingTargetRadius = 64`, and `StreamOutBehavior = Opportunistic`. The shared place has 1024. Never save 64 there.
- **Two real clients:** `StudioTestService:ExecuteMultiplayerTestAsync(2, {})` from Edit inside `task.spawn`, about 95 s until they answer. End it on the server with `StudioTestService:EndTest("done")`. The three windows together take about 7 GB.
- **`TestRole` = "Cryptid" makes Player1 the monster.** With "Survivor" and two players a bot is the monster.
- **Player.ReplicationFocus replaces the character** as the middle of what is loaded. Set it back to nil when the round begins.
- **After a jump across the map wait a moment before a picture:** the light isn't computed yet, and the flashlight looks broken.
- **A hidden part of a skinned body that turns visible for the first time makes the whole body vanish** for about a quarter of a second. `ContentProvider:PreloadAsync` doesn't help. Show it once when the body is built, out of sight (`self.warm` in `Client/Motion`).

## Bodies, blows and water (27 Dec 2026)
- **A camera that is tilted past straight down turns the body round,** and every blow then goes backwards. Clamp the sum of the player's own look and your tilt (`Cinema/Hands`).
- **Test bumping with the real W key.** A script that sets the speed every step pushes two bodies into each other far deeper than a player can.
- **A dev perk stays on across rounds.** With God on, bots ignore you and rules skip you. Switch it off before you judge a bot.
- **Water shows by the ray, not by the terrain's numbers:** El Silbón's flood lies so thin that a limit of 90% water found none.

## Things a monster holds, with weight (27 Dec 2026, tested in a test copy)
- **Bones lie in the part the skin is welded to,** not in the mesh part that shows them. Look for them there, also in a copy made for his own view.
- **`execute_luau` of the Studio MCP has its own copies of the modules.** A `require` there is not the game's module, so patching the game from it does nothing. `_G` stays between calls. To change what runs, change the script and start Play again.
- **AnimationConstraints do not move parts in Edit.** A bench in Edit has to set bones itself.
- **On uneven frames the way a body moved and the frame's time do not fit** (0.16 studs in 29 ms, then 0.47 in 10 ms). Anything simulated from his root shakes by that. Hang it in a frame that follows the root in about 0.05 s, and move it along at once when he is put somewhere else. True for others' bodies and for one's own view.
- **A limit with a step is a jump.** Make it continuous, and let it engage softly while the move holds the thing loosely.
- **A held thing must not change its mode (open, shut) while another move swings it.** Wait for the swing, and open only as far as it already hangs that way. Bots do such things in every round, players rarely: test with bots.
- **Mix two directions by turning, at a limited speed,** not by a straight blend: the blend goes through zero and flips.
- **Measure jumps by real frame time** (speed change per 1/60 s), and judge a fast blow by its frames in a row: a blow and the short stop at a hit look like jumps in numbers.
- **Studio's video capture stops at 30 seconds.** A long `user_keyboard_input` call reports an error after a few seconds and still plays all its keys; wait for them with a script. A left click by `keyPress` with `MouseLeftButton` arrived as input, but I did not see a swing from it: `user_mouse_input` works, with `x` and `y` in every call.

## From the last check of El Silbón (27 Dec 2026)
- **A drop of rain right in front of the lens is a white bar over the whole picture.** Particles near the camera need a dry spot: the middle tile of the rain (12 studs) stays empty, nobody misses it.
- **`R.whole` and the other benches return at once** and go on by themselves. Wait for "ALL DONE" in `R.log` before the next call, or rounds run over each other.
- **A bench with "peace" switches the ability off too.** To try the real ability, start the round without it.
- **A frame sheet also says how loud it was.** `video_sheet.py` prints the peak. Above -1 dB something is too loud: find it with an analyzer on the limiter and the names of what plays.

## From the last check of the Wendigo and El Silbón (27 Dec 2026, afternoon)
- **Vertex colours multiply with the part's colour.** The soil of the graves had a mean of 0.15 in its vertex colours, so no part colour could make it brighter: black blobs under the flashlight. Lighten the vertex colours in the file and upload the mesh again.
- **A thing picked up must be the thing that lay there.** The model of a bone was drawn by chance each time it was built, so a thigh bone became a piece of spine in the hand. Pass on which one it is (`Look` in `Game/Kit`).
- **Bright particles that overlap burn to flat yellow.** Brightness 2 and LightEmission 0.5 on the flames looked fine from far away and like paint up close. 1.1 and 0.35 are as easy to see at 40 studs.
- **Pale skin is what burns first.** Look at every film with a very pale avatar. `Cinema/People` takes such skin down to 0.7 in films, nowhere else. **In a film with a high exposure 0.7 still burns** (Bigfoot's, 1.15): there skin is a white glow at 0.70 and a face at 0.52, while the shirts beside it look right, because skin has no pattern. Dimming the lamps by two thirds changed nothing you could see. Use `People.soften(f, names, 0.52)`, which also darkens what players wear themselves (a white shirt print and light jeans burned just the same). A truck's headlights at 2.4 from 8 studs burn even that: 0.84 is enough. (Seen in Studio, 28 Dec 2026)
- **Something in front of somebody covers more of them the lower and the further to the side the camera is.** At the row of bells only a camera straight opposite the player keeps all seven bells and the face apart.
- **Never `require` a client screen module from `execute_luau`.** It builds a second copy of the whole screen over the first.
- **`user_mouse_input` counts y from under the top bar** (58 less than in the screenshot). Or give it the path of the button.
- **A bench with "peace" also freezes a monster you play yourself.** Its ability then does nothing.
- **Roblox's camera reads its own last picture before it adds the mouse.** Every tilt laid on `camera.CFrame` has to come off again before the next frame, or it adds up: a lean of 5 degrees turned the view to the ground in half a second. Log the pitch while the move runs, a single picture doesn't show it.
- **Try every move of a player once with real keys.** The benches call the move and never saw this.
- **A film that measures the ground at a tree, a rock or a house measures the thing itself as soon as the map gives it more parts.** Move the thing away first, then measure. After every change to a map, look at the films shot on it: the Wendigo's birch hung in the air for a day and Brady saw it first.
- **A strong constraint that pushes a body along the ground becomes lift at anything steep.** Cast the body ahead first and take out the part of the push that goes into the obstacle, and limit how fast it may rise. Measure it: many attacks at woodpiles, stumps and rocks, the highest point of each.

## From finishing Krampus (28 Dec 2026)
- **Test the way out of a hiding place with a body's real shape,** not with a box around the furniture. `art/source/tools/Outs.luau` stands somebody there and lets them walk: 4 of 56 places were a trap, and `DevTools.Blocked` lists many that are none.
- **Lamps add up with the player's own torch.** On snow a lamp that looks right by itself is a white hole with a torch beside it. Judge every lamp with the torch on, from 5 studs.
- **A closing film that measures from a piece of furniture breaks when the furniture moves.** Measure from the thing the film is about (the boots, the bell).
- **A body in a closing film stands stiff unless it is in `Bodies.extra`.**
- **What the server hides, the client has to hide first.** A caught player flashed up beside the basket for two pictures, because the end of the kill arrived before the transparency did.
- **`WorkBench.still()` holds the bots until the play test stops,** also in later rounds. Stop and start before bot rounds.
- **With several Studio windows open, the newest recording may be another window's.** Its file name begins with the process id.
- **A made-up number for "when the screen goes dark" belongs to the old animation.** When a move is retimed, look for every time that hangs on it: sounds, darkness, camera, the server's end.

- **Who is in the group, right after joining** (28 Dec 2026, read in Roblox's pages, not yet seen in a live server): `Player:IsInGroupAsync` on the server remembers its answer for about a minute, and only the client that showed `PromptJoinAsync` forgets it. So the client only says "look again", and the server asks `GroupService:GetGroupsAsync`, a few times if needed. Never believe the client.

## From the lobby's menus and the hall (28 Dec 2026, each one seen)
- **`string.upper` leaves ó, ñ, é small.** Map them yourself (`CinemaBuilders/Archive`, `capitals`).
- **What a builder writes once goes stale.** The wall sheets still had a monster's old line weeks after `Shared/Config` changed. Either a small builder that brings it up to date (`HallSheets`), or the server sets it at start.
- **`UITextSizeConstraint` ignores `UIScale`.** Its sizes are screen pixels. Scale them with the stage, or leave the constraint out.
- **A line under a text that grows (`AutomaticSize`) needs a spacer,** or four lines of text run into it.
- **A `SurfaceGui` that was just made or changed is missing in the first Edit capture,** and the typewriter font may be a stand-in. Capture twice.
- **Roblox's camera stops only at what can be seen.** With walls that are pictures in front of unseen blocks, the eyes go through. Stop them yourself (`Client/Hall`, `HallEyes`).
- **An arm on a hand that holds something high in the picture shows its cut end.** Bring it in steeply from below so it leaves through the lower edge (`Client/Night`).
- **To tune a number in a running client, read it from a workspace attribute for the test,** then write the plain number back and compare the sums. A module cannot be patched once it is required.
- **A message made up for a test must have every field the real one has,** or the error it causes looks like a bug of the game.
- **`TestRole` counts from the next round.** Set it, stop the round, take the next.

## From the board games in the hall (28 Dec 2026, each one seen)
- **Words of a fixed size take two fifths of a phone's height.** The hall's two lines are 94 points high on a phone 374 high, so a rack above them had columns 31 points wide. Give the thing to tap three quarters of the height, put the words at the lower edge and the button beside it, and make that button narrow: the whole line is a button and would lie over the last column.
- **A lathe profile that begins off the axis leaves a hole in the middle.** Close a turned disc with a flat piece at both ends (`poly`), or begin the profile on the axis.
- **A local server with two clients is three more Studio windows.** With three open and 32 GB there was no room. Plan it for a moment when the others are closed, or leave it to two real people and say so.
- **`user_mouse_input` takes the picture's own coordinates.** On PC: x as `WorldToViewportPoint` gives it, y minus 58. In the phone simulator: both as given. A tap on a button is safest by its path.

## From the edge of the Wendigo's map (28 Dec 2026, each one seen)
- **A staged test copy holds one map.** `critic-silbon.rbxlx` held the Wendigo's map: its name said otherwise. Look at `workspace.Maps` first.
- **One group of a standing map can be built again alone:** `K.on(map, seed)`, destroy the old group, `b:group(name, fn)`. In the map's own builder, the changed group still takes the draws it took before (`b:r`, `b:pick` in their order) and the new code uses a `Random` of its own: then a whole new build moves nothing that comes after it.
- **A capture taken right after `camera_position` moved far can show the ground as a flat blue plane:** Studio has not drawn the terrain there yet. A ray finds the snow. Take the picture again before you look for a part that is not there.

## From the monster's eyes, white clothes and packing (28 Dec 2026, each one seen)
- **Whoever asks the camera where it stands must run after the last one who moves it.** A monster's view is set 6 steps after the camera. Everything that measured from the camera before that (distance to a noise, lights at the eyes) measured from 16 studs behind him. Bind it to `CryptidsSees` in `Client/Start`.
- **A sign needs a place before it may be seen.** Something made in an event stands at (0, 0) until the next step of the picture: `Visible = false` when it is made, `true` where it is placed.
- **White under a warm lamp at a high exposure has no shape left.** Switch the lights off one by one to find which one does it: it was the street lamps, not the monster's own light.
- **Only one `Clouds` under `Terrain` counts,** and not the newest. Destroy the others.
- **A `.client.luau` is a `LocalScript`.** Packed as a ModuleScript it is silently never run.
- **A builder that needs its neighbours (`script.Parent.MapKit`) can't be cloned alone.** Clone the whole folder `CinemaBuilders`, require from the copy, destroy the copy.
- **New meshes for things that stand on a map:** the old kit's `At` and size give back where and how large each one was laid, so all of them can be exchanged without building the map again.

## From the evening before a playtest (28 Dec 2026, each one seen)
- **A camera step that belongs to the hall must ask whose eyes it moves.** Whoever watched a round from the hall got a black picture, because the step pulled the watcher's camera back into the hall. It now returns unless `CameraSubject` belongs to your own character.
- **Test the way in that nobody on the team uses:** joining while a round runs, watching it, walking the hall meanwhile. Test rounds always start with the tester in them, so this one stayed hidden for days.
- **A test helper left running looks like a bug in the game** (`WorkBench.still()`, `TestPeace`, a fixed camera). Clear all `Test...` attributes before you judge anything.
- **The long map scan (`MapAudit`) eats the frame rate.** Run it in `task.spawn` and film nothing meanwhile: freezes in the recording are the scan's.
- **`execute_luau` hands back only the first value.** Join everything into one string.
- **Freeze for a test by the clock:** save a way back, take in only what has run elsewhere, build it in, save, run every monster once from the draw to the results, then change nothing. The version that was tested and the version that is saved must be the same one. A late hand-over waits, however small.

## From looking at the next version in Edit (29 Dec 2026, each one seen)
- **A Highlight draws nothing on a part that is even a little transparent.** 0 and 0.01 are drawn, 0.05 and more aren't. Whatever has to shine through walls stays solid and comes and goes by its size, or by the Highlight's `FillTransparency`.
- **A Highlight ignores fog.** A dark one makes somebody far away stand out in fog or snow instead of hiding them. To hide by distance, fade the body (`LocalTransparencyModifier`).
- **A colour worked out on paper is a guess.** The hall's warm, strong light turned a worked-out slate gray nearly white. Set it in the place's own light and look, from every seat.
- **Look at every line a note can show,** not only the first. The longest one had lost its last word (`TextFits` tells).
- **A clear ray is not a clear way.** A ray from chest to chest goes through every open window and every gap between two planks. To know whether somebody can be reached, look at what lies under that line as well: something high with a frame round it is a window (`Shared/Between`).
- **A window's sill is lower than the wall around it, so test the frame 0.2, 0.7 and 1.3 studs in.** Boards of a sill stick out, walls here are 0.4 to 2 studs thick. And the floor to compare with is the lowest just in front of the monster, not whatever chair stands beside it.
- **To try changed modules in Edit without installing them:** pack them as a model, copy `Shared`, `Client` and `Cinema` into a folder, put the new `Source` into the copies, let the copies require each other (`script.Parent.X`), destroy the folder. Nothing of the place changes.
- **One curve for both.** What an animation adds on top (here: how far a full sack turns him) belongs in the module that decides the hit, and the animation asks for it. Then they can't drift apart.

## From writing the teaching (29 Dec 2026)
- **A screen can be looked at without Studio.** Run the real client script in plain Luau against a small stand-in for Roblox, write out position, size, text and opacity of everything it made, and draw that in a browser over game pictures at 1280x720, 844x390 and 667x375. It showed three faults no reading had: text too small on a phone, a long tip running off the edge, the same picture twice side by side. It says nothing about fonts, input or timing in a real round.
- **Take the words of a lesson from the tables the game runs on** (jobs, items, keys) and let a test compare them. Otherwise a mission changes and its lesson goes on teaching the old one.
## From the closing scenes and the films (29 Dec 2026, each one seen)
- **A prop is often several parts with one name.** `FindFirstChild("Handle")` moves one of four pieces, the rest of the bar stands still. Put them into one model, or move all of that name.
- **The middle of a piece is not the middle of its trunk.** Bigfoot looked out from behind a tree that hung in the air beside it. Send a ray at the height that counts.
- **Water in layers of 4 studs jumps:** a layer with under a tenth of water is drawn lower than none at all. `Game/Flood`, `LEAST`. And water that belongs to the map stays behind when only the flood sinks.
- **What two attributes say together arrives one after the other.** "Let go" came before "dead", and for a moment the game took the dead one for saved. Wait 0.15 s before you decide.
- **A hand that has a place too near the shoulder folds the arm into its own sleeve,** and skin comes through the coat. Move the person back, not the hand.
- **Test copies older than the shared place lack things** (here the handcar's lever). Before you call something missing, look in the shared place, without changing it.
- **A builder that runs without an error can still do nothing.** "0 rocks too tall" in the shared place, 120 in the copy: the parts there had no `Unit` marks. Compare what a step says with what it said in the test copy before you go on, and do a dry run first.

## From testing the shop (29 Dec 2026)
- **Upload a model that glows with a color picture that has no glow in it.** Roblox's import mixes the glow into the color, and everything looks pale and washed out. Upload the color picture by itself and put it on by script (`CinemaBuilders/ShopThings`, `Paint`). Look at every bought thing in the game's own light, not only in Blender (shop, 29 Dec 2026).
- **An effect somebody pays for must be seen by the one who paid.** The catch effects ran beside and behind the monster while its camera went back into its eyes. Play it as the buyer, with the buyer's camera, before calling it done (shop, 29 Dec 2026).
- **`UserOwnsGamePassAsync` says yes for every pass to the game's maker.** Whoever tests as the maker always sees the paid version (shop, 29 Dec 2026).
- **Studio's test mouse reports its position without the top bar's 58 pixels.** For things that use `ScreenPointToRay(input.Position)`, click 58 higher than the viewport point (shop, 29 Dec 2026).

- **`execute_luau` on the client has its own copies of the game's ModuleScripts** (29 Dec 2026). Changing `Sounds.at` or `Cues.heard` from there changes nothing in the running game. Work through instances, attributes and remotes.
- **The camera attribute `TestEye` only turns and lifts the view near the monster.** To look or listen from somewhere else, move him first (`Dev` remote `"Go", Vector3`), then set it.
- **A noise that comes from a part sits in that part, not in a `SoundSpot`** (the church bell): a level meter that only looks for `SoundSpot` reads nothing.
- **Recordings often begin with silence.** Ten of 53 were heard up to a second late. Measure the first 0.3 s of every take.

## From the phone pass (29 Dec 2026)
- **Studio can play as a phone with real touch:** on the client `StudioDeviceSimulatorService:SetDeviceAsync(id of "iPhone 17 Pro"; ids look like "iphone_7")`, `SetOrientationAsync(Enum.ScreenOrientation.LandscapeLeft)`, `StopSimulationAsync()` to go back. The mouse tool then wants the position on the screen + (62, 20).
- **A round with peace on stops the monster's own abilities too.** To try a chain, a disguise or a kill, peace has to be off.
- **A floor that only the client has:** the server fetches the body back after some seconds. Measure in runs of under three seconds.
- **A test that turns the camera has to turn it from where the eyes really are.** Aimed from the wrong point, the chain "missed" 3 of 3 with nobody at fault but the test.
- **A builder that `require`s its neighbours fails as a loose copy.** Hang the copy beside them for the run (`StepThree`, "Skinwalker", "ShopThings").
- **A helper that switches prompts off must not do it for people who stand still**, or a boot next to a dead tree has no prompt any more (`Client/Controls`).
- **Taps in the phone simulator (`user_mouse_input`), measured on an iPhone 17 Pro, 29 Dec 2026:** the picture is smaller than the device (784 for 874 wide), so x = picture x * 1.115 and y = picture y * 1.115 - 58. Without the 58 every tap lands one row too low, and what stands at the very top seems dead (the X of a page: y = -11).


## From putting step three together (29 Dec 2026)
- **An invisible slope or shell must also go with what it leads down to,** not only with what it belongs to. The rocks before the Skinwalker's trucks are cleared at the start of a round, and slopes that had ended on them hung in the air where one cranks. `Game/Low` ties them to both now.
- **A film that asks for the floor gets invisible things too.** `f:floor` hits everything solid of the map. Where somebody has to stand on the ground beside a big thing, ask the terrain alone (`Films/DoubleCrowd`, the truck).
- **`execute_luau` answers:** only the first value comes back, and a table with numbers and names loses the names. Give back a plain list. A call that waits longer than about 240 s breaks the connection, the game goes on: wait in pieces of 200 s.
- **Publishing from Studio with computer use:** `method/PUBLISHING.md`. Stop every other playtest first, they grab the pointer. Studio's app has to be named by its full path in the versions folder, the plain name isn't found.

## From the shop on a phone (29 Dec 2026, each one seen in the simulator)
- **Where Roblox's top bar ends, inside a ScreenGui:** `GuiService.TopbarInset.Max.Y - GuiService:GetGuiInset().Y - gui.AbsolutePosition.Y`. It was 58 on a computer, two iPhones and an iPad. A gui with `ScreenInsets = DeviceSafeInsets` has `AbsolutePosition` (0, -58), so the three have to be taken together.
- **`TextScaled` breaks a name into two lines** as soon as that fits better, also with a `UITextSizeConstraint`, and cuts the second. One line at any size: measure with `TextService:GetTextBoundsAsync` at one size, and set `TextSize` from the width there is.
- **What depends on the sheet's size is worked out where the size is** (`rowsFit`), never only where the page is drawn: after a change of device the footer was gone.
- **A model in a `ViewportFrame` pops in piece by piece.** Keep the frame unseen (`ImageTransparency = 1`) until `ContentProvider:PreloadAsync({ model })` is through, then fade it.
- **A `ViewportFrame` draws fur wrongly:** cards with `AlphaMode.Transparency` come out pale, with white dots, whatever its light; dimming it only makes them brown, and `Overlay` turns the cards into white slabs (all tried, 29 Dec 2026). A card of something furry has to be a finished picture (`Art.Sold`, `art/ui/products/tools/free.sh`).
- **`SurfaceAppearance.Color` stops at 1 in each channel.** A tint made as bright as the plain coat (`even` in `Shared/Looks`) wants more than that on a coat whose own colour is white, so it lost most of its red without a word: "Postcard red" was brown. Read the colour back from the part. Deep colours only come from taking the other channels away, so they are darker: show those to the owner, close by, in films and in the shop, and the fair one in the hunt (`rich`, tag `TwoCoats`).
- **Luau gives the top of a script 200 registers.** `Client/Purse` had 38 left, then 19. Outside Studio: add `local zzN = Instance.new("Frame")` lines before the last `return` until `luau -O1` says "Out of local registers". New state goes into a table.
- **Studio's device simulator:** changed from Edit during Play with `StudioDeviceSimulatorService:SetDeviceAsync("iphone_17_pro")` (also `iphone_7`, `ipad_10th_generation`, `default`). There a click by instance path lands beside the button: click by x and y, the button's centre plus (62, 20) on the iPhone 17 Pro. Nothing in the top 58 pixels can be tapped, use the key.

## From the signs with a button (29 Dec 2026, each one seen)
- **`screen_capture` does not show Roblox's own windows** (the group's window, the Roblox Plus sheet, any purchase prompt). They were open for ten minutes while every picture showed a free hall, and their unseen backdrop swallowed every click on the world. Look for them in `CoreGui`: a `FoundationOverlay` with an `OverlayPortal` (sheets), `RobloxGui.FocusNavigationCoreScriptsWrapper` (dialogs). `UserInputService.InputBegan` saying "processed" for a click on the open world is the sign. **The Plus sheet has a "Subscribe" button in its middle: close it by its x or a click beside it, never click blindly where it lies.**
- **A hidden collision block in front of a board takes its clicks.** A `ClickDetector` answers for the first part the mouse finds. Put a see-through plate with `CanQuery` on in front and give the detector to that.
- **Where the mouse tool clicks in the world:** `Camera:WorldToScreenPoint`, not `WorldToViewportPoint` (58 px apart). `mouseButtonClick` often isn't taken by a `ClickDetector`: move there, wait, `mouseButtonDown`, 120 ms, `mouseButtonUp`.
- **A lamp that is made larger piece by piece needs its `At` scaled too,** or whatever moves the pieces puts them back at the small lamp's places.
- **A staged copy of the place has none of the uploaded kits in `ServerStorage.ForgeKit`.** Fetch the one you need with `game:GetObjects("rbxassetid://...")` and `Forge.sort` it before a builder runs.
- **Tapping the world in the phone simulator:** `mouseButtonClick` is a tap for a `ClickDetector` there; a separate down and up is not (`InputBegan` comes, no `TouchTap`). On a computer it is the other way round. Position: `WorldToScreenPoint` + (62, 20) on an iPhone 17 Pro.
- **A `Highlight` that is clear at night in a round can't be seen in the bright hall.** Judge it in the light it is used in; an outline at 0.5 transparency was nothing there.

## From the clock for people who are away (29 Dec 2026, seen in Studio)
- **Letting the pointer go counts as moving the mouse.** When the camera leaves first person because of a new body, `InputChanged` reports a `MouseMovement` nobody made. Whoever asks "is somebody there?" ignores the mouse for a second around `CharacterAdded` and `CharacterRemoving`.
- **What is only held down sends no events:** a key, a finger, a stick. Ask for it (`GetKeysPressed`, `GetGamepadState`, `Humanoid.MoveDirection`), or a player who runs straight on looks away.

## From putting tonight's update together (29 Dec 2026, each one seen)
- **`TestPeace` freezes the monster, also when you are it.** A test of hits as the monster needs it off (`H.round(id, "Cryptid", 3, false)`).
- **Survivor bots carry a flare and use it when you put them in front of you.** The first blow of a test is therefore often no hit: strike again, the second one lands.
- **After `H.stand` wait 0.3 s before `H.ask("victim")`,** or the server still has the monster at the old place and the blow misses.
- **In Edit `require` returns the version from earlier in the session,** also after a new script was installed. Clone the ModuleScript and require the clone, or copy its fields into the old table, before a builder or a film preview runs.
- **A bot monster never wears a coat from the shop** (`Purse.dress` is for players). To see one: `require(game.ReplicatedStorage.Shared.Looks).wear(body, "Postcard")` on the server during Play.
- **Someone taken out for being away stays away until an input,** so a test that starts a round by script alone waits for ever. Press a key first.
- **Games only see group roles that are public** (29 Dec 2026, seen in Studio): `GetRolesInGroupAsync` leaves out a private role without a word, so a rank check lets nobody in, not even the group's owner. Look at `groups.roblox.com/v1/groups/<id>/roles` without signing in: a role that is missing there is private. After "Admin" was made public the same call answered rank 254 at once.
- **A private server for some people only** is a reserved server: `TeleportOptions.ReservedServerId` = a GUID of your own that you keep, then `TeleportAsync` (Roblox's page of Dec 2026; `ReserveServerAsync` is deprecated). Roblox's paid private servers have one price for everybody. Example: `Game/Staff`. Not seen live yet.
