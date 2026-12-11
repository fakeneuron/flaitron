---
title: module-load-claims
status: completed
tags: []
created: 2026-12-11
due:
related-tasks: []
touches:
  - SPEC/loop.md
  - SPEC/versioning.md
  - SPEC/model.md
  - claude/skills/ft-task/SKILL.md
---

# CORE-953 | module-load-claims

[← PLAN.md](../PLAN.md) · ✅ Completed

## 🎯 Goal

Make the SPEC modules' "Loaded by" headers (`SPEC/loop.md`, `SPEC/versioning.md`, `SPEC/model.md`) and `/ft-task`'s lazy-module list agree with what the runners actually Read.

## ✅ Acceptance

- [x] `SPEC/loop.md` no longer claims a `loop: true` resume trigger; it says a parked loop note resumes under `--loop` — `! grep -q 'resume of a tasknote carrying' SPEC/loop.md && ! grep -q 'content trigger that loads' SPEC/loop.md && grep -q 'ID> --loop' SPEC/loop.md`
- [x] `/ft-task` SKILL.md's lazy-module list drops `versioning.md`, and `SPEC/versioning.md`:3 no longer claims `/ft-task` loads it — `! grep -q 'versioning.md' claude/skills/ft-task/SKILL.md && ! grep -q 'Loaded by .ft-task' SPEC/versioning.md`
- [x] `SPEC/model.md` header and gate-action table name `/ft-open-epic` Step 4.5's blocking `.1` gate — `sed -n 3p SPEC/model.md | grep -q 'Step 4.5' && grep -q 'step-4.5-model-gate.md' SPEC/model.md`
- [x] Drift checks and budgets still pass — `bash tools/drift-checks.sh`

## 🧩 Subtasks

- [x] Rewrite `SPEC/loop.md`:3 header and the `loop:` frontmatter-table row (doc fix, operator pick)
- [x] Drop `versioning.md` from `claude/skills/ft-task/SKILL.md`:26; reword `SPEC/versioning.md`:3 as a reference module
- [x] Add `/ft-open-epic` Step 4.5 to `SPEC/model.md`:3 and a pointer under the gate-action table
- [x] Run drift checks

## 🔗 Related

- [[TASK-ID]] — short context (predecessor / follow-up / parent epic; edge type hint when set — SPEC.md §"Tasknote body shape")

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** All three mismatches are still live at HEAD (see Discovery Notes); each is a header or list claim contradicting what runners Read.

- [x] Read relevant source files — broad or unknown read set: consider a **probe** (`templates/subagent-probe-template.md`)

- [x] **Best Practices Review** — `N/A`: doc-only edits to load claims, no code or module boundary. Template: code or module-boundary work: responsibilities, dependency direction, abstractions, duplication (otherwise `N/A` with reason)

- [x] **Archive skim** — grep `.flaitron/tasknote/archive/<area>/` for the paths in scope and follow Related / `supersedes` / ⚠️ pointers; more than ~3 hits → hand the reading to a **probe**; re-check `<area>` against the README table before logging "no prior tasknotes"

