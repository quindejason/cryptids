#!/usr/bin/env python3
"""Does every product id in the code belong to the right product, at the right price, on or off sale?
Asks Roblox's public address (no login, changes nothing). Run it before and after switching anything on the Creator Dashboard:
    python3 tools/products_check.py            the table
    python3 tools/products_check.py --onsale   also fails if one is not on sale (after the switch-over)
"""
import json, os, re, sys, time, urllib.request
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHARED = os.path.join(HERE, "scripts/ReplicatedStorage/Shared")
GAME = 10793283032
GROUP = 965559933
OTHER = {"A murder of crows": "A flock of crows"}  # the product has a milder name than the shop: Roblox reads product names

def wanted():
    looks = open(os.path.join(SHARED, "Looks.luau"), encoding="utf-8").read()
    for line in looks.splitlines():
        m = re.search(r'Name = "([^"]+)".*Robux = (\d+), Id = (\d+)', line)
        if m:
            yield OTHER.get(m[1], m[1]), int(m[2]), int(m[3])
    names = dict(re.findall(r'^\t(\w+) = \{ Name = "([^"]+)".*Of = \{', looks, re.M))
    for pack, less in re.findall(r"^Looks\.Packs\.(\w+)\.Less = (.+)$", looks, re.M):  # the packs for whoever has some of it already
        for many, price, i in re.findall(r"\[(\d)\] = \{ Robux = (\d+), Id = (\d+) \}", less):
            yield f"{names[pack]}, the other {many}", int(price), int(i)
    config = open(os.path.join(SHARED, "Config.luau"), encoding="utf-8").read()
    steps = re.findall(r"\{ Id = (\d+), Price = (\d+), Times", config)
    for n, (i, price) in enumerate(steps, 1):
        yield f"Boost Odds {n}", int(price), int(i)
    i = re.search(r"\tProduct = (\d+)", config)
    price = re.search(r"\tStudioPrice = (\d+)", config)
    if i and price:
        yield "Second monster", int(price[1]), int(i[1])

PASSES = set()
def passes():
    config = open(os.path.join(SHARED, "Config.luau"), encoding="utf-8").read()
    m = re.search(r"Config\.Choice = \{.*?\tPass = (\d+).*?\tStudioPrice = (\d+)", config, re.S)
    PASSES.add(int(m[1]))
    yield "Pick your monster", int(m[2]), int(m[1])

def ask(i):
    url = f"https://apis.roblox.com/developer-products/v1/developer-products/{i}/details"
    if i in PASSES:
        url = f"https://apis.roblox.com/game-passes/v1/game-passes/{i}/product-info"
    for t in range(4):
        try:
            with urllib.request.urlopen(url, timeout=20) as r:
                return json.load(r)
        except Exception as e:
            last = e
            time.sleep(2 * (t + 1))
    raise SystemExit(f"{i}: {last}")

def pictures():  # what the shop's cards show (Art.Sold) has to be the picture on Roblox
    looks = open(os.path.join(SHARED, "Looks.luau"), encoding="utf-8").read()
    art = open(os.path.join(SHARED, "Art.luau"), encoding="utf-8").read()
    if "Art.Sold = {" not in art:
        return {}
    sold = dict(re.findall(r'\t(\w+) = "rbxassetid://(\d+)"', art[art.index("Art.Sold = {"):].split("\n}")[0]))
    out = {}
    for line in looks.splitlines():
        m, k = re.search(r"Robux = \d+, Id = (\d+)", line), re.search(r'Key = "(\w+)"|^\t(\w+) = \{', line)
        if m and k:
            out[int(m[1])] = int(sold.get(k[1] or k[2], 0))
    return out

shown = pictures()
bad, seen = 0, set()
print(f"{'product':22}{'id':>12}{'code':>6}{'Roblox':>8}  sale  icon")
for name, price, i in [*wanted(), *passes()]:
    if i == 0:
        print(f"{name:22}{'not made yet':>18}"); bad += "--onsale" in sys.argv; continue
    d = ask(i)
    sale, there = bool(d.get("IsForSale")), d.get("PriceInRobux")
    wrong = []
    if i in seen: wrong.append("id used twice")
    seen.add(i)
    if d.get("DisplayName") != name and d.get("Name") != name: wrong.append(f"is called {d.get('DisplayName')!r}")
    if i in PASSES:  # a pass tells its owner, not its game
        d["DisplayIconImageAssetId"] = d.get("IconImageAssetId")
        if d.get("Creator", {}).get("CreatorTargetId") != GROUP: wrong.append("belongs to somebody else")
    elif d.get("UniverseId") != GAME: wrong.append("belongs to another game")
    if sale and there != price: wrong.append("other price")
    if not d.get("DisplayIconImageAssetId"): wrong.append("no icon")
    if i in shown and shown[i] != d.get("DisplayIconImageAssetId"): wrong.append("the shop shows another picture")
    if "--onsale" in sys.argv and not sale: wrong.append("not on sale")
    bad += bool(wrong)
    print(f"{name:22}{i:>12}{price:>6}{there if sale else '-':>8}  {'ON ' if sale else 'off'}   {d.get('DisplayIconImageAssetId') or '-'}  {'; '.join(wrong)}")
print("all right" if not bad else f"{bad} WRONG")
sys.exit(bool(bad))
