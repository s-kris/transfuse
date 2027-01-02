#!/bin/bash
# Uses the app like a person would, in a virtual screen beside tests/server.py.
# Usage: drive-linux.sh APP PICTURES
set -eu
app=$1 out=$2 here=$(cd "$(dirname "$0")" && pwd)
export HOME; HOME=$(mktemp -d)
box=$HOME/Transfuse
openbox & wm=$!
sleep .5
# Stands in for the browser. The app looks for `xdg-open` by name.
mkdir "$HOME/bin"; printf '#!/bin/sh\nexec curl -sL -o "$HOME/page.html" "$1"\n' > "$HOME/bin/xdg-open"; chmod +x "$HOME/bin/xdg-open"
export PATH="$HOME/bin:$PATH"
"$app" & pid=$!
trap 'kill $wm $pid 2>/dev/null || true' EXIT
# Tries a command until it works, for up to 15 seconds.
wait_for() { for _ in $(seq 150); do "$@" >/dev/null 2>&1 && return; sleep .1; done; return 1; }
wait_for xdotool search --onlyvisible --name '^Transfuse$'
win=$(xdotool search --onlyvisible --name '^Transfuse$' | head -1)
xdotool windowactivate --sync "$win"

shot() { echo "$SECONDS s: $1"; import -window root "$out-$1.png"; }
click() { xdotool mousemove --window "$win" "$1" "$2"; sleep .06; xdotool click 1; sleep .15; }
key() { xdotool key --clearmodifiers "$1"; sleep .12; }
say() { xdotool type --delay 12 "$1"; sleep .15; }
# Types in Search, so that what comes first in the list doesn't depend on its order. Nothing shows the whole list again.
look() { click 70 67; key ctrl+a; key BackSpace; [ -z "$1" ] || say "$1"; }
# What the reply pane holds, by way of the clipboard.
reply() { click 900 400; key ctrl+a; key ctrl+c; timeout 5 xclip -o -selection clipboard; }
# Whether the reply pane holds all of these texts.
holds() { local got text; got=$(reply); for text; do [[ $got == *"$text"* ]] || return 1; done; }
expect() { for _ in $(seq 15); do holds "$@" && return; done; return 1; }
# Waits until these are the last requests the server got, and for the window to show the reply.
sent() { wait_for ends "$1" || fail "sending $1"; sleep .4; }
ends() { [[ $(curl -s localhost:8765/seen) == *"$1\"]" ]]; }
memory() { awk '/^Pss:/{print $2}' "/proc/$pid/smaps_rollup"; }
# Imports a file through the system's dialog. $2 names the pictures, and $3 is a file it makes.
pick() { click 196 28; dialog "$1" "$2" "Import a collection"; wait_for test -f "$box/$3" || true; sleep .4; shot "$2"; }
# Picks a file in the open dialog, whose title starts with $3.
dialog() {
    wait_for xdotool search --onlyvisible --name "$3" || fail 'opening the file dialog'
    sleep .7
    shot "$2-dialog"
    dialog=$(xdotool search --onlyvisible --name "$3" | head -1)
    xdotool windowactivate --sync "$dialog"
    # Pasted, because the dialog completes what is typed.
    printf %s "$1" | xclip -selection clipboard
    key ctrl+l; key ctrl+a; key ctrl+v; sleep .5
    # The first press can only accept the path. The next one closes the dialog.
    for how in Return Return ok ok; do
        xdotool search --onlyvisible --name "$3" >/dev/null || break
        if [ $how = ok ]; then
            eval "$(xdotool getwindowgeometry --shell "$dialog" | grep -E '^(X|Y|WIDTH|HEIGHT)=')"
            echo "dialog at $X,$Y size $WIDTH,$HEIGHT"
            xdotool mousemove $((X + WIDTH - 40)) $((Y + HEIGHT - 34)); sleep .3; xdotool click 1
        else
            key $how
        fi
        for _ in $(seq 12); do xdotool search --onlyvisible --name "$3" >/dev/null || break; sleep .1; done
    done
    xdotool windowactivate --sync "$win"
}
fail() { shot failed; echo "FAILED: $1"; exit 1; }

