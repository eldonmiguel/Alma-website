#!/usr/bin/env bash
# One-off: "What does ALMA do?" from Google Drive as high-quality adaptive video (HLS): 1080p and 540p, 6-second pieces.
set -u
mkdir -p import
pip install -q gdown
ID=1-f-BP7ZIanuLA_etJFEBu_xkU9qIw2bw
gdown "$ID" -O /tmp/wad.orig 2>&1 | tail -2
ls -la /tmp/wad.orig || { echo "FAILED download"; exit 0; }
rm -f import/what-alma-does.mp4
O=import/what-alma-does
rm -rf $O && mkdir -p $O/v0 $O/v1
ffmpeg -nostdin -hide_banner -loglevel error -y -i /tmp/wad.orig \
  -filter_complex "[0:v]format=yuv420p,split=2[a][b];[a]scale=-2:1080:flags=lanczos[v0];[b]scale=-2:540:flags=lanczos[v1]" \
  -map "[v0]" -map "[v1]" -map 0:a:0 -map 0:a:0 \
  -c:v libx264 -preset medium -profile:v high -force_key_frames "expr:gte(t,n_forced*2)" -sc_threshold 0 \
  -crf:v:0 21 -maxrate:v:0 4500k -bufsize:v:0 9000k -level:v:0 4.1 \
  -crf:v:1 23 -maxrate:v:1 1200k -bufsize:v:1 2400k -level:v:1 3.1 \
  -color_primaries bt709 -color_trc bt709 -colorspace bt709 \
  -c:a aac -b:a 128k -ac 2 -map_metadata -1 \
  -f hls -hls_time 6 -hls_playlist_type vod -hls_segment_type fmp4 -hls_flags independent_segments \
  -master_pl_name master.m3u8 -var_stream_map "v:0,a:0 v:1,a:1" \
  -hls_fmp4_init_filename init.mp4 -hls_segment_filename "$O/v%v/seg%03d.m4s" "$O/v%v/index.m3u8"
echo "exit $?"
cat $O/master.m3u8
du -sh $O $O/v0 $O/v1; ls $O/v0 | wc -l; ls -la $O/v0 | sort -k5 -n | tail -2
