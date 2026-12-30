import numpy as np,pickle,sys
from collections import deque
from PIL import Image,ImageDraw
rows=pickle.load(open(sys.argv[2] if len(sys.argv)>2 else 'help.pkl','rb')); q=.2
H=['Midwife','Baker','Widow','Harpist','RadioShop','RanchHand','Ranch','School','Chapel','FieldHouse','Ferryman','FisherHut','CheeseHouse','Vault','Caney']
def run(h,draw=True):
    R0=[r for r in rows if r[0].startswith('Scenery/'+h+'/') ]
    fl=[r for r in R0 if r[0].endswith('/Floor')]
    f=max(fl,key=lambda r:r[3][0]*r[3][2]); c=f[2];Rm=np.abs(np.array(c[3:]).reshape(3,3)); e=Rm@(np.array(f[3])/2); top=c[1]+e[1]
    x0,z0=c[0]-e[0]-7,c[2]-e[2]-7; nx,nz=int((2*e[0]+14)/q),int((2*e[2]+14)/q)
    own=np.zeros((nx,nz),np.int32); names=['']; free=np.ones((nx,nz),bool); vis=np.zeros((nx,nz),bool)
    X,Z=np.meshgrid(x0+(np.arange(nx)+.5)*q,z0+(np.arange(nz)+.5)*q,indexing='ij')
    for path,cls,cf,s,cc,tr in rows:
        if abs(cf[0]-c[0])>e[0]+25 or abs(cf[2]-c[2])>e[2]+25: continue
        n=path.split('/')
        if n[-1] in('Roof',) or path.startswith('Border'): continue
        R=np.array(cf[3:]).reshape(3,3);h2=np.array(s)/2
        ey=(np.abs(R)@h2)[1]
        if not cc: continue
        x=X-cf[0];z=Z-cf[2]; lo=np.full(x.shape,-1e9);hi=-lo
        for k in range(3):
            a=R[0,k]*x+R[2,k]*z;b=R[1,k]
            if abs(b)<1e-3: lo=np.where(np.abs(a)>h2[k],1e9,lo)
            else: p=(-h2[k]-a)/b;r_=(h2[k]-a)/b; lo=np.maximum(lo,np.minimum(p,r_));hi=np.minimum(hi,np.maximum(p,r_))
        m=(lo<hi)&(lo+cf[1]<top+6.3)&(hi+cf[1]>top+1.5)
        if m.any(): names.append(f"{'/'.join(n[:3])} [{cf[0]-10000:.1f},{cf[1]-top:.1f},{cf[2]:.1f}] {tuple(round(v,1) for v in s)}"); own[m]=len(names)-1; free&=~m
    # distance to nearest obstacle (brute EDT)
    from math import inf
    D=np.full((nx,nz),99.)
    pts=np.argwhere(~free)
    near=np.zeros((nx,nz),np.int32)
    for i in range(nx):
        p=pts[np.abs(pts[:,0]-i)<14]
        for j in range(nz):
            if free[i,j]:
                pp=p[np.abs(p[:,1]-j)<14]
                if len(pp):
                    d=((pp-[i,j])**2).sum(1);k=d.argmin();D[i,j]=d[k]**.5*q;near[i,j]=own[tuple(pp[k])]
            else: D[i,j]=0
    # widest-path from outside corner: union by descending clearance
    order=np.argsort(-D,axis=None); par=-np.ones(nx*nz,int); size=np.zeros(nx*nz,int); merges=[]
    def find(a):
        while par[a]!=a: par[a]=par[par[a]];a=par[a]
        return a
    for o in order:
        i,j=divmod(int(o),nz)
        if D[i,j]<.35: break
        par[o]=o;size[o]=1
        for a,b in((1,0),(-1,0),(0,1),(0,-1)):
            u,v=i+a,j+b
            if 0<=u<nx and 0<=v<nz and par[u*nz+v]>=0:
                r1,r2=find(o),find(u*nz+v)
                if r1!=r2:
                    s1,s2=size[r1],size[r2]
                    if min(s1,s2)*q*q>5 and D[i,j]*2<3.4: merges.append((D[i,j]*2,x0+i*q-10000,z0+j*q,min(s1,s2)*q*q,i,j))
                    if s1<s2:r1,r2=r2,r1
                    par[r2]=r1;size[r1]+=size[r2]
    print('##',h,'floor',round(top,2),'size',[round(2*v,1) for v in e])
    im=np.zeros((nx,nz,3),np.uint8);im[:]=(200,200,190);im[(D<1.1)]=(230,170,110);im[(D<1.0)]=(230,120,100);im[~free]=(50,50,50)
    I=Image.fromarray(im.transpose(1,0,2)).resize((nx*4,nz*4),0);dr=ImageDraw.Draw(I)
    for w,x,z,ar,i,j in sorted(merges):
        a=near[i,j]; # the two sides
        pp=pts[(np.abs(pts-[i,j])<=int(w/2/q)+3).all(1)]; ns={own[tuple(p)] for p in pp}
        print(f"  gap {w:.1f} at {x:.1f},{z:.1f} to {ar:.0f} sq: "+' | '.join(names[k] for k in list(ns)[:4]))
        dr.ellipse([i*4-6,j*4-6,i*4+6,j*4+6],outline=(255,0,255),width=3); dr.text((i*4+8,j*4),f'{w:.1f}',fill=(200,0,200))
    I.save((sys.argv[3] if len(sys.argv)>3 else 'h_')+h+'.png')
for h in (sys.argv[1].split(',') if len(sys.argv)>1 and sys.argv[1] else H): run(h)
