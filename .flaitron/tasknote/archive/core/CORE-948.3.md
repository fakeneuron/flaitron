---
title: remove-cursor-bundle
status: completed
tags: []
created: 2026-12-10
due:
related-tasks: [CORE-EPIC-948, CORE-948.1, CORE-948.2, CORE-949]
# Optional planning keys — omit when absent (SPEC.md §Tasknote frontmatter).
# Omitted means undeclared, not "touches nothing" / "safe with everyone".
touches:
  - cursor/
  - install.sh
  - tools/drift-checks.sh
  - tools/drift-checks.test.mjs
  - claude/AGENTS-snippet.md
  - codex/AGENTS-snippet.md
  - grok/AGENTS-snippet.md
  - templates/tasknote-README.md
  - claude/skills/ft-release/
  - docs/
  - README.md
  - AGENTS.md
  - SPEC/layout.md
  - SPEC/procedures/README.md
  - SECURITY.md
  - CONTRIBUTING.md
  - .flaitron/tasknote/README.md
  - .flaitron/audit-overlay/SKILL.md
  - .gitignore
blocked-by:
  - CORE-948.2
# parallel-safe-with:
#   - TASK-ID
# supersedes:
#   - TASK-ID
---

# CORE-948.3 | remove-cursor-bundle

[← PLAN.md](../../../PLAN.md) · ✅ Completed · 🔗 [[CORE-EPIC-948]] · [[CORE-948.1]] · [[CORE-948.2]] · [[CORE-949]]

## 🎯 Goal

Remove the shipped `cursor/` bundle together with the installer's remaining Cursor mappings, and align shipped snippets, guides, templates, release dogfood, and drift checks with the three supported agents (Claude Code, Codex CLI, Grok Build), preserving historical receipts.

## ✅ Acceptance

- [x] `cursor/` is gone and `install.sh` maps no Cursor snippet or dir — `test ! -e cursor && ! grep -n -i cursor install.sh`
- [x] Installer anchors and snippet parity pass on the three remaining snippets — `bash tools/drift-checks.sh installer_anchors snippet_roster_parity`
- [x] Drift-check self-tests, the updater suite, and the installer suite pass — `node --test tools/drift-checks.test.mjs` + `node --test tools/update-adopters.test.mjs` + `sh tools/install.test.sh install.sh`
- [x] Release dogfood requires receipts from only Claude, Grok, and Codex — `! grep -n -i cursor claude/skills/ft-release/SKILL.md claude/skills/ft-release/step-5-dogfood-sop.md docs/DOGFOOD.md docs/AGENT-COMPAT.md`
- [x] Shipped snippets, templates, and current guides no longer offer or describe Cursor support. The only remaining Cursor references are Grok's vendor scan of `.cursor/skills/` and the cleanup note for leftover links — `git grep -n -i cursor` over the non-historical tree, with every remaining hit classified in Testing Notes (`judgment`: Grok's vendor fact and the historical records are correct as they stand)
- [x] [[CORE-949]] is absorbed, and its PLAN row is dropped per the SPEC "Merge" reconcile action — `! grep -q 'CORE-949\*\*' .flaitron/PLAN.md`
- [x] Full validation set is green — `just check` + `shellcheck -s sh install.sh tools/install.test.sh`

## 🧩 Subtasks

- [x] Code: delete `cursor/`; drop the `cursor)` cases in `install.sh` `agent_snippet` / `agent_dir`; drop the cursor roster line and comments in `tools/drift-checks.sh`; drop cursor from the `tools/drift-checks.test.mjs` installer-anchor fixture and re-seed the `snippet_roster_parity` case away from `.cursor/skills`
- [x] Re-home the skill-frontmatter YAML rule from `cursor/AGENTS-snippet.md` §"Forking skills" to `docs/MIGRATION.md` §1.2.1, and repoint `tools/drift-checks.sh` and `docs/CONVENTIONS.md`
- [x] Shipped snippets and templates: `claude/AGENTS-snippet.md`, `codex/AGENTS-snippet.md`, `grok/AGENTS-snippet.md` (the legacy-`.cursor/skills` note that absorbs [[CORE-949]]), `templates/tasknote-README.md`
- [x] Release dogfood: `claude/skills/ft-release/SKILL.md`, `step-5-dogfood-sop.md`, `step-7.1-mirror-pairs.md`, `docs/AGENT-COMPAT.md`, `docs/DOGFOOD.md`
- [x] Guides: `docs/PLATFORMS.md`, `README.md`, `docs/MIGRATION.md`, `AGENTS.md`, `SPEC/layout.md`, `SPEC/procedures/README.md`, `SECURITY.md`, `CONTRIBUTING.md`, `docs/AGENT-NEUTRALITY.md`, `docs/CONTEXT-BUDGET.md`, `.flaitron/tasknote/README.md`, `.flaitron/audit-overlay/SKILL.md`, `.gitignore` comment
- [x] Drop the [[CORE-949]] PLAN row (Merge)
- [x] Residual `git grep -i cursor` classification; run the full validation set

