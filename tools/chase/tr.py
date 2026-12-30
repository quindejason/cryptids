from sim import *
@njit(cache=True)
def trace(sight,mcost,water,vau,px,pz,np_,mx,mz,spr,mode,buf,T=14.):
    nb_=0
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
        if int(t/DT)%3==0 and nb_<48:
            buf[nb_,0]=mx;buf[nb_,1]=mz;buf[nb_,2]=x;buf[nb_,3]=z;buf[nb_,4]=1. if s else 0.;nb_+=1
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
def runtr(sight,mcost,scost,water,vau,sx,sz,gap,spr,mode,K,B):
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
                r=trace(sight,mcost,water,vau,P[q],Q[q],L[q],mx,mz,spr,mode,B[a,d,q])
                res[a,d,q,0]=r[0];res[a,d,q,1]=r[1]
    return res
