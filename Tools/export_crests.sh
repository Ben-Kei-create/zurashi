#!/usr/bin/env bash
# Export the six transparent cells as paired print layers for the existing discs.
set -eu
cd "$(dirname "$0")"
dest=${1:-../zurashi/Assets.xcassets}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
names=(Sun Waves Checker Swirl Fuji Moon)
sizes=(268x133 260x129 219x107 254x126 266x110 267x132)
for i in 0 1 2 3 4 5; do
  x=$((i%3*512)); y=$((i/3*512))
  convert crest-masks.png -crop "512x512+$x+$y" +repage \
    -level 6%,96% -trim +repage -resize "${sizes[$i]}!" -gravity center \
    -background black -extent 384x216 -gravity north -extent 384x304 "$tmp/mask.png"
  for side in Black White; do
    if [ "$side" = Black ]; then
      top='#fff1cf'; bottom='#df9340'
    else
      top='#291619'; bottom='#883120'
    fi
    convert -size 384x206 "gradient:$top-$bottom" -background "$bottom" -gravity north -extent 384x304 \
      "$tmp/mask.png" -alpha off -compose CopyOpacity -composite -depth 8 -strip \
      "PNG32:$dest/MissionFace${names[$i]}${side}.imageset/pattern.png"
  done
done
