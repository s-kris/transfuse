# Changelog

## 2027-01-02

Transfuse 0.38.0 is faster when you send many requests: they share a connection, and `transfuse run` can send several at a time. You can put the list in your own order, and it sorts names the way people read them. WebSockets and gRPC no longer need other programs. 0.38.1 shows its text on all Macs with an Intel chip, shows the certificate of a server, reads Base64 in a reply, and opens maximised again if you closed it that way.

### Added

- **0.38.0:** Send several requests of a folder at a time with `transfuse run Shop --parallel 8`. The results still show in order. A request with a script or a value to save waits for the ones before it, and the ones after it wait for it. Before, a run always sent one request after another. Thanks to robbyklein for the idea.
- **0.38.1:** See the certificate of a server. After a request over `https://`, click Headers beside the reply, and then Certificate at the bottom. It shows who the certificate is for, who issued it, how long it is valid, the names it covers and its fingerprint, and you can copy it. Before, you needed another program for that. Thanks to ddatsh for the idea.
- **0.38.1:** Read a reply that is Base64, or a value in JSON that is. Click it, and then Decode. The text in it shows under the reply, with JSON, XML and HTML laid out. Before, you needed a script or another app for this, because the Base64 button under the reply only turns a reply into Base64. Thanks to ddatsh for the idea.
- **0.38.0:** Put the list in your own order. Click Sort beside Search, choose My own order, and drag requests and folders up or down. Runs, `transfuse run` and AI tools use that order too. Imported collections keep the order they had in Postman, Bruno or OpenAPI. The order is in a file named `.order` beside your requests, so you can share it with git. Before, the list was always sorted by name, and only the Runner had another order.

### Changed

- **0.38.0:** Requests to the same server share a connection. On Windows, this is for requests without a proxy, a client certificate, a file or a sign-in such as Digest, and these can now use HTTP/2 too. On a Mac, a run of 30 requests to a server that is far away took 5 seconds instead of 13. Before, the app connected and set up the encryption again for each request. Thanks to robbyklein.
- **0.38.0:** The app opens WebSockets and gRPC connections itself. Before, it started another program for each one: Perl on a Mac, `openssl` or `bash` on Linux, and PowerShell or a second Transfuse on Windows. A gRPC call to a server on the same Mac took about 65 ms and now takes 17 ms. On Linux, the programs `openssl` and `bash` are no longer needed for this. Thanks to robbyklein.
- **0.38.0:** Requests are sorted by name the way people read them. `Get 2` comes before `Get 10`, and `apple` comes before `Zebra`. Before, `10` came before `2`, and every capital letter came before the small ones. This is also the order in which `transfuse run` and the Runner send a folder, so a run can have another order than before if your names have numbers or a mix of capitals. Lists that you saved in the Runner stay as they are.

### Fixed

- **0.38.2:** A very quick drag over the text in a field, such as the address, selects all the text up to where you let go. Before, the selection could stop too early if the computer was slow, on Mac, Windows and Linux.
- **0.38.2:** A letter such as `é` right after `Basic` in an `Authorization` header no longer crashes the app. The same goes for one right after `header` in a rule that saves a value from a reply. Thanks to h4sec.
- **0.38.2:** A mock server checks the whole address that a request or a web page comes from. Before, it accepted some malformed ones as this computer, such as `[::1].evil.test` or `localhost:80@evil.test`. Thanks to h4sec.
- **0.38.1:** On Macs with an Intel chip, the app shows its text and icons. Before, some of these Macs, such as a MacBook Pro from 2019, showed only empty boxes. Thanks to MarcDBehr for the report.
- **0.38.1:** On a Mac, you can select the name of a request by dragging over it. Before, this moved the window most of the time. Thanks to feisar-uk for the report.
- **0.38.1:** A JSON data file for a run shows an error when a row has two values with the same name, such as `"name"` and `" name "`. Before, the run used the second one without saying so. A value without a name is skipped, as in a CSV file. Thanks to muhammadrauf786.
- **0.38.1:** Web pages on the private addresses `172.16.0.0` to `172.31.255.255` can read replies from a mock server. Docker and phone hotspots use these addresses. Before, the browser blocked the page. Thanks to muhammadrauf786 for the report and h4sec for the fix.
- **0.38.1:** Importing a YAML file with a broken `<<` line, such as one that was cut off, no longer crashes the app. Thanks to h4sec.
- **0.38.1:** A `.proto` file with a negative number that is too low no longer crashes the app or turns into another number. The app says that the number is wrong. Thanks to h4sec.
- **0.38.1:** On Windows, the headers of a reply no longer end with a long block of letters. It was the certificate of the server, and it showed up when the app sent a request over `https://` with the `curl` program, such as through a proxy. Mac and Linux didn't have this. Thanks to ddatsh for the report.
- **0.38.1:** A window that was maximised when you closed the app opens maximised again, on Mac, Windows and Linux. When you restore it, it goes back to the size it had before. On Windows and Linux, closing the app in full screen no longer changes the size that it opens with. Before, such a window came back as a large normal one, and its earlier size was lost. Thanks to ddatsh for the report.
- **0.38.1:** On Linux with Wayland, the window keeps its size when the zoom isn't 100%. Before, it got smaller each time the app opened. GNOME wasn't affected, because the app uses X11 there.
- **0.38.0:** Git ignores the history, sign-in tokens, cookies, proxy and certificate settings from the start. The app adds them to the `.gitignore` in the folder with your requests before it writes one of them. Before, it only did that after an import, or when it kept a private value or an unsaved change. So you could commit a token by accident if you shared the folder with git.

## 2027-01-01

