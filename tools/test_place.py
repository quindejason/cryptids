# A test place: copies a base place (an .rbxlx of the game) and puts every script of this checkout into it.
#   py tools/test_place.py base.rbxlx out.rbxlx [donor.rbxlx]    donor: a newer copy that has models the base lacks (CinemaKit, WorkKit)
import sys, os, xml.etree.ElementTree as ET
base,out=sys.argv[1:3]
S=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','scripts').replace('\\','/')
t=ET.parse(base); r=t.getroot()
def name(i):
    p=i.find('Properties'); n=p.find("string[@name='Name']") if p is not None else None
    return n.text if n is not None else None
def child(i,n):
    for k in i.findall('Item'):
        if name(k)==n: return k
new=0; changed=0; same=0; k=0
def put(parent,path,n,cls):
    global new,changed,same,k
    src=open(path,encoding='utf8').read()
    it=child(parent,n)
    if it is None:
        k+=1; new+=1
        it=ET.SubElement(parent,'Item',{'class':cls,'referent':'RBXNEW%08d'%k})
        p=ET.SubElement(it,'Properties')
        ET.SubElement(p,'string',{'name':'Name'}).text=n
        ET.SubElement(p,'ProtectedString',{'name':'Source'}).text=src
        print('new',path[len(S):])
        return
    e=it.find("Properties/ProtectedString[@name='Source']")
    if e is None: print('no source',path); return
    if (e.text or '').replace('\r\n','\n').strip()==src.strip(): same+=1
    else: e.text=src; changed+=1
def walk(parent,d):
    for f in sorted(os.listdir(d)):
        p=d+'/'+f
        if os.path.isdir(p):
            c=child(parent,f)
            if c is None:
                global k; k+=1
                c=ET.SubElement(parent,'Item',{'class':'Folder','referent':'RBXNEW%08d'%k})
                q=ET.SubElement(c,'Properties'); ET.SubElement(q,'string',{'name':'Name'}).text=f
                print('folder',f)
            walk(c,p)
        elif f.endswith('.luau'):
            n=f[:-5]; cls='ModuleScript'
            if n.endswith('.server'): n,cls=n[:-7],'Script'
            elif n.endswith('.client'): n,cls=n[:-7],'LocalScript'
            put(parent,p,n,cls)
walk(r,S)
t.write(out,encoding='utf-8')
print('new',new,'changed',changed,'same',same)
# models that a newer copy has and this one lacks: py build.py base out donor
if len(sys.argv)>3:
    dt=ET.parse(sys.argv[3]).getroot()
    def top(root,*path):
        i=root
        for p in path: i=child(i,p)
        return i
    have={s.get('md5') for s in r.find('SharedStrings')}
    for path in (('ServerStorage','CinemaKit'),('ReplicatedStorage','WorkKit')):
        mine,theirs=top(r,*path),top(dt,*path)
        names={name(i) for i in mine.findall('Item')}
        for i in theirs.findall('Item'):
            if name(i) in names: continue
            refs={x.get('referent') for x in i.iter('Item')}
            for x in i.iter('Item'): x.set('referent','D'+x.get('referent'))
            for x in i.iter('Ref'):
                if x.text in refs: x.text='D'+x.text
            mine.append(i); print('model','/'.join(path),name(i))
            for x in i.iter('SharedString'):
                if x.text and x.text not in have:
                    s=next((s for s in dt.find('SharedStrings') if s.get('md5')==x.text),None)
                    if s is not None: r.find('SharedStrings').append(s); have.add(x.text)
    t.write(out,encoding='utf-8')
