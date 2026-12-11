---
title: context-budget-why-cells
status: completed
tags: [context-budget, docs]
created: 2026-12-11
due:
related-tasks: [CORE-EPIC-950, CORE-950.2, CORE-950.N, CORE-662, CORE-891, CORE-537]
touches:
  - docs/CONTEXT-BUDGET.md
---

# CORE-950.3 | context-budget-why-cells

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[CORE-EPIC-950]]

## 🎯 Goal

Cut `docs/CONTEXT-BUDGET.md` to its current rationale — the "Why this number" cells, the Cap history table, and §"Ledger"'s per-cut re-measurement narratives — with a `git log -p` pointer for the history, so the file is ≤ 30,000 bytes and every drift check still passes.

## ✅ Acceptance

- [x] File at or under 30,000 bytes — `test "$(wc -c < docs/CONTEXT-BUDGET.md)" -le 30000`
- [x] Every Budgets row keeps its surface and cap, and the four `NEAR CAP at N%` markers survive — `bash tools/drift-checks.sh context_budget` → 0, with the same NEAR CAP output as before the edit (diffed)
- [x] Ledger figures and the stamp are unchanged (current numbers kept, only history cut) — `judgment` on the diff: no figure in the four ledger subsections changes
- [x] History is pointed to, not restated — `grep -c 'git log -p' docs/CONTEXT-BUDGET.md` ≥ 1, and `grep -c 'Re-measured at' docs/CONTEXT-BUDGET.md` → 0
- [x] Every heading other files cite still exists — `grep -q '^## Budgets$' && grep -q '^## Ledger$' && grep -q '^### Large reference docs$'` (plus all §"…" citations Pair Q checks)
- [x] Full drift suite and its self-test green — `bash tools/drift-checks.sh` → 0; `node --test tools/drift-checks.test.mjs` → 0

## 🧩 Subtasks

- [x] Capture the pre-edit `context_budget` output as a baseline
- [x] Rewrite the Budgets "Why this number" cells to current rationale (keep surface, cap, NEAR CAP markers)
- [x] Replace the Cap history table with a pointer paragraph
- [x] Cut §"Ledger" cold-start, lazy-module and skill-body re-measurement narratives to current figures plus a replace-in-place rule and `git log -p` pointer
- [x] Trim any remaining history-only prose the byte target still needs, keeping the decisions (exemptions, band, enforcement)
- [x] Run `context_budget`, the full drift suite, and the drift self-test

## 🔗 Related

- [[CORE-EPIC-950]] — parent epic (budget-ledger-diet)
- [[CORE-950.2]] — sibling; left this file to this task
- [[CORE-950.N]] — epic audit
- [[CORE-662]] — first collapse of these cells into `## Cap history`
- [[CORE-891]] — `NEAR CAP at N%` cell marker that `context_budget` parses
- [[CORE-537]] — PLAN.md band decision the Ledger keeps

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Re-scope
  **Rationale:** At HEAD `cf74a97a` the file is 51,265 bytes. The two named surfaces — Budgets rows (~7,959) and Cap history (~7,234) — can give back at most ~11–12k even cut to the bone, landing ~39–40k, not ≤ 30,000. §"Ledger" carries ~19.3k of per-cut "Re-measured at …" delta narrative (cold start ~8.5k, lazy modules ~7.7k, skill bodies ~3.1k), the same release-time-history theme the epic names. Operator chose to widen scope to that narrative and keep the 30,000 target; PLAN line rewritten to match.

- [x] Read relevant source files — `docs/CONTEXT-BUDGET.md` (whole), `tools/drift-checks.sh` `context_budget` (L104–176), `tools/drift-checks.test.mjs` context_budget seeds (L50–55, L585–632), `claude/skills/ft-release/step-7.1-standing-checks.md` L139–207 (ledger refresh), every `CONTEXT-BUDGET.md §"…"` citation in the repo.

