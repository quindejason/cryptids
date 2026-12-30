import numpy as np,numba as nb,sys
from numba import njit,prange
N=540;M=270
S=19.5;J=13.5;V=16.7;W=.85;SPR=8.;DT=.1;CAM=10.8
@njit(cache=True)
def los1(sg,ax,az,ay,bx,bz,by,t0):
    # sg[0]: top of what blocks the view, sg[1]: ground. The line starts at the camera; what lies behind the monster does not count
    d=((bx-ax)**2+(bz-az)**2)**.5; n=int(d/.7)+1
    for k in range(int(t0*n)+2,n-1):
        t=k/n; i=int(ax+(bx-ax)*t); j=int(az+(bz-az)*t)
        if 0<=i<540 and 0<=j<540:
            y=ay+(by-ay)*t
            if sg[0,i,j]>y or sg[1,i,j]>y: return False
    return True
@njit(cache=True)
def sees(sg,ax,az,bx,bz):
    dx,dz=bx-ax,bz-az; d=(dx*dx+dz*dz)**.5
    if d>108: return False
    if d<3: return True
    i=min(max(int(ax),0),539);j=min(max(int(az),0),539);p=min(max(int(bx),0),539);q=min(max(int(bz),0),539)
    cx,cz=ax-dx/d*15.,az-dz/d*15.; cy=sg[1,i,j]+CAM; g=sg[1,p,q]; t0=15./(15.+d)
    px,pz=-dz/d*1.1,dx/d*1.1
    return los1(sg,cx,cz,cy,bx,bz,g+4.7,t0) or los1(sg,cx,cz,cy,bx+px,bz+pz,g+3.6,t0) or los1(sg,cx,cz,cy,bx-px,bz-pz,g+3.6,t0)
@njit(cache=True)
def field(cost,si,sj,ti,tj,lim,out,stamp,par):
    # bucket dijkstra on 270 grid; cost = seconds-ish per stud (inf<=0 blocked). fills out; stops when target popped
    B=0.05; nbk=int(lim/B)+8
    heads=np.full(nbk,-1,np.int32); nx=[0];node=[0]; nx.clear(); node.clear()
    out[:]=1e9; out[si,sj]=0; par[:]=-1
    nx.append(-1);node.append(si*270+sj);heads[0]=0
    b=0
    while b<nbk:
        h=heads[b]
        if h<0: b+=1; continue
        heads[b]=nx[h]; c=node[h]; i=c//270;j=c%270; d=out[i,j]
        if int(d/B)<b: continue
        if i==ti and j==tj: return True
        for di in range(-1,2):
            for dj in range(-1,2):
                if di==0 and dj==0: continue
                a=i+di;e=j+dj
                if a<4 or e<4 or a>265 or e>265 or cost[a,e]<=0: continue
                if di and dj and (cost[a,j]<=0 or cost[i,e]<=0): continue
                q=d+(cost[a,e]+cost[i,j])*(1.4142 if di and dj else 1.)
                if q<out[a,e]-1e-6 and q<lim:
                    out[a,e]=q; par[a,e]=c
                    k=int(q/B); nx.append(heads[k]);node.append(a*270+e);heads[k]=len(node)-1
    return False
@njit(cache=True)
def clear(mcost,ax,az,bx,bz):
    d=((bx-ax)**2+(bz-az)**2)**.5;n=int(d/1.)+1
    for k in range(1,n):
        t=k/n;i=int((ax+(bx-ax)*t)/2);j=int((az+(bz-az)*t)/2)
        if mcost[i,j]<=0: return False
    return True