sleep 2
echo "RESULT memory idle: $(memory) KB"
printf 'nothing' | xclip -selection clipboard; click 750 338; shot welcome   # Paste a curl command, on the first screen
printf 'curl localhost:8765/users' | xclip -selection clipboard; click 750 338
click 700 66; key Return; sent 'GET /users'
shot reply
echo "RESULT memory with a reply: $(memory) KB"
expect 'Ada Lovelace' || fail 'copying a reply'
click 790 725; shot hex          # Hex, under the reply
expect '000000  7b 22 75 73' || fail 'showing the bytes of a reply'
click 844 725; shot base64       # Base64, beside it
expect 'eyJ1c2VycyI6' || fail 'showing a reply as Base64'

click 90 28                      # New request
click 700 66; say 'wrong.test'
xdotool mousemove --window "$win" 900 66 mousedown 1; sleep .1   # Dragging over the address selects it
xdotool mousemove --window "$win" 600 66; sleep .1; xdotool mousemove --window "$win" 340 66; sleep .1; xdotool mouseup 1; sleep .15
shot dragged; say 'localhost:8765/x'
click 300 26; say 'Name to select'   # and dragging over the name selects that
xdotool mousemove --window "$win" 440 26 mousedown 1; sleep .1
xdotool mousemove --window "$win" 340 26; sleep .1; xdotool mousemove --window "$win" 250 26; sleep .1; xdotool mouseup 1; sleep .15
shot name-dragged; key ctrl+c
[ "$(timeout 5 xclip -o -selection clipboard)" = 'Name to select' ] || fail 'selecting the name of a request with the mouse'
key BackSpace
click 300 66; xdotool mousemove --window "$win" 300 134; sleep .2
shot menu                        # POST is lit under the mouse
key Down; shot menu-keys; key Return   # and the arrow keys pick it
click 382 116                    # Body
printf '{"pasted": "日本語 é", "n": 1}' | xclip -selection clipboard
click 400 300; key ctrl+v; say ' '
key ctrl+Return; sent '/x'
shot post
expect '"method": "POST"' || fail 'picking POST'
expect '日本語 é' || fail 'pasting a body'

click 90 28                      # A request that signs in through the browser
click 700 66; say 'localhost:8765/mine'
click 323 116                    # Headers
printf 'Authorization: OAuth2 grant=authorization_code token_url=http://localhost:8765/oauth/token auth_url=http://localhost:8765/oauth/authorize client_id=me' | xclip -selection clipboard
click 400 300; key ctrl+v
click 430 116; shot auth         # Auth
click 700 66; key Return; sent 'GET /mine'
shot signed-in
expect 'Bearer authorization_code-1' || fail 'signing in through the browser'
click 785 116; shot sent         # Sent
expect 'GET /mine HTTP/1.1' 'Authorization: Bearer (hidden)' || fail 'showing what was sent'
click 663 116                    # Reply
wait_for grep -q 'You can close this tab' "$HOME/page.html" || fail 'answering the browser'
[ "$(stat -c %a "$box/.tokens")" = 600 ] || fail 'keeping the token private'

click 90 28                      # A form with a file
click 700 66; say 'localhost:8765/upload'
click 300 66; click 300 134      # POST
click 382 116; click 400 156; click 400 252   # Body, Form with files
printf 'inside the file é' > "$HOME/my file.txt"
click 575 196; dialog "$HOME/my file.txt" upload 'Choose a file'; sleep .4; shot upload
click 700 66; key Return; sent 'POST /upload'
shot uploaded
expect 'inside the file é' 'filename=\"my file.txt\"' || fail 'uploading a file'
click 265 116; click 320 156; say 'q'; click 480 156; say 'a b'; shot query   # Query
wait_for grep -rq '/upload?q=a%20b' "$box" || fail 'changing the query'

click 90 28; click 700 66        # A pasted curl command, and the same one copied
printf "curl 'localhost:8765/pasted' \\\\\n  -H 'X-A: it'\\\\''s' \\\\\n  -d '{\"a\":\n 1}'" | tee /dev/stderr | xclip -selection clipboard
key ctrl+v; sleep .3; key ctrl+Return; sent 'POST /pasted'
shot curl
expect "it's" '{\"a\":\n 1}' || fail 'pasting a curl command'
click 823 26; click 823 92; wait_for eval 'timeout 5 xclip -o -selection clipboard | grep -q "^curl"' || fail 'copying a curl command'
got=$(bash -c "$(timeout 5 xclip -o -selection clipboard) -s")
echo "$got" | grep -q "it's" && echo "$got" | grep -qF '{\"a\":\n 1}' || fail 'copying a curl command'

