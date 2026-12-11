---
title: gate-loop-hygiene audit
status: completed
tags: []
created: 2026-12-11
due:
related-tasks: [CORE-EPIC-949, CORE-949.2, CORE-949.3, CORE-949.4]
touches:
  - SECURITY.md
---

# CORE-949.N | gate-loop-hygiene audit

[← PLAN.md](../PLAN.md) · 🟢 In progress · 🔗 [[CORE-EPIC-949]]

## 🎯 Goal

Verify the completed `CORE-EPIC-949` (`gate-loop-hygiene`) cohort sits coherently in the codebase: cumulative doc-drift sweep across `.flaitron/tasknote/README.md` §"AI-referenced docs", naming/style consistency across the cohort's deliverables, and a child row filed for any miss.

## ✅ Acceptance

- [x] Cohort coherence inventory: each implementation child's deliverables read against the others (naming consistency, style parity, no contradictory cross-refs)
- [x] No regressions surfaced in earlier-shipped cohort children's surfaces — `bash tools/drift-checks.sh` → 0, every check `ok`
- [x] Audit findings recorded in Implementation Notes; each miss filed as an open child row of `CORE-EPIC-949` (Step 5), landing in the audit's closure commit — CORE-949.4
- [x] Single `feat: CORE-949.N — audit CORE-EPIC-949` (or `chore: ...` if no code edits land) commit lands — `chore:` (doc fix only), at the 📦 gate
- [x] PLAN.md line for `CORE-949.N` flipped to stub form `Completed YYYY-MM-DD.`
- [x] Tasknote moved to `.flaitron/tasknote/archive/core/CORE-949.N.md`

## 🧩 Subtasks

- [x] Inventory cohort children's archived tasknotes — read each implementation child's Final Summary + Implementation Notes; capture deliverables in Discovery Notes
- [x] Walk `.flaitron/tasknote/README.md` §"AI-referenced docs" entries — cumulative doc-drift sweep
- [x] Cohort coherence pass — naming consistency, style parity, no contradictory cross-refs across the cohort's deliverables
- [x] Surface audit findings in Implementation Notes; file each miss as an open child row (Step 5)
- [x] Phase 4: flip `CORE-949.N` PLAN line to stub form + archive tasknote

## 🔗 Related

- [[CORE-EPIC-949]] — parent epic (gate-loop-hygiene)
- [[CORE-949.2]] — cohort child: shellcheck-drift-checks
- [[CORE-949.3]] — cohort child: updater-suite-wall-time
- [[CORE-949.4]] — follow-up filed by this audit: shellcheck-pin-binding

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** Operator invoked `/ft-close-epic CORE-949.N`; pre-flight passed. Cohort state at audit time: CORE-949.2 and CORE-949.3 both closed 2026-12-11 (commits `ba160401`, `c62ad107`); no open siblings, no early audit. The epic has no `.1` child: audit-repo supplied its Discovery (PLAN line). Model: `[moderate]` row on a heavy-tier model — overkill, proceed.

- [x] Read relevant source files — broad or unknown read set: consider a **probe** (`templates/subagent-probe-template.md`)

- [x] **Best Practices Review** — N/A: verification pass over shipped cohort deliverables, no new code or module boundary.

- [x] **Archive skim** — self-referential (the cohort notes are the archive entries); the predecessors that matter (CORE-851, CORE-904/910, CORE-924, CORE-716.3, CORE-360) are already cited and summarized in the cohort notes. `archive/core/` confirmed against the README table.

- [x] **Drift check** — cohort deliverables match HEAD: `ci.yml:107-116` and `install-test.yml:47-56` both pin shellcheck 0.11.0 at digest `8c3be12b…7198`; `tools/drift-checks.sh:56-58` header bullet present; `tools/update-adopters.test.mjs:131` repack line present; `docs/CONVENTIONS.md:60` names the lint step.

- [x] Asked clarifying questions OR logged "No clarifications needed" with explicit assumptions — one asked at the 🛠️ gate: how to handle the pin-binding gap. Operator chose to file a `.4` child (epic stays open).

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

- **CORE-949.2 (shellcheck-drift-checks):** CI `drift` job gains a pinned bash-dialect shellcheck 0.11.0 step (SHA-256 + `sha256sum -c`, `- name:` + `run:` so Pair H ignores it) ahead of `bash tools/drift-checks.sh`. Script went 13 findings → clean: reasoned `SC2016`/`SC1003,SC2088` directives, three `for x in $(grep …)` loops → `while read … done < <(…)`, header shape-rule bullet. `docs/CONVENTIONS.md` §"GitHub Actions CI" names the step. Scoped out: a local `just check` lint and a drift check binding the twin pin ("bump both together" comment only).
- **CORE-949.3 (updater-suite-wall-time):** one `git repack -a -d -q` of the temp mirror in the suite's root `before()` (+3-line comment). Updater suite 133 → ~28 s; `just check` 55–57 s quiet (≤ 120 s met), 126/126, no assertion changed. Re-scoped away from per-tag template sharing.
- **Pin-binding gap.** 949.2's Testing Notes call the duplicated shellcheck fetch "the same posture as the gitleaks and `coverage_pin` pins". The precedents differ: `coverage_pin` (CORE-924) is a drift check that mechanically binds its "bump both together" pair, while gitleaks has no binding check. The shellcheck twin pin (`ci.yml` ↔ `install-test.yml`) is comment-only today.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — N/A for the audit itself (verification pass). The inline fix extends `SECURITY.md`'s existing compromise-path list and gitleaks mitigation bullet; the filed `.4` names `coverage_pin` as its precedent.

