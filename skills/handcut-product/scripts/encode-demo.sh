#!/bin/sh
# Encodes a screen recording into Handcut web demo assets:
#   <out-prefix>.webm       (VP9, muted, autoplay loop)
#   <out-prefix>.mp4        (H.264 yuv420p, faststart, Safari fallback)
#   <out-prefix>-poster.jpg (first frame JPEG poster)
set -eu
input=${1:?Usage: encode-demo.sh INPUT OUT_PREFIX}
out=${2:?Usage: encode-demo.sh INPUT OUT_PREFIX}
mkdir -p "$(dirname "$out")"

ffmpeg -y -i "$input" -an -c:v libvpx-vp9 -crf 30 -b:v 0 -row-mt 1 -pix_fmt yuv420p "${out}.webm"
ffmpeg -y -i "$input" -an -c:v libx264 -crf 22 -preset slow -movflags +faststart -pix_fmt yuv420p "${out}.mp4"
ffmpeg -y -i "$input" -vframes 1 -q:v 2 "${out}-poster.jpg"
ls -lh "${out}.webm" "${out}.mp4" "${out}-poster.jpg"
