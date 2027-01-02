# Pushes, chooses between two versions, and gets a repository, in the real window.
# drive-linux.sh and drive-mac.sh read this. They say how to `shot`, `click`, `say`, `fail`, open and close the app.
# The pop-ups are in the middle of the window, so these places are counted from there.
at() { click $((width / 2 + $1)) $((height / 2 + $2)); }
# The settings are lower in a small window, so these count from their top.
in_settings() { local tall=$((height - 80)); [ $tall -lt 640 ] || tall=640; at $1 $(($2 - tall / 2)); }
until_true() { for _ in $(seq 100); do "$@" >/dev/null 2>&1 && return; sleep .1; done; return 1; }
hub() { git -C "$1/hub.git" show "main:Shop/Orders/$2.http"; }
has() { hub "$1" "$2" | grep -q "$3"; }

use_git() {
    local home=$1
    bash "$here/git-home.sh" "$home"
    git_open "$home"
    sleep 2; shot git-line
    click 193 $((height - 59)); sleep .4; shot git-push   # Push 3, under the list
    at 0 125; say 'Change the orders'; at 235 167 # The message, and Push
    sleep 3; shot git-clash
    grep -q 'by=me' "$home/Transfuse/Shop/Orders/2 Create.http" || fail 'leaving the files alone until the user has chosen'
    at 121 23; sleep .3; at 223 80                # Keep mine, and Continue
    until_true has "$home" '2 Create' 'by=me' || fail 'pushing the version that the user has chosen'
    sleep 1.5; shot git-arrived
    has "$home" '1 Read' 'text/plain' && [ -f "$home/Transfuse/Shop/Orders/5 Update.http" ] || fail 'pulling and pushing'
    ! hub "$home" '4 Refund' 2>/dev/null || fail 'keeping a typed token here'
    at 241 56; git_settings; sleep .5; in_settings -354 188; sleep .4; shot git-settings
    git_close
}

get_git() {
    local home=$1
    mkdir -p "$home/Transfuse"; echo off > "$home/Transfuse/.updates"
    git_open "$home"
    git_settings; sleep .5; in_settings -354 188; sleep .4; in_settings 372 158   # Settings, Requests, and Connect
    sleep .6; at 0 19; say "$2/hub.git"; sleep .3; shot git-connect; at 225 61
    sleep 3; shot git-full
    press_return; until_true test -f "$home/hub/Shop/Health.http" || fail 'getting the requests of a repository'
    until_true grep -qx "$home/hub" "$home/Transfuse/.folder" || fail 'opening the new folder'
    sleep 1.5; shot git-got
    git_close
}
