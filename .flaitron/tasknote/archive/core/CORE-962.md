---
title: installer-backup-symlink
status: completed
tags: [installer, security]
created: 2026-12-11
due:
related-tasks: [CORE-851]
touches:
  - install.sh
  - tools/install.test.sh
---

# CORE-962 | installer-backup-symlink

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[CORE-851]]

## 🎯 Goal

`install.sh` refuses, before anything changes, when `.flaitron`, `.flaitron/backup`, or any per-agent backup dir below it is a symlink, so a repo-tracked link cannot steer `backup()`'s `mkdir -p` + `mv` outside the project.

## ✅ Acceptance

- [x] A symlink at any component of `.flaitron/backup/<agent skill dir>` (`.flaitron`, `.flaitron/backup`, `.flaitron/backup/.claude`, `.flaitron/backup/.claude/skills`, and the codex/grok equivalents) is refused before `install_submodule` runs — `grep -n 'check_backup_root' install.sh` shows the call beside `check_skill_root`, ahead of `install_submodule`
- [x] `tools/install.test.sh` carries refusal cases (symlinked `.flaitron/backup` — the audit repro — plus `.flaitron` and a per-agent `.flaitron/backup/.claude`), each asserting nonzero exit, the refusal message, an unchanged project snapshot, and an empty link target — `sh tools/install.test.sh install.sh` → ALL PASS
- [x] Both files are shellcheck-clean — `shellcheck -s sh install.sh tools/install.test.sh` → exit 0
- [x] The supply-chain and installer-anchor drift checks still pass — `bash tools/drift-checks.sh supply_chain installer_anchors` → exit 0

## 🧩 Subtasks

- [x] Add `check_backup_root` (walks each component of a relative path, dies on the first symlink) beside `check_skill_root`
- [x] Call it per agent in `main` next to `check_skill_root`, on `.flaitron/backup/$(agent_dir "$a")`
- [x] Add the refusal cases to `tools/install.test.sh` §4
- [x] Run shellcheck, the e2e test, and the two drift checks

## 🔗 Related

- [[CORE-851]] — predecessor: shipped `install.sh`, `check_skill_root`, and the `.flaitron/backup/` backup root

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** `backup()` runs `mkdir -p "${dest%/*}"` then `mv` with `dest=.flaitron/backup/<link>.bak.<stamp>`; nothing checks the `.flaitron/backup/...` chain. `check_skill_root` guards only the skill dir and its parent. The gap is live on current `main`.

- [x] Read relevant source files — `install.sh` (whole), `tools/install.test.sh` (whole)

- [x] **Best Practices Review** — The new guard mirrors `check_skill_root`'s shape (die with a "refusing:" message) and its call site, so all pre-change refusals stay in one block in `main`. A component walk (rather than checking two fixed paths) covers every level `mkdir -p` would traverse, for every agent dir, with no restated path list.

