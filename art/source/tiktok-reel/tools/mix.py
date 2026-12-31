"""Mixes the reel's sound. Everything sits on a 0.6 s beat (100 bpm); a bar is 2.4 s. python3 tools/mix.py OUT.wav"""
import sys,subprocess,json,numpy as np
R=48000; LEN=33.6
def rd(f,a=0,b=None,ch=1):
    c=['ffmpeg','-v','error','-i',f,'-ac',str(ch),'-ar',str(R),'-f','f32le','-']
    x=np.frombuffer(subprocess.run(c,capture_output=True,check=True).stdout,'<f4').reshape(-1,ch).astype(float)
    return x[int(a*R):(int(b*R) if b else None)].copy()
def fade(x,i=.004,o=.02):
    n=int(i*R);m=int(o*R);x[:n]*=np.linspace(0,1,n)[:,None];x[-m:]*=np.linspace(1,0,m)[:,None]**1.5;return x
def rms(x): 
    e=np.sqrt(np.convolve((x**2).mean(1),np.ones(2400)/2400,'same'));return np.percentile(e,90)
db=lambda v:10**(v/20)
def lev(x,d): return x*db(d)/max(rms(x),1e-6)
def pk(x,d): return x*db(d)/np.abs(x).max()
def eq(x,f):
    X=np.fft.rfft(x,axis=0);w=np.fft.rfftfreq(len(x),1/R);return np.fft.irfft(X*f(w)[:,None],len(x),axis=0)
rng=np.random.default_rng(3)
def room(x,amt=.12,t=.9,dull=3500):
    n=int(t*R);ir=rng.standard_normal((n,2))*np.exp(-6*np.arange(n)/n)[:,None]
    ir=eq(ir,lambda f:1/(1+(f/dull)**2)*(f>150));ir/=np.sqrt((ir**2).sum(0))
    m=len(x)+n;y=np.fft.irfft(np.fft.rfft(np.pad(x,((0,n),(0,0)))[:,:1],m,axis=0)*np.fft.rfft(ir,m,axis=0),m,axis=0)
    y[:len(x)]+=0;return np.pad(np.repeat(x[:,:1],2,1),((0,n),(0,0)))+amt*y
N=int(LEN*R)
def put(bus,x,t,g=0):
    i=int(t*R);x=x*db(g);n=min(len(x),N-i);bus[i:i+n]+=x[:n]
music,voice,fx=(np.zeros((N,2)) for _ in range(3))
# --- music: bars of the source moved so that its hits land on ours
M='dl/Instrumental-dark_zdnRo.mp3'; src=rd(M,ch=2); B=2.4; X=.03
def bar(at,s0,s1):                                              # source seconds s0..s1 placed at `at`, tiny crossfade
    a=max(0,int((s0-.02-X/2)*R)); y=src[a:int((s1-.02+X/2)*R)].copy(); n=int(X*R)
    if s0>0: y[:n]*=np.sin(np.linspace(0,np.pi/2,n))[:,None]
    y[-n:]*=np.cos(np.linspace(0,np.pi/2,n))[:,None]; put(music,y,max(0,at-(X/2 if s0>0 else 0)))
bar(0,0,9.6-B); bar(7.2,4.8,7.2); bar(9.6,7.2,9.6); bar(12,9.6,26.4); bar(28.8,26.4,28.8); bar(31.2,2.4,4.8)
# --- voices
V='dl/low-close-calm_pT08l.mp3'; words=[]
W=json.load(open('audio/words.json'))
def say(at,a,b):
    put(voice,room(fade(lev(rd(V,a,b),-17),.01,.06),.035,.35),at)
    words.extend(dict(text=t,start=round(at+s-a,3),end=round(at+e-a,3),who='n') for t,s,e in W if s>=a-.02 and e<=b+.03)
