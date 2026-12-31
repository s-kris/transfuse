# Changelog

## Unreleased

### Added

- **Flows:** a flow is a plain text file in `Flows/`, such as `Flows/Shop.flow`, that lists requests in order and how they behave. A line can add `retry 3 every 500ms` (with an optional `if status is 503`), `skip if var token is missing`, `loop 3` (on a step, or on its own line with `end` for a block), and `cleanup`. A failed step stops the rest and cleanup still runs. A bad line is shown with its number before anything is sent. Checks and saved values stay in the requests.
- **Runner tab:** the left bar has two tabs, Requests and Runner. Requests holds the saved requests, folders and Import as before. Runner lists the files in `Flows/`, with New flow. The Runner page shows the editable flow file on the left, options (iterations, delay, data file), live steps, the checks of a chosen step, Resume from first failure, and Save JUnit or Save JSON.
- **More checks:** `is one of a, b`, `is a number` (or string, boolean, null, array, object), `is not a`, `is empty`, `is not empty`, `has N items`, `does not contain`.
- **Command line:** `transfuse run Flows/Shop` runs a flow with `--env`, `--data`, `--iterations`, `--delay` and `--report FILE.xml|FILE.json`. `--report` saves the result for CI. Folder and request runs keep their order and flags.

## 2026-12-31

Transfuse 0.19.0 adds more settings and gRPC in `transfuse run`, and fixes text with emoji and in other encodings. 0.20.0 shows the request that was sent, and replies as raw text and as bytes. 0.20.1 fixes the file dialogs on a Mac.

### Added

- **0.20.0:** A Sent tab beside the reply. It shows the exact request that went to the server, with its address, all headers and the body, and also each step of a redirect. Passwords and tokens are hidden. Before, there was no way to see what a request looked like after its variables, sign-in and cookies were filled in.
- **0.20.0:** Formatted, Raw and Hex under a reply. Raw is the text as the server sent it, and Hex shows the bytes, also of a reply that isn't text, such as an image. You can switch without sending the request again. Before, a reply was only shown in the way chosen in Settings, and one that isn't text wasn't shown at all.
- **0.19.0:** Settings for how text is shown. Wrap long lines, turn line numbers off, choose 2 spaces, 4 spaces or a tab as the indentation, and see JSON as the server sent it. Before, a long line needed scrolling sideways, and JSON was always laid out with 2 spaces.
- **0.19.0:** Another folder for the requests. Click Use another beside Saved requests in Settings, for example to use a folder that you sync or share with git. AI tools and `transfuse run` use it too. Before, the app always used `~/Transfuse`.
- **0.19.0:** More settings. Type a colour of your own, turn on a compact layout, choose the headers that new requests start with, set a time limit for requests, open the last request at the start, and reset the settings. Before, there were only six colours, and a server that never answered kept a request waiting until you stopped it.
- **0.19.0:** `transfuse run` makes gRPC calls. It sends the saved gRPC calls in a folder along with the other requests, and shows their gRPC status. A status other than `0 OK` counts as failed. Checks and saved values work with them. Before, it left them out, so a CI job couldn't test a gRPC server.

### Changed

- **Next version:** A new icon on Mac, Windows and Linux: a drop cut by two slashes, like the `//` in an address. The old one was a plain drop, close to the logo of Blood itself.

### Fixed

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