Transfuse 0.30.0 runs scripts before and after a request, and notices a typed password or token. 0.30.1 no longer writes over a request that another program changed. 0.31.0 has a Runner, which sends the requests you choose in your order, and lets scripts skip a request or choose the next one. 0.32.0 compares two replies, and its Mac app opens without a warning, because Apple has checked it. 0.33.0 adds an app for Intel Macs, and hides passwords with a `?` in an address. 0.34.0 updates itself when you click Update. 0.35.0 imports a file you drop on the window, updates a folder from a newer OpenAPI file, and adds bookmarks, a Console, filters for the History, and packages for Flatpak and Snap. 0.36.0 copies the path or the value of a field in a JSON reply, shows where a variable gets its value, jumps between the changes of two replies, and gives the window a title bar on Linux with GNOME. 0.37.0 can wait for you to save changes to a request, makes a check from a field in a reply, and ignores fields when it compares two replies.

### Added

- **0.37.0:** Save changes to requests by hand. Open Settings and turn off Save requests automatically. You can then change and send a saved request as often as you like, and it only changes when you click Save. Revert goes back to the saved one. Changes that aren't saved stay when you open another request or close the app, and a dot in the list shows where they are. Before, each change was saved by itself after a second. Thanks to ddatsh for the idea.
- **0.37.0:** Make a check from a reply. Click a field in a JSON reply, then Check. The app suggests one, such as `users[0].active is a boolean`, and Next shows others. Change the text if you like, and click Add. Before, you had to type the path of the field yourself. Thanks to Velosand.
- **0.37.0:** Ignore a field when you compare two replies, such as an ID that is new in every reply. Click a changed line in Diff, then Ignore. It stays hidden for the next replies too, until you click Restore all or clear the pin. Before, such a field showed up as a change each time. Thanks to Velosand.
- **0.36.0:** Click a field in a JSON reply to copy its path or its value. For most fields, you can also filter the reply by it, or save it as a variable for the next requests. This works for replies up to 1 MB. Before, you had to work out the path yourself and type it. Thanks to Velosand.
- **0.36.0:** See where a value comes from. Under Variables, click Sources, and the app lists the variables that the request uses, the file each one comes from and the files it overrides. Passwords and tokens show as dots. Before, you had to open each file to find out why a request used the wrong value. Thanks to Velosand.
- **0.36.0:** Jump between the changes when you compare two replies. Previous and Next go from one change to the other, and Changes only hides the lines that are the same. Before, you had to scroll through the whole reply. Thanks to Velosand.
- **0.35.0:** Update a folder from a newer OpenAPI file. Import the file again, and the app shows which requests are new, changed or gone, and what is different in each. Click Update, and your own values, scripts, checks and renamed requests stay. If you and the API changed the same thing, yours is kept and listed. Requests that the API no longer has are only removed if you tick that. Before, the file always went into a second folder, and you had to copy your changes over by hand.
- **0.35.0:** Drag a Postman, Bruno or OpenAPI file, or a Postman backup, onto the window to import it. The list shows "Drop to import" while the file is over the window. This works on Mac, Windows and Linux. Before, you had to click Import and find the file. Thanks to andyromerodev for the Mac and Windows parts.
- **0.35.0:** Bookmark the folders you use most. Click the three dots beside a folder, then Bookmark, and it also shows at the top of the list, where you can open it in place. Before, you had to scroll to it each time. Thanks to vivekkumar1814.
- **0.35.0:** A `.flatpak` and a `.snap` for Linux. Both keep the app away from the rest of the computer, and it can only open files in your home folder and on other disks. Before, there was a `.deb`, an `.rpm` and an AppImage.
- **0.35.0:** Filter the History. Click OK, Errors or 1s+ under it to see only requests that worked, failed or took a second or more. In Search, you can also type `method:POST`, `status:4xx` or `slower:500ms`, together with a name or an address. Return opens the newest match without sending it. Before, you could only search by name and address. Thanks to Velosand.
- **0.35.0:** A Console tab beside the reply. It lists every request you send, with its status and time, and what its scripts write with `console.log`. This also works for a run of a folder, where that text was not shown before. For a single request, it was only at the end of the Sent tab. Thanks to tinfisterNP for the idea.
- **0.34.0:** The app updates itself when you click Update. It gets the new version from GitHub, checks that it comes from us, closes, and opens again as the new version. This works on a Mac, on Windows with the `-setup.exe` installer, and with the Linux AppImage. With the `.deb` or the `.rpm`, the button copies the command that updates the app. Nothing is installed without a click. You still install 0.34.0 yourself, and the versions after it come with the button. Before, the button only opened the download page, and you had to replace the app yourself. Thanks to Joel-gallo for the Windows part.
- **0.33.0:** Transfuse runs on Macs with an Intel chip and macOS 15 or later. Download `transfuse-mac-x86_64.dmg`, or use the install command, which now picks the right app for your Mac. This version is in beta. Before, there was only an app for Apple silicon. Thanks to kacmazm for trying it out.
- **0.32.0:** Compare two replies. Click Pin reply under a reply, change the request if you like, and send it again. The app shows both statuses and times, and for JSON up to 64 KB it marks each changed line in red and green. The pin is only kept in memory. Before, you had to copy the first reply into another app. Thanks to Velosand.
- **0.31.0:** The Runner. Click Runner at the bottom of the list, tick requests from any folder, and drag them into order. You can run them several times, wait between requests, stop after a failure, and choose requests that are always sent last. Save the order as a list, which also works in `transfuse run`, and save the results as JUnit or JSON. A run of a folder has the same settings. Before, the window could only send a whole folder in the order of its names. Thanks to royhananwar for the idea.
- **0.31.0:** Scripts can use `pm.execution.skipRequest()` to leave out a request and `pm.execution.setNextRequest()` to choose the next one, as in Postman. This works in the window, in `transfuse run` and for AI tools. Before, the first one stopped the script with an error, and the second one did nothing.
- **0.31.0:** More checks without code: `is one of 200, 201`, `is a number`, `is empty`, `has 3 items` and `does not contain`. Before, these needed a script.
- **0.31.0:** `transfuse run` has `--times` and `--delay`, to run something several times and to wait between two requests.
- **0.30.0:** Scripts. Open a request, click Scripts, and write JavaScript that runs before it is sent or after its reply. It uses the same `pm` commands as Postman, such as `pm.test`, `pm.expect` and `pm.environment.set`, so you can sign a request or test a reply. Scripts come along in an import from Postman, and stay off until you read them and turn them on for that collection. A script can send another request with `pm.sendRequest`, for example to sign in first, and encrypt with `CryptoJS.AES`. The app lists every request that a script sends. Scripts can't open files. They also run in folders and in `transfuse run`. Packages such as `lodash` aren't there yet. Before, scripts were left out of an import, and a reply could only be tested with checks.
- **0.30.0:** The app tells you when you typed a password or a token into a request or a variable. Click Keep it private, and the value moves to a private file that git ignores, with a name such as `{{token}}` in its place. Someone who gets the folder from git sees which values are missing and can fill them in privately. Before, only an import did this, so a typed token was easy to commit by accident.

