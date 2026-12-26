
#!/usr/bin/env bash
set -euo pipefail

mkdir -p output

for i in 1 2 3 4; do
  test -f "assets/scene${i}.png" || {
    echo "Missing assets/scene${i}.png"
    exit 1
  }
done

ffmpeg -y \
  -loop 1 -t 10 -i assets/scene1.png \
  -loop 1 -t 10 -i assets/scene2.png \
  -loop 1 -t 10 -i assets/scene3.png \
  -loop 1 -t 12 -i assets/scene4.png \
  -filter_complex \
  "[0:v]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,setsar=1,format=yuv420p[v0]; \
   [1:v]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,setsar=1,format=yuv420p[v1]; \
   [2:v]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,setsar=1,format=yuv420p[v2]; \
   [3:v]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,setsar=1,format=yuv420p[v3]; \
   [v0][v1][v2][v3]concat=n=4:v=1:a=0[out]" \
  -map "[out]" -an -r 30 \
  -c:v libx264 -preset ultrafast -crf 23 \
  output/fish-on-the-wall.mp4

echo "Video rendering complete!"
