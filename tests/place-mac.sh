#!/bin/bash
# Checks how an update takes the place of the Mac app, without opening it. Usage: place-mac.sh SIGNED.zip VERSION
set -eu
zip=$(cd "$(dirname "$1")" && pwd)/$(basename "$1") version=$2 here=$(cd "$(dirname "$0")" && pwd)
home=$(mktemp -d)
# The bash of macOS says that all is well when it stops at a name that isn't set, so only the last line says so.
worked=
trap 'chmod -R u+w "$home"; rm -rf "$home"; [ -n "$worked" ] || exit 1' EXIT
sed -n '/^priv const PLACE_MAC/,/^"#/p' "$here/../src/install.blood" | sed '1d;$d' > "$home/place.sh"
[ -s "$home/place.sh" ]
apps="$home/My Apps" app="$home/My Apps/Transfuse.app"
# Puts an old app there, and gives `file` a zip to install.
fresh() { rm -rf "$apps"; mkdir -p "$app/Contents"; echo old > "$app/Contents/old"; cp "$1" "$home/new.zip"; }
place() { /bin/sh "$home/place.sh" "$home/new.zip" "$app" "$1" 2>"$home/why" || true; }
fail() { echo "FAILED: $1"; cat "$home/why"; ls -laR "$apps" | head -20; exit 1; }
alone() { [ "$(ls -A "$apps")" = Transfuse.app ]; }
stays() {
    [ "$(place "$2")" != placed ] || fail "$1: it was installed"
    [ -e "$app/Contents/old" ] && alone || fail "$1: the old app didn't stay as it was"
    echo "ok: $1"
}

fresh "$zip"
[ "$(place "$version")" = placed ] || fail 'installing'
[ ! -e "$app/Contents/old" ] && alone && [ ! -e "$home/new.zip" ] || fail 'leaving nothing behind'
codesign --verify --deep --strict "$app"
xcrun stapler validate -q "$app"
echo 'ok: the signed app'

fresh "$zip"; stays 'another version' 99.0.0
fresh "$here/server.py"; stays 'not a zip' "$version"
# An app that someone changed, one that someone else signed, and one without a signature.
mkdir "$home/bad"; ditto -x -k "$zip" "$home/bad"
pack() { rm -f "$home/bad.zip"; ditto -c -k "$home/bad" "$home/bad.zip"; fresh "$home/bad.zip"; }
echo more >> "$home/bad/Transfuse.app/Contents/Resources/transfuse.icns"; pack; stays 'a changed app' "$version"
codesign --force --deep --sign - "$home/bad/Transfuse.app" 2>/dev/null; pack; stays 'an app with another signature' "$version"
codesign --remove-signature "$home/bad/Transfuse.app"; pack; stays 'an app without a signature' "$version"
rm -rf "$home/bad/Transfuse.app"; pack; stays 'a zip without the app' "$version"
# A folder where this user can't write.
fresh "$zip"; chmod 555 "$apps"; stays 'a folder of the administrator' "$version"; chmod 755 "$apps"
worked=1
