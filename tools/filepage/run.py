"""Draws a page of the case files (Client/Purse, the reader, with Client/Legend) outside Studio, from the game's own scripts.
    python3 tools/filepage/run.py <out folder> <id> [leaf 1-4] [pc|phone]        needs: luau on the PATH, node with playwright, internet for the two fonts
Good for: words, order, what fits, what runs out of the page. It is a browser's text, so lines may break one word earlier or later than in the game, and
nothing is pressed here. It replaces no look in Studio."""
import base64, html, json, os, pathlib, re, subprocess, sys, tempfile
here = pathlib.Path(__file__).resolve().parent; repo = here.parent.parent; S = repo / "scripts/ReplicatedStorage"; U = repo / "art/ui"
out, who, leaf, how = pathlib.Path(sys.argv[1]), sys.argv[2], int((sys.argv + ["1"])[3] if len(sys.argv) > 3 else 1), sys.argv[4] if len(sys.argv) > 4 else "pc"
view = {"pc": (1920, 1080), "phone": (844, 390), "small": (666, 374)}[how]
scale = max(.85, min(1.7, min(view[1] / 720, view[0] / 1100)))
wide, high = min(900, view[0] / scale - 16), min(560, view[1] / scale - 16)
read = lambda p: (S / p).read_text()
purse = read("Client/Purse.luau")
piece = lambda a, b: purse[purse.index(a):purse.index(b)]
code = [(here / "mock.luau").read_text(), "local function mod(f) return f() end"]
code.append("game = { GetService = function() return { IsStudio = function() return false end } end } Random = { new = function() return {} end } Vector3 = { new = function() return {} end } CFrame = Vector3")
art = read("Shared/Art.luau").replace("LegendMaps = nil", 'LegendMaps = "legend_maps"')
code.append("local Art = mod(function()\n%s\nend)\nlocal Config = mod(function()\n%s\nend)\nlocal Legends = mod(function()\n%s\nend)\nlocal Files = mod(function()\n%s\nend)" % (art, read("Shared/Config.luau"), read("Shared/Legends.luau"), read("Shared/Files.luau")))
vs = read("Client/View.luau"); part = lambda a, b: vs[vs.index(a):vs.index(b)]
code.append("local View = { Art = Art, Config = Config }\n" + part("View.Bone", "local State, Art") + part("function View.make", "function View.screen") + part("function View.frame", "function View.group") + part("local function label", "-- Ivory letters")
            + part("function View.image", "-- Another icon") + part("function View.photo", "-- Moves a towards"))
code.append("local Legend = mod(function()\n%s\nend)" % re.sub(r"local (View|Legends) = require.*\n", "", read("Client/Legend.luau")))
code.append("local INK, INKRED, Left, Right, Top = View.Ink, View.InkRed, Enum.TextXAlignment.Left, Enum.TextXAlignment.Right, Enum.TextYAlignment.Top\nlocal Sounds, GuiService, UserInputService = { play = function() end }, {}, {}")
code.append("local sheet = View.frame(nil, { Size = UDim2.fromOffset(%g, %g) }) local cases = View.frame(sheet, { Visible = false }) local caseCards = { [%r] = { button = Instance.new('TextButton'), go = {} } }" % (wide, high, who))
code.append(piece("local function typed", "local sheet = scaled") + piece("local function press", "local function strokes") + piece("local LEAVES", "sheet:GetPropertyChangedSignal(\"Size\"):Connect(function()\n\tfileFit").replace("local LEAVES", piece("local reader", "local LEAVES") + "local LEAVES", 1))
code.append("read(%r) leaf = %d fileDraw() write(reader)" % (who, leaf))
with tempfile.TemporaryDirectory() as d:
    f = pathlib.Path(d) / "page.luau"; f.write_text("\n".join(code)); r = subprocess.run(["luau", str(f)], capture_output=True, text=True)
