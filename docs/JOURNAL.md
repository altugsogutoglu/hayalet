# Journal

Append-only log of every productive session. Newest at top. Never edit historical entries; write new ADRs in `decisions/` to supersede past decisions.

---

## 2026-12-08 - Session 1: Scaffold and project docs initialized

**Topic:** First working scaffold (one window, one libghostty terminal surface) and the standard documentation structure (JOURNAL, STATE, BACKLOG, decisions/, plans/).

**Built:**
- Ghostty as a shallow submodule in `vendor/ghostty`, pinned at `c459db3` (2026-12-07), not modified.
- `scripts/build-ghostty.sh`: builds `GhosttyKit.xcframework` plus terminfo and shell integration.
- Swift app (XcodeGen, `project.yml`): `GhosttyRuntime`, `TerminalView`, window controller, app delegate, main menu.
- Logo drafts by Codex in `design/logo/` (4 concepts, mono marks, wordmark, preview.html). Drafts, none chosen.
- docs/JOURNAL.md (this file), docs/STATE.md, docs/BACKLOG.md, docs/decisions/ (with README), docs/plans/.

**Decided:**
- Embed libghostty in an own Swift app instead of hard-forking Ghostty. Core stays untouched, upstream updates are a submodule bump.
- Borrow code only from Ghostty (MIT). cmux is GPL-3.0-or-later: read for ideas, never copy.
- Name: hayalet (Turkish for "ghost"). License: MIT. Project is meant to be open source.
- Use ADRs (Architecture Decision Records) numbered 0001+ in decisions/ for any reversible decision. Format: `NNNN-slug.md` with Status / Date / Context / Decision / Consequences.
- BACKLOG.md captures consciously deferred items. Every entry must state WHY deferred and WHEN/HOW it gets picked up.
- JOURNAL is append-only; new sessions go at the TOP.

**Verified:**
- App builds, launches, renders a live shell, window title follows the shell.
- Not verified: typing, mouse, copy/paste, IME.

**Next:**
- Test keyboard, mouse, clipboard and IME by hand.
- Write the first ADRs (embed vs fork, license).
- Decide the first AI feature slice (what makes this better than cmux).
