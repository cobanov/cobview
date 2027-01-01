#!/bin/zsh
# App Store screenshots from the simulators: 6.9" iPhone (1320x2868) and 13" iPad (2064x2752), with a clean status
# bar. Requires Xcode, ffmpeg and a Debug simulator build with the -open/-clip hooks.
#   zsh tools/store-shots.sh <out dir>
set -e
OUT=${1:?out dir}
ROOT=${0:A:h:h}
APP=$ROOT/build/dd/Build/Products/Debug-iphonesimulator/CobView.app
RUNTIME=com.apple.CoreSimulator.SimRuntime.iOS-27-2
languages='(en)'
region=en_US
mkdir -p "$OUT"
command -v ffmpeg >/dev/null || { echo "Install ffmpeg to export RGB screenshots."; exit 1; }
RAW=$(mktemp -d)
trap 'rm -rf "$RAW"' EXIT

shoot() {  # device name, device type, file prefix
  local name=$1 type=$2 prefix=$3
  xcrun simctl list devices available | grep -q "    $name (" || xcrun simctl create "$name" "$type" $RUNTIME >/dev/null
  xcrun simctl bootstatus "$name" -b >/dev/null
  xcrun simctl status_bar "$name" override --time 9:41 --dataNetwork wifi --wifiMode active --wifiBars 3 \
    --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100
  xcrun simctl uninstall "$name" dev.cobanov.orbit 2>/dev/null || true
  xcrun simctl install "$name" "$APP"
  # The first launches on a fresh simulator compile shaders and draw late: one run to warm it up.
  xcrun simctl launch "$name" dev.cobanov.orbit -open Satellite >/dev/null
  sleep 10
  xcrun simctl terminate "$name" dev.cobanov.orbit
  local n=0
  for args wait in \
      "-open Satellite -clip 1 -darkTheme YES" 10 \
      "-open Pulse -darkTheme NO" 8 \
      "-open Helix -wireframe -darkTheme YES" 8 \
      "-open Lumen -darkTheme NO" 8 \
      "-darkTheme YES" 9; do
    n=$((n + 1))
    xcrun simctl launch "$name" dev.cobanov.orbit ${=args} -AppleLanguages "$languages" -AppleLocale "$region" >/dev/null
    sleep $wait
    xcrun simctl io "$name" screenshot "$RAW/$prefix-$n.png" >/dev/null 2>&1
    # Preserve the simulator's original RGB pixels without an alpha channel.
    ffmpeg -v error -y -i "$RAW/$prefix-$n.png" -frames:v 1 -pix_fmt rgb24 "$OUT/$prefix-$n.png"
    xcrun simctl terminate "$name" dev.cobanov.orbit
  done
  xcrun simctl status_bar "$name" clear
}

shoot "CobView Screenshots iPhone" com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro-Max iphone
shoot "CobView Screenshots iPad" "com.apple.CoreSimulator.SimDeviceType.iPad-Pro-13-inch-M5-12GB" ipad
sips -g pixelWidth -g pixelHeight "$OUT"/*.png | paste - - - | awk '{print $1, $3 "x" $5}'
