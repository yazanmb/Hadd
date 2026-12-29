#!/bin/bash
# Runs the screenshot UI test on a simulator and exports the images to ui-shots.
# It also takes a simulator screenshot every few seconds as a backup,
# so we get images even when the test exports nothing.
set -x

rm -rf shots.xcresult ui-shots
mkdir -p ui-shots screenshots

DEVICE_ID=$(xcrun simctl list devices available | grep -E " iPhone" | head -1 | grep -oE "[0-9A-F-]{36}")
echo "DEVICE_ID=$DEVICE_ID"

# Backup: capture the simulator screen while the test runs.
(
  for i in $(seq -w 1 60); do
    xcrun simctl io "$DEVICE_ID" screenshot "screenshots/live-$i.png" >/dev/null 2>&1
    sleep 3
  done
) &
LOOP_PID=$!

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
  CODE_SIGN_IDENTITY="" >log-ui-tests.txt 2>&1

echo "xcodebuild exit code: $?"

kill $LOOP_PID 2>/dev/null
wait $LOOP_PID 2>/dev/null

grep -E "Test Suite|Executed|error:|failed" log-ui-tests.txt | tail -40 || true

xcrun xcresulttool get test-results summary --path shots.xcresult >summary.txt 2>&1 || true
cat summary.txt || true

xcrun xcresulttool export attachments --path shots.xcresult --output-path ui-shots
echo "export exit code: $?"

# Shrink the images so the artifact stays small and quick to download.
rm -rf shots-small
mkdir -p shots-small
i=0
for f in ui-shots/*.png screenshots/live-*.png screenshots/*.png; do
  [ -f "$f" ] || continue
  i=$((i+1))
  base=$(echo "$f" | tr '/' '-')
  sips -s format jpeg -Z 900 "$f" --out "shots-small/$base.jpg" >/dev/null 2>&1 || true
done
echo "small images: $(ls shots-small | wc -l)"

find ui-shots screenshots shots-small -type f | head -80
