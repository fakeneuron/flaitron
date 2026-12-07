---
title: leaked-starter-check
status: completed
tags: [starter, lifecycle, drift-check]
created: 2026-12-06
due:
related-tasks: [CORE-945]
touches:
  - claude/skills/ft-audit/passes/context.md
  - docs/MIGRATION.md
---

# CORE-946 | leaked-starter-check

[← PLAN.md](../PLAN.md) · 🟢 In progress · 🔗 [[CORE-945]]

## 🎯 Goal

Surface a `status: starter` note in `.flaitron/tasknote/` whose ID has no open PLAN.md row, through `/ft-audit context` so adopters' existing leftovers are caught too.

## ✅ Acceptance

- [x] Pass 5 names the leftover starter: how to detect it and where it goes — `grep -q 'status: starter' <(grep '^5\. \*\*Tooling' claude/skills/ft-audit/passes/context.md)`
- [x] The default scope tells pass 5 to read the top-level tasknotes and PLAN.md — `grep -q 'flaitron/tasknote/\*\.md' <(grep 'Default scope' claude/skills/ft-audit/passes/context.md)`
- [x] The pass file stays unforkable-clean (no forker placeholder) — `! grep -q '_(forker:' claude/skills/ft-audit/passes/context.md`
- [x] `docs/MIGRATION.md`'s `context` row names the new surface — `grep -q '^| `context` |.*starter' docs/MIGRATION.md`
- [x] Drift checks pass — `bash tools/drift-checks.sh`
- [x] The written rule, followed as prose, flags natabula's `NAT-716` and leaves its open-row starters alone — `judgment`: a pass body is instructions to a model, so a non-author read decides it

## 🧩 Subtasks

- [x] Extend pass 5, the default-scope bullet and the Low severity line in `passes/context.md`
- [x] Update the `context` row in `docs/MIGRATION.md`
- [x] Run the Acceptance commands and the review

## 🔗 Related

- [[CORE-945]] — predecessor: closed the `/ft-open-epic` leak and filed this check as its follow-up

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** CORE-945 closed the leak path but ships no detector. A live leftover exists today: natabula `NAT-716` (`status: starter`, `NAT-EPIC-716` closed 2026-12-06).

- [x] Read relevant source files — `SPEC/starter.md`, `ft-audit/SKILL.md` + `passes/{context,general,structure}.md`, `.flaitron/audit-overlay/SKILL.md`, `tools/drift-checks.sh` (`sidequest_orphan`, `updater_roster`, dispatcher)

- [x] **Best Practices Review** — N/A: audit-pass prose. The boundary that applies is dispatcher owns procedure, pass file owns data (CORE-603.3), so only the pass file changes.

- [x] **Archive skim** — `archive/core/` (README table). CORE-603.3: the pass file carries no forker placeholders, which is why it runs unforked. CORE-661: scope extensions hang off the §"Scope & rubric hints" default-scope bullet and name the pass that reads them; `docs/MIGRATION.md` `context` row lists the passes.

- [x] **Drift check** — the PLAN line holds at HEAD. flaitron's own `.flaitron/tasknote/` carries no leftover. `sidequest_orphan` is the nearest drift-check analog.

- [x] Asked clarifying questions OR logged "No clarifications needed" with explicit assumptions

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

- Scan (2026-12-06, read-only, 26 repos under `~/Code` with a plan): 4 active starters, 1 leftover (natabula `NAT-716`).
- **Home (AskUserQuestion, 2026-12-06):** `/ft-audit context`, pass 5. Declined: a `tools/drift-checks.sh` pair (flaitron only, zero instances, would not have caught `NAT-716`) and both.
- Assumption: only `status: starter` notes are in scope; other statuses without a row are not this task.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended an existing pattern or justified a new shape

- [x] **Minimal refactor gate** — refactored only for Acceptance or touched-path coherence; deferred unrelated cleanup

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — N/A: audit-pass prose, no executable surface

**Implementation Notes:**

- Extended pass 5 (Tooling & orphans) rather than adding a pass; the scope addition hangs off the default-scope bullet and names its one reader (the CORE-661 shape).
- Detection: `status: starter` and no open row for the ID. Retire on a checked row (`PLAN.md` or `PLAN-ARCHIVE.md`) or, top-level IDs only, a same-number epic row; otherwise restore the row.
- No code refactor; nothing deferred.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code

- [x] Ran lint/type-check on changed code

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Asked the user for visual confirmation — N/A: no rendered surface

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

Receipt (re-run after the review fixes):

- `grep -q 'status: starter' <(grep '^5\. \*\*Tooling' claude/skills/ft-audit/passes/context.md)` → 0
- `grep -q 'flaitron/tasknote/\*\.md' <(grep 'Default scope' claude/skills/ft-audit/passes/context.md)` → 0
- `! grep -q '_(forker:' claude/skills/ft-audit/passes/context.md` → 0
- `grep -q '^| `context` |.*starter' docs/MIGRATION.md` → 0
- `bash tools/drift-checks.sh` → 0 (one NEAR CAP warning on `ft-open-epic`, pre-existing)
- `node --test tools/drift-checks.test.mjs` → 0
- `judgment` — the reviewer followed pass 5 against natabula: it flags `NAT-716` only. Natabula has no open-row starter; that half rests on the Discovery scan, where the 3 open-row starters elsewhere went unflagged.

External review: `/code-review medium` over this task's working-tree diff. Five findings, no blocker:

1. (important) Rotated rows in `PLAN-ARCHIVE.md` were not read → fixed.
2. (important) The same-number epic row would retire any orphaned epic child → fixed (top-level IDs only).
3. (nit) No nav line for a non-epic retirement, no archive-collision rule → fixed.
4. (nit) "Ask the operator" alone is not an operator action → fixed (default: restore the row).
5. (nit) Domain descriptions omitted starters → fixed in the pass-file intro and `docs/MIGRATION.md` follow-up; the one-line gloss in `ft-audit/SKILL.md` left alone, since it never listed pass 5's contents.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — `docs/MIGRATION.md` updated (`context` row + follow-up paragraph). No change: `README.md`, `AGENTS.md`, `SPEC.md`, the four `*/AGENTS-snippet.md`, `docs/CONVENTIONS.md`, `CONTRIBUTING.md`, `SECURITY.md`, `docs/AGENT-NEUTRALITY.md`, `docs/PLATFORMS.md`, `claude/CAPABILITIES.md`, `docs/AGENT-COMPAT.md`, `docs/EXTERNAL-AGENTS.md`, `docs/WORKTREES.md`, `docs/VISION.md`

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — N/A: the rule lives in the pass file

**Final Summary:**

`/ft-audit context` pass 5 now reports leftover starter notes and says whether to retire each or restore its row. Adopters get it at their next `/ft-update` after a release. `touches:` matches the diff. No `drift-checks.sh` check (operator's call).

**Archived:** 2026-12-06
