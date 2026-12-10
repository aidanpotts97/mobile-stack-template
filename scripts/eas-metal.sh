#!/usr/bin/env bash
# Xcode 26+ images may ship without the Metal toolchain; Exact's Apple host
# compiles shaders.
set -euo pipefail
if ! xcrun -sdk iphoneos metal -v >/dev/null 2>&1; then
  xcodebuild -downloadComponent MetalToolchain
fi
xcrun -sdk iphoneos metal -v 2>&1 | head -1