friend=eq(lev(rd('wendigo-voices.mp3',.80,1.98),-17),lambda f:(f>140)/(1+(f/6500)**4))
put(voice,room(fade(friend,.02,.08),.16,1.0,2600),.05)
words+= [dict(text="I'm",start=.09,end=.35,who='f'),dict(text="over",start=.35,end=.66,who='f'),dict(text="here!",start=.66,end=1.2,who='f')]
say(1.5,.12,2.12)
say(3.75,2.66,4.36); say(5.25,4.5,6.72)
say(7.45,6.92,9.86)
nm=rd('all-the-names-3.mp3',5.63,7.84); put(voice,room(fade(lev(nm,-15.5),.02,.1),.06,.6),12.2)
words.append(dict(text='WENDIGO',start=12.2,end=14.3,who='name'))
say(14.45,10.2,12.36); say(16.85,12.52,14.7); say(19.05,14.84,16.64); say(20.95,16.8,19.0)
say(24.1,19.16,20.96); say(25.85,21.0,22.18); say(27.0,22.18,23.74)
say(29.75,23.88,26.1)
# --- effects: few, one job each
def e(n,at,g,a=0,b=None,o=.15,rm=.1,grit=0):
    x=fade(rd(f'wav/{n}.wav',a,b),.002,o)
    if grit: x=x/np.abs(x).max(); x=x+grit*eq(np.tanh(9*x),lambda f:(f>110)/(1+(f/900)**2))      # so a phone speaker has something to play
    put(fx,room(pk(x,-3),rm,.8),at,g)
e('Single-massive-dee_cIGpH',1.2,-2,grit=.5); e('Inhuman-creature-s_ebfSj',1.16,-9,.1,1.1,.4)
# roulette: one tick per bay, slowing down to the lock
T=[x+6.2 for x in (1.70,1.91,2.05,2.24,2.37,2.52,2.66,2.83,2.99,3.15,3.32,3.52,3.73,4.01,4.52,5.73)]     # measured in shot04.mp4
json.dump(T,open('audio/ticks.json','w'))
n=int(.03*R);k=(rng.standard_normal(n)*np.exp(-np.arange(n)/(.0022*R))+.7*np.sin(2*np.pi*1900*np.arange(n)/R)*np.exp(-np.arange(n)/(.004*R)))[:,None]
k=eq(np.pad(k,((0,400),(0,0))),lambda f:(f>300)/(1+(f/7000)**2))
for i,x in enumerate(T): put(fx,np.repeat(pk(k,-3),2,1),x,-9+6*(x-7.2)/4.8)
e('Huge-steel-vault-l_Vh4q0',12.0,-3,.09); e('Single-massive-dee_YrFf4',12.0,-3,.09,grit=.5)
e('Heavy-iron-chain-w_tnsxC',16.93,-9,0,.8); e('Heavy-iron-chain-w_tnsxC',17.5,-9,1.0)     # thrown, then it catches
e('Rapid-series-of-lo_7CA7H',19.6,-10,.38)
e('Enormous-ape-roar_0eK08',22.75,-5,o=.3)
e('Scared-person-hidi_3Iq89',28.0,-10,1.6,2.35,.15,.03)
e('Old-wooden-wardrob_Dl5qz',28.8,-1,.54); e('Single-massive-dee_cIGpH',28.8,-4,grit=.5)
# --- duck the music under voices, deeper hole just before the reveal and the door
act=np.convolve((np.abs(voice).max(1)>.012).astype(float),np.ones(int(.18*R))/int(.18*R),'same')
act=np.convolve(np.clip(act*2,0,1),np.hanning(int(.16*R))/np.hanning(int(.16*R)).sum(),'same')
t=np.arange(N)/R
hole=np.interp(t,[28.25,28.45,28.78,28.8],[0,-9,-9,0]); hole+=np.interp(t,[31.0,31.4,33.3,33.6],[0,0,0,-3])
music*=db(-.5)*(10**((-6*act+hole)/20))[:,None]
mix=music+voice+fx
r=lambda b,i:20*np.log10(max(1e-4,np.sqrt((b[int(i*.6*R):int((i+1)*.6*R)]**2).mean())))
print('  time music voice  fx'); [print('%6.1f %5.0f %5.0f %5.0f'%(i*.6,r(music,i),r(voice,i),r(fx,i))) for i in range(56)]
for n_,b_ in (('music',music),('voice',voice),('fx',fx)): np.save(f'audio/{n_}.npy',b_.astype('f4'))
words.sort(key=lambda w:w['start']); json.dump(words,open('audio/captions.json','w'),indent=0)
subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(R),'-ac','2','-i','-','-af','acompressor=threshold=-14dB:ratio=2.2:attack=8:release=140:makeup=1.5,loudnorm=I=-14:TP=-1.2:LRA=9,aresample=48000,alimiter=limit=0.87:level=0','-t',str(LEN),sys.argv[1]],input=mix.astype('<f4').tobytes(),check=True)
