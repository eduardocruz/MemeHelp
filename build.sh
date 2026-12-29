#!/bin/sh
# Blood needs LLVM 23's clang here (Apple Clang 16 can't link its output) and the macOS 15 SDK;
# the result still runs on macOS 14.
cd "$(dirname "$0")" || exit 1
# Shared by every Blood project. The version is fixed because Blood breaks compatibility between releases.
B="${BLOOD:-$HOME/.blood/toolchains/v0.0.19/blood}"
export BLOOD_CC="${BLOOD_CC:-$HOME/.local/llvm-23/bin/clang}"
export SDKROOT=/Library/Developer/CommandLineTools/SDKs/MacOSX15.2.sdk
export MACOSX_DEPLOYMENT_TARGET=14.0
exec "$B" "$@"