@njit(cache=True)
def chase(sight,mcost,water,vau,px,pz,np_,mx,mz,spr,mode,T=14.):
    # survivor walks polyline; returns (time first unseen for 2.5 s or -1, caught time or -1)
    out=np.empty((270,270),np.float32);par=np.empty((270,270),np.int32)
    k=1;x,z=px[0],pz[0];t=0.;un=0.;st=spr
    wx=np.empty(64);wz=np.empty(64);wn=0;wk=0;re=0.
    lx,lz=x,z;first=0.;total=0.
    while t<T:
        # survivor
        sp=S if st>0 else J
        if water[int(x/2),int(z/2)]: sp*=W
        if vau[int(x/2),int(z/2)]: sp*=.9 if st>0 else .45
        st-=DT; step=sp*DT
        while step>0 and k<np_:
            dx,dz=px[k]-x,pz[k]-z;d=(dx*dx+dz*dz)**.5
            if d<=step: x,z=px[k],pz[k];k+=1;step-=d
            else: x+=dx/d*step;z+=dz/d*step;step=0
        s=sees(sight,mx,mz,x,z)
        if s: un=0;lx,lz=x,z
        else: un+=DT;total+=DT
        if un>=2.5: return t,-1.
        gx,gz=(x,z) if (mode==0 or s or un<.6) else (lx,lz)
        if mode==1 and not s and un<.6: lx,lz=x,z
        # monster
        re-=DT
        if clear(mcost,mx,mz,gx,gz): wx[0]=gx;wz[0]=gz;wn=1;wk=0;re=0
        elif re<=0 or wk>=wn:
            re=.4
            f=field(mcost,int(gx/2),int(gz/2),int(mx/2),int(mz/2),12.,out,0,par)
            if f:
                c=int(mx/2)*270+int(mz/2);wn=0;wk=0
                for q in range(24):
                    c=par[c//270,c%270]
                    if c<0:break
                    wx[wn]=(c//270)*2+1.;wz[wn]=(c%270)*2+1.;wn+=1
            else: wn=0;wk=0
        sp=V*(W if water[int(mx/2),int(mz/2)] else 1.);step=sp*DT
        while step>0 and wk<wn:
            dx,dz=wx[wk]-mx,wz[wk]-mz;d=(dx*dx+dz*dz)**.5
            if d<=step:mx,mz=wx[wk],wz[wk];wk+=1;step-=d
            else:mx+=dx/d*step;mz+=dz/d*step;step=0
        if (mx-x)**2+(mz-z)**2<36: return -1.,t
        t+=DT
    return -1.,-1.
@njit(parallel=True,cache=True)
def runall(sight,mcost,scost,water,vau,sx,sz,gap,spr,mode,K):
    n=len(sx); res=np.full((n,8,K,2),-2.,np.float32)
    for a in prange(n):
        out=np.empty((270,270),np.float32);par=np.empty((270,270),np.int32)
        x0,z0=sx[a],sz[a]
        # nominal costs in seconds per stud -> field cost halves
        field(scost,int(x0/2),int(z0/2),-1,-1,8.5,out,0,par)
        # targets: farthest-ish cells per angle
        tg=np.full(K,-1,np.int64);best=np.zeros(K)
        for i in range(270):
            for j in range(270):
                d=out[i,j]
                if d<8.4 and d>4.:
                    ang=np.arctan2(j*2+1-z0,i*2+1-x0); q=int((ang+np.pi)/(2*np.pi)*K)%K
                    if d>best[q]+1e-3: best[q]=d;tg[q]=i*270+j
        P=np.empty((K,300));Q=np.empty((K,300));L=np.zeros(K,np.int64)
        for q in range(K):
            if tg[q]<0: continue
            tmp=np.empty(300,np.int64);m=0;c=tg[q]
            while c>=0 and m<299: tmp[m]=c;m+=1;c=par[c//270,c%270]
            P[q,0]=x0;Q[q,0]=z0
            for r in range(1,m): P[q,r]=(tmp[m-1-r]//270)*2+1.;Q[q,r]=(tmp[m-1-r]%270)*2+1.
            L[q]=m
        for d in range(8):
            th=d*np.pi/4; mx=x0+np.cos(th)*gap;mz=z0+np.sin(th)*gap
            if not(10<mx<530 and 10<mz<530) or mcost[int(mx/2),int(mz/2)]<=0 or not sees(sight,mx,mz,x0,z0): continue
            for q in range(K):
                if L[q]<8: continue
                ang=(q+.5)/K*2*np.pi-np.pi
                if np.cos(ang-th)>.25: continue  # not toward him
                r=chase(sight,mcost,water,vau,P[q],Q[q],L[q],mx,mz,spr,mode)
                res[a,d,q,0]=r[0];res[a,d,q,1]=r[1]
    return res
def dil(m,r):
    o=m.copy();k=int(np.ceil(r))
    for i in range(-k,k+1):
        for j in range(-k,k+1):
            if i*i+j*j<=r*r+.01: o|=np.roll(np.roll(m,i,0),j,1)
    return o
def half(m): return m.reshape(M,2,M,2).any((1,3))
def grids(f):
    d=np.load(f); wt=d['depth']>.7
    water=d['depth'].reshape(M,2,M,2).mean((1,3))>.7
    edge=np.zeros((N,N),bool);edge[:10]=edge[-10:]=edge[:,:10]=edge[:,-10:]=1
    mb=half(dil(d['mon']|edge,1.0)); sb=half(dil(d['blk']|edge,.8)); v=half(d['vau'])
    base=.5*2 # each step cost = (ca+cb)*len(1 cell=2 studs) /... seconds
    mc=np.where(mb,-1,1/(V*np.where(water,W,1))).astype(np.float32)
    sc=np.where(sb,-1,1/(S*np.where(water,W,1)*np.where(v,.75,1))).astype(np.float32)
    return np.stack([d['top'],d['gr']]).astype(np.float32),mc,sc,water,v
def starts(sc,n,seed=5,f='ras.npz'):
    d=np.load(f)
    # reachable from plaza
    out=np.empty((270,270),np.float32);par=np.empty((270,270),np.int32)
    field(sc,(5000+0)//1*0+int((10007-9730)/2),int((0+270+14)/2),-1,-1,60.,out,0,par)
    ok=(out<1e8)
    land=ok&(d['depth'].reshape(M,2,M,2).mean((1,3))<.7)
    r=np.random.default_rng(seed); L=np.argwhere(land);Wt=np.argwhere(ok&~land)
    # nobody runs far out: water only within 40 studs of land
    from_land=land.copy()
    for _ in range(3): from_land=dil(from_land,6)
    Wt=np.argwhere(ok&~land&from_land)
    a=L[r.choice(len(L),int(n*.75),False)];b=Wt[r.choice(len(Wt),n-int(n*.75),False)]
    p=np.concatenate([a,b])*2+1.
    return p[:,0].astype(float),p[:,1].astype(float)
def report(res,name):
    ok=res[...,0]>-1.5; esc=(res[...,0]>=0)&ok; cau=(res[...,1]>=0)&ok
    sit=ok.any(2); n=sit.sum()
    best=esc.any(2)[sit].mean()*100
    avg=(esc.sum(2)[sit]/ok.sum(2)[sit]).mean()*100
    c=(cau.sum(2)[sit]/ok.sum(2)[sit]).mean()*100
    t=np.where(esc,res[...,0],99).min(2)[sit]; 
    print(f"{name}: situations {n}; a way out exists {best:.0f}%; random way works {avg:.0f}%; caught on random way {c:.0f}%; median fastest loss {np.median(t[t<99])-0:.1f}s")
    return esc,ok
if __name__=='__main__':
    f=sys.argv[1] if len(sys.argv)>1 else 'ras.npz'
    si,mc,sc,wa,v=grids(f); sx,sz=starts(sc,240)
    for gap,spr,mode in((35,8,0),(35,8,1),(20,8,0),(35,4,0)):
        res=runall(si,mc,sc,wa,v.astype(np.bool_),sx,sz,float(gap),float(spr),mode,16)
        e,o=report(res,f"gap {gap} sprint {spr}s {'knows' if mode==0 else 'last seen'}")