## 🔗 Related

- [[CORE-EPIC-948]] — parent epic (three-agent support)
- [[CORE-948.1]] — Discovery; scoped this child and the installer-anchor coupling
- [[CORE-948.2]] — predecessor; removed Cursor selection, kept the internal mappings for this child
- [[CORE-949]] — overlapping follow-up filed by .2 (guide drift + legacy `~/.cursor/skills` question)

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** [[CORE-948.2]] closed, which leaves the installer's `cursor)` mappings and `cursor/` as the last provisioning surface. 38 non-archive files still name Cursor. Both the row and [[CORE-949]] anticipated the merge ("unless [[CORE-948.3]] absorbs them"), and the operator confirmed it.

- [x] Read relevant source files: `cursor/` (2 files), `install.sh` `agent_snippet` / `agent_dir`, `tools/drift-checks.sh` (`installer_anchors`, `snippet_roster_parity`, `skill_frontmatter_yaml`), `tools/drift-checks.test.mjs`, `grok/AGENTS-snippet.md`, `docs/AGENT-COMPAT.md`, plus the per-file `git grep -n -i cursor` hits across the tree.

- [x] **Best Practices Review** — `installer_anchors` derives its agents from `agent_snippet` plus the on-disk snippets, so the mapping and the snippet have to leave in the same commit (the 948.1 boundary). The roster heredoc in `snippet_roster_parity` is the only other place that lists agents. The YAML rule needs a home that is not the deleted snippet. §1.2.1 is the forking recipe the rule already cites, so it belongs there.

- [x] **Archive skim** — `archive/core/` (README row `CORE-*`): 238 notes cite `cursor/AGENTS-snippet.md`, too many to read individually. [[CORE-948.1]] already traced the load-bearing ones ([[CORE-438.4]], [[CORE-438.5]], [[CORE-456.2]], [[CORE-851]], [[CORE-868.2]], [[CORE-744]], [[CORE-924]]). [[CORE-948.2]]'s Learnings line: Grok still reads `.cursor/skills` (project and home), so leftover Cursor links stay visible to Grok.

- [x] **Drift check** — the PLAN row matches 948.1's draft verbatim. The code matches the boundary 948.1 recorded: `install.sh:107,115` are the only Cursor lines left in the installer. [[CORE-949]]'s cited drift (README:43, MIGRATION §1.1/§1.3/§"Pinning and bumping", PLATFORMS Grok row, grok snippet Grok-only definition) is still present. No drift in the plan.

- [x] Clarifications (structured ask): (1) **Absorb [[CORE-949]], no probe.** Fold it into this task and drop its PLAN row. No legacy `~/.cursor/skills` probe comes back. The Grok docs keep the vendor fact that Grok scans `.cursor/skills/` and tell users to remove leftover flaitron links there by hand. (2) **Drop Cursor entirely.** It loses the matrix row and leaves the AGENTS.md reader lists; it is not demoted to contract-only. Assumptions: VERSION-HISTORY, archived tasknotes, `PLAN-ARCHIVE.md`, and `docs/HARNESS-SURVEY.md` (dated research) are history and stay. `docs/UPGRADING.md`'s flowtron re-point loop stays because it migrates that era's wiring. `install.test.sh` §7/7a and the updater tests' `.cursor` fixtures stay as non-support regressions. `.gitignore` keeps `.cursor/` ignored (user-owned) with the comment corrected. Unrelated "cursor" senses (viz CSS, DB cursor in `backend.md`) are not platform references.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared

**Discovery Notes:**

- Visual check: no rendered surface → 👁️ N/A.
- Size: ~30 files. Most of it is doc prose, and the two `cursor/` files are deleted.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — removal only. Every edit deletes a Cursor clause or narrows a list to the three agents. The YAML rule moved as a bold-headed paragraph beside §1.2.1's other fork-provenance paragraphs, and the Grok leftover note is one paragraph under the existing §"Pinning notes". No new shape.

