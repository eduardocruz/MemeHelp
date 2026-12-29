#!/bin/sh
# Blood needs LLVM 23's clang here (Apple Clang 16 can't link its output) and the macOS 15 SDK;
# the result still runs on macOS 14.4, the oldest Blood can build for.
cd "$(dirname "$0")" || exit 1
# Shared by every Blood project. The version is fixed because Blood breaks compatibility between releases.
B="${BLOOD:-$HOME/.blood/toolchains/v0.0.26/blood}"
export BLOOD_CC="${BLOOD_CC:-$HOME/.local/llvm-23/bin/clang}"
export SDKROOT=/Library/Developer/CommandLineTools/SDKs/MacOSX15.2.sdk
export MACOSX_DEPLOYMENT_TARGET=14.4
# Without a named target Blood ignores the line above and builds for macOS 15.
[ "$1" = build ] && set -- "$@" --target macos-arm64
exec "$B" "$@"