### Changed

- **0.36.0:** The app is built with Blood 0.0.30. On a Mac with Apple silicon it is 5% smaller and uses about 5 MB less memory. On Linux, emoji have colours if the computer has a font for them, such as Noto Color Emoji. Before, it was built with Blood 0.0.25, and emoji on Linux had one colour.
- **0.35.0:** The Mac app uses less memory. It keeps two copies of the window's pixels instead of up to three, which saves 14 MB in the default window on a Retina screen and more in a larger one. Before, memory could go up by that much while the app was open, and stay there.
- **0.32.0:** The Mac app is signed and checked by Apple, so it opens like any other app. There is also a `.dmg`: open it and drag Transfuse to Applications. Before, a Mac blocked a downloaded copy the first time, and you had to allow it in System Settings.

### Fixed

- **0.36.0:** The box "Paste a curl command", which you see before you have any requests, is as tall as its text. Before, its description was drawn over its name in a narrow window, which showed most on Linux.
- **0.36.0:** On Linux with GNOME, such as Ubuntu, the window has a title bar, so you can move, resize, maximise and close it with the mouse. GNOME doesn't draw one for apps that use Wayland, so the app now uses X11 there. If you set a scale such as 150%, text can look less sharp. On desktops that draw title bars on Wayland, such as KDE, nothing changes. Before, the window had no title bar and no edges to drag. Thanks to MarcDBehr for the report.
- **0.35.0:** A pasted curl command can have options such as `--request=DELETE` and `--header="X-Id: 1"`, with a `=` before the value. Before, these options were left out, and the word after them could be taken for the address. Thanks to h4sec.
- **0.35.0:** OAuth 2.0 sign-in works with a callback address on your computer that has a `?` or a `#` right after the port, such as `http://localhost:8425?a=1`. Before, the app said that the address can't be used. Thanks to h4sec.
- **0.35.0:** A YAML file can have a text with two apostrophes in a list on one line, such as `['it''s ] ok']`. Before, the app could refuse a Bruno collection or an OpenAPI file because of it. Thanks to h4sec.
- **0.35.0:** If you turn the History off in one window, another open window no longer turns it on again. Before, the other window kept the next request it sent, and the History was on at the next start. Thanks to muhammadrauf786.
- **0.34.0:** A certificate in a shared file is only added if it is for one of the websites in that file. Before, a host written in a misleading way could get past this check. Certificates for an address such as `[::1]:8443` are now shared too. Thanks to h4sec.
- **0.34.0:** A certificate without a port works for every port of its website, also if its address has a name and password in it. Addresses with a broken port or a missing bracket no longer get a certificate. Thanks to h4sec.
- **0.34.0:** Turning cookies off or clearing them works at the moment a request ends. Before, the app could say "Could not save" and keep them on.
- **0.33.0:** A password with a `?` in an address, such as `https://me:pa?ss@example.com`, is hidden from AI tools and left out of a file you share, and an import moves it to the private file. Before, it stayed readable in all three. Thanks to h4sec.
- **0.33.0:** A broken `\x` or `\u` code in a YAML file can't make the app crash when you import a Bruno collection or an OpenAPI file. Before, it did if a letter such as `é` came right after it. Thanks to h4sec.
- **0.33.0:** OAuth 2.0 sign-in works with addresses that have a part after `#`. The app now puts its own values before the `#`. Before, they went after it, so the server never saw them. If a server sends an odd time for when a token ends, the app counts on one hour. Thanks to h4sec.
- **0.30.1:** The app no longer writes over a request or variables that another program changed while it was open, such as `git pull` or an editor. It reads the folder again each time you come back to its window, so new and changed requests show up by themselves. If you changed the same request too, it asks which version to keep. Before, it kept showing the old version, and the next thing you typed replaced the newer file without a warning. Thanks to hamidriaz1998 for the report.
- **0.30.0:** A password or token after the `#` of an address, such as `#access_token=...`, is hidden from AI tools, and an import moves it to the private file. Before, it stayed in the request file and AI tools could read it. An import also keeps the part after `#` when there is a token before it. Before, that part went into the private file with the token. Thanks to h4sec.
- **0.30.0:** A broken gRPC reply or description from a server can't make the app crash, and wrong numbers in one are refused. Before, a map without a value made the app crash. Thanks to h4sec.
- **0.30.0:** On Windows and Linux, the import refuses a file in a Postman backup that is larger or smaller than the backup says. Before, a made-up backup could use much more memory than it said. Thanks to h4sec.

