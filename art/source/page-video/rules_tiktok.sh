FF=$(ls ~/AppData/Local/uv/cache/archive-v0/*/Lib/site-packages/imageio_ffmpeg/binaries/ffmpeg-win*.exe | head -1); PY=~/AppData/Local/uv/cache/archive-v0/0j3rQ1_c-ZnOxM7-/Scripts/python.exe
$PY - <<'E'
from PIL import Image,ImageDraw,ImageFont,ImageFilter
def font(size,v=b'Bold Condensed'):
    f=ImageFont.truetype('C:/Windows/Fonts/bahnschrift.ttf',size); f.set_variation_by_name(v); return f
def card(name,lines,y,size,red=(),sp=1.16):
    im=Image.new('RGBA',(1080,1920),(0,0,0,0)); sh=im.copy(); f=font(size)
    for layer,off in ((sh,5),(im,0)):
        d=ImageDraw.Draw(layer)
        for i,l in enumerate(lines):
            w=d.textlength(l,font=f); d.text((540-w/2,y+i*size*sp+off),l,font=f,fill=(0,0,0,235) if off else ((224,40,36,255) if i in red else (255,255,255,255)),stroke_width=6 if off else 0,stroke_fill=(0,0,0,235))
    Image.alpha_composite(sh.filter(ImageFilter.GaussianBlur(7)),im).save(f'rec/cap{name}.png')
card(1,["If his whistle is loud,","he's far away."],250,98)
card(2,["If it's faint...","he's right behind you."],250,98)
g=Image.open('rec/floor.png'); Image.alpha_composite(g,Image.open('rec/cap2.png')).save('rec/cap2.png')
card(3,["Move while he counts,","and he sees you."],250,98)
card(4,["So hide.","And don't make a sound."],250,98)
im=Image.new('RGBA',(1080,1920),(0,0,0,0)); d=ImageDraw.Draw(im)
f=font(150); 
for i,(l,c) in enumerate((("WHO'S HUNTING",(255,255,255,255)),("YOU?",(224,40,36,255)))):
    w=d.textlength(l,font=f); d.text((540-w/2,760+i*165),l,font=f,fill=c)
g=font(58); s=' '.join('ROBLOX'); w=d.textlength(s,font=g); d.text((540-w/2,1130),s,font=g,fill=(215,215,215,255)); im.save('rec/cap5.png')
E
T=../deliverables/cryptids-teaser/clips; SO=../deliverables/Cryptids-El-Silbon-FULL-sound-only.wav; N=../deliverables/cryptids-outro/outro-narrator-line.wav
Z="transpose=1,crop=1120:1992,delogo=x=567:y=1123:w=60:h=32,crop=672:1194:224:300,scale=1080:1920:flags=lanczos,unsharp=5:5:0.5"
Y="transpose=1,crop=1120:1992,delogo=x=567:y=1123:w=60:h=32,crop=508:904:338:308,scale=1080:1920:flags=lanczos,unsharp=5:5:0.6,setpts=1.25*PTS"
E="fps=30,setsar=1,format=yuv420p,setpts=PTS-STARTPTS"
A=3.0; B=3.8; C=2.1; D=2.9; F=4.2; G=3.4
seg(){ # out file from dur filter cap
"$FF" -v error -nostdin -y -ss $3 -t $4 -i $2 ${6:+-i $6} -filter_complex "[0:v]$5,$E[x]${6:+;[x][1:v]overlay=eof_action=repeat[x2]}" -map "[x${6:+2}]" -an -t $4 -r 30 -c:v libx264 -preset veryfast -crf 14 rec/s$1.mp4; }
seg 1 $T/el-silbon-walks-past.mp4 0 $A scale=1080:1920 rec/cap1.png
seg 2 $T/el-silbon-behind-you.mp4 1.7 $B crop=940:1671:140:0,scale=1080:1920:flags=lanczos rec/cap2.png
seg 3 rec/runT2.mp4 4.42 $C "$Y" rec/cap3.png
seg 4 rec/herT2.mp4 9.05 $D "$Z" rec/cap4.png
Z5=$(echo "$Z" | sed "s/h=32,/h=32:enable='lt(t,1.0)',/")
seg 5 rec/hearT1.mp4 15.4 $F "$Z5,select='not(between(t,0.96,1.18))',setpts=N/FRAME_RATE/TB,fade=t=out:st=3.45:d=0.3"
"$FF" -v error -nostdin -y -f lavfi -t $G -i color=c=black:s=1080x1920:r=30 -loop 1 -framerate 30 -t $G -i rec/cap5.png -filter_complex "[1:v]format=rgba,fade=t=in:st=0.15:d=0.35:alpha=1,fade=t=out:st=3.0:d=0.4:alpha=1[t];[0:v][t]overlay,format=yuv420p[v]" -map "[v]" -t $G -r 30 -c:v libx264 -preset veryfast -crf 14 rec/s6.mp4
for i in 1 2 3 4 5 6; do echo "file 's$i.mp4'"; done > rec/list.txt
"$FF" -v error -nostdin -y -ss 15.4 -t 3.6 -i $SO -ss 33 -t 7 -i $SO -ss 4.42 -t $C -i rec/runT2.mp4 -ss 9.05 -t $D -i rec/herT2.mp4 -ss 15.4 -t $F -i rec/hearT1.mp4 -t 2.95 -i $N -filter_complex "
[0:a]asplit=2[w1][w2];[w1]volume=3dB,afade=t=out:st=2.8:d=0.4[l];
[w2]volume=-13dB,lowpass=f=2600,afade=t=out:st=2.6:d=0.5,adelay=3500|3500[q];
[1:a]volume=8dB,afade=t=in:d=0.2,afade=t=out:st=6.3:d=0.3[bed];
[2:a]volume=6dB,afade=t=in:d=0.03,afade=t=out:st=2.0:d=0.1,adelay=6800|6800[s3];
[3:a]volume=5dB,afade=t=in:d=0.03,afade=t=out:st=2.6:d=0.3,adelay=8900|8900[s4];
[4:a]afade=t=in:d=0.03,afade=t=out:st=3.3:d=0.5,adelay=11800|11800[s5];
[5:a]aresample=48000,aformat=channel_layouts=stereo,volume=5dB,afade=t=out:st=2.75:d=0.2,adelay=15750|15750[s6];
[l][q][bed][s3][s4][s5][s6]amix=inputs=7:duration=longest:normalize=0,alimiter=limit=0.85:level=false[a]" -map "[a]" -t 19 -ar 48000 rec/mix.wav
"$FF" -v error -nostdin -y -f concat -safe 0 -i rec/list.txt -i rec/mix.wav -map 0:v -map 1:a -t 19 -c:v libx264 -preset medium -crf 18 -maxrate 7000k -bufsize 9000k -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart $1
"$FF" -hide_banner -i $1 -af ebur128 -f null - 2>\&1 | tail -12 | grep -E "Duration|  I:|Error" | head; ls -la $1 | awk '{print $5}'
"$FF" -v error -y -i $1 -vf "fps=2.4,scale=150:-1,tile=12x4" -frames:v 1 rec/c.png
"$FF" -v error -y -i $1 -vn -ac 1 -ar 16000 rec/o.wav
$PY -c "
import wave,numpy as np
w=wave.open('rec/o.wav');x=np.frombuffer(w.readframes(w.getnframes()),'<i2')/32768;n=4000
print(' '.join('%.1f:%d'%(i/16000,-(20*np.log10(np.sqrt((x[i:i+n]**2).mean())+1e-6))) for i in range(0,len(x)-n,n)))"
