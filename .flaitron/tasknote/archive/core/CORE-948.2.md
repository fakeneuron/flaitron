---
title: remove-cursor-selection
status: completed
tags: []
created: 2026-12-10
due:
related-tasks: [CORE-EPIC-948, CORE-948.1, CORE-948.3]
touches:
  - install.sh
  - tools/install.test.sh
  - tools/update-adopters/wiring.mjs
  - tools/update-adopters.test.mjs
  - claude/skills/ft-adopt/SKILL.md
  - claude/skills/ft-update/SKILL.md
  - codex/skills/ft-adopt/SKILL.md
blocked-by:
  - CORE-948.1
---

# CORE-948.2 | remove-cursor-selection

[← PLAN.md](../../../PLAN.md) · ✅ Completed · 🔗 [[CORE-EPIC-948]] · [[CORE-948.1]] · [[CORE-948.3]]

## 🎯 Goal

Stop flaitron's installer, fleet updater, and adopt/update skills from selecting, detecting, looking up, or reconciling Cursor, while keeping the installer's internal Cursor snippet/dir mappings until [[CORE-948.3]] removes the bundle.

## ✅ Acceptance

- [x] `FLAITRON_AGENTS=cursor` gets the standard unknown-agent error naming only claude, codex, grok, and writes nothing — `sh tools/install.test.sh install.sh` (section 7a)
- [x] Grok is detected from `.grok/` beside a leftover `.cursor/`, gets working links, and `.cursor/` stays untouched; no `~/.cursor/skills` lookup remains in the installer — `sh tools/install.test.sh install.sh` (section 7) + `! grep -n '\.cursor' install.sh | grep -v 'cursor) say'`
- [x] Claude, Codex, and Grok wiring still pass the installer suite — `sh tools/install.test.sh install.sh` → ALL PASS
- [x] The fleet updater no longer wires or prunes `.cursor/skills`, even when present — `node --test tools/update-adopters.test.mjs`
- [x] Installer internal mappings retained and installer anchors / snippet parity still green — `bash tools/drift-checks.sh installer_anchors` + `bash tools/drift-checks.sh snippet_roster_parity`
- [x] Adopt/update skill instructions no longer create, inspect, or prune Cursor wiring — `! grep -n -i cursor claude/skills/ft-adopt/SKILL.md claude/skills/ft-update/SKILL.md codex/skills/ft-adopt/SKILL.md`
- [x] Full validation set green — `just check` (+ shellcheck)

## 🧩 Subtasks

- [x] `install.sh`: drop Cursor from the `FLAITRON_AGENTS` allow-list and its messages, project-dir and home detection, Grok's `.cursor` suppression, and the global ft-adopt lookup; keep `agent_snippet` / `agent_dir` cursor cases
- [x] `tools/install.test.sh`: replace the Cursor-only detection section with Grok-beside-`.cursor/` detection, add an unknown-agent `FLAITRON_AGENTS=cursor` section
- [x] `tools/update-adopters/wiring.mjs`: remove the Cursor surface and its header mention
- [x] `tools/update-adopters.test.mjs`: present an empty `.cursor/skills` in the wiring test and assert it stays empty
- [x] `claude/skills/ft-adopt/SKILL.md`, `codex/skills/ft-adopt/SKILL.md`, `claude/skills/ft-update/SKILL.md`: remove Cursor selection, wiring, `.cursorignore` fence, prune/report, shadow-probe, and smoke-check lines; Grok-only no longer depends on `.cursor/skills/`
- [x] Run the full validation set and installer suite

## 🔗 Related

- [[CORE-EPIC-948]] — parent epic (three-agent support)
- [[CORE-948.1]] — Discovery that scoped this child and recorded the installer-anchor coupling
- [[CORE-948.3]] — follow-up: removes the `cursor/` bundle together with the retained installer mappings

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** The operator settled the three-agent decision in [[CORE-948.1]]; every cited path exists and still carries the Cursor selection/detection/reconciliation logic the row names.

- [x] Read relevant source files — `install.sh` (`agent_snippet`, `agent_dir`, `detect_agents`, global ft-adopt loop), `tools/install.test.sh`, `tools/update-adopters/wiring.mjs` (`WIRING_SURFACES`), its test, `tools/drift-checks.sh` (`installer_anchors`, `snippet_roster_parity`), both adopt skills and `ft-update`.

