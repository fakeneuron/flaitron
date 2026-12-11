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

- [ ] **CORE-953** [moderate]🧩 | module-load-claims — Reconcile SPEC module "Loaded by" claims with what runners load: `SPEC/loop.md`:3/144 names a `loop: true` resume trigger no runner reads (pick the doc fix "resume with `--loop`" or micro's note-shape rule in `/ft-task` Step 2); `claude/skills/ft-task/SKILL.md`:26 lists `versioning.md` as a lazy module no step Reads while `SPEC/versioning.md`:3 says `/ft-task` loads it; `SPEC/model.md`:3/134 omits `/ft-open-epic` Step 4.5's blocking `.1` gate. Surfaced by audit-docs 2026-12-11 (Findings #3, #12, Medium/Low).
- [ ] **CORE-954** [moderate]🧩 | release-recipe-restatements — Bring `/ft-release`'s restated cut lists up to the current recipe: drop "doc-currency shifts" from its `description:` and replace both CORE-048 canonical-template pointers with the inline Acceptance block plus the latest release tasknote's Subtasks; extend `step-5-dogfood-sop.md`:39's residue allow-list with `docs/VERSION-HISTORY.md` entries and the `docs/CONTEXT-BUDGET.md` "Measured … at" stamp and drop its unreachable archive case; name all five version-pin paths at `docs/DOGFOOD.md`:146; use the pending row's glyph, not a fixed 🧠, in the Step 2.5 re-entry cue. Surfaced by audit-docs 2026-12-11 (Findings #4, #15, #18, Medium/Medium/Low).
- [ ] **CORE-956** [moderate]🧩 [unattended] | adopt-guide-section-order — In `docs/MIGRATION.md`, walk §3.1's pre-flight collision checklist (and §3.2 where it frees a path) before Section 1 rather than after (`:8`, `:334`, `:359` say "Section 1 first" while `:369`-`:370` guard §1.2/§1.5 collisions); reword §3.7 to confirm the §1.3 block, not paste it again; fix §3.8's `_legacy_task` to §3.1's `_legacy-task`; name `~/.local/state/flaitron/backup/` beside `.flaitron/backup/` at `:16`; refresh or date-stamp `:70`'s archive-size figures. Surfaced by audit-docs 2026-12-11 (Findings #7, #13, Medium/Low).

## Low

- [ ] **CORE-955** [light]🔧 [unattended] | pin-restatement-wording — Reconcile "nothing restates the pin" (`SPEC/versioning.md`:19-20, `claude/AGENTS-snippet.md`:26) with the `Pinned to:` line `/ft-update` Step 3.5, the fleet updater, and `SPEC/scope-boundaries.md` say a bump rewrites: no flaitron-seeded file restates it, and a legacy `Pinned to:` line moves with the bump when present; make `claude/AGENTS-snippet.md`:104's mention conditional. Surfaced by audit-docs 2026-12-11 (Finding #8, Medium).
- [ ] **CORE-957** [light]🔧 [unattended] | ft-audit-fork-shape — `claude/skills/ft-audit/SKILL.md`:14 prescribes only the full-directory fork while `scaffold-bootstrap.md`, the Codex wrapper and `docs/MIGRATION.md` §1.2.1 recommend the thin overlay; reword it to prefer the overlay (`templates/audit-overlay-template.md`) and keep the full copy for pass-body edits. Surfaced by audit-docs 2026-12-11 (Finding #16, Medium).
- [ ] **CORE-958** [light]🔧 | cue-inventory-drift — Add 🚧 and 📭 to `SPEC/gates.md`:87's non-command cue list and ⛔ (skill/pin-mismatch stop) to `SPEC/cue-vocabulary.md`:76's non-cue residual; rewrite `SPEC/cue-vocabulary.md`:108-110's reason for keeping `/ft-close-epic` out of the 🎯 purpose blurb to the real one (only `/ft-open-epic`'s new-epic form still runs in-session), keeping the scope unchanged. Surfaced by audit-docs 2026-12-11 (Finding #17, Medium).
- [ ] **CORE-959** [light]🔧 [unattended] | ft-task-sop-reverify — Re-check `SPEC/procedures/ft-task.md` against its watched surfaces since 2026-11-07 (tier-1 3af2d8dd, resynced by CORE-918.4, and c610ca1f, whose aliases the SOP already lists; five `SPEC.md` commits) and bump `last-verified:` so cuts stop re-listing resolved candidates. Surfaced by audit-docs 2026-12-11 (Finding #14, Low).

- [ ] **FE-157** [moderate]🧩 | viz-typescript-7 — Retry TypeScript 7 when typescript-eslint supports it, resolve any compiler migration errors, and run the full visualizer gate.

## Future Opportunities

(none)

## Completed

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
