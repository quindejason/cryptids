# stage_copy.sh source.rbxlx Monster out.rbxlx : a test copy that DevTools/Handheld can direct, with the newest scripts of this repo in it.
# Only for filming, never for the real place: the draw always picks this monster, bots obey the attributes Staged and Do, and some small things are quiet.
# Needs Python (PY=path to it) and Git Bash. The source must be closed in Studio, and must have the map of the monster in Workspace/Maps.
set -e
PY=${PY:-python}
HERE=$(cd "$(dirname "$0")" && pwd); T=$(mktemp -d); cp -r "$HERE/../../../scripts/." "$T"
win() { cygpath -m "$1" 2>/dev/null || echo "$1"; }
$PY - "$(win "$T")" $2 <<'P'
import sys
d,m=sys.argv[1:]
def fix(f,*r):
    s=open(d+f,encoding='utf8').read()
    for a,b in r:
        assert s.count(a)>=1,(f,a); s=s.replace(a,b)
    open(d+f,'w',encoding='utf8',newline='\n').write(s)
fix('/ServerScriptService/Game/Round.luau',('or pool[rng:NextInteger(1, #pool)]','or "%s"'%m))
fix('/ServerScriptService/Game/Bots.luau',
 ('not actor.alive or not keep()','not actor.alive or actor.char:GetAttribute("Staged") or not keep()'),
 ('if actor.frozen or actor.beingKilled then','bid(actor)\n\t\tif actor.frozen or actor.beingKilled or actor.char:GetAttribute("Staged") then'),
 ('if actor.frozen or actor.killing or os.clock()','bid(actor)\n\t\tif actor.frozen or actor.killing or actor.char:GetAttribute("Staged") or os.clock()'),
 ('function Bots.survivor(','''local function bid(actor) -- TEST COPY: DevTools/Handheld tells them what to do
	local what = actor.char:GetAttribute("Do")
	if not what then
		return
	end
	actor.char:SetAttribute("Do", nil)
	if what:sub(1, 1) == "=" then
		actor.name = what:sub(2)
	elseif what:sub(1, 5) == "Voice" then
		actor.char:SetAttribute("Voice", what:sub(7))
	elseif what:sub(1, 4) == "Call" then
		require(script.Parent.Calls).call(actor, what:sub(6))
	elseif what == "Hurt" then
		actor.hurt = true
		actor.char:SetAttribute("Hurt", true)
	elseif what == "Ability" then
		Combat.ability(actor)
	else
		local m = workspace:FindFirstChild(what)
		if m then
			face(actor, m.PrimaryPart.Position)
			Combat.attack(actor)
		end
	end
end
function Bots.survivor('''))
fix('/ReplicatedStorage/Cinema/Hands.luau',('view.X / view.Y)','workspace:GetAttribute("Shape") or view.X / view.Y)'))
fix('/ReplicatedStorage/Client/Calls.luau',('function Calls.start()\n','function Calls.start()\n\tworkspace:GetAttributeChangedSignal("Pick"):Connect(function() -- TEST COPY: chooses the first one on the wheel with these words\n\t\tlocal want = workspace:GetAttribute("Pick")\n\t\tfor i, chip in want and chips or {} do\n\t\t\tif chip.option and chip.words.Text:find(want, 1, true) then\n\t\t\t\tworkspace:SetAttribute("Pick", nil)\n\t\t\t\tchoose(i)\n\t\t\t\treturn\n\t\t\tend\n\t\tend\n\tend)\n'))
if m == 'Double': # the house named in workspace.FilmHouse gets a door to paint, and the attribute PaintNow on that door paints it
    fix('/ServerScriptService/Game/Scenarios/Double.luau',
     ('score[p] = away(p.Position, middle)','score[p] = p:GetAttribute("House") == workspace:GetAttribute("FilmHouse") and -1 or away(p.Position, middle)'),
     ('\t\ttodo[d.part] = function()','\t\td.part:GetAttributeChangedSignal("PaintNow"):Once(function()\n\t\t\ttodo[d.part]()\n\t\t\td.blue = true\n\t\t\tshow(d, 6)\n\t\t\tjobs:did(1, d.part.Position)\n\t\tend)\n\t\ttodo[d.part] = function()'))
if m == 'Wendigo': # nobody else calls or waves in the picture
    fix('/ServerScriptService/Game/Scenarios/Wendigo.luau',('local LONELY, WAVES = 75,','local LONELY, WAVES = 7500,'),('\t\tp.said = os.clock()\n','\t\tp.said = os.clock()\n\t\tif not p.out then\n\t\t\treturn\n\t\tend\n'))
P
[ -z "$EXTRA" ] || $PY "$(win "$EXTRA")" "$(win "$T")" # one film's own changes, such as art/source/page-video/patch.py
cp "$1" "$3.tmp"; $PY "$(win "$HERE/put_scripts.py")" "$(win "$3.tmp")" "$(win "$T")"; mv "$3.tmp" "$3"; rm -rf "$T"