- [x] **Best Practices Review** — selection stays in `detect_agents`, reconciliation in the `WIRING_SURFACES` registry; removing a registry row is the whole updater change (no per-platform branch exists for Cursor). The internal `agent_snippet`/`agent_dir` cases stay because `installer_anchors` maps every on-disk snippet through them (948.1 boundary).

- [x] **Archive skim** — `archive/core/` (README table row `CORE-*`). [[CORE-948.1]] already traced the precedents ([[CORE-438.4]], [[CORE-438.5]], [[CORE-456.2]], [[CORE-456.3]], [[CORE-878]], [[CORE-889]], [[CORE-851]], [[CORE-868.2]]); path greps here (install.sh 17 hits, ft-update 32, ft-adopt 6, install test 5, wiring.mjs 1) add nothing load-bearing beyond its boundary note.

- [x] **Drift check** — PLAN row matches 948.1's draft verbatim. Code matches: Grok project-dir detection is suppressed by `.cursor` (`install.sh:142`) and home detection by `has_cursor` (`:155`); global loop at `:343` includes `.cursor/skills`. No drift.

- [x] No clarifications needed (--fast). Assumptions: (1) "global lookup" means the installer's agent-home ft-adopt scan, and ft-update's agent-home shadow probe is the matching "inspect" instruction, so both drop `~/.cursor/skills`; (2) the `.cursorignore` fence in ft-adopt Step 3b is Cursor provisioning and goes; (3) `FLAITRON_AGENTS=cursor` should fail like any unknown name, before any write; (4) user-owned `.cursor/` content is never touched; vendor docs/PLATFORMS prose is [[CORE-948.3]]'s.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared

**Discovery Notes:**

- Visual check: no rendered surface → 👁️ N/A.
- Size estimate: ~90 lines (rename-aware).

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended existing shapes: `detect_agents` allow-list/detection lines, the `WIRING_SURFACES` registry row, and the existing numbered `install.test.sh` sections; no new shape.

- [x] **Minimal refactor gate** — no refactor; only Cursor lines removed. `agent_snippet` / `agent_dir` cursor cases kept per scope.

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior

**Implementation Notes:**

- `install.sh`: `FLAITRON_AGENTS` accepts `claude | codex | grok` (cursor now hits the standard `unknown agent` die, before any write); project-dir detection drops the Cursor line and Grok's `! -d .cursor` guard; home detection drops `cursor-agent` / home-dir probe and `has_cursor`; global ft-adopt loop drops `.cursor/skills`. Internal mappings retained for `installer_anchors` until [[CORE-948.3]].
- `tools/install.test.sh`: section 7 now asserts Grok detection beside a leftover `.cursor/` (links resolve, `.cursor/` stays empty, no `~/.grok` second copy); new 7a asserts `FLAITRON_AGENTS=cursor` refusal with the standard message and no writes.
- `tools/update-adopters/wiring.mjs`: Cursor row removed from `WIRING_SURFACES` (no add, no prune). Test: the `--apply` wiring test now presents an empty `.cursor/skills` and asserts it stays empty and unmentioned; confirmed red with the registry change stashed (`readdir` deepEqual failure), green with it.
- Skills: ft-adopt drops the Cursor selection clause, Cursor note, `.cursorignore` fence + staging mention, and Cursor in the verify line; Grok-only no longer depends on `.cursor/skills/`. Codex ft-adopt drops "retain the source's conditional Cursor fence". ft-update drops Cursor selection, prune root, wiring bullet, dangling-link `find`, agent-home probe dir, and smoke check.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — full validation set (`--unattended`)

- [x] Ran lint/type-check on changed code — within `just check`, plus shellcheck

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Asked the user for visual confirmation — N/A, no rendered surface (installer, updater, skill markdown).

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

Receipt:

- `just check` (test, typecheck, lint, build, updater suite + `node --check` roster, drift self-test, `bash tools/drift-checks.sh`) → 0 (viz 723/723; updater 126/126; drift self-test 51/51; every drift check ok)
- `shellcheck -s sh install.sh tools/install.test.sh` → 0
- `sh tools/install.test.sh install.sh` → 0 (ALL PASS, sections 1–7a)
- `bash tools/drift-checks.sh installer_anchors` → 0
- `bash tools/drift-checks.sh snippet_roster_parity` → 0
- `! grep -n -i cursor claude/skills/ft-adopt/SKILL.md claude/skills/ft-update/SKILL.md codex/skills/ft-adopt/SKILL.md` → 0
- `! { grep -n '\.cursor' install.sh | grep -v 'cursor) say'; }` → 0
- Scope guardrail (Phase 3 entry): all diff paths in `touches:` or workflow paths; 87 lines < 400.

