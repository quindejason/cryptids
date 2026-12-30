# Game/Shop without Studio: a purchase signal alone gives nothing, a real purchase counts at once, and Roblox isn't asked too often
import os,subprocess,sys,tempfile
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src=open(ROOT+'/scripts/ServerScriptService/Game/Shop.luau').read()
pre='''
local clock=0
local os={clock=function() return clock end}
local asks,truth,fail=0,false,false
local sig={}
local function ev() local l={} return {Connect=function(_,f) table.insert(l,f) end,fire=function(...) for _,f in l do f(...) end end} end
local MP={UserOwnsGamePassAsync=function() asks+=1 if fail then error("x") end return truth end,PromptGamePassPurchaseFinished=ev()}
local PL={PlayerAdded=ev(),PlayerRemoving=ev(),GetPlayers=function() return {} end}
local PO={GetPolicyInfoForPlayerAsync=function() return {ArePaidRandomItemsRestricted=false} end}
local game={GetService=function(_,n) return ({MarketplaceService=MP,Players=PL,PolicyService=PO})[n] end}
local task={spawn=function(f,...) f(...) end,wait=function() end}
local script={Parent={Save=1}}
local function require() return {} end
local Enum={ProductPurchaseDecision={}}
local Shop=(function()
'''
post='''
end)()
Shop.start()
local p={Parent=1,UserId=1}
PL.PlayerAdded.fire(p)
assert(not Shop.owns(p,7)); assert(asks==1)
for i=1,29 do clock+=1 Shop.owns(p,7) end assert(asks==1)
-- faked signal: nothing owned
MP.PromptGamePassPurchaseFinished.fire(p,7,true)
assert(not Shop.owns(p,7),"a fake signal gave the pass"); assert(asks==2)
-- real purchase
clock+=4 truth=true MP.PromptGamePassPurchaseFinished.fire(p,7,true)
assert(Shop.owns(p,7)); local n=asks
for i=1,200 do clock+=1 assert(Shop.owns(p,7)) end assert(asks==n)
-- never asked before, bought, Roblox answers late
truth=false MP.PromptGamePassPurchaseFinished.fire(p,8,true) assert(not Shop.owns(p,8)) clock+=4 truth=true assert(Shop.owns(p,8))
-- error: retried in 5 s
fail=true truth=true assert(not Shop.owns(p,9)) n=asks clock+=6 fail=false assert(Shop.owns(p,9))
-- many faked signals in a row: Roblox is asked once, also while it does not answer
asks=0 fail=false truth=false clock+=100 for i=1,500 do MP.PromptGamePassPurchaseFinished.fire(p,11,true) Shop.owns(p,11) end assert(asks==1)
asks=0 fail=true clock+=4 MP.PromptGamePassPurchaseFinished.fire(p,11,true) for i=1,10 do Shop.owns(p,11) end assert(asks==1)
print("shop ok")
'''
out=os.path.join(tempfile.mkdtemp(),'s.luau')
open(out,'w').write(pre+src+post)
sys.exit(subprocess.call(['luau',out]))
