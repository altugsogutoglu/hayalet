#!/bin/sh
# Builds GhosttyKit.xcframework and the runtime resources (terminfo, shell integration) from the submodule.
# Needs: the Zig version from vendor/ghostty/build.zig.zon, Xcode, and the Metal Toolchain
# (xcodebuild -downloadComponent MetalToolchain).
set -e
cd "$(dirname "$0")/../vendor/ghostty"
zig build \
  -Demit-macos-app=false \
  -Demit-xcframework=true \
  -Dxcframework-target=native \
  -Doptimize="${GHOSTTY_OPTIMIZE:-ReleaseFast}"
