---
title: release-recipe-restatements
status: completed
tags: []
created: 2026-12-11
due:
related-tasks: [CORE-947]
touches:
  - claude/skills/ft-release/SKILL.md
  - claude/skills/ft-release/step-5-dogfood-sop.md
  - docs/DOGFOOD.md
---

# CORE-954 | release-recipe-restatements

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[CORE-947]]

## 🎯 Goal

Bring the restated release-recipe lists in `/ft-release`, its dogfood SOP fragment, and `docs/DOGFOOD.md` up to the recipe the skill actually runs today.

## ✅ Acceptance

- [x] `description:` no longer names "doc-currency shifts" — `! grep -q 'doc-currency' claude/skills/ft-release/SKILL.md`
- [x] Neither Step 3 template pointer cites CORE-048; Acceptance points at the inline block, Subtasks at the latest archived `release v*` tasknote — `S=claude/skills/ft-release/SKILL.md; ! grep -q "CORE-048's archived tasknote\|CORE-048's 6-line" $S && grep -q 'latest archived \`release v\*\` tasknote' $S && grep -q 'The Acceptance block below is the canonical template' $S`
- [x] Residue allow-list names `docs/VERSION-HISTORY.md` and the `docs/CONTEXT-BUDGET.md` "Measured … at" stamp, and drops the archived-tasknote case — `F=claude/skills/ft-release/step-5-dogfood-sop.md; sed -n '/^\*\*Grep residue/p' $F | grep -q 'VERSION-HISTORY' && sed -n '/^\*\*Grep residue/p' $F | grep -q 'Measured' && ! grep -q 'write-once archived tasknote' $F`
- [x] `docs/DOGFOOD.md` names all five version-pin paths — `grep -A2 'uncommitted version-pin edits' docs/DOGFOOD.md | grep -q 'audit-overlay'`
- [x] Step 2.5 re-entry cue uses the pending row's glyph, not a fixed 🧠 — `! grep -q '🧠 Clear your session' claude/skills/ft-release/SKILL.md`
- [x] Drift checks and context budgets pass — `bash tools/drift-checks.sh`

## 🧩 Subtasks

- [x] `SKILL.md:3` — drop "doc-currency shifts" from `description:`
- [x] `SKILL.md` Step 3 — replace both CORE-048 canonical-template pointers
- [x] `SKILL.md` Step 2.5 — glyph placeholder in the re-entry cue
- [x] `step-5-dogfood-sop.md:39` — residue allow-list update
- [x] `docs/DOGFOOD.md:146` — name all five version-pin paths
- [x] Run `bash tools/drift-checks.sh`

## 🔗 Related

- [[CORE-947]] — release v8.7.0, the latest archived release tasknote (the Subtasks shape the new pointer resolves to today)

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** All five drifts are still present at HEAD `b34a61d3`. Each is a stale restatement that misleads a release driver.

- [x] Read relevant source files — `claude/skills/ft-release/SKILL.md` (description, Steps 1.1, 2.5, 3, 5), `step-5-dogfood-sop.md`:39, `docs/DOGFOOD.md`:140-150, `SPEC/model.md` glyph map, `SPEC/post-closure.md` step 3 cue shape, `codex/skills/ft-release/SKILL.md` (own description, no "doc-currency"; no mirror edit needed)

- [x] **Best Practices Review** — N/A: markdown-only prose correction, no module boundaries

- [x] **Archive skim** — `archive/core/` (confirmed against the README table) grep for Step 2.5 / residue / canonical template: CORE-920.4 trimmed Step 2.5's re-entry tail; CORE-745 renamed a Step 2.5 mention. Nothing constrains this edit. CORE-947 is the latest `title: release v*` note; its 7-line Subtasks list differs from the "6-line" CORE-048 shape the pointer cites.

- [x] **Drift check** — every cited line matches. The Step 5 grep runs `SPEC.md SPEC/ docs/ README.md SECURITY.md templates/ claude/` and never reaches `.flaitron/`, so case (b), archived tasknotes, cannot occur. A simulated run at v8.7.0 hits dogfood stamps (case a), `docs/VERSION-HISTORY.md:25` (`## v8.7.0` entry heading), and `docs/CONTEXT-BUDGET.md:127` (`Measured … at v8.7.0`). The last two have no allow-list case. Step 1.1 files the auto line as `[moderate]🧩`, so the fixed 🧠 cue is wrong by default. The plan matches the PLAN line.

