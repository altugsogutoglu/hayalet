# Backlog

Temporary: this file moves to the repo's issue tracker as soon as the project has a remote (re-run /init-project-docs, it offers the move).

Items consciously deferred. Every entry must state WHY deferred and WHEN/HOW it gets picked up. Reviewing this file is step 1 of every new spec brainstorm.

---

## Terminal core

- **Clipboard confirmation dialog**
  - Why deferred: scaffold only needed plain copy/paste. Requests that need confirmation (OSC 52 under a strict policy, unsafe paste) are denied or dropped for now.
  - First identified: 2026-12-08
  - Schema/code readiness: `confirm_read_clipboard_cb` and the `confirm` flag in `writeClipboard` are stubbed in `Sources/GhosttyRuntime.swift`.
  - Status: null. Pick up before the first public release.

- **Non-text clipboard content (images, HTML write)**
  - Why deferred: text covers the scaffold. Agents that paste images need it later.
  - First identified: 2026-12-08
  - Schema/code readiness: `textTypes` map in `GhosttyRuntime.swift` is the single place to extend.
  - Status: null.

- **Remaining libghostty actions (tabs, splits, open URL, mouse shape, bell, notifications)**
  - Why deferred: `GhosttyRuntime.action` handles only set title, new window and quit; everything else returns false.
  - First identified: 2026-12-08
  - Schema/code readiness: one switch in `GhosttyRuntime.action`.
  - Status: null. Pick up with the tabs/splits decision.

## App

- **App icon**
  - Why deferred: logo drafts exist in `design/logo/`, none chosen.
  - First identified: 2026-12-08
  - Schema/code readiness: no asset catalog yet.
  - Status: null. Pick up once a direction is chosen.

- **Signing, hardened runtime, notarization**
  - Why deferred: local ad-hoc builds are enough until there is something to distribute.
  - First identified: 2026-12-08
  - Schema/code readiness: `project.yml` has `CODE_SIGN_IDENTITY: "-"` and hardened runtime off.
  - Status: null. Pick up before the first downloadable build.
