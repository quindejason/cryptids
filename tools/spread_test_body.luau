-- The second half of tools/spread_test.py: rounds with the real Anywhere.choose and the real places. In front of it: OLD, NEW, MAPS, ONLY, ROUNDS
local V={} V.__index=function(s,k) if k=="Magnitude" then return math.sqrt(s.X*s.X+s.Y*s.Y+s.Z*s.Z) end return V[k] end
local function v3(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},V) end
V.__add=function(a,b) return v3(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end V.__sub=function(a,b) return v3(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
V.__mul=function(a,b) if type(b)=="number" then return v3(a.X*b,a.Y*b,a.Z*b) end if type(a)=="number" then return b*a end return v3(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end
V.__div=function(a,b) return v3(a.X/b,a.Y/b,a.Z/b) end V.__unm=function(a) return a*-1 end
function V.Min(a,b) return v3(math.min(a.X,b.X),0,math.min(a.Z,b.Z)) end function V.Max(a,b) return v3(math.max(a.X,b.X),0,math.max(a.Z,b.Z)) end
Vector3={new=v3,zero=v3(),one=v3(1,1,1)}
math.randomseed(7)
local rng={} function rng:NextNumber(a,b) return a+(b-a)*math.random() end function rng:NextInteger(a,b) return math.random(a,b) end
function rng:Shuffle(t) for i=#t,2,-1 do local j=math.random(1,i) t[i],t[j]=t[j],t[i] end end
local people={}
local mods={Actors={survivors=function() return people end,list={}},Config={Start={Far=140},Noise={}},Jobs={},Combat={},Tally={}}
local any=setmetatable({},{__index=function(_,k) return k end})
local RS={State={},Remotes={Effect={}},Shared=any}
local g={GetService=function(_,n) return n=="ReplicatedStorage" and RS or {} end}
local function mk(f) return f(g,{Parent=any},function(n) return mods[n] end) end
local A={new=mk(NEW),old=OLD and mk(OLD)}
local KIND={Yeti={"Slide","Pole"},ElSilbon={"Doorstep","Chime"},Bigfoot={"Winch","Pump"},Krampus={"Boots","Shrine"},Double={"Door","GraveAt"},Wendigo={"Lost","Signal"}}
local NEED={{1,1},{2,1},{3,2},{4,2},{5,3},{6,3},{7,4}}
local FIN={Yeti={"Plunger"},ElSilbon={"Tune"},Bigfoot={"TruckCrank","BridgeWinch"},Krampus={"BellSpot"},Double={"TruckCrank"},Wendigo={"CoalPlace","CartPlace"}}
local ZONE={Bigfoot={{{ -354, 56 }, { -255, 48 }, { -212, -30 }, { -165, -70 }, { -160, -215 }, { -105, -252 }, { 20, -254 }, { 52, -205 }, { 56, -95 }, { 130, -62 }, { 236, -54 }, { 262, 40 }, { 272, 196 }, { 272, 250 }, { 236, 354 },{ -354, 354 }}}}
local LONG={1,1.08,1.18,1.3,1.42,1.54,1.65}
local LIMIT={9.5,10,11,11,11,11.5,12}
local function fl(a,b) return math.sqrt((a.X-b.X)^2+(a.Z-b.Z)^2) end
local function inside(z,p) local odd,b=false,z[#z] for _,a in z do if (a[2]>p[2])~=(b[2]>p[2]) and p[1]<(b[1]-a[1])*(p[2]-a[2])/(b[2]-a[2])+a[1] then odd=not odd end b=a end return odd end
local function part(e) local p={Name=e[1],Position=v3(e[2],0,e[3])} function p:GetPivot() return p end return p end
local function run(id,n,which,rounds,full)
 local m=MAPS[id]; local S={}; local zone=n<=3 and not full and ZONE[id] and ZONE[id][1]
 local function add(k,v) S[k]=(S[k] or 0)+v/rounds end
 local lists={{},{}} local fin={}
 for k,nm in KIND[id] do for _,e in m.p[nm] do if not zone or inside(zone,{e[2],e[3]}) then table.insert(lists[k],part(e)) end end end
 for _,nm in FIN[id] do for _,e in m.p[nm] do table.insert(fin,part(e)) end end
 if id=="ElSilbon" then local o={} for _,d in lists[1] do local near=1e9 for _,e in m.p.Grave do near=math.min(near,fl(d.Position,part(e).Position)) end if near>40 and near<145 then d.carry=near table.insert(o,d) end end lists[1]=o end
 local lo,hi=v3(1e6,0,1e6),v3(-1e6,0,-1e6) for _,l in lists do for _,p in l do lo,hi=lo:Min(p.Position),hi:Max(p.Position) end end
 local function field(p) local x=math.clamp(math.floor((p.X-lo.X)/(hi.X-lo.X)*3),0,2) local z=math.clamp(math.floor((p.Z-lo.Z)/(hi.Z-lo.Z)*3),0,2) return x*3+z end
 local can={} for _,l in lists do for _,p in l do can[field(p.Position)]=true end end can[4]=nil
 local nc=0 for _ in can do nc+=1 end S.outer=nc
 local groups={} for k,s in m.start do table.insert(groups,s) end
 local used,sets,ns={}, {},0
 local kit={n=n,rng=rng,map={WorldPivot={Position=v3()}},props={FindFirstChild=function(_,nm) for _,f in fin do if f.Name==nm then return f end end return nil end}}
 local bad,t0=0,os.clock()
 S.near=1e9
 for r=1,rounds do
  local grp repeat grp=groups[math.random(#groups)] until not zone or inside(zone,grp[1])
  people={} for i=1,n do people[i]={root={Position=v3(grp[i][1],0,grp[i][2])}} end
  local c={NEED[n][1]+1,NEED[n][2]+1}; if id=="Double" then c={c[2],c[1]} end
  local a,b=A[which].choose(kit,lists,c)
  if #a~=math.min(c[1],#lists[1]) or #b~=math.min(c[2],#lists[2]) then bad+=1 end
  local seen={} for _,l in {a,b} do for _,p in l do if seen[p] then bad+=1 end seen[p]=true end end
  local start=v3() for _,p in people do start+=p.root.Position/n end
  local got,cnt={},0 local names={}
  local close=0
  for _,l in {a,b} do local same=1e9 for i,p in l do local f=field(p.Position) if f~=4 and not got[f] then got[f]=true cnt+=1 end table.insert(names,p.Name) used[p.Name]=(used[p.Name] or 0)+1
    local d=fl(p.Position,start) S.near=math.min(S.near,d) if d<139 then close+=1 end
    for j=1,i-1 do same=math.min(same,fl(p.Position,l[j].Position)) end end add("same",same/2) end
  add("edges",cnt) add("under140",close)
  table.sort(names) local key=table.concat(names) if not sets[key] then sets[key]=true ns+=1 end
  local cover,all=0,0
  for x=-240,240,20 do for z=-240,240,20 do local sc=(id=="Bigfoot" and 330 or id=="Double" and 300 or id=="Yeti" and 195 or 250)/250 local q={X=x*sc,Z=z*sc} if not zone or inside(zone,{q.X,q.Z}) then all+=1 for p in seen do if fl(p.Position,q)<90 then cover+=1 break end end end end end
  add("cover",cover/all*100)
  local mean=0 for x=0,2 do for z=0,2 do if x~=1 or z~=1 then local q={X=lo.X+(hi.X-lo.X)*x/2,Z=lo.Z+(hi.Z-lo.Z)*z/2} local near=1e9 for p in seen do near=math.min(near,fl(p.Position,q)) end mean+=near/8 end end end add("rim",mean)
  local fd=0 for _,l in {a,b} do for _,p in l do local near=1e9 for _,f in fin do near=math.min(near,fl(p.Position,f.Position)) end fd+=near/(#a+#b) end end add("toExit",fd)
  -- play: greedy, everybody to the nearest open one that is still needed
  for _,pace in {19,13} do
   local at,t,walk={}, {},{} for i=1,n do at[i]=people[i].root.Position t[i]=0 walk[i]=0 end
   local open={} for k,l in {a,b} do for _,p in l do open[p]=k end end local need={c[1]-1,c[2]-1} local last
   while need[1]+need[2]>0 do local w=1 for i=2,n do if t[i]<t[w] then w=i end end
     local best,bd for p,k in open do if need[k]>0 then local d=fl(at[w],p.Position) if not bd or d<bd then best,bd=p,d end end end
     need[open[best]]-=1 open[best]=nil local d=bd*1.2+(best.carry or 0)*1.2 walk[w]+=d t[w]+=d/pace+28*LONG[n] at[w]=best.Position last=best end
   local T,W=0,0 for i=1,n do T=math.max(T,t[i]) W+=walk[i]/n end
   local e=1e9 for _,f in fin do for i=1,n do e=math.min(e,fl(at[i],f.Position)*1.2) end end
   if pace==19 then add("walk",W) add("lastToExit",e) end
   add("T"..pace,(T+e/pace+45+5*(n-1)+10)/60)
  end
 end
 S.ms=(os.clock()-t0)/rounds*1000 S.sets=ns S.bad=bad S.limit=LIMIT[n]
 local mx,dead=0,0 for _,l in lists do for _,p in l do mx=math.max(mx,(used[p.Name] or 0)/rounds) if not used[p.Name] then dead+=1 end end end S.max=mx*100 S.never=dead
 return S end

for _,id in ONLY do for _,n in {2,4,7} do for _,w in OLD and {"old","new"} or {"new"} do local S=run(id,n,w,ROUNDS)
print(string.format("%-8s %d %s | %3.0f | %.1f of %d | %2.0f %% | %3.0f | %3.0f %.2f | %3.0f %3.0f | %4.0f | %.1f %.1f of %.1f | %d %d | %d",id,n,w,S.rim,S.edges,S.outer,S.cover,S.same,S.near,S.under140,S.toExit,S.lastToExit,S.walk,S.T19,S.T13,S.limit,S.sets,S.never,S.bad)) end end end
