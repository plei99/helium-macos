#!/bin/bash
set -euo pipefail

version=$1
arch=$2
name="helium-sidebar_${version}_${arch}-macos.dmg"
image="release_asset/$name"
expected=$(awk '$1 == "sha256:" {print $2}' "$name.hashes.md")
[[ "$expected" =~ ^[a-f0-9]{64}$ ]]
printf '%s  %s\n' "$expected" "$image" | shasum -a 256 -c -
hdiutil verify "$image"

mount_dir=$(mktemp -d)
hdiutil attach -readonly -nobrowse -noautoopen -mountpoint "$mount_dir" "$image"
trap 'hdiutil detach "$mount_dir" && rmdir "$mount_dir"' EXIT
app="$mount_dir/Helium Sidebar.app"
info="$app/Contents/Info.plist"
[[ $(plutil -extract CFBundleShortVersionString raw "$info") == "$version" ]]
[[ $(plutil -extract CFBundleIdentifier raw "$info") == net.imput.helium.sidebar ]]
lipo "$app/Contents/MacOS/Helium Sidebar" -verify_arch "$arch"
lipo "$app/Contents/Frameworks/Helium Sidebar Framework.framework/Helium Sidebar Framework" -verify_arch "$arch"
codesign --verify --deep --verbose=1 "$app"
