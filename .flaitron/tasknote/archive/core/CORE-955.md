---
title: pin-restatement-wording
status: completed
tags: []
created: 2026-12-11
due:
related-tasks: [CORE-954, CORE-953]
touches:
  - SPEC/versioning.md
  - claude/AGENTS-snippet.md
---

# CORE-955 | pin-restatement-wording

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[CORE-212]] · [[CORE-852.6]]

## 🎯 Goal

Make the pin-restatement wording true: no flaitron-seeded file restates the pin, but a legacy `Pinned to:` line moves with a bump when an adopter carries one.

## ✅ Acceptance

- [x] `SPEC/versioning.md` no longer says "No adopter file restates it"; it says no flaitron-seeded file does and that a legacy `Pinned to:` line moves with the bump — `! grep -q 'No adopter file restates it' SPEC/versioning.md && grep -q 'No flaitron-seeded file restates it' SPEC/versioning.md`
- [x] `claude/AGENTS-snippet.md` §Workflow bullet no longer says "no project file restates it" — `! grep -q 'no project file restates it' claude/AGENTS-snippet.md`
- [x] `claude/AGENTS-snippet.md` §"Bumping the pinned flaitron version" makes the `Pinned to:` rewrite conditional — `grep -q 'when present' claude/AGENTS-snippet.md`
- [x] Drift checks and context budgets pass — `bash tools/drift-checks.sh`

## 🧩 Subtasks

- [x] `SPEC/versioning.md:19-20` — replace "No adopter file restates it" with the flaitron-seeded / legacy-line wording
- [x] `claude/AGENTS-snippet.md:26` — replace "no project file restates it" the same way
- [x] `claude/AGENTS-snippet.md:104` — make the `Pinned to:` rewrite conditional ("when present")

## 🔗 Related

- [[CORE-212]] — retired `Pinned to:` from the adopter seed surface
- [[CORE-852.6]] — made `/ft-update` and the fleet updater move a `Pinned to:` line on a bump

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** `SPEC/versioning.md:19` and `claude/AGENTS-snippet.md:26` still say no adopter/project file restates the pin; `SPEC/scope-boundaries.md:37`, `claude/skills/ft-update/SKILL.md` Step 3.5, and `docs/MIGRATION.md:504,509,570` all say a bump rewrites a `Pinned to:` line. Both hold only with the qualifier the PLAN row names.

- [x] Read relevant source files — the two cited docs, plus the three sites that describe the rewrite (all read-only here)

- [x] **Best Practices Review** — `N/A`: wording-only doc edits, no code or module boundary

- [x] **Archive skim** — `archive/core/` greps for the touched paths and `Pinned to:`; see Discovery Notes

- [x] **Drift check** — cited lines match current text (`versioning.md:19-20`, snippet `:26` and `:104`); plan line matches

- [x] Asked clarifying questions OR logged "No clarifications needed" with explicit assumptions

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared

**Discovery Notes:**

- Archive skim: CORE-026 removed the `Pinned to:` line from the seed; CORE-108 re-added it; CORE-212 retired it from the adopter seed surface again; CORE-852.6 made the bump rewrite an existing line. So the seed ships none today (`grep Pinned templates/` empty), and the line exists only in adopters that predate CORE-212.
- No clarifications needed (--fast). Assumptions: the correct claim is "flaitron seeds no file restating the pin; a legacy line moves with the bump when present"; `SPEC/scope-boundaries.md`, `ft-update` Step 3.5 and `MIGRATION.md` already say this and stay untouched.
- Budget: `claude/AGENTS-snippet.md` is 11,333 bytes against a 12,100 cap, so about 760 bytes of headroom; the edits add well under that.
- Discovery surfaced no significant deviation → skip 🛠️.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended an existing pattern: reused the wording `SPEC/scope-boundaries.md:37` and `ft-update` Step 3.5 already use ("when present", "legacy")

- [x] **Minimal refactor gate** — no refactor; three wording edits only, adjacent text untouched

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — `N/A`: prose only; `pair_s`/context budgets in `drift-checks.sh` cover the touched files

**Implementation Notes:**

- `SPEC/versioning.md:19-21` — "No adopter file restates it" → "No flaitron-seeded file restates it", plus the legacy-line clause naming `/ft-update` and the fleet updater.
- `claude/AGENTS-snippet.md:26` — "no project file restates it" → "flaitron seeds no file that restates it (a legacy `Pinned to:` line moves with a bump)".
- `claude/AGENTS-snippet.md:104` — "rewrites the tasknote README's `Pinned to:` line" → "moves the tasknote README's legacy `Pinned to:` line when present".
- Snippet is now 11,415 bytes of its 12,100 cap.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code

- [x] Ran lint/type-check on changed code

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) `N/A` — no rendered surface; `--fast` also suppresses the ask

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

- `! grep -q 'No adopter file restates it' SPEC/versioning.md && grep -q 'No flaitron-seeded file restates it' SPEC/versioning.md` → 0
- `! grep -q 'no project file restates it' claude/AGENTS-snippet.md` → 0
- `grep -q 'when present' claude/AGENTS-snippet.md` → 0
- `bash tools/drift-checks.sh` → 0 (every check `ok`; snippet 11,431 / 12,100 bytes)
- Targeted tests / lint: `N/A` — prose-only diff; no code, and `drift-checks.sh` covers the touched files.
- External review (`/code-review medium`, own diff only): 4 nits, no blocker. Fixed three — dropped the "nothing to keep in sync" clause that contradicted the legacy-line clause, scoped the legacy line to the tasknote README (`ft-update` Step 3.5), re-wrapped the paragraph — and shortened the snippet parenthetical. The fifth entry (`pre_existing`) confirmed `SPEC/scope-boundaries.md:37`, `SECURITY.md:316` and `MIGRATION.md:504` already carry the qualifier; no change.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — anything the always-loaded layer (AGENTS.md / README §AI-referenced docs) should carry? `N/A` or the line

**Final Summary:**

Doc-drift sweep: no change beyond the two touched files (the other restatement sites already say a bump moves a `Pinned to:` line). `touches:` matches `git diff --name-only` (`SPEC/versioning.md`, `claude/AGENTS-snippet.md`). Learnings: `N/A`.

`SPEC/versioning.md` and the snippet's Workflow bullet now say no flaitron-seeded file restates the pin and that a legacy tasknote-README `Pinned to:` line moves with a bump when present. The snippet's bump paragraph makes that rewrite conditional ("when present").

**Archived:** 2026-12-11