External review (`/code-review medium`, this task's uncommitted diff only):

- **note** (graded important by the reviewer) — `install.sh` global ft-adopt loop and ft-update Step 4.7 probe no longer check `~/.cursor/skills`, while the Grok snippet still says Grok reads `.cursor/skills`; a legacy copy there could shadow. Not a defect against Acceptance: the row explicitly removes the global lookup and the operator ruled user-owned dirs out of the cleanup. Whether to keep a read-only legacy probe is an operator question → filed (see Final Summary).
- **note** — updater/ft-update no longer prune or report dangling tracked links under a legacy `.cursor/skills`. Intended by the row ("updater reconciliation") → same filing.
- **note** — a legacy Cursor-wired project that adds `.grok/` gets a duplicate Grok surface. Same filing.
- **note** — README.md:43 and docs/MIGRATION.md (:84, :304/:314, :576) still describe Cursor installer/updater/fence behavior; outside `touches:` → doc-drift sweep entry, filed.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update (table below; out-of-scope drift filed, not edited)

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — N/A for the always-loaded layer. Note for [[CORE-948.3]]: the vendor still documents Grok reading `.cursor/skills` (project and home), so legacy Cursor content stays visible to Grok after flaitron stops managing it.

| AI-referenced document | Verdict |
|---|---|
| `README.md` | drift — Quickstart bullet still says the installer wires "Cursor-only" projects; filed CORE-949 |
| `AGENTS.md` | No change |
| `SPEC.md` | No change |
| `docs/MIGRATION.md` | drift — `.cursorignore` fence (§1.1), Cursor staging prose (§1.3), fleet-updater surface list (§"Pinning and bumping") still name Cursor; filed CORE-949 |
| `claude/AGENTS-snippet.md` | No change |
| `codex/AGENTS-snippet.md` | No change |
| `cursor/AGENTS-snippet.md` | drift — still offers Cursor-only wiring the installer/updater no longer perform (bundle removal is [[CORE-948.3]]); filed CORE-949 |
| `grok/AGENTS-snippet.md` | drift — Grok-only definition still excludes projects with `.cursor/skills/`; filed CORE-949 |
| `docs/CONVENTIONS.md` | No change |
| `CONTRIBUTING.md` | No change |
| `SECURITY.md` | No change |
| `docs/AGENT-NEUTRALITY.md` | No change |
| `docs/PLATFORMS.md` | drift — Grok adopter-install row still stops when `.cursor/skills/` wiring exists; filed CORE-949 |
| `claude/CAPABILITIES.md` | No change |
| `docs/AGENT-COMPAT.md` | No change |
| `docs/EXTERNAL-AGENTS.md` | No change |
| `docs/WORKTREES.md` | No change |
| `docs/VISION.md` | No change |

**Final Summary:**

Installer, fleet updater, and adopt/update skills no longer select, detect, look up, or reconcile Cursor. `FLAITRON_AGENTS=cursor` fails as an unknown agent before any write; Grok is detected beside a leftover `.cursor/`, which stays untouched; the updater ignores `.cursor/skills`. `agent_snippet` / `agent_dir` cursor mappings remain for `installer_anchors` until [[CORE-948.3]].

- Changed: `install.sh`, `tools/install.test.sh`, `tools/update-adopters/wiring.mjs`, `tools/update-adopters.test.mjs`, `claude/skills/ft-adopt/SKILL.md`, `claude/skills/ft-update/SKILL.md`, `codex/skills/ft-adopt/SKILL.md` — exactly the declared `touches:` (plus workflow paths). 87 lines.
- Verification: see Testing Notes receipt (all → 0). No refactors.
- Maintainability: one fewer platform branch in detection and one fewer updater surface; no new shape.
- Follow-up filed by `/ft-file-task --unattended`: CORE-949 (Medium, `[moderate]`) — the README/MIGRATION/PLATFORMS/snippet drift above plus the reviewer's legacy `~/.cursor/skills` shadow / dangling-link question. Reconcile scan (not applied): [[CORE-948.3]] overlaps on the guide alignment (proposed: merge at its Discovery, or leave); [[CORE-948.N]] unaffected.

unattended-candidates: none

**Archived:** 2026-12-10
