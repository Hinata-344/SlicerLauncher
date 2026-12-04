#!/bin/zsh
set -e
cd "$(dirname "$0")"
A="3D Launcher.app"
rm -rf "$A"; mkdir -p "$A/Contents/MacOS" "$A/Contents/Resources"
swiftc -O main.swift -o "$A/Contents/MacOS/3DLauncher"
cp Info.plist "$A/Contents/Info.plist"
cp AppIcon.icns "$A/Contents/Resources/"
codesign --force --sign - "$A"
echo "Built: $A"
