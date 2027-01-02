# Uses the app like a person would, beside tests/server.py.
param([string]$App, [string]$Out)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class Win {
    public struct P { public int X, Y; }
    [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr w, ref P p);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint x, uint y, int d, UIntPtr e);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr w);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    public struct R { public int X, Y, X2, Y2; }
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr w, out R r);
    [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr w, int x, int y, int width, int height, bool paint);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr w, int how);
    [DllImport("user32.dll")] public static extern bool IsZoomed(IntPtr w);
    [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr w, out R r);
    public static R Rect(IntPtr w) { R r; GetWindowRect(w, out r); return r; }
    public static string Size(IntPtr w) { R r; GetWindowRect(w, out r); return (r.X2 - r.X) + " x " + (r.Y2 - r.Y); }
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern int GetClassName(IntPtr w, System.Text.StringBuilder s, int n);
    // Whether the window in front is one of the system's dialogs.
    public static bool Dialog() { var s = new System.Text.StringBuilder(99); GetClassName(GetForegroundWindow(), s, 99); return s.ToString() == "#32770"; }
}
'@
[void][Win]::SetProcessDPIAware()
$version = [regex]::Match((Get-Content -Raw src/mcp.blood), '"version":"(.+?)"').Groups[1].Value
$shown = (Get-Item $App).VersionInfo.ProductVersion
if ($shown -ne $version) { throw "FAILED: Windows shows version $shown, not $version" }
[Drawing.Icon]::ExtractAssociatedIcon($App).ToBitmap().Save("$Out-icon.png")
$box = "$HOME\Transfuse"
$p = Start-Process $App -PassThru
# Tries something until it is true, for up to 20 seconds.
function WaitFor($ready) { foreach ($try in 1..200) { if (& $ready) { return $true }; Start-Sleep -Milliseconds 100 }; $false }
[void](WaitFor { $p.Refresh(); $p.MainWindowHandle -ne 0 })
Start-Sleep 3

