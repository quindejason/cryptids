import pickle,sys,re,numpy as np
# every door and window of every house: what stands before it or right behind it. python3 openings.py parts.pkl [cover.pkl]
rows=[r for r in pickle.load(open(sys.argv[1],'rb')) if 'SightBreaks' not in r[0]]
if len(sys.argv)>2: rows+=pickle.load(open(sys.argv[2],'rb'))
def box(p):
    c,s=p[2],p[3]; e=np.abs(np.array(c[3:]).reshape(3,3))@(np.array(s)/2)
    return np.array([c[0]-1e4-e[0],c[1]-e[1],c[2]-e[2]]),np.array([c[0]-1e4+e[0],c[1]+e[1],c[2]+e[2]])
SOFT=('Floor','Roof','Window','Limb','Puddle','Deep','Smoke','Garland','Wire','Bulb','Flame','Candle','Candles','GrassDry','GrassLow','Track','Dial')
B=[(r,)+box(r) for r in rows if not r[0].startswith(('Border','Cutscene','Points'))]
def houses():
    H={}
    for r,l,h in B:
        q=r[0].split('/')
        if q[0]=='Scenery' and len(q)>2 and q[-1]=='Floor': H.setdefault(q[1],[]).append((l,h))
    return H
def furniture(h):
    out={}
    for r,l,u in B:
        q=r[0].split('/')
        if q[:2]==['Scenery',h] and r[1]!='Part' and q[-1] not in('Floor','Roof','Window','Solid','FishHut','Footbridge',h,'Sign'): out.setdefault(q[-1],[]).append((l,u))
    return out
def check(h,fl,quiet=False):
    F=max(fl,key=lambda a:np.prod((a[1]-a[0])[[0,2]])); top=F[1][1]
    fur=furniture(h); st=[];fs=[]
    for r,l,u in B:
        if r[0]!=f'Scenery/{h}/Solid' or not r[4]: continue
        own=[n for n,b in fur.items() for (a,c) in b if (l>a-.45).all() and (u<c+.45).all()]
        (fs if own else st).append((r,l,u,own[0] if own else ''))
    ops=[]
    for r,l,u,_ in st:
        d=u-l; k=0 if d[0]>d[2] else 2
        if not(5.3<l[1]-top<9.5 and d[2-k]<1.4 and 2<d[k]<14): continue
        m=(l+u)/2; under=[(a,c) for q,a,c,_ in st if a[k]<m[k]<c[k] and a[2-k]<m[2-k]<c[2-k] and c[1]<l[1]+.05]
        sill=max([c[1] for a,c in under if c[1]-top<5.8] or [top])-top
        bars=any(q is not r and a[k]<m[k]<c[k] and a[2-k]<u[2-k]+.3 and c[2-k]>l[2-k]-.3 and a[1]-top<4 and c[1]>l[1]-.6 and c[1]<=l[1]+.4 and c[1]-a[1]>2.5 for q,a,c,_ in st)
        if under and max(c[1] for a,c in under)-top>5.8: bars=True
        ops.append((k,l,u,sill,'door' if sill<1.5 else 'bars' if bars else 'window'))
    n=0
    for k,l,u,sill,kind in ops:
        deep={'door':4.6,'window':5.,'bars':2.2}[kind]
        for side in(-1,1):
            a,c=l.copy(),u.copy(); a[k]+=.15;c[k]-=.15; a[1]=top+(-.5 if True else 0);c[1]=l[1]
            if side<0: c[2-k]=l[2-k]; a[2-k]=c[2-k]-deep
            else: a[2-k]=u[2-k]; c[2-k]=a[2-k]+deep
            hit={}
            for r,p,q in B:
                nm=r[0].split('/')[-1]; par=r[0].split('/')[1]
                if nm in SOFT or nm==h or (par==h and nm=='Solid') : continue
                if q[1]<top+.7 or p[1]>l[1]-.5: continue
                o=np.minimum(q,c)-np.maximum(p,a)
                if (o>.12).all():
                    dist=(p[2-k]-u[2-k]) if side>0 else l[2-k]-q[2-k]
                    key=par+'/'+nm if par!=h else nm
                    if key not in hit or hit[key][1]<o[k]: hit[key]=(round(float(max(dist,0)),1),round(float(o[k]),1))
            if hit:
                n+=1; m=(l+u)/2
                print(f"  {h} {kind} at {m[0]:.1f},{m[2]:.1f} wide {u[k]-l[k]:.1f} {'xz'[k//2]} sill {sill:.1f}, side {'-+'[side>0]}{'zx'[k//2]}: "+', '.join(f'{x} ({v[0]} off, {v[1]} wide)' for x,v in hit.items()))
    print(h,len(ops),'openings:',', '.join(f"{o[4]} {((o[1]+o[2])/2)[0]:.0f},{((o[1]+o[2])/2)[2]:.0f}" for o in ops),'| sides with something:',n)
if __name__=='__main__':
    for h,f in houses().items(): check(h,f)