## 2026-12-31

Transfuse 0.19.0 adds more settings and gRPC in `transfuse run`, and fixes text with emoji and in other encodings. 0.20.0 shows the request that was sent, and replies as raw text and as bytes. 0.20.1 fixes the file dialogs on a Mac. 0.21.0 shares requests as a file, and has a new icon. 0.22.0 runs requests from the command line in an order of your own, and saves reports. 0.22.1 sends and draws text of every language. 0.23.0 finds text and collapses parts of JSON, and has a new Settings window. 0.24.0 keeps the reply of a request when you open another one, and takes a pasted list of parameters. 0.25.0 adds many small helpers: duplicate, undo, suggestions for names, a filter for replies, one sign-in for a folder, and copying as JavaScript or Python. 0.26.0 lays out XML and HTML replies and gives them colours. 0.26.1 selects text in fields with the mouse, and fixes shortcuts with other keyboard layouts on a Mac. 0.27.0 shows replies as Base64. 0.27.1 shows the folder with your requests with backslashes on Windows. 0.28.0 remembers the size of the window. 0.28.1 keeps a zoomed window on the screen on Windows. 0.29.0 keeps passwords and tokens of an import out of the request files, and lets Command-Space switch the keyboard layout on a Mac. 0.29.1 keeps a maximised window as it is on Windows when the zoom changes. Outside the app, our server now keeps GitHub's and Cloudflare's own daily totals of downloads and visits, which GitHub deletes after 14 days. The app sends nothing new.

### Added

- **0.29.0:** An import from Postman or Bruno keeps passwords and tokens out of the request files. A typed token becomes a name such as `{{imported_token}}`, and its value goes to a private file, which you can edit under Variables. The import also adds the private files to `.gitignore`. Before, tokens were written into the `.http` and `.env` files, so they were easy to commit by accident.
- **0.28.0:** The app remembers the size of the window and opens with it the next time. Before, it opened with the same size every time.
- **0.27.0:** Replies can be shown as Base64. Click Base64 under the reply, beside Hex, and Copy takes all of it on one line, such as an image to paste into JSON. It works for replies up to 10 MB. Before, you had to save the reply and use another tool.
- **0.26.0:** XML and HTML replies are laid out, with each element on its own line, and have colours for tags, attributes and comments. Raw still shows the text as it came, and Save keeps the exact bytes. The setting Lay out JSON is now called Lay out replies. Before, such a reply was plain text, often all on one line.
- **0.25.0:** Requests can be duplicated. Click More at the top and choose Duplicate, or press Command-D, or Ctrl-D on Windows and Linux. Before, you had to make a new request and copy each part into it.
- **0.25.0:** New shortcuts. Command-L goes to the address, Command-K to Search, and Command-J and Command-Shift-J to the next and the previous request. Return in Search opens the first request it finds. If you gave these keys to something else, that stays. Before, all of this needed the mouse.
- **0.25.0:** Requests to servers with a certificate that nobody trusts, such as one on your own computer. Click Send without checking it under the error. It is only for that request, and a line above the reply reminds you. Before, such a request always failed.
- **0.25.0:** Redirects can be shown in place of being followed, for one request. Click More and choose Don't follow redirects. Before, GET, HEAD and POST always followed them.
- **0.25.0:** Values that the app makes itself: `{{$guid}}`, `{{$randomUUID}}`, `{{$timestamp}}`, `{{$isoTimestamp}}` and `{{$randomInt}}`, with the same names as in Postman. Before, an imported request with one of these wasn't sent.
- **0.25.0:** A line above the reply says if a `{{name}}` in the body had no value. Before, the name was sent as it is, and nothing said so.
- **0.25.0:** Format lays out the JSON in a body, and keeps `{{names}}` in it. Before, only replies were laid out.
- **0.25.0:** Folders can be renamed, moved and deleted in the app. Click the three dots beside a folder. Before, that only worked in Finder or another file manager.
- **0.25.0:** Undo for a deleted request or folder, at the bottom of the list. Before, it was gone.
- **0.25.0:** One sign-in for all requests of a folder, behind the same three dots. A request with a sign-in of its own keeps that. Before, each request needed its own.
- **0.25.0:** A filter for JSON replies. Type a path such as `users[].name` under the reply to see only that part. Before, you had to look for it in the whole reply.
- **0.25.0:** Suggestions for names. Type `{{` in the address, the headers or the body to see the names that fit, with their values. Before, you had to know them.
- **0.25.0:** Click the time above a reply to see its parts: DNS, connection, encryption, waiting and download. Before, there was only the total.
- **0.25.0:** Copy as JavaScript and Copy as Python, under More. Before, a request could only be copied as a curl command.
- **0.25.0:** Settings lists the cookies, and each can be removed by itself. Before, you could only clear all of them.
- **0.24.0:** Replies stay when you open another request. Go back, and the last reply is there, with its headers, what was sent and its checks, until you close the app. Before, opening another request threw the reply away, so to copy a token or an ID from it you had to send the request again.
- **0.24.0:** Several parameters can be pasted at once. Paste `page=1&limit=20`, one `name: value` a line or two columns of a spreadsheet into an empty Name box under Query or in a form, and each gets its own row. Copy all copies the rows. Before, everything went into the one box.
- **0.23.0:** Search in the reply and in the request. Press Command-F, or Ctrl-F on Windows and Linux, and type. The app marks every hit and shows how many there are. Return goes to the next one and Shift-Return to the one before. Before, there was no way to find text in a long reply other than reading it.
- **0.23.0:** Parts of JSON can be collapsed, in the reply and in the body of a request. Click the arrow beside a line that ends in `{` or `[`, and click it again to open it. Copy, Save and Send still use all of the text. Before, you had to scroll past long objects and lists.
- **0.23.0:** A setting of its own for anonymous usage statistics. With it off, the daily look for updates only asks for the newest version, and says nothing about your app. Before, the two could only be turned off together.
- **0.23.0:** A search in Settings. Type a word such as `proxy` or `dark` to find a setting. Before, you had to scroll through all of them.
- **0.23.0:** The empty list has a Change link for the folder that keeps your requests. Before, that was only in Settings.
- **0.22.0:** An order of your own for `transfuse run`. Write the names of requests in a text file such as `Smoke.run`, one on each line, and add `cleanup` to the ones that should always be sent last. Before, requests were only sent in the order of their names. Based on work by royhananwar.
- **0.22.0:** `transfuse run --bail` stops after the first request that fails. Before, a run always went on, also when the sign-in had failed.
- **0.22.0:** `transfuse run --report results.xml` saves the results as JUnit for CI services, and `.json` saves them as JSON. Before, there were only lines of text. Based on work by royhananwar.
- **0.21.0:** Sharing. Click Share on a request or a folder to save it as one file, which Transfuse and Postman can import. Passwords, tokens and secret variables are left out. Seven boxes, all off at first, put them in, and also saved sign-ins, cookies, history, the proxy and certificates. When you import such a file, the app asks before it adds the private things in it. Before, there was no way to export requests, and you had to send the `.http` files yourself.
- **0.20.0:** A Sent tab beside the reply. It shows the exact request that went to the server, with its address, all headers and the body, and also each step of a redirect. Passwords and tokens are hidden. Before, there was no way to see what a request looked like after its variables, sign-in and cookies were filled in.
- **0.20.0:** Formatted, Raw and Hex under a reply. Raw is the text as the server sent it, and Hex shows the bytes, also of a reply that isn't text, such as an image. You can switch without sending the request again. Before, a reply was only shown in the way chosen in Settings, and one that isn't text wasn't shown at all.
- **0.19.0:** Settings for how text is shown. Wrap long lines, turn line numbers off, choose 2 spaces, 4 spaces or a tab as the indentation, and see JSON as the server sent it. Before, a long line needed scrolling sideways, and JSON was always laid out with 2 spaces.
- **0.19.0:** Another folder for the requests. Click Use another beside Saved requests in Settings, for example to use a folder that you sync or share with git. AI tools and `transfuse run` use it too. Before, the app always used `~/Transfuse`.
- **0.19.0:** More settings. Type a colour of your own, turn on a compact layout, choose the headers that new requests start with, set a time limit for requests, open the last request at the start, and reset the settings. Before, there were only six colours, and a server that never answered kept a request waiting until you stopped it.
- **0.19.0:** `transfuse run` makes gRPC calls. It sends the saved gRPC calls in a folder along with the other requests, and shows their gRPC status. A status other than `0 OK` counts as failed. Checks and saved values work with them. Before, it left them out, so a CI job couldn't test a gRPC server.

