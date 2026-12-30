import numpy as np,pickle,sys,re,time
from tr import *
from numba import njit,prange
seed=int(sys.argv[1]); NT=int(sys.argv[2]); NR=int(sys.argv[3]); rng=np.random.default_rng(seed)
d=dict(np.load('ras0.npz')); rows=pickle.load(open('help.pkl','rb'))
X0,Z0=9730,-270
leafy="Fern Grass Bush Leaf Leaves Moss Weed Flower Twig Tuft Stalk Stick Stones Drift Reeds Brush Scrub Bora Puddle Limb".split()
occ=np.zeros((N,N),bool); hard=np.zeros((N,N),bool)
EX={'Exit','Gate','GateAt','BellSpot','Tune','Bar','Bell','SchoolBell'}; WK={'Grave','GraveAt','Door','Doorstep','Chime','Altar'}
keep=[]
for path,cls,c,s,cc,tr in rows:
    if 'SightBreaks' in path or path.startswith('Border'): continue
    q=path.split('/'); n=q[-1]
    if q[0]=='Props':
        nm=re.match(r'([A-Za-z]+)\d*$',q[1]).group(1)
        if len(q)==2:
            r=(15,10) if nm in('Tune','Bell','SchoolBell') else (28,20) if nm in EX else (10,8) if nm in WK else (8,6) if nm in('Hide','Box') else (7,5)
            if nm in('Topple','Roost','Niche'): r=(3,3)
            keep.append((c[0]-X0,c[2]-Z0)+r)
    if q[0]=='Points':
        r=(11,8) if 'Spawn' in path else (10,6) if 'Mouth' in path else (2.5,2)
        keep.append((c[0]-X0,c[2]-Z0)+r); continue
    if q[0]=='Cutscene': keep.append((c[0]-X0,c[2]-Z0,6,4)); continue
    if any(l in n for l in leafy) or n in('Deep','Smoke','Garland','Wire','Bulb'): continue
    if not cc and max(s)<1.5: continue
    R=np.array(c[3:]).reshape(3,3); e=np.abs(R)@(np.array(s)/2)
    i,j=int(c[0]-X0),int(c[2]-Z0)
    if not(0<=i<N and 0<=j<N): continue
    g=d['gr'][i,j]; bot=c[1]-e[1]; topy=c[1]+e[1]
    if bot>g+6 and n not in('Wire','Garland'): continue
    if topy<g+.5 : continue
    if e[0]>14 or e[2]>14:
        if not cc: continue
    if n in('Moriche','MoricheB','PalmA','PalmB','Banana','Mango','RainTree','Ceiba','Wire','Garland'):
        if n in('Wire','Garland'): continue
        e=[1.2,0,1.2]
    a0,a1,b0,b1=int(max(c[0]-e[0]-X0,0)),int(c[0]+e[0]-X0)+1,int(max(c[2]-e[2]-Z0,0)),int(c[2]+e[2]-Z0)+1
    # rotated: only cells inside
    ii,jj=np.mgrid[a0:min(a1,N),b0:min(b1,N)]
    lx=(ii+.5+X0-c[0]);lz=(jj+.5+Z0-c[2])
    ins=np.ones(ii.shape,bool)
    ins=(np.abs(R[0,0]*lx+R[2,0]*lz)<abs(s[0])/2+.7)|(abs(R[1,0])>.5) if False else ins
    occ[ii[ins],jj[ins]]=True
occ|=d['mon']
film=[(-90,-24),(-44,-20,-4,-4),(-42,-24),(6,-108),(8,-112,16,-96),(8,-108,16,-96),(12,-150),(12,-112,16,-96),(16,-108,16,-96),(18,-96),(18,-90),(24,-72),(36,0)]
for f in film:
    for t in (0,.5,1) if len(f)==4 else (0,):
        x=f[0]+(f[2]-f[0])*t if len(f)==4 else f[0]; z=f[1]+(f[3]-f[1])*t if len(f)==4 else f[1]
        keep.append((x+270,z+270,6,4))
KP=np.array(keep)
# slope and shore: height raster; roads
gr=d['gr']; g=np.load('ground.npz'); mt=np.repeat(np.repeat(g['mt'],4,0),4,1)[50:590,50:590]
_,mc,sc,_,_=(None,)*5
x_=[];
def samp(kind,cx,cz,yaw):
    L,D=kind; u=np.arange(-L/2,L/2+.1,1.5);v=np.arange(-D/2,D/2+.1,1.5)
    U,Vv=np.meshgrid(u,v,indexing='ij'); return cx+U*np.cos(yaw)+Vv*np.sin(yaw), cz-U*np.sin(yaw)+Vv*np.cos(yaw)
