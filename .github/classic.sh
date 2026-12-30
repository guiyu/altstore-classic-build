#!/bin/bash
set -euo pipefail
revision=bc46c15220672b0ea437326ce7f6b63b9fbe162c
root=$(mktemp -d)
cd "$root"
git init -q
git remote add origin https://github.com/altstoreio/AltStore.git
git fetch --depth=1 origin "$revision"
git checkout --detach FETCH_HEAD
test "$(git rev-parse HEAD)" = "$revision"
git submodule update --init --recursive --jobs 4
git submodule status --recursive
sed -i '' -e '/BF088D352501A821008082D9 .*AltSign-Dynamic.*,$/d' -e '/D52DD35D2AAA89A600A7F2B6 .*AltSign-Dynamic.*,$/d' AltStore.xcodeproj/project.pbxproj
build_target() {
  xcodebuild -workspace AltStore.xcworkspace -configuration Release -quiet 'OTHER_CFLAGS=$(inherited) -Wno-error=implicit-int-conversion-on-negation' "$@" build
}
if [[ "$TARGET" == mac ]]; then
build_target -scheme AltServer -destination 'generic/platform=macOS' -derivedDataPath build ARCHS=x86_64 ONLY_ACTIVE_ARCH=NO MACOSX_DEPLOYMENT_TARGET=13.0 CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=
mac=build/Build/Products/Release/AltServer.app
lipo "$mac/Contents/MacOS/AltServer" -verify_arch x86_64
find "$mac/Contents" -depth \( -name '*.app' -o -name '*.xpc' -o -name '*.framework' -o -name '*.appex' \) -print0 | while IFS= read -r -d '' item; do
  if ! codesign --verify --strict "$item"; then
    codesign -f -s - --preserve-metadata=entitlements,identifier,flags "$item"
  fi
done
codesign -f -s - --preserve-metadata=entitlements,identifier,flags "$mac"
ditto -c -k --keepParent "$mac" "$OUT/AltServer.zip"
codesign --verify --verbose=3 --deep --strict "$mac"
else
mkdir objects
lipo Dependencies/libcurl/libcurl.a -thin arm64 -output thin.a
(cd objects && ar -x ../thin.a && chmod 644 *.o)
libtool -static -o Dependencies/libcurl/libcurl.a objects/*.o
build_target -scheme AltStore -destination 'generic/platform=iOS' -derivedDataPath build-ios IPHONEOS_DEPLOYMENT_TARGET=17.4 CODE_SIGNING_ALLOWED=NO
mkdir Payload
app=Payload/AltStore.app
ditto build-ios/Build/Products/Release-iphoneos/AltStore.app "$app"
find "$app" -depth -name '*.framework' -exec codesign -f -s - {} \;
codesign -f -s - --entitlements AltWidget/AltWidgetExtension.entitlements "$app"/PlugIns/*.appex
codesign -f -s - --entitlements AltStore/AltStore.entitlements "$app"
codesign --verify --deep --strict "$app"
zip -qry "$OUT/AltStore.ipa" Payload
fi
(cd "$OUT" && shasum -a 256 * > SHA256SUMS)
