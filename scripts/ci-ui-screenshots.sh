#!/bin/bash
# Runs the screenshot UI test on a simulator and exports the images to ui-shots.
set -x

rm -rf shots.xcresult ui-shots
mkdir -p ui-shots screenshots

DEVICE_ID=$(xcrun simctl list devices available | grep -E " iPhone" | head -1 | grep -oE "[0-9A-F-]{36}")
echo "DEVICE_ID=$DEVICE_ID"

xcodebuild test \
  -project foqos.xcodeproj \
  -scheme foqos \
  -configuration Debug \
  -destination "id=$DEVICE_ID" \
  -only-testing:foqosUITests/ScreenshotUITests \
  -resultBundlePath shots.xcresult \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY=""

echo "xcodebuild exit code: $?"

xcrun xcresulttool get test-results summary --path shots.xcresult || true

xcrun xcresulttool export attachments --path shots.xcresult --output-path ui-shots
echo "export exit code: $?"

find ui-shots -type f | head -60
