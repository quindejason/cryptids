import sys,numpy as np
from PIL import Image,ImageDraw
import pickle
d=np.load(sys.argv[1]);N=540
im=np.zeros((N,N,3),np.uint8); im[:]=(150,140,110); im[d['depth']>.7]=(90,130,170); im[d['vau']]=(230,160,40); im[d['blk']]=(60,40,30); im[d['sight']&~d['blk']]=(40,120,40); im[d['sight']&d['blk']]=(0,0,0)
I=Image.fromarray(im.transpose(1,0,2)).resize((1080,1080),0); D=ImageDraw.Draw(I)
for i,p in enumerate(pickle.load(open(sys.argv[2],'rb'))): 
    D.text((p[1]*2+540,p[2]*2+540),f"{i}{p[0][0]}",fill=(255,0,255))
I.save(sys.argv[3])
