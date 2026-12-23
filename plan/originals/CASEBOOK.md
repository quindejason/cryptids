# Casebook • one complete story at a time

Read [the creative brief](START-HERE.md) first. The following are twenty recommended candidates spanning recognizable international legends and regional discoveries. This is a curated slate, not a measured popularity ranking. Links are leads for research. None of these concepts is cleared for final modeling. All particular crews, years, incidents, powers with game effects, objectives and win conditions below are original design proposals.

## Research gate for every single creature, even an existing model

Claude must research the active case afresh before finalizing the sculpt, map or script. Do not batch-generate twenty monsters from these paragraphs.

1. Pick a named local tradition and a region where the account is documented. Search the name in local languages and spellings. Prefer local archives, museums, scholars, published collections, historical accounts and community voices. For modern cryptids separate initial reports, later publicity and speculation. Legends are accounts of belief, not zoological evidence.
2. Find at least three independent credible sources, including a regional source and a primary or scholarly account where available. Trace repeated retellings back to their source. A video, search snippet, wiki, AI answer or contemporary film alone cannot establish a feature. Open and read the sources. Store links, author, date, relevant page or section, access date, local term, pronunciation and translation caveats.
3. Write a comparison table with columns for claim, source and passage location, competing variant, confidence, selected interpretation, model or gameplay consequence and test. Label each fact **attested in selected account**, **variant**, **uncertain**, or **game invention**. If sources disagree, choose one coherent version and explain why. No composite of contradictory powers for convenience.
4. Check whether the figure is sacred, a living belief, a guardian, associated with persecution, or subject to restrictions on depiction. Seek informed local review where needed. Avoid a caricature, a real tragedy as a kill scene, or casting a people as monsters. If a depiction cannot be made responsibly, defer it. Some stories work best with the survivors as trespassers making amends.
5. Produce a reference sheet for scale beside a human, front/side/back silhouette, face and eyes, hands or hooves, locomotion, materials, sounds, environmental traces, signature objects and features to avoid. Annotate every major choice. Use original sculpts and cleared textures, voices and recordings. Keep reference rights separate from redistribution rights.
6. Verify ecology, weather, architecture, roads, furnishings, local names, clothing, communications and equipment for the year. Use a fictional site within a credible region. Keep one landscape feature visible from several routes. Check pronunciation with a speaker or reliable recording before voice approval.
7. Convert two or three supported traits into play. For each write the observed trait → invented playable action → visible or audible tell → survivor response → failure cost. If folklore describes no weakness, invent a fair escape opportunity and label it. No invented weakness advertised as authentic.
8. Show the owner and collaborator a compact evidence sheet, adaptation notes, map sketch, model comparison and playable hypothesis. Track unresolved questions. Proceed with reversible blockouts while art questions remain. Hold culturally sensitive or unsupported final assets until resolved.

**Required case folder** — Research.md, references and rights manifest, concept turnarounds, map diagram, narrative and subtitle cue sheet, objective graph, tuning data, server logic, client presentation, rig and animation register, audio register, thumbnail and reveal pose, localization keys, QA results, release checklist. Keep the actual Studio asset paths and source-control equivalents together.

