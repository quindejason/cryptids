# The real legends in the case files
**Brady, 29 Dec 2026, 00:55 ET:** *"Make sure case files show the real life story or lore of a mosnter and pretty detailed too"*, *"not too wordy but enogyh to give ppl smth to look at"*.

**State, 29 Dec, 03:50 ET: on `main`, map picture uploaded, not in the shared place, never run in Studio. Brady has the six pages and hasn't judged the texts yet: they may still change (`Shared/Legends` only).** Pictures: `art/ui/legends/`.

## How it is made
| Piece | Where |
|---|---|
| The words, about 120 for each monster in seven short pieces | `Shared/Legends` |
| The page: story, map, line of dates, torn slip, two notes, stamp on the photograph | `Client/Legend` |
| Where it hangs | `Client/Purse`: a new first leaf THE LEGEND, before The case, What it does, How to live |
| The maps | `art/ui/legend_maps.py` draws `legend_maps.png` from Natural Earth (public domain). Uploaded 29 Dec: 95989105738369, `Art.LegendMaps` |
| A look without Studio | `python3 tools/filepage/run.py <out> ElSilbon 1 pc` (or `phone`, `small`; leaf 1 to 4). Runs the real scripts, a browser draws them |

**Rules for the words:** the story says "people tell", a report says who reported it, "tested" is only for tests. Quotation marks only for real quotations. Whose story it is comes first. No real victims, no windigo trials, no Navajo story, no drinking. What we made up is named as ours.

## Sources, line by line
Read 29 Dec 2026 as summaries of the pages, not word by word, unless it says otherwise.

| Monster | Line | Source |
|---|---|---|
| El Silbón | Killed his father, whipped, cursed by the grandfather, sack of bones, 1800s, six meters (20 feet), the whip | [Wikipedia](https://en.wikipedia.org/wiki/El_Silb%C3%B3n), [Cultura Genial](https://www.culturagenial.com/es/el-silbon/) (three meters there) |
| | Loud is far, faint is close; counting the bones | [Cultura Genial](https://www.culturagenial.com/es/el-silbon/), [El Rincón Colombiano](https://elrinconcolombiano.com/en/the-whistler-the-most-terrifying-legend-of-the-eastern-plains) |
| | 1966, written down by Dámaso Delgado; his father lost on a hunt | [Prensa Mercosur](https://prensamercosur.org/2025/01/19/autor-de-la-leyenda-del-silbon/), **one source only** |
| | 1975, the festival | [Cultura Genial](https://www.culturagenial.com/es/el-silbon/), **one source only** |
| Krampus | Eve of 6 December, horns, chains, birch, basket; cards from 1885, some courting; the 1907 newspaper with the bears (Carlisle Independent, Arkansas); masked servant of the saint | [Library of Congress](https://blogs.loc.gov/folklife/2025/12/krampus-origins-and-development-of-a-winter-devil/). It also says that a pagan origin is not proven, so we don't claim one |
| | 1500s; runs today | [Wikipedia](https://en.wikipedia.org/wiki/Krampus) |
| | The leaflet of 1953 | [TIME, 7 Dec 1953](https://time.com/archive/6825774/austria-throw-out-krampus) |
| Wendigo | Whose stories, greed, sharing, centuries old, 1636 (Paul Le Jeune), heart of ice and fire, still a word for greed | [The Canadian Encyclopedia](https://thecanadianencyclopedia.ca/index.php/en/article/windigo). It also says some legends do have antlers, so the page says "mostly modern" |
| | The words of Basil Johnston; bigger and hungrier | [Wikipedia](https://en.wikipedia.org/wiki/Wendigo), [Grace Dillon's essay](https://web.pdx.edu/%7Edillong/Windigo%20(Dillon).pdf) |
| | Antlers are mostly modern | [a study](https://eprints.whiterose.ac.uk/id/eprint/212554/1/genealogy-08-00050.pdf), from `our-four/1-wendigo.md` |
| Yeti | 1832, 1921 with the guides' name and the wolf, the bad translation, 2017 | [Wikipedia](https://en.wikipedia.org/wiki/Yeti) |
| | 8 November 1951, three people, about a mile | [an essay on Shipton's prints](https://www.isu.edu/media/libraries/rhi/essays/BAADE_Essay_2021_final.pdf), [National Geographic](https://www.nationalgeographic.com/animals/article/yeti-abominable-snowman-bear-daniel-taylor) |
| | The rules of 1959 | [US National Archives](https://prologue.blogs.archives.gov/2017/09/28/on-exhibit-the-yeti-memo/) |
| Skinwalker | Navajo word, not Appalachian; came up on TikTok | [The Smokies](https://www.thesmokies.com/are-skinwalkers-real/), [Dazed](https://www.dazeddigital.com/life-culture/article/50931/1/skinwalkers-the-creepy-creatures-terrifying-tiktok) |
| | 2010s message boards | [Know Your Meme](https://knowyourmeme.com/memes/skinwalker) |
| | "Sop Doll", Richard Chase, *The Jack Tales*, 1943 (we say "hurts" and "hides") | [University of North Carolina](https://ils.unc.edu/~sturm/storytelling/cuecards/sopdoll.html) |
| | The camper of 2023 | [Distractify](https://www.distractify.com/p/couple-hears-mimic-in-appalachian-woods). A claim, nobody checked it |
| | Never answer | [We Got This Covered](https://wegotthiscovered.com/?p=1705815) |
| Bigfoot | August 1958, 16 inches, the wooden feet | [Museum of Hoaxes](https://hoaxes.org/archive/permalink/how_bigfoot_got_his_name), [Wikipedia](https://en.wikipedia.org/wiki/Bigfoot) |
| | Sasquatch from Halq'emeylem | [Wikipedia](https://en.wikipedia.org/wiki/Bigfoot) |
| | 1924 | [Ape Canyon](https://en.wikipedia.org/wiki/Ape_Canyon) |
| | 1967, 59 seconds; the documentary of 2026. One of the two filmmakers has always denied a hoax | [Wikipedia](https://en.wikipedia.org/wiki/Patterson%E2%80%93Gimlin_film), [PetaPixel](https://petapixel.com/2026/10/19/60-year-old-found-footage-proves-famous-bigfoot-footage-is-a-hoax/) |
| | The FBI and the deer | [History](https://www.history.com/articles/bigfoot-fbi-file-investigation-discovery) |

## Open
- Somebody from the Llanos, and an Ojibwe or Cree reader, should look at their page before we call it right (`our-four/1-wendigo.md` asks for the same).
- Six old drawings, one for each legend, could take the photograph's place on this leaf: prompt in [`ART-PROMPTS.md`](ART-PROMPTS.md), "Old drawings for the legends".
