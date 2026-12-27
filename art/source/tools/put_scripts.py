# put_scripts.py place.rbxlx scriptsfolder : the repo's scripts into a closed place file. Prints what changed. Never on a file that is open in Studio
import sys,re,os
place,repo=sys.argv[1],sys.argv[2]
want={}
for d,_,fs in os.walk(repo):
    for f in fs:
        if f.endswith('.luau'):
            q=os.path.relpath(os.path.join(d,f),repo).replace('\\','/')[:-5]
            c='ModuleScript'
            if q.endswith('.server'): q,c=q[:-7],'Script'
            elif q.endswith('.client'): q,c=q[:-7],'LocalScript'
            want[q]=(c,open(os.path.join(d,f),encoding='utf8').read().replace('\r\n','\n'))
t=open(place,encoding='utf8',newline='').read()
nl='\r\n' if '\r\n' in t[:2000] else '\n'
tok=re.compile(r'<Item class="([^"]+)" referent="([^"]+)">|</Item>|<string name="Name">([^<]*)</string>|<ProtectedString name="Source">(?:<!\[CDATA\[(.*?)\]\]>|([^<]*))</ProtectedString>|<BinaryString name="[^"]*"><!\[CDATA\[.*?\]\]></BinaryString>',re.S)
stack=[];out=[];last=0;seen={};same=0;changed=[];ends={}
import html
for m in tok.finditer(t):
    if m.group(1): stack.append([m.group(1),None,None])
    elif m.group(0)=='</Item>':
        path='/'.join(x[1] or '?' for x in stack); ends.setdefault(path,m.start()); it=stack.pop()
        if it[2] and path in want and path not in seen:
            s=it[2]; seen[path]=1
            now=(s.group(4) if s.group(4) is not None else html.unescape(s.group(5) or '')).replace('\r\n','\n')
            new=want[path][1]
            if now.strip()!=new.strip():
                changed.append(path)
                out.append((s.start(),s.end(),'<ProtectedString name="Source"><![CDATA['+new.replace(']]>',']]]]><![CDATA[>')+']]></ProtectedString>'))
            else: same+=1
    elif m.group(3) is not None and stack and stack[-1][1] is None: stack[-1][1]=m.group(3)
    elif m.group(0).startswith('<Prot') and stack: stack[-1][2]=m
new=[p for p in want if p not in seen]
k=0
for p in new:
    parent='/'.join(p.split('/')[:-1])
    if parent not in ends: print('NO PLACE for',p); continue
    k+=1
    out.append((ends[parent],ends[parent],'<Item class="%s" referent="RBXLIGHT%05d"><Properties><string name="Name">%s</string><ProtectedString name="Source"><![CDATA[%s]]></ProtectedString></Properties></Item>'%(want[p][0],k,p.split('/')[-1],want[p][1].replace(']]>',']]]]><![CDATA[>'))+nl))
out.sort(key=lambda x:x[0])
r=[];last=0
for a,b,s in out: r.append(t[last:a]); r.append(s); last=b
r.append(t[last:])
print('same',same,'changed',len(changed),changed[:40]); print('new',new)
if '-n' not in sys.argv: open(place,'w',encoding='utf8',newline='').write(''.join(r))