$clock = [Diagnostics.Stopwatch]::StartNew()
function Shot($name) {
    Write-Host "$([int]$clock.Elapsed.TotalSeconds) s: $name"
    $b = [Windows.Forms.Screen]::PrimaryScreen.Bounds
    $i = New-Object Drawing.Bitmap $b.Width, $b.Height
    [Drawing.Graphics]::FromImage($i).CopyFromScreen($b.Location, [Drawing.Point]::Empty, $b.Size)
    $i.Save("$Out-$name.png")
}
function Fail($what) { Shot failed; throw "FAILED: $what" }
function Click($x, $y) {
    $at = New-Object Win+P; $at.X = $x; $at.Y = $y
    [void][Win]::ClientToScreen($p.MainWindowHandle, [ref]$at)
    [void][Win]::SetCursorPos($at.X, $at.Y); Start-Sleep -Milliseconds 60
    [Win]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 30
    [Win]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 150
}
# Presses the button, moves to another place and lets go there.
function Drag($x, $y, $x2) {
    foreach ($step in @(@($x, 2), @((($x + $x2) / 2), 0), @($x2, 4))) {
        $at = New-Object Win+P; $at.X = $step[0]; $at.Y = $y
        [void][Win]::ClientToScreen($p.MainWindowHandle, [ref]$at)
        [void][Win]::SetCursorPos($at.X, $at.Y); Start-Sleep -Milliseconds 100
        if ($step[1]) { [Win]::mouse_event($step[1], 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 100 }
    }
}
function Keys($k) { [Windows.Forms.SendKeys]::SendWait($k); Start-Sleep -Milliseconds 150 }
# Types in Search, so that what comes first in the list doesn't depend on its order. Nothing shows the whole list again.
function Look($what) { Click 70 67; Keys '^a'; Keys '{BACKSPACE}'; if ($what) { Keys $what } }
function Reply { Click 800 400; Keys '^a'; Keys '^c'; "$(Get-Clipboard -Raw)" }
# Whether the reply pane comes to hold all of these texts.
function Expect { foreach ($i in 1..15) { $got = Reply; if (!($args | Where-Object { !$got.Contains($_) })) { return $true } }; $false }
# Waits until these are the last requests the server got, and for the window to show the reply.
function Sent($what) {
    if (!(WaitFor { (curl.exe -s localhost:8765/seen).EndsWith("$what`"]") })) { Fail "sending $what" }
    Start-Sleep -Milliseconds 500
}
function Front { [void][Win]::SetForegroundWindow($p.MainWindowHandle); Start-Sleep -Milliseconds 100 }
# Picks a file in the dialog that a click has opened, then waits for the dialog to go.
function Pick($file, $name) {
    if (!(WaitFor { [Win]::Dialog() })) { Fail 'opening the file dialog' }
    # It shows before it takes keys, and then the first letter gets lost.
    Start-Sleep 2
    Shot "$name-dialog"
    Keys $file; Keys '{ENTER}'
    if (!(WaitFor { ![Win]::Dialog() })) { Fail 'closing the file dialog' }
    Front
}
# Imports a file, which makes the file $made.
function Import($file, $name, $made) {
    Front
    Click 190 28; Pick "$PSScriptRoot\$file" $name
    [void](WaitFor { Test-Path "$box\$made" }); Start-Sleep -Milliseconds 500
    Shot $name
}
function Memory {
    (Get-CimInstance Win32_PerfRawData_PerfProc_Process -Filter "IDProcess=$($p.Id)").WorkingSetPrivate / 1KB
}

Front
"RESULT memory idle: $(Memory) KB"
Set-Clipboard 'nothing'; Click 750 338; Shot welcome   # Paste a curl command, on the first screen
Set-Clipboard 'curl localhost:8765/users'; Click 750 338
Click 600 66; Keys '{ENTER}'; Sent 'GET /users'
Shot reply
"RESULT memory with a reply: $(Memory) KB"
if (!(Expect 'Ada Lovelace')) { Fail 'copying a reply' }
Click 736 666; Shot hex          # Hex, under the reply
if (!(Expect '000000  7b 22 75 73')) { Fail 'showing the bytes of a reply' }
Click 780 666; Shot base64       # Base64, beside it
if (!(Expect 'eyJ1c2VycyI6')) { Fail 'showing a reply as Base64' }

Click 80 28                      # New request
Click 600 66; Keys 'wrong.test'; Drag 800 66 340; Shot dragged; Keys 'localhost:8765/x'   # Dragging over the address selects it
Click 300 26; Keys 'Name to select'; Drag 440 26 250; Shot name-dragged; Keys '^c'   # and dragging over the name selects that
if ("$(Get-Clipboard -Raw)" -ne 'Name to select') { Fail 'selecting the name of a request with the mouse' }
Keys '{BACKSPACE}'
Click 300 66; Click 300 134      # POST, from the menu
Click 368 116                    # Body
$word = -join [char[]](0x65E5, 0x672C, 0x8A9E, 0x20, 0xE9)
Set-Clipboard "{`"pasted`": `"$word`", `"n`": 1}"
Click 400 300; Keys '^v'; Keys ' '
Keys '^{ENTER}'; Sent '/x'
Shot post
if (!(Expect '"method": "POST"')) { Fail 'picking POST' }
if (!(Expect $word)) { Fail 'pasting a body' }

Click 80 28                      # A request that signs in through the browser
Click 600 66; Keys 'localhost:8765/mine'
Click 318 116                    # Headers
Set-Clipboard 'Authorization: OAuth2 grant=authorization_code token_url=http://localhost:8765/oauth/token auth_url=http://localhost:8765/oauth/authorize client_id=me'
Click 400 300; Keys '^v'
Click 408 116; Shot auth         # Auth
Click 600 66; Keys '{ENTER}'
[void](WaitFor { Test-Path "$box\.tokens" })
Sent 'GET /mine'
Shot browser
Get-Process msedge, chrome, firefox -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 500
Front
Shot signed-in
if (!(Expect 'Bearer authorization_code-1')) { Fail 'signing in through the browser' }
Click 712 116; Shot sent         # Sent
if (!(Expect 'GET /mine HTTP/1.1' 'Authorization: Bearer (hidden)')) { Fail 'showing what was sent' }
Click 609 116                    # Reply

Click 80 28                      # A form with a file
Click 600 66; Keys 'localhost:8765/upload'
Click 300 66; Click 300 134      # POST
Click 368 116; Click 400 156; Click 400 252   # Body, Form with files
Set-Content -NoNewline -Encoding utf8 "$HOME\my file.txt" 'inside the file'
Click 510 196; Pick "$HOME\my file.txt" upload
Start-Sleep 2                    # The dialog is gone before the app has the file
Click 600 66; Keys '{ENTER}'; Sent 'POST /upload'
Shot uploaded
if (!(Expect 'inside the file' 'my file.txt')) { Fail 'uploading a file' }
Click 265 116; Click 300 156; Keys 'q'; Click 430 156; Keys 'a b'   # Query
Shot query
if (!(WaitFor { Get-ChildItem $box -Recurse -Filter *.http | Select-String -Quiet -SimpleMatch '/upload?q=a%20b' })) { Fail 'changing the query' }

Click 80 28; Click 600 66        # A pasted curl command
Set-Clipboard "curl 'localhost:8765/pasted' \`n  -H 'X-A: yes' \`n  -d '{`"a`":`n 1}'"
Keys '^v'; Keys '^{ENTER}'; Sent 'POST /pasted'
Shot curl
if (!(Expect '"X-A": "yes"' '{\"a\":\n 1}')) { Fail 'pasting a curl command' }

Click 80 28; Click 600 66         # Other languages, in the address and in the body. This file has only ASCII, so they are in codes.
$other = ConvertFrom-Json '["localhost:8765/\u0633\u0644\u0627\u0645/\u062f\u0646\u06cc\u0627?q=\u65e5\u672c", "{\n  \"\u0646\u0627\u0645\": \"\u0633\u0644\u0627\u0645 \u062f\u0646\u06cc\u0627 123\",\n  \"mixed\": \"name: \u0633\u0644\u0627\u0645 (\u062e\u0648\u0628), ok\",\n  \"\u05e2\u05d1\u05e8\u05d9\u05ea\": \"\u05e9\u05dc\u05d5\u05dd\",\n  \"\u65e5\u672c\u8a9e\": \"\ud55c\uad6d\uc5b4 \u4e2d\u6587\",\n  \"\u0939\u093f\u0928\u094d\u0926\u0940\": \"\u0928\u092e\u0938\u094d\u0924\u0947\", \"\u0e44\u0e17\u0e22\": \"\u0e2a\u0e27\u0e31\u0e2a\u0e14\u0e35\"\n}", "\u0633\u0644\u0627\u0645 \u062f\u0646\u06cc\u0627 123", "\u0928\u092e\u0938\u094d\u0924\u0947"]'
Set-Clipboard $other[0]; Keys '^v'
Click 300 66; Click 300 134; Click 368 116   # POST, Body
Set-Clipboard $other[1]; Click 400 300; Keys '^v'; Keys '^{ENTER}'
Sent 'POST /%D8%B3%D9%84%D8%A7%D9%85/%D8%AF%D9%86%DB%8C%D8%A7?q=%E6%97%A5%E6%9C%AC'
Shot languages
if (!(Expect $other[2] $other[3])) { Fail 'sending text in other languages' }

Click 80 28; Click 600 66; Keys 'ws://localhost:8765/live'; Keys '{ENTER}'   # A WebSocket
Start-Sleep 3
Click 400 300; Keys 'hello there'; Keys '^{ENTER}'; Sent 'WS 1 hello there'
Shot socket
if (!(Expect '  Connected' '> hello there' '< hello there')) { Fail 'using a WebSocket' }
Click 960 66
if (!(WaitFor { (curl.exe -s localhost:8765/seen).Contains('WS 8') })) { Fail 'closing a WebSocket' }
if (!(Expect '  Closed')) { Fail 'showing that a WebSocket is closed' }

Click 80 28; Click 600 66; Keys 'grpc://localhost:8771'   # gRPC: finds the methods, takes the first and calls it
Click 327 116; Click 300 152; Start-Sleep 3; Shot grpc-menu; Keys '{DOWN}'; Keys '{ENTER}'; Click 960 66; Start-Sleep 2
Shot grpc
if (!(Expect '"all": {' '"maybe": 0')) { Fail 'calling a gRPC method' }
Click 80 28; Click 600 66; Keys 'grpc://localhost:8771/shop.Orders/Chat'; Set-Clipboard '{"text": "hi"}'; Click 327 116; Click 400 300; Keys '^v'; Keys '^{ENTER}'; Start-Sleep 3; Click 960 66
if (!(Expect '> {"text": "hi"}' '"got hi"' '  0 OK')) { Fail 'using a gRPC stream' }
Shot grpc-stream
Click 80 28; Click 600 66; Keys 'grpcs://demo.connectrpc.com/connectrpc.eliza.v1.ElizaService/Say'; Keys '{ENTER}'; Start-Sleep 3
Shot grpc-encrypted
if (!(Expect '"sentence": "')) { Fail 'calling a gRPC method with encryption' }
Click 80 28; Click 600 66; Keys 'grpc://localhost:8774'; Click 327 116; Click 400 152   # A server that needs its .proto file
Pick "$PSScriptRoot\grpc\shop.proto" proto; Start-Sleep 1; Shot proto; Keys '{DOWN}'; Keys '{ENTER}'; Click 960 66; Start-Sleep 2
if (!(Expect '"all": {' '"maybe": 0')) { Fail 'using a .proto file' }
Import collection.json import Shop\Teapot.http
Get-ChildItem $box | ForEach-Object Name
if (!(Test-Path "$box\Shop\Users\Add.http") -or !(Test-Path "$box\Shop\Teapot.http")) { Fail 'importing' }

Look 'Shop/'; Click 178 106; Look ''; Shot run-ask; Click 972 305; Start-Sleep 1   # A mock server with the example from the collection
if (!"$(curl.exe -s -m 5 localhost:4010/teapot)".Contains('"mock": true')) { Shot mock; Fail 'answering as a mock server' }
Start-Sleep -Milliseconds 500; Shot mock; Click 975 232; Start-Sleep 1
if (curl.exe -s -m 5 localhost:4010/teapot) { Fail 'stopping the mock server' }
Click 856 159   # Runs the Shop folder
Sent 'GET /teapot", "POST /users", "GET /users'
Shot run
Click 800 232; Click 600 66; Keys '{ENTER}'; Start-Sleep -Milliseconds 500

Import bruno\opencollection.yml bruno Ward\Ping.http
if (!(Test-Path "$box\Ward\Ping.http")) { Fail 'importing from Bruno' }
if (!(Get-Content -Raw "$box\Ward\Ping.http").Contains('GET {{host}}/ping') -or !(Get-Content -Raw "$box\.Local.secrets").Contains('token=abc') -or (Get-Content -Raw "$box\Local.env").Contains('abc')) { Fail 'keeping the environment' }
Look 'Ward/'; Click 100 135; Look ''; Click 600 66; Keys '{ENTER}'; Sent 'GET /ping'   # Ping, in the Ward folder
Shot bruno-sent
if (!(Expect '/ping' 'Bearer abc')) { Fail 'filling in the environment' }
Click 749 26; Start-Sleep -Milliseconds 400; Shot share; Click 216 343; Start-Sleep -Milliseconds 300; Shot share-one; Click 216 391; Start-Sleep -Milliseconds 300; Shot share-ticked   # Shares it, with its token and one thing more
Click 734 182; Pick "$HOME\ping.json" share
if (!(WaitFor { (Test-Path "$HOME\ping.json") -and (Get-Content -Raw "$HOME\ping.json").Contains('"abc"') })) { Fail 'saving a file to share' }
Front; Start-Sleep -Milliseconds 300; Shot share-saved; Keys '{ESC}'   # It stays open, to say where the file went
Click 190 28; Pick "$HOME\ping.json" shared
if (!(WaitFor { (Test-Path "$box\Ping\.variables.secrets") -and (Get-Content -Raw "$box\Ping\.variables.secrets").Contains('token=abc') }) -or (Get-Content -Raw "$box\Ping\variables.env").Contains('abc')) { Fail 'importing a shared file' }
Start-Sleep -Milliseconds 500; Shot shared-offer; Click 216 375; Start-Sleep -Milliseconds 300; Shot shared-ticked; Click 780 278
if (!(WaitFor { (Get-Content -Raw "$box\.history").Contains('Ping/Ping') })) { Fail 'adding the history from a shared file' }
Click 930 26; Shot envs; Click 930 121   # The Prod environment
if (!(WaitFor { (Get-Content "$box\.environment") -eq 'Prod' })) { Fail 'switching the environment' }
Click 446 116; Shot variables
Click 930 26; Click 930 91               # and Local again

Import bru\bruno.json bru 'Old\Old ping.http'
if (!(Test-Path "$box\Old\Old ping.http")) { Fail 'importing .bru files' }

Import postman-backup.zip backup Billing\Pay.http
if (!(Test-Path "$box\Billing\Pay.http") -or !(Select-String -Quiet -SimpleMatch 'GET {{host}}/users' "$box\Shop 2\Users\List.http")) { Fail 'importing a Postman backup' }

# Opens one of the groups of the settings, from 0 for Look to 5 for App.
function OpenGroup($i) { Click 148 (132 + 32 * $i); Start-Sleep -Milliseconds 300 }
Keys '^,'; Shot settings-top
OpenGroup 1; Click 776 217; Keys 'Arial'; Start-Sleep -Milliseconds 300; Shot font-uneven; Keys '^a'; Keys 'Consolas'   # The font
OpenGroup 2; Click 877 177; Keys '^s'; Shot keys-refused; Keys '^+e'; Shot keys   # New keys for Send
if (!(WaitFor { $view = Get-Content "$box\.view"; ($view -contains 'keys send shift e') -and ($view -contains 'font Consolas') })) { Fail 'choosing a font and new keys' }
function Pings { ([regex]::Matches((curl.exe -s localhost:8765/seen), '/ping')).Count }
$before = Pings
Keys '^+e'
if (!(WaitFor { (Pings) -gt $before })) { Fail 'sending with the new keys' }
Start-Sleep -Milliseconds 500; Shot font
Keys '^,'; OpenGroup 3; Shot settings-requests; OpenGroup 4; Shot settings-network
OpenGroup 5; Click 869 340; Start-Sleep 3; Shot settings   # Check now
OpenGroup 0; Click 794 141; Start-Sleep -Milliseconds 500; Shot light; Click 867 141; Start-Sleep -Milliseconds 500; Shot dark; Keys '{ESC}'   # The light look, and then the dark one
Click 600 66; Keys '{END}'; Keys '?changed=1'
Keys '%{F4}'
if (!(WaitFor { $p.HasExited })) { Fail 'closing' }
if (!(Get-ChildItem $box -Recurse -Filter *.http | Select-String -Quiet 'changed=1')) { Fail 'saving on close' }

# Opens the app again, saves a backup, loses a request and gets it back.
# The second time, the app would look for updates and be counted as a new user.
Set-Content "$box\.updates" off
$p = Start-Process $App -PassThru
[void](WaitFor { $p.Refresh(); $p.MainWindowHandle -ne 0 }); Start-Sleep 2; Front
Keys '^,'; Start-Sleep -Milliseconds 300; OpenGroup 3
Click 860 544; Pick "$HOME\kept.zip" keep
if (!(WaitFor { Test-Path "$HOME\kept.zip" })) { Fail 'saving a backup' }
Start-Sleep -Milliseconds 500; Shot kept
Remove-Item "$box\Billing\Pay.http"
Click 780 538; Pick "$HOME\kept.zip" restore
Start-Sleep -Milliseconds 500; Shot restore-ask; Click 878 550
if (!(WaitFor { Test-Path "$box\Billing\Pay.http" })) { Fail 'restoring a backup' }
if (!(Get-ChildItem $box -Filter *.zip)) { Fail 'keeping what was there before restoring' }
Start-Sleep -Milliseconds 500; Shot restored
$desk = [Environment]::GetFolderPath('Desktop')
New-Item -ItemType Directory -Force "$desk\Ours" | Out-Null; Set-Content "$desk\Ours\List.http" 'GET localhost:8765/users'
Click 780 140; Pick '' folder   # The requests in another folder. This dialog starts at the desktop.
if (!(WaitFor { (Test-Path "$box\.folder") -and (Test-Path "$desk\.view") })) { Shot folder; Fail 'choosing another folder' }
Start-Sleep -Milliseconds 500; Shot folder
Keys '%{F4}'
if (!(WaitFor { $p.HasExited })) { Fail 'closing after restoring' }

# The window opens with the size it had.
function OpenAgain {
    $script:p = Start-Process $App -PassThru
    [void](WaitFor { $p.Refresh(); $p.MainWindowHandle -ne 0 }); Start-Sleep 2; Front
}
OpenAgain
$first = [Win]::Size($p.MainWindowHandle)
[void][Win]::MoveWindow($p.MainWindowHandle, 20, 20, 900, 600, $true); Start-Sleep -Milliseconds 1500
$sized = [Win]::Size($p.MainWindowHandle)
Keys '%{F4}'
if (!(WaitFor { $p.HasExited })) { Fail 'closing after resizing' }
OpenAgain
$again = [Win]::Size($p.MainWindowHandle)
Write-Host "Window: $first, then $sized, and opened again $again. Kept: $(Get-Content "$desk\.layout")"
if ($first -eq $sized -or $sized -ne $again) { Fail 'remembering the size of the window' }

# A maximised window opens maximised, and goes back to the size it had before. Full screen and minimised don't count.
function CloseIt($when) { Front; Keys '%{F4}'; if (!(WaitFor { $p.HasExited })) { Fail "closing $when" } }
[void][Win]::ShowWindow($p.MainWindowHandle, 3); Start-Sleep -Milliseconds 1500
CloseIt 'a maximised window'
OpenAgain; Shot maximised
if (![Win]::IsZoomed($p.MainWindowHandle)) { Fail "opening maximised again, kept: $(Get-Content "$desk\.layout")" }
[void][Win]::ShowWindow($p.MainWindowHandle, 6); Start-Sleep -Milliseconds 1500
[void]$p.CloseMainWindow()
if (!(WaitFor { $p.HasExited })) { Fail 'closing a minimised window' }
OpenAgain
if (![Win]::IsZoomed($p.MainWindowHandle)) { Fail "opening maximised after it was minimised, kept: $(Get-Content "$desk\.layout")" }
[void][Win]::ShowWindow($p.MainWindowHandle, 9); Start-Sleep -Milliseconds 1500
$back = [Win]::Size($p.MainWindowHandle)
if ($back -ne $sized) { Fail "going back to $sized after opening maximised, it is $back" }
Keys '{F11}'; Start-Sleep -Milliseconds 1500
CloseIt 'a full screen window'
OpenAgain
$back = [Win]::Size($p.MainWindowHandle)
if ([Win]::IsZoomed($p.MainWindowHandle) -or $back -ne $sized) { Fail "opening at $sized again, it is $back" }

# A file that is dragged from another window.
$file = "$HOME\my $([char]233) file.json"
Set-Content $file '{"info": {"name": "Dropped"}, "item": [{"name": "Users", "request": "http://a.test/users"}]}'
$env:DRAG_FILE = $file
$files = Start-Process powershell -PassThru -NoNewWindow -ArgumentList '-NoProfile', '-STA', '-File', "$PSScriptRoot\drag-file.ps1"
if (!(WaitFor { $files.Refresh(); $files.MainWindowTitle -eq 'Files to drag' })) { Fail 'opening the window with files' }
Start-Sleep 1
function Mouse($window, $x, $y, $what) {
    $at = New-Object Win+P; $at.X = $x; $at.Y = $y
    [void][Win]::ClientToScreen($window, [ref]$at)
    [void][Win]::SetCursorPos($at.X, $at.Y); Start-Sleep -Milliseconds 100
    # The system only notices a real movement of the mouse.
    [Win]::mouse_event(1, 1, 1, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 50
    if ($what) { [Win]::mouse_event($what, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 200 }
}
$from = $files.MainWindowHandle; $to = $p.MainWindowHandle
[void][Win]::MoveWindow($from, 700, 420, 220, 160, $true); [void][Win]::SetForegroundWindow($from); Start-Sleep -Milliseconds 300
Mouse $from 60 60 2; Mouse $from 75 60; Mouse $from 90 60; Mouse $to 500 300; Mouse $to 400 300
Start-Sleep -Milliseconds 400; Shot over
Mouse $to 390 300 4
if (!(WaitFor { Test-Path "$desk\Dropped\Users.http" })) { Fail 'importing a file that was dropped on the window' }
Start-Sleep -Milliseconds 400; Shot dropped; Stop-Process $files; Front
Keys '%{F4}'
if (!(WaitFor { $p.HasExited })) { Fail 'closing the last time' }

# With a zoom, all of the window is on the screen: one that fits, and one that was kept on a larger screen.
$outside = @()
function OnScreen($what) {
    $r = [Win]::Rect($p.MainWindowHandle); $a = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    $ok = $r.X -ge $a.Left -and $r.Y -ge $a.Top -and $r.X2 -le $a.Right -and $r.Y2 -le $a.Bottom
    Write-Host "Zoom, ${what}: $($r.X) $($r.Y) to $($r.X2) $($r.Y2) on $($a.Right) x $($a.Bottom), on the screen: $ok"
    if (!$ok) { $script:outside += $what }
}
foreach ($kept in '880 560', '1500 900') {
    Set-Content "$desk\.layout" "232 420 $kept"; Set-Content "$desk\.view" 'zoom 110'
    OpenAgain
    OnScreen "opened at $kept"
    Shot "zoom-$($kept.Split(' ')[0])"
    Keys '%{F4}'
    if (!(WaitFor { $p.HasExited })) { Fail 'closing with a zoom' }
    $now = "$(Get-Content "$desk\.layout")"
    if ($now -ne "232 420 $kept") { Fail "leaving the kept size alone, it is $now" }
}
Set-Content "$desk\.layout" '232 420 880 560'; Set-Content "$desk\.view" 'zoom 100'
OpenAgain
$before = [Win]::Size($p.MainWindowHandle)
Keys '^='; Start-Sleep 1
if ($before -eq [Win]::Size($p.MainWindowHandle)) { Fail 'changing the zoom with the keyboard' }
OnScreen 'changed while it is open'
# Whether the red Send button is at the right edge, so what is in the window fits it.
function SendShows {
    $x = [Math]::Min([Win]::Rect($p.MainWindowHandle).X2, [Windows.Forms.Screen]::PrimaryScreen.Bounds.Right) - 40
    $i = New-Object Drawing.Bitmap 1, 160
    [Drawing.Graphics]::FromImage($i).CopyFromScreen($x, 40, 0, 0, $i.Size)
    foreach ($y in 0..159) { $c = $i.GetPixel(0, $y); if ($c.R -gt 150 -and $c.G -lt 110 -and $c.B -lt 120) { return $true } }
    $false
}
# A maximised or full screen window stays as it is, and what is in it fits it at each zoom.
function Stays($what) {
    $had = [Win]::Rect($p.MainWindowHandle)
    foreach ($key in '^=', '^=', '^-', '^-', '^-', '^-') {
        Keys $key; Start-Sleep 1
        $r = [Win]::Rect($p.MainWindowHandle); $zoom = "$(Get-Content "$desk\.view" | Select-String zoom)"
        $same = "$($r.X) $($r.Y) $($r.X2) $($r.Y2)" -eq "$($had.X) $($had.Y) $($had.X2) $($had.Y2)"
        $fits = SendShows
        Write-Host "Zoom, $what, ${zoom}: $($r.X) $($r.Y) to $($r.X2) $($r.Y2), it was $($had.X) $($had.Y) to $($had.X2) $($had.Y2), the same: $same, Send shows: $fits"
        if (!$same -or !$fits) { $script:outside += "$what $zoom" }
        if ($zoom -match '140|125|90') { Shot "$what-$($zoom.Split(' ')[1])" }
    }
    Keys '^='; Keys '^='; Start-Sleep 1
}
[void][Win]::ShowWindow($p.MainWindowHandle, 3); Start-Sleep 1
Stays maximised
if (![Win]::IsZoomed($p.MainWindowHandle)) { Fail 'staying maximised after a zoom' }
[void][Win]::ShowWindow($p.MainWindowHandle, 9); Start-Sleep 1
OnScreen 'after it was maximised'
$normal = [Win]::Size($p.MainWindowHandle)
Keys '{F11}'; Start-Sleep 1
if ($normal -eq [Win]::Size($p.MainWindowHandle)) { Fail 'full screen' }
Stays full
Keys '{F11}'; Start-Sleep 1
OnScreen 'after full screen'
Keys '%{F4}'
if (!(WaitFor { $p.HasExited })) { Fail 'closing after a zoom' }
Set-Content "$desk\.layout" '232 420 880 560 maximised'; Set-Content "$desk\.view" 'zoom 125'
OpenAgain; Shot maximised-zoom
if (![Win]::IsZoomed($p.MainWindowHandle) -or !(SendShows)) { Fail 'opening maximised with a zoom' }
CloseIt 'a maximised window with a zoom'
if ($outside) { Fail "keeping the window on the screen: $($outside -join ', ')" }

# The requests in git. The places in the pop-ups are counted from the middle of the window.
$bash = "$env:ProgramFiles\Git\bin\bash.exe"; $one = "$env:RUNNER_TEMP\git one"; $two = "$env:RUNNER_TEMP\git two"
function At($x, $y) { Click ([int]($wide / 2) + $x) ([int]($high / 2) + $y) }
function GitOpen($at) {
    $env:USERPROFILE = $at; OpenAgain
    $s = New-Object Win+R; [void][Win]::GetClientRect($p.MainWindowHandle, [ref]$s); $script:wide = $s.X2; $script:high = $s.Y2
    Write-Host "Git: the inside of the window is $wide x $high"
}
function Hub($name) { "$(git -C "$one\hub.git" show "main:Shop/Orders/$name.http" 2>$null)" }
$was = $env:USERPROFILE
& $bash "$($PSScriptRoot.Replace('\', '/'))/git-home.sh" $one.Replace('\', '/')
if ($LASTEXITCODE) { Fail 'making a repository' }
GitOpen $one; Start-Sleep 3; Shot git-line
Click 192 ($high - 59); Start-Sleep -Milliseconds 500; Shot git-push      # Push 3, under the list
At 0 106; Keys 'Change the orders'; At 235 148                            # The message, and Push
Start-Sleep 5; Shot git-clash
At 121 23; Start-Sleep -Milliseconds 400; At 223 80                       # Keep mine, and Continue
if (!(WaitFor { (Hub '2 Create').Contains('by=me') })) { Fail 'pushing the version that the user has chosen' }
Start-Sleep 3; Shot git-arrived
if (!(Hub '1 Read').Contains('text/plain') -or !(Test-Path "$one\Transfuse\Shop\Orders\5 Update.http")) { Fail 'pulling and pushing' }
if (Hub '4 Refund') { Fail 'keeping a typed token here' }
At 241 56; Keys '^,'; Start-Sleep -Milliseconds 300; OpenGroup 3; Shot git-settings; CloseIt 'after using git'
New-Item -ItemType Directory -Force "$two\Transfuse" | Out-Null; Set-Content "$two\Transfuse\.updates" off
GitOpen $two; Keys '^,'; Start-Sleep -Milliseconds 300; OpenGroup 3; At 372 -162; Start-Sleep -Milliseconds 600
At 0 19; Keys "$one\hub.git"; Shot git-connect; Keys '{ENTER}'; Start-Sleep 4; Shot git-full
Keys '{ENTER}'
if (!(WaitFor { Test-Path "$two\hub\Shop\Health.http" })) { Fail 'getting the requests of a repository' }
Start-Sleep 2; Shot git-got; CloseIt 'after getting a repository'
$env:USERPROFILE = $was

# Updates it the way the app does: the installer starts first, waits for the app to close, and opens the new one.
$setup = "$PWD\build\transfuse-windows-x86_64-setup.exe"
if ((Test-Path "$(Split-Path $App)\Uninstall.exe") -and (Test-Path $setup)) {
    $p = Start-Process $App -PassThru
    [void](WaitFor { $p.Refresh(); $p.MainWindowHandle -ne 0 }); Start-Sleep 2
    $u = Start-Process $setup '/S', '/UPDATE' -PassThru; $null = $u.Handle; Start-Sleep 2
    if ($u.HasExited) { Fail 'waiting for the app to close' }
    [void]$p.CloseMainWindow()
    if (!(WaitFor { $u.HasExited }) -or $u.ExitCode) { Fail 'updating' }
    if (!(WaitFor { $script:p = Get-Process Transfuse -ErrorAction SilentlyContinue | Where-Object MainWindowHandle -ne 0; $p })) { Fail 'opening the new version' }
    if ($p.Path -ne $App) { Fail "updating in its own folder, not $($p.Path)" }
    Start-Sleep 2; Shot updated
    [void]$p.CloseMainWindow()
    if (!(WaitFor { $p.HasExited })) { Fail 'closing the new version' }
}
'RESULT everything worked'