- [x] **Best Practices Review** — N/A for code boundaries (doc-only). Doc constraint: "every number lives here and is restated nowhere" — the cut removes history, not current caps or current ledger figures, so the doc stays the single source.

- [x] **Archive skim** — area `core` confirmed against README §"Archive layout". 250 archived notes mention the file (almost all a re-measure line each), so the skim went by the decisions the doc itself cites rather than a probe: CORE-662 (moved cell history into `## Cap history`; this task finishes that move to `git log -p`), CORE-891 (`NEAR CAP at N%` in the Why cell is parsed — four rows carry one: ft-release body 97, procedures 97, snippet 97, probe 98), CORE-537 (PLAN.md band — "do not correct the band"; keep the reasoning), CORE-670.4 (large reference docs exempt by name; keep the decision and the watched-section figures).

- [x] **Drift check** — PLAN line matches the Budgets/Cap history state; its byte target does not fit its named scope (Re-scope above). `context_budget` parses only `^\| \`surface\` \| N,NNN \|` rows between `## Budgets` and `## Known over budget`, plus `NEAR CAP at N%` in the third column; the self-test seeds the first non-glob row. Citations from other files: §"Budgets" ×4, §"Ledger", §"Large reference docs" — keep those headings. `step-7.1` refresh is "mechanical substitution" plus a stamp; it never asks for appended deltas, so dropping them needs no skill edit.

- [x] Asked clarifying questions — operator: widen to the Ledger history (keep ≤ 30,000); Cap history becomes a pointer paragraph, table deleted.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

- Keep in each Why cell: what the surface is, why it is budgeted (if lazy or a template), the sizing rule (file + ~1.5 units, or the specific unit), and any NEAR CAP marker. Drop: task-by-task resize narrative, commit-count samples.
- Ledger keeps: the stamp, the cold-start sum and its inputs, the four subsection figures, the PLAN band reasoning, the "lazy fragments" rationale, the large-doc exemption. Add one rule: the release refresh replaces figures in place; deltas live in `git log -p`.
- Size estimate: ~1 file, net about −21k bytes (rename-aware n/a).

Discovery landed Re-scope (Ledger history added to scope; PLAN line rewritten) → fire 🛠️.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended an existing pattern or justified a new shape — finishes [[CORE-662]]'s move (history out of the cells) by taking it to `git log -p`, the pointer the doc's own Cap history footer already named; cell shape (role · why budgeted · sizing rule · NEAR CAP marker) kept

- [x] **Minimal refactor gate** — refactored only for Acceptance or touched-path coherence; deferred unrelated cleanup — Precedence, Not budgeted, Why byte budgets, PLAN band, How enforced, and Not-on-sweep sections kept verbatim; only history was cut

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — N/A: doc-only; `context_budget` and its self-test already cover the parsed surface

**Implementation Notes:**

