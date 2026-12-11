---
title: budget-ledger-diet audit
status: completed
tags: [context-budget, audit]
created: 2026-12-11
due:
related-tasks: [CORE-EPIC-950, CORE-950.2, CORE-950.3]
---

# CORE-950.N | budget-ledger-diet audit

[← PLAN.md](../PLAN.md) · 🟢 In progress · 🔗 [[CORE-EPIC-950]]

## 🎯 Goal

Verify the completed `CORE-EPIC-950` (`budget-ledger-diet`) cohort sits coherently in the codebase: cumulative doc-drift sweep across `.flaitron/tasknote/README.md` §"AI-referenced docs", naming/style consistency across the cohort's deliverables, and a child row filed for any miss.

## ✅ Acceptance

- [x] Cohort coherence inventory: each implementation child's deliverables read against the others (naming consistency, style parity, no contradictory cross-refs)
- [x] No regressions surfaced in earlier-shipped cohort children's surfaces
- [x] Audit findings recorded in Implementation Notes; each miss filed as an open child row of `CORE-EPIC-950` (Step 5), landing in the audit's closure commit — no misses, so no rows filed
- [x] Single `feat: CORE-950.N — audit CORE-EPIC-950` (or `chore: ...` if no code edits land) commit lands — `chore:`, no code edits
- [x] PLAN.md line for `CORE-950.N` flipped to stub form `Completed YYYY-MM-DD.`
- [x] Tasknote moved to `.flaitron/tasknote/archive/core/CORE-950.N.md`

## 🧩 Subtasks

- [x] Inventory cohort children's archived tasknotes — read each implementation child's Final Summary + Implementation Notes; capture deliverables in Discovery Notes
- [x] Walk `.flaitron/tasknote/README.md` §"AI-referenced docs" entries — cumulative doc-drift sweep
- [x] Cohort coherence pass — naming consistency, style parity, no contradictory cross-refs across the cohort's deliverables
- [x] Surface audit findings in Implementation Notes; file each miss as an open child row (Step 5)
- [x] Phase 4: flip `CORE-950.N` PLAN line to stub form + archive tasknote

## 🔗 Related

- [[CORE-EPIC-950]] — parent epic (budget-ledger-diet)
- [[CORE-950.2]] — cohort child: open-epic-headroom
- [[CORE-950.3]] — cohort child: context-budget-why-cells

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** Both implementation children (`.2`, `.3`) closed 2026-12-11; no open siblings. The epic has no `.1` — its Discovery was supplied by the 2026-12-11 `/ft-audit-repo` run, per the parent row.

- [x] Read relevant source files — archived `CORE-950.2.md` and `CORE-950.3.md`; current `docs/CONTEXT-BUDGET.md` (Budgets rows, §"Skill bodies"), `claude/skills/ft-open-epic/SKILL.md` fragment pointers, `docs/PLATFORMS.md` L310.

- [x] **Best Practices Review** — N/A: audit, no new code boundary.

- [x] **Archive skim** — self-referential (the cohort notes are the archive entries); non-cohort context the children already cited (CORE-662, CORE-891, CORE-869.5, CORE-556.2) needed no re-read.

- [x] **Drift check** — cohort paths still at HEAD: `claude/skills/ft-open-epic/fan-out.md`, the SKILL.md L27/L169/L211 pointers, `docs/PLATFORMS.md` L310 roster entry, `docs/CONTEXT-BUDGET.md` at 21,867 bytes.

- [x] No clarifications needed — full cohort closed; assumption: the stamped §"Skill bodies" ledger figure is release-refreshed, not per-task.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable) — omitted: no file deliverable beyond the workflow files

**Discovery Notes:**

