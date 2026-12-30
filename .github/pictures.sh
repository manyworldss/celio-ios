#!/bin/bash
# Opens the app in the simulator on each screen and saves what it looks like.
# usage: pictures.sh, then any of: light dark languages opening
set -em
app=$(find build/Build/Products -name "Celio-ios.app" -maxdepth 2 | head -1)
id=$(defaults read "$PWD/$app/Info" CFBundleIdentifier)
mkdir -p pictures
xcrun simctl bootstatus booted -b >/dev/null
xcrun simctl status_bar booted override --time 9:41 --batteryState discharging --batteryLevel 100 --cellularBars 4
xcrun simctl install booted "$app"

limit() { perl -e 'alarm shift; exec @ARGV' "$@"; } # seconds, command
picture() { # name, seconds to wait, launch arguments
  limit 30 xcrun simctl launch --terminate-running-process booted "$id" "${@:3}" >/dev/null || echo "$1 was slow to open"
  sleep "$2"
  echo "$(date +%T) $1"
  if ! limit 15 xcrun simctl io booted screenshot --type=jpeg "pictures/$1.jpg" 2>/dev/null; then
    echo "$1 is stuck"
    [ -f pictures/stuck.txt ] || limit 20 sample Celio-ios 2 -file pictures/stuck.txt >/dev/null 2>&1 || true
  fi
}

for set in "$@"; do
case $set in
  light | dark)
    xcrun simctl ui booted appearance $set
    for screen in card home welcome sheet voice bright questions answered answers note; do
      wait=2.5; [ $screen = voice ] && wait=5
      picture "$set-$screen" $wait -startAt $screen -exchangeLanguage es
    done ;;
  languages)
    xcrun simctl ui booted appearance light
    for language in en pt fr de; do
      for screen in home card questions note; do
        picture "$language-$screen" 2.5 -startAt $screen -exchangeLanguage $language
      done
    done ;;
  opening)
    xcrun simctl io booted recordVideo --codec h264 --force pictures/opening.mov &
    sleep 2
    xcrun simctl launch --terminate-running-process booted "$id" -hasCompletedWelcome NO >/dev/null
    sleep 5
    kill -INT %1
    wait %1 || true ;;
esac
done
ls pictures
