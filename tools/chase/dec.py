import numpy as np
b=open('grid.bin','rb').read(); i=2; pos=np.zeros(3,np.int64); ch={}
while i<len(b):
    d=[int.from_bytes(bytes(b[i+k+3*j] for j in range(4)),'big',signed=True) for k in range(3)]; i+=12
    pos=pos+d
    m=np.zeros(32768,np.uint8); o=np.zeros(32768,np.uint8); n=0; W=np.zeros(32768,np.uint8)
    while n<32768:
        f=b[i]; i+=1; mat=f&63; occ=255 if mat else 0
        if f&64: occ=b[i]; i+=1
        c=1
        w=0
        if f&128:
            c=b[i]+1; i+=1
            if c==1: w=b[i]; i+=1
        m[n:n+c]=mat; o[n:n+c]=occ; W[n:n+c]=w; n+=c
    ch[tuple(pos)]=(m.reshape(32,32,32),o.reshape(32,32,32),W.reshape(32,32,32))
ks=np.array(list(ch)); print(len(ch),ks.min(0),ks.max(0), i==len(b))
np.save('ch.npy',ch,allow_pickle=True)
# columns: assume order y,z,x. ground top per column in map area
X0,X1,Z0,Z1=9680,10320,-320,320
nx=(X1-X0)//4; nz=(Z1-Z0)//4
top=np.full((nx,nz),np.nan); wat=np.full((nx,nz),np.nan); mt=np.zeros((nx,nz),int)
for (cx,cy,cz),(m,o,W) in ch.items():
    pass
def vox(x,z):
    cx,cz=x//32,z//32; col=[]
    for cy in range(-3,4):
        if (cx,cy,cz) in ch:
            m,o,W=ch[(cx,cy,cz)]
            for y in range(32): col.append((cy*32+y,m[y,z%32,x%32],int(o[y,z%32,x%32]),W[y,z%32,x%32]))
    return col
for a in range(nx):
    for c in range(nz):
        for y,m,o,w in vox((X0//4)+a,(Z0//4)+c)[::-1]:
            if m==0 or o==0: continue
            if m==1:
                if np.isnan(wat[a,c]): wat[a,c]=y*4+4*o/256
            else:
                if w and np.isnan(wat[a,c]): wat[a,c]=y*4+4*int(w)/256
                top[a,c]=y*4+4*o/256; mt[a,c]=m; break
print(np.nanmin(top),np.nanmax(top),np.nanpercentile(top,[5,25,50,75,95]))
print(np.unique(mt,return_counts=True), np.nanpercentile(wat,[1,50,99]))
np.savez('ground.npz',top=top,wat=wat,mt=mt)