click 90 28; click 700 66        # Other languages, in the address and in the body
printf 'localhost:8765/سلام/دنیا?q=日本' | xclip -selection clipboard; key ctrl+v
click 300 66; click 300 134; click 382 116   # POST, Body
printf '{\n  "نام": "سلام دنیا 123",\n  "mixed": "name: سلام (خوب), ok",\n  "עברית": "שלום",\n  "日本語": "한국어 中文",\n  "हिन्दी": "नमस्ते", "ไทย": "สวัสดี"\n}' | xclip -selection clipboard
click 400 300; key ctrl+v; key ctrl+Return; sent 'POST /%D8%B3%D9%84%D8%A7%D9%85/%D8%AF%D9%86%DB%8C%D8%A7?q=%E6%97%A5%E6%9C%AC'
shot languages
expect 'سلام دنیا 123' 'नमस्ते' || fail 'sending text in other languages'

click 90 28; click 700 66; say 'ws://localhost:8765/live'; key Return   # A WebSocket
sleep 1.5; click 400 300; say '{"n": 1}'; key ctrl+Return; sent 'WS 1 {\"n\": 1}'
shot socket
expect '  Connected' '> {"n": 1}' '< {"n": 1}' || fail 'using a WebSocket'
click 1120 66; wait_for eval 'curl -s localhost:8765/seen | grep -q "WS 8"' || fail 'closing a WebSocket'
expect '  Closed' || fail 'showing that a WebSocket is closed'

click 90 28; click 700 66; say 'grpc://localhost:8771'   # gRPC: finds the methods, takes the first and calls it
click 343 116; click 300 152; sleep 1; shot grpc-menu; key Down; key Return; click 1120 66; sleep .5
shot grpc
expect '"all": {' '"maybe": 0' || fail 'calling a gRPC method'
click 90 28; click 700 66; say 'grpc://localhost:8771/shop.Orders/Chat'; click 343 116; click 400 300; say '{"text": "hi"}'; key ctrl+Return; sleep 1; click 1120 66
expect '> {"text": "hi"}' '"got hi"' '  0 OK' || fail 'using a gRPC stream'
shot grpc-stream
click 90 28; click 700 66; say 'grpcs://demo.connectrpc.com/connectrpc.eliza.v1.ElizaService/Say'; key Return; sleep 2
shot grpc-encrypted
expect '"sentence": "' || fail 'calling a gRPC method with encryption'
click 90 28; click 700 66; say 'grpc://localhost:8774'; click 343 116; click 400 152   # A server that needs its .proto file
dialog "$here/grpc/shop.proto" proto 'Choose a file'; sleep .6; shot proto; key Down; key Return; click 1120 66; sleep .5
expect '"all": {' '"maybe": 0' || fail 'using a .proto file'

pick "$here/collection.json" import Shop/Teapot.http
ls -1 "$box"
[ -f "$box/Shop/Users/Add.http" ] && [ -f "$box/Shop/Teapot.http" ] || fail 'importing'

look Shop/; click 178 106; look ''; shot run-ask; click 1144 305; sleep .5   # A mock server with the example from the collection
curl -s -m 5 localhost:4010/teapot | grep -qF '{"mock": true}' || fail 'answering as a mock server'
sleep .3; shot mock; click 1147 232; sleep .3
! curl -s -m 2 localhost:4010/teapot || fail 'stopping the mock server'
click 1028 159   # Runs the Shop folder
wait_for ends 'GET /teapot", "POST /users", "GET /users' || fail 'running a folder'
sleep .4; shot run
click 900 259; shot run-open; click 700 66; key Return; sleep .5   # Opens one from the list and sends it

