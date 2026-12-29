#!/usr/bin/env python3
"""Does the narrator read out every caption of the opening films, whole, and never over himself?   python3 tools/film_lines.py [Film ..]
Reads Cinema/Films, Shared/Audio and the lengths in art/source/roll/films.py. It finds a caption nobody reads, a line that is not recorded, a line that is cut off by the
next one or by the end of the take. It can't hear: a film is only checked once it was watched from start to end with sound."""
import re, sys, pathlib, ast
root = pathlib.Path(__file__).resolve().parent.parent
audio = (root / "scripts/ReplicatedStorage/Shared/Audio.luau").read_text(encoding="utf8")
have = {"Told" + film + line for film, _, lines in re.findall(r'^told\("(\w*)", (\d+), \{([^}]*)\}', audio, re.M) for line in re.findall(r'"(\w+)"', lines)}
have |= set(re.findall(r"^Library\.(Told\w+)", audio, re.M))
src = (root / "art/source/roll/films.py").read_text(encoding="utf8")
names = {"wendigo": "Wendigo", "elsilbon": "ElSilbon", "krampus": "Krampus", "lochness": "LochNess", "places": "Places", "yeti": "Yeti", "double": "Double", "bigfoot": "Bigfoot"}
long = {}
for film, lines in ast.literal_eval(re.search(r"^FILMS = (\{.*?^\})", src, re.M | re.S).group(1)).items():
    long.update({"Told" + names.get(film, "") + k: v for k, v in lines.items()})
config = (root / "scripts/ReplicatedStorage/Shared/Config.luau").read_text(encoding="utf8")
bad = 0
for film in sys.argv[1:] or ["Bigfoot", "Yeti", "ElSilbon", "Wendigo", "Krampus", "DoubleCrowd"]:
    text = (root / f"scripts/ReplicatedStorage/Cinema/Films/{film}.luau").read_text(encoding="utf8")
    text = re.sub(r"--\[\[.*?\]\]", "", text, flags=re.S)
    text = re.sub(r"--[^\n]*", "", text)
    known = {}
    def value(s):
        try:
            return float(eval(s, {}, known))
        except Exception:
            return None
    for names_, values in re.findall(r"^\s*local ([A-Z][\w, ]*) = ([^\n{]+)$", text, re.M):
        for n, v in zip(names_.split(","), values.split(",")):
            if value(v) is not None:
                known[n.strip()] = value(v)
    takes = [m.start() for m in re.finditer(r"\blong = ", text)] + [len(text)]
    print(f"== {film}")
    total = 0
    for i in range(len(takes) - 1):
        part = text[takes[i]:takes[i + 1]]
        end = value(re.match(r"long = ([^,]+),", part).group(1))
        total += end or 0
        body = re.search(r"says = \{(.*?)\},?\n\t\t\t(?:\w+ =|\})", part, re.S)
        says = [(value(a), value(b), re.sub("<[^>]*>", "", c)) for a, b, c in re.findall(r'\{ ([^,{}]+), ([^,{}]+), "([^"]*)" \}', body.group(1) if body else "")]
        cues = re.search(r"cues = (\w+),", part)
        if cues:
            part += re.search(rf"local {cues.group(1)} = \{{.*?\n\t\}}", text, re.S).group(0)
        told = sorted((value(a) or 0, n) for a, n in re.findall(r'\{ ([^,{}]+), "(Told\w+)"', part))
        def say(what):
            global bad
            bad += 1
            print(f"   take {i + 1}: {what}")
        for n in {n for _, n in told} - have:
            say(f"not recorded: {n}")
        spoken = [(a, a + long.get(n, 2.5), n) for a, n in told if n in have]
        for a, b, words in says:
            if a is None or b is None or not any(a - .7 < s < b - .3 or s < a < e for s, e, _ in spoken):
                say(f'nobody reads "{words}"')
        for (a, b, n), (c, _, m) in zip(spoken, spoken[1:]):
            if b > c + .05:
                say(f"{n} runs into {m} by {b - c:.1f} s")
        if spoken and end and spoken[-1][1] > end + .1:
            say(f"{spoken[-1][2]} is cut off by the end of the take ({spoken[-1][1]:.1f} of {end:.1f} s)")
    id = "Double" if film == "DoubleCrowd" else film
    blocks = re.findall(rf"^(\t*)(?:Config\.Cryptids\.)?{id} = \{{\n(.*?)^\1\}}", config, re.M | re.S)
    want = next((w for w in (re.search(r"\bFilm = ([\d.]+)", b) for _, b in blocks) if w), None)
    print(f"   {total:.1f} s, Config says {want.group(1) if want else '?'}")
    if want and abs(float(want.group(1)) - total) > .05:
        bad += 1
        print("   THE LENGTHS DON'T AGREE")
print(bad, "things to look at")