- 51,265 → 21,459 bytes. Budgets rows 41–56 rewritten to current rationale (dropped: per-task resize narrative, commit-window samples, current-size restatements that drift, e.g. preamble's "476 left"). Cap history table (~7.2k) → one paragraph. Ledger: cold-start delta chain (L161–272, ~8.5k) → one sentence plus a "measure every row together" rule; lazy-module re-measure chain (L314–419) and its split archaeology (L421–447) → one rationale paragraph; skill-body re-measure chain (L455–495) and retired-skills paragraph (L497–503) dropped; large-doc older readings dropped. Added "Replace, don't append" so the next `/ft-release` refresh doesn't regrow the chain.
- Known over budget: dropped the CORE-535.5 history sentence; kept the self-liquidating rule.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — `bash tools/drift-checks.sh context_budget`

- [x] Ran lint/type-check on changed code — N/A: markdown only; `final_newline` and Pair Q in the full drift suite cover it

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Asked the user for visual confirmation (`👁️ **CONFIRM**` on its own line) — N/A: no rendered surface

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

Receipt (final tree):
- `test "$(wc -c < docs/CONTEXT-BUDGET.md)" -le 30000` → 0 (21,867)
- `bash tools/drift-checks.sh context_budget` → 0; `diff` against the pre-edit capture → identical (`context_budget ok`); `grep -c 'NEAR CAP at [0-9]*%'` → 4; Budgets surface/cap pairs diffed before/after → identical
- Ledger current figures (46 surface/figure tokens across the five subsections, plus the cold-start sum inputs) diffed before/after → identical
- `grep -c 'git log -p'` → 2; `grep -c 'Re-measured at'` → 0
- heading checks → 0; every `#` heading diffed before/after → identical
- `bash tools/drift-checks.sh` → 0; `node --test tools/drift-checks.test.mjs` → 52 pass, 0 fail
- Duplication / dead text / stale docs: none; `git grep` finds no live citer of the removed Cap history table or re-measure lines.

External review — `/code-review medium` over this file's uncommitted diff only (forked, non-author). Two findings, both **important**, both fixed in Phase 2 and re-verified above:
1. The new Lazy-modules paragraph said a split module "takes a row with it", which is false for the [[CORE-535.3]] narrow-use splits, and it dropped the real guard, lowering the source's cap ([[CORE-607]]). Rewritten: lower the source's cap by what moved; three splits kept a row, the narrow-use and reference splits did not.
2. "Sized to the file plus ~1.5 units" lost its sizing-time anchor (false today for `gate-postures.md`, `post-closure.md`, `ft-task/SKILL.md`), and the gate-postures trim-first rule was dropped. Every sizing clause now reads "at its last re-size … the file then plus", and gate-postures restores "under one unit is left now, so the next substantial posture edit trims or extracts before this cap raises".

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update — no change for all 17 entries (`README.md`, `AGENTS.md` — its "per-file byte budgets, enforced in CI and at release" line still holds, `SPEC.md`, `docs/MIGRATION.md`, the three `AGENTS-snippet.md`, `docs/CONVENTIONS.md` — its §"Budgets" citation still resolves, `CONTRIBUTING.md`, `SECURITY.md`, `docs/AGENT-NEUTRALITY.md`, `docs/PLATFORMS.md`, `claude/CAPABILITIES.md`, `docs/AGENT-COMPAT.md`, `docs/EXTERNAL-AGENTS.md`, `docs/WORKTREES.md`, `docs/VISION.md`); `step-7.1-standing-checks.md`'s refresh ("mechanical substitution" plus the stamp) already matches the new "Replace, don't append" rule

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — anything the always-loaded layer (AGENTS.md / README §AI-referenced docs) should carry? `N/A` or the line — N/A: the "Replace, don't append" rule lives in the doc the release refresh edits, which is where it is read

**Final Summary:**

`docs/CONTEXT-BUDGET.md` went from 51,265 to 21,867 bytes, under the 30,000 target. The cut was history only. Every Budgets surface, cap and `NEAR CAP at N%` marker is the same, and so is every current Ledger figure and the stamp. Cut: the per-task resize narrative in the "Why this number" cells, the Cap history table (now a `git log -p` pointer paragraph), and §"Ledger"'s per-cut "Re-measured at" chains. The cell rationale now names each row's sizing anchor ("at its last re-size … the file then plus"). A new "Replace, don't append" rule stops the release refresh from regrowing the chains. Scope was widened at Discovery (operator-confirmed) to include the Ledger narratives, because the two surfaces the row named could not reach 30,000 on their own; the PLAN line was rewritten to match. The external review caught two important misstatements in the rewritten rationale, and both were fixed. `touches:` reconciliation: declared `docs/CONTEXT-BUDGET.md`; also changed `.flaitron/PLAN.md` (Re-scope rewrite plus closure stub, a workflow file). Maintainability: the doc is now a fifth of the per-task-history weight it carried, and each cell states only what governs the next edit.

**Archived:** 2026-12-11
