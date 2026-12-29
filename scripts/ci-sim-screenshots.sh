#!/bin/bash
# Build output is expected in build/Build/Products/Debug-iphonesimulator.
# Boots an iPhone simulator, installs the app, launches it and saves screenshots.
set -x

APP_PATH=$(find build/Build/Products -maxdepth 2 -name "*.app" -type d | head -1)
echo "APP_PATH=$APP_PATH"
if [ -z "$APP_PATH" ]; then
  echo "No app found"
  exit 1
fi

BUNDLE_ID=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP_PATH/Info.plist")
echo "BUNDLE_ID=$BUNDLE_ID"

DEVICE_ID=$(xcrun simctl list devices available | grep -E "iPhone" | head -1 | grep -oE "[0-9A-F-]{36}")
echo "DEVICE_ID=$DEVICE_ID"

xcrun simctl boot "$DEVICE_ID" || true
xcrun simctl bootstatus "$DEVICE_ID" -b
xcrun simctl install "$DEVICE_ID" "$APP_PATH"
xcrun simctl launch "$DEVICE_ID" "$BUNDLE_ID" || true
sleep 8

mkdir -p screenshots
xcrun simctl io "$DEVICE_ID" screenshot screenshots/01-launch.png || true
sleep 4
xcrun simctl io "$DEVICE_ID" screenshot screenshots/02-screen.png || true
ls -la screenshots
