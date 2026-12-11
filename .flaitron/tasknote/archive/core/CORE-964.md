---
title: release v8.8.0
status: completed
tags: []
created: 2026-12-11
due:
related-tasks: [CORE-EPIC-948, CORE-EPIC-949, CORE-EPIC-950, CORE-963, CORE-962, CORE-947]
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
  - .flaitron/PLAN.md
  - .flaitron/tasknote/archive/core/CORE-964.md
---

# CORE-964 | release v8.8.0

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[CORE-EPIC-948]] [[CORE-EPIC-949]] [[CORE-EPIC-950]] [[CORE-963]] [[CORE-962]] [[CORE-947]]

## 🎯 Goal

Cut v8.8.0 minor release tagging Cursor support removal (CORE-EPIC-948), drift-check shellcheck linting (CORE-EPIC-949), open-epic headroom (CORE-EPIC-950) and blocked-candidate skipping in next-move suggestions (CORE-963) since v8.7.0.

## ✅ Acceptance

- [x] SPEC.md `**Version:** v8.7.0` → `v8.8.0` — `grep -q '^\*\*Version:\*\* v8.8.0$' SPEC.md`
- [x] docs/MIGRATION.md example pin bumped `v8.7.0` → `v8.8.0` — `grep -q '(e.g., `v8.8.0`)' docs/MIGRATION.md`
- [x] SECURITY.md release-tag example pin bumped `v8.7.0` → `v8.8.0` — `grep -q 'release tags (e.g. `v8.8.0`)' SECURITY.md`
- [x] README.md Quickstart installer URL tag bumped `v8.7.0` → `v8.8.0` — `grep -c "flaitron/v8.8.0/install.sh" README.md` → `1`
- [x] `.flaitron/audit-overlay/SKILL.md` `flaitron-reconciled:` → `v8.8.0` (§5 scaffold-diff triage) — `bash tools/drift-checks.sh reconciled_pin`
- [x] Dogfood gate resolved — every dogfooded row (Claude / Grok / Codex) refreshed from a real verification run at `v8.8.0`, or recorded `skipped @ v8.8.0` (per `docs/AGENT-COMPAT.md` §"Reading the cells") — `step-5-dogfood-sop.md` step 5 grep loop prints nothing
- [x] SOP-currency check run — `SPEC/procedures/*.md` reported clean, or drift candidates adjudicated and a follow-up filed (stamps left un-bumped either way) — `judgment` (fragment walk)
- [x] Phase 4 doc-drift sweep run across all `.flaitron/tasknote/README.md` §"AI-referenced docs" entries — `judgment` (audit subroutine)
- [x] Single `feat: CORE-964 — flaitron v8.8.0 (...)` commit lands — `git log -1 --format=%s`
- [x] Annotated `v8.8.0` tag created with adopter-facing release notes — `git cat-file -t v8.8.0` → `tag`
- [x] `docs/VERSION-HISTORY.md` prepended with a curated entry for `v8.8.0` (minor: headline + 2–4 main bullets + optional secondary) — `grep -q 'v8.8.0' docs/VERSION-HISTORY.md`
- [x] Tag pushed to origin — `git ls-remote --tags origin v8.8.0`
- [x] PLAN.md line flipped to stub form under `## Completed`
- [x] Tasknote archived to `.flaitron/tasknote/archive/core/CORE-964.md`

## 🧩 Subtasks

- [x] Apply the 4 version edits (SPEC.md, docs/MIGRATION.md, SECURITY.md, README.md) v8.7.0 → v8.8.0, plus the audit-overlay pin after scaffold-diff triage
- [x] Walk the dogfood-gate + SOP-currency fragment (`claude/skills/ft-release/step-5-dogfood-sop.md`)
- [x] Run the standing viz + fleet-updater validation gate, plus CI status check and dependency audit
- [x] Run the `docs ai-referenced` subroutine and the §7.1 standing-checks + mirror-pairs fragments
- [x] Draft and lock the annotated tag message + VERSION-HISTORY entry (§7.2)
- [x] Commit, tag, and push on 🟢 GO
- [x] Post-push: CI line for the release commit, install line for the new tag

