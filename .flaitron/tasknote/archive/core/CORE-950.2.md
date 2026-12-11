---
title: open-epic-headroom
status: completed
tags: [context-budget, skills]
created: 2026-12-11
due:
related-tasks: [CORE-EPIC-950, CORE-950.3, CORE-869.5, CORE-556.2]
touches:
  - claude/skills/ft-open-epic/SKILL.md
  - claude/skills/ft-open-epic/fan-out.md
  - docs/PLATFORMS.md
---

# CORE-950.2 | open-epic-headroom

[← PLAN.md](../PLAN.md) · 🟢 In progress · 🔗 [[CORE-EPIC-950]]

## 🎯 Goal

Move the M>1-only `## 🌳 Fan-out` instructions out of `claude/skills/ft-open-epic/SKILL.md` into a lazily-read fragment so the body drops below its 95% NEAR CAP line (31,350 of 33,000), with no behavior change.

## ✅ Acceptance

- [x] `context_budget` prints no NEAR CAP line for `ft-open-epic/SKILL.md` and still passes — `bash tools/drift-checks.sh context_budget | grep -c 'NEAR CAP  claude/skills/ft-open-epic/SKILL.md'` prints `0`, and the check exits 0
- [x] The new fragment exists and the body reads it only when M>1 — `test -f claude/skills/ft-open-epic/fan-out.md && grep -q 'fan-out.md' claude/skills/ft-open-epic/SKILL.md`
- [x] No behavior change: the moved Fan-out placeholder block and fill rule are carried verbatim in the fragment — `grep -q 'Fan-out fill (when M>1)' claude/skills/ft-open-epic/fan-out.md && grep -q 'Leave the rows blank at scaffold' claude/skills/ft-open-epic/fan-out.md` (plus `judgment` on the diff: wording moved, not rewritten)
- [x] Every fragment roster names the new file — `grep -q 'fan-out.md' docs/PLATFORMS.md`
- [x] Full drift suite green — `bash tools/drift-checks.sh` → 0

## 🧩 Subtasks

- [x] Write `claude/skills/ft-open-epic/fan-out.md` with the Step 5 placeholder injection and the Step 7 fill rule, verbatim
- [x] Replace both blocks in `SKILL.md` with M>1 Read pointers; add the fragment to the Step 0 SKILL_DIR list
- [x] Add the fragment to `docs/PLATFORMS.md`'s lazy-fragment roster
- [x] Run `context_budget`, the full drift suite, and the drift self-test

## 🔗 Related

- [[CORE-EPIC-950]] — parent epic (budget-ledger-diet)
- [[CORE-950.3]] — sibling; owns `docs/CONTEXT-BUDGET.md`, so this task leaves that file alone
- [[CORE-869.5]] — predecessor trim of this same body (32,967 → 30,711)
- [[CORE-556.2]] — precedent: lazy-fragment extraction as the remedy over raising a cap

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** `bash tools/drift-checks.sh context_budget` at HEAD `75a51478` prints `NEAR CAP  claude/skills/ft-open-epic/SKILL.md  31590 of 33000 (95%)` — the exact state the row describes. The near line is 95% of 33,000 = 31,350, so ≥241 bytes must leave the body.

- [x] Read relevant source files — `claude/skills/ft-open-epic/SKILL.md` (whole), its three fragment headers, `tools/drift-checks.sh` `context_budget` (lines 105–160), `docs/CONTEXT-BUDGET.md` glob row and §"Skill bodies", `SPEC/epic.md` §"Fan-out", `docs/PLATFORMS.md` L310.

- [x] **Best Practices Review** — The extraction must be genuinely lazy: `docs/CONTEXT-BUDGET.md`'s `preamble.md` row says "a fragment that loads every run is body by another name", so an every-run block (the Step 5 Goal/Acceptance/Subtasks scaffold, Step 7's candidacy paragraphs) would meet the cap by moving bytes. The Fan-out material is the one remaining conditional block (M>1 only) not already extracted, and it is one concept spread over two steps — a coherent fragment like `step-5.5-deep-prepass.md`, which likewise carries a Step 5 scaffold injection. The Step 8 Fan-out check stays in the body: it also asserts the M=1 case (no heading), which runs without the fragment.

