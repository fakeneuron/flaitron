---
title: open-epic-fanout-m-shift
status: completed
tags: []
created: 2026-12-11
due:
related-tasks: [CORE-950.2]
touches:
  - claude/skills/ft-open-epic/fan-out.md
  - claude/skills/ft-open-epic/SKILL.md
---

# CORE-952 | open-epic-fanout-m-shift

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[CORE-950.2]]

## 🎯 Goal

Make `/ft-open-epic`'s Fan-out handling survive the implementation-child count M crossing 1 between the Step 5 scaffold and the Step 7 fill: inject the placeholder late when M grew past 1, and remove the empty placeholder when M fell to 1.

## ✅ Acceptance

- [x] `fan-out.md` carries an M-shift rule covering both directions (grew past 1 → inject then fill; fell to 1 → delete the empty heading) — `grep -q 'grew past 1' claude/skills/ft-open-epic/fan-out.md && grep -q 'fell to 1' claude/skills/ft-open-epic/fan-out.md`
- [x] The body's Step 7 trigger reaches the fragment in both shift cases (M>1 now, or a placeholder injected at Step 5) — `grep -q 'Fan-out fill (when M>1 now or at Step 5)' claude/skills/ft-open-epic/SKILL.md`
- [x] The fragment header no longer claims M=1 never reads it — `! grep -q 'M=1 never reads it' claude/skills/ft-open-epic/fan-out.md`
- [x] Skill body stays under its context budget and drift checks pass — `bash tools/drift-checks.sh` → 0

## 🧩 Subtasks

- [x] Add a §"M shift between Step 5 and Step 7" section to `fan-out.md`; adjust its header blurb
- [x] Widen the Step 7 trigger line in `SKILL.md`
- [x] Run drift checks (context budget included); External review on this diff

## 🔗 Related

- [[CORE-950.2]] — predecessor; its External review surfaced both gaps (pre-existing notes 1 and 2)

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** Both gaps are live at HEAD: `fan-out.md` §"Fan-out fill (Step 7)" opens "The Step 5 placeholder is still empty", which is false when M was 1 at Step 5; and nothing removes the placeholder when M drops to 1, while Step 8 checks "M=1 notes have no Fan-out heading".

- [x] Read relevant source files — `claude/skills/ft-open-epic/fan-out.md`, `claude/skills/ft-open-epic/SKILL.md` Steps 5–8

- [x] **Best Practices Review** — N/A (markdown skill prose; no code module boundary)

- [x] **Archive skim** — `archive/core/` (confirmed against README table: `CORE-*` → `archive/core/`); `grep -l ft-open-epic/fan-out.md` hits CORE-950.2 and CORE-950.N. CORE-950.2 moved the Fan-out prose verbatim into the fragment (no behavior change) and filed this row for its review notes 1–2; body ended at 30,741 bytes (93.2% of budget), so body edits must stay tiny.

- [x] **Drift check** — PLAN line matches; cited fragment and Step 5/7/8 lines match HEAD. One gap the PLAN line does not name: the body's Step 7 trigger reads "when M>1", so an M-fell-to-1 run never loads the fragment's removal rule — the body line needs widening too (added to `touches:`). `docs/PLATFORMS.md` roster names the fragment only by path; no change needed.

- [x] No clarifications needed — assumptions: (a) the M-shift rule lives in the fragment, with the body change limited to the Step 7 trigger phrase; (b) "fell to 1" deletes the whole empty heading block (Step 8 forbids the heading at M=1); (c) Step 5 and Step 8 body lines stay unchanged.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

- Budget headroom: `ft-open-epic` body at 30,741 bytes after CORE-950.2; the trigger edit adds ~15 bytes.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended the fragment's existing per-step `##` section shape (Scaffold injection / Fan-out fill) with a third section between them; the body keeps its one-line Read pointer

- [x] **Minimal refactor gate** — no refactor; Step 5 and Step 8 body lines untouched

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — N/A (skill prose; no executable surface)

**Implementation Notes:**

- `fan-out.md`: new §"M shift between Step 5 and Step 7" (grew past 1 → inject via §"Scaffold injection" then fill; fell to 1 → delete the empty block, skip the fill); header blurb now names the widened Step 7 load and the M-shift rule; fill's opening sentence no longer assumes the placeholder came from Step 5.
- `SKILL.md` Step 7: trigger widened to "when M>1 now or at Step 5" and names the M-shift section, so a fell-to-1 run still loads the fragment.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — `bash tools/drift-checks.sh` (markdown-only change; no code suite touched)

- [x] Ran lint/type-check on changed code — N/A (markdown prose; drift checks cover final newline, citations, budgets)

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Asked the user for visual confirmation — N/A (no frontend surface)

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

- `grep -q 'grew past 1' …/fan-out.md && grep -q 'fell to 1' …/fan-out.md` → 0
- `grep -q 'Fan-out fill (when M>1 now or at Step 5)' …/SKILL.md` → 0
- `! grep -q 'M=1 never reads it' …/fan-out.md` → 0
- `bash tools/drift-checks.sh` → 0 (context budget included; no NEAR CAP line for `ft-open-epic`)
- External review: `/code-review medium` over this task's uncommitted diff → no findings.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — no change: `docs/PLATFORMS.md` names `fan-out.md` by path only; no other doc describes the Fan-out M rule

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — N/A

**Final Summary:**

`/ft-open-epic`'s Fan-out handling now survives M crossing 1 after the scaffold: `fan-out.md` gains §"M shift between Step 5 and Step 7" (grew past 1 → inject the placeholder, then fill; fell to 1 → delete the empty block), and the body's Step 7 trigger widens to "when M>1 now or at Step 5" so the fell-to-1 case still loads the rule.

- **Changed files:** `claude/skills/ft-open-epic/fan-out.md`, `claude/skills/ft-open-epic/SKILL.md` (one line).
- **Verification:** Acceptance greps → 0; `bash tools/drift-checks.sh` → 0; External review → no findings.
- **Refactors:** none. **Docs:** no change.
- **`touches:` reconciliation:** `git diff --name-only` = the two declared paths (+ PLAN/tasknote workflow files).
- **Maintainability:** the M-shift rule sits beside the two steps it bridges, in the lazy fragment; body grows ~60 bytes.

**Archived:** 2026-12-11
