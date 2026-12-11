---
title: adopt-guide-section-order
status: completed
tags: [docs, migration]
created: 2026-12-11
due:
related-tasks: [CORE-045, CORE-851]
touches:
  - docs/MIGRATION.md
---

# CORE-956 | adopt-guide-section-order

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[CORE-045]] · [[CORE-851]]

## 🎯 Goal

Make `docs/MIGRATION.md`'s migration paths walk §3.1's collision checklist before Section 1, and fix four smaller slips (§3.7 re-paste, §3.8 `_legacy_task` typo, unnamed global backup root, undated archive-size figures).

## ✅ Acceptance

- [x] No "Section 1 first" instruction remains; §2/§3 intros and the line-8 overview put §3.1 (and §3.2 where it frees a path) ahead of Section 1 — `! grep -n 'Section 1 first' docs/MIGRATION.md`
- [x] §3.7 confirms the §1.3 block instead of pasting it again — `grep -n '### 3.7' -A2 docs/MIGRATION.md` + `judgment` (wording read)
- [x] §3.8 names `_legacy-task`, matching §3.1 — `! grep -n '_legacy_task' docs/MIGRATION.md`
- [x] §1.0 names `~/.local/state/flaitron/backup/` beside `.flaitron/backup/` — `grep -q 'local/state/flaitron/backup' docs/MIGRATION.md`
- [x] §1.1's archive-size figures refreshed and dated against a named tag — `grep -n 'measured at v8.7.0' docs/MIGRATION.md`
- [x] Drift checks pass — `bash tools/drift-checks.sh`

## 🧩 Subtasks

- [x] Reword `:8`, `:334`-`:338`, `:359` and §3.1's intro so §3.1 (+ §3.2 where it frees a path) runs before Section 1
- [x] Reword §3.7 to confirm/verify the §1.3 block already pasted in Section 1
- [x] Fix §3.8's `_legacy_task` → `_legacy-task`
- [x] Name `~/.local/state/flaitron/backup/` at `:16`
- [x] Refresh `:70` figures from v8.7.0 measurements and date-stamp them
- [x] Run drift checks

## 🔗 Related

- [[CORE-045]] — authored §3.1 pre-flight + §3.8 post-cleanup (origin of `_legacy_task` spelling)
- [[CORE-851]] — one-line installer; backup roots

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** All five slips still present at HEAD (`f13a8d77`); single-file doc edit.

- [x] Read relevant source files — `docs/MIGRATION.md` §1.0, §1.1, §2 intro, §3 intro–§3.2, §3.7–§3.8; `install.sh` backup roots (`:229` project → `.flaitron/backup`, `:346` global ft-adopt → `$HOME/.local/state/flaitron/backup`)

- [x] **Best Practices Review** — N/A: prose-only doc edit, no code or module boundary.

- [x] **Archive skim** — area `core` confirmed in README table. Hits: CORE-045 (wrote §3.1/§3.8, the `_legacy_task` spelling and §2's "walk §3.1 before any `git mv`" cross-ref), CORE-851 (installer `.flaitron/backup/`). Nothing contradicts the fix.

- [x] **Drift check** — line citations match HEAD (`:8`, `:16`, `:70`, `:334`, `:359`, `:369`-`:370`, §3.7 `:462`, §3.8 `:469`). Measured v8.7.0 tag tree: 1,691 files / 20.77 MiB total; `.flaitron/` 1,412 files / 17.51 MiB; rest 3.25 MiB. Doc says ~17 MB / ~1,300 files / 20.7 → 3.2 MB — file count stale.

- [x] No clarifications needed (--fast). Assumptions: keep §3.1 where it sits (moving the whole section would churn anchors); change the run-order instructions instead. Refresh figures to the v8.7.0 tag and stamp them with it (tag-relative, not a calendar date).

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared

**Discovery Notes:**

- `[unattended]` row marker → `--fast` implied; attended run.
- Model `[moderate]`, active Opus 5.5 (over-tier) → satisfied.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended an existing pattern or justified a new shape

- [x] **Minimal refactor gate** — refactored only for Acceptance or touched-path coherence; deferred unrelated cleanup

- [x] Implemented the minimal solution

- [x] Updated/added tests — N/A: prose-only doc edit

**Implementation Notes:**

- Pattern: kept §3.1 in place and changed run-order instructions (`:8`, §2 intro, §3 intro, §3.1 intro) instead of moving sections — no anchor churn.
- §3.7 renamed "Confirm the `AGENTS.md` paste-block"; §2.2–2.6's step summary updated to match.
- `_legacy_task` → `_legacy-task`; `~/.local/state/flaitron/backup/` named in §1.0 (source: `install.sh:346`).
- §1.1 figures refreshed from `git ls-tree -r -l v8.7.0`: `.flaitron/` 1,412 files / 17.51 MiB; tree 20.77 → 3.25 MiB; stamped "measured at v8.7.0".
- Review follow-ups (Phase 3 blockers, fixed here): run order now §3.1 **and §3.2** before Section 1, because `/ft-adopt` Step 0 stops on root `PLAN.md`/`plan.json`/`WORKFLOW.md`; §3.1's `/ft-task` collision item now says `/ft-adopt` stops on `.claude/commands/ft-task.md` and gives its `git mv … _legacy-task.md`; §3.1 intro says where to keep decisions + hit list before `.flaitron/PLAN.md` exists.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted checks — `bash tools/drift-checks.sh` (no code changed)

- [x] Lint/type-check — N/A: markdown only; drift checks cover final-newline/budgets

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Visual confirmation — N/A: docs-only, no rendered surface

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

Receipt (after review fixes):
- `! grep -n 'Section 1 first' docs/MIGRATION.md` → 0
- `grep -n '### 3.7' -A2 docs/MIGRATION.md` → 0; judgment: §3.7 now confirms, does not re-paste
- `! grep -n '_legacy_task' docs/MIGRATION.md` → 0
- `grep -q 'local/state/flaitron/backup' docs/MIGRATION.md` → 0
- `grep -n 'measured at v8.7.0' docs/MIGRATION.md` → 0 (1 hit)
- `bash tools/drift-checks.sh` → 0

External review: `/code-review medium docs/MIGRATION.md` (this task's uncommitted diff only). 3 findings, all blockers, all fixed in Phase 2: (1) a root legacy `PLAN.md`/`plan.json`/`WORKFLOW.md` still trips `/ft-adopt` Step 0 when §3.2 runs after Section 1 → §3.2 moved ahead of Section 1; (2) `.claude/commands/ft-task.md` stops `/ft-adopt` and had no backup command → item reworded + `git mv` added; (3) §3.1 records into a tasknote that can't exist yet → intro names where to keep it. Re-verified with the receipt above.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — anything the always-loaded layer (AGENTS.md / README §AI-referenced docs) should carry? `N/A` or the line

**Final Summary:**

Doc-drift sweep: `docs/MIGRATION.md` is the deliverable; no other AI-referenced doc cites the changed text (grep for `§3.7`, `Section 1 first`, `_legacy_task`, old size figures). `touches:` matches `git diff --name-only` (plus workflow files). Learnings: N/A.

MIGRATION.md's migration paths now run §3.1's collision check and §3.2's legacy freeze before Section 1. That clears the collisions with §1.2/§1.5 and the root files `/ft-adopt` stops on. Also: §3.7 confirms the block instead of pasting it again, the backup name is spelled `_legacy-task` (command and skill), the global backup root is named, and the archive-size figures are refreshed and stamped with v8.7.0.

**Archived:** 2026-12-11
