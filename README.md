<p align="center">
  <img src="design/logo/concept-1.png" width="128" height="128" alt="hayalet logo">
</p>

<h1 align="center">hayalet</h1>

<p align="center">
  A macOS terminal for AI coding agents, built on <a href="https://github.com/ghostty-org/ghostty">libghostty</a>.<br>
  <em>Hayalet</em> is Turkish for "ghost".
</p>

## Status

Early scaffold: one window, one terminal surface. Not ready for daily use.

## Build

You need Xcode with the Metal Toolchain, [XcodeGen](https://github.com/yonaskolb/XcodeGen),
and the Zig version named in `vendor/ghostty/build.zig.zon`.

```sh
git clone --recurse-submodules https://github.com/altugsogutoglu/hayalet.git
cd hayalet
scripts/build-ghostty.sh
xcodegen generate
xcodebuild -scheme Hayalet -configuration Debug -derivedDataPath build build
open build/Build/Products/Debug/hayalet.app
```

hayalet reads your existing Ghostty config (`~/.config/ghostty/config`).

## How it works

Ghostty lives in `vendor/ghostty` as a pinned submodule and is never modified.
Its core is built as `GhosttyKit.xcframework`; the Swift app in `Sources/` is a
thin shell around it.

## License

[MIT](LICENSE). Ghostty is MIT licensed by Mitchell Hashimoto and the Ghostty contributors.
