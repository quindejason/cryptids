# Client/Parked without Studio: is every line of every film, and every voice of the Wendigo's night, loaded before it can be heard?   python3 tools/speed/parked_test.py   (needs luau in the PATH)
import re,glob,json
import os,subprocess,sys,tempfile
ROOT=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
R=ROOT+'/scripts/ReplicatedStorage/'
audio=open(R+'Shared/Audio.luau').read(); voices=open(R+'Shared/Voices.luau').read(); parked=open(R+'Client/Parked.luau').read()
films={}
for f in glob.glob(R+'Cinema/Films/*.luau'):
    m=f.split('/')[-1][:-5].replace('.','')
    s=open(f).read()
    k={'DoubleCrowd':'Double'}.get(f.split('/')[-1][:-5],f.split('/')[-1][:-5]); films[k]=sorted(set(films.get(k,[]))|set(re.findall(r'"((?:Told|Lost)[A-Z]\w+)"',s)))
def L(d): return '{'+','.join('[%s]={%s}'%(json.dumps(k),','.join(json.dumps(x) for x in v)) for k,v in d.items())+'}'
out=os.path.join(tempfile.mkdtemp(),'p.luau')
open(out,'w').write('''
local M={}
local attrs,sigs={},{}
local State={GetAttribute=function(_,k) return attrs[k] end,GetAttributeChangedSignal=function(_,k) return {Connect=function(_,f) sigs[k]=f end} end}
local function set(k,v) attrs[k]=v if sigs[k] then sigs[k]() end end
local Config={Cryptids={Chupacabra={},Mothman={},Bigfoot={},Yeti={},ElSilbon={},Wendigo={},Krampus={},Double={},LochNess={}}}
local RS={Shared={Config="Config",Voices="Voices",Audio="Audio"},WaitForChild=function() return State end}
local game={GetService=function(_,n) return n=="ReplicatedStorage" and RS or {IsStudio=function() return true end,IsClient=function() return true end} end}
local script={Parent={Parent={},Audio="Audio",Voices="Voices",Config="Config",WaitForChild=function(_,n) return n end}}
local function require(n) return M[n] end
M.Config=Config
M.Voices=(function()\n'''+voices+'''\nend)()
M.Audio=(function()\n'''+audio+'''\nend)()
local Parked=(function()\n'''+parked+'''\nend)()
local lib=M.Audio
if lib.Library then lib=lib.Library end
local on={}
local n=0 for name in lib do n+=1 end
Parked.start(lib,function(id) on[id]=true return {Destroy=function() on[id]=nil end} end)
local function has(name) local t=lib[name] assert(t,"no recording "..name) for _,k in t do if not on[k[1]] then return false end end return true end
local total={} for _,t in lib do for _,k in t do total[k[1]]=true end end
local c=0 for _ in total do c+=1 end
print("names",n,"recordings",c,"parked in the lobby",Parked.count())
local films='''+L(films)+'''
for id,list in films do
  set("Cryptid",id) set("Phase","Roll")
  local miss={}
  for _,x in list do if not has(x) then table.insert(miss,x) end end
  set("Phase","Cutscene")
  for _,x in list do if not has(x) then table.insert(miss,x) end end
  print(id,"film lines",#list,"not ready",#miss,table.concat(miss," "),"parked",Parked.count())
  set("Phase","Hunt") print("  in the hunt",Parked.count()) set("Phase","Results")
  set("Cryptid","") set("Phase","Waiting")
end
-- the Wendigo's night, every lost person
set("Cryptid","Wendigo") set("Phase","Hunt") print("Wendigo, nobody named yet",Parked.count())
local all={} for _,w in M.Voices.Lost do table.insert(all,w[1]) end for _,w in M.Voices.More do table.insert(all,w[1]) end
set("Lost",all[1]..","..all[2]..","..all[5]) print("three named",Parked.count())
for _,w in {all[1],all[2],all[5]} do for _,l in M.Voices.LostLines do assert(has(M.Voices.sound(w,l[1])),w..l[1]) end end
set("Lost",all[1]..","..all[6]) assert(has(M.Voices.sound(all[6],"Help"))) assert(has(M.Voices.sound(all[2],"Help")))
for name in lib do if name:match("^LostClara") or name:match("^LostEdith") or name:match("^LostBen") or name:match("^Crew") then assert(has(name),name) end end
set("Cryptid","") set("Lost","") print("lobby again",Parked.count())
-- does anything else share a recording, and does everything that's not film or lost stay
for name in lib do local k=name:sub(1,4) if k~="Told" and k~="Lost" and k~="Crew" then assert(has(name),name) end end
print("ok")
''')
sys.exit(subprocess.call(['luau',out]))
