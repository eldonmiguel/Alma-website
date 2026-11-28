#!/usr/bin/env bash
# One-off: download the 2026 mission videos from Mike's Google Photos share links,
# make web copies (720p H.264, no GPS or other metadata) and record basic facts.
set -u
mkdir -p import
UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
i=0
for code in EtoRJNhStk5ZBsL77 9AXCqY9omCo1apJi9 KSf72ofDb8Ue8jPE6 bTx5GoS9z3Mm51PY9 7szNRb2oAzEQJLB36; do
  i=$((i+1)); n="v$i"
  if [ -s "import/$n.mp4" ]; then echo "$n already imported"; continue; fi
  echo "=================== $n $code"
  curl -sL -A "$UA" -H "Accept-Language: en-US,en;q=0.9" -o "/tmp/$n.html" \
       -w "page %{http_code} %{url_effective}\n" "https://photos.app.goo.gl/$code"
  { grep -o '<meta property="og:[a-z:_]*" content="[^"]*"' "/tmp/$n.html"; grep -o '<title>[^<]*' "/tmp/$n.html"; } > "import/$n-meta.txt" || true
  cat "import/$n-meta.txt"
  og=$(grep -o '<meta property="og:image" content="[^"]*"' "/tmp/$n.html" | head -1 | sed 's/.*content="//; s/"$//')
  base="${og%%=*}"
  [ -z "$base" ] && base=$(grep -o 'https://lh3.googleusercontent.com/pw/[A-Za-z0-9_-]*' "/tmp/$n.html" | head -1)
  echo "base $base"
  echo "$base" > "import/$n-base.txt"
  ok=0
  for sfx in "=dv" "=m37" "=m22" "=m18"; do
    rm -f "/tmp/$n.orig"
    curl -sL -A "$UA" -o "/tmp/$n.orig" -w "try $sfx %{http_code} %{content_type} %{size_download}\n" "$base$sfx"
    if ffprobe -v error -select_streams v:0 -show_entries stream=codec_type -of csv=p=0 "/tmp/$n.orig" 2>/dev/null | grep -q video; then ok=1; echo "got video with $sfx"; break; fi
  done
  if [ $ok = 0 ]; then echo "FAILED $n"; continue; fi
  ffprobe -v error -show_format -show_streams -of json "/tmp/$n.orig" > "import/$n-orig.json"
  trc=$(ffprobe -v error -select_streams v:0 -show_entries stream=color_transfer -of csv=p=0 "/tmp/$n.orig")
  echo "transfer: $trc"
  SCALE="scale='if(gt(iw,ih),-2,min(720,iw))':'if(gt(iw,ih),min(720,ih),-2)':flags=lanczos"
  if [ "$trc" = "arib-std-b67" ] || [ "$trc" = "smpte2084" ]; then
    VF="zscale=t=linear:npl=100,format=gbrpf32le,zscale=p=bt709,tonemap=tonemap=hable:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p,$SCALE"
  else
    VF="$SCALE,format=yuv420p"
  fi
  enc() {
    ffmpeg -nostdin -hide_banner -loglevel error -y -i "/tmp/$n.orig" -map 0:v:0 -map "0:a:0?" \
      -vf "$1" -fpsmax 30 -c:v libx264 -preset slow -crf 22 -maxrate 2400k -bufsize 4800k \
      -profile:v high -level 4.0 -color_primaries bt709 -color_trc bt709 -colorspace bt709 \
      -c:a aac -b:a 128k -ac 2 -map_metadata -1 -movflags +faststart "import/$n.mp4"
  }
  enc "$VF" || { echo "retry without tone map"; enc "$SCALE,format=yuv420p"; }
  ls -la "import/$n.mp4"
  ffprobe -v error -show_entries format=duration,size,bit_rate:stream=codec_name,width,height,r_frame_rate -of compact "import/$n.mp4"
done
echo "=================== done"
ls -la import
