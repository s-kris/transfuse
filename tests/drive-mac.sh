#!/bin/bash
# Uses the app like a person would, beside tests/server.py.
# It takes over the mouse, the keyboard and the clipboard, so run it on a spare Mac.
# Usage: drive-mac.sh APP PICTURES
set -eu
app=$1 out=$2 here=$(cd "$(dirname "$0")" && pwd)
home=$(mktemp -d)
box=$home/Transfuse
cc "$here/hand.c" -o "$home/hand" -framework ApplicationServices -framework Carbon
tool=$home/hand
hand() { "$tool" "$@"; }
export LC_ALL=en_US.UTF-8

shot() { screencapture -x "$out-$1.png"; }
fail() { shot failed; ls -1 "$box" || true; echo "FAILED: $1"; exit 1; }
click() { hand click $((left + $1)) $((top + $2)); sleep .5; }
key() { hand key "$@"; sleep .4; }
A=0 C=8 G=5 Q=12 V=9 RETURN=36 ESCAPE=53 END=119 DELETE=51
paste() { printf %s "$1" | pbcopy; key $V cmd; }
# Types in Search, so that what comes first in the list doesn't depend on its order. Nothing shows the whole list again.
look() { click 70 95; key $A cmd; key $DELETE; [ -z "$1" ] || paste "$1"; }
# What the reply pane holds, by way of the clipboard.
reply() { click 900 400; key $A cmd; key $C cmd; pbpaste; }
# Goes to a path in the open dialog, and accepts it. $2 names the pictures. With $3, the path is pasted.
# There is no click in the dialog first: it has to have the keyboard already.
accept() {
    sleep 3; shot "$2-dialog"
    key $G cmd shift; sleep 1.5
    key $A cmd
    if [ -n "${3:-}" ]; then paste "$1"; else hand type "$1"; fi
    sleep 1.5; shot "$2-path"
    key $RETURN; sleep 1.5
    key $RETURN; sleep 2
    shot "$2"
}
pick() { click 187 56; accept "$@"; }

