#!/bin/bash
# An old Mac app updates itself. It takes over the mouse and puts the app in /Applications, so run it on a spare Mac.
# Usage: update-mac.sh OLD.zip WEB VERSION PICTURES. WEB is a folder with the new version, and tests/old-app.sh makes the old app.
set -eu
old=$1 web=$2 version=$3 out=$4 here=$(cd "$(dirname "$0")" && pwd)
app=/Applications/Transfuse.app exe=/Applications/Transfuse.app/Contents/MacOS/transfuse home=$(mktemp -d)
[ ! -e "$app" ] || { echo "There is a $app already"; exit 1; }
cc "$here/hand.c" -o "$home/hand" -framework ApplicationServices -framework Carbon
hand() { "$home/hand" "$@"; }
shot() { screencapture -x "$out/$1.png"; }
fail() { shot failed; cat "$out/server.txt"; ls -la /Applications ~/Transfuse; echo "FAILED: $1"; exit 1; }
wait_for() { for _ in $(seq 300); do "$@" >/dev/null 2>&1 && return; sleep .1; done; return 1; }
asked() { [ "$(grep -c 'GET /latest' "$out/server.txt")" -ge 2 ]; }   # Once by this script
python3 "$here/web.py" "$web" 2> "$out/server.txt" & server=$!
# The bash of macOS says that all is well when it stops at a name that isn't set, so only the last line says so.
worked=
trap 'kill $server; pkill -f "$exe" || true; [ -n "$worked" ] || exit 1' EXIT
mkdir -p ~/Transfuse
echo 1 > ~/Transfuse/.updates
echo off > ~/Transfuse/.usage   # Answers the notice that would be in the place of the button
echo 'GET http://127.0.0.1:8766/latest' > ~/Transfuse/Mine.http
ditto -x -k "$old" /Applications
ditto -x -k "$web/v$version/transfuse-mac-$(uname -m).zip" "$home/new"
# The app asks only once a day, so the server has to be there first.
wait_for curl -fs http://127.0.0.1:8766/latest || fail 'starting the server'
open -n "$app"
wait_for pgrep -f "$exe" || fail 'opening the old app'
first=$(pgrep -f "$exe")
wait_for hand window "$first" || fail 'showing the old app'
wait_for asked || fail 'asking for a new version'
sleep 3; shot before
read -r left top _ height < <(hand window "$first")
# The first click can get lost while macOS still shows something of its own.
for _ in 1 2 3; do
    hand click $((left + 120)) $((top + height - 59)); sleep 2
    grep -q transfuse-update.txt "$out/server.txt" && break
done
changed() { now=$(pgrep -f "$exe") && [ "$now" != "$first" ] && ! kill -0 "$first" && hand window "$now"; }
wait_for changed || fail 'closing the old app and opening the new one'
sleep 2; shot after
diff -r "$app" "$home/new/Transfuse.app" || fail 'putting the new app in place'
[ -z "$(find /Applications -maxdepth 1 -name '.transfuse*')" ] || fail 'leaving nothing behind'
grep -q latest ~/Transfuse/Mine.http || fail 'keeping the requests'
grep -q "GET /v$version/transfuse-mac-$(uname -m).zip" "$out/server.txt" || fail 'taking the app for this chip'
worked=1
echo 'RESULT the update worked'