### Changed

- **0.25.0:** Copy as curl is in the new More menu at the top. Before, it was a button of its own.
- **0.24.0:** If a `{{name}}` has no value, and another request saves it from its reply, the message names that request. Before, it only said to add the value under Variables.
- **0.23.0:** On a Mac, the system unpacks zip files when you import a Postman backup or restore one of your own. The app no longer carries its own code for that, which makes it 33 KB smaller.
- **0.23.0:** Settings that are on or off have a switch, and "Look for updates" is now called "Look for updates automatically". Before, a button said "Turn off" or "Turn on".
- **0.23.0:** Settings is in six groups: Look, Text, Shortcuts, Requests, Network and App. Before, it was one long list.
- **0.23.0:** Share opens as a pop-up too, like Settings.
- **0.23.0:** The first notice about the check for updates is one line in a box of its own. Click it for the details, or go to Settings from there to change it. Before, it was a long paragraph.
- **0.23.0:** Settings opens as a pop-up in the middle of the window, with the rest of the window dimmed behind it, and on a Mac also blurred. The ×, Escape or a click outside closes it. Before, it filled the place of the open request.
- **0.21.0:** A new icon on Mac, Windows and Linux: a drop cut by two slashes, like the `//` in an address. The old one was a plain drop, close to the logo of Blood itself.

### Fixed