line = [l for l in r.stdout.splitlines() if l.startswith("@@")]
if not line: sys.exit("the page did not run:\n" + r.stdout[-1500:] + r.stderr[-1500:])
tree = json.loads(line[0][2:])
data = lambda p: "data:image/png;base64," + base64.b64encode((U / p).read_bytes()).decode()
ids = {m[2]: m[1] for m in re.finditer(r'(\w+) = "(rbxassetid://\d+)"', art)}
pics = {"legend_maps": ("legend_maps.png", 1024, 600), "Paper": ("paper.png", 768, 1024), "Scrap": ("scrap.png", 768, 256), "Icons": ("icons.png", 512, 512)}
for n in re.findall(r"\d{9,}", art[art.index("Art.Symbols"):art.index("Art.Symbols") + 120])[:1] + re.findall(r"\d{9,}", art[art.index("Art.Symbols"):art.index("Art.Symbols") + 120])[1:2]:
    pics["rbxassetid://" + n] = ("symbols%d.png" % (1 + [*re.findall(r"\d{9,}", art[art.index("Art.Symbols"):art.index("Art.Symbols") + 120])].index(n)), 512, 768)
rgb = lambda c, t=0: "rgba(%g,%g,%g,%g)" % (c["R"], c["G"], c["B"], 1 - (t or 0))
FONT = {"SpecialElite": "'Special Elite'", "RobotoCondensed": "'Roboto Condensed'"}


def draw(t, flow=None, pads=(0, 0, 0, 0)):          # pads: the padding of what it lies in. A page in a browser doesn't move free pieces by it, Roblox does
    c, p = t["class"], t["p"]
    if c.startswith("UI") or not p.get("Visible", True): return ""
    kids = {k["class"]: k["p"] for k in t["kids"] if k["class"].startswith("UI")}; s = []
    size, pos, auto = p.get("Size"), p.get("Position"), p.get("AutomaticSize", "")
    L = lambda u, less=0: "calc(%g%% + %gpx)" % (u["Scale"] * 100, u["Offset"] + less) if u["Scale"] else "%gpx" % (u["Offset"] + less)  # a browser reads "0%" of an open height as nothing
    free = not flow and not auto.endswith(("Y", "XY"))
    if size:
        s.append("width:" + ("max-content" if auto.endswith((".X", "XY")) else L(size["X"], -size["X"]["Scale"] * (pads[0] + pads[1]) if free else 0)))
        s.append("min-height:%s;height:auto" % L(size["Y"]) if auto.endswith("Y") else "height:" + L(size["Y"], -size["Y"]["Scale"] * (pads[2] + pads[3]) if free else 0))
    if flow: s.append("position:relative;flex:none")
    else:
        s.append("position:" + ("relative" if not free or auto.endswith("X") else "absolute"))
        if not free or auto.endswith("X"): pads = (0, 0, 0, 0)
        z = {"Scale": 0, "Offset": 0}; pos = pos or {"X": z, "Y": z}; s.append("left:%s;top:%s" % (L(pos["X"], pads[0]), L(pos["Y"], pads[2])))
    a = p.get("AnchorPoint", {"X": 0, "Y": 0}); s.append("transform:translate(%g%%,%g%%) rotate(%gdeg)" % (-a["X"] * 100, -a["Y"] * 100, p.get("Rotation", 0)))
    if "ZIndex" in p: s.append("z-index:%d" % p["ZIndex"])
    if "BackgroundColor3" in p and p.get("BackgroundTransparency", 0) < 1: s.append("background:" + rgb(p["BackgroundColor3"], p.get("BackgroundTransparency", 0)))
    pad = kids.get("UIPadding", {}); mine = tuple(pad.get("Padding" + k, {}).get("Offset", 0) for k in ("Left", "Right", "Top", "Bottom")); s += ["padding-%s:%gpx" % (k.lower(), pad["Padding" + k]["Offset"]) for k in ("Left", "Right", "Top", "Bottom") if "Padding" + k in pad]
    if "UIStroke" in kids: s.append("outline:%gpx solid %s" % (kids["UIStroke"].get("Thickness", 1), rgb(kids["UIStroke"]["Color"], kids["UIStroke"].get("Transparency"))))
    if "UICorner" in kids: s.append("border-radius:%gpx" % kids["UICorner"]["CornerRadius"]["Offset"])
    lay = kids.get("UIListLayout")
    if lay: s.append("display:flex;flex-direction:%s;gap:%gpx" % ("row" if "Horizontal" in lay.get("FillDirection", "") else "column", lay.get("Padding", {}).get("Offset", 0)))
    if c == "ScrollingFrame": s.append("overflow:hidden")
    words = ""
    if "Text" in p and p["Text"] and c == "TextLabel":
        plain = "Roboto" in p["FontFace"]; x, y = p.get("TextXAlignment", ".Center").split(".")[-1], p.get("TextYAlignment", ".Center").split(".")[-1]
        s.append("font:%d %gpx/%g %s;color:%s;text-align:%s;white-space:%s;display:flex;flex-direction:column;justify-content:%s" % (700 if plain else 400, p["TextSize"] * (.86 if plain else .95), 1.16, FONT["RobotoCondensed" if plain else "SpecialElite"],
                 rgb(p["TextColor3"], p.get("TextTransparency")), x.lower(), "pre-wrap" if p.get("TextWrapped", True) else "pre", {"Top": "flex-start", "Bottom": "flex-end"}.get(y, "center")))
        words = "<span>%s</span>" % html.escape(p["Text"])
    if c == "ImageLabel":
        img, off = p.get("Image", ""), p.get("ImageRectOffset"); key = img if img in pics else ids.get(img)
        if off and key in pics:
            f, W, H = pics[key]; r = p["ImageRectSize"]; w, h = size["X"]["Offset"], size["Y"]["Offset"]; k = (w / r["X"], h / r["Y"])
            css = "%s:url(%s);%s-size:%gpx %gpx;%s-position:%gpx %gpx;" ; tint = "ImageColor3" in p; m = "-webkit-mask" if tint else "background"
            s.append((css % (m + "-image", data(f), m, W * k[0], H * k[1], m, -off["X"] * k[0], -off["Y"] * k[1])) + ("background:" + rgb(p["ImageColor3"], p.get("ImageTransparency")) if tint else ""))
        elif key in pics or (U / ("photo_%s.png" % key)).exists(): s.append("background:url(%s) 0 0/100%% 100%%" % data(pics[key][0] if key in pics else "photo_%s.png" % key))
    inner = "".join(draw(k, lay, mine) for k in sorted(t["kids"], key=lambda k: k["p"].get("LayoutOrder", 0)))
    return '<div data-c="%s" style="%s">%s%s</div>' % (c, html.escape(";".join(s)), words, inner)


