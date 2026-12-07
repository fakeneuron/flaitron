---
title: retire-promoted-starters
status: completed
tags: [starter, epic, lifecycle, spec]
created: 2026-12-03
due:
related-tasks: []
touches:
  - SPEC/starter.md
  - SPEC/epic.md
  - SPEC/plan-filing.md
  - claude/skills/ft-open-epic/SKILL.md
  - claude/skills/ft-open-epic/step-1.5-starter-source.md
  - claude/skills/ft-open-epic/step-4.5-model-gate.md
  - claude/skills/ft-file-task/starter-mode.md
  - claude/CAPABILITIES.md
  - docs/PLATFORMS.md
  - codex/skills/ft-open-epic/SKILL.md
  - templates/tasknote-starter-template.md
  - docs/GLOSSARY.md
  - .flaitron/PLAN.md
---

# CORE-945 | retire-promoted-starters

[← PLAN.md](../PLAN.md) · 🟢 In progress

## 🎯 Goal

Give a starter promoted into an epic through `/ft-open-epic` a defined retirement: `/ft-open-epic <STARTER-ID>` opens the epic under the starter's own number, replaces the starter's row, and archives the starter note in the same filing, so no `status: starter` file outlives its row.

## ✅ Acceptance

- [x] `SPEC/starter.md` §"Lifecycle" names the epic-promotion path and the retirement shape (archive as its own note, `status: completed`, a `promoted to … and retired` nav line, an `**Archived:**` stamp) — `grep -q 'promoted to' SPEC/starter.md && grep -q 'ft-open-epic <' SPEC/starter.md`
- [x] `/ft-open-epic` accepts a starter ID: the argument-hint, Step 1.5 dispatch, and a lazy fragment carry the flow (prefill, locked number, row replacement, retirement in the filing, `.1` link) — `grep -q 'STARTER-ID' claude/skills/ft-open-epic/SKILL.md && test -f claude/skills/ft-open-epic/step-1.5-starter-source.md`
- [x] The resume entry picks up a retired source starter after a Step 4.5 stop — `grep -q 'retired source starter' claude/skills/ft-open-epic/step-4.5-model-gate.md`
- [x] `SPEC/plan-filing.md` §"ID allocation" admits the one number reuse (a starter's epic) — `grep -q 'starter' <(sed -n '/^## ID allocation/,/^## Filing commits/p' SPEC/plan-filing.md)`
- [x] `SPEC/epic.md` lifecycle step 1 points at the starter path — `grep -q 'starter' SPEC/epic.md`
- [x] Context budgets and drift checks pass — `bash tools/drift-checks.sh`
- [x] The leaked-starter drift check is filed as a follow-up row ([[CORE-946]], a plain Low row; no sidequest stub needed) — `grep -q 'leaked-starter' .flaitron/PLAN.md`

## 🧩 Subtasks

- [x] Write `claude/skills/ft-open-epic/step-1.5-starter-source.md` (entry checks, Steps 2–5 deltas, retirement recipe)
- [x] Hook it into `claude/skills/ft-open-epic/SKILL.md` (description, argument-hint, Step 0 paths, intro, Step 1 scope skip, Step 1.5 bullet, Step 4/5 pointers, Notes sibling line); stay under the 33,000 glob budget
- [x] Resume entry: `step-4.5-model-gate.md` step 4 picks up the archived starter
- [x] `SPEC/starter.md` lifecycle step 4 + loaded-by line; `SPEC/epic.md` lifecycle step 1; `SPEC/plan-filing.md` §"ID allocation" carve-out
- [x] Codex wrapper description; starter template italic hint; `docs/GLOSSARY.md` starter entry
- [x] Park the leaked-starter drift-check follow-up row in PLAN.md
- [x] Run `bash tools/drift-checks.sh` and the Acceptance greps

## 🔗 Related

- [[CORE-946]] — leaked-starter check (follow-up filed here)
- [[CORE-852.1]] — precedent: a starter re-scoped into an epic under its own number

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** The gap is real at HEAD: `/ft-open-epic` takes only `<AREA>-<N>.1` and `--deep`, and none of `SPEC/starter.md`, `SPEC/epic.md`, `/ft-open-epic` or `/ft-close-epic` names a source starter. Natabula leaked six (natabula `1f62a27` cleaned them by hand). One task: a skill fragment plus contract lines, not an epic.

- [x] Read relevant source files — `SPEC/starter.md`, `SPEC/epic.md`, `SPEC/post-closure.md`, `SPEC/plan-filing.md` §"Epic parent flip" / §"ID allocation", `claude/skills/ft-open-epic/SKILL.md` + `step-4.5-model-gate.md`, `claude/skills/ft-close-epic/SKILL.md`, `claude/skills/ft-task/step-3a-promote-starter.md`, `templates/tasknote-starter-template.md`, `viz/src/ui/taskView.ts` `countStarters`, `tools/drift-checks.sh` Pairs J/M.

- [x] **Best Practices Review** — N/A: workflow-contract prose, no code module. The one structural call is extracting the new flow into a lazy fragment rather than growing the 30,737-char `ft-open-epic` body toward its 33,000 cap (`docs/CONTEXT-BUDGET.md`: "its next substantial edit extracts a lazy fragment").

- [x] **Archive skim** — `archive/core/` (1,207 notes; `CORE-*` → `archive/core/` confirmed in the README table). Load-bearing hits: **CORE-852.1** and **CORE-196** — the in-repo precedent of a starter re-scoped into an epic through `/ft-task`, with the epic taking the starter's number (`CORE-852` → `CORE-EPIC-852`) and "the plain ID retires unarchived". **CORE-836** — the `/ft-open-epic` model seam (Step 4.5) this flow must survive. No prior note covers the `/ft-open-epic` path.

- [x] **Drift check** — starter claims hold at HEAD, with two corrections. (1) The visualizer is not a live consumer of the leak: `countStarters` keys on PLAN task IDs, and the starter's row is replaced by the epic rows, so a leaked note is not counted. The harm is the active dir itself (listings, next-move reads, hand inspection). (2) The `/ft-task` Re-scope path already retires its starter (precedents above); the leak is `/ft-open-epic`-only. Natabula's six epics each reused the starter's number (`NAT-635` → `NAT-EPIC-635`, filing commit `0bf5fce0`: "Replaces the standalone NAT-635 row. Starter note stays…"), and the hand cleanup's shape is archive in place, `status: completed`, nav `🌱 Starter, promoted to NAT-EPIC-<N> and retired (filed …)`, trailing `**Archived:**`. `/ft-close-epic` needs no edit under the chosen design.

- [x] Asked clarifying questions OR logged "No clarifications needed" with explicit assumptions

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

**Resolved scoping (AskUserQuestion, 2026-12-06):**

| Question | Answer |
|---|---|
| Retire when | **At opening** — `/ft-open-epic` retires the starter in the filing that replaces its row; no stale window, cancelled epics need nothing |
| Retire shape | **Archive as its own note** — `archive/<area>/<ID>.md`, `status: completed`, `promoted to [[<EPIC>]] and retired` nav line, `**Archived:**` stamp; the `.1` links it |
| Drift check | **Park as follow-up** — a leaked-starter check is filed, not built here |

**Assumptions (stated in the question, not contested):** the source starter is an explicit argument (`/ft-open-epic <STARTER-ID>`), never detected; the epic keeps the starter's number, which is the link (no carrier field). Retiring inside the Step 4 filing — not at Step 5 — keeps the Step 4.5 stop/resume seam clean: the row and the note change together in one commit, and the resume finds the archived starter by number.

Starter context absorbed into the spec sections (default); the original is in git history at `b5ba9682`.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended an existing pattern or justified a new shape

- [x] **Minimal refactor gate** — refactored only for Acceptance or touched-path coherence; deferred unrelated cleanup

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — N/A: contract prose, no executable surface; the drift-check suite covers the new fragment's citations and Pair O trigger

**Implementation Notes:**

- **Pattern:** the new flow is a lazy SKILL fragment (`step-1.5-starter-source.md`), the same shape as `step-4.5-model-gate.md` / `step-5.5-deep-prepass.md`. It is dispatched from a Step 1.5 bullet and amends Steps 2–5 by name. The retirement recipe mirrors natabula's hand cleanup (`1f62a27`) and the `/ft-close-epic` Step 7 stamp-and-verify motion. The number reuse mirrors CORE-852 / natabula's six epics.
- **Retire in Step 4, not Step 5.** The row and the note change in one filing commit, so a Step 4.5 model-gate stop leaves a consistent tree. The resume entry (`step-4.5-model-gate.md` step 4) finds the archived starter by number.
- **Contract:** `SPEC/starter.md` lifecycle step 4; `SPEC/epic.md` lifecycle step 1 pointer; `SPEC/plan-filing.md` §"ID allocation" carve-out (the one sanctioned reuse of `N`).
- **Mirrors:** Codex wrapper description; starter template hint; `docs/GLOSSARY.md` starter entry; `claude/skills/ft-file-task/starter-mode.md` handoff note; `claude/CAPABILITIES.md` `--deep` row; `docs/PLATFORMS.md` fragment list.
- **Budget:** `ft-open-epic` SKILL.md 30,737 → 31,590 (96%, NEAR CAP warning, not a failure). The flow itself sits in the fragment; the next substantial edit to the body should trim or extract.
- **Pair O:** the fragment first used the `auto-commit = ` literal, which binds it to the filer post-stage rules; reworded to "leaves the filing uncommitted", matching SKILL.md's own phrasing.
- **Follow-up:** [[CORE-946]] filed under `## Low` (43 words).
- `/ft-close-epic` unchanged — retirement at opening leaves it nothing to do.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — `node --test tools/drift-checks.test.mjs` → 0

- [x] Ran lint/type-check on changed code — `bash tools/drift-checks.sh` → 0 (markdown-only diff; no viz or updater code touched)

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Asked the user for visual confirmation — N/A: no rendered surface

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

Receipt:

- `grep -q 'promoted to' SPEC/starter.md && grep -q 'ft-open-epic <' SPEC/starter.md` → 0
- `grep -q 'STARTER-ID' claude/skills/ft-open-epic/SKILL.md && test -f claude/skills/ft-open-epic/step-1.5-starter-source.md` → 0
- `grep -q 'retired source starter' claude/skills/ft-open-epic/step-4.5-model-gate.md` → 0
- `grep -q 'starter' <(sed -n '/^## ID allocation/,/^## Filing commits/p' SPEC/plan-filing.md)` → 0
- `grep -q 'starter' SPEC/epic.md` → 0
- `bash tools/drift-checks.sh` → 0 (re-run after review fixes; one NEAR CAP warning, see Implementation Notes)
- `grep -q 'leaked-starter' .flaitron/PLAN.md` → 0
- `node --test tools/drift-checks.test.mjs` → 0

External review: `/code-review medium` over this task's working-tree diff only. Six findings, all fixed in place:

1. (important) Priority override could leave the source section empty with no `(none)` → fragment Step 4.1 restores it; post-stage verification accepts it.
2. (important) Skipping §"ID allocation" left `<area>` unresolved → fragment Step 3 still looks it up in the README table.
3. (important) `ft-file-task/starter-mode.md` handoff note still pointed at a bare `/ft-open-epic` → now names `/ft-open-epic <ID>`.
4. (nit) Unknown-arg usage line and ask lacked the starter form → updated.
5. (nit) Step 1.5 bullet did not exclude `EPIC-` → excluded.
6. (nit) `git mv` into a missing archive folder → `mkdir -p` first.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — N/A: the rule lives in `SPEC/starter.md` and the skill; nothing for the always-loaded layer

**Final Summary:**

`/ft-open-epic <STARTER-ID>` now opens an epic-sized starter under its own number, replaces the starter's PLAN row with the epic block, and retires the starter to `archive/<area>/` in the same filing commit (`status: completed`, a `promoted to [[<AREA>-EPIC-<N>]] and retired` nav line, an `**Archived:**` stamp). A starter can no longer outlive its row, and cancelled epics need no extra step. Contract in `SPEC/starter.md` lifecycle step 4, the number-reuse carve-out in `SPEC/plan-filing.md` §"ID allocation", steps in the new `claude/skills/ft-open-epic/step-1.5-starter-source.md`.

Doc-drift sweep: `README.md` no change · `AGENTS.md` no change (the roster lists flags only) · `SPEC.md` no change · `docs/MIGRATION.md` no change · `claude/AGENTS-snippet.md` no change (flags-only roster) · `codex/AGENTS-snippet.md` no change (the wrapper description updated in `codex/skills/ft-open-epic/SKILL.md`) · `cursor/` and `grok/` snippets no change · `docs/CONVENTIONS.md` no change · `CONTRIBUTING.md` no change · `SECURITY.md` no change · `docs/AGENT-NEUTRALITY.md` no change · `docs/PLATFORMS.md` updated (fragment list) · `claude/CAPABILITIES.md` updated (`--deep` row: other positional arguments) · `docs/AGENT-COMPAT.md` no change · `docs/EXTERNAL-AGENTS.md` no change (no stable-surface row moved) · `docs/WORKTREES.md` no change · `docs/VISION.md` no change.

`touches:` reconciliation: declared and changed match. `docs/GLOSSARY.md`, `templates/tasknote-starter-template.md`, and the three mirrors are listed. `/ft-close-epic` and `SPEC/epic.md`'s closure side were dropped from the starter's survey because retirement moved to opening.

**Archived:** 2026-12-06
