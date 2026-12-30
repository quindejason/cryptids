import sys
SRC,OUT,SKIP=sys.argv[1],sys.argv[2],len(sys.argv)>3
import numpy as np,pickle
from PIL import Image,ImageDraw
g=np.load('ground.npz'); top,wat=g['top'],g['wat']
R=1.0; N=540  # 1 stud cells, x 9730..10270, z -270..270
X0,Z0=9730,-270
xs=X0+np.arange(N)+.5; zs=Z0+np.arange(N)+.5
def bil(a):
    a=np.where(np.isnan(a),-12,a)
    u=(xs-9680)/4-.5; v=(zs+320)/4-.5
    i=np.floor(u).astype(int); j=np.floor(v).astype(int); fu=(u-i)[:,None]; fv=(v-j)[None,:]
    return a[np.ix_(i,j)]*(1-fu)*(1-fv)+a[np.ix_(i+1,j)]*fu*(1-fv)+a[np.ix_(i,j+1)]*(1-fu)*fv+a[np.ix_(i+1,j+1)]*fu*fv
gr=bil(top); w=np.where(np.isnan(wat),-99,wat); wz=np.repeat(np.repeat(w,4,0),4,1)[50:590,50:590]
depth=np.where(wz>-50,-2.92-gr,0).clip(0)
rows=pickle.load(open(SRC,'rb'))

FL=('Floor','DanceFloor','Barge','Jetty','Footbridge','Stage','CargoBoat')
dense=("MaizeRow","CornRow","Thicket","Sapling")

opq=np.full((N,N),-99.) # top of sight blocking, contiguous from ground
low=np.zeros((N,N),np.uint8) # 1 vault, 2 wall for survivors
solidtop=np.full((N,N),-99.)
def cover(c,s):
    Rm=np.array(c[3:]).reshape(3,3); h=np.array(s)/2
    ext=np.abs(Rm)@h
    i0=max(int(c[0]-ext[0]-X0),0); i1=min(int(c[0]+ext[0]-X0)+1,N); j0=max(int(c[2]-ext[2]-Z0),0); j1=min(int(c[2]+ext[2]-Z0)+1,N)
    if i0>=i1 or j0>=j1: return None
    x=xs[i0:i1][:,None]-c[0]; z=zs[j0:j1][None,:]-c[2]
    # vertical extent of box at this column: slab clip
    lo=np.full((i1-i0,j1-j0),-1e9); hi=-lo
    for k in range(3):
        a=Rm[0,k]*x+Rm[2,k]*z; b=Rm[1,k]
        if abs(b)<1e-4: bad=np.abs(a)>h[k]+.3; lo=np.where(bad,1e9,lo)
        else:
            p=(-h[k]-a)/b;q=(h[k]-a)/b; lo=np.maximum(lo,np.minimum(p,q)); hi=np.minimum(hi,np.maximum(p,q))
    m=lo<hi
    return (slice(i0,i1),slice(j0,j1)),m,lo+c[1],hi+c[1]
for path,cls,c,s,cc,tr in rows:
    n=path.split('/')[-1]
    if n in FL or (n=='Solid' and s[1]<2.5 and min(s[0],s[2])>7) or (cc and min(s[0],s[2])>9 and s[1]<3):
        r=cover(c,s)
        if r:
            sl,m,lo,hi=r; ok=m&(hi<gr[sl]+4.6)&(hi>gr[sl]); gr[sl]=np.where(ok,hi,gr[sl]); depth[sl]=np.where(ok,0,depth[sl])
blk=np.zeros((N,N),bool); vau=np.zeros((N,N),bool); mon=np.zeros((N,N),bool); sight=np.zeros((N,N),bool); topv=np.full((N,N),-99.)
for path,cls,c,s,cc,tr in rows:
    n=path.split('/')[-1]
    if (SKIP and 'SightBreaks' in path) or path.startswith('Border') or n in('Deep',): continue
    lf=n in dense
    if not cc and not lf: continue
    if n in('Moriche','MoricheB','PalmA','PalmB','Banana','Mango','RainTree','Ceiba') and cls=='MeshPart' and max(s[0],s[2])>7: 
        s=[1.6,s[1],1.6]
    if lf: s=[s[0]*.74,s[1],s[2]*.74]
    r=cover(c,s)
    if not r: continue
    sl,m,lo,hi=r; G=gr[sl]
    # sight: covers band 3..5.5 above ground
    if tr<.99 or cc:
        sight[sl]|=m&(lo<G+3.2)&(hi>G+5.6)
        ok=m&(lo<G+3.2)&(hi>G+3); topv[sl]=np.where(ok,np.maximum(topv[sl],hi),topv[sl])
    if cc:
        hb=m&(lo<G+4.5)&(hi>G+1.5)
        low_=hb&(hi<G+5.7)
        mon[sl]|=hb|(m&(lo<G+6.3)&(hi>G+1.5))
        vau[sl]|=low_; blk[sl]|=hb&~low_
vau&=~blk
np.savez(OUT,blk=blk,vau=vau,mon=mon,sight=sight,top=topv,gr=gr,depth=depth)
im=np.zeros((N,N,3),np.uint8); im[:]=(150,140,110)
im[depth>.7]=(90,130,170); im[depth>2.9]=(40,70,130); im[depth>4.6]=(10,20,60)
im[vau]=(230,160,40); im[blk]=(60,40,30); im[sight&~blk]=(40,120,40); im[sight&blk]=(0,0,0)
Image.fromarray(im.transpose(1,0,2)).resize((1080,1080),0).save(OUT+'.png')
print((depth>.7).mean(),(depth>2.9).mean())