pick "$here/bruno/opencollection.yml" bruno Ward/Ping.http
wait_for grep -q 'token=abc' "$box/.Local.secrets" && ! grep -q abc "$box/Local.env" && grep -q 'GET {{host}}/ping' "$box/Ward/Ping.http" || fail 'importing from Bruno'
look Ward/; click 100 135; look ''; click 700 66; key Return; sent 'GET /ping'   # Ping, in the Ward folder
shot bruno-sent
expect '/ping' 'Bearer abc' || fail 'filling in the environment'
click 905 26; sleep .4; shot share; click 302 381; sleep .3; shot share-one; click 302 429; sleep .3; shot share-ticked   # Shares it, with its token and one thing more
click 817 208; dialog "$HOME/ping.json" share 'Save the file to share'
wait_for grep -q '"abc"' "$HOME/ping.json" || fail 'saving a file to share'
[ "$(stat -c %a "$HOME/ping.json")" = 600 ] || fail 'keeping a shared file private'
sleep .3; shot share-saved; key Escape   # It stays open, to say where the file went
pick "$HOME/ping.json" shared Ping/Ping.http
wait_for grep -q 'token=abc' "$box/Ping/.variables.secrets" && ! grep -q abc "$box/Ping/variables.env" || fail 'importing a shared file'
sleep .3; shot shared-offer; click 302 411; sleep .3; shot shared-ticked; click 867 301; sleep .4; shot shared-added
wait_for grep -q 'Ping/Ping' "$box/.history" || fail 'adding the history from a shared file'
click 1090 26; shot envs; click 1090 121   # The Prod environment
wait_for grep -qx Prod "$box/.environment" || fail 'switching the environment'
click 470 116; shot variables
click 1090 26; click 1090 91                         # and Local again
pick "$here/bru/bruno.json" bru "Old/Old ping.http"
[ -f "$box/Old/Old ping.http" ] || fail 'importing .bru files'
pick "$here/postman-backup.zip" backup Billing/Pay.http
[ -f "$box/Billing/Pay.http" ] && wait_for grep -q 'GET {{host}}/users' "$box/Shop 2/Users/List.http" || fail 'importing a Postman backup'

# Opens one of the groups of the settings, from 0 for Look to 5 for App.
group() { click 234 $((142 + 32 * $1)); sleep .3; }
key ctrl+comma; sleep .3; shot settings-top
group 1; click 862 224; say 'DejaVu Sans'; sleep .3; shot font-uneven; key ctrl+a; say 'DejaVu Sans Mono'   # The font
group 2; click 962 185; key ctrl+s; shot keys-refused; key ctrl+shift+e; sleep .2; shot keys   # New keys for Send
wait_for grep -qx 'keys send shift e' "$box/.view" && grep -qx 'font DejaVu Sans Mono' "$box/.view" || fail 'choosing a font and new keys'
pings() { curl -s localhost:8765/seen | grep -o /ping | wc -l; }
before=$(pings); more() { [ "$(pings)" -gt "$before" ]; }
key ctrl+shift+e; wait_for more || fail 'sending with the new keys'
sleep .4; shot font
key ctrl+comma; sleep .3; group 3; shot settings-requests; group 4; shot settings-network
group 5; click 952 344; sleep 3; shot settings   # Check now
group 0; click 879 150; shot light; click 952 150; key Escape   # The light look, and then the dark one
click 700 66; key End; say '?changed=1'
xdotool key --clearmodifiers alt+F4
closed() { ! kill -0 $pid; }
wait_for closed || fail 'closing'
grep -rq 'changed=1' "$box" || fail 'saving on close'

