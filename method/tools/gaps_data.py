import json,sys,os
SKIP={'Bigfoot':['.Fuel.']}
R='scripts/ServerStorage/CinemaBuilders/'
res={}
for f in sys.argv[1:]:
    if os.path.exists(f): res.update(json.load(open(f)))
g=lambda v:('%.2f'%v).rstrip('0').rstrip('.').replace('-0','0') if abs(v)<0.005 else ('%.2f'%v).rstrip('0').rstrip('.')
for m,r in sorted(res.items()):
    L=['-- '+m+': what CinemaBuilders/Gaps did in a copy, piece by piece. GapsList puts it into a place. Made by a script, not by hand','return {','\tmoved = {']
    for q in r['moved']:
        if any(s in q[4] for s in SKIP.get(m,[])): continue
        L.append('\t\t{ "%s", %s, %s },'%(q[0],', '.join(map(g,q[1])),', '.join(map(g,q[2]))))
    L+=['\t},','\tgone = {']+['\t\t{ "%s", %s },'%(q[0],', '.join(map(g,q[1]))) for q in r['gone']]
    L+=['\t},','\tsoft = {']+['\t\t{ "%s", %s },'%(q[0],', '.join(map(g,q[1]))) for q in r['soft']]
    L+=['\t},','\tplugs = { -- a copy of the piece with this name and size, put here']
    L+=['\t\t{ "%s", { %s }, { %s } },'%(q[0],', '.join(map(g,q[2])),', '.join(('%.3f'%v).rstrip('0').rstrip('.') for v in q[1])) for q in r['plug']]
    L+=['\t},','}','']
    os.makedirs(R+'GapsData',exist_ok=True); open(R+'GapsData/'+m+'.luau','w',newline='\n').write('\n'.join(L)); print(m,len('\n'.join(L)))