- **0.29.1:** On Windows, a maximised or full screen window stays as it is when the zoom changes, and only what is in it gets larger or smaller. Before, a smaller zoom made the window smaller than the screen, and a larger one could cut off the right side, with the Send button.
- **0.29.0:** Command-Space switches the keyboard layout on a Mac when it is set to select the next input source. Before, nothing happened while the window of Transfuse was in front.
- **0.28.1:** On Windows, a large window stays on the screen when the zoom is above 100%. Before, its right and bottom edges could be outside, after the app opened or the zoom changed.
- **0.27.1:** On Windows, the folder with your requests is shown with backslashes only, such as `C:\Users\you\Transfuse`, in Settings and in messages. Before, it was `C:\Users\you/Transfuse`.
- **0.26.1:** Text in the address and in every other one-line field can be selected with the mouse or the trackpad. Drag over it, double-click a word, or click three times for all of it. Before, a click only moved the cursor, so you needed Shift and the arrow keys.
- **0.26.1:** On a Mac with a Cyrillic, Greek or other keyboard layout without Latin letters, Command-C, Command-V and the other shortcuts work. Before, they did nothing until you switched to a Latin layout.
- **0.24.0:** On a Mac, the window has the keyboard again as soon as a file dialog closes. Before, it could take a click first, so Escape didn't close Share after you saved a file.
- **0.23.0:** Return works in a short body while Wrap long lines is on. Before, the app closed when a new line made the text longer than the rows it had, and what you typed last could be lost.
- **0.22.1:** Addresses can have letters of any language, such as `https://example.com/سلام?q=日本`. The app encodes them the way browsers do, also in domain names such as `münchen.de`, and also for WebSockets and gRPC. Before, they were sent as they were typed. Some servers answered with 400, and on a Mac such a domain name wasn't found.
- **0.22.1:** Persian, Arabic and Hebrew are drawn in the right order on Windows and Linux, and their letters are joined. Before, letters could be apart and in reverse, mostly in lines that also had English in them. The Mac was right already.
- **0.22.1:** On Linux, the app uses every font on the computer to find a letter. Before, it looked in only one, so Chinese, Japanese and Korean names, and all Hindi and Thai text, showed as boxes.
- **0.20.1:** On a Mac, the dialogs for importing, saving and choosing a file or folder have the keyboard as soon as they open, and belong to the window. Before, you had to click one before you could type in it, and pasting a path didn't work.
- **0.19.0:** Text with emoji is shown in full. Before, a single emoji in a value could turn into `…`, and the rest of that value disappeared. The caret also lands in the right place after emoji and in Persian text.
- **0.19.0:** Replies in other encodings than UTF-8 can be read, such as `windows-1256`, `ISO-8859-1`, `Shift_JIS`, `GBK` and UTF-16. The app goes by the `charset` that the server names. Before, letters outside English showed as `�`, and UTF-16 wasn't shown at all. Save still writes the exact bytes that came.

## 2026-12-30

Transfuse 0.9.2 fixes problems on Windows, 0.10.0 looks for updates, 0.11.0 adds WebSockets, 0.12.0 adds a history and settings, 0.13.0 adds GraphQL, event streams, checks, cookies and a command line, 0.14.0 adds a first screen and client certificates on Windows, 0.15.0 adds backups, zoom and installers, 0.16.0 adds gRPC, colours, fonts and shortcuts of your choice, and is much smaller on Linux, 0.17.0 reads `.proto` files, and 0.18.0 adds mock servers and gRPC for AI tools.

### Added

