#!/bin/bash
set -euo pipefail

rm -rf build/
mkdir -p build

echo "Build Started!"
echo

set +e
xcodebuild \
  -project lara.xcodeproj \
  -scheme lara \
  -configuration Debug \
  -sdk iphoneos \
  -arch arm64e \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGN_ENTITLEMENTS="Config/lara.entitlements" \
  archive \
  -archivePath "$PWD/build/lara.xcarchive" 2>&1 | tee build/xcodebuild.log
rc=${PIPESTATUS[0]}
set -e
if [ "$rc" -ne 0 ]; then
  echo "xcodebuild failed (exit $rc). Errors:"
  grep -E "error:| fatal error|BUILD FAILED|Undefined symbols|The following build commands failed" build/xcodebuild.log | head -80 || true
  exit "$rc"
fi

APP_PATH="$PWD/build/lara.xcarchive/Products/Applications/lara.app"
if [ ! -d "$APP_PATH" ]; then
  echo "Missing app at $APP_PATH"
  exit 1
fi
rm -rf "$PWD/build/Payload"
mkdir -p "$PWD/build/Payload"
cp -R "$APP_PATH" "$PWD/build/Payload/"

plutil -replace UIFileSharingEnabled -bool YES "$PWD/build/Payload/lara.app/Info.plist"

# Embed the entitlements. Prefer ldid when present, otherwise use Xcode's
# ad-hoc codesign so CI does not depend on a slow Homebrew download.
if command -v ldid >/dev/null 2>&1; then
  ldid -SConfig/lara.entitlements "$PWD/build/Payload/lara.app/lara"
else
  echo "ldid not found; signing with codesign (ad-hoc + entitlements)"
  codesign --force --sign - --timestamp=none \
    --entitlements Config/lara.entitlements \
    "$PWD/build/Payload/lara.app/lara"
fi
(cd "$PWD/build" && /usr/bin/zip -qry lara.ipa Payload)

echo
echo "build successful!"
echo "ipa at: build/lara.ipa"
exit 0
