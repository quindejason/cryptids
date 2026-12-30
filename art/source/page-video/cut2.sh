# cut2.sh OUT wide|tall CRF < lines "file from to gain fadeout" : one video out of the takes in rec/
FF=$(ls ~/AppData/Local/uv/cache/archive-v0/*/Lib/site-packages/imageio_ffmpeg/binaries/ffmpeg-win*.exe | head -1)
args=(); f=""; c=""; n=0
[ $2 = tall ] && v="transpose=1,crop=1120:1992,scale=1080:1920" || v="crop=1992:1120,scale=1920:1080"
while read file a b g o; do [ -z "$file" ] && continue
d=$(awk "BEGIN{print $b-$a}"); s=$(awk "BEGIN{print $d-$o}")
args+=(-ss $a -t $d -i rec/$file.mp4)
f+="[$n:v]$v:flags=lanczos,setsar=1,fps=30,setpts=PTS-STARTPTS[v$n];[$n:a]asetpts=PTS-STARTPTS,volume=$g,alimiter=limit=0.85:level=false,afade=t=in:d=0.03,afade=t=out:st=$s:d=$o[a$n];"
c+="[v$n][a$n]"; n=$((n+1)); done
"$FF" -y -loglevel error "${args[@]}" -filter_complex "$f${c}concat=n=$n:v=1:a=1[v][a]" -map "[v]" -map "[a]" -c:v libx264 -crf $3 -preset medium -pix_fmt yuv420p -c:a aac -b:a 192k -ar 48000 -movflags +faststart $1
"$FF" -hide_banner -i $1 -af ebur128 -f null - 2>&1 | grep -E "Duration|  I:|LRA:|Peak" | head -4; ls -la $1 | awk '{print $5}'
