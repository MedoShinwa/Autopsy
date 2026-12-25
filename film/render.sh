#!/bin/sh
# Renders the whole film: one file per shot, then all of them joined with the sound.
#   ./render.sh OUT.mp4 [WIDTH] [CELL]
# Blood works out every pixel and every sample; ffmpeg only packs them into an .mp4.
set -eu
cd "$(dirname "$0")"
OUT=${1:-autopsy.mp4}
W=${2:-1920}
C=${3:-0.062}
H=$((W * 9 / 16))
DIR=.film/$W
mkdir -p "$DIR"
[ -x .film/film ] || blood build film.main -o .film/film
: > "$DIR/list.txt"
from=0
# The cuts of the film, in seconds.
for to in 3.6 6.6 10.4 13.5 18.5 23.5 32.9 36.3 40.3 47.2 54.9; do
  part="$DIR/$from-$to.mp4"
  if [ ! -e "$part" ]; then
    .film/film frames "$from" "$to" -w "$W" -c "$C" |
      ffmpeg -loglevel error -y -f rawvideo -pix_fmt rgb24 -s "${W}x$H" -r 60 -i - \
        -vf "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p" -colorspace bt709 -color_primaries bt709 -color_trc bt709 \
        -c:v libx264 -preset medium -crf "${CRF:-18}" -g 120 -tune film "$DIR/part.mp4"
    mv "$DIR/part.mp4" "$part"
  fi
  echo "file '$from-$to.mp4'" >> "$DIR/list.txt"
  from=$to
done
.film/film sound "$DIR/sound.wav"
ffmpeg -loglevel error -y -f concat -safe 0 -i "$DIR/list.txt" -i "$DIR/sound.wav" -map 0:v -map 1:a -c:v copy -c:a aac -b:a 256k -shortest -movflags +faststart "$OUT"
ls -l "$OUT"