f0=sys.argv[4] if len(sys.argv)>4 else 'w'
def valid(kind,cx,cz,yaw,which,occ,room):
    L,D=kind
    c,s=np.cos(yaw),np.sin(yaw); dx=KP[:,0]-cx;dz=KP[:,1]-cz
    a=np.abs(dx*c-dz*s)-L/2; b=np.abs(dx*s+dz*c)-D/2
    if (np.hypot(a.clip(0),b.clip(0))<KP[:,2+which]).any(): return False
    X,Z=samp((L+2*room[0],D+2*room[1]),cx,cz,yaw)
    if X.min()<16 or Z.min()<16 or X.max()>524 or Z.max()>524: return False
    I,J=X.astype(int),Z.astype(int)
    if occ[I,J].any(): return False
    X,Z=samp(kind,cx,cz,yaw);I,J=X.astype(int),Z.astype(int); h=gr[I,J]
    if h.max()-h.min()>(3. if which==0 else 2.6): return False
    if (mt[I,J]==30).mean()>.34: return False   # the paved square
    return True
@njit(parallel=True)
def score(cand,segs,need,runs,T):
    n=len(cand);out=np.zeros(n)
    for k in prange(n):
        cx,cz,L,D,yaw=cand[k];c=np.cos(yaw);s=np.sin(yaw);tot=0.
        for r in range(runs):
            if need[r]<=0: continue
            m=0
            for t in range(48):
                ax,az,bx,bz,see=segs[r,t]
                if see<.5: continue
                # box in local frame
                a0=(ax-cx)*c-(az-cz)*s;a1=(ax-cx)*s+(az-cz)*c;b0=(bx-cx)*c-(bz-cz)*s;b1=(bx-cx)*s+(bz-cz)*c
                lo,hi=0.,1.
                for (p,q,h) in ((a0,b0,L/2-1.5),(a1,b1,max(D/2,.4))):
                    dd=q-p
                    if abs(dd)<1e-6:
                        if abs(p)>h: lo=2.
                    else:
                        u=(-h-p)/dd;v=(h-p)/dd
                        lo=max(lo,min(u,v));hi=min(hi,max(u,v))
                if lo<hi: m+=1
            tot+=min(m*.3,need[r])
        out[k]=tot
    return out
def stamp(kind,cx,cz,yaw,tall,soft,opq):
    X,Z=samp((kind[0],kind[1]),cx,cz,yaw)
    L,D=opq;u=np.arange(-L/2,L/2+.1,.5);v=np.arange(-D/2,D/2+.1,.5);U,Vv=np.meshgrid(u,v,indexing='ij')
    I=(cx+U*np.cos(yaw)+Vv*np.sin(yaw)).astype(int);J=(cz-U*np.sin(yaw)+Vv*np.cos(yaw)).astype(int)
    if tall:
        d['sight'][I,J]=True
        if not soft: d['mon'][I,J]=True;d['blk'][I,J]=True;d['vau'][I,J]=False
    else: d['mon'][I,J]=True;d['vau'][I,J]=True
    occ[X.astype(int),Z.astype(int)]=True
def save(): np.savez(f'try{seed}.npz',**d)
save()
sx,sz=None,None
si,mc,sc,wa,v=grids(f'try{seed}.npz'); sx,sz=starts(sc,150,77,f'try{seed}.npz')
def nearexit(n,sd):
    a,b=starts(sc,3000,sd,f'try{seed}.npz'); w=np.minimum(np.hypot(a-150,b-248),np.hypot(a-400,b-244)); k=np.where(w<75)[0][:n]; return a[k],b[k]
