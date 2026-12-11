---
title: epic-audit-drift-line-restore-read
status: completed
tags: []
created: 2026-12-11
due:
related-tasks: [CORE-927, CORE-934]
touches:
  - SPEC/epic.md
  - claude/skills/ft-close-epic/SKILL.md
  - .flaitron/PLAN.md
---

# CORE-933 | epic-audit-drift-line-restore-read

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[CORE-927]]

## 🎯 Goal

Read the CORE-927 decay window (`f2887f37`..HEAD) against its single restore bar and either restore the `.N` audit's doc-drift Acceptance line or close the window with the line permanently dropped.

## ✅ Acceptance

- [x] Window depth meets the bar — at least 5 `.N` audits archived after `f2887f37` — `test "$(git log --format=%s f2887f37..HEAD | grep -cE 'CORE-[0-9]+\.N — audit')" -ge 5`
- [x] Each counted audit has a recorded verdict (sweep ran? any drift it missed?) — `judgment`: evidence read from the archived notes, recorded in Discovery Notes with note IDs
- [x] `SPEC/epic.md` records the window outcome, not a pending decision, and keeps its heading — `grep -q '^## Audit acceptance — cumulative doc-drift sweep$' SPEC/epic.md && ! grep -q 'restores it only if' SPEC/epic.md`
- [x] No Acceptance line returns to `/ft-close-epic` (no failure observed) — `test "$(awk '/^\*\*Acceptance \(parameterized/,/^\*\*Subtasks/' claude/skills/ft-close-epic/SKILL.md | grep -ci 'doc-drift')" -eq 0`
- [x] CI drift checks hold — `bash tools/drift-checks.sh` exits 0

## 🧩 Subtasks

- [x] Confirm window depth against the bar
- [x] Read each counted audit's doc-drift sweep and look for a missed drift or a skipped sweep
- [x] Record the verdict and update `SPEC/epic.md`'s window paragraph to the outcome
- [x] Align the one stale "windows" word in `ft-close-epic/SKILL.md`'s Phase 4 bullet
- [x] Run Acceptance commands and drift checks

## 🔗 Related

- [[CORE-927]] — predecessor: opened the window, recorded the bar and the window-start SHA
- [[CORE-934]] — renamed the SPEC heading to "cumulative doc-drift sweep" after the window opened
- [[CORE-727]] — precedent: closed a decay window by recording the outcome in the doc that carried the pending sentence

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** The row's `Blocked by decay-window depth` precondition now holds: 6 `.N` audit closures landed after `f2887f37` (CORE-931.N, 919.N, 920.N, 948.N, 949.N, 950.N) against a bar of 5.

- [x] Read relevant source files — `SPEC/epic.md` §"Audit acceptance — cumulative doc-drift sweep", `claude/skills/ft-close-epic/SKILL.md` (Step 3 Acceptance block and Phase 4 bullet), the CORE-927 archived note, and the six audit notes' sweep sections.

- [x] **Best Practices Review** — N/A: prose-only edit to a SPEC paragraph; no code or module boundary.