## 01 • Bigfoot — Last Service Road
[Oregon Encyclopedia on the Sasquatch legend](https://www.oregonencyclopedia.org/articles/bigfoot_sasquatch_legend/)

**First playable example unless the collaborator has a stronger ready pair.** Use the modern Pacific Northwest Bigfoot tradition. Avoid treating distinct Indigenous traditions as a single origin. Start with a tall, broad, hair-covered biped with heavy footfalls and a readable arm swing. Test a 9-stud rig against a standard crew avatar. Tree knocks, sound tracking and route blocking are gameplay interpretations to verify or label as fiction. No magic teleport, antlers or glowing demon eyes.

### Setting and opening

Oregon, October 1995. A fictional forest service camp at the end of a washed-out road. Wet cedar, old reflective signs, cigarette-colored utility lamps, blue rain haze. Rangers were closing the camp before a storm. Their only working vehicle is now a stranded motorhome. The need to get home explains why they stay together.

| Time | Camera and sound | Original voiceover |
|---|---|---|
| 0–3 s | Black to ridge, rain on metal, location card | “Oregon. October, 1995.” |
| 3–8 s | Slow push past a shuttered ranger office toward the RV | “You came up here to close the campground for winter.” |
| 8–13 s | Dashboard clicks. Empty battery tray. A split fuel hose drips. | “Someone took the battery. Something tore through the fuel line.” |
| 13–19 s | A knock from the trees answers the closing door. Cut to the garage sign. | “Get the camper running and open the service gate. Whatever you hear out there, keep moving.” |

The hunter gets a quiet overlay showing controls and where noise reports appear. No shot gives away survivor spawn positions. Keep the cabin clock, sign lettering and props appropriate for the decade.

### Map blockout

Prototype 420 × 360 studs. North is negative Z. Coordinates are approximate X,Z from camp center. Measure real traversal with final rigs before detailing.

```text
                         NORTH
   tool garage —— old lookout —— hunter ridge
       |   \          |              |
  creek ford —— split cedar —— pump shed
       |         /          \        |
  ranger office —— RV turnout —— east trail
       |              |              |
   culvert ————— service gate —— switchback
                         SOUTH
```

- RV (0,65), crew spawns within 22 studs in separate clear spaces. Garage (−125,−100), shed (125,−25), office (−115,55), gate (0,145), ridge (140,−135). Block ridge vision with rock. No spawning with line of sight to the crew.
- Two loops around the center and a longer outside trail. Preserve a 12-stud minimum main lane and overhead clearance above the monster. One narrow culvert offers a survivor shortcut, with a short parallel path the hunter can use to intercept. No infinite safe building. Two reachable entrances per major workstation.
- The floodlit RV roof, lookout silhouette and rotating pump beacon provide bearings. Keep open views near 60–100 studs, with bends and cover on approaches. Aim for 15–25 seconds between linked work sites under pressure. Tune scale after measuring.
- Hand-author three accessible battery sockets in the garage, three hose sockets at the shed and three key hooks in the office. Choose one per item on the server. Show a reliable search area. No tiny hidden object in random foliage.

### Objective graph and hunt

1. Read the engine panel or simply approach a known part. The HUD already shows “Replace battery / Repair fuel line / Unlock gate”. The engine panel provides directions, never a mandatory tutorial queue.
2. Branch A. Fetch a battery from the garage. It occupies the carry slot, slows sprint by 12% and takes four uninterrupted seconds to fit. A teammate can hold a work light to cut fitting to three seconds.
3. Branch B. Fetch a hose kit from the pump shed. Choose a noisy powered tool for three seconds or fit it quietly in seven. The loud option creates a six-second sound marker at the site. Installed parts stay installed.
4. Branch C. Retrieve the service key at the office. Unlock the gate and operate the wheel for six seconds solo or four with help. Save halfway progress. The gate cannot be relocked. All branches can progress simultaneously and a lone survivor can finish every step.
5. When A and B finish, allow a five-second ignition attempt. Each attempt makes noise. A running engine lights the turnout and signals extraction. C is required for departure. No fuel drain that creates an impossible state.
6. When ready, start a visible 35-second boarding window capped by the remaining round time. A two-second hold inside the RV marks the player aboard and safe. Crew may leave early only if every remaining mobile survivor is aboard and nobody is down. Otherwise keep the rescue window. At deadline resolve confirmed riders first. Use a short scripted departure on a clear path. No reliance on live vehicle physics.
7. First successful boarding secures an eventual team escape. Continue the round for remaining players until the window closes. If nobody boards, the hunter wins. If no living crew can act, resolve immediately using secured riders. Each character receives their own outcome. Track full rescues separately so a single escape and a whole crew saved feel different.

**Pressure curve.** At first pickup, a branch cracks in the direction of the actual hunter only if nearby. At first installation, yard lights flicker and the hunter gains a new flank via a fallen fence. At ignition the engine masks subtle footsteps for both sides but keep attack warnings clear. No automatic hunter teleport. End on the RV mirror for a win, or an empty driver's seat and a slowly swinging key for a loss.

### Bigfoot player kit • initial tuning

| Action | Effect | Tell, limits and counterplay |
|---|---|---|
| Heavy swing | 7-stud 85° arc, 0.46 s windup, one injury per valid hit, 1.35 s recovery | Shoulder lifts and breath catches. Sidestep or break line of sight. No hit through cabin walls. |
| Listen | Stand nearly still for 1.6 s. Report recent loud events within 110 studs as fading 12-stud regions for 3 s. 18 s cooldown. | Head turns, low inhalation. Walking or crouching is quiet. No live outline. Crew can create decoy noise at a loose sign. |
| Rush | Commit up to 34 studs in 1.15 s with limited turning. First confirmed contact injures once. 22 s cooldown. | 0.8 s roar, visible crouch. Trees stop the rush with 1.4 s recovery. Cannot chain into an instant second hit. |
| Fell snag | Strike a designated dead tree to block a marked lane for 12 s. 32 s cooldown, one at once. | Two loud cracks over 1.8 s. Never block a workstation, gate, RV door or only way out. Debris is cosmetic. |

**Signature performance.** Long grounded steps, shoulders moving opposite the hips, a brief head tilt at a noise, knuckles brushing brush on turns. During elimination a huge hand covers the torch, the camera drops to the ground and a silhouette carries the victim out of frame. Cut to black before contact. Nearby crew hear a dropped radio. Reduced scare uses only the radio and a fade. Selection idle fogs the pane with a single breath. The reel latch match-cuts to an RV starter failing.

**Prototype tests.** Walk every route as the largest rig. Verify one survivor can finish all tasks. Disconnect each part carrier mid-interaction. Test two simultaneous installs, a rush into a wall, a blocked tree socket, a downed last survivor, a rider at the deadline, a camper at the RV and a hunter leaving after the first boarding. If camping dominates, add a second boarding side and move cover before changing damage.

## Alternate cases • research leads and playable hypotheses

Treat the following as miniature pitches. Expand the selected one to the depth of case 01 before production. Each includes a setting, cast, goal, tell, counter and distinct performance. Dates describe fictional incidents.

### 02 • Krampus • The Last Bell

Tyrol, Austria, December 1987. A mountain lodge crew must bring three stranded guests through covered passages and signal a snowcat before dawn. Research the chosen village’s St. Nicholas customs, masks, bells, horns and chains. Give the hunter a chain sweep and counterfeit arrival chimes. Verify the real vehicle by its paired lamps through a side window. A heavy hoof drag precedes the sweep. A basket shadow swallows the screen. The video’s shoe count and false sunrise are story devices. Create a new local scenario.

[Research starting point for Krampus](https://www.figgeartmuseum.org/en/posts/who-s-afraid-of-krampus-the-curious-history-of-christmas-s-darkest-companion)

### 03 • Mothman • Dead Air

West Virginia, 1967. Radio technicians triangulate a distress call, align dishes and guide a rescue truck through abandoned industrial land. Check eyewitness descriptions of eyes and wings. Short glides between visible towers replace sustained flight. A radio squeal predicts a dive. Take cover under a gantry or switch the transmitter to a decoy. Wings blot out the floodlights. Avoid staging real bridge casualties.

[Research starting point for Mothman](https://wvtourism.com/company/mothman-point-pleasant/)

### 04 • La Llorona • The Third Lock

Central Mexico, 1978. Canal workers must lower water in the correct sequence and pilot a ferry out. Choose a documented Mexican variant of the weeping figure. Echoes travel along connected water lanes, allowing a short pursuit surge. Watch ripples to distinguish a real approach from a displaced cry. Closing a sluice redirects both ferry and hunter. The reflection reaches the player first. Avoid reenacting harm to children.

[Research starting point for La Llorona](https://blogs.loc.gov/folklife/2021/10/la-llorona-an-introduction-to-the-weeping-woman/)

### 05 • Curupira • Return the Markers

Brazilian Amazon, 1995. A survey crew discovers its employer has marked protected trees. Remove tags, restore trail signs and get to the river launch. Verify regional accounts of reversed feet, hair and forest guardianship. The guardian can leave backward trails and rotate false signs. Compare permanent bark markings against a paper map. Distinct reversed foot planting matters. Vines close over the lens. Reward restoration.

[Research starting point for Curupira](https://sme.goiania.go.gov.br/conexaoescola/ensino_fundamental/folclore/)

### 06 • Boitatá • Firebreak

Southern Brazil, 1982. A fire patrol has to isolate a burning grassland and reopen the road. Verify a regional fiery-serpent description separately from other Brazilian traditions. A winding luminous body draws short-lived walls of heat. Rising sparks telegraph the path. Open irrigation channels to cross safely. Animate continuous coils, with a bright reflected eye fading into smoke.

[Research starting point for Boitatá](https://sme.goiania.go.gov.br/conexaoescola/ensino_fundamental/folclore/)

### 07 • Kelpie • The Drowned Crossing

Scottish lowlands, 1926. A stranded ferry crew must tension two crossing cables and operate a hand winch. Verify the chosen water-horse tradition and distinguish neighboring figures. The horse surges from connected pools and can briefly tether a nearby player. Wet hoofprints and a tightening rope sound signal danger. A teammate releases the tether or the target reaches a fixed post. Hooves turn into a curtain of spray.

[Research starting point for Kelpie](https://blog.historicenvironment.scot/2018/10/supernatural-creatures-scottish-folklore/)

### 08 • Black Shuck • Fog Signal

East Anglia, England, 1934. Coastal watchkeepers relight navigation beacons in a pattern sent by semaphore. Research the local spectral dog’s appearance and omen associations. The hound runs rapidly through unlit lanes. Pawbeats precede each crossing. Redirect a lamp to deny one route at the cost of another. Animate a low stalking gait and a sudden pair of jaws in silhouette.

[Research starting point for Black Shuck](https://visiteastofengland.com/articles/what-is-the-legend-of-black-shuck-in-east-anglia)

### 09 • Draugr • The Boundary Stones

Iceland, a fictional medieval farmstead. Retrieve displaced boundary stones, identify the correct mound and seal its entrance. Choose a specific saga and verify clothing, size and revenant behavior. A heavy grounded hunter can heave loose barriers and stamp to stagger nearby carriers. Gravel trickles before the impact. Drop the load and evade. Stone dust buries the camera.

[Research starting point for Draugr](https://www.scandinavianarchaeology.com/the-draugr/)

### 10 • Baba Yaga • A Guest’s Bargain

A Russian woodland tale, undated. Travelers accepted shelter and must finish three household bargains before the hut turns away. Choose one text, preserving the figure’s ambiguity as helper or threat. The hunter rotates the hut between fixed paths and uses a short mortar ride. Creaking legs announce rotation. Mark fixed trees and learn the exit order. A wooden door slams on the lens.

[Research starting point for Baba Yaga](https://www.worldhistory.org/Baba_Yaga/)

### 11 • Yuki-onna • White Pass

Japan, a mountain pass in 1912. Relay workers lead a stranded party between heated shelters. Compare Hearn’s literary account against regional traditions. The snow woman drifts across exposed snow and exhales a visible frost cone. Wind falls quiet before the cast. Share braziers and move between windbreaks. A thin ice pattern closes around the screen.

[Research starting point for Yuki-onna](https://www.gutenberg.org/files/1210/1210-h/1210-h.htm)

### 12 • Kappa • Low Water

Japan, rural irrigation district, 1964. Canal inspectors reroute water to expose a submerged footbridge. Verify the head dish, anatomy and behavior for the locality. Fast water travel and a bank-side pull depend on a visible water reserve. Bubbles identify the exit. A bow interaction can cost the hunter time if justified by the selected account. A splash flips the viewpoint to the underside of the bridge.

[Research starting point for Kappa](https://www.nippon.com/en/articles/-/12504)

### 13 • Gumiho • Borrowed Faces

Korea, fictional market town, 1930s. Couriers must compare seal impressions and deliver the genuine dispatch before the gates close. Research Korean fox tales independently of Chinese and Japanese variants. Briefly copy a generic courier silhouette, never another player’s name or chat. Reflections reveal tails. Paired couriers can compare lantern codes. Tails fan across the frame.

[Research starting point for Gumiho](https://www.mcst.go.kr/english/policy/kocis/newsView.jsp?pSeq=102)

### 14 • Jiangshi • Midnight Freight

Southern China, fictional transit yard, 1910. Night porters must sort misrouted cargo and uncouple the correct carriage. Separate older corpse traditions from later cinema costumes. Use an unmistakable stiff, rhythmic hop with a charged long bound. Dust jumps before landing. Sidestep after the final beat or break sight behind freight. A lantern tips and the image cuts out. Replace this overview lead with scholarly and local evidence before design lock.

[Research starting point for Jiangshi](https://en.wikipedia.org/wiki/Jiangshi)

### 15 • Manananggal • Before First Light

Visayas, Philippines, 1986. Storm volunteers must restore rooftop warning flags and open the community shelter. Verify the chosen local account of a separating winged figure. A detached flight form leaves a guarded return site. A leathery flap predicts a swoop. Travel under awnings and illuminate the return site to shorten airborne time. Use deep shadow for separation and a wing wrap for elimination. No exposed anatomy.

[Research starting point for Manananggal](https://www.pbs.org/video/manananggal-the-flying-disembodied-blood-sucking-nightmare-asl-lsgdah/)

### 16 • Pontianak • The Fragrance

Malaysia, 1974. A roadside cinema crew must splice a damaged evacuation recording and broadcast it to guide a convoy. Verify a specific Malay tradition without merging neighboring variants. The spirit projects false cries between marked trees and advances in short drifting bursts. Petals show the actual approach. Switch on projector lamps to reveal safe routes. Hair falls across the projector beam. One archival account alone is insufficient.

[Research starting point for Pontianak](https://folklore.usc.edu/pontianak-2/)

### 17 • Adze • A Light in the Mesh

Volta Region, Ghana, 1979. Maintenance workers patch screens around a remote relay and transmit a warning. Research Ewe accounts with local guidance. A small luminous travel form can pass through open mesh but must visibly reform before attacking. A rising hum and clustering lights warn players. Close screens or move behind a second barrier. A cloud of sparks cuts the power. Avoid possession accusations against real people.

[Research starting point for Adze](https://www.pbs.org/video/adze-the-shapeshifting-firefly-from-west-africa-baxtto/)

### 18 • Tokoloshe • Under the Floor

South Africa, fictional hillside hostel, 1991. A caretaker team traces disturbances under the building and restores a safe passage to the courtyard. Choose one specific language community and verify local descriptions before deciding scale or invisibility. Low crawl channels and a brief shimmer allow ambush. Floorboards lift in sequence. Secure grates or use elevated walkways. A light drops through the boards. Prioritize local review of this living belief.

[Research starting point for Tokoloshe](https://dsae.co.za/entry/tokoloshe/e07240)

### 19 • Bunyip • The Sounding Line

Southeastern Australia, fictional wetland field station, 1958. Gauge water depth, mark a navigable channel and leave by boat. Check community-specific permissions and the history of colonial retellings before settling any anatomy. Keep the form mostly submerged pending review. Wake lines telegraph a short breach. Sounding poles create decoys. Reeds fold overhead and the camera sinks. Defer if a respectful depiction cannot be established.

[Research starting point for Bunyip](https://www.nma.gov.au/whats-on/fairfax-discovery-centre/expansion/bunyips-and-billabongs)

### 20 • Chupacabra • Empty Pens

Puerto Rico, 1995. Agricultural responders reunite scattered livestock and guide a trailer through a damaged fence. Research early Puerto Rican reports separately from later hairless canine sightings elsewhere. A compact spined silhouette vaults fences and disrupts herd movement. A quiver along the spine warns of a leap. Close alternate gates and use feed to calm the herd. The camera tumbles into hay. Keep livestock unharmed on screen.

[Research starting point for Chupacabra](https://www.pbs.org/video/el-chupacabras-a-modern-mystery-jtizao/)

## Release order

Start with the best prepared collaborator pair or Bigfoot. Add Krampus for an interior rules-driven case, then Mothman to stress aerial navigation. These three make a useful public pilot once each passes separately. Order the rest by evidence quality, collaborator readiness, mechanical variety and cost. Keep cases with unresolved community review out of production. No weekly release promise. A shorter polished rotation is preferable to unfinished entries.