# Command-Space for the next keyboard layout, in place of Spotlight
hotkey() { defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$1" "<dict><key>enabled</key><$2/><key>value</key><dict><key>type</key><string>standard</string><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>1048576</integer></array></dict></dict>"; }
hotkey 64 false; hotkey 61 true
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u; sleep 2
start() { open -n --env HOME="$home" "$app"; sleep "$1"; pid=$(pgrep -f "$app/Contents/MacOS/transfuse") || fail 'opening'; seen || fail 'showing the window'; }
# A busy machine can need longer than that to show the window.
seen() { for _ in $(seq 30); do hand window "$pid" > /dev/null && return; sleep 1; done; return 1; }
start 6
# The bash of macOS says that all is well when it stops at a name that isn't set, so only the last line says so.
worked=
trap 'kill $pid 2>/dev/null || true; [ -n "$worked" ] || exit 1' EXIT
read -r left top width height <<< "$(hand window "$pid")" || fail 'finding the window'
echo "window at $left,$top size $width,$height"
shot open
footprint "$pid" 2>/dev/null | grep -i 'footprint:' | head -1 | sed 's/^/RESULT memory idle: /' || true

click 720 66; paste 'localhost:8765/users'; key $RETURN; sleep 2
shot reply
reply | grep -q 'Ada Lovelace' || fail 'copying a reply'

click 79 56                      # New request
click 720 66; paste 'wrong.test'
hand drag $((left + 720)) $((top + 66)) $((left + 340)); sleep .5; shot dragged   # Dragging over the address selects it
hand layout Ukrainian || fail 'choosing a Ukrainian keyboard'
sleep 1; paste 'localhost:8765/x'; key $A cmd; key $C cmd; shot cyrillic
[ "$(pbpaste)" = 'localhost:8765/x' ] || fail 'copying and pasting with a Ukrainian keyboard'
hand layout ABC; sleep 1; click 720 66
was=$(hand layout); hand switch; sleep 1
[ "$(hand layout)" != "$was" ] || fail 'switching the keyboard layout with Command-Space'
hand layout ABC; sleep 1
click 302 66; click 300 134      # POST, from the menu
click 365 116                    # Body
click 400 300; paste '{"pasted": "日本語 é", "n": 1}'
key $RETURN cmd; sleep 2
shot post
got=$(reply)
echo "$got" | grep -q '"method": "POST"' || fail 'picking POST'
echo "$got" | grep -q '日本語 é' || fail 'pasting a body'

click 187 56; sleep 3; key $ESCAPE; sleep 1.5; shot cancelled   # Closing the dialog leaves everything as it was
pick "$here/collection.json" import
[ -f "$box/Shop/Users/Add.http" ] && [ -f "$box/Shop/Teapot.http" ] || fail 'importing'
pick "$here/bruno/opencollection.yml" bruno pasted
grep -q 'GET {{host}}/ping' "$box/Ward/Ping.http" && grep -q 'token=abc' "$box/.Local.secrets" && ! grep -q abc "$box/Local.env" || fail 'importing from Bruno'
look Ward/; click 100 163; look ''; click 700 66; key $RETURN; sleep 2   # Ping, in the Ward folder
shot bruno-sent
got=$(reply)
echo "$got" | grep -q '/ping' && echo "$got" | grep -q 'Bearer abc' || fail 'filling in the environment'
mkdir "$home/saved"; click $((width - 81)) 116; accept "$home/saved" save
grep -rq '/ping' "$home/saved" || fail 'saving a reply'
# The pop-up is in the middle of the window, so these are counted from there.
middle() { click $((width / 2 + $1)) $((height / 2 + $2)); }
mkdir "$home/shared"; click $((width - 271)) 26; shot share; middle -288 11; shot share-one; middle -288 59; shot share-ticked   # Shares it, with its token and one thing more
middle 227 -162; accept "$home/shared" share
ping="$home/shared/Ping.postman_collection.json"
grep -q '"abc"' "$ping" || fail 'saving a file to share'
key $ESCAPE   # The pop-up stays open, to say where the file went. The window has to have the keyboard again.
pick "$ping" shared
grep -q 'token=abc' "$box/Ping/.variables.secrets" && ! grep -q abc "$box/Ping/variables.env" || fail 'importing a shared file'
middle -288 41; shot shared-ticked; middle 277 -69; sleep 1; shot shared-added
grep -q 'Ping/Ping' "$box/.history" || fail 'adding the history from a shared file'
click $((width - 90)) 26; shot envs; click $((width - 90)) 121; sleep .5   # The Prod environment
[ "$(cat "$box/.environment")" = Prod ] || fail 'switching the environment'
click $((width < 1100 ? 437 : 461)) 116; shot variables
click $((width - 90)) 26; click $((width - 90)) 91; sleep .5               # and Local again
pick "$here/bru/bruno.json" bru
[ -f "$box/Old/Old ping.http" ] || fail 'importing .bru files'
pick "$here/postman-backup.zip" backup
[ -f "$box/Billing/Pay.http" ] && grep -q 'GET {{host}}/users' "$box/Shop 2/Users/List.http" || fail 'importing a Postman backup'

click 79 56; click 720 66; paste 'localhost:8765/x'
click $((width < 1100 ? 535 : 580)) 116; click 400 300; paste 'pm.request.headers.add({ key: "X-Script", value: "from-script" });'; shot scripts
click 395 153; click 400 300; paste 'pm.test("the reply has our header", () => pm.expect(pm.response.text()).to.include("from-script"));'
key $RETURN cmd; sleep 2; shot scripts-sent
reply | grep -q from-script || fail 'running a script'

# The name of the request is in the title bar. Dragging over it selects it, and the window stays where it is.
was=$(hand window "$pid")
click 300 26; key $A cmd; paste 'Name to select'
hand drag $((left + 440)) $((top + 26)) $((left + 250)); sleep .5; shot name-dragged
[ "$(hand window "$pid")" = "$was" ] || fail 'keeping the window in place while the name is selected'
printf nothing | pbcopy; key $C cmd
[ "$(pbpaste)" = 'Name to select' ] || fail 'selecting the name of a request with the mouse'
# Beside the name, the title bar still moves the window.
hand drag $((left + 150)) $((top + 16)) $((left + 190)); sleep 1; shot moved
[ "$(hand window "$pid")" != "$was" ] || fail 'moving the window by its title bar'
read -r left top width height <<< "$(hand window "$pid")"

click 720 66; key $END; paste '?changed=1'
key $Q cmd; sleep 2
if kill -0 "$pid" 2>/dev/null; then fail 'closing'; fi
grep -rq 'changed=1' "$box" || fail 'saving on close'

# A window that is zoomed opens that way again, and goes back to the size it had.
place() { hand window "$pid" || fail 'finding the window again'; }
quit() { key $Q cmd; sleep 2; if kill -0 "$pid" 2>/dev/null; then fail "closing $1"; fi; }
double() { read -r left top width height <<< "$(place)"; hand double $((left + 150)) $((top + 16)); sleep 2; }
# The first size fills a small screen, and that already counts as zoomed.
echo '232 420 900 560' > "$box/.layout"
start 4; first=$(place); double; zoomed=$(place); shot zoomed; quit 'a zoomed window'
start 4; again=$(place); shot zoomed-again; double; back=$(place); quit 'after a zoomed window'
echo "Window: $first, zoomed $zoomed, opened again $again, then $back. Kept: $(cat "$box/.layout")"
# The Dock can change its size while the app starts, so the height can differ a little.
near() { [ "${1% *}" = "${2% *}" ] && [ $((${1##* } - ${2##* })) -ge -12 ] && [ $((${1##* } - ${2##* })) -le 12 ]; }
! near "$first" "$zoomed" && near "$zoomed" "$again" && [ "$first" = "$back" ] || fail 'opening a zoomed window again'

# The requests in git.
old=$home
say() { paste "$1"; }
git_open() { home=$1; start 5; read -r left top width height <<< "$(place)"; }
git_settings() { key 43 cmd; }
press_return() { key $RETURN; }
git_close() { quit 'after using git'; }
. "$here/drive-git.sh"
use_git "$old/git one"
get_git "$old/git two" "$old/git one"
worked=1
echo "RESULT everything worked"
