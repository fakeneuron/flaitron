---
title: cursor-support-status audit
status: completed
tags: []
created: 2026-12-10
due:
related-tasks: [CORE-EPIC-948, CORE-948.1, CORE-948.2, CORE-948.3]
# Optional planning keys — omit when absent (SPEC.md §Tasknote frontmatter).
# Omitted means undeclared, not "touches nothing" / "safe with everyone".
# touches:
#   - path/or/glob
# blocked-by:
#   - TASK-ID
# parallel-safe-with:
#   - TASK-ID
# supersedes:
#   - TASK-ID
---

# CORE-948.N | cursor-support-status audit

[← PLAN.md](../../../PLAN.md) · ✅ Completed · 🔗 [[CORE-EPIC-948]]

## 🎯 Goal

Verify the completed `CORE-EPIC-948` (`cursor-support-status`) cohort sits coherently in the codebase: cumulative doc-drift sweep across `.flaitron/tasknote/README.md` §"AI-referenced docs", naming/style consistency across the cohort's deliverables, and a child row filed for any miss.

## ✅ Acceptance

- [x] Cohort coherence inventory: each implementation child's deliverables read against the others (naming consistency, style parity, no contradictory cross-refs)
- [x] No regressions surfaced in earlier-shipped cohort children's surfaces
- [x] Audit findings recorded in Implementation Notes; each miss filed as an open child row of `CORE-EPIC-948` (Step 5), landing in the audit's closure commit — no misses, so no rows filed
- [x] Single `feat: CORE-948.N — audit CORE-EPIC-948` (or `chore: ...` if no code edits land) commit lands — `chore:` (no code edits)
- [x] PLAN.md line for `CORE-948.N` flipped to stub form `Completed YYYY-MM-DD.`
- [x] Tasknote moved to `.flaitron/tasknote/archive/core/CORE-948.N.md`

## 🧩 Subtasks

- [x] Inventory cohort children's archived tasknotes — read each implementation child's Final Summary + Implementation Notes; capture deliverables in Discovery Notes
- [x] Walk `.flaitron/tasknote/README.md` §"AI-referenced docs" entries — cumulative doc-drift sweep
- [x] Cohort coherence pass — naming consistency, style parity, no contradictory cross-refs across the cohort's deliverables
- [x] Surface audit findings in Implementation Notes; file each miss as an open child row (Step 5)
- [x] Phase 4: flip `CORE-948.N` PLAN line to stub form + archive tasknote

## 🔗 Related

- [[CORE-EPIC-948]] — parent epic (three-agent support)
- [[CORE-948.1]] — Discovery; scoped the two implementation children
- [[CORE-948.2]] — removed Cursor selection, detection, and updater reconciliation
- [[CORE-948.3]] — removed the `cursor/` bundle and aligned docs, release dogfood, and drift checks; absorbed CORE-949

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md — parent `CORE-EPIC-948` open in its priority section; `.1`, `.2`, `.3` all `[x]`; `.N` is the reserved audit child.

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** Operator invoked `/ft-close-epic CORE-948.N`; pre-flight passed (clean tree, no open siblings). Cohort state: `.1` closed 2026-12-08, `.2` and `.3` closed 2026-12-10. No early-audit decision.

- [x] Read relevant source files — the three archived cohort notes, then HEAD state of `install.sh`, `tools/update-adopters/wiring.mjs`, `claude/AGENTS-snippet.md` derived-surface table, `claude/skills/ft-release/step-7.1-standing-checks.md`, `docs/AGENT-COMPAT.md` matrix, `docs/PLATFORMS.md` section headings, and a fresh residual `git grep -n -i cursor`.

- [x] **Best Practices Review** — N/A: verification pass, no new code surface.

- [x] **Archive skim** — self-referential (cohort notes are the archive entries); [[CORE-948.1]] already traced the non-cohort precedents ([[CORE-438.4]], [[CORE-456.2]], [[CORE-851]], [[CORE-868.2]], [[CORE-947]]).

- [x] **Drift check** — every path the cohort touched still exists at HEAD (`20d244e8`) except the deliberately deleted `cursor/`; the `.N` PLAN row matches the scope [[CORE-948.1]] filed.

- [x] No clarifications needed. Assumptions: [[CORE-948.3]]'s Testing Notes residual classification is the baseline (per its Learnings line); history files (`docs/VERSION-HISTORY.md`, `docs/HARNESS-SURVEY.md`, tasknote archive, `PLAN-ARCHIVE.md`) are out of scope.

- [x] Subtasks above populated with ordered steps; YAML `touches:` omitted — no file deliverable beyond workflow paths.

**Discovery Notes:**

Cohort deliverables:

- [[CORE-948.1]] — Discovery: deep pre-pass (constitution / spec / clarifications), filed `.2` and `.3` with the installer-anchor boundary (internal mappings leave with the bundle).
- [[CORE-948.2]] — `install.sh` selection/detection/global lookup, `tools/install.test.sh` §7/7a, `tools/update-adopters/wiring.mjs` surface row + test, ft-adopt (Claude + Codex) and ft-update skill instructions. Filed CORE-949 for doc drift + legacy-probe question.
- [[CORE-948.3]] — deleted `cursor/`, dropped the `cursor)` installer mappings, drift-check roster + self-test fixtures, re-homed the skill-frontmatter YAML rule to MIGRATION §1.2.1, aligned three snippets, release dogfood (SKILL, SOP, mirror pairs, AGENT-COMPAT, DOGFOOD), and ~13 guides; absorbed CORE-949 with "no probe" + a Grok "Leftover Cursor wiring" note.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — N/A: verification audit, no new code surface.

