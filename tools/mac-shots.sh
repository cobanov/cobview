#!/bin/zsh
# Takes the five Mac App Store screenshots (2880x1800) of a Debug Mac Catalyst build, which has the -open/-clip/
# -windowSize hooks. Needs a Mac whose terminal may record the screen (the Mac mini; kenjaku's SSH can't).
#   zsh tools/mac-shots.sh path/to/CobView.app out-dir
set -e
APP=${1:A}
OUT=${2:A}
languages='(en)'
region=en_US
mkdir -p "$OUT"
if pgrep -x CobView >/dev/null; then
  echo "Quit CobView before taking store screenshots."
  exit 1
fi
command -v ffmpeg >/dev/null || { echo "Install ffmpeg to export RGB screenshots."; exit 1; }
RAW=$(mktemp -d)
trap 'rm -rf "$RAW"' EXIT
WID="$RAW/wid"
cat > $WID.swift <<'SWIFT'
import CoreGraphics
let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as! [[String: Any]]
for w in list where (w["kCGWindowOwnerName"] as? String) == "CobView" && (w["kCGWindowLayer"] as? Int) == 0 {
    guard let bounds = w["kCGWindowBounds"] as? [String: Any],
          bounds["Width"] as? Int == 1440, bounds["Height"] as? Int == 900 else { continue }
    print(w["kCGWindowNumber"]!)
}
SWIFT
swiftc -O $WID.swift -o $WID 2>/dev/null
n=0
for args wait in \
    "" 6 \
    "-open Satellite -clip 0 -darkTheme YES" 6 \
    "-open Gearset -wireframe" 6 \
    "-open Pulse -info" 6 \
    "-open Lumen" 6.3; do
  n=$((n + 1))
  pkill -x CobView 2>/dev/null || true
  sleep 1
  # In front (an inactive window draws grey), localized formats, and a fresh window at the App Store's 1440x900.
  open -n -a "$APP" --args -ApplePersistenceIgnoreState YES -AppleLanguages "$languages" -AppleLocale "$region" \
    -storeShots -windowSize 1440x900 ${=args}
  sleep $wait
  for attempt in {1..10}; do
    window=$($WID | head -1)
    [[ -n "$window" ]] && break
    sleep 1
  done
  [[ -n "$window" ]] || { echo "No 1440x900 CobView window"; exit 1; }
  screencapture -o -x -l "$window" "$RAW/window.png"
  srgb="/System/Library/ColorSync/Profiles/sRGB Profile.icc"
  sips --matchTo "$srgb" "$RAW/window.png" --out "$RAW/srgb.png" >/dev/null
  ffmpeg -v error -y -i "$RAW/srgb.png" -frames:v 1 -pix_fmt rgb24 "$OUT/mac-$n.png"
  sips -e "$srgb" "$OUT/mac-$n.png" >/dev/null
  echo "$OUT/mac-$n.png $(sips -g pixelWidth -g pixelHeight "$OUT/mac-$n.png" | awk '/pixel/ {printf "%s ", $2}')"
done
pkill -x CobView 2>/dev/null || true
