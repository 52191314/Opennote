#!/bin/bash
# Modified with GPT-6 Codex.

# Preserve the Opennote PNG masters when compiling legacy vector assets.
for svg_file in assets/icon/*.svg; do
  case "$svg_file" in
    assets/icon/icon.svg|assets/icon/icon_opaque.svg|assets/icon/icon_ios_*.svg) continue ;;
  esac
  png_file="${svg_file%.svg}.png"
  echo "Rasterizing $svg_file..."
  rsvg-convert -o "$png_file" "$svg_file"
done
echo

# Use the icons_launcher package to generate icons as a starting point
echo "Generating icons with icons_launcher..."
dart run icons_launcher:create
echo

# Re-generate android icons because icons_launcher' are pixelated
echo "Replacing android icons"
function replace_android_icons() {
  local normalSize=$1
  local adaptiveSize=$2
  local sizeName=$3
  echo "Resizing icon_maskable.svg to ${sizeName} (${adaptiveSize}px)"
  rsvg-convert -o "android/app/src/main/res/mipmap-${sizeName}/ic_launcher_foreground.png" assets/icon/icon_maskable.svg -w $adaptiveSize -h $adaptiveSize
  echo "Resizing icon_monochrome.svg to ${sizeName} (${adaptiveSize}px)"
  rsvg-convert -o "android/app/src/main/res/mipmap-${sizeName}/ic_launcher_monochrome.png" assets/icon/icon_monochrome.svg -w $adaptiveSize -h $adaptiveSize
  echo "Resizing icon.svg to ${sizeName} (${normalSize}px)"
  rsvg-convert -o "android/app/src/main/res/mipmap-${sizeName}/ic_launcher.png" assets/icon/icon.svg -w $normalSize -h $normalSize
}
replace_android_icons 48 108 mdpi
replace_android_icons 72 162 hdpi
replace_android_icons 96 216 xhdpi
replace_android_icons 144 324 xxhdpi
replace_android_icons 192 432 xxxhdpi
echo

echo "Compiling Apple icons from the Opennote master"
dart run scripts/generate_apple_icons.dart || exit 1

# No macOS rasters are generated since macOS 26+ uses AppIcon.icon bundled with svg layers

echo All done!
