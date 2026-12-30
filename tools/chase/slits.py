import pickle,sys,numpy as np
from scipy import ndimage as nd
# gaps that look runnable and are not: python3 slits.py parts.pkl [cover.pkl]   (narrower than 3.4, wider than 0.9)
R=.25; X0=-270; n=int(540/R)
rows=[r for r in pickle.load(open(sys.argv[1],'rb')) if 'SightBreaks' not in r[0]]
if len(sys.argv)>3: rows+=pickle.load(open(sys.argv[3],'rb'))
gr=np.load('ras0.npz')['gr']
occ=np.zeros((n,n),bool); own=np.zeros((n,n),np.int32); names=['']
floors=np.full((n,n),-99.)
def cells(c,s):
    M=np.array(c[3:]).reshape(3,3); e=np.abs(M)@(np.array(s)/2); x,z=c[0]-1e4,c[2]
    a0,a1=max(int((x-e[0]-X0)/R),0),min(int((x+e[0]-X0)/R)+2,n); b0,b1=max(int((z-e[2]-X0)/R),0),min(int((z+e[2]-X0)/R)+2,n)
    if a1<=a0 or b1<=b0: return None
    i,j=np.mgrid[a0:a1,b0:b1]; dx=(i+.5)*R+X0-x; dz=(j+.5)*R+X0-z
    if abs(M[1,1])>.97:
        lx=M[0,0]*dx+M[2,0]*dz; lz=M[0,2]*dx+M[2,2]*dz
        k=(abs(lx)<=s[0]/2+.05)&(abs(lz)<=s[2]/2+.05)
    else: k=np.ones(i.shape,bool)
    return i[k],j[k],c[1]-e[1],c[1]+e[1],e
for r in rows:
    if r[0].split('/')[-1]=='Floor' and r[4]:
        q=cells(r[2],r[3]); 
        if q: floors[q[0],q[1]]=np.maximum(floors[q[0],q[1]],q[3])
ii=(np.arange(n)*R).astype(int); G=np.maximum(gr[np.ix_(ii,ii)],floors)
for r in rows:
    if not r[4] or r[0].startswith(('Border','Cutscene','Points')) or r[0].split('/')[-1] in('Floor','Roof'): continue
    q=cells(r[2],r[3])
    if not q or q[4][0]>40 and q[4][2]>40: continue
    g=G[q[0],q[1]]; k=(q[3]>g+1.2)&(q[2]<g+4.5)
    if k.any(): names.append(r[0]); occ[q[0][k],q[1][k]]=True; own[q[0][k],q[1][k]]=len(names)-1
E=nd.distance_transform_edt(~occ)*R
wide=E>=1.7; op=nd.distance_transform_edt(~wide)*R<=1.75
neck=(E>=.45)&~op&~occ
# solid neck cells: dilate a bit and find comps touching two parts of the wide region
lab,k=nd.label(neck,np.ones((3,3))); out=[]
dist,idx=nd.distance_transform_edt(occ==0,return_indices=True)
for t,sl in enumerate(nd.find_objects(lab),1):
    s=tuple(slice(max(a.start-2,0),a.stop+2) for a in sl); m=lab[s]==t
    if m.sum()<6: continue
    ring=nd.binary_dilation(m,np.ones((3,3)),2)&op[s]
    l2,c2=nd.label(nd.binary_dilation(ring,np.ones((3,3))));
    if c2<2: continue
    ee=np.where(m,E[s],9); # width at the narrowest place of the best line: threshold sweep
    w=None
    for th in np.arange(1.7,.4,-.1):
        z=(nd.binary_dilation(ring,np.ones((3,3)))|(m&(E[s]>=th)))
        a,_=nd.label(z,np.ones((3,3))); p=a[ring]
        if len(set(p[p>0]))<c2: w=2*th; break
    if w is None: continue
    ij=np.argwhere(m&(E[s]<=w/2+.15)); ij=ij[len(ij)//2]+[s[0].start,s[1].start]
    who=set()
    for a in range(-9,10):
        for b in range(-9,10):
            x,y=ij[0]+a,ij[1]+b
            if 0<=x<n and 0<=y<n and own[x,y]: who.add(names[own[x,y]])
    out.append((round(w,1),round(ij[0]*R+X0,1),round(ij[1]*R+X0,1),sorted(who)))
out.sort(key=lambda o:(o[3],o[0])); print(len(out))
for o in out: print(o[0],o[1],o[2],' | '.join(o[3]))
if out:
    from PIL import Image,ImageDraw
    W=8; C=Image.new('RGB',(W*190,((len(out)+W-1)//W)*200),'white'); D=ImageDraw.Draw(C)
    H=np.zeros((n,n)); 
    for r in rows:
        if not r[4] or r[0].split('/')[-1] in('Floor','Roof') or r[0].startswith(('Border','Cutscene','Points')): continue
        q=cells(r[2],r[3])
        if q and not(q[4][0]>40 and q[4][2]>40):
            g=G[q[0],q[1]]; k=(q[3]>g+1.2)&(q[2]<g+4.5); H[q[0][k],q[1][k]]=np.maximum(H[q[0][k],q[1][k]],(q[3]-g)[k])
    for t,o in enumerate(out):
        i,j=int((o[1]-X0)/R),int((o[2]-X0)/R); w=36
        a=np.pad(H,w)[i:i+2*w,j:j+2*w]; f=np.pad(floors,w,constant_values=-99)[i:i+2*w,j:j+2*w]
        im=np.zeros(a.shape+(3,),np.uint8)+230; im[f>-90]=(200,215,240); im[(a>0)&(a<5.2)]=(240,150,40); im[a>=5.2]=(60,60,60)
        im[w-1:w+2,w-1:w+2]=(255,0,0)
        p=Image.fromarray(im.transpose(1,0,2)).resize((180,180),0); C.paste(p,(t%W*190,t//W*200+14)); D.text((t%W*190,t//W*200),f"{o[0]} {o[1]:.0f},{o[2]:.0f} {o[3][0].split('/')[1] if '/' in o[3][0] else o[3][0]}",fill='black')
    C.save('slits.png')
