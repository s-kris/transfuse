#!/bin/bash
# Uses the app on the Mac you work on. It stays in the background and leaves the mouse, the keyboard and the clipboard alone.
# It tries less than tests/drive-mac.sh, which needs a spare Mac: no pasting and no file dialogs.
# Usage: use-mac.sh APP PICTURES
set -eu
app=$(cd "$1" && pwd) out=$2 here=$(cd "$(dirname "$0")" && pwd)
home=$(mktemp -d) pid=
box=$home/Transfuse
if curl -s localhost:8765/seen >/dev/null; then echo 'Another test is using port 8765.'; exit 1; fi
python3 "$here/server.py" 2>/dev/null & server=$!
# The bash of macOS says that all is well when it stops at a name that isn't set, so only the last line says so.
worked=
trap 'kill $server $pid 2>/dev/null || true; [ -n "$worked" ] || exit 1' EXIT
wait_for() { for _ in $(seq 100); do "$@" >/dev/null 2>&1 && return; sleep .1; done; return 1; }
fail() { echo "FAILED: $1"; exit 1; }
seen() { curl -s localhost:8765/seen; }
wait_for seen || fail 'starting the test server'
cc -arch "$(lipo -archs "$app/Contents/MacOS/transfuse")" -fobjc-arc -dynamiclib "$here/inside.m" -o "$home/inside.dylib" -framework Cocoa
mkdir -p "$box/Shop"
printf 'GET http://127.0.0.1:8765/users\n' > "$box/Test.http"
printf 'GET http://127.0.0.1:8765/users\n' > "$box/Shop/List.http"
printf 'GET http://127.0.0.1:8765/teapot\n' > "$box/Shop/Teapot.http"
echo off > "$box/.updates"
printf '%s' '{"info": {"name": "Dropped"}, "item": [{"name": "Users", "request": "http://a.test/users"}]}' > "$home/my é file.json"
cat > "$home/steps" <<STEPS
system dark
mark $home/open
click 75 163
click 1124 66
wait .4
mark $home/sent
click 178 134
click 1034 159
wait .5
mark $home/run
click 79 56
click 302 66
click 300 134
click 700 66
type wrong.test/address
drag 900 66 340
type localhost:8765/wrong
double 515 66
mark $home/word
type typed
key 36 return
wait .5
mark $home/typed
click 79 56
click 524 116
click 400 190
type status is 200
click 400 224
type header X-Id exists
click 700 66
type localhost:8765/events/forever
key 36 return
wait .9
mark $home/stream
key 53 escape
wait .6
mark $home/checks
click 79 56
click 700 66
type ws://localhost:8765/live
key 36 return
wait .8
click 400 300
type {"type":"subscribe","channel":"orders"}
key 36 return cmd
wait .4
mark $home/live
click 1120 66
wait 1.5
mark $home/closed
click 40 716
wait .3
mark $home/history
key 43 , cmd
wait .3
mark $home/settings
click 880 148
wait .3
mark $home/light-settings
click 952 148
system light
click 807 148
key 43 , cmd
click 40 716
wait .3
mark $home/light
key 43 , cmd
click 952 148
key 43 , cmd
over $home/my é file.json
wait .3
mark $home/over
drop
wait .5
mark $home/dropped
frame $home/size1
double 120 20
wait .8
frame $home/size2
double 760 20
wait .8
frame $home/size3
click 700 66
type ?changed=1
key 12 q cmd
STEPS
start() {
    open -g -n --env HOME="$home" --env STEPS="$home/steps" --env DYLD_INSERT_LIBRARIES="$home/inside.dylib" "$app"
    wait_for pgrep -f "$app/Contents/MacOS/transfuse" || fail opening
    pid=$(pgrep -nf "$app/Contents/MacOS/transfuse")
}
start
for name in open sent run word typed stream checks live closed history settings light-settings light over dropped; do
    wait_for test -f "$home/$name" || fail "reaching $name"
    # Only the app's own window. It needs the Screen Recording permission, and the test goes on without it.
    # macOS doesn't redraw a window behind others until it is pictured, so the first picture can be old.
    for _ in 1 2; do screencapture -x -o -l "$(cat "$home/$name")" "$out-$name.png" || true; sleep 0.2; done
    rm "$home/$name"
done
closed() { ! kill -0 "$pid"; }
wait_for closed || fail closing
echo "$(seen)"
[ "$(seen)" = '["GET /users", "GET /users", "GET /teapot", "POST /typed", "GET /events/forever", "STREAM closed", "WS 1 {\"type\":\"subscribe\",\"channel\":\"orders\"}", "WS 8 \u0003\u00e8"]' ] || fail 'sending, running a folder, picking a method, stopping a stream and using a WebSocket'
[ "$(cat "$home/size1")" = "$(cat "$home/size3")" ] && [ "$(cat "$home/size1")" != "$(cat "$home/size2")" ] || fail 'a double-click on the top of the window'
[ "$(cat "$box/.theme")" = Dark ] || fail 'keeping the appearance'
[ "$(wc -l < "$box/.history")" -eq 6 ] || fail 'keeping the history'
[ -f "$box/Dropped/Users.http" ] || fail 'importing a file that was dropped on the window'
grep -rq 'changed=1' "$box" || fail 'saving on close'
# A window that is zoomed opens that way again, and goes back to the size it had.
printf '%s\n' 'double 120 20' 'wait 1' 'key 12 q cmd' > "$home/steps"
start; wait_for closed || fail 'closing a zoomed window'
printf '%s\n' "frame $home/size4" 'double 120 20' 'wait 1' "frame $home/size5" 'key 12 q cmd' > "$home/steps"
start; wait_for closed || fail 'closing after a zoomed window'
echo "Window: $(cat "$home/size1"), zoomed $(cat "$home/size2"), opened again $(cat "$home/size4"), then $(cat "$home/size5"). Kept: $(cat "$box/.layout")"
[ "$(cat "$home/size4")" = "$(cat "$home/size2")" ] && [ "$(cat "$home/size5")" = "$(cat "$home/size1")" ] || fail 'opening a zoomed window again'
worked=1
echo "RESULT everything worked"
