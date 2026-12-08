---
title: release v8.7.0
status: completed
tags: []
created: 2026-12-08
due:
related-tasks: [CORE-945, CORE-946, CORE-944]
touches:
  - SPEC.md
  - docs/MIGRATION.md
  - SECURITY.md
  - README.md
  - docs/VERSION-HISTORY.md
  - docs/CONTEXT-BUDGET.md
  - docs/AGENT-COMPAT.md
  - docs/PLATFORMS.md
  - claude/CAPABILITIES.md
  - .flaitron/audit-overlay/SKILL.md
  - claude/AGENTS-snippet.md
  - .flaitron/PLAN.md
  - .flaitron/tasknote/archive/core/CORE-947.md
---

# CORE-947 | release v8.7.0

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[CORE-945]] [[CORE-946]] [[CORE-944]]

## 🎯 Goal

Cut v8.7.0 minor release tagging starter promotion into epics (CORE-945) and the leaked-starter audit check (CORE-946) since v8.6.0.

## ✅ Acceptance

- [x] SPEC.md `**Version:** v8.6.0` → `v8.7.0` — `grep -q '^\*\*Version:\*\* v8.7.0$' SPEC.md`
- [x] docs/MIGRATION.md example pin bumped `v8.6.0` → `v8.7.0` — `grep -q '(e.g., `v8.7.0`)' docs/MIGRATION.md`
- [x] SECURITY.md release-tag example pin bumped `v8.6.0` → `v8.7.0` — `grep -q 'release tags (e.g. `v8.7.0`)' SECURITY.md`
- [x] README.md Quickstart installer URL tag bumped `v8.6.0` → `v8.7.0` — `grep -c "flaitron/v8.7.0/install.sh" README.md` → `1`
- [x] `.flaitron/audit-overlay/SKILL.md` `flaitron-reconciled:` → `v8.7.0` (§5 scaffold-diff triage) — `bash tools/drift-checks.sh reconciled_pin`
- [x] Dogfood gate resolved — every dogfooded row (Claude / Grok / Codex / Cursor) refreshed from a real verification run at `v8.7.0`, or recorded `skipped @ v8.7.0` (per `docs/AGENT-COMPAT.md` §"Reading the cells") — `step-5-dogfood-sop.md` step 5 grep loop prints nothing
- [x] SOP-currency check run — `SPEC/procedures/*.md` reported clean, or drift candidates adjudicated and a follow-up filed (stamps left un-bumped either way) — `judgment` (fragment walk)
- [x] Phase 4 doc-drift sweep run across all `.flaitron/tasknote/README.md` §"AI-referenced docs" entries — `judgment` (audit subroutine)
- [x] Single `feat: CORE-947 — flaitron v8.7.0 (...)` commit lands — `git log -1 --format=%s`
- [x] Annotated `v8.7.0` tag created with adopter-facing release notes — `git cat-file -t v8.7.0` → `tag`
- [x] `docs/VERSION-HISTORY.md` prepended with a curated entry for `v8.7.0` (minor: headline + 2–4 main bullets + optional secondary) — `grep -q 'v8.7.0' docs/VERSION-HISTORY.md`
- [x] Tag pushed to origin — `git ls-remote --tags origin v8.7.0`
- [x] PLAN.md line flipped to stub form under `## Completed`
- [x] Tasknote archived to `.flaitron/tasknote/archive/core/CORE-947.md`

## 🧩 Subtasks

- [x] Apply the 4 version edits (SPEC.md, docs/MIGRATION.md, SECURITY.md, README.md) v8.6.0 → v8.7.0, plus the audit-overlay pin after scaffold-diff triage
- [x] Walk the dogfood-gate + SOP-currency fragment (`claude/skills/ft-release/step-5-dogfood-sop.md`)
- [x] Run the standing viz + fleet-updater validation gate, plus CI status check and dependency audit
- [x] Run the `docs ai-referenced` subroutine and the §7.1 standing-checks + mirror-pairs fragments
- [x] Draft and lock the annotated tag message + VERSION-HISTORY entry (§7.2)
- [x] Commit, tag, and push on 🟢 GO
- [x] Post-push: CI line for the release commit, install line for the new tag

## 🔗 Related

- [[CORE-944]] — prior release (v8.6.0); precedent for the subtask shape
- [[CORE-945]] — starter promotion into epics via `/ft-open-epic <AREA>-<N>`
- [[CORE-946]] — leaked-starter check in `ft-audit` context pass 5; changed the scaffold, so the overlay pin needed triage

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md — no pending `release v*` row existed; Step 1.1 filed CORE-947 under `## Medium` (uncommitted until the release commit).

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** v8.6.0 matches `SPEC.md:3` and `git describe --tags --abbrev=0`. 27 commits since: 2 `feat:` (CORE-945, CORE-946), 10 `fix:` (FE viz), 15 `chore:`; no `BREAKING CHANGE:`. Highest rank minor; v8.7.0.