# Opens the app again, saves a backup, loses a request and gets it back.
# The second time, the app would look for updates and be counted as a new user.
echo off > "$box/.updates"
"$app" & pid=$!
wait_for xdotool search --onlyvisible --name '^Transfuse$'
win=$(xdotool search --onlyvisible --name '^Transfuse$' | head -1)
xdotool windowactivate --sync "$win"; sleep .5
key ctrl+comma; sleep .3; group 3
click 942 597; dialog "$HOME/kept.zip" keep 'Save a backup'
wait_for test -s "$HOME/kept.zip" || fail 'saving a backup'
sleep .4; shot kept
rm "$box/Billing/Pay.http"
click 856 588; dialog "$HOME/kept.zip" restore 'Choose a file'
sleep .5; shot restore-ask; click 962 599
wait_for test -f "$box/Billing/Pay.http" || fail 'restoring a backup'
ls "$box"/*.zip || fail 'keeping what was there before restoring'
sleep .4; shot restored
# It is empty, because the dialog would complete the path with what is inside.
mkdir -p "$HOME/team é"
click 859 149; dialog "$HOME/team é" folder 'Choose a folder for your requests'   # The requests in another folder
wait_for grep -qx "$HOME/team é" "$box/.folder" || fail 'choosing another folder'
test -f "$HOME/team é/.view" || fail 'taking the settings to another folder'
sleep .4; shot folder
xdotool key --clearmodifiers alt+F4
wait_for closed || fail 'closing after restoring'

# The window opens with the size it had.
open_again() { "$app" & pid=$!; wait_for xdotool search --onlyvisible --name '^Transfuse$'; win=$(xdotool search --onlyvisible --name '^Transfuse$' | head -1); sleep 1.5; }
size() { xdotool getwindowgeometry --shell "$win" | grep -E 'WIDTH|HEIGHT' | xargs; }
open_again
first=$(size)
xdotool windowsize "$win" 950 610; sleep 1.5
sized=$(size)
xdotool windowactivate --sync "$win"; xdotool key --clearmodifiers alt+F4
wait_for closed || fail 'closing after resizing'
open_again
echo "Window: $first, then $sized, and opened again $(size). Kept: $(cat "$HOME/team é/.layout")"
[ "$first" != "$sized" ] && [ "$sized" = "$(size)" ] || fail 'remembering the size of the window'

# A maximised window opens maximised, and goes back to the size it had before. Full screen doesn't count.
maximised() { [ "$(xprop -id "$win" _NET_WM_STATE | grep -o MAXIMIZED | wc -l)" -eq 2 ]; }
full() { xprop -id "$win" _NET_WM_STATE | grep -q FULLSCREEN; }
is_size() { [ "$(size)" = "$1" ]; }
close_it() { xdotool windowactivate --sync "$win"; xdotool key --clearmodifiers alt+F4; wait_for closed || fail "closing $1"; }
wmctrl -i -r "$win" -b add,maximized_vert,maximized_horz; wait_for maximised || fail 'maximising the window'
sleep 1.5; large=$(size); close_it 'a maximised window'
open_again; wait_for maximised || fail 'opening maximised again'
sleep .5; shot maximised
echo "Maximised: $large, and opened again $(size). Kept: $(cat "$HOME/team é/.layout")"
is_size "$large" || fail 'filling the screen again'
wmctrl -i -r "$win" -b remove,maximized_vert,maximized_horz
wait_for is_size "$sized" || fail "going back to $sized after opening maximised, it is $(size)"
sleep 1.5; xdotool windowactivate --sync "$win"; key F11; wait_for full || fail 'full screen'
sleep 1.5; close_it 'a full screen window'
open_again
! maximised && ! full && is_size "$sized" || fail "opening at $sized again, it is $(size)"

# A file that is dragged from another window.
printf '%s' '{"info": {"name": "Dropped"}, "item": [{"name": "Users", "request": "http://a.test/users"}]}' > "$HOME/my é file.json"
python3 "$here/drag-file.py" "$HOME/my é file.json" & files=$!
wait_for xdotool search --onlyvisible --name '^Files to drag$' || fail 'opening the window with files'
from=$(xdotool search --onlyvisible --name '^Files to drag$' | head -1)
xdotool windowmove "$from" 1060 620; xdotool windowactivate --sync "$from"; sleep .3
xdotool mousemove --window "$from" 60 60 mousedown 1; sleep .2
for x in 70 80 90 100; do xdotool mousemove --window "$from" $x 60; sleep .05; done
for x in 600 500 400; do xdotool mousemove --window "$win" $x 300; sleep .1; done
sleep .4; shot over; xdotool mouseup 1
wait_for test -f "$HOME/team é/Dropped/Users.http" || fail 'importing a file that was dropped on the window'
sleep .4; shot dropped; kill $files
xdotool windowactivate --sync "$win"; xdotool key --clearmodifiers alt+F4
wait_for closed || fail 'closing the last time'

# The requests in git.
old=$HOME width=1180 height=740
git_open() { export HOME=$1; open_again; xdotool windowactivate --sync "$win"; }
git_settings() { key ctrl+comma; }
press_return() { key Return; }
git_close() { close_it 'after using git'; }
. "$here/drive-git.sh"
use_git "$old/git one"
get_git "$old/git two" "$old/git one"
echo "RESULT everything worked"