- [x] Asked clarifying questions OR logged "No clarifications needed" with explicit assumptions — No clarifications needed. Assumptions: "latest release tasknote" = the newest archived note whose `title:` is `release v…`; "pending row's glyph" = the glyph `SPEC/model.md` maps from that line's `[model]` tag, the same rule `SPEC/post-closure.md` step 3 uses. `SKILL.md` sits at 31,285 / 33,000 B (NEAR CAP), so the edits stay roughly size-neutral.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

- Out of scope, noted only: `SKILL.md` Step 5 says "The three `v`-prefixed pins above should be clean", though Step 5 makes four edits. README's pin is checked separately by `grep -c`, so "three" is defensible. Left as is.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — the glyph placeholder reuses `SPEC/post-closure.md` step 3's `<glyph> Clear your session…` label-line shape; the residue case keeps the SOP's (a)/(b)/(c) list shape

- [x] **Minimal refactor gate** — no refactor. The other five CORE-048 precedent citations and Step 5's "three pins" wording are left as they are.

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — N/A: prose-only; drift checks cover structure

**Implementation Notes:**

- `SKILL.md`: description drops "doc-currency shifts"; the Step 2.5 cue reads `<glyph>`, led by the pending line's `[model]` glyph per `SPEC/model.md` (Step 1.1 auto-files `[moderate]🧩`, so a fixed 🧠 was wrong by default); the Step 3 Acceptance pointer is now "The Acceptance block below is the canonical template."; the Subtasks pointer is now "the latest archived `release v*` tasknote's Subtasks list". Body 31,285 → 31,268 B.
- `step-5-dogfood-sop.md`:39: case (b) is now a write-once `docs/VERSION-HISTORY.md` entry or the `docs/CONTEXT-BUDGET.md` "Measured … at" stamp. That stamp is refreshed by `step-7.1-standing-checks.md` §"Refresh the ledger in this cut", which runs *after* Step 5's grep, so at Step 5 it still reads `vX.Y.Z`. A first draft called both write-once; corrected before review.
- `docs/DOGFOOD.md`:146-147: the parenthetical now names all five pin paths, matching `SKILL.md` §7.4's `git add` list less its ledger/history/PLAN entries.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — `bash tools/drift-checks.sh` → 0

- [x] Ran lint/type-check on changed code — N/A: markdown only; drift checks cover final newlines, citations, and budgets

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — `/code-review medium` (forked, non-author context) over this task's uncommitted diff only → `[]`, no findings

- [x] (frontend) Asked the user for visual confirmation — N/A: no frontend

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

- AC1 `! grep -q 'doc-currency' …SKILL.md` → 0
- AC2 first draft `grep -c 'CORE-048' -lt 4` → 1. The threshold was miscalibrated: the baseline had 7 mentions, now 5, all precedent citations outside this task. Replaced with the direct pointer check above → 0
- AC3 residue-line greps → 0
- AC4 `grep -A2 'uncommitted version-pin edits' docs/DOGFOOD.md | grep -q 'audit-overlay'` → 0
- AC5 `! grep -q '🧠 Clear your session' …SKILL.md` → 0
- AC6 `bash tools/drift-checks.sh` → 0 (every check `ok`)

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — no change: none of the README §"AI-referenced docs" entries restates the `/ft-release` description, its template pointers, the residue allow-list, or the DOGFOOD pin list (`docs/DOGFOOD.md` is itself the edited target)

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — N/A. One task-local lesson: a count-threshold verify command needs a measured baseline (AC2's first draft guessed it).

**Final Summary:**

The restated release-recipe lists now match the recipe as run. Changed: `claude/skills/ft-release/SKILL.md` (description, Step 2.5 cue glyph, both Step 3 template pointers), `claude/skills/ft-release/step-5-dogfood-sop.md` (residue case b), `docs/DOGFOOD.md` (five pin paths). Verification: AC1–AC6 → 0, drift checks clean, review `[]`. No refactors. `touches:` reconciliation: `git diff --name-only` = the three declared paths, plus PLAN and this note. Maintainability: both template pointers now resolve to live sources instead of an old precedent, and the Subtasks pointer now tracks itself to the latest cut.

**Archived:** 2026-12-11
