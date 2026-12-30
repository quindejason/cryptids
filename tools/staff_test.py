"""Plays Game/Staff (the admins' free private server) as it is in scripts/, without Studio:  python3 tools/staff_test.py   (needs `luau` in the PATH)"""
import subprocess, tempfile, pathlib, re
R = pathlib.Path(__file__).resolve().parent.parent / "scripts"
cfg = re.search(r"^Config\.Staff = .*$", (R / "ReplicatedStorage/Shared/Config.luau").read_text(encoding="utf8"), re.M).group(0)
staff = (R / "ServerScriptService/Game/Staff.luau").read_text(encoding="utf8")
src = f"""
local Config = {{}}
{cfg}
local n = 0
local function ok(is, what) if not is then error("FAILED: " .. what, 2) end n += 1 end
local function signal() local s = {{ all = {{}} }} function s:Connect(f) table.insert(s.all, f) end function s.fire(...) for _, f in s.all do f(...) end end return s end
local function thing(a) a = a or {{}} return {{ SetAttribute = function(_, k, v) a[k] = v end, GetAttribute = function(_, k) return a[k] end }} end
local memory, records, ranks, went, guid, down = {{}}, {{}}, {{}}, {{}}, 0, {{}}
local Enum = {{ TeleportResult = {{ GameFull = {{ Name = "GameFull" }}, Flooded = {{ Name = "Flooded" }}, IsTeleporting = {{ Name = "IsTeleporting" }}, Failure = {{ Name = "Failure" }} }} }}
local late = {{}}
local task = {{ spawn = function(f, ...) coroutine.wrap(f)(...) end, wait = function() end, delay = function(_, f) table.insert(late, f) end }}
local warn = function() end
local function server(private) -- one server: its own copy of the script
	local s = {{ people = {{}}, told = {{}}, added = signal(), removing = signal(), asked = signal(), refused = signal() }}
	local Instance = {{ new = function(class) if class ~= "RemoteEvent" then return {{}} end
		return {{ OnServerEvent = s.asked, FireClient = function(_, p, ...) s.told[p] = {{ ... }} end }} end }}
	local Save = {{ get = function(p) return records[p.UserId] end, receipt = function(id, _, fn) if down.save then return false end fn(records[id]) return true end }}
	local services = {{
		GroupService = {{ GetGroupInfoAsync = function() return {{ Owner = {{ Id = 1 }} }} end,
			GetRolesInGroupAsync = function(_, id, g) assert(g == 965559933) if down.roles then error("down") end local roles = {{}} for _, r in ranks[id] or {{}} do table.insert(roles, {{ Rank = r }}) end return {{ IsMember = true, Roles = roles }} end }},
		HttpService = {{ GenerateGUID = function() guid += 1 return "guid" .. guid end }},
		MemoryStoreService = {{ GetHashMap = function() return {{ SetAsync = function(_, k, v) if down.memory then error("down") end memory[k] = v end, GetAsync = function(_, k) if down.memory then error("down") end return memory[k] end }} end }},
		Players = {{ PlayerAdded = s.added, PlayerRemoving = s.removing, GetPlayers = function() return s.people end }},
		ReplicatedStorage = {{ Shared = {{ Config = Config }}, Remotes = {{}} }},
		RunService = {{ IsStudio = function() return false end }},
		TeleportService = {{ TeleportInitFailed = s.refused, TeleportAsync = function(_, place, who, o) assert(place == 7) if down.teleport then error("down") end table.insert(went, {{ who[1], o.ReservedServerId, o }}) end }},
	}}
	local game = {{ PrivateServerId = private or "", PlaceId = 7, GetService = function(_, k) return services[k] end }}
	local script = {{ Parent = {{ Save = Save, GetAttribute = function() end }} }}
	local Staff = (function() local require = function(m) return m end
{staff}
end)()
	Staff.start()
	function s.join(id, launch)
		records[id] = records[id] or {{}}
		local p = thing({{ Loaded = true }}) p.UserId, p.Parent = id, true
		p.GetJoinData = function() return {{ LaunchData = launch }} end
		s.added.fire(p) return p
	end
	function s.press(p, what) s.told[p] = nil went = {{}} s.asked.fire(p, what) return went[1] and went[1][2], s.told[p] and s.told[p][1], s.told[p] and s.told[p][2] end
	return s
end
ranks[2], ranks[3], ranks[4], ranks[5] = {{ 1, 254 }}, {{ 1 }}, {{}}, {{ 1, Config.Staff.Rank }}
local pub = server()
local boss, admin, member, nobody, other = pub.join(1), pub.join(2), pub.join(3), pub.join(4), pub.join(5)
ok(boss:GetAttribute("Staff") == "Go" and admin:GetAttribute("Staff") == "Go" and other:GetAttribute("Staff") == "Go", "the owner and the admins see it")
ok(member:GetAttribute("Staff") == nil and nobody:GetAttribute("Staff") == nil, "nobody else does")
ok(pub.press(member, "Go") == nil and pub.press(nobody, "Go") == nil and pub.press(member, "Invite") == nil and next(memory) == nil, "a client that asks without being one gets nothing")
ok(pub.press(admin, "Nonsense") == nil and pub.press(admin, 5) == nil and pub.press(admin, {{}}) == nil, "nonsense")
local room = pub.press(admin, "Go")
ok(room ~= nil and records[2].room == room, "taken to their own server, and it is written down")
ok(pub.press(admin, "Go") == nil, "pressed twice: once is enough")
local rooms = pub.press(other, "Go") ok(rooms and rooms ~= room, "everybody has their own")
local pub2 = server() local again = pub2.join(2) ok(pub2.press(again, "Go") == room, "from another server the same one again")
-- inside
local den = server(room)
local a, m, o = den.join(2), den.join(3), den.join(5)
ok(a:GetAttribute("Staff") == "Invite" and o:GetAttribute("Staff") == "Go" and m:GetAttribute("Staff") == nil, "inside: the owner invites, another admin has the way to their own")
local _, say, word = den.press(a, "Invite") ok(say == "Invite" and word:sub(1, 5) == "room:" and not word:find(room, 1, true), "an invitation, and it doesn't say where the server is")
local _, _, word2 = den.press(a, "Invite") ok(word2 == word, "the same word as long as the server runs")
local _, no = den.press(o, "Invite") ok(no == "Failed", "another admin can't invite here")
local _, no2 = pub.press(boss, "Invite") ok(no2 == "Failed", "and nobody from a public server")
-- friends
went = {{}} local f = pub.join(9, word) ok(went[1] and went[1][1] == f and went[1][2] == room and pub.told[f][1] == "Taking" and f:GetAttribute("Staff") == nil, "a friend with the invitation is taken along")
went = {{}} f = pub.join(10, "room:wrong") ok(#went == 0 and pub.told[f][1] == "Over", "a wrong or an old word leads nowhere")
went = {{}} f = pub.join(11, "room:" .. room) ok(#went == 0, "the name of the server is no invitation")
f = pub.join(12, "hello") ok(#went == 0 and pub.told[f] == nil, "another kind of launch data is left alone") f = pub.join(13, string.rep("room:", 40)) ok(#went == 0 and pub.told[f] == nil, "far too long")
f = den.join(14, word) ok(#went == 0, "whoever is inside already stays")
-- Roblox can't
down.teleport = true local p = pub2.join(5) local r, s = pub2.press(p, "Go") ok(r == nil and s == "Failed", "Roblox can't: it says so") down.teleport = nil
ok(pub2.press(p, "Go") == rooms, "and it can be pressed again")
local opts = went[1][3] went = {{}} pub2.refused.fire(p, Enum.TeleportResult.IsTeleporting, "", 7, opts) ok(#went == 0, "already on the way: nothing to do")
pub2.refused.fire(p, Enum.TeleportResult.Failure, "", 7, opts) ok(went[1][2] == rooms, "refused afterwards: once more")
for _ = 1, 5 do pub2.refused.fire(p, Enum.TeleportResult.Failure, "", 7, opts) end ok(#went == 3 and pub2.told[p][1] == "Failed", "but not for ever")
pub2.press(p, "Go") pub2.refused.fire(p, Enum.TeleportResult.GameFull, "", 7, opts) ok(#went == 1 and pub2.told[p][1] == "Full", "full")
down.save = true ranks[20] = {{ 255 }} p = pub2.join(20) r, s = pub2.press(p, "Go") ok(r == nil and s == "Failed" and records[20].room == nil, "not written down: nobody goes to a server that would be lost") down.save = nil
pub2.press(p, "Go") ok(pub2.press(p, "Go") == nil, "on the way") for _, fn in late do fn() end ok(pub2.press(p, "Go") ~= nil, "nothing came of it: after a while it can be pressed again")
down.memory = true _, s = den.press(a, "Invite") ok(s == "Failed", "no memory store: it says so") down.memory = nil
-- the rank is gone
ranks[2] = {{ 1 }} r, s = pub2.press(again, "Go") ok(r == nil and s == "Failed", "no admin any more: the button does nothing")
went = {{}} f = pub.join(15, word) ok(#went == 0 and pub.told[f][1] == "Over", "and their invitations are over")
down.roles = true p = pub2.join(5) ok(p:GetAttribute("Staff") == nil, "Roblox doesn't say who is one: nobody is") p = pub2.join(1) ok(p:GetAttribute("Staff") == "Go", "the owner always")
down.roles = nil
-- the switch: open to everybody
Config.Staff.Everybody = true
p = pub2.join(30) ok(p:GetAttribute("Staff") == "Go", "everybody has the button") local mine = pub2.press(p, "Go") ok(mine and mine ~= room and records[30].room == mine, "and a server of their own")
local flat = server(mine) p = flat.join(30) local q = flat.join(31) ok(p:GetAttribute("Staff") == "Invite" and q:GetAttribute("Staff") == "Go", "inside: only its owner invites")
_, s = flat.press(q, "Invite") ok(s == "Failed", "a guest can't") _, _, word = flat.press(p, "Invite")
went = {{}} f = pub.join(32, word) ok(went[1] and went[1][2] == mine, "a friend of theirs is taken along")
Config.Staff.Everybody = false
r, s = pub2.press(pub2.join(33), "Go") ok(r == nil, "switched off: nobody else") went = {{}} f = pub.join(34, word) ok(#went == 0 and pub.told[f][1] == "Over", "and their invitations are over")
print(n .. " passed")
"""
with tempfile.TemporaryDirectory() as d:
    f = pathlib.Path(d) / "staff.luau"
    f.write_text(src, encoding="utf8")
    r = subprocess.run(["luau", str(f)], capture_output=True, text=True)
    print((r.stdout + r.stderr).strip())
    raise SystemExit(r.returncode or ("passed" not in r.stdout))
