import sys; sys.path[:0]=['/tmp']
from PIL import Image, ImageFilter, ImageEnhance; import numpy as np; from iconfin import fin
D='/tmp/ic/'; N=640
def lay(parts,out,glow,**k):
    w=Image.new('RGBA',(N,N),(0,0,0,0))
    for n,x,y,s,dim in parts:
        im=Image.open(D+'raw_%s.png'%n).convert('RGBA'); bb=im.getbbox(); 
        im=im.resize((int(N*s),)*2,Image.LANCZOS)
        if dim<1: r,g,b,a=im.split(); im=Image.merge('RGBA',[q.point(lambda v:int(v*dim)) for q in(r,g,b)]+[a])
        a=np.asarray(im).copy().astype(float); m=a.shape[0]; yy=np.arange(m)/m; xx=np.arange(m)/m
        fade=np.clip((1-yy)/.12,0,1)[:,None]*np.clip(xx/.08,0,1)[None]*np.clip((1-xx)/.08,0,1)[None]; a[...,3]*=fade; im=Image.fromarray(a.astype('u1'),'RGBA')
        w.alpha_composite(im,(int(N*x-m/2),int(N*y-m/2))) if N*x-m/2>=0 and N*y-m/2>=0 else w.alpha_composite(im,(max(0,int(N*x-m/2)),max(0,int(N*y-m/2))),(max(0,-int(N*x-m/2)),max(0,-int(N*y-m/2))))
    w.save(D+'raw_%s.png'%out); fin(D+'raw_%s.png'%out,D+out+'.png',glow,**k)
# raw_Drowned: the hairless body since 29 Dec 2026 (its own picture: branch phone)
lay([('Ghost',.20,.36,.56,.62),('BlackIce',.82,.33,.56,.62),('Ember',.50,.30,.62,.8),('Drowned',.82,.76,.62,1),('Coal',.47,.72,.58,1),('Straw',.18,.75,.54,1)],'Cast',[.9,.35,.12],back=.3)
lay([('Fireflies',.24,.52,.62,1),('Specimen',.78,.52,.78,1),('Grave',.50,.52,.90,1)],'Lamps',[.15,.6,.7],back=.3,bloom=1.1)
lay([('Closed',.29,.70,.68,.9),('Burnt',.70,.60,.80,1),('Crows',.30,.20,.50,1)],'Ends',[.9,.28,.08],back=.3)
from colorsys import rgb_to_hsv
src=np.asarray(Image.open('/home/user/cryptids/art/ui/game/shop_boost.png').convert('RGB').resize((512,512))).astype(float)/255
lum=src.max(2,keepdims=True); y,x=np.mgrid[0:512,0:512]/511-.5; r=np.hypot(x,y)[...,None]
for n,(g,c,b) in enumerate([(1.35,(1,.86,.66),.06),(1.6,(1,.70,.40),.16),(1.9,(1,.50,.20),.28),(2.3,(1,.30,.10),.46)],1):
    c=np.array(c); a=lum**1.25*g*(c*.8+.2*src/np.maximum(lum,.02)); bg=c*b*np.clip(1-r/.6,0,1)**1.6*(1-np.clip(lum*3,0,1)); Image.fromarray((np.clip(a+bg,0,1)*255).astype('u1')).save(D+'Boost%d.png'%n)
Image.open('/home/user/cryptids/art/ui/game/shop_second.png').convert('RGB').resize((512,512)).save(D+'Second.png')