- [x] **Archive skim** — area `core` confirmed against the README table. `CORE-851` (the installer's origin) is the only hit on `check_skill_root` / backup: it set the backup roots (`.flaitron/backup/<path>.bak.<ts>` project, `~/.local/state/flaitron/backup/` home) and the "refuse symlinked skill roots" rule; its review added the symlinked-`.flaitron/core` refusal. Nothing contradicts extending the refusal to the backup chain.

- [x] **Drift check** — PLAN line matches code: `backup()` at `install.sh` ~158, `check_skill_root` ~150, call site in `main` after `detect_agents`, before `install_submodule`. No SPEC module states installer refusals; no doc enumerates them (`grep` of README / MIGRATION / CONVENTIONS).

- [x] No clarifications needed. Assumptions: (1) scope is the project-side backup root only — the home-side `~/.local/state/flaitron/backup` is not repo-tracked, so out of this finding; (2) the leaf `.bak.<stamp>` name is fresh per second and not guarded; (3) the check sits beside `check_skill_root` (after the network resolve, before any write) — "before anything changes" holds since everything before `install_submodule` is read-only.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared

**Discovery Notes:**

- Backup path for a project link: `backup "$link" .flaitron/backup "$link"` → `.flaitron/backup/.claude/skills/ft-task.bak.<stamp>`. The levels `mkdir -p` traverses: `.flaitron`, `.flaitron/backup`, `.flaitron/backup/.claude`, `.flaitron/backup/.claude/skills`. Any one as a symlink redirects the `mv`.
- Test cost: each refusal case still makes the version/tag network calls (the guard needs `AGENTS`), like the existing §4 symlinked-skill-root case.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended `check_skill_root`'s shape: a `check_*` refusal helper that `die`s with `refusing: …`, called in the same per-agent loop in `main`

- [x] **Minimal refactor gate** — no refactor; the one-line `for` loop in `main` became a two-call block to hold the new call

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior

**Implementation Notes:**

- `install.sh`: `check_backup_root` walks each component of `.flaitron/backup/<agent dir>` and dies on the first symlink. It runs per agent beside `check_skill_root`, after the read-only resolve and before `install_submodule` (the first write). The `for` body ends in an `if`, so the function returns 0 under `set -e` when nothing is linked.
- `tools/install.test.sh` §4: one loop over three planted, committed links (`.flaitron/backup` — the audit repro, `.flaitron`, `.flaitron/backup/.claude`), each with a real local `.claude/skills/ft-task` that a backup would move. Each asserts nonzero exit, the named refusal, an unchanged snapshot, and an empty link target.
- Red check: the same suite run against the pre-change `install.sh` fails all three cases' "nothing written outside" assertions. The old installer even refused the `.flaitron` case only after writing through the link.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code

- [x] Ran lint/type-check on changed code

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs

- [x] **External review** — `/code-review medium` over `install.sh` + `tools/install.test.sh` (this task's uncommitted diff only); two notes, both fixed (below)

- [x] (frontend) N/A — shell installer, no UI

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

Receipt:

- `grep -n 'check_backup_root' install.sh` → 0 (definition, plus the call in `main`'s per-agent loop beside `check_skill_root`, ahead of `install_submodule`)
- `sh tools/install.test.sh install.sh` → 0, `ALL PASS (sh)`. Also `… bash --posix` → `ALL PASS (bash --posix)` (CI's second shell) and `… dash` → `ALL PASS (dash)` (pre-review-fix run)
- Red check: `sh tools/install.test.sh <pre-change install.sh>` → 1. All 3 new cases fail "nothing written outside"
- `shellcheck -s sh install.sh tools/install.test.sh` → 0
- `bash tools/drift-checks.sh supply_chain installer_anchors` → 0

External review (`/code-review medium`), two notes, both fixed:

1. **note**: the guard covered the directories above the backup but not the leaf. A committed `ft-task.bak.<stamp>` link would make `mv` move the skill into its target. Fixed: `backup()` refuses when `$dest` exists or is a link. There is no e2e case for it, because the stamp is per-second and a deterministic plant isn't possible. It is a one-line guard.
2. **note**: the component walk split on unquoted `tr` output, which is glob- and IFS-sensitive. Fixed: it now walks by parameter expansion (`${rest%%/*}`). Unit-checked on a path with a space (`.flaitron/backup/.my agent/skills` → refused).

After the fixes, the suite reran: sh and bash --posix → ALL PASS. Shellcheck and drift checks → 0.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — no change: no AI-referenced doc enumerates the installer's refusals (README / MIGRATION / CONVENTIONS grep in Discovery); the installer header's environment list is untouched

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — N/A

**Final Summary:**

Changed: `install.sh` gained `check_backup_root`, which refuses a symlink at any level of `.flaitron/backup/<agent dir>`. It runs per agent before the first write. `backup()` now also refuses an existing or linked `$dest`. `tools/install.test.sh` §4 gained three planted-link refusal cases. Each asserts the exit code, the message, an unchanged snapshot and an empty outside target. Verification: e2e passes under sh and bash --posix (and dash before the review fixes), and the suite is red against the pre-change installer. Shellcheck and the two installer drift checks are clean. No refactor, no doc change. `touches:` reconciliation: `git diff --name-only` = `install.sh`, `tools/install.test.sh` (declared), plus `.flaitron/PLAN.md` and this note (workflow). Maintainability: one small helper in the existing `check_*` style. The refusal block in `main` stays the single place that pre-checks write paths.

**Archived:** 2026-12-11
