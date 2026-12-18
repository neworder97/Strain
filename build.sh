#!/bin/bash
set -euo pipefail
mkdir -p build/Payload/Strain.app
c++ -std=c++17 test.cpp -o build/test
build/test
app=build/Payload/Strain.app
xcrun --sdk iphoneos clang++ -isysroot "$(xcrun --sdk iphoneos --show-sdk-path)" -target arm64-apple-ios16.0 -std=c++17 -fobjc-arc -O2 -framework CoreGraphics -framework UIKit -framework Foundation -framework QuartzCore -framework SceneKit main.mm -o "$app/Strain"
cp Info.plist "$app/"
plutil -lint "$app/Info.plist"
cd build
rm -f Strain.ipa
zip -qr Strain.ipa Payload
unzip -t Strain.ipa