- [x] **Drift check** — cited paths, lines, and hypotheses match current code, **and** the plan matches its `PLAN.md` line and the SPEC (read both, don't recall them); flag any drift before re-interpreting the task

- [x] Asked clarifying questions OR logged "No clarifications needed" with explicit assumptions

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

- **loop.md:3 and the `loop:` frontmatter-table row (line 144)**: both claim `loop: true` triggers the module; no runner reads it (only `step-5-loop-mode.md`:17 writes it). `docs/MIGRATION.md`:542 already says loop notes "resume under the flag". **Operator pick: doc fix** (AskUserQuestion): resume under `/ft-task <ID> --loop`; no Step 2 note-shape rule.
- **versioning.md**: `claude/skills/ft-task/SKILL.md`:26 lists it as a lazy module, but no step Reads it; no `claude/` skill Reads it either (only `claude/AGENTS-snippet.md`:26, `SPEC.md`:750 and docs cite it). Fix: drop it from the list; reword its header as a reference module consulted on demand.
- **model.md:3**: lists `/ft-task` Step 1.5 and the consulting filers, omits `/ft-open-epic` Step 4.5, which matches per §"Category-vs-concrete matching" (`ft-open-epic/SKILL.md`:123) and, unlike the gate-action table at line 134 ("not a block"), STOPs on a `.1` under-tier verdict (`step-4.5-model-gate.md` §"Category under-tier — STOP with a choice").
- Archive skim (`archive/core/`, README row confirmed): hits for loop.md / versioning.md (CORE-769.1, 778.x, 815.1, 841, 850.5, 868.2, 920.3) are unrelated content edits; nothing load-bearing on these header claims.
- No clarifications needed beyond the loop pick. Assumption: `SPEC/procedures/ft-task.md` needs no change (it lists no `versioning.md` and already makes loop explicit opt-in).

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended an existing pattern or justified a new shape

- [x] **Minimal refactor gate** — refactored only for Acceptance or touched-path coherence; deferred unrelated cleanup

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — `N/A`: doc-only; Acceptance greps cover it

**Implementation Notes:**

- Pattern: reused `SPEC/model.md`:3's own "Consulted, not force-Read" wording for `SPEC/versioning.md`'s header, now a "Reference SPEC module" (no drift check pins the "Lazy-loaded" prefix).
- `SPEC/loop.md`:3 and the `loop:` table row now say a parked loop note resumes under `/ft-task <ID> --loop`; the key is a record, not a trigger (operator-picked doc fix).
- `claude/skills/ft-task/SKILL.md`:26 drops `versioning.md` from the lazy-module list (−18 chars).
- `SPEC/model.md`:3 names `/ft-open-epic` Step 4.5; a paragraph under the gate-action table (still in §"Category-vs-concrete matching") says that gate stops on the lighter-than-tag rows, and why.
- No refactor.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — `N/A`: markdown only; drift checks are the suite

- [x] Ran lint/type-check on changed code — `bash tools/drift-checks.sh` (budgets, citations, final newlines)

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) `N/A`: no UI. Template: Asked the user for visual confirmation (`👁️ **CONFIRM**` on its own line)

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

- A1 loop.md greps → 0
- A2 versioning greps → 0
- A3 model.md greps → 0
- `bash tools/drift-checks.sh` → 0 (every check `ok`)
- External review: the first `/code-review medium` run swept the 19 unpushed commits (upstream-relative), not this diff. Its two findings, both on CORE-948.2/.3's Cursor removal (`tools/update-adopters/wiring.mjs`:46 drops `.cursor/skills` from prune; `install.sh`:336 drops `~/.cursor/skills` from the shadow guard, while `grok/AGENTS-snippet.md` says Grok still scans it), are out of this task's scope and were surfaced to the operator. A re-run scoped to this working-tree diff (general-purpose non-author agent) found **no blockers**, all three criteria met, and two notes: (1) `SPEC/model.md`:3 said Step 4.5 "loads" the module, which overclaims and double-lists `/ft-open-epic`; **fixed** to "matches by the same ladder". (2) The `SPEC/loop.md`:3 "no runner reads" sentence would need an update if a runner rule is ever added; awareness only, no change.
- No duplication or dead text; `docs/MIGRATION.md`:542 already matched the doc fix.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — `N/A`: review-range lesson is already the `/ft-task` Step 5 rule ("over this task's own diff only"). Template: — anything the always-loaded layer (AGENTS.md / README §AI-referenced docs) should carry? `N/A` or the line

**Final Summary:**

- Doc-drift sweep: every README §"AI-referenced docs" entry gets **no change**. `docs/MIGRATION.md`:542 already says loop notes resume under the flag; `SPEC.md`:750 and `claude/AGENTS-snippet.md`:26 only point at `versioning.md`; no swept doc repeats the other two claims.
- Changed: `SPEC/loop.md` (header + `loop:` row), `SPEC/versioning.md` (header), `SPEC/model.md` (header + a paragraph under the gate-action table), `claude/skills/ft-task/SKILL.md` (lazy-module list). Seven lines, markdown only.
- Verification: A1–A3 greps → 0; `bash tools/drift-checks.sh` → 0.
- `touches:` reconciliation: the `git diff --name-only` set equals the four declared paths.
- Maintainability: module headers now match what runners Read, so a cold reader no longer expects `loop: true` or a version-bump task to load anything automatically.

**Archived:** 2026-12-11
