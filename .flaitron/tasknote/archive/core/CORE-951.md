---
title: audit-repo-audited-head
status: completed
tags: [skill, audit-repo]
created: 2026-12-11
due:
related-tasks: []
touches:
  - claude/skills/ft-audit-repo/SKILL.md
  - .flaitron/PLAN.md
---

# CORE-951 | audit-repo-audited-head

[← PLAN.md](../PLAN.md) · ✅ Completed

## 🎯 Goal

`/ft-audit-repo` records the commit it actually audited — captured before any reading — so an adopter can stamp an audit register with it, not just with the later filing commit.

## ✅ Acceptance

- [x] §1 captures the audited HEAD (short SHA, `-dirty` when the tree carries uncommitted changes) before the gates or any other read — `grep -q 'Capture the audited HEAD' claude/skills/ft-audit-repo/SKILL.md`
- [x] §6 Summary names the audited SHA — `grep -q '1. \*\*Summary\*\* — `audited <audited-sha>`' claude/skills/ft-audit-repo/SKILL.md`
- [x] Each filed epic parent's Discovery stamp carries the audited SHA — `grep -q 'Discovery supplied by audit-repo YYYY-MM-DD at <audited-sha>' claude/skills/ft-audit-repo/SKILL.md`
- [x] The hand-off names both SHAs, and the zero-milestone path still names the audited one — `grep -q 'audited <audited-sha> · committed <sha>' …` + `grep -q 'commit; hand off with `audited <audited-sha>`' …`
- [x] Skill body stays under its context budget and drift checks pass — `bash tools/drift-checks.sh`

## 🧩 Subtasks

- [x] §1: add a step (step 2, ahead of the gates) capturing `git rev-parse --short HEAD` + dirty flag before §2 reads anything
- [x] §6 item 1 (Summary): print the audited SHA
- [x] §6 PLAN write: extend the parent-line Discovery stamp with `at <sha>`
- [x] §6 post-stage / §7 hand-off: `audited <sha> · committed <sha>`; zero-milestone path still prints `audited <sha>`
- [x] Run drift checks

## 🔗 Related

- None — origin is a 2026-12-11 multi-repo audit (adopter-side register stamping).

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** The skill hands back only `committed <sha>`, which is the filing commit (HEAD moved by the skill itself), not the commit the map and sweep read. No existing wording records the audited commit (`grep 'rev-parse' claude/skills/ft-audit-repo/` → none).

- [x] Read relevant source files — `claude/skills/ft-audit-repo/SKILL.md` in full (11,776 bytes).

- [x] **Best Practices Review** — N/A: prose contract edit in one skill body, no module boundary.

- [x] **Archive skim** — `archive/core/` (confirmed against README table row `CORE-*` → `archive/core/`) hits for `ft-audit-repo`: CORE-814 (frontier example wording), CORE-824 (ledger figure refreshed at release — the `docs/CONTEXT-BUDGET.md` §"Skill bodies" ledger is a release-time refresh, so this task leaves it alone), CORE-919.N / CORE-775.N (confirm the "Discovery supplied by audit-repo" parent stamp is what `.N` audits read). Nothing load-bearing against the change.

- [x] **Drift check** — PLAN line matches; `Discovery supplied by audit-repo YYYY-MM-DD.` and the `committed <sha>` hand-off appear only in this skill (other `committed <sha>` sites belong to other skills, out of scope). Budget cap for `claude/skills/*/SKILL.md` is 33,000; body at 11,776, ample headroom.

- [x] Asked clarifying questions — operator chose "Summary + filed rows": the skill proposes no separate register row; the filed epic parents are the only rows it proposes, so their Discovery stamp carries the SHA. No new pasteable register-row contract.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared

**Discovery Notes:**

- Capture point matters: HEAD must be read in §1 before any reading, because the §6 filing commit moves it. A dirty tree means HEAD is not exactly what was read, so flag it (`<sha>-dirty`) rather than pretend.
- Scope stays in `ft-audit-repo`; the parameterized `/ft-audit` has the same shape but the PLAN line names only audit-repo.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended the skill's existing hand-off (`committed <sha>`) and parent-line Discovery stamp; the HEAD capture follows `ft-update`'s "record entry HEAD" shape (`git rev-parse`). No new shape.

- [x] **Minimal refactor gate** — no refactor; renumbering §1 steps 3–5 and the §2 "§1 step 3" cross-reference follow from the inserted step.

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — N/A: prose contract, no executable code; acceptance greps cover it.

**Implementation Notes:** One file, `claude/skills/ft-audit-repo/SKILL.md`: new §1 step 2 (capture `git rev-parse --short HEAD`, `-dirty` suffix on a non-empty `git status --porcelain`); §6 Summary leads with `audited <audited-sha>`; parent stamp → `Discovery supplied by audit-repo YYYY-MM-DD at <audited-sha>.`; zero-milestone path and §7 hand-off name `audited <audited-sha>` (plus `committed <sha>` when a filing commit landed). Placeholder named `<audited-sha>` to keep it distinct from the filing `committed <sha>`. Body 11,776 → 12,266 bytes (cap 33,000); the §"Skill bodies" ledger figure is a release-time refresh (CORE-824), left for `/ft-release`.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — N/A: markdown only; drift checks are the suite.

- [x] Ran lint/type-check on changed code — `bash tools/drift-checks.sh` → 0

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Asked the user for visual confirmation — N/A: no frontend.

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

- `grep -q 'Capture the audited HEAD' …` → 0
- `grep -q '1. \*\*Summary\*\* — `audited <audited-sha>`' …` → 0
- `grep -q 'Discovery supplied by audit-repo YYYY-MM-DD at <audited-sha>' …` → 0
- `grep -q 'audited <audited-sha> · committed <sha>' …` → 0
- `grep -q 'commit; hand off with `audited <audited-sha>`' …` → 0
- `grep -q 'gate results from §1 step 3' …` → 0 (cross-reference follows the renumber)
- `bash tools/drift-checks.sh` → 0
- External review (general-purpose subagent, diff-only): **blocker**: the capture sat after the §1 gate runs, which can dirty the tree (coverage, caches) and add a false `-dirty`. Fixed: moved it to step 2, ahead of the gates. **Notes** (all fixed): (a) `<sha>` named two values, so the audited one is now `<audited-sha>`; (b) the zero-milestone hand-off now says so explicitly; (c) the ledger byte figure is stale but refreshed at release (CORE-824 precedent), so it is left alone.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — no change: no AI-referenced doc restates the audit-repo hand-off or the parent stamp (`grep` over `docs/MIGRATION.md`, `README.md`, `docs/GLOSSARY.md` → none); no external `§1 step N` reference to this skill.

- [x] Closed — Acceptance ticked, YAML `status: completed`, PLAN.md line → `Completed 2026-12-11.` stub at the top of `## Completed` (`## Low` keeps FE-157), tasknote moved to `.flaitron/tasknote/archive/core/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — N/A

**Final Summary:** `/ft-audit-repo` now captures the audited HEAD (`<audited-sha>`, `-dirty` when the tree is dirty) at §1 step 2, before the gates run, and carries it through the Summary, every filed epic parent's Discovery stamp, and the hand-off (`audited <audited-sha> · committed <sha>`). An adopter's audit register can now be stamped with the commit the audit read. Changed: `claude/skills/ft-audit-repo/SKILL.md`, `.flaitron/PLAN.md` (+ this archived note). `touches:` matches the diff. No refactors. Maintainability: one clearly named placeholder, no new output contract.

**Archived:** 2026-12-11