- [x] Read relevant source files — `SPEC.md:3`, `docs/MIGRATION.md:488`, `SECURITY.md:130`, `README.md:37`, `.flaitron/audit-overlay/SKILL.md:4`. All five read v8.6.0.

- [x] **Best Practices Review** — N/A. Release cut; no code or module-boundary work.

- [x] **Archive skim** — CORE-944 (v8.6.0) is the direct precedent; same subtask and touches shape. No structural drift in the recipe since.

- [x] **Drift check** — pins as above, one each. Other `v8.6.0` hits are dogfood stamps (`docs/AGENT-COMPAT.md:36-39`, `docs/PLATFORMS.md:564,598,621`, `claude/CAPABILITIES.md:77`) for §5 and the `docs/CONTEXT-BUDGET.md` ledger for §7.1. Working tree clean apart from this cut. `main` = `origin/main` = `refs/backup/main` = `52166335`; CI on HEAD completed/success.

- [x] Asked clarifying questions — none needed beyond the dogfood walk (minor bump, no ambiguous adopter impact).

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared

**Discovery Notes:**

- **Version lock:** v8.6.0 → v8.7.0 (minor).
- **Overlay scaffold-diff triage:** `git diff --stat v8.6.0 -- claude/skills/ft-audit/` → `passes/context.md` only, from CORE-946 (pass 5 leftover-starter check, scope sentence, Low severity entry). The overlay carries no `context` delta (runs it unforked by reference, `.flaitron/audit-overlay/SKILL.md:30`), so nothing to re-reconcile; pin bumps.
- **Adopter migration impact** (for the §7.2 tag message):
  - **Starter promotion (CORE-945):** `/ft-open-epic <AREA>-<N>` opens an epic from a filed starter under the starter's own number and retires the starter to `archive/<area>/` in the same filing commit. Contract: `SPEC/starter.md` §"Lifecycle" step 4, number-reuse carve-out in `SPEC/plan-filing.md` §"ID allocation". Opt-in; arrives with the bump.
  - **Leaked-starter check (CORE-946):** `ft-audit` `context` pass 5 reports `status: starter` tasknotes with no open PLAN row, with a retire-or-restore destination. Thin overlays and unforked runs inherit it; a full-copy fork of `passes/context.md` gets the `/ft-update` drift warning.
  - **flaitron-self / viz:** board focus management, accessible chip names, project-list timeout + retry, scroll after epic expand, viz suite load flake, status-name / phase-dot leftovers (FE-158–168); shared control classes (FE-161); viz dependency upgrades (FE-156, Dependabot).
  - **No required project-side edits** beyond the usual `/ft-update`.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — CORE-944 recipe.

- [x] **Minimal refactor gate** — none.

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — N/A: version strings and stamps.

**Implementation Notes:**

- Version edits: `SPEC.md:3`, `docs/MIGRATION.md:488`, `SECURITY.md:130`, `README.md:37` v8.6.0 → v8.7.0; `grep -c "flaitron/v8.7.0/install.sh" README.md` → 1. Overlay pin `.flaitron/audit-overlay/SKILL.md:4` → v8.7.0 after scaffold-diff triage (Discovery Notes); `bash tools/drift-checks.sh reconciled_pin` → `ok`.
- Dogfood ledger (walk-start dirty check on the three stamp files: clean). Grok and Codex receipts pasted by the operator read v8.7.0, their "My row" matches the v8.6.0 stamp held at walk start, and each Phase-1 drive names a task (Grok FE-157, Codex CORE-947) with exit-gate decision `skip ✅`. Cue-render lines read `Operator: [go]` (not scored). Cursor: no receipt; the operator raised whether Cursor is still a supported target (reported Grok/Cursor merger, unverified here) and asked to explore it as a possible epic → Skipped, follow-up offered post-cut.
  - `Claude → v8.7.0 · 2026-12-08 (dogfooded)` — written (`docs/AGENT-COMPAT.md:36`, `claude/CAPABILITIES.md:77`)
  - `Grok → v8.7.0 · 2026-12-08 (dogfooded)` — written (`docs/AGENT-COMPAT.md:37`, `docs/PLATFORMS.md:564`)
  - `Codex → v8.7.0 · 2026-12-08 (dogfooded)` — written (`docs/AGENT-COMPAT.md:38`, `docs/PLATFORMS.md:598`)
  - `Cursor → v8.5.0 · 2026-11-14 (dogfooded; skipped @ v8.7.0)` — written (`docs/AGENT-COMPAT.md:39`, `docs/PLATFORMS.md:621`)
  - Re-verified from file state with the step-5 grep loop: printed nothing; matrix eyeballed per agent.
- SOP currency: two tier-1 candidates on `SPEC/procedures/ft-task.md` — 3af2d8dd (CORE-918.2) and c610ca1f (CORE-879) — the same pair dismissed at v8.6.0 (carried by ba252b22; Claude-only usage string). No `source:` commits since v8.6.0. Tier-2 note: 4 `SPEC.md` commits, the new one being CORE-944's version bump. Stamp left un-bumped. Clean.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code