## 🔗 Related

- [[CORE-947]] — prior release (v8.7.0); precedent for the subtask shape
- [[CORE-EPIC-948]] — Cursor support removed (selection, then the shipped bundle)
- [[CORE-EPIC-949]] — shellcheck on `tools/drift-checks.sh` + `shellcheck_pin` drift check
- [[CORE-EPIC-950]] — ft-open-epic headroom (fan-out fragment), context-budget why cells
- [[CORE-963]] — post-closure next-move skips dependency-parked candidates
- [[CORE-962]] — installer refuses symlinked backup paths

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md — no pending `release v*` row existed; Step 1.1 filed CORE-964 under `## Medium` (uncommitted until the release commit).

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** v8.7.0 matches `SPEC.md:3` and `git describe --tags --abbrev=0`. 35 commits since: 6 `feat:` (CORE-948.2, 948.3, 949.2, 949.4, 950.2, 963), 1 `fix:` (CORE-962), 12 `docs:`, 16 `chore:`; no `!` and no `BREAKING CHANGE:`. Highest rank minor; v8.8.0.

- [x] Read relevant source files — `SPEC.md:3`, `docs/MIGRATION.md:482`, `SECURITY.md:130`, `README.md:37`, `.flaitron/audit-overlay/SKILL.md:4`. All five read v8.7.0.

- [x] **Best Practices Review** — N/A. Release cut; no code or module-boundary work.

- [x] **Archive skim** — CORE-947 (v8.7.0) is the direct precedent. Recipe drift since: CORE-948.3 dropped Cursor from the dogfood gate (three dogfooded rows now), CORE-954 trimmed release-recipe restatements.

- [x] **Drift check** — pins as above, one each. Other `v8.7.0` hits are dogfood stamps (`docs/AGENT-COMPAT.md:36-38`, `docs/PLATFORMS.md:540,574`, `claude/CAPABILITIES.md:77`) for §5, the `SPEC/procedures/ft-task.md` `last-verified:` stamp (never bumped by a cut), and the `docs/CONTEXT-BUDGET.md` ledger for §7.1. Working tree clean apart from the PLAN row. Local `main` `d306a131` is 33 commits ahead of `origin/main` = `refs/backup/main` = `58c473bf`.

- [x] Asked clarifying questions — Cursor removal framing: operator chose **minor + Migration note** (v8.8.0 stands; the tag message tells Cursor users to remove leftover flaitron links from `.cursor/skills/` by hand).

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared

**Discovery Notes:**

- **Version lock:** v8.7.0 → v8.8.0 (minor).
- **Overlay scaffold-diff triage:** `git diff --stat v8.7.0 -- claude/skills/ft-audit/` → `SKILL.md` one line, from CORE-957 (fork advice now prefers the thin overlay over a full copy). The overlay is already a thin overlay and restates no fork advice, so nothing to re-reconcile; pin bumps.
- **Adopter migration impact** (for the §7.2 tag message):
  - **Cursor removed (CORE-EPIC-948):** `install.sh`, the fleet updater and `/ft-adopt` / `/ft-update` no longer select, detect or reconcile Cursor; `FLAITRON_AGENTS=cursor` is an unknown agent; the `cursor/` bundle is gone. Adopters with flaitron links in `.cursor/skills/` remove them by hand (the Grok snippet says so). Not marked breaking in the commits — see clarifying question.
  - **Installer hardening (CORE-962):** `install.sh` refuses a symlink anywhere along `.flaitron/backup/<agent dir>` and an existing or linked backup destination.
  - **Next-move suggestions (CORE-963):** post-closure step 2 drops candidates parked with `park-reason: dependency`; the EMPTY form names them.
  - **Audit fork shape (CORE-957):** `ft-audit` now recommends the thin overlay; full-copy forks of `ft-audit/SKILL.md` get the `/ft-update` drift warning for one line.
  - **Paste-block wording (CORE-955):** `claude/AGENTS-snippet.md` pin wording changed; `/ft-update` rewrites the AGENTS.md Workflow block.
  - **flaitron-self:** shellcheck on `tools/drift-checks.sh` + `shellcheck_pin` (CORE-EPIC-949), updater suite wall time, ft-open-epic fan-out fragment (CORE-EPIC-950), a docs audit sweep (CORE-951–959, CORE-933).

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — CORE-947 recipe.