- [x] **Minimal refactor gate** — no refactor; no inline fixes needed.

- [x] Implemented the minimal solution — verification walk; findings below.

- [x] Updated/added tests for non-trivial behavior — N/A, no code edits.

**Implementation Notes:**

Coherence inventory against the `.N` row's four axes:

- **Installation** — `install.sh` `agent_snippet` / `agent_dir` / `FLAITRON_AGENTS` allow-list name exactly `claude | codex | grok`; the unknown-agent message reads `(use claude, codex, grok)`; no `.cursor` probe remains. Each supported agent has a snippet (`claude/`, `codex/`, `grok/AGENTS-snippet.md`) and a `docs/PLATFORMS.md` worked example.
- **Updater wiring** — `WIRING_SURFACES` holds exactly the claude / codex / grok rows; the tests' `.cursor` fixtures (lines ~1505, ~1959, ~2179) assert the updater neither creates nor touches it.
- **Release dogfood** — `docs/AGENT-COMPAT.md` matrix rows are Claude Code / Grok Build / Codex CLI; `/ft-release` SKILL, SOP, `docs/DOGFOOD.md` carry no Cursor reference.
- **Documentation** — `claude/AGENTS-snippet.md` derived-surface table (four rows: codex, grok, MIGRATION §1.6, ft-adopt Steps 7–8) and "three platform blocks" prose agree with `snippet_roster_parity`'s roster and `/ft-release` §7.1's "three platform snippets". Remaining "four" hits in the tree (`SECURITY.md` CI jobs, §7.1 four commands, AGENT-NEUTRALITY four sites, drift-checks comment) are unrelated counts.

Residual `git grep -n -i cursor` re-run against [[CORE-948.3]]'s baseline: every hit falls in a baseline class — epic's own PLAN rows; Grok vendor compat fact (MIGRATION:98, PLATFORMS:393, grok snippet "Leftover Cursor wiring"); `.gitignore` user-owned note; `skill_frontmatter_yaml` history comment; installer/updater non-support regressions; UPGRADING v5→v6 flowtron re-point loop; non-platform senses (viz CSS, loop variable, DB cursor). No new or unclassified hit.

Cross-refs: `.2` filed CORE-949 → `.3` absorbed it (Merge, row dropped) with the operator's "no probe" decision; `.2`'s reviewer note on `~/.cursor/skills` shadowing and `.3`'s reviewer note are the same question, closed by the same decision. No contradiction.

- Coherence findings: no inconsistencies surfaced.
- Inline fixes: none.
- Misses filed as child rows: none.
- Open hand-offs: none deferred (the only cohort deferral, CORE-949, was absorbed and its decision taken).

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — N/A for audit edits (markdown only); ran the full validation set anyway as regression evidence for the cohort.

- [x] Ran lint/type-check on changed code — N/A, markdown only; `just check` covers drift and budgets.

- [x] **Verification receipt** — commands below.

- [x] **External review** — N/A: no code or contract edits; the audit's only writes are its own tasknote and PLAN rows.

- [x] (frontend) Asked the user for visual confirmation — N/A, no rendered surface.

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

Receipt (at HEAD `20d244e8`):

- `just check` → 0 (viz test/typecheck/lint/build, updater suite + `node --check` roster, drift self-test, every `tools/drift-checks.sh` check incl. `snippet_roster_parity ok`)
- `shellcheck -s sh install.sh tools/install.test.sh` → 0
- `sh tools/install.test.sh install.sh` → 0 (ALL PASS)
- `git grep -n -i cursor` (excluding archive, `PLAN-ARCHIVE.md`, `viz/package-lock.json`, `VERSION-HISTORY.md`, `HARNESS-SURVEY.md`) → every hit classified above (`judgment`)

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry (table below)

- [x] Closed — Acceptance ticked, YAML `status: completed`, PLAN.md line → `Completed 2026-12-10.` stub nested under the parent; parent flip runs in the post-closure pre-step; tasknote moved to `.flaitron/tasknote/archive/core/`

- [x] **Evidence-based recap** drafted — no changed product files; verification receipt above; doc verdicts below

- [x] **Learnings** — N/A

| AI-referenced document | Verdict |
|---|---|
| `README.md` | No change — no Cursor support claim |
| `AGENTS.md` | No change — Repo Layout / Platform Notes name claude, codex, grok |
| `SPEC.md` | No change |
| `docs/MIGRATION.md` | No change — only Grok's vendor compat scan at §1.2 |
| `claude/AGENTS-snippet.md` | No change — derived-surface table and "three platform blocks" consistent |
| `codex/AGENTS-snippet.md` | No change |
| `grok/AGENTS-snippet.md` | No change — "Leftover Cursor wiring" note is the intended cleanup pointer |
| `docs/CONVENTIONS.md` | No change |
| `CONTRIBUTING.md` | No change |
| `SECURITY.md` | No change |
| `docs/AGENT-NEUTRALITY.md` | No change |
| `docs/PLATFORMS.md` | No change — only the Grok vendor compat row |
| `claude/CAPABILITIES.md` | No change |
| `docs/AGENT-COMPAT.md` | No change — three matrix rows |
| `docs/EXTERNAL-AGENTS.md` | No change |
| `docs/WORKTREES.md` | No change |
| `docs/VISION.md` | No change |

**Final Summary:**

The three-agent roster holds across installation, updater wiring, release dogfood, and documentation: current tooling neither provisions nor requires Cursor, every supported agent keeps documented wiring, and the residual Cursor references all match [[CORE-948.3]]'s classified baseline. No inconsistencies surfaced; no follow-up rows filed. Full validation set green at `20d244e8`.

**Archived:** 2026-12-10
