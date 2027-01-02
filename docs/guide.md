# Guide

How to use Transfuse, on one page. [The website](https://transfuseapp.com/docs/) has the same guide with pictures, one page for each subject.

## Keyboard shortcuts

On Windows and Linux, press Ctrl instead of Command.

| Keys | Does |
|---|---|
| Return in the address, or Command-Return anywhere | Sends |
| Command-N | Starts a new request |
| Command-S | Saves now. Changes to a saved request are also saved by themselves, unless you [turn that off](#save-by-hand). |
| Command-F | [Finds text](#find-text) in the reply or in the request |
| Command-D | [Duplicates the request](#duplicate-or-delete-a-request) |
| Command-L | Goes to the address |
| Command-K | Goes to Search. Return opens the first request it finds. |
| Command-J, Command-Shift-J | Opens the next or the previous request |
| Command-comma | Opens Settings |
| Command-plus, Command-minus | Zooms in and out |
| Command-0 | Zooms back to 100% |
| Escape | Closes the search. Otherwise it cancels the request. It leaves an open WebSocket alone. |

To change the ones with Command:

1. Open Settings.
2. Under Shortcuts, click Change beside the action.
3. Press the new keys together with Command, or with Ctrl on Windows and Linux. Escape cancels.

- **Which keys work:** a letter, a number, a sign or Return. You can add Shift to a letter or Return.
- **Which don't:** keys that another action has, keys for editing text such as Command-C, and keys that the system uses for the window. The app says why.
- **Going back:** click Put all back.

Return in the address always sends.

## Folders

1. To put a request in a folder, type the folder in its name: `Shop/Users/List`. The folder is made for you.
2. To start a new request in a folder, click `+` beside the folder.
3. To find a request, type part of its name, folder or address in Search.

Click the three dots beside a folder to change it:

- **Bookmark:** pins the folder under Bookmarks at the top of the list, where you can open it without scrolling through everything else. Click Remove bookmark to take it away.
- **Rename or move:** type another name and click Rename. A `/` puts it into another folder, such as `Shop/Orders`. Its variables, sign-in and requests move along.
- **Sign-in:** choose one for all requests in the folder. See [One sign-in for a folder](#one-sign-in-for-a-folder).
- **Delete folder:** click it twice. Everything in the folder goes, also files that aren't requests. [Undo](#duplicate-or-delete-a-request) brings it back until you close the app.

Folders are real folders in `~/Transfuse`. You can also change them in Finder or your file manager, then open Transfuse again.

### Put the list in your own order

The list is sorted by name at first: `2` comes before `10`, and capitals don't matter. To use your own order:

1. Click Sort beside Search, and choose My own order.
2. Drag a request or a folder up or down. It stays in the folder it is in. To put it into another one, [rename it](#folders).

A new request goes to the end of its folder. An imported collection has the order it had in Postman, Bruno or OpenAPI. Sort, By name goes back to names, and the app remembers your own order for later.

[Run a folder](#run-a-folder), `transfuse run` and AI tools send requests in the order of the list. The order is in the file `~/Transfuse/.order`, with one request on each line, so you can share it with git.

## Save by hand

At first, the app saves each change to a saved request by itself. To try something without changing the saved request, turn that off:

1. Open Settings.
2. Under Requests, turn off Save requests automatically.

From then on, **Send** uses what you typed, and the saved request stays as it was. A dot in the list marks each request with changes that aren't saved. Under the open one, click **Save** or press Command-S to keep the changes, or click **Revert** twice to go back to the saved request.

- Your changes stay when you open another request or close the app. They are in `~/Transfuse/.drafts`, in plain text, and git ignores that folder. A backup doesn't have them.
- A run of a folder, the mock server, a shared file, AI tools and `transfuse run` use the saved request.
- A new request is saved when you first send it. A new name and changes to variables are saved by themselves.
- Duplicate makes a copy with your changes, and leaves the first request as it was.
- If you delete a request, its changes that aren't saved are gone. Undo brings back the saved request.
- If you turn the setting on again, changes from before are saved when you next type in that request or click Save.

## Duplicate or delete a request

- **Duplicate:** click More at the top and choose Duplicate, or press Command-D. The copy is in the same folder. Type its new name.
- **Delete:** click Delete twice.
- **Undo:** after you delete a request or a folder, click Undo at the bottom of the list. Only the last one comes back, and only until you close the app.

## History

1. Click History at the bottom of the list. It shows the last 200 requests you sent from the window, the newest first, with their status.
2. Click one to open it as it was when you sent it. If the saved request has changed since, it opens as a new request.
3. To clear the history or turn it off, open Settings.

Search history by name or address, or combine terms like `method:POST status:4xx users slower:500ms`. Use `status:err` for connection errors. The buttons below the list select all, successful, failed or slow requests (one second or more). Return opens the newest match without sending it.

The history is one file on your computer, `~/Transfuse/.history`, in plain text. It holds requests as you typed them, so `{{names}}` stay names, but a token typed into a header is in it. Deleting a saved request doesn't remove it from the history. Replies and requests from AI tools aren't kept there, and neither is a body over 100 KB.

## Cookies

When a server sets a cookie, Transfuse keeps it and sends it back to that server with your next requests. This also works in a run of a folder, so a request that signs in can come first.

1. To see the cookies, open Settings and click Network. Click `×` beside one to remove it, or Clear to remove all of them.
2. To stop keeping cookies, turn off the switch. This also removes them.
3. To send a cookie of your own, add a `Cookie` header to the request. Then only that one is sent, and cookies from the reply aren't kept.

The cookies are in one file, `~/Transfuse/.cookies`, in plain text. They can sign someone in as you, so don't share that file. Only your user account can read it on Mac and Linux. [AI tools](#use-it-from-ai-tools), [WebSockets](#websockets) and [gRPC](#grpc) don't use these cookies.

## Proxy

1. Open Settings and type the address of the proxy, such as `http://proxy.example.com:8080`. It can start with `http://`, `https://` or `socks5://`, and needs a port.
2. If the proxy wants a name and password, put them in front: `http://name:password@proxy.example.com:8080`. Write `%25` for a `%`, and `%3A` for a `:` in the name.
3. To stop using it, empty the field.

- Requests, folder runs, requests from AI tools, OAuth 2.0 tokens and the [update check](#updates) go through the proxy. The page where you sign in opens in your browser, which has its own settings.
- **WebSockets and gRPC don't use the proxy.** They connect directly.
- `localhost`, `127.0.0.1` and `[::1]` are always reached directly.
- With `socks5://`, your computer looks up the names of servers. Write `socks5h://` to let the proxy do that.
- If the address isn't right, nothing is sent. The app doesn't go around the proxy.
- The address is kept in `~/Transfuse/.proxy`, in plain text, with its password. Only your user account can read it on Mac and Linux.
- If the field is empty, `curl` still follows variables such as `HTTPS_PROXY`, if your system sets them for the app.

## Client certificates

Some servers only talk to someone who has a certificate. To use yours:

1. Open Settings and click Add beside Client certificates.
2. Type the host, such as `api.example.com`. Add a port, such as `api.example.com:8443`, to use the certificate only there.
3. Choose the certificate file. If the key is in a file of its own, choose that too.
4. If the file has a passphrase, type it.

| | Certificate files that work |
|---|---|
| **Mac** and **Linux** | `.p12` or `.pfx`, or a PEM file with its key in the same file or in another one |
| **Windows** | `.p12` or `.pfx` only |

To make a `.p12` file from PEM files, run `openssl pkcs12 -export -in cert.pem -inkey key.pem -out cert.p12`.

- The certificate is used only for the host you typed, also when that host gives out OAuth 2.0 tokens. Subdomains need their own.
- Redirects from that host aren't followed, because `curl` would show the certificate to the next server too. You see the redirect as the reply.
- WebSockets and gRPC don't use it, and Copy as curl leaves it out.
- An AI tool uses it when it sends a saved request to that host, but not for a request that isn't saved. It can't add a certificate. An import only adds one from a [shared file](#share-requests), and only if you tick it.
- The files stay where they are. Those from a shared file are in `~/Transfuse/.certs`. Their paths and the passphrases are in `~/Transfuse/.certificates`, in plain text. Only your user account can read it on Mac and Linux.
- On Windows, the first request puts a copy in the certificate store of your user account, under the name Transfuse, because `curl` can only use it from there. Windows protects its key. Removing the certificate in Settings removes the copy.

## Find a setting

Settings has six groups: Look, Text, Shortcuts, Requests, Network and App. To find a setting in any of them, type a word in Search settings, such as `proxy` or `dark`.

## Light and dark

1. Open Settings.
2. Beside Appearance, choose System, Light or Dark.

System is chosen at first. The app then follows your computer, also while it is open. On Linux, the app asks the desktop when its window opens and each time you come back to it. If the desktop doesn't answer, the app is dark.

## Zoom and text size

- **Zoom** makes everything in the window larger or smaller, from 80% to 140%. Press Command and `+` or `-`, and Command-0 to go back to 100%. On Windows and Linux it is Ctrl.
- **Text size** changes only the text of requests and replies.

Both are in Settings too, and the app remembers them.

## Colour and font

1. Open Settings.
2. Beside Colour, click a colour, or type one of your own, such as `#0e7490`. It is for the button that sends, the caret and selected text. The colours of methods, statuses and errors stay the same. If your own colour is too bright for white letters, the button gets a darker shade of it.
3. Beside Font, type the name of a fixed-width font on your computer, such as `Menlo`, `Consolas` or `DejaVu Sans Mono`. It is for the text of requests and replies. Empty the field to go back to the built-in font.

If there is no font with that name, or its letters aren't equally wide, the app says so and uses the built-in one.

## How text is shown

These are in Settings, for the text of requests and replies:

- **Wrap long lines** shows a long line on as many rows as it needs, so you don't have to scroll sideways. It is off at first.
- **Line numbers** can be turned off.
- **Indentation** is 2 spaces, 4 spaces or a tab. It is what the Tab key types, and how replies are laid out.
- **Compact layout** makes rows and lines less high, so more of them fit.
- **Lay out replies** puts each part of a JSON, XML or HTML reply on its own line. Turn it off to start with Raw, the text as the server sent it. Save always keeps the exact bytes.

## New requests, time limit and start

These are in Settings too:

- **Headers for new requests.** Open a request that has the headers you want, open Settings and click Use the open request's. New requests then start with the same headers. They are kept as plain text. Checks and saved values aren't taken along.
- **Time limit** stops a request that has no complete reply after 10 seconds, 30 seconds, 1 minute or 5 minutes. At first there is none. It ends event streams too, and it also counts for AI tools and `transfuse run`. WebSockets and gRPC don't use it.
- **At the start** says whether the app opens with a new request or with the one that was open last.
- **Reset settings** puts the look, shortcuts, text, new requests, time limit and start back as they were at first. Your requests, history, cookies, proxy, certificates and folder stay.

## Use another folder

Requests are kept in `~/Transfuse` at first. To use another folder, such as one that you sync:

1. Open Settings and click Requests.
2. Beside Saved requests, click Use another and choose the folder.

While there are no requests yet, you can also click Change under the empty list.

The app shows the requests in that folder from then on. AI tools and `transfuse run` use it too, but an AI tool that is already running has to be started again.

- **Your requests don't move.** They stay in the old folder. To take them along, copy the files yourself.
- **Your settings go along**, unless the folder has settings of its own.
- **Don't share everything.** The history, cookies, tokens, proxy and certificates are in this folder too, in files that start with a dot. The app adds them to the `.gitignore` in the folder before it writes one of them. If you already committed one, git keeps following it. Take it out with `git rm --cached .history`, for example, and replace any token that was in it.
- **Going back:** click Use ~/Transfuse.

The folder has to be one for requests, so the app refuses your whole home folder.

If the folder is gone when the app starts, for example because a disk isn't connected, the app says so and shows `~/Transfuse`.

## Share requests with git

Transfuse can push your requests to a git repository and pull what others changed. It works with GitHub, GitLab and every other git server. It uses the git that is on your computer, and the way you already sign in there.

### Connect your requests

1. Make an empty repository, for example on GitHub.
2. Open Settings, click Requests, and click Connect beside Git.
3. Paste the address of the repository and click Continue. If it is empty, click Connect.
4. Look at what goes there, type a message and click Push.

To get the requests of your team, paste the address of their repository instead. They go into a new folder, and the app opens it. Your own requests stay where they are. To go back to them, [use the other folder](#use-another-folder).

If your folder is in a repository already, there is nothing to connect.

### Pull and push

A line above History shows the branch and what is waiting. You only see it if your folder is in a repository.

- **Pull 2** brings in two files that others changed. Then the app shows what came and who changed it.
- **Push 3** shows the three files that you changed. Untick what should stay with you, say what changed and click Push. If changes from others are waiting, the app pulls them first.
- **Up to date** means that nothing is waiting.

The app looks for changes from others when it starts, and when you come back to its window after five minutes or more.

- **What goes along:** requests, environments and variables, scripts, the order of the list, and lists of the Runner. Other files in the folder stay as they are.
- **What never goes:** the history, cookies, tokens, [private values](#passwords-and-tokens-in-an-import) and your settings.
- **Typed passwords and tokens:** a file that has one starts without a tick. Click Keep it private to move the value to a private file. You can still tick the file as it is.
- **Changes that wait for Save:** if you [save by hand](#save-by-hand), only what you saved goes.

### When two people change the same request

Changes to different lines fit together by themselves. If you both changed the same lines, the app asks. Your files stay as they are until you have chosen.

1. Choose Keep mine or Use theirs for each request.
2. Click Continue.

If you pushed, the push goes on after that. Not now leaves everything as it is, and you can pull again later.

### Scripts that others changed

A script that comes with a pull is off until you have read it, also in a collection where you turned scripts on. The app says which one changed. Click Read the script, and then Turn on in the Scripts tab. See [Scripts from someone else](#scripts-from-someone-else).

### Sign-in for git

Transfuse doesn't ask for a password and doesn't keep one. If `git push` works in a terminal, it works here too. If git can't sign in, set it up once:

- **GitHub:** install the [GitHub CLI](https://cli.github.com), run `gh auth login`, and say yes when it asks about git.
- **Windows:** Git for Windows opens your browser to sign in the first time.
- **SSH:** use an address such as `git@github.com:you/requests.git`. Connect to the server once in a terminal first, so that your computer knows it. A key with a passphrase has to be in the SSH agent.

### What it doesn't do

- It doesn't make or switch branches, open pull requests or show the history. Use your git program for that. Transfuse follows the branch that is checked out.
- If a merge or a rebase isn't finished, finish it in your git program first.
- If you and someone else changed the same file, and it isn't a request, the app doesn't pull. Your git program can.
- It needs git 2.26 or newer. The Flatpak and the snap can't use the git on your computer, so get the `.deb` or the AppImage for this.

### When another program changes a file

Each request is a `.http` file, so `git pull`, an editor or an AI tool can change it while the app is open. The app reads the folder again each time you come back to its window. New and changed requests then show up by themselves.

If you typed something in the same request before that, the app doesn't save it. It shows a line under the request, "Changed in another program":

- **Keep mine** saves what you typed over the file.
- **Use the new one** shows what the other program wrote. What you typed since the last save is gone.

Variables work the same way. If you close the app without choosing, it keeps both. What you typed is then in a new request with `copy` at the end of its name. Variables go to a file that ends in `.mine`, such as `variables.env.mine`.

## Share requests

1. Open a request and click Share at the top. For a whole folder, click the run button beside it and then Share, or choose Whole folder in the Share pop-up.
2. Tick what else goes into the file. Everything is off at first.
3. Click Save file, and send the file to someone.

They click Import and pick it. The file is a Postman collection (v2.1), so Postman and other apps that read those can import it too.

The page only lists what there is to share, with how many:

| | What goes along when it is ticked |
|---|---|
| **Passwords and tokens in requests** | The ones typed into sign-ins, headers, addresses and bodies. Without a tick, these places are empty. |
| **Secret variables** | The values of variables with a name such as `token` or `api_key`. Without a tick, only the names go along. |
| **Saved sign-ins** | The OAuth 2.0 tokens of these requests |
| **Cookies** | The ones for the hosts of these requests |
| **History** | What you sent from these requests. Without the first tick, its passwords are left out too. |
| **Proxy** | Its address, with its name and password |
| **Certificates** | The ones for the hosts of these requests, with their keys and passphrases |

- **Look before you share.** Transfuse knows a secret by its name or place. It can't tell that a word in the middle of a body is one.
- Anyone who has a file with ticked things can use them, for example to sign in as you.
- Variables that the requests use always go along. `{{names}}` stay names.
- Scripts always go along as they are. Look for passwords in them first. The other person has to turn them on.
- WebSocket and gRPC requests stay out. The page names them.
- A form goes along without its files. The other person chooses their own.
- Postman ignores the last five. It also doesn't show query rows that are off, and checks. They come back in Transfuse.

When you import a file that has any of the last five, Transfuse adds the requests first and then asks about each of the others. Only add them if you know who made the file. Cookies and certificates are only taken for the hosts of the requests in it.

To work on the same requests as a team, [share them with git](#share-requests-with-git).

## Back up and restore

1. Open Settings.
2. Beside Backup, click Save a backup and choose where to keep it.

The backup is one `.zip` file with your requests, variables, history and settings. It is good for moving to another computer too.

To restore one, click Restore, pick the file and click Restore again.

- **What changes:** requests and settings that are in the backup replace the ones you have. Requests that aren't in it stay.
- **Going back:** before anything changes, the app saves a backup of what you have now in `~/Transfuse`. Its name starts with `Before restoring`.
- **Keep it private.** A backup can hold passwords and tokens that you typed into requests, variables or the proxy.
- **Only restore a backup you made yourself.** Its requests can name files of your computer to send, and its settings can name a proxy.
- **What isn't in it:** cookies, the tokens of OAuth 2.0, and files that your requests send. Sign in again, and copy those files yourself.

## Resize the parts of the window

- To make the list wider or narrower, drag the line to its right.
- To give the request or the reply more room, drag the line between them.
- To change the size of the window, drag its edges.

Each part has a smallest size. The app remembers the sizes in `~/Transfuse/.layout`. A window that was maximised opens maximised again. To go back to the first ones, close the app and delete that file.

## Run a folder

1. Click the play button beside a folder. Transfuse shows what it will send.
2. Click Run. Every request in the folder and its subfolders is sent, one after another, with the environment in use.
3. Look at the list. A request failed if it got no reply, a status of 400 or higher, or a failed [check](#check-a-reply). Click one to open it.

Requests are sent in the order of the list. To change it, [put the list in your own order](#put-the-list-in-your-own-order), or use the [Runner](#choose-what-runs-and-in-what-order) for an order that is only for a run. A run really sends everything, so a `DELETE` in the folder deletes. To use a token from the first reply in the others, see [Use a value from a reply](#use-a-value-from-a-reply).

To also check what is in the replies, add [checks](#check-a-reply), or let an [AI tool](#use-it-from-ai-tools) run the folder and judge them.

## Choose what runs, and in what order

The Runner sends any requests you choose, from every folder, in your order.

1. Click Runner at the bottom of the list. It shows all your requests.
2. Tick the ones to send. Drag the three lines beside a request to move it.
3. Click Run.

These settings also work for a [folder](#run-a-folder):

| Setting | What it does |
|---|---|
| Times | Sends everything that many times, up to 10,000 |
| Pause in ms | Waits between two requests. 1,000 is one second |
| Stop after a request that fails | Leaves out the rest |
| Last, beside a request | Sends it at the end, also after a failure. Use it for a request that deletes what the others made |

**To keep it as a list**, type a name at the bottom and click Save. Open it again from the menu at the top of the Runner. A list is a text file such as `Smoke.run` beside your requests, so you can share it with git and [run it on the command line](#in-an-order-of-your-own). It has the requests and their order, but not the other settings.

**After a run**, click Save results to keep them as JUnit (`.xml`) or JSON. Click Change the run to go back to the settings.

A [script](#scripts) can also leave out a request with `pm.execution.skipRequest()`, or choose the next one with `pm.execution.setNextRequest("Name")`. WebSockets and gRPC calls can't be part of a run in the window.

## Run a folder with a data file

Transfuse can run a folder once for each row of a CSV or JSON file, for example to try 50 users.

1. Click the play button beside a folder.
2. Click "Choose a CSV or JSON file" and pick the file.
3. Write the names of its columns in your requests, such as `{{email}}`.
4. Check how many requests will be sent, and click Run.

The list shows each row when it is done, with the requests that failed in it. Click Stop to end the run early.

**CSV:** the first line has the names, and values are separated by commas. Put a value in quotes if it has a comma, a quote or a line break in it, and write a quote inside as two. Save the file as UTF-8. An empty value is filled in as nothing.

**JSON:** the file is a list of objects, such as `[{"email": "ada@example.com", "age": 36}]`, and its name ends in `.json`. Numbers, `true`, `false` and `null` are filled in as they are written, and lists and objects as JSON.

- A file can have 10,000 rows and 10 MB. It is read when you choose it, so choose it again after you change it.
- A column wins over an environment and the values of folders. A value that a [reply](#use-a-value-from-a-reply) saves while a row runs wins over a column. It is gone when the row ends, so the next row can't use it by mistake.
- The requests of these runs aren't kept in the history, because they would push everything else out.
- A column can be part of the path of a file that is uploaded, such as `@/Users/ada/{{photo}}`. Use only data files that you trust for that.

## Mock server

A mock server answers in place of your real API, with replies that you choose. Use it to build an app before the API is ready, or to try an answer that is hard to get, such as an error.

First, give your requests an example reply:

1. Open a request and click Example, beside the reply.
2. Type a status and a body. If the real API works already, send the request and click Use the last reply.

Then start the server:

1. Click the play button beside a folder, and then Start in the Mock server line.
2. Use the address that it shows, such as `http://localhost:4010`, in your app in place of the real one.

The requests that your app sends are listed there. The server stops when you click Stop or close Transfuse. You can also start it [from the command line](#run-from-the-command-line).

- **Which example is used:** the method and the path have to be the same. A part such as `{{id}}` fits anything, so `/users/{{id}}` answers `/users/5`. If several requests fit, the one with the most equal parts is used, then the one with the most equal query parameters.
- **The start of the path:** if `{{host}}` is `https://api.example.com/v1`, both `/v1/users` and `/users` work.
- **Without an example:** a request that fits but has no example gives a status of 501, and one that nothing fits gives 404. The reply says why.
- **Who can use it:** only programs on your computer. Web pages can read the replies if they come from `localhost` or from your own network, such as `192.168.1.4`. Other websites can't.
- **Imports:** [Postman](#import-from-postman) and [OpenAPI](#import-from-openapi) files bring their examples along.
- **In the file:** the example is kept with the request, in lines that start with `# @example` and `# |`. It is never sent. It is kept as plain text, so take out secrets first. An example can be up to 1 MB.
- It doesn't check what your app sends, and it always gives the same reply. gRPC, WebSockets and event streams aren't answered.

## Use a value from a reply

For example, sign in with one request and send its token with the others.

1. Open the request whose reply has the value, and click Variables.
2. At the bottom, under "Save from the reply of this request", type a name such as `token`.
3. Beside it, type where the value is. In a JSON reply, that is a path such as `data.token` or `users[0].id`. The first item of a list is `[0]`. For a header of the reply, type `header` and its name, such as `header ETag`.
4. Send the request.
5. Write `{{token}}` in the address, a header or the body of other requests. It works when you send one, and in a run of a folder.

**If you send a request before its value is there,** the app names the request that you have to send first.

**If the value isn't in the reply,** the app says so above it. In a run, the request counts as failed. The old value is dropped, also if the request itself fails, so it isn't sent by mistake.

**Where values are kept:** only in memory. They are gone when you close the app, and no file has them. They belong to the environment that was in use, so switching to another one and sending a request drops them.

**Which value is used:** a value from a reply wins over an environment and the values of folders with the same name.

A value from a reply is filled in as it is. If it has `{{names}}` or line breaks in it, it can't bring in your other values or add headers. It also can't choose which file is uploaded.

The rule is kept with the request, as a line such as `# @set token = data.token` among its headers. You can also write it there yourself. Such lines aren't sent. An import, a pasted curl command and an AI tool can't bring rules with them. A name with a dot or a bracket in it can't be used in a path.

## Go back to a reply

When you open another request and come back, the last reply is still there, with its headers, what was sent and its checks. So you can copy an ID or a token from one reply into the next request. To have that done for you, see [Use a value from a reply](#use-a-value-from-a-reply).

- If you changed the request or the environment since, the app says so above the reply.
- Replies are only kept in memory, up to 8 MB in all. The oldest go first, and all of them are gone when you close the app. Errors, messages of WebSockets and the replies of a folder run aren't kept.

## Compare two replies

Click **Pin reply** under the reply to an HTTP request. Change a parameter if you like, then click **Send** again. The pin stays for as many tries as you like, even if a request fails to connect.

For two JSON objects or lists up to 64 KB, **Diff** shows the changes right in the reply. A red line with a minus comes from the pinned reply. A green line with a plus comes from the latest one. A changed value has both lines. The app matches fields by name and list items by position. The order of fields and spaces between them don't count. Writing a number differently does.

Use Previous and Next in Diff to jump between groups of changed lines. Changes only hides unchanged lines and Show all brings them back. Copy takes the view on show.

Click a red or green line and choose Ignore to skip that path for the rest of the pin. The path is replaced by an ellipsis in Diff. Restore all brings the fields back. This works for up to 32 simple paths, among the first 256 changed values. Array indexes refer to positions. The original replies stay intact.

Click **Pinned** or **Latest** to read either body on its own. Find and Copy work on the view you're reading. Latest keeps your choice of format and Filter. With a filter, the latest reply stays on show until you choose Diff or Pinned, which show unfiltered values.

For other replies, including broken JSON and documents too large or deep to lay out together, the app compares the first 64 KB as they came. If only that part matches, it says so. The pin keeps at most those 64 KB.

Click **Clear pin** when you're done. Opening another request, switching environments or closing the app also clears it. The pin counts towards the 8 MB kept in memory.

## Look at a reply in another way

Under a reply, choose how to show it. The request isn't sent again.

- **Formatted** lays JSON, XML and HTML out, with each value or element on its own line. Text inside an element stays together. Other text stays as it is, and so does XML with a mistake in it.
- **Raw** is the text as the server sent it.
- **Hex** shows the bytes: where each row starts, the bytes, and the letters among them. It also works for a reply that isn't text, such as an image. It shows the first 256 KB.
- **Base64** shows the bytes as one long line of letters, to copy an image or another file into JSON or a web page. It works for replies up to 10 MB.

Click a field in an unfiltered JSON reply up to 1 MB to copy its path or value. For simple paths you can also filter the reply or click Variable and name a rule for future sends. Done closes the actions.

If the value is Base64 with text in it, click **Decode** to read that text under the reply. JSON, XML and HTML in it are laid out. Copy beside it takes only the decoded text. When the whole reply is Base64, click anywhere in it. Decode doesn't show for Base64 of an image or another file. Save and Copy above the reply still use the reply as it came.

To see only a part of a JSON reply, type its path in Filter, beside these:

- `users[0].name` is the name of the first user.
- `users[].name` is a list with the name of every user. Users without a name are left out.

The filter stays when you send again. Clear it to see all of the reply.

Copy takes what you see. Save always keeps the exact bytes that came. Your choice stays until you open another request. Replies from gRPC, WebSockets and event streams don't have this.

## See where the time went

Click the time above the reply. A line shows how long each part took: finding the address of the server (DNS), the connection, its encryption, waiting for the first byte, and the download. After a redirect, the time of the requests before it comes first. Click the time again to hide the line.

## Find text

1. Press Command-F, or Ctrl-F on Windows and Linux.
2. Type what you look for. The app marks every place where it is, shows how many there are, and goes to the first one.
3. Press Return for the next one and Shift-Return for the one before. After the last one it starts again at the top.
4. Press Escape or click Done to close the search.

- **Where it looks:** in the reply. Click in the body, the headers or another text of the request first to search there instead.
- **Selected text:** select a word before you press Command-F to search for it.
- **Capital letters:** `id` also finds `ID`.
- **New replies:** the search stays open when you send again, and looks in the new reply.

## Collapse parts of JSON

Click the arrow beside a line that ends in `{` or `[` to collapse what is in it. Click the arrow or the dots to open it again. It works in the reply and in the body of the request.

- **Nothing is lost:** Copy, Save and Send still use all of the text.
- **Searching:** a hit in a collapsed part opens it. So does moving the caret into it.
- **JSON on one line:** choose Formatted under the reply first. A body that you write on one line has no arrows.

A new reply starts with everything open.

## See what was sent

If a server doesn't answer as you expect, look at the request that it got. In Postman, this is in the Console.

1. Send the request.
2. Click Sent, beside the reply.

The tab shows the address, every header and the body, with the values of `{{names}}` filled in. Headers that `curl` adds itself are in it too, such as `Host` and `Content-Length`. If the server redirects, or the sign-in needs more than one request, you see all of them in order. The tab also works if no reply came. If there was no connection, it says that nothing was sent.

**Passwords and tokens are hidden,** so you can share a picture of it. Transfuse goes by the name of a header, a cookie, a part of the address or a field in the body, such as `Authorization` or `password`. A secret under another name is shown, so look before you share. A `{{name}}` that has no value stays as it is, because that is often the mistake.

WebSockets, gRPC calls and runs of a folder don't have this tab. To get the values as well, click More and choose Copy as curl.

## See the certificate of a server

For a request over `https://`, you can look at the certificate that the server showed.

1. Send the request.
2. Click Headers beside the reply, and then Certificate at the bottom.

It lists who the certificate is for, who issued it, from when until when it is valid, the names it covers, its key and its fingerprint. Under that is the certificate itself, in the PEM format, for tools such as `openssl x509`. Copy takes all of it.

- **After a redirect,** it is the certificate of the last server.
- **If the certificate isn't trusted,** there is no reply and no certificate to show. [Send without checking it](#certificates-and-redirects-of-one-request), and then look at it.
- **Without encryption,** Certificate isn't there. WebSockets, gRPC calls and runs of a folder don't have it either.

## Check a reply

Click a JSON field in the latest reply and choose Check. Next cycles through suggestions such as type, existence and list length. Edit the text and click Add to keep it. Send again to run the check. Reserved names such as `status` and null values have no suggestions.

A check says what the reply of a request has to be like. For anything that a check can't say, use a [script](#scripts).

1. Open the request and click Checks.
2. Write one check in each field, such as `status is 200`.
3. Send the request. The app says above the reply what failed, or that all checks passed.

| Write first | To look at |
|---|---|
| `status` | The status, such as `200` |
| `time` | How long the reply took, in milliseconds |
| `body` | The whole body, as text |
| `header ETag` | A header of the reply |
| `data.id` or `users[0].name` | A value in a JSON reply |

| Then | It passes if the value |
|---|---|
| `is 200` | is the same |
| `is not draft` | is something else |
| `is one of 200, 201` | is one of these. `is not one of` is the opposite |
| `is a number` | is of this kind. Also `a string`, `a boolean`, `a list` and `an object`, and `is not a number` |
| `is empty`, `is not empty` | has nothing in it, or has something |
| `contains @example.com` | has this text in it. `does not contain` is the opposite |
| `has 3 items` | is a list with that many items |
| `above 5`, `below 500` | is a larger or a smaller number |
| `exists`, `is missing` | is in the reply, or isn't |

- **In a run:** a request with a failed check counts as failed. This also works with a [data file](#run-a-folder-with-a-data-file) and [on the command line](#run-from-the-command-line).
- **When an error is right:** a status of 400 or higher usually counts as failed. With a check such as `status is 404`, that status counts as good.
- **Variables:** you can use `{{names}}`, such as `data.email is {{email}}`.
- **Exact text:** capital letters matter. Put the value in quotes if it starts or ends with a space, or is empty, such as `name is ""`.

Checks are kept with the request, as lines such as `# @check status is 200` among its headers. They aren't sent.

## Scripts

A script is a bit of JavaScript that runs before a request is sent, or after its reply. Use one to sign a request, to work out a value, or to test a reply in a way that a [check](#check-a-reply) can't.

1. Open the request and click Scripts.
2. Choose Before sending or After the reply, and type the script.
3. Send the request. The tests of the script are listed under Checks. What it writes with `console.log`, and each request it sends, is in the [Console](#console) and at the end of the Sent tab.

The commands have the same names as in Postman. This one goes before the request, and signs it:

```js
const time = String(Date.now());
pm.request.headers.upsert({ key: "X-Time", value: time });
pm.request.headers.upsert({ key: "X-Signature", value: CryptoJS.HmacSHA256(time, pm.environment.get("secret")).toString() });
```

This one goes after the reply. It tests the reply and keeps a value for other requests:

```js
pm.test("There is a user", () => {
  pm.response.to.have.status(200);
  pm.expect(pm.response.json().users).to.have.length.above(0);
});
pm.environment.set("userId", pm.response.json().users[0].id);
```

This one goes before the request. It signs in with another request, and uses the token:

```js
const reply = await pm.sendRequest({
  url: pm.variables.replaceIn("https://{{host}}/login"),
  method: "POST",
  header: { "Content-Type": "application/json" },
  body: { mode: "raw", raw: JSON.stringify({ user: "ada", password: pm.environment.get("password") }) },
});
pm.request.headers.upsert({ key: "Authorization", value: "Bearer " + reply.json().token });
```

| You can use | For |
|---|---|
| `pm.request` | The method, address, headers and body. A script before the request can change them. |
| `pm.response` | The status, headers, time and body of the reply, such as `pm.response.json()` |
| `pm.test`, `pm.expect` | Tests. A failed one counts like a failed check. |
| `pm.environment`, `pm.collectionVariables`, `pm.globals` | Values for this request and the ones after it |
| `pm.variables` | Values for this request only |
| `pm.iterationData`, `pm.info`, `pm.cookies` | The row of a data file, the name of the request, and the cookies that the reply sets |
| `pm.sendRequest` | Another request, with `await` or with a function that gets the reply |
| `CryptoJS`, `btoa`, `atob`, `Buffer` | MD5, SHA and HMAC, AES, Base64 and hex |

The older names, such as `postman.setEnvironmentVariable`, `tests` and `responseBody`, work too.

- **Values you set** are kept in memory, like [values from replies](#use-a-value-from-a-reply), and are gone when you close the app. All three scopes share one list. Your `.env` files don't change.
- **For a whole folder:** put a file `.before.js` or `.after.js` in the folder, such as `~/Transfuse/Shop/.before.js`. It runs for every request in it, before the script of the request itself.
- **In a run:** scripts also run in a run of a folder, with a data file and [on the command line](#run-from-the-command-line).
- **The order of a run:** `pm.execution.setNextRequest("Name")` chooses what is sent next, and `setNextRequest(null)` ends the run, or its current row. Requests that go last are still sent. `pm.execution.skipRequest()`, in a script before the request, leaves that request out. A run stops after 1,000 such changes, so a mistake can't go on for ever. For one request by itself, `setNextRequest` does nothing.
- **Requests of a script:** they go through your proxy, with your [client certificates](#client-certificates). `{{names}}` in them aren't filled in, so use `pm.variables.replaceIn`. In the window they use your cookies too. A script can send 50 of them, one after another, and each can take a minute.
- **When an error is right:** if a test looks at the status and passes, a status such as 404 counts as good.

### Console

The Console tab beside the reply lists every request you have sent since you opened the app, also those of a run. Each has its address, its status and its time. Under it is what its scripts wrote with `console.log`, and what went wrong in a script or a test.

- **Passwords and tokens** are hidden, like in the Sent tab.
- **Clear** empties it. It is only kept in memory, and the oldest lines go when it gets long.
- **In a small window** the tab isn't there. Make the reply wider to see it.

### Scripts from someone else

Scripts that come with an import, or with a folder from git, are off until you turn them on. Read them in the Scripts tab, then click Turn on there. That is for all scripts that the collection has now, and only on your computer. Turn off stops them again. If you write the first script of a collection yourself, it is on right away.

If a script changes outside the app, for example with `git pull` or in an editor, it is off again until you click Turn on. The other scripts of the collection stay on. What you type in the Scripts tab stays on.

A script can read the values of the request, its folders and its environment, such as a password. It can put them into the request, or send them anywhere with `pm.sendRequest`. That is why you should read it first. These limits are always there:

- It can't open files or start programs. It runs in a separate program that has no commands for that.
- Transfuse sends its requests, and lists each of them in the Sent tab and in the output of `transfuse run`. For a run in the window, look in the [Console](#console).
- It can't add a file to a request.
- It is stopped after 2 seconds of work, without the time it waits for a reply, or if it needs more than 256 MB of memory.

### What scripts can't do yet

- `pm.visualizer`, `pm.vault`, `pm.cookies.jar` and `pm.execution.runRequest` aren't there. Nor are packages such as `lodash`, `moment` and `ajv`, or other encryption than AES. A script that uses one stops, and the app says which one it was.
- Scripts don't run for WebSockets and gRPC, or for replies larger than 10 MB.
- A script can send text and forms, but no files.
- On a Mac, the engine of macOS runs scripts, and on Windows and Linux it is QuickJS. The `pm` commands are the same, but the words of an error can differ. `toLocaleString` writes dates and numbers in the way of a country only on a Mac.
- `Math.random` and `crypto.getRandomValues` are fine for test data, but not for real keys.

A script is kept with the request, as lines that start with `# |` under `# @before` or `# @after`.

## Run from the command line

The app is also a command, for a terminal, a CI job or cron. It opens no window and needs no display.

```
transfuse run Shop                          # a folder
transfuse run "Shop/List users"             # one request
transfuse run Shop --env Production         # with an environment
transfuse run Shop --data users.csv         # once for each row of a file
transfuse run Smoke.run                     # requests in an order of your own
transfuse run Shop --bail                   # stops after the first request that fails
transfuse run Shop --times 5 --delay 1000   # five times, with a second between two requests
transfuse run Shop --parallel 8             # up to eight requests at a time
transfuse run Shop --report results.xml     # also saves the results, as JUnit or JSON
transfuse run Shop --scripts                # also runs scripts that aren't turned on
transfuse run Shop --dir ./api              # requests from another folder than ~/Transfuse
transfuse mock Shop                         # a mock server for a folder
transfuse --help
```

On a Mac, the program is inside the app. To give it a short name, run this once. If there is no `/usr/local/bin`, make it first.

```
sudo ln -s /Applications/Transfuse.app/Contents/MacOS/transfuse /usr/local/bin/transfuse
```

It prints a line for each request, and a summary:

```
ok    200  GET  Shop/1 Sign in  132 ms
FAIL  404  GET  Shop/2 List  41 ms
2 requests, 1 failed. Environment: Local
```

- **Exit code:** 0 if everything went well, 1 if a request failed, and 2 if the command itself was wrong, such as a folder that isn't there. A request failed if it got no reply within a minute, a status of 400 or higher, a gRPC status other than 0, a failed [check](#check-a-reply), or a reply without a value that it should [save](#use-a-value-from-a-reply).
- **Environment:** without `--env`, it is the one you chose in the window.
- **Folder or request:** if both have the same name, `Shop` is the request and `Shop/` is the folder.
- **Secrets:** it never prints headers, bodies or addresses. A failed [check](#check-a-reply) prints the one value that it looked at, up to 80 characters. It leaves that out if it is the whole body, or if the name looks like a token or a password. In an error message, it hides values from replies and values whose name looks like a token or a password.
- **Several at a time:** with `--parallel 8`, up to eight requests are on their way together, and the results still show in the order of the folder. A request with a script or with a [value to save](#use-a-value-from-a-reply) waits for the ones before it, and the ones after it wait for it. Clean-up requests, gRPC calls, and the next row or round wait too. You can choose up to 50, but not together with `--bail` or `--delay`. Only use it if the requests don't depend on each other in another way, such as one that creates what the next one reads.
- **Scripts:** it runs the [scripts](#scripts) of collections that you turned on in the window. In CI nothing is turned on, so add `--scripts`. Only do that with scripts you have read.
- **OAuth 2.0:** it can get and renew tokens, but it never opens a browser. A request that needs one fails and says so. Tokens are kept in `.tokens` in the folder with the requests.
- **Proxy and client certificates:** it uses the ones from Settings. They are read from the folder with the requests, so `--dir` uses that folder's.
- **gRPC:** it makes your saved [gRPC](#grpc) calls too, and shows their gRPC status, such as `ok    0 OK  gRPC  Shop/Get`. If a call gets many messages, it stops after 30 seconds or about 100 KB, and what came by then is the reply.
- **Cookies:** it doesn't use or keep any. If an API signs in with a cookie, run the folder in the window.
- **In Git:** if the folder with the requests is in a repository, the app keeps its private files, such as `.tokens` and `.history`, out of it. It adds them to the `.gitignore` in that folder. Add any `.env` file with secrets yourself.
- **Imported secrets in CI:** the [private files](#passwords-and-tokens-in-an-import) aren't in the repository. Write their values to an environment for the job, with the same names, such as `imported_token`.
- **Mock server:** `transfuse mock Shop` answers on port 4010, or on the next free one, until you press Ctrl-C. `--port 5000` chooses another. It prints a line for each request, and reads your files again when they change.
- It never looks for updates and doesn't add to the history.

### In an order of your own

A folder is sent in the [order of the list](#put-the-list-in-your-own-order). For another order, or for requests from more than one folder, use a list. Save one in the [Runner](#choose-what-runs-and-in-what-order), or write it yourself:

1. Make a text file in `~/Transfuse`, or in the folder you use with `--dir`. Its name ends in `.run`, such as `Smoke.run`.
2. Write the name of one request on each line, as the app shows it. A line that starts with `#` is a comment.
3. Add `cleanup` after a request that should be sent last, such as one that deletes what the others made.
4. Run it with `transfuse run Smoke.run`.

```
# Buys something and removes it again
Shop/Sign in
Shop/Orders/Create
Shop/Orders/Read
Shop/Orders/Delete  cleanup
```

- **After a failure**, the run goes on, so you see everything that is wrong. Add `--bail` to stop at the first failure. That helps when the other requests need the one that failed, such as a sign-in. Requests with `cleanup` are still sent.
- With `--data`, the whole list is sent for each row. `--bail` then also leaves out the rows that come after.
- If a name in the list is wrong, nothing is sent, and the command says which line it is.
- A backup includes these lists.

### Reports

`--report results.xml` saves the results as JUnit, which most CI services can show. `--report results.json` saves them as JSON. The folder for the file has to be there already.

A report has the name, status, time and result of each request, and what was wrong. It has the same [limits for secrets](#run-from-the-command-line) as the lines in the terminal, so there are no headers or bodies in it.

### In GitHub Actions

Keep your requests in the repository, for example in `api/`. Get secrets from GitHub, and write them to an environment just for the job.

```yaml
name: API
on: push
jobs:
  api:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - name: Get Transfuse
        run: |
          sudo apt-get update
          sudo apt-get install -y libwayland-client0 libxkbcommon0 libxcb1 libxcb-randr0 libharfbuzz0b libfontconfig1 libfreetype6
          curl -fsSL https://github.com/s-kris/transfuse/releases/latest/download/transfuse-linux-x86_64.tar.gz | tar xz -C "$RUNNER_TEMP"
      - name: Run the Shop folder
        env:
          TOKEN: ${{ secrets.API_TOKEN }}
        run: |
          printf 'host=https://staging.example.com\ntoken=%s\n' "$TOKEN" > api/CI.env
          "$RUNNER_TEMP/transfuse/transfuse" run Shop --dir api --env CI
```

On Linux, the program needs these libraries to start, although it shows no window.

### With cron

This runs a folder every morning at 7 and keeps the results in a file.

```
0 7 * * * /usr/local/bin/transfuse run Shop --env Production >> "$HOME/transfuse.log" 2>&1
```

### On Windows

`Transfuse.exe` is an app with a window, so terminals treat it differently: they don't wait for it to end. Start it like this, so the terminal waits and gets the exit code.

- **PowerShell:** `.\Transfuse.exe run Shop | Out-Host`, and then read `$LASTEXITCODE`.
- **Command Prompt:** `start /b /wait "" Transfuse.exe run Shop`, and then read `%ERRORLEVEL%`. In a `.bat` file, `Transfuse.exe run Shop` is enough.

Without that, the results still show, but after the next prompt. Sending them to a file or another program works as usual.

## Queries, forms and files

The Query tab shows the part of the address after `?` as a table. Type in the empty row to add one. Clear a row's box to switch it off without losing it, or click `×` to remove it.

To add many at once, paste them into an empty Name box. It takes `page=1&limit=20`, a whole address, one row a line as `name: value` or `name=value`, and two columns from a spreadsheet. In a list with one row a line, a row that starts with `//` is added switched off. Copy all copies the rows in the same way, as Postman's bulk edit does. This also works for forms.

The methods include `QUERY`, which asks for something with a body.

The menu in the Body tab chooses the kind of body:

- **Text:** JSON or any other text.
- **Form:** rows of names and values, sent as `application/x-www-form-urlencoded`.
- **Form with files:** rows sent as `multipart/form-data`. Click File in a row to choose a file.
- **File:** the whole body is one file.
- **GraphQL:** a query, and its variables as JSON. See [GraphQL](#graphql).

To lay out JSON in the body, click Format. It keeps `{{names}}` and doesn't change any value. Undo takes it back.

Only the path of a file is saved, so the file has to stay where it is. In the `.http` file, a form with files has one row a line, such as `name=Ada` or `photo=@/Users/ada/cat.png`. A body from a file is `< /Users/ada/cat.png`.

## GraphQL

1. In the menu in the Body tab, choose GraphQL. The method becomes POST.
2. Write the query in the upper half, and its variables in the lower half as JSON, such as `{"id": 1}`.
3. If the query has more than one operation, choose the one to send in the second menu.
4. Send the request.

`{{names}}` work in both halves. If the variables aren't a JSON object, the request isn't sent and the app says so.

In the `.http` file, the body is the JSON that is sent, and the line `# @graphql` in the headers marks it. Without that line, the app shows the body as text.

## curl commands

To make a request from a command, paste it into the address. It starts a new request, and the one that was open stays as it is. The app lists anything it left out. Files are always left out, so choose them again under Body.

To copy a request as a command, click More at the top and choose Copy as curl. The command has the values of your environment and your sign-in in it, so check it for passwords and tokens before you share it. If an OAuth 2.0 sign-in has no token yet, the command says `TOKEN` in its place. The command is for Bash and similar shells. On Windows, use it in Git Bash or WSL.

## Copy as JavaScript or Python

Click More at the top and choose Copy as JavaScript or Copy as Python. The code has your values and your sign-in in it, like a copied curl command.

- **JavaScript** uses `fetch`. A form with files or a body from a file needs Node.
- **Python** uses the `requests` package.

If the language can't do something, such as an AWS signature, a comment at the top says so.

## Certificates and redirects of one request

A server on your own computer often has a certificate that nobody else trusts. The reply then shows an error about the certificate.

1. Click Send without checking it, under the error. You can also click More at the top and choose Don't check certificates.
2. To check again, click More and choose Check certificates.

This is only for the open request, and a line above the reply reminds you of it. Without the check, someone between you and the server could read and change what you send, so use it only for servers you know. A request that you import never brings this with it.

To see a redirect in place of the page it leads to, click More and choose Don't follow redirects.

Both are kept with the request, as the lines `# @insecure` and `# @no-redirect` among its headers. WebSockets and gRPC don't have them.

## WebSockets

1. Type an address that starts with `wss://` or `ws://`, and click Connect.
2. Write a message in the Message tab. Command-Return sends it.
3. Read the messages on the right. `>` marks one that you sent, and `<` one that came.
4. Click Disconnect when you are done. Opening another request also closes the connection.

Headers, variables and sign-ins with a token, a password or OAuth 2.0 work as they do for other requests. Digest, NTLM and AWS sign-ins don't, and neither do cookies, the proxy and client certificates from Settings. If the server wants a protocol, add it under Headers, such as `Sec-WebSocket-Protocol: graphql-transport-ws`.

The address, the headers and the last message are saved with the request. The messages that came are not, so copy them if you want to keep them. Data that isn't text is shown as its first 32 bytes, and a message can be up to 64 MB.

A folder run leaves WebSockets out, and AI tools can't open them.

`wss://` is encrypted, and the server's certificate is checked. Your system does this: the Network framework on a Mac, Schannel on Windows and OpenSSL on Linux.

## gRPC

1. Type the address of the server, with `grpcs://` if it uses encryption and `grpc://` if it doesn't. For example, `grpc://localhost:50051`.
2. Click Find methods in the Message tab, and choose one. The app writes a message with all its fields for you to fill in.
3. Click Send. The reply is shown as JSON, with the gRPC status, such as `0 OK` or `5 NOT_FOUND`.

Find methods asks the server, which has to list its own methods. This is called server reflection, and many servers have it off. If yours has, use its `.proto` file:

1. Click Use a .proto file in the Message tab, and choose the file that has the `service` in it.
2. Choose a method and send, as before.

The app reads the file again each time you send, so changes to it count right away. It looks for the files that yours imports in the same folder, and then in each folder above it. Google's own files, such as `google/protobuf/timestamp.proto`, are built in. The place of the file is kept with the request, as a line in Headers that isn't sent: `# @proto /code/shop.proto`. To go back, open the list of methods and choose Ask the server instead.

All four kinds of calls work. If a method takes or gives many messages, they are listed on the right as they come, like those of a [WebSocket](#websockets). Send message sends one more, and Finish says that it was the last. Stop ends a call that is still going.

Headers are sent as metadata. Variables, checks, saved values and sign-ins with a token, a password or OAuth 2.0 work as they do for other requests. Digest, NTLM and AWS sign-ins don't, and neither do cookies, the proxy and client certificates from Settings.

- 64-bit numbers are text in the JSON, such as `"42"`, and bytes are Base64. That is how gRPC's own JSON does it.
- gRPC doesn't send a field that is `0`, `false` or empty, so the reply leaves it out.
- Times and durations show as `seconds` and `nanos`.
- A message that you send can be up to 4 MB, and one that comes up to 64 MB. Compressed messages aren't read.
- A folder run in the window leaves gRPC out. [`transfuse run`](#run-from-the-command-line) and [AI tools](#use-it-from-ai-tools) can make these calls.

Your system does the encryption and checks the server's certificate: the Network framework on a Mac, Schannel on Windows and OpenSSL on Linux.

## Event streams

Some servers send a reply bit by bit, as events. Many AI services do this while they write an answer. It is also called server-sent events, or SSE.

1. Send the request as usual. If the reply is an event stream, the app shows each event when it comes.
2. Click Stop, or press Escape, to end it. What came stays, and you can save it.

Each line has the time, the name of the event if it has one, and its data. Save keeps exactly what the server sent.

In a run of a folder, on the command line and from an AI tool, a stream that doesn't end is stopped after the time that a request can take. What came until then counts as the reply. The app doesn't connect again when a stream ends.

## Environments and variables

1. Click the menu at the top right and choose New environment.
2. Give it a name and write one value a line, such as `host=api.example.com`.
3. Use the value in an address, header or body as `{{host}}`.
4. To switch, choose another environment from the same menu.

In Variables, click Sources to see which definition wins for each name in the address, headers and body. Edit source opens the winning file. Private, secret and runtime values are masked. This snapshot describes the request before scripts run.

When you type `{{`, the app lists the names that fit, with their values. Press Return or Tab to take one, or click it. The values of names such as `password` or `token` aren't shown.

Values are filled in when you send. The saved request keeps `{{host}}`. If an address or a header uses a name without a value, the request isn't sent and the app says which name it is. A body is sent as it is, because brackets can be a part of it, and the app says so above the reply.

The app makes these values itself. They have the same names as in Postman, and each place gets a new one every time you send:

| Name | Value |
|---|---|
| `{{$guid}}`, `{{$randomUUID}}` | A random ID, such as `6f1c2a3e-9b4d-4e8f-a1b2-c3d4e5f60718` |
| `{{$timestamp}}` | The seconds since 1970 |
| `{{$isoTimestamp}}` | The date and time, such as `2026-12-31T09:30:00.000Z` |
| `{{$randomInt}}` | A number from 0 to 1000 |

A folder can have values of its own, and so can all requests together. Choose which ones to edit in the Variables tab. If a name has more than one value, the closest one is used, in this order:

1. A [value from a reply](#use-a-value-from-a-reply).
2. A column of a [data file](#run-a-folder-with-a-data-file).
3. A folder inside another folder.
4. The environment.
5. The top folder, which is the collection in an import.
6. All requests.

In a header, `Authorization: Basic name:password` is encoded for you, so `Basic {{name}}:{{password}}` works too.

Environments are `.env` files in `~/Transfuse`, and the values of a folder are in its `variables.env`. A line that starts with `#` is off. Secrets can be in a [private file](#passwords-and-tokens-in-an-import) beside it.

### Keep a typed token private

If you type a password or a token into a request or a variable, it is saved in that file. In a folder that is in git, it is easy to commit by accident. So the app shows a line under the request, "Typed password or token", once the request is saved.

- **Keep it private** moves the value to a [private file](#passwords-and-tokens-in-an-import) that git ignores, and puts a name such as `{{token}}` in its place. The request sends the same as before. The value is under Variables, in the entry that says private.
- **Ignore** leaves it as it is, and the line doesn't come back for this request or file. The app remembers that with the line `# @secrets-ok`. Delete that line to be told again.

The line never stops you from saving or sending. It is only for values of 8 or more characters in a place for a secret, such as a sign-in or a field called `password`. It can't find one in the middle of a text. If you committed a token before, it is still in the history of git, so get a new one.

## Sign-ins

1. Open the Auth tab of a request and choose the kind: Bearer token, Basic, Digest, NTLM, AWS signature or OAuth 2.0.
2. Fill in the fields. Each one can use a value such as `{{password}}`.
3. Send the request.

The sign-in is kept as an `Authorization` line in the headers. You can also write it there yourself.

OAuth 2.0 gets its token in one of three ways: with the app's own ID and secret, with a name and password, or in your browser. For the browser:

1. In your app's settings at the sign-in service, allow the callback `http://localhost:8425/callback`. To use another port, change Callback in the Auth tab. It has to be an address on this computer.
2. Send the request. Your browser opens the sign-in page.
3. Sign in. The request is then sent by itself.

The token is used until it runs out, and is then renewed. To get a new one sooner, click Sign out in the Auth tab. Tokens are kept in `~/Transfuse/.tokens`, as plain text that only your user account can read on Mac and Linux.

On Windows, NTLM is sent as Negotiate, because the curl of newer Windows has no NTLM of its own. A server that accepts only NTLM, and not Negotiate, refuses it.

If a service needs more settings, add them to the line in Headers, such as `audience=https://api.example.com`.

### One sign-in for a folder

1. Click the three dots beside the folder.
2. Choose the kind of sign-in and fill in the fields.

Every request in the folder and in the folders inside it now signs in this way.

- **A request with a sign-in of its own** uses that one.
- **A request that shouldn't sign in:** open its Auth tab and choose No sign-in. To use the one of the folder again, choose Like the folder in the same menu.
- **Two folders with a sign-in:** the closest one is used.
- **AI tools:** a request that an AI tool saves in the folder doesn't use its sign-in.

It is kept in the file `.sign-in` in that folder, as plain text. Don't share that file if a token is typed into it. A value such as `{{token}}` keeps the token out of it.

## Size and memory

Postman 12.42.3 and Transfuse, on the same machine for each system. The figures for Transfuse are from 0.36.0. All were measured from 29 December 2026 to 1 January 2027.

| | Transfuse | Postman |
|---|---|---|
| **Mac**, installed | 2.41 MB | 502 MB |
| **Mac**, memory when idle | about 52 MB | about 400 MB |
| **Windows**, installed | 4.1 MB | 583 MB |
| **Windows**, memory when idle | 82 MB | 361 MB |
| **Linux**, installed | 6.6 MB | 580 MB |
| **Linux**, memory when idle | about 140 MB | 556 MB |

- Postman was on its first screen, before any request. It also does far more than Transfuse, and that is part of the difference.
- Most of Transfuse's memory is the window's own pixels, so a larger window uses more. On a Mac with a Retina screen, it used 52 MB in the default window of 1180 × 740 and 65 MB in one that fills a 14-inch laptop's screen. It uses more while you send requests with long replies. In 0.34.0, which started with 61 MB, that took the default window up to 78 MB. A full-screen window on a larger screen can use more than 100 MB.
- The Mac is a real one with a Retina screen. Windows and Linux ran on GitHub's machines, which have no graphics card and draw in software. Both apps use more memory that way.
- The app for Intel Macs is 3.07 MB.
- The program that runs scripts is 0.07 MB of it on a Mac, 0.8 MB on Windows and 0.7 MB on Linux. It only starts when a request has a script.
- On Linux, 2.9 MB of the app is `wgpu-native`, the graphics library that Blood's windows need there.
- Memory is the "Footprint" on the Mac, the private working set on Windows and the proportional set size on Linux.

## Windows and Linux

![Transfuse on Windows](windows.png)

![Transfuse on Linux](linux.png)

- **Windows** needs Windows 10 or 11 on x64, which come with curl. The app isn't signed, so Windows warns about it.
- **Linux** needs x64, `curl`, a Vulkan driver, FreeType, HarfBuzz and Fontconfig. Import, Save and choosing files also need `zenity`, and WebSockets and gRPC with encryption need the OpenSSL library (`libssl`), which most systems have. Text in other languages needs a font that has its letters, such as Noto Sans. For Chinese, Japanese and Korean, use Noto Sans Mono CJK. Colour emoji show as boxes.
- **On GNOME**, such as in Ubuntu, the app uses X11, because GNOME draws no title bar for it on Wayland. On other desktops with Wayland, it uses Wayland if they draw title bars.
- **The `.flatpak` and the `.snap`** bring what the app needs, or get it from Flathub and the Snap Store. They can only open files in your home folder and on other disks. The snap can't open hidden files and folders that are directly in your home folder, such as `~/.ssh`. Your requests are in `~/Transfuse`, as with the other packages. In a terminal, the command is `flatpak run com.transfuseapp.Transfuse` or `transfuse`, for example for [AI tools](#use-it-from-ai-tools). The snap can use other disks after `sudo snap connect transfuse:removable-media`.
- The Platforms workflow on GitHub uses the app on both like a person would. It sends requests, opens a WebSocket, makes gRPC calls, pastes a body, copies a reply, imports a collection through the system's file dialog and checks that closing the window saves. We have not tried it on other Windows or Linux computers.

## Import from Postman

1. In Postman, open the menu beside a collection, choose Export and save the JSON file. The v2.0 and v2.1 formats work.
2. In Transfuse, click Import and pick that file. You can also drag it from a folder onto the window, and drop it when the app says "Drop to import". This works for every `.json`, `.yaml`, `.yml` and `.zip` file that Import takes.

To bring all your collections at once:

1. In Postman, open Settings, Account settings, Account, Export Data. Choose collections and environments, then Request Data Export. In a team, only admins can do this.
2. Postman emails you a link to a zip file. The link works for two days.
3. In Transfuse, click Import and pick the zip. You don't need to unpack it.

Each collection becomes a folder, and its own folders stay as they are. Its variables are kept with the folder, and global variables apply to all requests. Environments come across from a backup, or from an environment you export by itself. Bearer, Basic, API key, Digest, NTLM, AWS and OAuth 2.0 sign-ins come across. Tokens don't always, so OAuth 2.0 may ask you to sign in again. Headers that were switched off are kept as lines that start with `#`, which aren't sent.

Forms with files come across without the files. Choose each one again under Body, so that a collection from someone else can't send your files.

The first example of each request comes across, for a [mock server](#mock-server).

Scripts come across, but they are off. [Read them and turn them on](#scripts-from-someone-else). Some commands [aren't there yet](#what-scripts-cant-do-yet).

Other kinds of sign-in and Postman's history don't come across. The app lists the requests that need a look.

### Passwords and tokens in an import

An import from Postman or Bruno moves passwords and tokens out of the files that you may share with git:

- **Typed into a request:** the request gets a name such as `{{imported_token}}` in place of the token, and sends the same as before.
- **In a variable or an environment:** the name stays in the `.env` file without its value, so others see what to fill in.

The values go to private files beside the `.env` files, such as `Shop/.variables.secrets` and `.Local.secrets`. The import also adds these files to the `.gitignore` in the folder with your requests, and keeps the lines that are there.

To see or change them, open Variables and choose the one that says private, such as "Shop folder, private". A value that you type in the open file wins over the private one.

- **Look before you commit.** Transfuse knows a secret by its place, such as a sign-in, or by its name, such as `api_key`. It can't find one in the middle of a text or in XML. Secrets in example replies stay in the file, and the app tells you which requests have one.
- **Typed later:** for a token that you type yourself, see [Keep a typed token private](#keep-a-typed-token-private).
- **Requests you imported before** stay as they are, until you click Keep it private in them.
- **A request that you move to another collection** can't use the private values of the old one. Copy them to the new one.
- **A folder inside that is a git repository of its own** needs its own `.gitignore`. Add `.*.secrets*` and `.sign-in` to it.
- **A teammate who clones the repository** doesn't get the values. Under Variables, the app names the ones that are missing. Click Fill it in privately and type them there.

## Import from Bruno

1. In Transfuse, click Import and open your collection's folder.
2. Pick `opencollection.yml`. In an older collection, pick `bruno.json`. A single YAML file exported from Bruno works too.

Folders, inherited headers and sign-ins, variables and environments come across. That includes Digest, NTLM, AWS and OAuth 2.0. Secrets don't, because Bruno keeps them outside the collection. Passwords and tokens that were typed into the collection go to [private files](#passwords-and-tokens-in-an-import).

Forms with files come across, and you choose each file again under Body.

Scripts, tests, gRPC, WebSocket and other kinds of sign-in are left out. The app lists what it skipped. It doesn't change your Bruno files.

## Import from OpenAPI

1. Click Import.
2. Pick the `.yaml` or `.json` file that describes the API. OpenAPI 3.0, 3.1 and Swagger 2.0 work.
3. Open Variables for the new folder. Check `baseUrl`, and fill in the values that the app lists, such as `bearerToken`.

The API becomes a folder, with a folder in it for each tag and a request for each operation.

- Parameters in the path become `{{names}}`. The query parameters and headers that the API needs are on. The others are there too, but switched off.
- The body is the example in the file. Without one, the app makes one from the schema.
- The reply for when it goes well becomes the example of the request, for a [mock server](#mock-server).
- Bearer, Basic, Digest, API key and OAuth 2.0 sign-ins are set up without their secrets. For other kinds, get a token yourself and put it in `bearerToken`.
- If the API has more than one server, the first is used. The others are in the folder's variables as lines that start with `#`.

The app reads only the file you pick. If a part is in another file or on the web, the app leaves it out and lists it. Put everything in one file first, with a tool such as `redocly bundle`.

### Update from a newer file

When the API changes, import its new file. If the folder is there already, the app shows what is different before it writes anything:

- **Add:** requests that are new in the API.
- **Change:** requests with new, changed or dropped parameters, headers, body fields or addresses. Each one says what is different.
- **Remove:** requests that the API no longer has. This is off until you tick it.

Click Update to do what is ticked. To keep both versions, click Import as new folder.

- **Your changes stay:** values, parameters you switched on or off, scripts, checks, rules, examples and your own fields in a JSON body. You can also rename and move requests. The app finds them by method and path.
- **If you and the API changed the same thing,** yours stays and the app lists it.
- **Requests you deleted** don't come back. What you leave unticked is offered again next time.
- **Variables:** new names are added. A value only changes if it is still the one from the last file. This is also how `baseUrl` moves to a new server.
- **A JSON body with `{{names}}` outside quotes** can't be compared field by field, so it stays as it is, and the app lists it if the API changed it.
- **Folders from before this version** only get what is missing, because the app can't tell your changes from the API's. From the next update on, it can.

An update can't be undone, so commit the folder or [save a backup](#back-up-and-restore) first if you want a way back.

The file `.openapi` in the folder has what the last import made, without your changes. The app needs it to see what you changed. Share it with git, so an update works the same for everyone.

## Use it from AI tools

Transfuse is also an MCP server. Claude Code, Cursor and other AI tools can list, read, send and save requests with it, and run whole folders. Open the app once first, so your system lets it run.

For Claude Code on a Mac, with the app in Applications:

```
claude mcp add transfuse -- /Applications/Transfuse.app/Contents/MacOS/transfuse mcp
```

For other tools, add this to their MCP settings. On Windows and Linux, use the path of `Transfuse.exe` or `transfuse`.

```json
{
  "mcpServers": {
    "transfuse": {
      "command": "/Applications/Transfuse.app/Contents/MacOS/transfuse",
      "args": ["mcp"]
    }
  }
}
```

- **Checking an API:** ask for it in your own words, such as "I changed the users API. Run the Shop folder in Transfuse and tell me what broke." The AI tool sends the whole folder, reads the start of each reply and judges it. A long run is split into parts.
- **Environments:** requests are sent with the environment you chose in the window. The AI tool sees its name and can't switch it.
- **Your sign-ins:** the AI tool can send a saved request with its sign-in, but Transfuse hides the values of headers and address parts that look like tokens or passwords. It doesn't hide secrets in a body, or ones the server repeats in its reply. The AI tool can't save a request that uses a variable whose name looks like a token or password.
- **Cookies:** requests from the AI tool never use the cookies that Transfuse keeps, and don't add any. The values of `Cookie` and `Set-Cookie` headers are hidden.
- **Values from replies:** a rule that you added, such as saving a token, also works when the AI tool sends that request. The value stays until the AI tool closes Transfuse. Your [checks](#check-a-reply) and the [scripts](#scripts) you turned on work too, and the AI tool sees how they went. The AI tool can't add rules or scripts, or save a request that uses such a value.
- **Requests can change data.** A saved `DELETE` really deletes, also in a run of a folder. Let your AI tool ask you before it sends.
- **gRPC:** the AI tool can send your saved [gRPC](#grpc) calls, also in a run of a folder, and make new ones. It can ask a server for its methods and messages if the server lists them. If it doesn't, save a request with its `.proto` file first, because the AI tool can't choose a file itself. A stream is stopped after 30 seconds or about 100 KB, and the AI tool gets what came until then.
- **Uploads:** the AI tool can send a saved request that has a file you chose. It can't add a file itself.
- **Files:** the AI tool could still open `~/Transfuse` itself if you let it read your files.
- **OAuth 2.0:** the AI tool can send a saved request that you have signed in to. If it needs your browser, it is told to ask you. It can't add an OAuth 2.0 sign-in itself.
- Requests that an AI tool saves show up in the window the next time you open the app. It never replaces a saved request.

## Updates

Once a day, the app asks `transfuseapp.com` if there is a new version. If there is, a button at the bottom of the list says so. Nothing is installed by itself.

What the button does depends on how you installed the app:

- **Mac, Windows with the installer (`-setup.exe`), and the Linux AppImage:** it says Update to, and the version. Click it. The app gets the new version from GitHub, closes, and opens again as the new version in the same place.
- **Linux, with the `.deb` or the `.rpm`:** it copies a command. Paste it in a terminal. It asks for your password, because the app is installed for everyone on the computer.
- **Windows with the `.zip` or the `.msi`, and Linux with the `.tar.gz`, the `.flatpak` or the `.snap`:** it opens the download page. To change from the `.zip` to the installer, choose the folder of the old app while installing. Otherwise you have two apps.
- **A Mac app that you opened from the disk image:** it opens the download page. Drag Transfuse to Applications, and open it from there.

Your requests stay in every case, and what you are typing is kept, as when you close the app.

Before the app installs anything, it checks that the new version comes from us:

1. Each release has a list of its files, `transfuse-update.txt`, with a signature. The app has the public key for it, and ignores a list that someone changed or that is about another version.
2. The SHA-256 of the downloaded file has to be the one in the list.
3. On a Mac, the new app also has to be signed with our Apple certificate.

If anything is wrong, or there is no network, the old app stays as it is. The button then opens the download page.

About the check:

- **What it sends:** the version of the app, the system (`mac`, `windows` or `linux`), whether this is its first check of the day, the week or the last four weeks, and how many requests were sent since the last check. It never says what the requests were or where they went. There is no number or name that stands for you or your computer.
- **What we keep:** how many checks came in each day, and the total of the requests. That tells us how much Transfuse is used. We don't store your internet address.
- **Only the updates:** open Settings, click App and turn off "Share anonymous usage statistics". The app then only asks for the newest version. It leaves out everything in the list above, and the check isn't counted.
- **Turning it off:** turn off "Look for updates automatically" there. Then nothing is sent. The app explains the check the first time it opens, with a link to these settings, and doesn't check before you have had a chance to turn it off.
- **Checking yourself:** open Settings and click Check now. This works with the daily check off too. It only asks for the newest version, says nothing about your app, and isn't counted.
- **AI tools:** the MCP server never checks.

The code of both sides is in [src/update.blood](../src/update.blood) and [updates/worker.js](../updates/worker.js). What installs a new version is in [src/install.blood](../src/install.blood).

## Good to know

- **No tracking.** The app goes online only for requests that you or your AI tools send, for the sign-ins you set up, for [git](#share-requests-with-git) if your folder is in a repository, for a daily [update check](#updates) that you can turn off, and for a new version when you click Update. The daily check reports how many requests were sent, and nothing about them. You can turn off that report by itself.
- Files in `~/Transfuse` are plain text. A token in a header or an environment is stored as you typed it, and so are the [private values](#passwords-and-tokens-in-an-import) of an import, [cookies](#cookies), the password of a [proxy](#proxy) and the passphrase of a [client certificate](#client-certificates).
- An address without `http://` or `https://` uses `https`, or `http` for this Mac.
- A body without a `Content-Type` header is sent as JSON if it starts with `{` or `[`, and as plain text otherwise.
- Redirects are followed for GET, HEAD and POST, unless you [turn that off](#certificates-and-redirects-of-one-request). Other methods show the redirect, and so do hosts with a client certificate.
- Copy as curl leaves out the cookies and the proxy.
- A reply can be up to 256 MB. Text can be in UTF-8 or in the encoding that the server names, such as `windows-1256`. Replies that aren't text are only shown as [bytes](#look-at-a-reply-in-another-way). To open one in another app, click Save beside Copy and choose where to keep it. Save writes exactly what the server sent, also for JSON that the window lays out.
- A request body that you type can be up to 9 MB. Files can be larger.
- It has no sync of its own. Use [git](#share-requests-with-git) to work on the same requests as a team, or [share them as a file](#share-requests).

## How it is made

The app's own code is Blood. It relies on these things that are not:

- The system sends the requests, with libcurl on Mac and Linux ([src/line.c](../src/line.c)) and WinHTTP on Windows ([src/line_win.c](../src/line_win.c)). Blood's own TLS is early and unaudited, so it isn't used. The `curl` program sends what WinHTTP can't, such as requests with a proxy, a client certificate, a file or a Digest sign-in, and all requests if Linux has no libcurl. The address, headers and body go to it through a pipe, so they don't show in the list of running programs.
- For WebSockets and gRPC, Blood packs and unpacks the messages, and the system carries them over the encrypted connection. [src/pipe.h](../src/pipe.h) has the part that is the same everywhere. Beside it, there is a file for each system: [src/pipe_mac.m](../src/pipe_mac.m), [src/pipe_win.c](../src/pipe_win.c) and [src/pipe_linux.c](../src/pipe_linux.c).
- [QuickJS](https://bellard.org/quickjs/) runs the scripts, in a small program of its own beside the app. [engine/main.c](../engine/main.c) starts it without files and network, and [engine/pm.js](../engine/pm.js) has the `pm` commands.
- Blood's `ui` package draws the window. Its lowest layer is Objective-C on the Mac and C on Windows and Linux. [src/window_mac.m](../src/window_mac.m) adds the Settings menu and the double-click on a Mac, sees when the system goes light or dark, and makes shortcuts work with every keyboard layout. [src/field_mouse.blood](../src/field_mouse.blood) selects text in fields with the mouse.

## Build and test

You need Blood 0.0.30 and a Clang newer than Apple's version 16 ([anomalyco/blood#1926](https://github.com/anomalyco/blood/issues/1926)). Put it in `.toolchain/` or set `BLOOD_CC`.

For an app as small as the released one, run [tools/toolchain.sh](../tools/toolchain.sh) on a Mac with Apple silicon. It downloads 1.5 GB and puts LLVM's Clang and linker in `.toolchain/`. The build then also needs `python3`, for [tools/pack-shaders.py](../tools/pack-shaders.py). Without that linker the app works the same and is about 0.4 MB larger. The app for Intel Macs can't be built without it, because `tools/pack-shaders.py` also works around a bug that hides all text on those Macs ([anomalyco/blood#13371](https://github.com/anomalyco/blood/issues/13371)).

On Windows and Linux, the released app also has changes to how Blood's `ui` package draws text, so Persian, Arabic, Hebrew and other languages look right. They are in [tools/text](../tools/text). On Linux, the changes in [tools/drop](../tools/drop) let you drop a file on the window, and give the window a title bar on GNOME. [tools/patch-text.py](../tools/patch-text.py) puts them all in. See [platforms.yml](../.github/workflows/platforms.yml) for the whole build.

```sh
tools/bundle.sh   # makes build/Transfuse.app. "tools/bundle.sh intel" makes build/intel/Transfuse.app
blood test
```

The live tests send real requests to a small server:

```sh
python3 tests/server.py &
sh tools/engine.sh build/transfuse-scripts   # the program that runs scripts
python3 tests/scripts.py build/transfuse-scripts
TRANSFUSE_LIVE=1 blood test
python3 tests/cli.py build/Transfuse.app/Contents/MacOS/transfuse   # the command line, also needs the gRPC servers below
python3 tests/mcp.py build/Transfuse.app/Contents/MacOS/transfuse   # AI tools, also needs the gRPC servers below
```

The gRPC tests need Go for their servers:

```sh
sh tests/grpc/run.sh &
TRANSFUSE_GRPC="$PWD/tests/grpc" blood test
```

The app is built without the source lines that a crash would name, because they take 0.2 MB. For a build that names them, take `--strip-blame` out of `tools/bundle.sh`.

To build for Windows and Linux, run the Platforms workflow on GitHub and download its files. It also makes the installers, with `tools/setup.nsi`, `tools/setup.wxs`, `tools/pack-linux.sh` and `tools/pack-stores.sh`. For Linux, `tools/wgpu.sh` builds the graphics library with only what the app uses.

### Send a change

Nobody can push to `main` directly. Every change goes through a pull request:

1. Make a branch and push it, or push to your own fork.
2. Open a pull request to `main`. The [Checks workflow](../.github/workflows/checks.yml) then builds and tests the app on Linux, Windows and Macs, which takes about ten minutes. A change to only the docs skips this.
3. When Checks passed is green, the pull request can be merged.

## Make a release

1. Change the version in `package.blood`, `src/mcp.blood`, `src/net.blood`, `src/update.blood` and `tools/bundle.sh`. In `src/update_tests.blood`, use the version after it.
2. In `CHANGELOG.md`, start each new entry with the version, such as `**0.24.0:**`.
3. Open a [pull request](#send-a-change) with this, and merge it when its checks have passed. Run the Release workflow by hand first if you want to look at the result before anybody else can. Then tag the merged `main`: `git switch main && git pull && git tag v0.24.0 && git push origin v0.24.0`.
4. Wait for the [Release workflow](../.github/workflows/release.yml). It stops if a version is wrong, or if a test fails on Linux, Windows or a Mac. It also signs both Mac apps, has Apple check them, and tests the signed apps. When every job has passed, it publishes the release, and the app offers the update to everybody.
5. The same workflow then tries the new package for Chocolatey on Windows and sends it. Chocolatey checks each version before people get it. If this part fails, the release stays published, and you can choose Re-run failed jobs.

Nothing is published if a job before that fails. If it failed by chance, choose Re-run failed jobs. To try the workflow without publishing, run it by hand on GitHub, from `main`. The certificate for signing ends on 31 January 2028, so make a new one before that. The text about the downloads is in [tools/release.md](../tools/release.md).
