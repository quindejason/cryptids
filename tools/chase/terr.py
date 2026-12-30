import lxml.etree as ET, base64, numpy as np, struct
r=ET.parse(__import__('sys').argv[1],ET.XMLParser(huge_tree=True)).getroot()
T=[i for i in r.iter('Item') if i.get('class')=='Terrain'][0]
p=T.find('Properties')
for e in p: 
    print(e.tag,e.get('name'),len(e.text or ''), (e.text or '')[:40] if len(e.text or '')<100 else '')
e=[x for x in p if x.get('name')=='SmoothGrid'][0]
if e.tag=='SharedString':
    ss={s.get('md5'):s.text for s in r.find('SharedStrings')}
    b=base64.b64decode(ss[e.text.strip()])
else: b=base64.b64decode(e.text)
open('grid.bin','wb').write(b); print(len(b),b[:40].hex())
