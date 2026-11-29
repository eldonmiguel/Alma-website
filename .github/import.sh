#!/usr/bin/env bash
# One-off: the five October 2026 films in 1080p (H.264 MP4, no metadata), plus a 1080p silent teaser.
set -u
mkdir -p import/1080
UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
declare -A SLUG=([v1]=renacer [v2]=come-to-alma [v3]=first-time [v4]=walking-again [v5]=join-the-team)
for n in v1 v2 v3 v4 v5; do
  s=${SLUG[$n]}; base=$(cat import/$n-base.txt)
  echo "=========== $n $s"
  curl -sL -A "$UA" -o /tmp/$n.orig -w "download %{http_code} %{size_download}\n" "$base=dv"
  ffmpeg -nostdin -hide_banner -loglevel error -y -i /tmp/$n.orig -map 0:v:0 -map "0:a:0?" \
    -vf "scale=-2:1080:flags=lanczos,format=yuv420p" -fpsmax 30 \
    -c:v libx264 -preset medium -crf 20 -maxrate 4200k -bufsize 8400k -profile:v high -level 4.1 \
    -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:a aac -b:a 128k -ac 2 -map_metadata -1 -movflags +faststart \
    import/1080/$s.mp4
  ls -la import/1080/$s.mp4
  if [ $n = v4 ]; then
    ffmpeg -nostdin -hide_banner -loglevel error -y -ss 2.0 -t 20.6 -i /tmp/$n.orig -an \
      -vf "scale=-2:1080:flags=lanczos,format=yuv420p,fade=t=in:st=0:d=0.45,fade=t=out:st=20.1:d=0.5" -fpsmax 30 \
      -c:v libx264 -preset slow -crf 23 -maxrate 3500k -bufsize 7000k -profile:v high -level 4.1 -map_metadata -1 -movflags +faststart \
      import/1080/teaser.mp4
    ls -la import/1080/teaser.mp4
  fi
  rm -f /tmp/$n.orig
done
du -sh import/1080
