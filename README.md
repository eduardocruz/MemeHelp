# MemeHelp

A desktop app for people who want to help the [6529](https://6529.io) community with code. It answers two questions about a project, without you having to learn your way around GitHub:

- **How is my help going?** Each change you proposed says whose turn it is, yours or the project's, how far it has come, and what has to happen next. The button opens the exact reply or failed check. When a change is merged, the app celebrates it.
- **Where can I help?** The open issues, with the ones nobody has a pull request for on top.

![MemeHelp showing two changes, one of which needs an answer, and the open issues](docs/screenshot.png)

*The picture shows made-up changes and issues.*

For now it follows one project, [6529-validator](https://github.com/6529-Collections/6529-validator). More will come.

MemeHelp is unofficial. It is not affiliated with or endorsed by 6529.

## What it does with your data

The app asks for your GitHub username once, the first time you open it. There is no password, and the app only reads what is already public. It talks to `api.github.com` and nothing else. Your username and the numbers of your merged pull requests, so that each is celebrated only once, are saved on your Mac, in `~/Library/Application Support/MemeHelp/settings.json`.

Without an account GitHub answers 60 questions an hour. One look takes 2, plus 4 for each pull request you have open. The app looks again every 30 minutes, or when you press Refresh.

## How it decides

- **Your turn:** a conflict, a failed check, a draft, or a person who wrote after your last change. Messages from bots don't count.
- **Waiting on them:** everything else, including checks that a maintainer has to allow before they run.
- **Someone is already on it:** an open pull request names the issue, or it is assigned. A pull request can name an issue without solving it, so open it to be sure.

## The lights

Everything on screen is drawn by Blood's own `ui` package. The lights are small triangles that add to what is behind them.

They move fast only when something happens: the app opens, or a change is merged. After that they drift, and 20 seconds after you last touched the app, or when another app is in front, they slow down and stop. With *Reduce motion* on in the Mac's accessibility settings, nothing moves. The app is always dark, because light doesn't show on white.

## Status

This is an early version, and there is nothing to download yet. It runs on Macs with Apple silicon and macOS 14.4 or later. Everything specific to macOS is in `native/bridge.m` and the build scripts, so other systems are possible later.

## Build it

MemeHelp is written in [Blood](https://blood-lang.org), a language that is still in pre-alpha and changes between releases, so the version is fixed at **0.0.26**. You also need LLVM 23 and the macOS 15.2 SDK. `build.sh` says where it looks for each; set `BLOOD` and `BLOOD_CC` if yours are elsewhere.

    ./bundle.sh && open build/MemeHelp.app
    ./build.sh test                                    # the rules, the order of questions and the timing
    tests/picture.sh turn 6 picture.png                # draws the app without a window, on a Mac or on Linux
    tests/window.sh <your GitHub username> <folder>    # uses the real window and saves pictures

| File | What is in it |
|---|---|
| `src/github.blood` | The rules: whose turn it is, and which issues are taken |
| `src/app.blood` | What to ask GitHub, in which order, and where the animation is |
| `src/screen.blood` | The screen |
| `src/light.blood` | Everything made of light |
| `src/name.blood` | The name as points, made by `tools/name.py` |
| `src/kit.blood` | Colors, text and buttons |
| `src/main.blood` | The window, the settings file and the browser |
| `native/bridge.m` | HTTPS through macOS, because Blood's own has not been audited |