- **0.18.0:** Mock servers. Give a request an example reply in the new Example tab, by hand or from a real reply. Then click the play button of a folder and Start, and `http://localhost:4010` answers with the examples. `transfuse mock Shop` does the same in a terminal. Examples in Postman and OpenAPI files are imported. Before, an app could only be tried against a real API.
- **0.18.0:** AI tools can use gRPC. They can send saved gRPC calls, also in a run of a folder, make new ones, and ask a server which methods and messages it has. Calls with many messages work in both directions. Before, only the window could make these calls.
- **0.17.0:** `.proto` files for gRPC. In the Message tab, click Use a .proto file and choose the one with the service. The app finds the files that it imports by itself. Before, only servers that list their own methods (server reflection) could be called.
- **0.16.0:** gRPC. Type an address such as `grpc://localhost:50051`, click Find methods and choose one. The app writes a message to fill in, and shows the reply as JSON with its gRPC status. Calls with many messages work in both directions. The server has to have reflection on, because the app can't read `.proto` files yet. Before, there was no way to call a gRPC server.
- **0.16.0:** A choice of six colours for the button that sends, the caret and selected text. Choose one beside Colour in Settings. Before, they were always red.
- **0.16.0:** Another font for the text of requests and replies. Type the name of a fixed-width font on your computer beside Font in Settings. Before, there was only the built-in one.
- **0.16.0:** Shortcuts can be changed. In Settings, click Change beside an action and press the new keys. Before, they were fixed.
- **0.16.0:** An `.rpm` for Fedora, and an `.msi` for Windows. The `.msi` installs the app for everyone on a computer without asking anything, for people who manage many computers.
- **0.16.0:** The `QUERY` method, which asks for something with a body. It can be sent, saved, imported, pasted and copied as curl, and AI tools can use it. Before, an import turned it into GET. Thanks to Joel-gallo.
- **0.16.0:** The list, the request and the reply can be made wider or narrower. Drag the line between them. The app remembers the sizes. Before, they had fixed sizes. Thanks to Joel-gallo.
- **0.15.0:** Installers for Windows and Linux. The Windows one needs no administrator, adds Transfuse to the Start menu, and can be removed in Settings. For Linux there is a `.deb` for Ubuntu and Debian, which also installs what the app needs, and an `.AppImage`, one file that you open. Before, there were only a `.zip` and a `.tar.gz` to unpack. Those stay.
- **0.15.0:** Backups. In Settings, save all requests, variables, history and settings as one `.zip` file, and restore it later or on another computer. The app says what will be replaced and first keeps a backup of what you have. Before, you had to copy the `~/Transfuse` folder yourself.
- **0.15.0:** Zoom, from 80% to 140%, with Command and `+`, `-` or `0` (Ctrl on Windows and Linux) or in Settings. The text of requests and replies also has a size of its own. Before, everything had one size.
- **0.14.0:** A first screen for new users. It says how to send a request, and has buttons to import a collection and to paste a curl command. It goes away when you type an address, and stays away once a request is saved.
- **0.14.0:** Client certificates work on Windows too, from a `.p12` or `.pfx` file. While it is in Settings, Windows keeps a copy in a certificate store of its own, called Transfuse, because `curl` can only use the key from there.
- **0.13.0:** Checks. In the new Checks tab, write what a reply has to be like, such as `status is 200` or `data.id exists`. The app says above the reply which ones failed. In a run of a folder and with `transfuse run`, a failed check makes the request fail. A request that should give an error can say so with `status is 404`, and then counts as good.
- **0.13.0:** Live event streams (server-sent events), which many AI services use for their replies. Each event shows when it comes, with the time in front, until the stream ends or you click Stop. Before, nothing showed until the stream ended, and one that didn't end never showed.
- **0.13.0:** Save a reply as a file. Click Save beside Copy and choose where. It writes the exact bytes the server sent, also for pictures and other replies that aren't text. Before, those couldn't be used at all.
- **0.13.0:** Cookies are kept between requests, also in a run of a folder. Before, every request started without cookies, so an API that signs in with one couldn't be used without copying it by hand. You can clear them or turn them off in Settings. Requests from AI tools don't use them.
- **0.13.0:** A proxy. Type its address in Settings, for `http://`, `https://` or `socks5://`, with a name and password if it needs them. Requests, OAuth 2.0 tokens and the update check go through it. WebSockets don't. Before, a computer that reaches the internet only through a proxy couldn't use the app without setting variables for `curl`.
- **0.13.0:** Client certificates, for servers that ask for one. Add the host, the file and its passphrase in Settings. It can be a `.p12`, `.pfx` or PEM file. This works on a Mac and on Linux. The certificate goes only to that host. Before, such a server refused every request.
- **0.13.0:** Run requests from the command line, for a terminal, a CI job or cron. `transfuse run Shop --env Local` sends a folder or one request without a window, prints a line for each request, and ends with exit code 1 if one failed. `--data` takes a CSV or JSON file, and `--dir` another folder with requests.
- **0.13.0:** Run a folder with a data file. Choose a CSV or JSON file when you run a folder, and it runs once for each row, with the columns as `{{names}}`. The app says how many requests it will send before you start, and then lists each row and what failed in it.
- **0.13.0:** Use a value from one reply in the next request. In the Variables tab, save a value such as `data.token` or a header under a name, and write `{{token}}` in other requests. It works for single requests, runs of a folder and AI tools. Values are kept only in memory. Before, you had to copy a token by hand after each sign-in.
- **0.13.0:** GraphQL. Choose it in the menu in the Body tab, then write the query and its variables in a pane each. `{{names}}` work in both. If the variables aren't JSON, the app says so and doesn't send them. GraphQL requests from Postman and Bruno are imported this way. Before, they came across as JSON text.
- **0.13.0:** Import of OpenAPI 3.0, OpenAPI 3.1 and Swagger 2.0 files, in YAML or JSON, with the Import button. Each operation becomes a request with its parameters, a body and its sign-in, in a folder for each tag. The app reads only the file you pick, and lists what it left out.
- **0.13.0:** A light look. Under Appearance in Settings, choose System, Light or Dark. System is chosen at first, so the app is light if your computer is, and changes with it. Before, the app was always dark.
- **0.12.0:** A history. Click History at the bottom of the list to see the last 200 requests you sent, with their status, and click one to open it again. It stays on your computer, and you can clear it or turn it off in Settings.
- **0.12.0:** A Settings page, from the bottom of the list, the menu bar or Command-comma (Ctrl-comma on Windows and Linux). The switch for the update check is there now.
- **0.12.0:** A Check now button in Settings looks for a new version right away and says if you have the newest one. It works with the daily check off too, and sends nothing about your app.
- **0.12.0:** The Mac app has an icon. Before, it had the icon of any program.
- **0.11.0:** WebSockets. An address that starts with `ws://` or `wss://` opens one. Write messages on the left and read the conversation on the right. Headers, variables, tokens, passwords and OAuth 2.0 work. The request is saved as a `.http` file like any other.
- **0.11.0:** The daily update check also says how many requests were sent since the last one. It doesn't say what they were or where they went. The app explains this once before it sends the number, and turning the check off also turns off the count.
- **0.10.0:** The app looks for a new version once a day, and shows a button when there is one. It sends only its version, your system, and whether it is the first check of the day, the week or four weeks. You can turn it off at the bottom of the list. The app explains this before the first check.

### Changed

- **0.16.0:** The app is smaller. On Linux it takes about 5 MB in place of 9.7, because its graphics library now has only the parts that the app uses. On Mac and Windows it saves 0.13 MB, which is about what gRPC takes, so those apps stay about as small as they were. Nothing was removed from the app.
- **0.15.0:** When you change a request after its reply came, the app says "Request changed. Send again to refresh." above the reply. Before, the old reply looked as if it belonged to the changed request. Thanks to vjymisal0.
- **0.13.0:** Settings scrolls when the window is too small for it.
- **0.13.0:** The red in the dark look is softer, on the Send button, in errors and in selected text. Before, it was harsh to look at for long.
- **0.13.0:** Imports are saved much faster. On our Mac, a thousand requests took about 10 seconds, and now take about 0.1.

### Fixed

