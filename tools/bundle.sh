#!/bin/sh
# Builds build/Transfuse.app for Apple silicon, or build/intel/Transfuse.app with "intel".
# Blood 0.0.30 can't link with Apple clang 16 (anomalyco/blood#1926). If yours is that old,
# put a newer clang in .toolchain/ or set BLOOD_CC.
set -eu
cd "$(dirname "$0")/.."
lto=off
if [ -z "${BLOOD_CC:-}" ] && [ -x .toolchain/bin/clang ]; then
  export BLOOD_CC="$PWD/.toolchain/bin/clang"
  # With LLVM's linker beside that clang, the app gets 0.4 MB smaller.
  if [ -x .toolchain/bin/ld64.lld ]; then
    cp tools/clang.sh .toolchain/bin/clang-small
    export BLOOD_CC="$PWD/.toolchain/bin/clang-small"
    OVERLAY=$(python3 tools/pack-shaders.py build/shaders${1:+-$1} ${1:-})
    export OVERLAY
    lto=full
  fi
fi
SDKROOT=$(xcrun --show-sdk-path)
export SDKROOT
app="build/Transfuse.app"
target="arm64-apple-macosx15.0"
if [ "${1:-}" = intel ]; then
  # Without the changed shaders, a real Intel Mac shows no text (anomalyco/blood#13371).
  [ -n "${OVERLAY:-}" ] || { echo "The app for Intel needs the compiler that tools/toolchain.sh gets. Run that first, without BLOOD_CC."; exit 1; }
  app="build/intel/Transfuse.app"
  target="x86_64-apple-macosx15.0"
  export BLOOD_CPU=x86-64
  RUNTIME="$(xcrun clang -print-resource-dir)/lib/darwin/libclang_rt.osx.a"
  export RUNTIME
fi
rm -rf "$app"
# --strip-blame leaves out the source lines that a crash would name, 0.2 MB. Every check stays.
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp assets/transfuse.icns "$app/Contents/Resources/transfuse.icns"
blood build transfuse.app.main --opt z --lto "$lto" --strip-blame --target "$target" -o "$app/Contents/MacOS/transfuse"
# macOS finds the system's functions by the names in another table. Only debuggers read the ones this removes.
strip -N "$app/Contents/MacOS/transfuse"
CC=${BLOOD_CC:-clang} sh tools/engine.sh "$app/Contents/MacOS/transfuse-scripts" -target "$target"
cat > "$app/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Transfuse</string>
  <key>CFBundleIdentifier</key><string>com.transfuseapp.transfuse</string>
  <key>CFBundleExecutable</key><string>transfuse</string>
  <key>CFBundleIconFile</key><string>transfuse</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.38.0</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
# Apple silicon has pages of 16 KB, so one checksum for each of those is enough.
page=16384
[ "${1:-}" != intel ] || page=4096
codesign --force --pagesize "$page" --sign - "$app/Contents/MacOS/transfuse-scripts"
codesign --force --pagesize "$page" --sign - "$app"
du -sk "$app"
