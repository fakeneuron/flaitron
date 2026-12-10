# flaitron — PLAN.md

## Vision

A lightweight, versioned, project-agnostic tasknote system for solo
AI-assisted coding. One source of truth, consumed via git submodule by every
project under `~/code/`. Replaces the disjointed per-project workflow files
those projects had each grown on their own.

See [SPEC.md](../SPEC.md) for the canonical workflow contract.

## High

(none)

## Medium

- [ ] **CORE-EPIC-948** [heavy]🧠 | cursor-support-status — Remove Cursor support from flaitron. Support Claude Code, Codex CLI, and Grok Build across installation, updates, documentation, and release verification. Preserve historical release receipts and leave user-owned directories untouched.
  - [x] **CORE-948.1** [frontier]💎 | cursor-support-status discovery — Completed 2026-12-08.
  - [x] **CORE-948.2** [moderate]🧩 [unattended] | remove-cursor-selection — Completed 2026-12-10.
  - [ ] **CORE-948.3** [heavy]🧠 | remove-cursor-bundle — Remove the Cursor bundle and its remaining installer mappings together. Align shipped snippets, guides, templates, release dogfood, and drift checks with the three supported agents. Preserve historical receipts. Verify snippet parity and installer anchors and account for residual platform references.
  - [ ] **CORE-948.N** [heavy]🧠 | cursor-support-status audit — Verify the three supported agents across installation, updater wiring, release dogfood, and documentation. Check that current tooling neither provisions nor requires Cursor, and complete the cumulative doc-drift sweep.
- [ ] **CORE-949** [moderate]🧩 | cursor-legacy-followups — Correct the Cursor installer, updater, and Grok-only claims [[CORE-948.2]] left in README.md, docs/MIGRATION.md, docs/PLATFORMS.md, grok/AGENTS-snippet.md and cursor/AGENTS-snippet.md unless [[CORE-948.3]] absorbs them. Decide whether legacy `~/.cursor/skills` stays read-only probed for Grok shadowing. Details: `.flaitron/tasknote/archive/core/CORE-948.2.md`.

## Low

- [ ] **CORE-933** [light]🔧 | epic-audit-drift-line-restore-read — Blocked by decay-window depth: once 5 `.N` audit tasknotes archive after window-start `f2887f37` (CORE-927), check whether any missed cumulative doc-drift the Phase 4 sweep did not catch; if one did, restore the Acceptance line in `claude/skills/ft-close-epic/SKILL.md` and un-window `SPEC/epic.md`; otherwise close the window.
- [ ] **FE-157** [moderate]🧩 | viz-typescript-7 — Retry TypeScript 7 when typescript-eslint supports it, resolve any compiler migration errors, and run the full visualizer gate.

## Future Opportunities

(none)

## Completed

- [x] **CORE-947** [moderate]🧩 | release v8.7.0 — Completed 2026-12-08.
- [x] **FE-166** [light]🔧 | banner-live-region — Completed 2026-12-07. De-scoped: screen reader announcements not needed.
- [x] **FE-168** [moderate]🧩 | review-findings-leftovers — Completed 2026-12-07.
- [x] **FE-161** [light]🔧 | shared-control-classes — Completed 2026-12-07.
- [x] **FE-162** [moderate]🧩 | retry-project-list — Completed 2026-12-07.
- [x] **FE-167** [light] | phase-dots-leftovers — Completed 2026-12-07.
- [x] **FE-165** [light] | status-names-leftovers — Completed 2026-12-07.
- [x] **FE-164** [light] | scroll-after-epic-expand — Completed 2026-12-07.
- [x] **FE-163** [moderate]🧩 | viz-suite-load-flake — Completed 2026-12-07.
- [x] **FE-159** [light]🔧 | chip-accessible-names — Completed 2026-12-07.
- [x] **FE-158** [moderate]🧩 | board-focus-management — Completed 2026-12-06.
- [x] **FE-160** [light]🔧 [unattended] | time-out-project-list — Completed 2026-12-06.
- [x] **CORE-946** [light]🔧 | leaked-starter-check — Completed 2026-12-06.
- [x] **CORE-945** [heavy] | retire-promoted-starters — Completed 2026-12-06.
- [x] **FE-156** [moderate]🧩 | viz-majors-wave — Completed 2026-11-25.
- [x] **CORE-944** [moderate]🧩 | release v8.6.0 — Completed 2026-11-25.
- [x] **FE-155** [light] | time-out-board-fetches — Completed 2026-11-25.
- [x] **FE-154** [light] | scope-body-read-failures — Completed 2026-11-25.
- [x] **FE-153** [moderate]🧩 | recover-board-loads — Completed 2026-11-25.
- [x] **CORE-943** [moderate]🧩 | verify-installer-index-pin — Completed 2026-11-25.
- [x] **TEST-004** [moderate]🧩 [unattended] | isolate-updater-test-refs — Completed 2026-11-25.
- [x] **CORE-935** [light] | updater-node-guard-order — Completed 2026-11-24.
- [x] **CORE-941** [light] | paste-fence-opener-forms — Completed 2026-11-24.
- [x] **CORE-942** [light] | updater-roster-whitespace — Completed 2026-11-24.
- [x] **CORE-940** [light] | reconciled-pin-source-rule — Completed 2026-11-24.
- [x] **CORE-939** [light] | ft-update-fence-close-prose — Completed 2026-11-24.
- [x] **CORE-EPIC-920** [heavy]🧠 | near-cap-trims-2 — Completed 2026-11-24.
  - [x] **CORE-920.2** [heavy]🧠 | headroom-spec-modules — Completed 2026-11-24.
  - [x] **CORE-920.3** [heavy]🧠 | headroom-runner-bodies — Completed 2026-11-24.
  - [x] **CORE-920.4** [heavy]🧠 | headroom-release-skill — Completed 2026-11-24.
  - [x] **CORE-920.N** [heavy]🧠 | near-cap-trims-2 audit — Completed 2026-11-24.
- [x] **CORE-EPIC-919** [moderate]🧩 | derived-figures — Completed 2026-11-24.
  - [x] **CORE-919.2** [light]🔧 [unattended] | overlay-figures-to-commands — Completed 2026-11-24.
  - [x] **CORE-919.3** [heavy]🧠 | reconciled-pin-guard — Completed 2026-11-24.
  - [x] **CORE-919.4** [light]🔧 | overlay-markdown-counts — Completed 2026-11-24.
  - [x] **CORE-919.N** [moderate]🧩 | derived-figures audit — Completed 2026-11-24.
- [x] **CORE-938** [light] | paste-block-heading-anchor — Completed 2026-11-24.
- [x] **CORE-937** [light] | paste-block-opener-strict — Completed 2026-11-24.
- [x] **CORE-930** [light] | paste-block-fence-crlf — Completed 2026-11-24.
- [x] **CORE-934** [light] | fixed-drift-labels — Completed 2026-11-24.
- [x] **CORE-925** [light]🔧 | just-wire — Completed 2026-11-24.
- [x] **CORE-929** [light]🔧 | roster-pin-check-docs — Completed 2026-11-24.
- [x] **CORE-928** [light]🔧 | conventions-check-roster — Added `plan_placeholder` to the "no source rule nor catalogue entry" list in `docs/CONVENTIONS.md` and made it seven; no tasknote. Completed 2026-11-24.
- [x] **CORE-936** [light] | roster-covers-modules — Completed 2026-11-24.
- [x] **CORE-932** [light] | check-updater-modules — Completed 2026-11-24.
