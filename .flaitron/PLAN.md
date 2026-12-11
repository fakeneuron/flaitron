# flaitron — PLAN.md

## Vision

A lightweight, versioned, project-agnostic tasknote system for solo
AI-assisted coding. One source of truth, consumed via git submodule by every
project under `~/code/`. Replaces the disjointed per-project workflow files
those projects had each grown on their own.

See [SPEC.md](../SPEC.md) for the canonical workflow contract.

## High

- [ ] **CORE-962** [moderate]🧩 | installer-backup-symlink — `install.sh` refuses, before anything changes, a symlinked `.flaitron`, `.flaitron/backup`, or per-agent backup dir below it, so a repo-tracked link cannot steer `backup()`'s `mkdir -p` + `mv` outside the project (reproduced: a planted skill landed in the home skills dir with `FLAITRON_NO_GLOBAL=1`); adds a `tools/install.test.sh` refusal case with an unchanged snapshot. Surfaced by audit-security 2026-12-11 (Finding #1, High)

## Medium

(none)

## Low

- [ ] **FE-157** [moderate]🧩 | viz-typescript-7 — Retry TypeScript 7 when typescript-eslint supports it, resolve any compiler migration errors, and run the full visualizer gate.

## Future Opportunities

(none)

## Completed

- [x] **CORE-961** [light]🔧 | updater-env-latest-tag — update-adopters.mjs exits 2 when `FLAITRON_UPDATE_LATEST` names a semver tag `FLAITRON_REPO` lacks, matching SECURITY.md §"Fleet updater (`tools/`)"; header exit-code line updated; regression test added. Surfaced by audit 2026-12-11 (Finding #1, Low), fixed inline.
- [x] **CORE-958** [light]🔧 | cue-inventory-drift — added 🚧/📭 to gates.md's non-command cue list and ⛔ to cue-vocabulary.md's non-cue residual, and corrected the 🎯 blurb's scope reason; no tasknote. Completed 2026-12-11.
- [x] **CORE-959** [light]🔧 [unattended] | ft-task-sop-reverify — Completed 2026-12-11.
- [x] **CORE-957** [light]🔧 | ft-audit-fork-shape — Completed 2026-12-11.
- [x] **CORE-955** [light]🔧 | pin-restatement-wording — Completed 2026-12-11.
- [x] **CORE-956** [moderate]🧩 | adopt-guide-section-order — Completed 2026-12-11.
- [x] **CORE-953** [moderate]🧩 | module-load-claims — Completed 2026-12-11.
- [x] **CORE-954** [moderate]🧩 | release-recipe-restatements — Completed 2026-12-11.
- [x] **CORE-960** [light]🔧 | audit-docs-inline-drift — ft-adopt's default-version `ls-remote` gains `--refs` (no `^{}` pin); ft-release §7.4 stages `docs/CONTEXT-BUDGET.md`; Pair T drops its stale "eight"; PLATFORMS Codex wrapper count 11 → 12; audit overlay `docs:` snippet siblings four → three; AGENT-NEUTRALITY gains a `SPEC/starter.md` row; ft-task preamble's `## Critical` citation points at `SPEC/plan-parser.md`. Surfaced by audit-docs 2026-12-11 (Findings #1, #2, #5, #6, #9, #10, #11, High/High/Low/Medium/Medium/Medium/Medium), fixed inline.
- [x] **CORE-951** [moderate]🧩 | audit-repo-audited-head — Completed 2026-12-11.
- [x] **CORE-952** [moderate]🧩 | open-epic-fanout-m-shift — Completed 2026-12-11.
- [x] **CORE-933** [light]🔧 | epic-audit-drift-line-restore-read — Completed 2026-12-11.
- [x] **CORE-EPIC-950** [heavy]🧠 | budget-ledger-diet — Completed 2026-12-11.
  - [x] **CORE-950.2** [moderate]🧩 [unattended] | open-epic-headroom — Completed 2026-12-11.
  - [x] **CORE-950.3** [heavy]🧠 | context-budget-why-cells — Completed 2026-12-11.
  - [x] **CORE-950.N** [moderate]🧩 | budget-ledger-diet audit — Completed 2026-12-11.
- [x] **CORE-EPIC-949** [heavy]🧠 | gate-loop-hygiene — Completed 2026-12-11.
  - [x] **CORE-949.2** [light]🔧 | shellcheck-drift-checks — Completed 2026-12-11.
  - [x] **CORE-949.3** [heavy]🧠 | updater-suite-wall-time — Completed 2026-12-11.
  - [x] **CORE-949.4** [light]🔧 | shellcheck-pin-binding — Completed 2026-12-11.
  - [x] **CORE-949.N** [moderate]🧩 | gate-loop-hygiene audit — Completed 2026-12-11.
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
