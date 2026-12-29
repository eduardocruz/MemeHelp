# MemeHelp

A desktop app for people who want to help the [6529](https://6529.io) community with code. It answers two questions about a project, without you having to learn your way around GitHub:

- **How is my help going?** Each change you proposed says whose turn it is, yours or the project's, and what has to happen next.
- **Where can I help?** The open issues, with the ones nobody has a pull request for on top.

![MemeHelp showing one person's pull requests and the open issues](docs/screenshot.png)

For now it follows one project, [6529-validator](https://github.com/6529-Collections/6529-validator). More will come.

MemeHelp is unofficial. It is not affiliated with or endorsed by 6529.

## What it does with your data

The app asks for your GitHub username once, the first time you open it. There is no password, and the app only reads what is already public. It talks to `api.github.com` and nothing else. Your username is saved on your Mac, in `~/Library/Application Support/MemeHelp/settings.json`.

Without an account GitHub answers 60 questions an hour. One look takes 2, plus 4 for each pull request you have open. The app looks again every 30 minutes, or when you press Refresh.

## How it decides

- **Your turn:** a conflict, a failed check, a draft, or a person who wrote after your last change. Messages from bots don't count.
- **Waiting on them:** everything else, including checks that a maintainer has to allow before they run.
- **Someone is already on it:** an open pull request names the issue, or it is assigned. A pull request can name an issue without solving it, so open it to be sure.

## Status

This is an early version, and there is nothing to download yet. It runs on Macs with Apple silicon and macOS 14 or later. Everything specific to macOS is in `native/bridge.m` and the build scripts, so other systems are possible later.

## Build it

MemeHelp is written in [Blood](https://blood-lang.org), a language that is still in pre-alpha and changes between releases, so the version is fixed at **0.0.19**. You also need LLVM 23 and the macOS 15.2 SDK. `build.sh` says where it looks for each; set `BLOOD` and `BLOOD_CC` if yours are elsewhere.

    ./bundle.sh && open build/MemeHelp.app
    ./build.sh test                                    # the rules and the order of questions
    tests/window.sh <your GitHub username> <folder>    # uses the real window and saves pictures

| File | What is in it |
|---|---|
| `src/github.blood` | The rules: whose turn it is, and which issues are taken |
| `src/app.blood` | What to ask GitHub, in which order, and the screen |
| `src/kit.blood` | Colors, text and buttons |
| `src/main.blood` | The window, the settings file and the browser |
| `native/bridge.m` | HTTPS through macOS, because Blood's own has not been audited |
