#!/usr/bin/env bash
# One-off: download the "What does ALMA do?" video from Google Drive and make a web copy (720p H.264, no metadata).
set -u
mkdir -p import
pip install -q gdown
ID=1-f-BP7ZIanuLA_etJFEBu_xkU9qIw2bw
gdown "$ID" -O /tmp/wad.orig 2>&1 | tail -3
ls -la /tmp/wad.orig || { echo "FAILED download"; exit 0; }
ffprobe -v error -show_format -show_streams -of json /tmp/wad.orig > import/what-alma-does-orig.json
trc=$(ffprobe -v error -select_streams v:0 -show_entries stream=color_transfer -of csv=p=0 /tmp/wad.orig); echo "transfer: $trc"
SCALE="scale='if(gt(iw,ih),-2,min(720,iw))':'if(gt(iw,ih),min(720,ih),-2)':flags=lanczos"
if [ "$trc" = "arib-std-b67" ] || [ "$trc" = "smpte2084" ]; then
  VF="zscale=t=linear:npl=100,format=gbrpf32le,zscale=p=bt709,tonemap=tonemap=hable:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p,$SCALE"
else VF="$SCALE,format=yuv420p"; fi
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 /tmp/wad.orig); echo "duration: $DUR"
# keep the file under ~90 MB so GitHub accepts it
MAXK=$(python3 -c "d=float('$DUR'); print(max(700,min(2400,int(90*8*1000/d)-140)))"); echo "maxrate: ${MAXK}k"
enc(){ ffmpeg -nostdin -hide_banner -loglevel error -y -i /tmp/wad.orig -map 0:v:0 -map "0:a:0?" -vf "$1" -fpsmax 30 \
  -c:v libx264 -preset slow -crf 22 -maxrate ${MAXK}k -bufsize $((MAXK*2))k -profile:v high -level 4.0 \
  -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:a aac -b:a 128k -ac 2 -map_metadata -1 -movflags +faststart import/what-alma-does.mp4; }
enc "$VF" || enc "$SCALE,format=yuv420p"
ls -la import/what-alma-does.mp4
ffprobe -v error -show_entries format=duration,size,bit_rate:stream=codec_name,width,height -of compact import/what-alma-does.mp4