- **0.18.0:** On Windows, a `.proto` file can't import from another drive or from a shared folder on the network. Before, opening a `.proto` file from someone else could make Windows contact a computer that they chose. A file whose name has two dots in it, such as `a..b.proto`, can be imported now. Thanks to h4sec.
- **0.18.0:** A broken hexadecimal number in a `.proto` file is reported with its line. Before, `0x.` made the app crash, and others were read as a wrong number. Thanks to h4sec.
- **0.15.0:** A query row that you switch off and on again goes back to its place. Before, it went to the end, so in an address such as `?tag=one&tag=two` the order changed, and an API that reads only the first `tag` got another value. While a row is off, the request's file has a line that starts with `# query order:`, which isn't sent. Thanks to vjymisal0.
- **0.15.0:** A pasted `curl --json` command gets the header `Accept: application/json`, as `curl` itself sends it, unless the command sets its own. Before, it was left out, so some APIs answered in another format. Thanks to vjymisal0.
- **0.13.0:** An imported collection or a pasted curl command can't name a file of your computer to send. Before, a body written as `< /path`, or a file row in a form that was written as text, was taken over with its path. The path is now left out and listed, and you choose the file yourself.
- **0.12.0:** On a Mac, a double-click on an empty part of the top of the window fills the screen, and another one puts it back. Before, nothing happened. If you chose another action for this in System Settings, it does that.
- **0.9.2:** On Windows, files saved as UTF-8 by Windows PowerShell or an older editor are read correctly. They start with a hidden mark, which broke them: a request lost its method, the first variable of an environment had no value, the chosen environment was forgotten, and Postman and Bruno files couldn't be imported.
- **0.9.2:** `Transfuse.exe` has its own icon, and Windows shows its real version. Before, it had the icon of any program, and every release said it was 0.1.0.

## 2026-12-29

Transfuse 0.2.0 adds Bruno, 0.3.0 adds MCP, 0.4.0 adds Postman backups, 0.5.0 adds environments and folders, 0.6.0 adds more sign-ins, 0.7.0 adds tables for queries and forms, with file upload, 0.8.0 adds curl commands, 0.9.0 runs whole folders, and 0.9.1 is smaller. Everything else under Added came with 0.1.0.

### Added

- **0.9.0:** Run a folder. The play button beside a folder sends every request in it, one after another, and lists how each one went. Click one to open it.
- **0.9.0:** AI tools can run a folder too, with `run_folder`. They get each status and the start of each reply, so they can tell you what a change to your API broke.
- **0.8.0:** Paste a curl command into the address, and it becomes a new request. It reads commands from docs and from the "Copy as cURL" of browsers, for Bash and for the Windows command line. If something can't be taken over, such as a file or a proxy, the app says so.
- **0.8.0:** Copy as curl. It copies the open request as a command, with the values of the environment filled in.
- **0.7.0:** File upload. A body can be a form with files, or a whole file. Pick the file from the Body tab. Only its path is saved with the request.
- **0.7.0:** A Query tab that shows the query of an address as a table, and tables for forms in the Body tab. A row can be switched off without losing it.
- **0.7.0:** Form uploads and switched-off query and form rows come across from Postman and Bruno. You pick each file again yourself, so a collection from someone else can't send your files. Before, form uploads were left out and those rows were dropped.
- **0.6.0:** An Auth tab with Bearer, Basic, Digest, NTLM, AWS signature and OAuth 2.0 sign-ins. OAuth 2.0 can open your browser to sign in, and it gets and renews tokens by itself. Before, only sign-ins that fit in a header worked.
- **0.6.0:** Digest, NTLM, AWS and OAuth 2.0 sign-ins come across from Postman and Bruno. Before, the app only listed them as skipped.
- **0.5.0:** Environments. Write `{{host}}` in a request and switch its value from a menu, for example between local and production. Folders can have values of their own. A request that uses a name without a value isn't sent, and the app says which name it is.
- **0.5.0:** Folders and search. A request named `Shop/Users/List` is in the Users folder of the Shop folder. The list opens and closes folders, and a search looks at names and addresses.
- **0.5.0:** An environment exported from Postman by itself can be imported.
- **0.4.0:** A whole Postman backup can be imported at once. Pick the zip that Postman emails you from Export Data. Every collection comes across, and environment values are filled in from the environment you choose. Before, you had to export and import each collection by itself.
- **0.3.0:** AI tools such as Claude Code and Cursor can use Transfuse through MCP. They can list, read, send and save requests. Values of sign-in headers are hidden from them.
- **0.2.0:** Bruno collections can be imported, in the YAML and the older `.bru` format. Environment values are filled in, and a collection with several environments asks which one to use.
- Transfuse 0.1.0, the first version. Send a request with a method, address, headers and body, and read the reply with its status, time and size. JSON replies are laid out and coloured.
- Requests are kept as `.http` files in `~/Transfuse`, without an account.
- Postman collections can be imported, and the app lists anything that needs a look.
- It runs on the Mac, and as a beta on Windows and Linux.

### Changed

- **0.9.1:** The app is a lot smaller, with the same features. It is now optimized as a whole when it is built.
- **0.9.1:** The Mac app has a new ID, `com.transfuseapp.transfuse`. Saved requests stay where they are, in `~/Transfuse`.
- **0.6.0:** The app is smaller, although it does more. If it crashes, the report no longer names the line of code.
- **0.5.0:** An import keeps its folders, variables and environments. Before, folders became part of the name, such as `Shop - Users - List`, and values were written into every request, so you couldn't switch later. Requests imported before stay as they are.
- Transfuse is now open source under the MIT License, including the versions already released. Before, larger companies needed a paid license.

### Fixed

- **0.4.0:** The list of methods now highlights the one under the mouse, works with the arrow keys and Return, and closes when you click an empty part of the window.
- **0.2.0:** Importing a collection with empty variables no longer drops them without a word. `{{host}}/users` used to become `/users`. The name now stays in the request and is listed as something to fill in. Bruno's Postman export writes its environment variables this way.
