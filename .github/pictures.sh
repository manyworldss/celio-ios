#!/bin/bash
# Opens the app in the simulator on each screen and saves what it looks like.
# usage: pictures.sh, then any of: light dark languages opening tour contrast large small ios26
set -em
app=$(find build/Build/Products -name "Celio-ios.app" -maxdepth 2 | head -1)
id=$(defaults read "$PWD/$app/Info" CFBundleIdentifier)
mkdir -p pictures
phone=booted
ready() { # phone
  phone=$1
  xcrun simctl bootstatus "$phone" -b >/dev/null
  xcrun simctl status_bar "$phone" override --time 9:41 --batteryState discharging --batteryLevel 100 --cellularBars 4
  xcrun simctl install "$phone" "$app"
}
ready booted

limit() { perl -e 'alarm shift; exec @ARGV' "$@"; } # seconds, command
picture() { # name, seconds to wait, launch arguments
  limit 30 xcrun simctl launch --terminate-running-process "$phone" "$id" "${@:3}" >/dev/null || echo "$1 was slow to open"
  sleep "$2"
  echo "$(date +%T) $1"
  if ! limit 15 xcrun simctl io "$phone" screenshot --type=jpeg "pictures/$1.jpg" 2>/dev/null; then
    echo "$1 is stuck"
    [ -f pictures/stuck.txt ] || limit 20 sample Celio-ios 2 -file pictures/stuck.txt >/dev/null 2>&1 || true
  fi
}

for set in "$@"; do
case $set in
  light | dark)
    xcrun simctl ui "$phone" appearance $set
    for screen in card home welcome sheet voice bright questions answered answers note; do
      wait=2.5; [ $screen = voice ] && wait=5
      picture "$set-$screen" $wait -startAt $screen -exchangeLanguage es
    done ;;
  languages)
    xcrun simctl ui "$phone" appearance light
    for language in en pt fr de; do
      for screen in home card questions note; do
        picture "$language-$screen" 2.5 -startAt $screen -exchangeLanguage $language
      done
    done ;;
  opening | tour)
    xcrun simctl ui "$phone" appearance light
    xcrun simctl io "$phone" recordVideo --codec h264 --force pictures/$set.mov &
    sleep 2
    if [ $set = opening ]; then
      xcrun simctl launch --terminate-running-process "$phone" "$id" -hasCompletedWelcome NO >/dev/null
      sleep 5
    else # through every screen, switching to dark and back while Brighten is on, and to dark again on the questions
      xcrun simctl launch --terminate-running-process "$phone" "$id" -startAt tour -exchangeLanguage es >/dev/null
      sleep 11; xcrun simctl ui "$phone" appearance dark
      sleep 2; xcrun simctl ui "$phone" appearance light
      sleep 7; xcrun simctl ui "$phone" appearance dark
      sleep 14
    fi
    kill -INT %%
    wait %% || true ;;
  contrast)
    xcrun simctl ui "$phone" appearance light
    xcrun simctl ui "$phone" increase_contrast enabled
    for screen in home card questions note; do picture "contrast-$screen" 2.5 -startAt $screen -exchangeLanguage es; done
    xcrun simctl ui "$phone" increase_contrast disabled ;;
  large)
    xcrun simctl ui "$phone" appearance light
    for size in extra-extra-extra-large accessibility-large; do
      xcrun simctl ui "$phone" content_size $size
      for screen in welcome home card questions answers note; do
        picture "$size-$screen" 2.5 -startAt $screen -exchangeLanguage de
      done
    done
    xcrun simctl ui "$phone" content_size large ;;
  small | ios26)
    runtime=$(xcrun simctl list runtimes | grep -oE 'com.apple.CoreSimulator.SimRuntime.iOS-26[0-9-]*' | tail -1)
    if [ $set = small ]; then
      other=$(xcrun simctl create small "iPhone 13 mini" 2>/dev/null || xcrun simctl create small "iPhone SE (3rd generation)") || continue
    else
      [ -n "$runtime" ] || { echo "no iOS 26 on this Mac"; continue; }
      other=$(xcrun simctl create ios26 "iPhone 16" "$runtime") || continue
    fi
    xcrun simctl shutdown "$phone"; xcrun simctl boot "$other"; ready "$other"
    for screen in welcome home sheet card questions answered answers note; do
      picture "$set-$screen" 2.5 -startAt $screen -exchangeLanguage de
    done ;;
esac
done
ls pictures
