# MemeHelp

A desktop app for people who want to help the [6529](https://6529.io) community with code. It answers a few questions about 6529's public projects, without you having to learn your way around GitHub:

- **How is my help going?** Each change you proposed says whose turn it is, yours or the project's, how far it has come, and what has to happen next. The button opens the exact reply or failed check. When a change is merged, the app celebrates it.
- **Where can I help?** The open issues of each repository, with the ones nobody has a pull request for on top, and a chart of all repositories by how much help they need.
- **What is there, and what is alive?** Every public repository of [6529-Collections](https://github.com/6529-Collections), when it was last updated, and how busy its last 12 weeks were. Pin the ones you care about and archive the ones you don't. Both are only in this app, and an archived one can be brought back.

![MemeHelp's opening view: the repositories of 6529 as stars in six groups, with lines to the ones the person has contributed to](docs/screenshot.png)

*The picture shows made-up changes and dates.*

| View | What it shows |
|---|---|
| Galaxy | Every repository as a star. The brighter, the more recently it was updated. Lines lead to where your changes are |
| My work | Your changes, and the issues of one repository |
| Repositories | The list, with pins and the archive |
| Sizes | All repositories as rectangles as big as their code. Click one to see its folders, and a folder to go in |
| Charts | Where help is needed, your changes in motion, your year, and how fast each repository answers |
| How it fits | A diagram of the whole system, with what is planned or not live yet. It is written by hand in `src/system.blood`, so it can fall behind |

MemeHelp is unofficial. It is not affiliated with or endorsed by 6529.

## What it does with your data

The app asks for your GitHub username once, the first time you open it. It doesn't ask for a password, and it only reads what is already public. It talks to `api.github.com` and nothing else. Your username, your pins and your archive are saved on your Mac, in `~/Library/Application Support/MemeHelp/`. So is what the app last showed and what it learned about the repositories. It opens with that at once, and still has it when GitHub doesn't answer.

It never downloads a repository. Sizes come from GitHub's list of the files, so they are file sizes, not lines.

If the [GitHub command line tool](https://cli.github.com) is on your Mac and signed in, the app uses that sign-in to ask GitHub, because GitHub then answers 5,000 questions an hour. It stays in memory, is never saved, and goes to `api.github.com` only. Everything works without it too.

Without an account GitHub answers 60 questions an hour. One look takes about 4, plus 4 for each of your 6 newest open pull requests. The app looks again every 30 minutes, or when you press Refresh. By itself it asks about a pull request where nothing happened only every two hours; Refresh always asks. With the questions left over it learns the sizes, the activity and the waiting times, about 3 questions for each repository, the pinned ones first. **So without the sign-in, it takes a few hours until every chart is full.** It always leaves some questions for you.

## How it decides

- **Your turn:** a conflict, a failed check, a draft, or a person who wrote after your last change. Messages from bots don't count.
- **Waiting on them:** everything else, including checks that a maintainer has to allow before they run.
- **Someone is already on it:** an open pull request names the issue, or it is assigned. A pull request can name an issue without solving it, so open it to be sure.
- **Code or not:** the Sizes view leaves out pictures, data, generated and copied-in files, going by their names. *Include all files* shows them.
- **How fast they answer:** the middle one of the recent waits, for someone else's first word and for the merge. GitHub only tells about recent activity, so a quiet repository may show nothing.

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
| `src/side.blood` | What to learn about the repositories with the questions left over |
| `src/sizes.blood` | Which files count as code, and the rectangles |
| `src/system.blood` | The parts of 6529 and what connects them |
| `src/screen.blood` | The screen, and the My work view |
| `src/views.blood` | The other views |
| `src/light.blood` | Everything made of light |
| `src/name.blood` | The name as points, made by `tools/name.py` |
| `src/kit.blood` | Colors, text and buttons |
| `src/main.blood` | The window, the files on disk and the browser |
| `native/bridge.m` | HTTPS through macOS, because Blood's own has not been audited, and the GitHub sign-in |
