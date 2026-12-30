import numpy as np,sys
from sim import *
from PIL import Image
f=sys.argv[1]; si,mc,sc,wa,v=grids(f); sx,sz=starts(sc,420,9)
r=runall(si,mc,sc,wa,v.astype(np.bool_),sx,sz,35.,8.,0,16); e,o=report(r,f)
im=Image.open(sys.argv[2]).convert('RGB')
from PIL import ImageDraw
D=ImageDraw.Draw(im)
for a in range(len(sx)):
    if o[a].sum()==0: continue
    p=e[a].sum()/o[a].sum(); c=(int(255*(1-p)),int(255*p),0) ; D.ellipse([sx[a]*2-7,sz[a]*2-7,sx[a]*2+7,sz[a]*2+7],fill=c,outline='white')
im.save(sys.argv[3])
