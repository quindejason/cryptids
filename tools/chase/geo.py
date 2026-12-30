import sys,pickle
import lxml.etree as ET
def nm(i):
    n=i.find("Properties/string[@name='Name']"); return n.text if n is not None else None
def ch(i,n):
    for k in i.findall('Item'):
        if nm(k)==n: return k
r=ET.parse(sys.argv[1],ET.XMLParser(huge_tree=True)).getroot()
ws=[i for i in r.findall('Item') if i.get('class')=='Workspace'][0]
m=ch(ch(ws,'Maps'),'ElSilbon')
print([nm(i) for i in ch(ws,'Maps').findall('Item')])
rows=[]
def walk(i,path):
    p=i.find('Properties')
    cf=p.find("CoordinateFrame[@name='CFrame']")
    if cf is not None:
        c=[float(cf.find(t).text) for t in ('X','Y','Z','R00','R01','R02','R10','R11','R12','R20','R21','R22')]
        s=p.find("Vector3[@name='size']"); s=[float(s.find(t).text) for t in 'XYZ']
        cc=p.find("bool[@name='CanCollide']").text=='true'
        tr=float(p.find("float[@name='Transparency']").text)
        rows.append(('/'.join(path+[nm(i) or '']),i.get('class'),c,s,cc,tr))
    for k in i.findall('Item'): walk(k,path+[nm(i) or ''])
for c in m.findall('Item'):
    n0=len(rows); walk(c,[])
    R=rows[n0:]; print(nm(c),'n=%d'%len(R),*('%.1f'%sum(x[2][k] for x in R) for k in range(3)))
pickle.dump(rows,open(sys.argv[2],'wb'))