- [x] **Minimal refactor gate** — none.

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — N/A: version strings, stamps and doc prose.

**Implementation Notes:**

- Version edits: `SPEC.md:3`, `docs/MIGRATION.md:482`, `SECURITY.md:130`, `README.md:37` v8.7.0 → v8.8.0; `grep -c "flaitron/v8.8.0/install.sh" README.md` → 1. Overlay pin `.flaitron/audit-overlay/SKILL.md:4` → v8.8.0 after scaffold-diff triage; `bash tools/drift-checks.sh reconciled_pin` → `ok`. Residual `v8.7.0` grep hits: dogfood stamps (this walk), `SPEC/procedures/ft-task.md` `last-verified:` (SOP sync stamp), `docs/CONTEXT-BUDGET.md` "Measured … at" (§7.1), and `docs/MIGRATION.md:70` "measured at v8.7.0" — a sparse-checkout size measurement CORE-956 wrote this cycle, a measurement anchor rather than a pin.
- Dogfood ledger (walk-start dirty check on the three stamp files: clean):
  - `Claude → v8.8.0 · 2026-12-11 (dogfooded)` — written (`docs/AGENT-COMPAT.md:36`, `claude/CAPABILITIES.md:77`); this session's own `/ft-release` drive.
  - `Grok → v8.7.0 · 2026-12-08 (dogfooded; skipped @ v8.8.0)` — written (`docs/AGENT-COMPAT.md:37`, `docs/PLATFORMS.md:540`); operator offered receipts but none were pasted before the go.
  - `Codex → v8.7.0 · 2026-12-08 (dogfooded; skipped @ v8.8.0)` — written (`docs/AGENT-COMPAT.md:38`, `docs/PLATFORMS.md:574`); same.
  - Pre-write diff matched the ledger (Claude rows only); step-5 grep loop re-run from file state printed nothing; matrix eyeballed per agent.
- SOP currency: `SPEC/procedures/ft-task.md` (verified 2026-12-11, CORE-959) — no tier-1 candidates, no tier-2 notes. Clean.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code

- [x] Ran lint/type-check on changed code

- [x] **Verification receipt** — see Testing Notes; Acceptance greps all exit 0

- [x] **External review** — N/A: release cut; graded by the §7.1 sweep and the mirror-pair gates.

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

