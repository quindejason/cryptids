# spec.py -- video from to out.png : a spectrogram (0 to 5 kHz) with a loudness line under it, to see what a voice does when nobody can listen
import aud, sys, numpy as np, bpy
a=sys.argv[sys.argv.index("--")+1:]; s=aud.Sound(a[0]); d=s.data(); r=int(s.specs[0]); d=d.mean(1) if d.ndim>1 else d
x=d[int(float(a[1])*r):int(float(a[2])*r)]; N=2048; W=1600; H=420
pos=np.linspace(0,len(x)-N,W).astype(int); S=np.abs(np.fft.rfft(np.stack([x[p:p+N]*np.hanning(N) for p in pos]),axis=1)); top=int(5000*N/r)
S=20*np.log10(S[:,:top]+1e-4); S=np.clip((S+30)/70,0,1); im=np.zeros((H+100,W,4),np.float32); im[...,3]=1
f=(np.arange(H)*top/H).astype(int); im[100:,:,:3]=S[:,f].T[...,None]**1.5
e=np.array([np.abs(x[p:p+N]).max() for p in pos]); 
for i in range(W): im[:int(e[i]*98),i,1]=1
n=float(a[2])-float(a[1])
for t in range(int(n)+1): im[:,min(W-1,int(t/n*W)),0]=.6
o=bpy.data.images.new("o",W,H+100); o.pixels.foreach_set(im.ravel()); o.filepath_raw=a[3]; o.file_format="PNG"; o.save()
