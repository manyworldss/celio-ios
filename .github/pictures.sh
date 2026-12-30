#!/bin/bash
# Opens the app in the simulator on each screen, in light and dark, and saves what it looks like.
set -e
app=$(find build/Build/Products -name "Celio-ios.app" -maxdepth 2 | head -1)
id=$(defaults read "$PWD/$app/Info" CFBundleIdentifier)
mkdir -p pictures
xcrun simctl bootstatus booted -b >/dev/null
xcrun simctl status_bar booted override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4
xcrun simctl install booted "$app"
for look in light dark; do
  xcrun simctl ui booted appearance $look
  xcrun simctl launch --terminate-running-process booted "$id" >/dev/null
  sleep 4
  xcrun simctl io booted screenshot "pictures/$look-start.png" 2>/dev/null
done
ls -la pictures
