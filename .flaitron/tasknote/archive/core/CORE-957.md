---
title: ft-audit-fork-shape
status: completed
tags: []
created: 2026-12-11
due:
related-tasks: []
# Optional planning keys — omit when absent (SPEC.md §Tasknote frontmatter).
# Omitted means undeclared, not "touches nothing" / "safe with everyone".
touches:
  - claude/skills/ft-audit/SKILL.md
# blocked-by:
#   - TASK-ID
# parallel-safe-with:
#   - TASK-ID
# supersedes:
#   - TASK-ID
---

# CORE-957 | ft-audit-fork-shape

[← PLAN.md](../PLAN.md) · ✅ Completed

## 🎯 Goal

Reword `claude/skills/ft-audit/SKILL.md`:14 to prefer the thin overlay (`templates/audit-overlay-template.md`) and keep the full-directory copy for pass-body edits, matching `scaffold-bootstrap.md`, the Codex wrapper and `docs/MIGRATION.md` §1.2.1.

## ✅ Acceptance

- [x] SKILL.md line 14 names the thin overlay and `templates/audit-overlay-template.md` as the preferred fork — `grep -q 'audit-overlay-template.md' claude/skills/ft-audit/SKILL.md`
- [x] The full-directory copy is kept, scoped to pass-body edits — `sed -n 14p claude/skills/ft-audit/SKILL.md | grep -q 'pass bod'`
- [x] The old full-copy-only sentence is gone — `! grep -q 'Fork the whole directory — ' claude/skills/ft-audit/SKILL.md`
- [x] Drift checks and context budgets pass — `bash tools/drift-checks.sh`

## 🧩 Subtasks

- [x] Rewrite `claude/skills/ft-audit/SKILL.md`:14 — prefer the thin overlay, keep the full copy for pass-body edits, keep the `docs/MIGRATION.md` §1.2.1 pointer
- [x] Run `bash tools/drift-checks.sh` and the Acceptance greps

## 🔗 Related

- Surfaced by audit-docs 2026-12-11 (Finding #16, Medium).

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** The cited line still prescribes only the full-directory fork; `scaffold-bootstrap.md`, `codex/skills/ft-audit/SKILL.md` and `docs/MIGRATION.md` §1.2.1 all recommend the thin overlay. Real, small, unblocked.

- [x] Read relevant source files — broad or unknown read set: consider a **probe** (`templates/subagent-probe-template.md`)

- [x] **Best Practices Review** — code or module-boundary work: responsibilities, dependency direction, abstractions, duplication (otherwise `N/A` with reason)

- [x] **Archive skim** — grep `.flaitron/tasknote/archive/<area>/` for the paths in scope and follow Related / `supersedes` / ⚠️ pointers; more than ~3 hits → hand the reading to a **probe**; re-check `<area>` against the README table before logging "no prior tasknotes"

- [x] **Drift check** — cited paths, lines, and hypotheses match current code, **and** the plan matches its `PLAN.md` line and the SPEC (read both, don't recall them); flag any drift before re-interpreting the task

- [x] Asked clarifying questions OR logged "No clarifications needed" with explicit assumptions

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

- Drift check: line 14 matches the PLAN.md quote; the Codex wrapper (lines 8-19) carries the target wording ("Prefer the **thin overlay** … Full-copy … only when you need to edit pass bodies"). MIGRATION §1.2.1 is already correct — no edit there.
- Archive skim: no prior tasknote touches `claude/skills/ft-audit/SKILL.md` line 14 in a way that conflicts.
- Out of scope, left alone: §0 "Forker checklist" still reads as full-copy-only ("once per fork"); the PLAN row names line 14 only.
- Best Practices Review: N/A — one prose sentence, no code or module boundary.
- No clarifications needed (--fast) — assumption: the target wording mirrors the Codex wrapper's.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended an existing pattern or justified a new shape

- [x] **Minimal refactor gate** — refactored only for Acceptance or touched-path coherence; deferred unrelated cleanup

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior

**Implementation Notes:**

Replaced the single full-copy sentence on line 14 with: prefer the thin overlay (`templates/audit-overlay-template.md` → `.claude/skills/audit/SKILL.md`, fill `## Deltas`), full copy only to edit pass bodies; kept the `docs/MIGRATION.md` §1.2.1 pointer.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code

- [x] Ran lint/type-check on changed code

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Asked the user for visual confirmation (`👁️ **CONFIRM**` on its own line)

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

- `grep -q 'audit-overlay-template.md' claude/skills/ft-audit/SKILL.md` → 0
- `sed -n 14p claude/skills/ft-audit/SKILL.md | grep -q 'pass bod'` → 0
- `! grep -q 'Fork the whole directory — ' claude/skills/ft-audit/SKILL.md` → 0
- `bash tools/drift-checks.sh` → 0
- No tests/lint apply (markdown only; drift checks cover it).
- External review: N/A — a one-sentence prose reword is below the size that would warrant a tasknote (SPEC §"When it is `N/A`").
- 👁️: N/A — no rendered surface.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — anything the always-loaded layer (AGENTS.md / README §AI-referenced docs) should carry? `N/A` or the line

**Final Summary:**

Reworded `claude/skills/ft-audit/SKILL.md`:14 to prefer the thin overlay and keep the full-directory copy for pass-body edits, aligning it with the scaffold-bootstrap, Codex wrapper and MIGRATION §1.2.1. `touches:` matches the diff (`git diff --name-only` = SKILL.md plus workflow files).

**Archived:** 2026-12-11