- [x] **Archive skim** — area `archive/core/` per the README table (not derived). [[CORE-927]] (opened the window; its note states the restore bar and that a counted audit is one archived after the window-start), [[CORE-727]] (precedent for closing a window by rewriting the doc's pending sentence to the outcome). The six `.N` audit notes are the evidence.

- [x] **Drift check** — one drift from the row: CORE-934 renamed the SPEC heading from "fixed doc-drift line" to "cumulative doc-drift sweep" after CORE-927; the row does not cite the heading, so nothing strands. The window-start `f2887f37` and the `ft-close-epic` Acceptance block (no doc-drift line) both match the row.

- [x] Asked clarifying questions OR logged "No clarifications needed" with explicit assumptions — `No clarifications needed`. Assumptions: (1) "close the window" means rewriting the SPEC paragraph to the outcome (the CORE-727 shape), not deleting the section; (2) "missed drift" is CORE-927's definition: an audit's sweep or a later task's sweep found cumulative staleness the dropped line would have caught, or an audit skipped the sweep because the line was gone.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared

**Discovery Notes:**

Window depth: `git log --format=%s f2887f37..HEAD | grep -E 'CORE-[0-9]+\.N — audit'` lists six closures — CORE-931.N (2026-11-24), 919.N (11-24), 920.N (11-24), 948.N (12-10), 949.N (12-11), 950.N (12-11).

Per-audit evidence (each note's Phase 4 "Doc-drift sweep" box and Final Summary):

- CORE-931.N — sweep ran, per-entry verdicts for every AI-referenced doc; one stale pointer outside the cohort repointed. No miss.
- CORE-919.N — sweep ran, per-entry verdicts; "no change". No miss.
- CORE-920.N — sweep ran, per-entry verdicts, plus a cross-check of the cohort's three per-task sweeps. No miss.
- CORE-948.N — sweep ran, per-entry verdict table. No miss.
- CORE-949.N — sweep ran and **caught** a doc miss the cohort's own per-task sweep left: `SECURITY.md`'s CI compromise-path list omitted the shellcheck tarball fetch 949.2 added. Fixed inline in the audit. This is the sweep working without the Acceptance line, the opposite of a miss.
- CORE-950.N — sweep ran, per-entry verdicts; "no change". No miss.

No skipped sweep: all six audits ticked the sweep box with per-entry verdicts, so the missing Acceptance line did not cause a skip. No missed drift: no commit after any of the six audits fixes cumulative doc staleness from its cohort (`git log f2887f37..HEAD` subjects scanned for fix/stale/drift/cite; the fixes there are updater-code rows the audits filed or FE work, not docs the sweep should have caught).

Verdict: no failure observed → the line stays dropped; close the window.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — [[CORE-727]]'s shape: rewrite the doc's pending window sentence to the recorded outcome, keep the heading so citers stay valid.

- [x] **Minimal refactor gate** — no refactor; the only edits are the window paragraph and one word in the Phase 4 bullet it made stale.

- [x] Implemented the minimal solution — `SPEC/epic.md` paragraph rewritten ("Windowed" → "Dropped", outcome and evidence recorded, the pending [[CORE-933]] restore sentence gone); `ft-close-epic/SKILL.md` Phase 4 bullet "windows only the Acceptance line" → "drops only the Acceptance line".

- [x] Updated/added tests for non-trivial behavior — N/A: prose only.

**Implementation Notes:**

Restore not taken: no audit skipped the sweep and none missed drift. The heading is unchanged, so the `ft-close-epic` and `docs/AGENT-NEUTRALITY.md` citers stay valid. `SPEC/epic.md` is not in the context-budget caps.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — N/A: no code changed.

- [x] Ran lint/type-check on changed code — `bash tools/drift-checks.sh` → 0.

- [x] **Verification receipt** — see Testing Notes. No duplication, dead code or stale docs: `git grep -i windowed` over `SPEC SPEC.md claude docs tools README.md` finds nothing left.

- [x] **External review** — N/A: the diff is one SPEC paragraph and one word; the facts it states (six audit closures after `f2887f37`, CORE-949.N's SECURITY.md catch) were read directly from the archived notes and `git log`.

- [x] (frontend) Asked the user for visual confirmation — N/A: no frontend.

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

- Window depth: `test "$(git log --format=%s f2887f37..HEAD | grep -cE 'CORE-[0-9]+\.N — audit')" -ge 5` → 0 (count 6)
- SPEC heading kept, pending sentence gone: `grep -q '^## Audit acceptance — cumulative doc-drift sweep$' SPEC/epic.md && ! grep -q 'restores it only if' SPEC/epic.md` → 0
- No Acceptance doc-drift line in `ft-close-epic` Step 3: the `awk … | grep -ci 'doc-drift'` count → 0 (exit 0 on `-eq 0`)
- `bash tools/drift-checks.sh` → 0

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: no change across all entries. `docs/AGENT-NEUTRALITY.md:58` cites the kept heading; `SPEC.md` and the snippets carry no text about the window (`git grep -n 'CORE-933' -- . ':!.flaitron/tasknote/archive'` now hits only this task's PLAN stub).

- [x] Closed — Acceptance ticked, YAML `status: completed`, PLAN.md line → `Completed 2026-12-11.` stub at the top of `## Completed`, tasknote moved to `.flaitron/tasknote/archive/core/`

- [x] **Evidence-based recap** drafted — see Final Summary

- [x] **Learnings** — N/A: the window's outcome is recorded in `SPEC/epic.md`; nothing for the always-loaded layer.

**Final Summary:**

Read the CORE-927 decay window: six `.N` audits archived after `f2887f37` (bar: five), and all six ran the cumulative doc-drift sweep with per-entry verdicts. None skipped it and none missed drift; CORE-949.N's sweep caught a `SECURITY.md` miss its cohort's per-task sweep left, which shows the sweep works without the Acceptance line. So the line stays dropped. `SPEC/epic.md` now records that outcome in place of the pending restore sentence, and `ft-close-epic`'s Phase 4 bullet says "drops" instead of "windows".

- Changed: `SPEC/epic.md`, `claude/skills/ft-close-epic/SKILL.md`, `.flaitron/PLAN.md`, this note.
- `touches:` reconciliation: declared = changed (plus PLAN.md and this note).
- Verification: `bash tools/drift-checks.sh` → 0.

**Archived:** 2026-12-11