tabs = "".join('<span style="%s">%s</span>' % ("" if t == "Cases" else "opacity:.5", t) for t in ("Shop", "Looks", "Voice", "Cases", "Settings"))
page = """<meta charset=utf-8><style>@import url('https://cdn.jsdelivr.net/npm/@fontsource/special-elite/index.css');@import url('https://cdn.jsdelivr.net/npm/@fontsource/roboto-condensed/700.css');
*{box-sizing:border-box}body{margin:0;background:#14100d}#s{position:absolute;left:50%%;top:50%%;width:%gpx;height:%gpx;transform:translate(-50%%,-50%%) scale(%g)}#p{position:absolute;left:50%%;top:50%%;width:%gpx;height:%gpx;transform:translate(-50%%,-50%%) rotate(90deg);background:url(%s) 0 0/100%% 100%%}
#t{position:absolute;left:32px;top:24px;display:flex;gap:24px;font:22px 'Special Elite';color:rgb(42,34,28)}.l{position:absolute;left:30px;right:30px;height:1px;background:rgba(42,34,28,.5)}</style><div id=s><div id=p></div><div id=t>%s</div><div class=l style="top:66px"></div><div class=l style="bottom:46px"></div>%s</div>""" % (wide, high, scale, high, wide, data("paper.png"), tabs, draw(tree))
out.mkdir(parents=True, exist_ok=True); name = "%s-%d-%s" % (who, leaf, how); (out / (name + ".html")).write_text(page)
js = """const{chromium}=require('playwright');(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:%d,height:%d},deviceScaleFactor:%d,ignoreHTTPSErrors:true});await p.goto('file://%s');await p.evaluate(()=>document.fonts.ready);await p.waitForTimeout(400);
const o=await p.evaluate(()=>{const f=[...document.querySelectorAll('[data-c=ScrollingFrame]')][0];return{room:f.clientHeight,needs:f.scrollHeight,fonts:document.fonts.check("16px 'Special Elite'")}});console.log('%s',JSON.stringify(o));await p.screenshot({path:'%s'});await b.close()})()""" % (*view, 1 if how == "pc" else 2, (out / (name + ".html")).resolve(), name, (out / (name + ".png")).resolve())
subprocess.run(["node", "-e", js], check=True)
