#!/usr/bin/env bash
set -e
VOICE="/data/voz_es.wav"
SRT="/data/captions.srt"
SC1="${SC1:-/data/scene1.jpg}"
SC2="${SC2:-/data/scene2.jpg}"
SC3="${SC3:-/data/scene3.jpg}"
OUT="${OUT:-/data/video.mp4}"
TH="${TH:-/data/thumb.jpg}"

for f in "$SC1" "$SC2" "$SC3"; do
  if [ ! -f "$f" ]; then
    ffmpeg -y -f lavfi -i color=size=1080x1920:rate=30:color=white -vframes 1 "$f" >/dev/null 2>&1
  fi
done

ffmpeg -y \
 -r 30 -loop 1 -t 3 -i "$SC1" \
 -r 30 -loop 1 -t 3 -i "$SC2" \
 -r 30 -loop 1 -t 3 -i "$SC3" \
 -i "$VOICE" \
 -filter_complex "\
 [0:v]scale=1080:1920,zoompan=z='zoom+0.001':d=90:s=1080x1920,setsar=1[a];\
 [1:v]scale=1080:1920,zoompan=z='zoom+0.0012':d=90:s=1080x1920,setsar=1[b];\
 [2:v]scale=1080:1920,zoompan=z='zoom+0.001':d=90:s=1080x1920,setsar=1[c];\
 [a][b][c]concat=n=3:v=1:a=0,subtitles=$SRT:force_style='Fontsize=22,Outline=1'[v]" \
 -map "[v]" -map 3:a -shortest -c:v libx264 -pix_fmt yuv420p \
 -c:a aac -b:a 128k -af "loudnorm=I=-16:TP=-1.5:LRA=11" "$OUT"

ffmpeg -y -i "$OUT" -vframes 1 "$TH" >/dev/null 2>&1
echo "{\"videoFile\":\"$OUT\",\"thumb\":\"$TH\"}"
