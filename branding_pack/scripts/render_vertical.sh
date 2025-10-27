#!/usr/bin/env bash
set -e
# Requiere: ffmpeg y jq
CONFIG="${CONFIG:-/data/brand_config.json}"
VOICE="/data/voz_es.wav"; SRT="/data/captions.srt"
SC1="${SC1:-/data/assets/scene1.jpg}"
SC2="${SC2:-/data/assets/scene2.jpg}"
SC3="${SC3:-/data/assets/scene3.jpg}"
LOGO="$(jq -r '.logo_path // "/data/assets/logo.png"' "$CONFIG" 2>/dev/null || echo "/data/assets/logo.png")"
OUT="${OUT:-/data/video.mp4}"; TH="${TH:-/data/thumb.jpg}"
FONTSIZE="$(jq -r '.captions.font_size // 22' "$CONFIG" 2>/dev/null || echo 22)"
OUTLINE="$(jq -r '.captions.outline // 1' "$CONFIG" 2>/dev/null || echo 1)"

for f in "$SC1" "$SC2" "$SC3"; do
  if [ ! -f "$f" ]; then
    ffmpeg -y -f lavfi -i color=size=1080x1920:rate=30:color=white -vframes 1 "$f" >/dev/null 2>&1
  fi
done

FILTERS="[0:v]scale=1080:1920,zoompan=z='zoom+0.001':d=90:s=1080x1920,setsar=1[a]; \
[1:v]scale=1080:1920,zoompan=z='zoom+0.0012':d=90:s=1080x1920,setsar=1[b]; \
[2:v]scale=1080:1920,zoompan=z='zoom+0.001':d=90:s=1080x1920,setsar=1[c]; \
[a][b][c]concat=n=3:v=1:a=0,subtitles=$SRT:force_style='Fontsize=$FONTSIZE,Outline=$OUTLINE'[v]"
if [ -f "$LOGO" ]; then
  FILTERS="$FILTERS; movie=$LOGO,scale=200:-1[lg]; [v][lg]overlay=W-w-40:40[v]"
fi

ffmpeg -y \
 -r 30 -loop 1 -t 3 -i "$SC1" \
 -r 30 -loop 1 -t 3 -i "$SC2" \
 -r 30 -loop 1 -t 3 -i "$SC3" \
 -i "$VOICE" \
 -filter_complex "$FILTERS" \
 -map "[v]" -map 3:a -shortest -c:v libx264 -pix_fmt yuv420p \
 -c:a aac -b:a 128k -af "loudnorm=I=-16:TP=-1.5:LRA=11" "$OUT"

ffmpeg -y -i "$OUT" -vframes 1 "$TH" >/dev/null 2>&1
echo "{\"videoFile\":\"$OUT\",\"thumb\":\"$TH\"}"
