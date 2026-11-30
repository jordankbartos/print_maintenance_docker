#!/usr/bin/env bash
# Generates a full-color nozzle-maintenance test page (JPEG).
# Requires ImageMagick. Run on any machine that has it; commit the
# resulting colortest.jpg to the repo. The printer accepts image/jpeg
# over IPP (it does NOT accept PDF).
set -euo pipefail

out="${1:-colortest.jpg}"
date="$(date +%Y-%m-%d)"
W=1275   # 8.5in @ 150dpi
H=1650   # 11in @ 150dpi

magick -size ${W}x${H} xc:white \
  -fill black -font DejaVu-Sans -pointsize 40 -gravity north -annotate +0+40 \
    "EcoTank Nozzle Maintenance Test" \
  -pointsize 28 -annotate +0+100 "Generated ${date}" \
  -gravity north \
  -fill cyan    -draw "rectangle 0,180 318,780" \
  -fill magenta -draw "rectangle 319,180 637,780" \
  -fill yellow  -draw "rectangle 638,180 956,780" \
  -fill black   -draw "rectangle 957,180 1274,780" \
  -fill red     -draw "rectangle 0,820 424,1320" \
  -fill green   -draw "rectangle 425,820 849,1320" \
  -fill blue    -draw "rectangle 850,820 1274,1320" \
  -fill gray15  -draw "rectangle 0,1360 159,1500" \
  -fill gray30  -draw "rectangle 160,1360 319,1500" \
  -fill gray45  -draw "rectangle 320,1360 479,1500" \
  -fill gray60  -draw "rectangle 480,1360 639,1500" \
  -fill gray75  -draw "rectangle 640,1360 799,1500" \
  -fill gray90  -draw "rectangle 800,1360 959,1500" \
  -fill white   -draw "rectangle 960,1360 1119,1500" \
  -fill black   -draw "rectangle 1120,1360 1274,1500" \
  -quality 95 "$out"
echo "wrote $out"