ax,az=nearexit(50,3); sx=np.concatenate([sx,ax]);sz=np.concatenate([sz,az])
near=np.zeros((N,N),bool)
land=d['depth']<.7
q=land.copy()
for _ in range(3): q|=dil(q,6)
ntruck=nlaun=0;placed=[];tall=[];K=16
t0=time.time()
SOL=(26,12);SO=(24,10);SFT=(26,14);SFO=(24,12)
while len(tall)<NT:
    B=np.zeros((len(sx),8,K,48,5),np.float32)
    save(); si,mc,sc,wa,v=grids(f'try{seed}.npz')
    res=runtr(si,mc,sc,wa,v.astype(np.bool_),sx,sz,35.,8.,0,K,B)
    if len(tall)%16==0: report(res,f'{len(tall)} tall')
    fail=(res[...,0]>-1.5)&(res[...,0]<0); segs=B[fail]
    if len(segs)>5000: segs=segs[rng.choice(len(segs),5000,False)]
    need=np.full(len(segs),2.4)
    cand=[]
    for _ in range(16000):
        x,z=rng.uniform(24,516,2)
        if not q[int(x),int(z)]: continue
        if tall and min((x-a)**2+(z-b)**2 for a,b in tall)<(30 if d['depth'][int(x),int(z)]>.7 else 25)**2: continue
        yaw=rng.uniform(0,np.pi); wet=d['depth'][int(x),int(z)]>.7
        if wet: opts=[(SFT,5.4)]
        else: opts=[(SOL,5.),((20,12),5.),((20,7),5.),((17,8.5),4.8),((17,2.01),3.)]
        kind,rm=opts[rng.integers(len(opts))]
        if kind[1]==7 and ntruck>=2 or kind[1]==2.01 and nlaun>=7 : continue
        if valid(kind,x,z,yaw,0,occ,(rm,rm)): cand.append((x,z,kind[0],kind[1],yaw))
    if not cand: break
    cand=np.array(cand); got=0
    while got<8 and len(tall)<NT and len(cand):
        sc_=score(np.column_stack([cand[:,:2],cand[:,2]-2,cand[:,3]-2,cand[:,4]]),segs,need,len(segs),0)
        k=int(sc_.argmax())
        if sc_[k]<3: break
        x,z,L,D,yaw=cand[k]; wet=d['depth'][int(x),int(z)]>.7
        # logs for one in three in the water, for most on land
        solid=(rng.random()<.35) if wet else D in(12,7,8.5) and L!=20 or D==7
        ntruck+=D==7;nlaun+=D==2.01
        stamp((L,D),x,z,yaw,True,not solid,(L-2,max(D-2,1.)))
        tall.append((x,z)); placed.append(('logs' if solid else 'reeds' if wet else 'truck' if D==7 else 'cloth' if D==2.01 else 'maize',x-270,z-270,np.degrees(yaw),L,D)); got+=1
        # used
        c,s=np.cos(yaw),np.sin(yaw)
        for r in range(len(segs)):
            pass
        one=cand[k:k+1]
        need=need-cut(one,segs) if False else need
        # approximate the credit
        S_=segs; mid=(S_[:,:,0:2]+S_[:,:,2:4])/2
        dd=np.hypot(S_[:,:,2]-x,S_[:,:,3]-z).min(1); need=np.where(dd<26,need-1.6,need).clip(0)
        cand=cand[np.hypot(cand[:,0]-x,cand[:,1]-z)>(31 if wet else 27)]
        if D==7: cand=cand[cand[:,3]!=7]
    if not got: break
# rows: in front of tall things, and by themselves
low=[]
order=list(rng.permutation(len(tall)))
for k in order*2:
    if len(low)>=NR: break
    p=placed[k]; x,z=tall[k]; yaw=np.radians(p[3])
    for _ in range(24):
        a=rng.choice([1,-1]); dist=p[5]/2+rng.uniform(9,16); off=rng.uniform(-8,8)
        cx=x+np.sin(yaw)*dist*a+np.cos(yaw)*off; cz=z+np.cos(yaw)*dist*a-np.sin(yaw)*off
        if low and min((cx-a_)**2+(cz-b_)**2 for a_,b_ in low)<30**2: continue
        y2=yaw+rng.uniform(-.3,.3)
        if valid((24,2),cx,cz,y2,1,occ,(5.4,4.6)):
            stamp((24,2),cx,cz,y2,False,False,(24,1.2)); low.append((cx,cz)); placed.append(('row',cx-270,cz-270,np.degrees(y2),24,2)); break
save(); pickle.dump(placed,open(f'try{seed}.pkl','wb'))
si,mc,sc,wa,v=grids(f'try{seed}.npz')
for sd in(9,):
    sx,sz=starts(sc,240,sd,f'try{seed}.npz'); res=runall(si,mc,sc,wa,v.astype(np.bool_),sx,sz,35.,8.,0,16); report(res,f'FINAL seed {seed}: {len(tall)} tall {len(low)} rows')
sx,sz=nearexit(140,21); res=runall(si,mc,sc,wa,v.astype(np.bool_),sx,sz,35.,8.,0,16); report(res,f'   near the last tasks');from collections import Counter;print(Counter(p[0] for p in placed));print('time',time.time()-t0)