- `npm --prefix viz test` → 0 (723 tests, 33 files); `typecheck` → 0; `lint` → 0; `build` → 0
- `node --test tools/update-adopters.test.mjs` → 0 (127/127); `node --check` on the test file, entry and six `tools/update-adopters/*.mjs` modules → 0; `node --test tools/drift-checks.test.mjs` → 0 (52/52)
- `npm --prefix viz audit --audit-level=high` → 0 (0 vulnerabilities)
- §6.1 CI on HEAD `d306a131`: **no runs** — never pushed; local `main` is 33 commits ahead of `origin/main` `58c473bf` (CI completed/success there). Not a pass; verdict handed to the operator.
- §7.1 docs `ai-referenced` subroutine (delegated, read-only): 17 of 17 docs swept; no bootstrap gap; `pair_q final_newline context_budget` → 0. Cursor removal clean across the doc set. Four defects, each re-verified against source:
  1. Medium — `claude/AGENTS-snippet.md:71,75,76` say "three platform blocks"; after CORE-948.3 there are two (codex, grok). Same stale count in `claude/skills/ft-release/step-7.1-standing-checks.md:26,35`. `snippet_roster_parity` checks roster sets, not this prose.
  2. Medium — `SECURITY.md:166-172` "Bounded writes" lists installer refusals without CORE-962's backup-path symlink and existing-destination refusals (`install.sh:170`, `:447`).
  3. Low — `AGENTS.md` §"Validation" has no local `shellcheck -s bash tools/drift-checks.sh`, which the CI `drift` job runs since CORE-949.2 (`.github/workflows/ci.yml:117`).
  4. Low — `docs/MIGRATION.md:136` opens §1.2.1 with the full-copy fork, though CORE-957 made the thin overlay the preferred shape.
  - Operator chose **Stop** (fix in tree). Fixes: (1) "two platform blocks (codex, grok)" in the snippet, "codex and grok snippets" / "two platform blocks" in the step-7.1 fragment; (2) backup-path refusals added to `SECURITY.md` "Bounded writes"; (3) `shellcheck -s bash tools/drift-checks.sh` added to `AGENTS.md` §"Validation" (outside the Pair H `validate` roster); (4) `docs/MIGRATION.md` §1.2.1 now says prefer the thin overlay before the full-copy block. Re-run: `shellcheck -s bash tools/drift-checks.sh` → 0; `bash tools/drift-checks.sh` (all) → 0, 30 `ok`.
  - One more instance of defect 1 found while reading the standing-checks fragment ("its three derived platform snippets", self-wiring paragraph) → "two"; fixed under the same Stop decision.
  - Observations (not filed): `docs/MIGRATION.md:70` size figure still roughly accurate (1,434 files, ~17.7 MiB); `docs/PLATFORMS.md` calibration table as-of stamps are 2026-10-20/22.
- Standing checks: wiring-consumer derivation clean (both greps exit 1); `shipped_skill_parity ok`; installed-surface expected-set diff → 0 and `snippet_roster_parity ok`; local self-wiring clean (all four scans empty); `context_budget ok`, no NEAR CAP line.
- README counter 1404 → 1427 tasks, dated 2026-12-11 (archive holds 1426; includes this note). `docs/CONTEXT-BUDGET.md` ledger re-measured at v8.8.0: cold-start sum 107,548 → 107,492; ft-open-epic 31,590 → 30,808 (CORE-950.2); `claude/AGENTS-snippet.md` 11,584 → 11,439 (Cursor removal); `ft-release` directory 95,996 → 95,992.
- `bash tools/drift-checks.sh 'pair_*' skill_name_invariant brand_nearmiss brand_casing reconciled_pin` → 0, sixteen `ok`; Pair A clean; K1/K2 clean. Re-run `context_budget pair_q final_newline` after the ledger and counter edits → `ok`.
- Advisories: Completed rotation 52 rows (bound 60) before this row; viz majors pending: typescript 5.9.3→7.0.2 (FE-157 owns it, parked blocked).

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: 17 swept; `claude/AGENTS-snippet.md`, `SECURITY.md`, `AGENTS.md`, `docs/MIGRATION.md` and `README.md` (task counter) updated, the rest no change

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — in the 📦 gate at commit-go

- [x] **Learnings** — N/A for the always-loaded layer. Procedure note: an agent-removal epic (CORE-EPIC-948) should grep for spelled-out counts ("three platform blocks") as well as the agent's name — the count survived both children's sweeps. CORE-962's sweep grepped three docs for installer refusals but not `SECURITY.md`, which enumerates them.

**Final Summary:** Cut flaitron v8.8.0 (minor): Cursor support removed across the installer, fleet updater, `/ft-adopt`, `/ft-update` and the shipped bundle (CORE-EPIC-948); post-closure next-move suggestions skip dependency-parked rows (CORE-963); `install.sh` refuses symlinked backup paths (CORE-962); `/ft-audit-repo` records its audited commit (CORE-951); CI lints `drift-checks.sh` with pinned shellcheck (CORE-EPIC-949); plus a docs audit sweep. Adopter impact: none for Claude/Codex/Grok adopters; former Cursor users remove `.cursor/skills/` links by hand; full-copy `ft-audit` forks get a one-line drift warning. Dogfood: Claude refreshed at v8.8.0; Grok and Codex skipped (no receipts). Four doc-drift defects (two Medium, two Low) fixed in-cut on the operator's Stop.

**Archived:** 2026-12-11
