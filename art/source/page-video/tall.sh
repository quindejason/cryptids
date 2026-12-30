# tall.sh in.mp4 from to count cols : upright stills in reading order, into rec/b.jpg
PY=~/AppData/Local/uv/cache/archive-v0/0j3rQ1_c-ZnOxM7-/Scripts/python.exe; FF=$(ls ~/AppData/Local/uv/cache/archive-v0/*/Lib/site-packages/imageio_ffmpeg/binaries/ffmpeg-win*.exe | head -1)
$FF -v error -y -ss $2 -t $(python -c "print($3-$2)" 2>/dev/null || $PY -c "print($3-$2)") -i $1 -vf "transpose=1,fps=$4/($3-$2),scale=190:-1,tile=$5x$(( ($4+$5-1)/$5 ))" -frames:v 1 rec/b.jpg