- [x] **Archive skim** — area `core` confirmed against README §"Archive layout". Hits for `ft-open-epic/`: CORE-945 (added `step-1.5-starter-source.md`; updated `docs/PLATFORMS.md` fragment list — so that list is the roster to update), CORE-869.5 (prior trim of this body; kept Pair O/N/J/M surfaces), CORE-556.2 (extraction precedent; fragment's header names its loader), CORE-781 / CORE-778.4 / CORE-815.4 / CORE-934 (unrelated wording edits). Codex wrapper `codex/skills/ft-open-epic/SKILL.md` is pointer-only into the claude body (CORE-781), so it needs no edit.

- [x] **Drift check** — PLAN line's "31,590 of 33,000" matches HEAD exactly. `git grep step-5.5-deep-prepass` finds the fragment roster only in the body's Step 0 and `docs/PLATFORMS.md` L310 (`claude/CAPABILITIES.md` names only the `--deep` fragment by its own row; no general roster). No drift check greps the Fan-out text inside this skill (`tools/drift-checks.sh` mentions `ft-open-epic` only in the guard-paragraph roster and comments). `docs/CONTEXT-BUDGET.md` §"Skill bodies" measured numbers are refreshed by `/ft-release`, and CORE-950.3 owns that file — no edit here.

- [x] No clarifications needed (--fast / --unattended). Assumptions: fragment named `fan-out.md` (cross-step, like `ft-task/micro-mode.md`); moved text kept verbatim except the minimal pointer prose; target headroom is "below the NEAR CAP line", not a specific margin.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

- Fan-out bytes in the body: Step 5 placeholder block (L169–179) ≈ 720, Step 7 fill paragraph (L221) ≈ 760. Replacing each with a short Read pointer should net ≈ 1,100 off → ≈ 30,450 (≈ 92%).
- Size estimate: ~40 lines (rename-aware)

Discovery surfaced no significant deviation → skip 🛠️.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended an existing pattern or justified a new shape — mirrors `step-5.5-deep-prepass.md` (a conditional fragment carrying a Step 5 scaffold injection, header naming its loader); cross-step name like `ft-task/micro-mode.md`

- [x] **Minimal refactor gate** — refactored only for Acceptance or touched-path coherence; deferred unrelated cleanup — moved text only; the two pre-existing M-shift gaps the review found are filed, not fixed

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — N/A: markdown instruction move; `context_budget` and its self-test already cover the measured outcome

**Implementation Notes:**

- New `claude/skills/ft-open-epic/fan-out.md` (two sections: §"Scaffold injection (Step 5)", §"Fan-out fill (Step 7)"), text carried verbatim from the body.
- `SKILL.md`: Step 0 SKILL_DIR list names the fragment; Step 5 `If M>1` now Reads it and keeps the M=1 skip sentence; Step 7's fill paragraph is a Read pointer with "(unless loaded)", which also covers the `.1` resume path and an M that grew past 1 after Step 5. Step 8's Fan-out check stays in the body (it also asserts the M=1 case).
- `docs/PLATFORMS.md` L310 fragment roster names `fan-out.md`.
- Body 31,590 → 30,741 bytes (93.2% of 33,000; NEAR CAP line is 31,350).

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — full validation set (`--unattended`): `just check`

- [x] Ran lint/type-check on changed code — inside `just check` (viz lint/typecheck, then every drift check)

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Asked the user for visual confirmation (`👁️ **CONFIRM**` on its own line) — N/A: no rendered surface (skill markdown only); no ask, no park

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

Scope guardrails (Phase 3 entry, and again after the review fix): paths = `claude/skills/ft-open-epic/SKILL.md`, `claude/skills/ft-open-epic/fan-out.md`, `docs/PLATFORMS.md`, this note — all in `touches:` or workflow paths. Size 3+13+1+1+21 = 39 lines (≤ 400; `.flaitron/` skipped).

Receipt:

- `just check` → 0 (recipe deps `test typecheck lint build`, then updater suite `ℹ tests 126 / pass 126 / fail 0`, the eight `node --check` lines, drift self-test `ℹ tests 51 / pass 51 / fail 0`, `bash tools/drift-checks.sh` all ok)
- `bash tools/drift-checks.sh context_budget` → 0 (`context_budget ok`, no NEAR CAP lines at all); `… | grep -c 'NEAR CAP  claude/skills/ft-open-epic/SKILL.md'` → prints `0`
- `test -f claude/skills/ft-open-epic/fan-out.md && grep -q 'fan-out.md' claude/skills/ft-open-epic/SKILL.md` → 0
- `grep -q 'Fan-out fill (when M>1)' … && grep -q 'Leave the rows blank at scaffold' …` (fan-out.md) → 0
- `grep -q 'fan-out.md' docs/PLATFORMS.md` → 0
- `bash tools/drift-checks.sh` → 0 (re-run after the review fix)

External review (`/code-review medium`, this task's uncommitted diff only): no blockers; behavior-preserving confirmed (verbatim move, links resolve, "(unless loaded)" covers resume and M-grew cases, Codex wrapper unaffected). Notes:

1. pre-existing — the fill assumes a Step 5 placeholder exists, but M can grow from 1 to >1 during Discovery, leaving none to fill. Behavior change, out of this no-behavior-change scope → filed; filed CORE-952.
2. pre-existing — M dropping from >1 to 1 leaves an empty Fan-out heading that Step 8 forbids; no removal rule. Same → filed with 1; filed CORE-952.
3. nit — bold `Fan-out fill (when M>1).` label duplicates the section heading. Kept: verbatim move, and an Acceptance grep keys on it.
4. nit — the M=1 sentence inside the fragment can never apply when read, and duplicates the body. Fixed: dropped from the fragment (body keeps it).

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update — `README.md` no change · `AGENTS.md` no change (repo layout names `claude/` skills, not fragments) · `SPEC.md` no change · `docs/MIGRATION.md` no change · `claude/AGENTS-snippet.md` no change · `codex/AGENTS-snippet.md` no change (Codex wrapper is pointer-only) · `grok/AGENTS-snippet.md` no change · `docs/CONVENTIONS.md` no change · `CONTRIBUTING.md` no change · `SECURITY.md` no change · `docs/AGENT-NEUTRALITY.md` no change · `docs/PLATFORMS.md` updated (lazy-fragment roster, in scope) · `claude/CAPABILITIES.md` no change (its `--deep` row names only the deep fragment) · `docs/AGENT-COMPAT.md` no change · `docs/EXTERNAL-AGENTS.md` no change (no stable-surface row moved) · `docs/WORKTREES.md` no change (its table names `/ft-open-epic` when M>1, still true) · `docs/VISION.md` no change. No out-of-scope drift to file.

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — anything the always-loaded layer (AGENTS.md / README §AI-referenced docs) should carry? `N/A` or the line — N/A

**Final Summary:**

Moved `/ft-open-epic`'s M>1-only `## 🌳 Fan-out` instructions (the Step 5 placeholder and the Step 7 fill rule) into a new lazy fragment, `claude/skills/ft-open-epic/fan-out.md`, so the skill body drops from 31,590 to 30,741 bytes (93.2%) and `context_budget` prints no NEAR CAP line at all.

- **Changed:** `claude/skills/ft-open-epic/SKILL.md` (+3 / −13: Step 0 fragment list, Step 5 and Step 7 Read pointers), `claude/skills/ft-open-epic/fan-out.md` (new, 21 lines, verbatim text minus one M=1 sentence that could never apply when the fragment is read), `docs/PLATFORMS.md` (+1 / −1, fragment roster).
- **Verification:** `just check` → 0 (updater 126/126, drift self-test 51/51, viz gate, every drift check); Acceptance greps → 0; `context_budget` → 0 with zero NEAR CAP lines. External review: no blockers, two pre-existing notes filed as [[CORE-952]] (`/ft-file-task --unattended`, Low, rides this commit), two nits (one fixed, one kept for the verbatim move).
- **Refactors:** none beyond the move. The extracted block is conditional (M>1), so the cap is met by deferring load, not by relocating every-run bytes (`docs/CONTEXT-BUDGET.md` `preamble.md` row's "body by another name").
- **Docs:** `docs/PLATFORMS.md` updated; all other swept entries no change. `docs/CONTEXT-BUDGET.md` §"Skill bodies" measured figure (31,590) left for `/ft-release`'s refresh and CORE-950.3, which owns that file.
- **`touches:` reconciliation:** `git diff --name-only` + untracked = the three declared paths plus this note — exact match.
- **Maintainability:** ~850 bytes of headroom over the near line restored, about two-thirds of one substantial-edit unit; the next substantial edit to this body still extracts.

unattended-candidates: CORE-952

**Archived:** 2026-12-11
