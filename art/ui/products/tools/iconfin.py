import sys; from PIL import Image,ImageFilter; import numpy as np; from scipy.ndimage import gaussian_filter
def fin(src,out,glow,back=.34,bloom=.9,n=512):
    im=Image.open(src).convert('RGBA').resize((n,n),Image.LANCZOS); a=np.asarray(im).astype(float)/255; c=a[...,:3]**2.2*1; al=a[...,3:]; g=np.array(glow)
    y,x=np.mgrid[0:n,0:n]/(n-1)-.5; r=np.hypot(x,y+.02); rng=np.random.default_rng(4); f=np.zeros((n,n))
    for k,s in((6,1.),(13,.5),(27,.25)): f+=s*np.asarray(Image.fromarray((rng.random((k,k))*255).astype('u1')).resize((n,n),Image.BICUBIC))/255
    f/=1.75; b=np.array([.010,.011,.014])+g*(back*np.clip(1-r/.62,0,1)**1.8*(.45+1.1*f))[...,None]
    m=b*(1-al)+c*al; l=c*al; hot=np.clip(l.max(2)-.45,0,1)[...,None]*l
    for s,k in((n/60,.8),(n/22,.7),(n/9,.6)): 
        q=np.dstack([gaussian_filter(hot[...,i],s) for i in range(3)]); m=m+q*k*bloom
    m*=(1-.55*np.clip((r-.42)/.30,0,1)**1.5)[...,None]; m=np.where(m>.7,.7+.3*(1-np.exp(-(m-.7)/.3)),m); Image.fromarray((np.clip(m,0,1)**(1/2.2)*255+.5).astype('u1')).save(out)
if __name__=='__main__': fin(sys.argv[1],sys.argv[2],[float(v) for v in sys.argv[3].split(',')],*[float(v) for v in sys.argv[4:]])
