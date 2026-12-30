#!/bin/bash
# Prints a small copy of each picture into the log as text, for reading without a download.
cd pictures || exit 0
mkdir -p small
for picture in *.jpg; do
  sips -Z 1000 -s formatOptions 45 "$picture" --out "small/$picture" >/dev/null 2>&1
  echo "PREVIEW $picture"; base64 -i "small/$picture" 2>/dev/null | fold -w 4000; echo; echo "PREVIEW-END"
done
for film in *.mov; do
  avconvert --source "$film" --preset Preset640x480 --output "small/${film%.mov}.mp4" --replace >/dev/null 2>&1 || continue
  echo "PREVIEW ${film%.mov}.mp4"; base64 -i "small/${film%.mov}.mp4" | fold -w 4000; echo; echo "PREVIEW-END"
done
rm -r small
for report in *.txt; do [ -f "$report" ] && echo "REPORT $report" && head -${LINES_SHOWN:-150} "$report"; done
true