- **CORE-950.2** (open-epic-headroom): moved `/ft-open-epic`'s M>1-only Fan-out instructions into the lazy fragment `claude/skills/ft-open-epic/fan-out.md`; body 31,590 → 30,741 bytes (93.2%), clearing the NEAR CAP. Roster entry added in `docs/PLATFORMS.md`. Filed standalone CORE-952 for two pre-existing M-shift gaps.
- **CORE-950.3** (context-budget-why-cells): cut `docs/CONTEXT-BUDGET.md` 51,265 → 21,867 bytes — Why cells to current rationale, Cap history table to a `git log -p` pointer, Ledger re-measure chains dropped; added a "Replace, don't append" rule. Scope widened at Discovery (operator-confirmed).

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — N/A: verification pass, no new surface

- [x] **Minimal refactor gate** — no edits beyond workflow files

- [x] Implemented the minimal solution — the audit findings below

- [x] Updated/added tests for non-trivial behavior — N/A: no code change

**Implementation Notes:**

- **Cohort inventory:** see Discovery Notes — two children, disjoint files by design (`.2` left `docs/CONTEXT-BUDGET.md` to `.3`).
- **Epic goal met:** `bash tools/drift-checks.sh context_budget` → `context_budget ok` with no NEAR CAP line; the ledger is a fifth of its size and current-rationale only.
- **Coherence:** no inconsistencies. `.3`'s four `NEAR CAP at N%` cell markers (ft-release body, procedures, snippet, probe) do not include ft-open-epic, matching `.2` having cleared it. Fragment roster is consistent across `SKILL.md` L27 and `docs/PLATFORMS.md` L310.
- **Considered, not a miss:** `docs/CONTEXT-BUDGET.md` §"Skill bodies" still reads `ft-open-epic 31,590` (pre-`.2`). That figure is part of the release-stamped ledger that `.3`'s own rule says is measured together and replaced at `/ft-release`; patching one figure would break the stamp. Both children deliberately deferred it there.
- **Regressions:** none — full `bash tools/drift-checks.sh` → 0.
- **Inline fixes:** none.
- **Misses filed:** none.
- **Open hand-offs:** none deferred (neither cohort note defers an operator step; CORE-952 is already a filed row).

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — N/A: no code change

- [x] Ran lint/type-check on changed code — N/A: no code change

- [x] **Verification receipt** — `bash tools/drift-checks.sh` → 0; `bash tools/drift-checks.sh context_budget` → 0 (no NEAR CAP lines)

- [x] **External review** — N/A: audit applied no fix, so there is no diff to grade

- [x] (frontend) Asked the user for visual confirmation (`👁️ **CONFIRM**` on its own line) — N/A: no rendered surface

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

Markdown-only audit; receipts above were run at HEAD `2d654965`.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: `README.md` no change · `AGENTS.md` no change (its "per-file byte budgets, enforced in CI and at release" line still holds) · `SPEC.md` no change · `docs/MIGRATION.md` no change · `claude/AGENTS-snippet.md` no change · `codex/AGENTS-snippet.md` no change · `grok/AGENTS-snippet.md` no change · `docs/CONVENTIONS.md` no change (§"Budgets" citation resolves; Pair Q green) · `CONTRIBUTING.md` no change · `SECURITY.md` no change · `docs/AGENT-NEUTRALITY.md` no change · `docs/PLATFORMS.md` no change (`.2`'s roster entry present) · `claude/CAPABILITIES.md` no change · `docs/AGENT-COMPAT.md` no change · `docs/EXTERNAL-AGENTS.md` no change (no stable-surface row moved) · `docs/WORKTREES.md` no change · `docs/VISION.md` no change

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — N/A

**Final Summary:**

Audit of `CORE-EPIC-950` (budget-ledger-diet) found no inconsistencies; the epic met its goal. `.2` cleared the live NEAR CAP on `ft-open-epic/SKILL.md` (30,741 bytes, 93.2%) by extracting the M>1 Fan-out block to a lazy fragment; `.3` cut `docs/CONTEXT-BUDGET.md` from 51,265 to 21,867 bytes of current rationale. Drift suite green, all 17 swept docs no change, no misses or hand-offs to file. The stale `ft-open-epic 31,590` ledger figure is left for `/ft-release`'s stamped refresh by design. Changed: `.flaitron/PLAN.md` (audit stub, parent flip, cohort move) and this note.

**Archived:** 2026-12-11