- [x] **Minimal refactor gate** — no refactor. The Grok worked example in PLATFORMS stays as the single thin-bundle example, and "Cursor-shaped" wording became "thin" / "compat-surface discovery".

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior. In `drift-checks.test.mjs`, the installer-anchor fixture drops cursor (it would otherwise fail as an unmapped snippet). The `snippet_roster_parity` seed now mis-wires grok into `.claude/skills` instead of `.cursor/skills`. The `.cursor` fixtures in `install.test.sh` §7/7a and `update-adopters.test.mjs` stay as non-support regressions.

**Implementation Notes:**

- Code: `git rm -r cursor/`. `install.sh` drops both `cursor)` cases. In `tools/drift-checks.sh`, the roster heredoc loses its cursor line, and the header and `skill_frontmatter_yaml` comments now point at MIGRATION §1.2.1.
- Absorbed [[CORE-949]]: README:43, MIGRATION §1.1 (`.cursorignore`), §1.2 (Cursor install; Grok-only definition), §1.6 (Cursor-only staging), §1.7, §"Pinning and bumping" (dangling-link loop, v7 rename loop, retired-table siblings, fleet-updater surface list), the PLATFORMS Grok rows, and the Grok-only definition in the grok snippet. The probe decision: no probe. The grok snippet §"Pinning notes" carries a "Leftover Cursor wiring" paragraph, and the PLATFORMS Grok quirk row points at it.
- Release dogfood: the receipt template, the gate checklist, the SOP enumerate/apply steps, DOGFOOD stamp ownership, and the AGENT-COMPAT obligation all name Claude / Grok / Codex only. The Cursor matrix row is gone, and so is its PLATFORMS §"Cursor" triggers section with its last stamp (history remains in VERSION-HISTORY and the archive).
- Kept as-is (see Testing Notes classification): `docs/UPGRADING.md` flowtron re-point loop, `docs/VERSION-HISTORY.md`, `docs/HARNESS-SURVEY.md`.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — full validation set

- [x] Ran lint/type-check on changed code — within `just check`, plus shellcheck

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Asked the user for visual confirmation — N/A, no rendered surface (docs, installer, drift checks).

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

Receipt:

- `test ! -e cursor && ! grep -n -i cursor install.sh` → 0
- `bash tools/drift-checks.sh installer_anchors snippet_roster_parity` → 0
- `node --test tools/drift-checks.test.mjs` → 0 (51/51); `node --test tools/update-adopters.test.mjs` → 0 (126/126); `sh tools/install.test.sh install.sh` → 0 (ALL PASS)
- `! grep -n -i cursor claude/skills/ft-release/SKILL.md claude/skills/ft-release/step-5-dogfood-sop.md docs/DOGFOOD.md docs/AGENT-COMPAT.md` → 0
- `! grep -q 'CORE-949\*\*' .flaitron/PLAN.md` → 0
- `just check` (viz test/typecheck/lint/build, updater suite + `node --check` roster, drift self-test, every `tools/drift-checks.sh` check) → 0; `shellcheck -s sh install.sh tools/install.test.sh` → 0

Residual `git grep -n -i cursor` (excluding the tasknote archive, `PLAN-ARCHIVE.md`, and `viz/package-lock.json`), classified (`judgment`):

- History, kept: `docs/VERSION-HISTORY.md` release receipts and `docs/HARNESS-SURVEY.md`, which is dated research on vendor harnesses and a measured path.
- Epic's own rows: `.flaitron/PLAN.md` CORE-EPIC-948 and its children.
- Intentional current references: Grok's vendor compat scan of `.cursor/skills/` (PLATFORMS Grok quirk row, MIGRATION §1.2 Grok install) and the "Leftover Cursor wiring" cleanup note in `grok/AGENTS-snippet.md`; the `.gitignore` note keeping a leftover `.cursor/` out of git; the `skill_frontmatter_yaml` history comment (CORE-744's parser).
- Non-support regressions: `tools/install.test.sh` §7/7a and the `.cursor` fixtures in `tools/update-adopters.test.mjs`, which assert nothing is wired or touched there.
- Legacy-state migration: the `docs/UPGRADING.md` v5→v6 flowtron re-point loop. It retargets links that already exist and creates none.
- Not the platform: the `cursor` CSS property in `viz/src/styles.css`, a loop variable in `viz/src/ui/utils.ts`, and a DB cursor in `claude/skills/ft-audit/passes/backend.md`.