- [x] **Minimal refactor gate** — no refactor. One doc fix inside the cohort's own blast radius; nothing else touched.

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior — N/A: doc-only fix.

**Implementation Notes:**

- **Cohort inventory:**
  - CORE-949.2: the CI `drift` job lints `tools/drift-checks.sh` with a pinned shellcheck 0.11.0, and the script is lint-clean.
  - CORE-949.3: a one-line mirror repack brings the updater suite from 133 s to ~28 s and `just check` to ~55 s.
  - Both meet the epic's two-part goal. Neither touches the other's files, so no regression path crosses between them.
- **Coherence findings:**
  - Naming and style match: the shellcheck step uses the install-test.yml fetch shape exactly, and the repack comment follows the suite's comment style. No contradictory cross-refs.
  - One stated-precedent mismatch: 949.2 calls its comment-only twin pin "the same posture as the gitleaks and `coverage_pin` pins", but `coverage_pin` is a binding drift check (Discovery Notes). Filed as a miss.
- **Inline fix:**
  - `SECURITY.md:190-191`: compromise path (3) now reads "a tampered gitleaks or shellcheck release tarball".
  - `SECURITY.md:225-226`: the gitleaks mitigation bullet gains one sentence saying the `drift` job's shellcheck tarball gets the same `sha256sum -c` check (`SHELLCHECK_SHA256`).
  - Why it was needed: 949.2 put a binary fetch into `ci.yml`, whose "all four jobs" threat model is what this section covers. 949.2's own sweep checked only the `supply_chain` line ("still accurate") and missed the enumerated paths.
- **Misses filed as child rows:**
  - [[CORE-949.4]] `[light]` shellcheck-pin-binding adds a `shellcheck_pin` drift check binding `SHELLCHECK_VERSION`/`SHELLCHECK_SHA256` across `ci.yml` and `install-test.yml`, modeled on `coverage_pin`. Operator chose child over note-only at the 🛠️ gate.
- **Open hand-offs:** none deferred. Neither cohort note defers an operator step.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code — N/A: no code changed.

- [x] Ran lint/type-check on changed code — `bash tools/drift-checks.sh` → 0 (covers the markdown edits: final newline, Pair Q citations, Pair R stub rows).

- [x] **Verification receipt** — `bash tools/drift-checks.sh` → 0, every check `ok`. Cohort deliverables re-verified at HEAD (Drift check above).

- [x] **External review** — N/A: the inline fix is two prose clauses in `SECURITY.md`; the facts it states (`SHELLCHECK_SHA256` + `sha256sum -c` in the `drift` job, same digest as `install-test.yml`) were read directly at `ci.yml:107-114` / `install-test.yml:47-54`.

- [x] (frontend) Asked the user for visual confirmation (`👁️ **CONFIRM**` on its own line) — N/A: no frontend.

**Testing Notes:**

- `bash tools/drift-checks.sh` → exit 0; no NEAR CAP, VACUOUS, or DRIFT lines.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry:
  - `SECURITY.md`: **updated** (shellcheck tarball added to the CI compromise paths and the pinned-tarball mitigation).
  - `docs/CONVENTIONS.md`: no change. The drift-job paragraph names the lint step (949.2), and the `coverage_pin` sentence stays accurate until `.4` lands.
  - `AGENTS.md`: no change. The drift-job paragraph ("runs every check in `bash tools/drift-checks.sh`") is still accurate, and its installer shellcheck lines are unaffected.
  - `README.md`: no change. The `.github/` line lists both workflows and doesn't describe their steps.
  - No change for the rest: `SPEC.md`, `docs/MIGRATION.md`, the three `AGENTS-snippet.md`, `CONTRIBUTING.md`, `docs/AGENT-NEUTRALITY.md`, `docs/PLATFORMS.md`, `claude/CAPABILITIES.md`, `docs/AGENT-COMPAT.md`, `docs/EXTERNAL-AGENTS.md`, `docs/WORKTREES.md`, `docs/VISION.md`. None describes the drift job's steps, the updater suite's runtime, or `just check` timing.

- [x] Closed — Acceptance ticked, YAML `status: completed`, PLAN.md line → stub (nested under CORE-EPIC-949), tasknote moved to `.flaitron/tasknote/archive/core/`

- [x] **Evidence-based recap** drafted — see Final Summary

- [x] **Learnings** — N/A. The `SECURITY.md` miss was a sweep that checked one line instead of the section around it. That fits the existing doc-drift sweep rule, and the always-loaded layer needs no new line.

**Final Summary:**

The CORE-EPIC-949 audit found the two children coherent. The drift gate is linted in CI, and `just check` runs in about 55 s. It also found two gaps. `SECURITY.md`'s CI threat model didn't name the new shellcheck tarball fetch; that's fixed inline. The two shellcheck pins are kept in step by a comment only; that's filed as CORE-949.4, which keeps the epic open.

- Changed: `SECURITY.md` (+4/−3), `.flaitron/PLAN.md` (CORE-949.4 filed, `.N` stubbed), this note.
- `touches:` reconciliation: declared `SECURITY.md` = changed `SECURITY.md` (plus PLAN.md and this note).
- Verification: `bash tools/drift-checks.sh` → 0.
- Parent: stays open on CORE-949.4. Its closure flips CORE-EPIC-949.

**Archived:** 2026-12-11
