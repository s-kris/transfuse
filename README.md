# Transfuse

A 2.41 MB API client for Mac, Windows and Linux. It imports your Postman and Bruno collections and OpenAPI files, and needs no account. Written in [Blood](https://blood-lang.org).

[Website](https://transfuseapp.com) · [Docs](https://transfuseapp.com/docs/) · [Changelog](CHANGELOG.md)

> **Transfuse is new.** Version 0.1.0 came out in December 2026, and it's built with Blood, a language that is still in early development. Expect some bugs, and keep a backup of requests you can't lose. Your requests are sent by your system's own `curl`, and WebSockets and encrypted gRPC calls use other parts of your system for the connection. Blood's own encryption isn't used.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/window-dark.webp">
  <img src="docs/window-light.webp" alt="Transfuse with saved requests on the left, the open request in the middle and its reply on the right">
</picture>

[Watch the 21-second film](docs/film.mp4)

## Compared with other apps

| | **Transfuse** | Postman | Bruno | Yaak |
|---|:---:|:---:|:---:|:---:|
| App size | **2.41 MB** | 502 MB | 566 MB | 207 MB |
| Memory when idle | **about 52 MB** | about 400 MB | about 450 MB | about 250 MB |
| Price | **Free forever** | Free for one person | Free, paid plans | Paid at work |
| Open source | ✅ | ❌ | ✅ | ✅ |
| Save collections without an account | ✅ | ❌ | ✅ | ✅ |
| gRPC, GraphQL, WebSocket | ✅ | ✅ | ✅ | ✅ |
| Checks on replies | ✅ | ✅ | ✅ | ❌ |
| Mock servers | ✅ | ✅ | ✅ | ❌ |
| Runs from CSV or JSON | ✅ | ✅ | Paid | ❌ |
| Scripts | ✅ | ✅ | ✅ | ❌ |

Sizes and memory are from a Mac. Memory is with each app on its first screen, and a larger Transfuse window uses more. See [the full table](https://transfuseapp.com/compare/#feature-by-feature), [how we measured](https://transfuseapp.com/compare/#sizes) and [the numbers for Windows and Linux](docs/guide.md#size-and-memory).

## Download

On a Mac or Linux, run this in the Terminal:

```sh
curl -fsSL https://transfuseapp.com/install.sh | sh
```

On Windows, run this in PowerShell:

```powershell
irm https://transfuseapp.com/install.ps1 | iex
```

Run it again to update. Or get the app from [the website](https://transfuseapp.com/download/), which also says how to install and remove it, or from [Releases](https://github.com/s-kris/transfuse/releases).

- **Mac:** Apple silicon, macOS 15 or later. Intel Macs with macOS 15 or later are in beta.
- **Windows (beta):** Windows 10 or 11, x64.
- **Linux (beta):** x64, on Ubuntu 24.04, Debian 13 or newer, or another system with glibc 2.38 or newer.

The Mac app is signed, and Apple has checked it for malware. The Windows app isn't signed, so Windows stops a downloaded copy the first time. The PowerShell command normally skips this. Otherwise, choose More info, then Run anyway.

## What it does

- **Requests:** sends [queries, forms and files](https://transfuseapp.com/docs/requests/), [GraphQL](https://transfuseapp.com/docs/graphql/), [gRPC](https://transfuseapp.com/docs/grpc/) and [WebSockets](https://transfuseapp.com/docs/websockets/), and shows [event streams](https://transfuseapp.com/docs/event-streams/) live.
- **Replies:** lays out JSON, collapses or filters out the parts you don't need, finds text in long replies, and shows where the time went.
- **Import:** brings in [Postman](https://transfuseapp.com/docs/import-postman/) and [Bruno](https://transfuseapp.com/docs/import-bruno/) collections, [OpenAPI and Swagger files](https://transfuseapp.com/docs/import-openapi/) and [curl commands](https://transfuseapp.com/docs/curl/). Copies requests as curl, JavaScript or Python.
- **Your files:** keeps each request as a `.http` file in `~/Transfuse`, or in [another folder](https://transfuseapp.com/docs/settings/#use-another-folder). [Pulls and pushes them with git](docs/guide.md#share-requests-with-git), and lets you choose when two people changed the same request. It can also [share a request or a folder as one file](https://transfuseapp.com/docs/share-requests/), which Postman can open too.
- **Sign-ins:** [bearer token, Basic, Digest, NTLM, AWS signature and OAuth 2.0](https://transfuseapp.com/docs/sign-ins/), for one request or a whole folder, with [environments](https://transfuseapp.com/docs/environments/) for local and production.
- **Tests:** [checks](https://transfuseapp.com/docs/checks/) replies without scripts, runs Postman-style [scripts](docs/guide.md#scripts) before and after a request, [uses values from one reply](https://transfuseapp.com/docs/values/) in the next request, and [runs whole folders](https://transfuseapp.com/docs/folders/) or requests in your own order, also with a CSV or JSON file.
- **Command line:** [`transfuse run`](https://transfuseapp.com/docs/command-line/) works in a terminal, CI or cron.
- **Mock server:** [answers in place of your API](https://transfuseapp.com/docs/mock-server/) with example replies.
- **AI tools:** Claude Code, Cursor and others can [send your saved requests](https://transfuseapp.com/docs/ai-tools/) through MCP.
- **Network:** [cookies, a proxy and client certificates](https://transfuseapp.com/docs/settings/#cookies).

It has no sync of its own. [The limits](https://transfuseapp.com/docs/limits/) are in the docs too.

The docs describe the newest release. [docs/guide.md](docs/guide.md) has the same text for the code you are looking at.

## Privacy

There is no account and no tracking. The app goes online only for requests that you or your AI tools send, for the sign-ins you set up, for [git](docs/guide.md#share-requests-with-git) if your folder is in a repository, and for a daily [update check](https://transfuseapp.com/docs/updates/) that you can turn off. The check reports how many requests were sent, and nothing about them. You can turn off that report by itself.

Your requests are plain text files, and so are the tokens and passwords you type into them.

## Build it yourself

The app's own code is Blood. [How it is made](docs/guide.md#how-it-is-made) lists the parts that are not, and [Build and test](docs/guide.md#build-and-test) has the steps.

## License

Transfuse is open source under the [MIT License](LICENSE.md). Anyone can use, change, share and sell it, including companies of any size. Keep the copyright and license text with any copy.

If you want to send a change, please open an issue first.

## Notices

The downloads contain other people's work, listed in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md). Transfuse isn't connected to Postman or to the makers of Blood. Postman is a trademark of Postman, Inc.
