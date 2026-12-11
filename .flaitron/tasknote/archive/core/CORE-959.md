---
title: ft-task-sop-reverify
status: completed
tags: []
created: 2026-12-11
due:
related-tasks: []
# Optional planning keys — omit when absent (SPEC.md §Tasknote frontmatter).
# Omitted means undeclared, not "touches nothing" / "safe with everyone".
touches:
  - SPEC/procedures/ft-task.md
# blocked-by:
#   - TASK-ID
# parallel-safe-with:
#   - TASK-ID
# supersedes:
#   - TASK-ID
---

# CORE-959 | ft-task-sop-reverify

[← PLAN.md](../PLAN.md) · ✅ Completed

## 🎯 Goal

Re-check `SPEC/procedures/ft-task.md` against its watched surfaces (`source:` + `restates:`) for commits since 2026-11-07 and bump `last-verified:` so release cuts stop re-listing resolved candidates.

## ✅ Acceptance

- [x] Every tier-1 candidate (`source:` commits since 2026-11-07) and the `SPEC.md` tier-2 diff is adjudicated in Discovery Notes — `judgment` (a read-through; no command decides "the SOP still matches")
- [x] `last-verified:` reads `v8.7.0 · 2026-12-11` — `grep -q '^last-verified: v8.7.0 · 2026-12-11$' SPEC/procedures/ft-task.md`
- [x] Drift checks stay green — `bash tools/drift-checks.sh`

## 🧩 Subtasks

- [x] Adjudicate each candidate against the SOP
- [x] Bump `last-verified:` (only if no drift found; else fix the SOP first)
- [x] Run drift checks

## 🔗 Related

- [[CORE-918.4]] — resynced the SOP's closure `(none)` clause (a tier-1 candidate this run cleared)

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** the stamp is 2026-11-07 / v8.3.0 and the cut-time check still lists candidates already resolved; nothing in the plan has moved.

- [x] Read relevant source files — broad or unknown read set: consider a **probe** (`templates/subagent-probe-template.md`)

- [x] **Best Practices Review** — code or module-boundary work: responsibilities, dependency direction, abstractions, duplication (otherwise `N/A` with reason)

- [x] **Archive skim** — grep `.flaitron/tasknote/archive/<area>/` for the paths in scope and follow Related / `supersedes` / ⚠️ pointers; more than ~3 hits → hand the reading to a **probe**; re-check `<area>` against the README table before logging "no prior tasknotes"

- [x] **Drift check** — cited paths, lines, and hypotheses match current code, **and** the plan matches its `PLAN.md` line and the SPEC (read both, don't recall them); flag any drift before re-interpreting the task

- [x] Asked clarifying questions OR logged "No clarifications needed" with explicit assumptions

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

- Read: `SPEC/procedures/README.md` (stamp semantics: date-anchored, `<version> · <date>`, bumped only on a re-check), the SOP in full, the five tier-1 diffs and the whole `SPEC.md` diff since the stamp.
- Best Practices: N/A (one-line frontmatter edit). Archive skim: `CORE-924/944/947/953` and `CORE-EPIC-342` cite the SOP; the SOP's own history is 6e26a700 (CORE-915), ba252b22 (CORE-918.4), 73dfc108 (CORE-920.3), all after the stamp but none re-stamped it.
- Drift check: PLAN line says "five `SPEC.md` commits" — confirmed (CORE-892 v8.4.0, CORE-912 v8.5.0, 3af2d8dd, CORE-944 v8.6.0, CORE-947 v8.7.0).
- Clarifications: No clarifications needed (--fast). Assumption: the new stamp is the live release `v8.7.0` and today's date, per the README's `<version> · <YYYY-MM-DD>` form.
- Tier-1 adjudication (`source:` = `claude/skills/ft-task/ templates/tasknote-template.md`):
  - `f13a8d77` CORE-953 — SKILL.md drops `versioning.md` from the lazy-module list. SOP never names `versioning.md` → no drift.
  - `b34a61d3` audit tickets — preamble.md `[!critical]` citation `task-line-segments.md` → `plan-parser.md`. SOP cites SPEC §"Task-line format" for `[!critical]` and `task-line-segments.md` §"Segment table" only for the `[unattended]` marker (file and heading exist) → no drift.
  - `3af2d8dd` CORE-918.2 — template Closed line gains the `(none)` clause. SOP Phase 4 item 5 carries it (resynced by CORE-918.4) → no drift.
  - `c610ca1f` CORE-879 — `step-0-flags.md` usage notice gains `-d` / `-f` aliases. SOP Step 0 already lists `--fast` / `-f` and `--debug` / `-d` → no drift.
  - `6e26a700` CORE-915 also touched the SOP in the same commit, so it is not a candidate.
- Tier-2 (`restates: SPEC.md`): the diff since the stamp is the version line, the write-once `starter` → `completed` epic-promotion exception, and the Phase 4 Closed-line `(none)` clause. The SOP's only write-once mention (Phase 4 item 3, "a lifecycle write, which write-once does not reach") enumerates no transitions, and item 5 already carries `(none)` → no drift.
- Verdict: no SOP edit needed; bump the stamp only.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended an existing pattern or justified a new shape

- [x] **Minimal refactor gate** — refactored only for Acceptance or touched-path coherence; deferred unrelated cleanup

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior

**Implementation Notes:**

- Pattern survey: N/A (re-verification, no new shape). Minimal refactor gate: none. Tests: N/A (a frontmatter stamp; the drift checks are the guard).
- Edit: `SPEC/procedures/ft-task.md` `last-verified:` `v8.3.0 · 2026-11-07` → `v8.7.0 · 2026-12-11` — the only change; adjudication found no SOP drift.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code

- [x] Ran lint/type-check on changed code

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Asked the user for visual confirmation (`👁️ **CONFIRM**` on its own line)

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

- `grep -q '^last-verified: v8.7.0 · 2026-12-11$' SPEC/procedures/ft-task.md` → 0
- `bash tools/drift-checks.sh` → 0 (every check `ok`)
- Lint/type-check: N/A (markdown frontmatter only).
- External review: `N/A` — a one-line stamp diff, one that would have skipped the tasknote; the adjudication itself is the judgment criterion, recorded above.
- 👁️ CONFIRM: N/A — no rendered surface.
- No duplication or dead text introduced.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — `N/A`

**Final Summary:**

- Doc-drift sweep: **no change** — the edit is one stamp line; no README §"AI-referenced docs" entry restates it.
- Changed: `SPEC/procedures/ft-task.md` (`last-verified:` → `v8.7.0 · 2026-12-11`). All four tier-1 candidates and the `SPEC.md` tier-2 diff were already carried by the SOP, so no body edit.
- Verification: stamp grep → 0; `bash tools/drift-checks.sh` → 0.
- `touches:` reconciliation: `git diff --name-only` = the one declared path (plus workflow files).
- Maintainability: the next `/ft-release` Step 5 check anchors on 2026-12-11 and stops re-listing the resolved candidates.

**Archived:** 2026-12-11
