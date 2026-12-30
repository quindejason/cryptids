import re,pickle,numpy as np,math
s=open('../../scripts/ServerStorage/CinemaBuilders/ClearSilbon.luau').read()
L=re.findall(r'\{ "(\w+)", "(\w+)", (-?[\d.]+), (-?[\d.]+)(?:, (-?[\d.]+), (-?[\d.]+), (-?[\d.]+))? \}',s)
rows=[list(r) for r in pickle.load(open('help.pkl','rb'))]
def half(r): return np.abs(np.array(r[2][3:]).reshape(3,3))@(np.array(r[3])/2)
jobs=[];C=np.array([10000,0,0])
for h,n,x,z,*to in L:
    x,z=float(x),float(z); hs=[i for i,r in enumerate(rows) if r[0].startswith(f'Scenery/{h}/')]
    P=[i for i in hs if rows[i][0].split('/')[2]==n and math.hypot(rows[i][2][0]-1e4-x,rows[i][2][2]-z)<2.6]
    if not P: print('MISSING',h,n,x,z);continue
    lo=np.min([np.array(rows[i][2][:3])-half(rows[i]) for i in P],0);hi=np.max([np.array(rows[i][2][:3])+half(rows[i]) for i in P],0)
    ns=0
    for i in hs:
        r=rows[i];p=np.array(r[2][:3]);e=half(r);k=r[0].split('/')[-1]
        over=(p[[0,2]]>lo[[0,2]]).all() and (p[[0,2]]<hi[[0,2]]).all()
        if k=='Solid' and over and e[1]<4 and lo[1]-.6<p[1]<hi[1]+.6 and (p-e>lo-.5)[[0,2]].all() and (p+e<hi+.5)[[0,2]].all(): P.append(i);ns+=1
        elif k in('Candle','Flame') and over and hi[1]-1.6<p[1]<hi[1]+1.8: P.append(i)
    print(h,n,x,z,'solids',ns,'parts',len(P)); jobs.append((P,(lo+hi)/2,to))
gone=set()
for P,m,to in jobs:
    for i in P:
        if to[0]=='' : gone.add(i)
        else:
            a=math.radians(float(to[2]));M=np.array([[math.cos(a),0,math.sin(a)],[0,1,0],[-math.sin(a),0,math.cos(a)]])
            c=rows[i][2];p=M@(np.array(c[:3])-[m[0],0,m[2]])+[1e4+float(to[0]),0,float(to[1])]; R=M@np.array(c[3:]).reshape(3,3)
            rows[i][2]=list(p)+list(R.flatten())
pickle.dump([tuple(r) for i,r in enumerate(rows) if i not in gone],open('clear.pkl','wb'))
