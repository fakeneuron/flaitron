# flaitron — PLAN.md

## Vision

A lightweight, versioned, project-agnostic tasknote system for solo
AI-assisted coding. One source of truth, consumed via git submodule by every
project under `~/code/`. Replaces the disjointed per-project workflow files
those projects had each grown on their own.

See [SPEC.md](../SPEC.md) for the canonical workflow contract.

## High

- [ ] **CORE-EPIC-949** [heavy]🧠 | gate-loop-hygiene — Lint the drift gate itself and bring the full local check loop under two minutes. Discovery supplied by audit-repo 2026-12-11. Surfaced by audit-repo 2026-12-11 (Theme: The guards now cost more to maintain than anything else)
  - [x] **CORE-949.2** [light]🔧 | shellcheck-drift-checks — Completed 2026-12-11.
  - [x] **CORE-949.3** [heavy]🧠 | updater-suite-wall-time — Completed 2026-12-11.
  - [ ] **CORE-949.4** [light]🔧 | shellcheck-pin-binding — Add a `shellcheck_pin` drift check, modeled on `coverage_pin`, that fails when `SHELLCHECK_VERSION` or `SHELLCHECK_SHA256` differ between `.github/workflows/ci.yml` and `install-test.yml`; seed a self-test case and name it in `docs/CONVENTIONS.md`. Surfaced by the [[CORE-949.N]] audit.
  - [x] **CORE-949.N** [moderate]🧩 | gate-loop-hygiene audit — Completed 2026-12-11.

## Medium

- [ ] **CORE-EPIC-950** [heavy]🧠 | budget-ledger-diet — Cut the release-time budget ledger to its current rationale and clear the live NEAR CAP. Discovery supplied by audit-repo 2026-12-11. Surfaced by audit-repo 2026-12-11 (Theme: Release-time docs carry their own history inline)
  - [x] **CORE-950.2** [moderate]🧩 [unattended] | open-epic-headroom — Completed 2026-12-11.
  - [ ] **CORE-950.3** [heavy]🧠 | context-budget-why-cells — Reduce `docs/CONTEXT-BUDGET.md` "Why this number" cells and the cap-history table to current rationale plus a `git log -p` pointer; `wc -c` ≤ 30,000, with all drift checks still passing.
  - [ ] **CORE-950.N** [moderate]🧩 | budget-ledger-diet audit

## Low

- [ ] **CORE-933** [light]🔧 | epic-audit-drift-line-restore-read — Blocked by decay-window depth: once 5 `.N` audit tasknotes archive after window-start `f2887f37` (CORE-927), check whether any missed cumulative doc-drift the Phase 4 sweep did not catch; if one did, restore the Acceptance line in `claude/skills/ft-close-epic/SKILL.md` and un-window `SPEC/epic.md`; otherwise close the window.
- [ ] **FE-157** [moderate]🧩 | viz-typescript-7 — Retry TypeScript 7 when typescript-eslint supports it, resolve any compiler migration errors, and run the full visualizer gate.
- [ ] **CORE-952** [moderate]🧩 | open-epic-fanout-m-shift — In `claude/skills/ft-open-epic/fan-out.md`, handle M crossing 1 between Step 5 and Step 7: when M grew past 1, inject the `## 🌳 Fan-out` placeholder before filling it; when M fell to 1, remove the empty placeholder Step 8 forbids. Surfaced by the [[CORE-950.2]] review.
- [ ] **CORE-951** [moderate]🧩 | audit-repo-audited-head — `/ft-audit-repo` hands back only the filing commit, so an adopter that keeps a register of audits cannot record which commit the audit actually read; a 2026-12-11 multi-repo audit found adopter runs it could not stamp for that reason. Record the audited HEAD SHA in the skill's closing summary and in any register row it proposes.

## Future Opportunities

(none)

## Completed

- [x] **CORE-EPIC-948** [heavy]🧠 | cursor-support-status — Completed 2026-12-10.
  - [x] **CORE-948.1** [frontier]💎 | cursor-support-status discovery — Completed 2026-12-08.
  - [x] **CORE-948.2** [moderate]🧩 [unattended] | remove-cursor-selection — Completed 2026-12-10.
  - [x] **CORE-948.3** [heavy]🧠 | remove-cursor-bundle — Completed 2026-12-10.
  - [x] **CORE-948.N** [heavy]🧠 | cursor-support-status audit — Completed 2026-12-10.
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
