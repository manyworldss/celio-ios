#!/bin/bash
# Opens the app in the simulator on each screen, in light and dark, and saves what it looks like.
set -e
app=$(find build/Build/Products -name "Celio-ios.app" -maxdepth 2 | head -1)
id=$(defaults read "$PWD/$app/Info" CFBundleIdentifier)
mkdir -p pictures
xcrun simctl bootstatus booted -b >/dev/null
xcrun simctl status_bar booted override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4
xcrun simctl install booted "$app"
picture() { # name, seconds to wait, launch arguments
  xcrun simctl launch --terminate-running-process booted "$id" "${@:3}" >/dev/null
  sleep "$2"
  xcrun simctl io booted screenshot --type=jpeg "pictures/$1.jpg" 2>/dev/null
}
for look in light dark; do
  xcrun simctl ui booted appearance $look
  for screen in welcome home sheet card voice bright questions answered answers note; do
    wait=2.5; [ $screen = voice ] && wait=5
    picture "$look-$screen" $wait -startAt $screen -exchangeLanguage es
  done
done
xcrun simctl ui booted appearance light
for language in en pt fr de; do
  for screen in home card questions note; do picture "$language-$screen" 2.5 -startAt $screen -exchangeLanguage $language; done
done
# and the opening, as a film
(sleep 2; xcrun simctl launch --terminate-running-process booted "$id" -hasCompletedWelcome NO >/dev/null) &
xcrun simctl io booted recordVideo --codec h264 --force pictures/opening.mov & film=$!
sleep 7; kill -INT $film; wait $film || true
ls pictures | wc -l