- [x] Ran lint/type-check on changed code

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — N/A: release cut; the diff is version strings, stamps, ledger numbers and two doc-drift fixes, graded by the §7.1 sweep (a non-author context) and the mirror-pair gates.

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

- `npm --prefix viz test` → 0 (723 tests, 33 files); `typecheck` → 0; `lint` → 0; `build` → 0
- `node --test tools/update-adopters.test.mjs` → 0 (126/126); `node --check` on the test file, entry and six `tools/update-adopters/*.mjs` modules → 0; `node --test tools/drift-checks.test.mjs` → 0 (51/51)
- `npm --prefix viz audit --audit-level=high` → 0 (0 vulnerabilities)
- §6.1 CI on HEAD `52166335` (already on `origin/main`): `CI` completed/success
- §7.1 docs `ai-referenced` subroutine (delegated, read-only): 18 of 18 docs swept; no bootstrap gap; `pair_q final_newline context_budget` → 0. Two defects, verified against source, operator chose **Stop** (fix in tree):
  1. Medium — `SPEC.md` §"Write-once does not cover lifecycle writes" omitted CORE-945's `starter` → `completed` write and claimed every lifecycle write precedes the archive move (`claude/skills/ft-open-epic/step-1.5-starter-source.md` Step 4 moves, then edits) → added the transition and the epic-promotion exception citing `SPEC/starter.md` §"Lifecycle" step 4.
  2. Low — `claude/AGENTS-snippet.md:20` Peer skills roster showed `/ft-open-epic` with no argument though its hint takes `<STARTER-ID> | <AREA>-<N>.1` → `/ft-open-epic [ID]`. Sibling snippets carry no roster.
  - Re-run after fixes: `bash tools/drift-checks.sh` (all) → 0 incl. `pair_s`, `pair_q`; `node --test tools/update-adopters.test.mjs` → 0 (126/126).
  - Observations (not filed): `SPEC/starter.md` cites a Claude-specific path without a `docs/AGENT-NEUTRALITY.md` row; a retired starter's ID has no `## Completed` row for row-based resolvers (`docs/EXTERNAL-AGENTS.md`).
- Standing checks: wiring-consumer derivation clean (both greps exit 1); `shipped_skill_parity ok`; installed-surface expected-set diff → 0 and `snippet_roster_parity ok`; local self-wiring clean; global wiring clean (operator approved; no dangling, one casing line, no over-install); `context_budget ok`, NEAR CAP `claude/skills/ft-open-epic/SKILL.md` 31,590 / 33,000 (informational).
- README counter 1389 → 1404 tasks, dated 2026-12-08 (archive held 1403; includes this note). `docs/CONTEXT-BUDGET.md` ledger re-measured at v8.7.0: cold-start sum 107,152 → 107,548; `SPEC.md` 43,991 → 44,205; `starter.md` 5,933 → 6,932; `plan-filing.md` 27,324 → 27,542; `epic.md` 6,458 → 6,640; ft-open-epic 30,737 → 31,590; `claude/AGENTS-snippet.md` 11,579 → 11,584.
- `bash tools/drift-checks.sh 'pair_*' skill_name_invariant brand_nearmiss brand_casing reconciled_pin` → 0, sixteen `ok`; Pair A clean; K1/K2 clean. Full `bash tools/drift-checks.sh` → 0 after the ledger and counter edits.
- Advisories: Completed rotation 44 rows (bound 60) before this row; viz majors pending: typescript 5.9.3→7.0.2 (FE-157 owns it).
- Tag-message sentinel: first `Migration:` line starts `No required project-side edits`.
- Acceptance verify: SPEC/MIGRATION/SECURITY greps → 0; installer URL count → 1; `reconciled_pin ok`; VERSION-HISTORY grep → 0; step-5 ledger loop printed nothing.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: 18 swept; `SPEC.md` (lifecycle writes), `claude/AGENTS-snippet.md` (roster arg) and `README.md` (task counter) updated, the rest no change

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — in the 📦 gate at commit-go

- [x] **Learnings** — N/A for the always-loaded layer. Procedure note: CORE-945's Phase 4 sweep marked `SPEC.md` "no change" and the snippet a "flags-only roster", missing both; a task that adds a lifecycle `status:` write or a skill argument should grep `SPEC.md` for the lifecycle-writes list and check the snippet roster's arguments.

**Final Summary:** Cut flaitron v8.7.0 (minor) tagging starter promotion into epics via `/ft-open-epic <AREA>-<N>` (CORE-945) and the `ft-audit` context leftover-starter check (CORE-946), plus visualizer keyboard-focus, accessible-name and project-list recovery fixes (FE-158–168). Adopter impact: no required project-side edits; full-copy `ft-audit` forks get a drift warning for `passes/context.md`. Dogfood: Claude, Grok and Codex refreshed at v8.7.0; Cursor skipped (no receipt; operator questions whether Cursor remains a supported target). Two doc-drift defects (one Medium, one Low) fixed in-cut on the operator's Stop.

**Archived:** 2026-12-08
