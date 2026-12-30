import sys,pickle,numpy as np
from sim import *
def stamp(d,p,H):
    k,x,z,yaw,L,D=p; cx,cz=x+270,z+270; yaw=np.radians(yaw)
    l,w=(L,1.2) if k=='row' else (L-2,max(D-2,1.))
    u=np.arange(-l/2,l/2+.1,.5);v=np.arange(-w/2,w/2+.1,.5);U,V_=np.meshgrid(u,v,indexing='ij')
    I=(cx+U*np.cos(yaw)+V_*np.sin(yaw)).astype(int).clip(0,539);J=(cz-U*np.sin(yaw)+V_*np.cos(yaw)).astype(int).clip(0,539)
    if k=='row': d['mon'][I,J]=True;d['vau'][I,J]=True;return
    d['top'][I,J]=np.maximum(d['top'][I,J],d['gr'][I,J]+H[k])
    if k=='logs': d['mon'][I,J]=True;d['blk'][I,J]=True;d['vau'][I,J]=False
def run(f,name):
    si,mc,sc,wa,v=grids(f)
    sx,sz=starts(sc,200,9,f); report(runall(si,mc,sc,wa,v.astype(np.bool_),sx,sz,35.,8.,0,16),name)
    a,b=starts(sc,3000,21,f); w=np.minimum(np.hypot(a-150,b-248),np.hypot(a-400,b-244)); k=np.where(w<75)[0][:100]
    report(runall(si,mc,sc,wa,v.astype(np.bool_),a[k],b[k],35.,8.,0,16),'   near last tasks')
# the live map first, then the plan without what found no room
run('live3.npz','today')
P=pickle.load(open('plan.pkl','rb'))
out=[(-85,36),(-38,-44),(53,51),(-32,36),(61,-13),(105,43),(-3,53),(-148,14),(-46,-63),(-20,-78)]
Q=[p for p in P if not any(abs(p[1]-a)<1.6 and abs(p[2]-b)<1.6 for a,b in out)]
print(len(P),len(Q))
d=dict(np.load('bare3.npz'))
for p in Q: stamp(d,p,dict(logs=9,reeds=9.2,maize=9.4,cloth=7.8))
np.savez('t4.npz',**d); run('t4.npz','as it stands in the copy')
