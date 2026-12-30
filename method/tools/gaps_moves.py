# before.rbxlx after.rbxlx Map -> what moved, went, was put there
import sys,re,collections,json
import xml.etree.ElementTree as ET
PARTS={'Part','MeshPart','UnionOperation','WedgePart','CornerWedgePart','TrussPart','Seat','VehicleSeat','SpawnLocation'}
def load(fn,maps):
    out={m:[] for m in maps}; plugs={m:[] for m in maps}; stack=[]
    for ev,e in ET.iterparse(fn,events=('start','end')):
        if e.tag!='Item': continue
        if ev=='start': stack.append([e.get('class'),None,None]); continue
        cls=e.get('class'); pr=e.find('Properties'); d={}
        name=''
        if pr is not None:
            for c in pr:
                n=c.get('name')
                if n=='Name': name=c.text or ''
                elif n=='CFrame': d['cf']=[float(x.text) for x in c]
                elif n in('size','Size') and c.find('X') is not None: d['s']=[float(x.text) for x in c]
                elif n=='CanCollide': d['cc']=c.text=='true'
        kids=stack.pop()[2] or []
        node=[]
        if cls in PARTS and 'cf' in d: node.append(((name,),cls,d))
        for (p,k,x) in kids: node.append((((name,)+p) if True else p,k,x))
        if name in maps and len(stack)==2 and stack[0][0]=='Workspace': out[name]=node
        elif name!='Terrain' and stack:
            if stack[-1][2] is None: stack[-1][2]=[]
            # parents close after children: keep document order
            stack[-1][2]+=node
        e.clear()
    return out
if __name__=='__main__':
    maps=sys.argv[3].split(',')
    A=load(sys.argv[1],maps); B=load(sys.argv[2],maps); res={}
    for m in maps:
        a=collections.defaultdict(list); b=collections.defaultdict(list); plug=[]
        def key(p,k,x): return (p,k,tuple(round(v,2) for v in x.get('s',[])))
        for p,k,x in A[m]: a[key(p,k,x)].append(x)
        for p,k,x in B[m]:
            if 'GapPlugs' in p: plug.append([p[-1],[round(v,3) for v in x['cf']],[round(v,2) for v in x['s']]]); continue
            b[key(p,k,x)].append(x)
        moved=[];gone=[];soft=[];odd=0;new=0
        for q in set(a)|set(b):
            la,lb=a[q],b[q]
            if len(la)!=len(lb):
                # take away exact pairs first, the rest is gone
                near=lambda x,y: max(abs(x['cf'][i]-y['cf'][i]) for i in range(3))<0.02
                ra=[x for x in la if not any(near(x,y) for y in lb)]; rb=[y for y in lb if not any(near(x,y) for x in la)]
                if len(ra)>len(rb) and not rb: gone+=[[q[0][-1],x['cf'][:3]] for x in ra]; continue
                if len(ra)==len(rb): la,lb=ra,rb
                else: odd+=1; print('ODD',m,q[0],len(la),len(lb),len(ra),len(rb)); continue
            near=lambda x,y: max(abs(u-v) for u,v in zip(x['cf'],y['cf']))<0.02
            pairs=[];rb=list(lb);ra=[]
            for x in la:
                y=next((y for y in rb if near(x,y)),None)
                if y is None: ra.append(x)
                else: rb.remove(y); pairs.append((x,y))
            def cost(x,y): return sum(abs(x['cf'][i]-y['cf'][i]) for i in range(3))+50*max(abs(x['cf'][i]-y['cf'][i]) for i in range(3,12))
            for x in ra:
                y=min(rb,key=lambda y:cost(x,y)); rb.remove(y); pairs.append((x,y))
            for x,y in pairs:
                by=[y['cf'][i]-x['cf'][i] for i in range(3)]
                if max(map(abs,by))>0.02:
                    rot=max(abs(x['cf'][i]-y['cf'][i]) for i in range(3,12))
                    moved.append([q[0][-1],[round(v,2) for v in x['cf'][:3]],[round(v,2) for v in by],round(rot,3),'.'.join(q[0])])
                if x.get('cc') and not y.get('cc'): soft.append([q[0][-1],[round(v,2) for v in x['cf'][:3]]])
        print(m,'parts',len(A[m]),len(B[m]),'moved',len(moved),'gone',len(gone),'soft',len(soft),'plug parts',len(plug),'odd',odd,'turned',sum(r[3]>0.01 for r in moved),'far',max([max(map(abs,r[2])) for r in moved] or [0]))
        res[m]=dict(moved=moved,gone=gone,soft=soft,plug=plug)
    json.dump(res,open(sys.argv[4],'w'))
