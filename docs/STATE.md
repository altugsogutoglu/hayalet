# Project State

**Last updated:** 2026-12-08 by /init-project-docs
**Phase:** 0 - Foundation
**Branch:** main (no commits yet, no remote)

## Active Work

- Scaffold: one window with one libghostty terminal surface. Renders and runs a shell; input paths untested.

## Done in Phase 0

- Project docs structure initialized.
- Ghostty submodule pinned at `c459db3`, `GhosttyKit.xcframework` builds with Zig 0.17.1 + Metal Toolchain.
- Swift app shell builds and launches (XcodeGen, macOS 14+, bundle id `nl.medita.hayalet`).

## Next Up

- Hand-test keyboard, mouse, clipboard, IME.
- First commit and public GitHub repo.
- Pick a logo direction and wire an app icon.
- Define the first AI feature slice.

## Open Questions

- What is the product angle versus cmux (layout, agent panes, notifications, something else)?
- Tabs and splits: build own, or adapt Ghostty's `macos/` split tree?
- Own config file, or keep reading `~/.config/ghostty/config`?
- Distribution: Developer ID signing + notarization, Homebrew cask?

## Recent Decisions

See `docs/decisions/` for ADRs.
