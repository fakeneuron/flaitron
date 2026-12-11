---
title: next-move-skip-blocked
status: completed
tags: [spec, post-closure]
created: 2026-12-11
due:
related-tasks: [FE-157]
touches:
  - SPEC/post-closure.md
  - SPEC/cue-vocabulary.md
---

# CORE-963 | next-move-skip-blocked

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[FE-157]]

## 🎯 Goal

Make `SPEC/post-closure.md` step 2's candidate check drop a row whose `.flaitron/tasknote/<ID>.md` is `status: blocked` with `park-reason: dependency`, so an externally blocked task stops surfacing as a next move, and fire the 📭 PLAN-exhausted form when only such rows remain. (Re-scoped in Phase 3 from every `status: blocked` row — see Testing Notes.)

## ✅ Acceptance

- [x] Step 2's candidate check drops a row whose active tasknote is `status: blocked` with `park-reason: dependency`; other parks stay candidates — `grep -q 'park-reason: dependency' SPEC/post-closure.md`
- [x] The PLAN-exhausted form fires when every surviving open row is dependency-parked, and its 📭 line names the parked IDs — `grep -q '(parked: ' SPEC/post-closure.md`
- [x] `SPEC/cue-vocabulary.md` §📭 describes the parked suffix — `grep -q 'parked' SPEC/cue-vocabulary.md`
- [x] Drift checks and context budgets pass — `bash tools/drift-checks.sh`

## 🧩 Subtasks

- [x] Edit `SPEC/post-closure.md` step 2: dependency-park drop in the candidate check; PLAN-exhausted trigger and parked suffix
- [x] Edit `SPEC/cue-vocabulary.md` 📭 paragraph to match
- [x] Run `bash tools/drift-checks.sh`

## 🔗 Related

- [[FE-157]] — the park that surfaced this (still suggested as a next move after it was parked)

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** FE-157 is parked (`status: blocked`) yet is a `- [ ]` row in an open section, so step 2's only filter (unchecked + open section) still names it as a next move. The gap is live today.

- [x] Read relevant source files — `SPEC/post-closure.md` step 2, `SPEC/cue-vocabulary.md` §📭, `SPEC/blocked.md` (PLAN-line vs tasknote signals), `claude/skills/ft-close-epic/SKILL.md`:196, `docs/DOGFOOD.md` Step 3, `docs/CONTEXT-BUDGET.md` post-closure row

- [x] **Best Practices Review** — N/A: contract-prose edit, no code or module boundary

- [x] **Archive skim** — `grep -l post-closure.md archive/core/*.md`: recent hits CORE-945/954 touch step 3's cue shape and starter retirement, not the candidate filter. Last post-closure edits: CORE-920.2 (headroom), 7fe2c277 (ft-close-epic `.N` ID). Nothing conflicts.

- [x] **Drift check** — step 2's filter at HEAD is exactly the PLAN line's claim (unchecked + open section only). `ft-close-epic` defers to step 2 "as written", so it inherits the change with no edit. `docs/DOGFOOD.md` Step 3's exhausted fallback is a different (Phase-1 pick) context — out of scope. The PLAN-line `Blocked by [[ID]]` signal is not in scope (the row names the tasknote status only).

- [x] Asked clarifying questions — operator chose "Name them": when parked rows are dropped, 📭 carries a `(parked: <IDs>)` suffix; the open menu adds no line.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared

**Discovery Notes:**

`post-closure.md` is 8,911 B against a 10,000 B cap; the edit adds a few hundred bytes. Discovery surfaced no significant deviation → skip 🛠️.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended step 2's existing per-candidate verification sentence with one more condition; 📭 suffix extends the existing terminal line rather than adding a new cue

- [x] **Minimal refactor gate** — no refactor

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — N/A: contract prose, no executable surface; drift checks cover it

**Implementation Notes:**

`SPEC/post-closure.md` step 2: the candidate check also drops a row whose active tasknote is `status: blocked` with `park-reason: dependency`, and names every other park as a candidate resumed by `/ft-task <ID>`. The PLAN-exhausted trigger counts dependency-parked rows as exhausted, and the 📭 line gains a `(parked: <IDs>)` suffix when any were dropped. `SPEC/cue-vocabulary.md` §📭 mirrors it. `ft-close-epic` runs step 2 "as written", so it needs no edit.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — `bash tools/drift-checks.sh` (the markdown suite)

- [x] Ran lint/type-check on changed code — N/A: markdown only

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Asked the user for visual confirmation (`👁️ **CONFIRM**` on its own line)

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

(frontend) 👁️: N/A, no UI.

Receipt:
- `grep -q 'park-reason: dependency' SPEC/post-closure.md` → 0
- `grep -q '(parked: ' SPEC/post-closure.md` → 0
- `grep -q 'parked' SPEC/cue-vocabulary.md` → 0
- `bash tools/drift-checks.sh` → 0 (every pair ok; `post-closure.md` 9,338 / 10,000 B)

External review (`/code-review medium`, uncommitted diff only): two **important** findings, both valid. (1) Dropping *every* `status: blocked` row hid parks that wait on the operator: per `SPEC/blocked.md` §"Park reason", `drift` / `input-needed` / `interrupted` / `visual-confirm` / `prerequisite` / `destructive` / `model-mismatch` / `out-of-scope` all need an operator resume, and the first-pass rationale said the opposite. (2) Because of that, 📭 could strand those parks behind a file-new-work offer. Returned to Phase 2. The operator chose "dependency only" (AskUserQuestion), which fixes both: only `park-reason: dependency` drops, a blocked note with no reason stays a candidate, and the 📭 suffix names only dependency parks. The re-scope stays inside this task (it narrows its own rule), so no downstream scan was needed.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — no change: no AI-referenced doc restates step 2's candidate filter. `claude/skills/ft-close-epic/SKILL.md`:196 defers to step 2 as written, and `docs/DOGFOOD.md` Step 3's exhausted fallback is a Phase-1 pick, not this filter

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — N/A

**Final Summary:**

Changed `SPEC/post-closure.md` (+1 clause in step 2's check, widened 📭 trigger and suffix) and `SPEC/cue-vocabulary.md` (§📭 mirror). Verification: drift checks green. `touches:` matches `git diff --name-only` exactly. No refactors. Maintainability: a dependency park (FE-157 today) no longer comes up as a next move, and operator-clearable parks still do.

**Archived:** 2026-12-11
