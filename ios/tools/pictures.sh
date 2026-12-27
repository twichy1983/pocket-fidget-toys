#!/bin/bash
# Runs on a Mac. Opens every toy in the app on a pretend iPhone or iPad, takes a picture of each one,
# and stops with an error if the page reported a problem.
#   bash pictures.sh iPhone path/to/FidgetToys.app folder-for-the-pictures
set -euo pipefail
kind=$1 app=$2 out=$3
bundle=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Info.plist")
mkdir -p "$out"

# the biggest screens are the sizes the App Store asks for
case $kind in
  iPhone) want='iPhone [0-9]+ Pro Max' ;;
  iPad) want='iPad Pro 13-inch' ;;
  *) echo "Say iPhone or iPad"; exit 1 ;;
esac
line=$(xcrun simctl list devices available | grep -E "$want" | tail -1)
id=$(grep -oE '[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}' <<<"$line")
echo "Using:$line"
xcrun simctl bootstatus "$id" -b >/dev/null
xcrun simctl install "$id" "$app"

seen() { xcrun simctl spawn "$id" log show --last 10m --style compact --predicate 'subsystem == "FidgetToys"' 2>/dev/null | grep -oE 'TOYS (READY|ERROR).*' || true; }

n=0
for toy in pop spin click goo butter choco globe glitter keys piano slime wood pottery; do
  n=$((n + 1))
  xcrun simctl launch --terminate-running-process "$id" "$bundle" -toy "$toy" >/dev/null
  for _ in $(seq 30); do
    grep -q "TOYS READY $toy" <<<"$(seen)" && break
    sleep 1
  done
  sleep 5
  xcrun simctl io "$id" screenshot --type=png "$out/$(printf %02d "$n")-$toy.png" 2>/dev/null
  echo "$toy done"
done

seen > "$out/log.txt"
cat "$out/log.txt"
sips -g pixelWidth -g pixelHeight "$out/01-pop.png" | tail -2
if grep -q 'TOYS ERROR' "$out/log.txt"; then echo "::error::The page reported a problem. See log.txt."; exit 1; fi
if [ "$(grep -c 'TOYS READY' "$out/log.txt")" -lt 13 ]; then echo "::error::Some toys never opened. See log.txt."; exit 1; fi