External review (`/code-review medium`, this task's uncommitted diff only):

- **note** (graded important by the reviewer): `install.sh` `install_global` no longer checks `~/.cursor/skills` for an existing `ft-adopt`, while Grok still reads it, so a leftover Cursor-era copy could sit beside a new `~/.grok/skills/ft-adopt`. Not a defect against Acceptance. That loop was changed by [[CORE-948.2]], not this diff. This is exactly the legacy-probe question [[CORE-949]] asked, and the operator decided it in Discovery: absorb it with **no probe**. The documented mitigation covers it: the `grok/AGENTS-snippet.md` "Leftover Cursor wiring" paragraph names `~/.cursor/skills/` and tells the user to remove flaitron's links there by hand. No change.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update (table below)

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — N/A for the always-loaded layer; AGENTS.md's Repo Layout and Platform Notes were updated in this diff. For [[CORE-948.N]]: the PLAN row says "account for residual platform references". The Testing Notes classification is the baseline to re-run against.

| AI-referenced document | Verdict |
|---|---|
| `README.md` | Updated: Quickstart wiring list, manual-path Grok paragraph, PLATFORMS bullet, `cursor/` layout line removed |
| `AGENTS.md` | Updated: Repo Layout wiring dirs, Platform Notes |
| `SPEC.md` | No change |
| `docs/MIGRATION.md` | Updated: §1.1, §1.2 (and the new §1.2.1 YAML-frontmatter paragraph), §1.3, §1.6, §1.7, §3.7–§3.8, §"Pinning and bumping" |
| `claude/AGENTS-snippet.md` | Updated: `.claude/rules/` reader list, derived-surface table (four rows), verify paragraph |
| `codex/AGENTS-snippet.md` | Updated: `~/.agents/skills/` reader list |
| `cursor/AGENTS-snippet.md` | Deleted; roster entry removed from `.flaitron/tasknote/README.md` |
| `grok/AGENTS-snippet.md` | Updated: discovery paths, already-wired and Grok-only definitions, agent-home list, Leftover Cursor wiring note |
| `docs/CONVENTIONS.md` | Updated: YAML rule source, snippet-parity platform list |
| `CONTRIBUTING.md` | Updated: `~/.agents/skills/` reader list |
| `SECURITY.md` | Updated: wiring surfaces and paths |
| `docs/AGENT-NEUTRALITY.md` | Updated: wiring-layer dirs, plug-in mentions, three ledger rows |
| `docs/PLATFORMS.md` | Updated: intro, layer and surface tables, installed-surface row, selection, install-once, plug-in tree and names, Cursor worked example and triggers section removed, Grok rows |
| `claude/CAPABILITIES.md` | No change |
| `docs/AGENT-COMPAT.md` | Updated: Cursor row removed, Grok row, reading-the-cells, dogfood obligation, pre-adoption paragraph |
| `docs/EXTERNAL-AGENTS.md` | No change |
| `docs/WORKTREES.md` | No change |
| `docs/VISION.md` | No change |

**Final Summary:**

The Cursor bundle is gone. The installer maps no Cursor snippet or dir, the snippet-parity and installer-anchor checks cover the three remaining snippets, and the release dogfood gate requires receipts only from Claude, Grok, and Codex. [[CORE-949]] was absorbed (Merge, row dropped) with no legacy probe. The Grok snippet tells users to remove leftover flaitron links from `.cursor/skills/` by hand.

- Changed: `cursor/` (deleted), `install.sh`, `tools/drift-checks.sh`, `tools/drift-checks.test.mjs`, three snippets, `templates/tasknote-README.md`, three `claude/skills/ft-release/` files, eight `docs/` files, `README.md`, `AGENTS.md`, `SPEC/layout.md`, `SPEC/procedures/README.md`, `SECURITY.md`, `CONTRIBUTING.md`, `.flaitron/tasknote/README.md`, `.flaitron/audit-overlay/SKILL.md`, `.gitignore`, plus `.flaitron/PLAN.md` (workflow path). `touches:` reconciliation: every changed path is under a declared entry. `docs/UPGRADING.md` was declared via `docs/` and left unchanged on purpose.
- Verification: see the Testing Notes receipt (all → 0). No refactors.
- Maintainability: one fewer wiring bundle, one fewer snippet in the parity and anchor checks, and one fewer dogfood row to resolve each release.

**Archived:** 2026-12-10
