# Speed test only, never for the game: rewrites Client/Start in a COPY of scripts/ so that every module's work per frame is timed.
#   python3 tools/speed/bench_patch.py <copy of scripts/>
# The running client then keeps, on the script ReplicatedStorage.Client.Start, the attribute "Bench": JSON { name = { ms per frame, worst ms } }
# over the frames since the attribute "BenchReset" was last changed. Read it with execute_luau on the Client. See method/speed.md.
import re, sys, os
p = os.path.join(sys.argv[1], 'ReplicatedStorage', 'Client', 'Start.server.luau')
src = open(p, encoding='utf8').read().split('\n')
head = '''local __sum, __max, __frames, __http = {}, {}, 0, game:GetService("HttpService")
local function __b(name, t0)
	local d = os.clock() - t0
	__sum[name] = (__sum[name] or 0) + d
	if d > (__max[name] or 0) then
		__max[name] = d
	end
end
script:GetAttributeChangedSignal("BenchReset"):Connect(function()
	table.clear(__sum)
	table.clear(__max)
	__frames = 0
end)
game:GetService("RunService").PostSimulation:Connect(function()
	__frames += 1
	if __frames % 60 == 0 then
		local out = { frames = __frames }
		for name, s in __sum do
			out[name] = { math.round(s / __frames * 1e6) / 1e3, math.round(__max[name] * 1e6) / 1e3 }
		end
		script:SetAttribute("Bench", __http:JSONEncode(out))
	end
end)'''
out, inside, n = [], False, 0
call = re.compile(r'^\t(?:if .* then )?([A-Za-z]+\.[a-z]+|hands)\((.*)\)\s*(--.*)?$')
for i, line in enumerate(src):
    if line.startswith('require(game:GetService("ReplicatedStorage"):WaitForChild("Cinema"):WaitForChild("Hands"))'):
        out.append(head)
    if re.match(r'^RunService(:BindToRenderStep\(|\.PreSimulation:Connect\()', line) and line.rstrip().endswith('function(dt)') or 'function(dt) --' in line and line.startswith('RunService'):
        inside = True
        out.append(line)
        out.append('\tlocal __t')
        continue
    if inside and line.startswith('end)'):
        inside = False
    m = inside and re.match(r'^\t([A-Za-z]+\.[a-z]+|hands)\(.*\)\s*(--.*)?$', line)
    if m:
        out.append('\t__t = os.clock()')
        out.append(line)
        out.append('\t__b("%s", __t)' % m.group(1))
        n += 1
    else:
        out.append(line)
open(p, 'w', encoding='utf8').write('\n'.join(out))
print('timed calls:', n)
