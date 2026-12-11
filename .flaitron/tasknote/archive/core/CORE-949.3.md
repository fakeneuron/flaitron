---
title: updater-suite-wall-time
status: completed
tags: [tooling, tests, performance]
created: 2026-12-11
due:
related-tasks: [CORE-EPIC-949, CORE-949.2, CORE-716.3, CORE-360]
touches:
  - tools/update-adopters.test.mjs
---

# CORE-949.3 | updater-suite-wall-time

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[CORE-EPIC-949]]

## 🎯 Goal

Cut `tools/update-adopters.test.mjs` wall time by removing its dominant fixture cost, changing no assertion, so `just check` runs in ≤ 2 min.

## ✅ Acceptance

- [x] Suite passes with no test dropped (126/126) — `node --test tools/update-adopters.test.mjs`
- [x] No assertion changed: the test-file diff adds only the mirror repack and its comment — `git diff -U0 tools/update-adopters.test.mjs | grep -E '^[-+][^-+]' | grep -c assert` prints `0`
- [x] `just check` wall time ≤ 120 s — `time just check` (exit 0)
- [x] Syntax and drift checks clean — `node --check tools/update-adopters.test.mjs && bash tools/drift-checks.sh`

## 🧩 Subtasks

- [x] Profile the baseline suite per group (TAP `duration_ms`)
- [x] Profile one `makeAdopter`: clone vs checkout vs copy, before and after repacking the mirror
- [x] Repack the shared mirror once in the root `before()` hook, with a comment naming why
- [x] Re-time the suite and `just check`; confirm 126/126

## 🔗 Related

- [[CORE-EPIC-949]] — parent epic (gate-loop-hygiene)
- [[CORE-716.3]] — predecessor: `clone -n` + group concurrency (52 → 24 s); measured `cp -R` template sharing as no faster than clone + checkout
- [[CORE-360]] — set up the shared local mirror "for speed"

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Re-scope
  **Rationale:** The wall-time goal stands, but the cost is not per-test fixture work that sharing would remove. Each `--no-hardlinks` clone copies the mirror's ~2,600 loose object files. Repacking the mirror once per suite cuts 133 → 51 s with no other change, so the PLAN line's mechanism (share historical-tag clones per suite) is replaced.

- [x] Read relevant source files — `tools/update-adopters.test.mjs` (root `before`/`after`, `makeAdopter`, the five `GROUP_CONCURRENCY` groups, the wiring suites), `justfile` `check` recipe

- [x] **Best Practices Review** — test-harness-only change; the mirror is already the suite's shared, read-only object source, so preparing it once in the root `before()` adds no new responsibility or coupling between tests. No production code touched.

- [x] **Archive skim** — `archive/core/` confirmed against the README table (`CORE-*` → `archive/core/`). 213 notes cite the test file; filtered by runtime terms to CORE-716.3, CORE-372, TEST-002.3/003/004. Load-bearing: [[CORE-716.3]] measured `clone -n` ~0.28 s and `cp -R` of a template ~0.7 s ("template-copy sharing would not pay"), and kept `--no-hardlinks` because "hardlinks aren't the cost". Its review finding 2 also cleared `--no-hardlinks` on a then-packed source. TEST-003 owns the `latest`/`previous` pair selection (untouched here).

- [x] **Drift check** — PLAN line's "126 tests" matches; "142 s" measured as 133 s here (load 10–14). The mechanism has drifted: the cost is the loose-object count of the source repo, which `--no-hardlinks` copies per clone and which grows between auto-gc runs (default threshold ~6,700). That explains 24 s at CORE-716.3 rising to 142 s with no harness change. No SPEC contract touched.

- [x] Asked clarifying questions OR logged "No clarifications needed" with explicit assumptions — No clarifications needed. Assumptions: repacking the temp mirror (never `FLAITRON_REPO`) is in bounds for "no assertion changes"; per-tag template sharing is dropped as unnecessary (target met without it, and CORE-716.3 measured copying as slower than clone + checkout). The 🛠️ gate carries the mechanism change for the operator to overrule.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

- **Baseline (HEAD, load 10–14):** `node --test --test-reporter=tap` → 126/126, 133.4 s. Groups run one after another, so their times add up: dry-run CLI 27.1, checkAdopter 24.2, sandboxed --apply 20.9, skill wiring 18.4, discoverAdopters 14.6 (serial), applyBump rollback 8.2, rest < 5 each.
- **Per-fixture profile (load ~13, 1,673-file tree at v8.6.0):** `clone -n --local --no-hardlinks` 0.5–1.1 s; checkout 0.3–0.6 s; `clone --local` (hardlinks) 1.1–1.6 s; `clone --shared` 0.16 s; `cp -R` template 2.0–3.6 s; `cp -cR` (APFS clonefile) 0.7–1.3 s. Copies lose, as CORE-716.3 found.
- **Root cause:** the mirror (a `--no-hardlinks` clone of the source) carries the source's loose objects: 2,600 files under `objects/`. `git repack -a -d` on the mirror (3.4 s, once) leaves 155 files, and each fixture clone drops to 0.18–0.26 s.
- **Prototype (one added line in root `before()`):** suite 126/126 in 51.0 s at load ~13–14; full `just check` exit 0 in 74 s (updater suite 40.9 s inside it).
- **Per-tag template sharing** (the PLAN line's mechanism) is not pursued: the remaining per-fixture cost is the checkout itself, which a copy does not beat.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended an existing pattern or justified a new shape

- [x] **Minimal refactor gate** — refactored only for Acceptance or touched-path coherence; deferred unrelated cleanup

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior

**Implementation Notes:**

- **Pattern survey:** extends the suite's existing root `before()`, which already builds the shared mirror; one `gitQuiet(..., 'repack', '-a', '-d', '-q')` after the clone, with a 3-line comment naming why. No new helper.
- **Minimal refactor gate:** no refactor. `makeAdopter`, `--no-hardlinks`, and the concurrency groups are untouched; per-tag template sharing dropped at the 🛠️ gate (operator `go` on the Re-scope).
- **Tests:** none added. The change is the harness; all 126 existing tests keep their assertions. The suite's root `after()` still asserts source refs are unchanged, which guards that the repack stays on the temp mirror.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code

- [x] Ran lint/type-check on changed code

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) N/A — no frontend. Asked the user for visual confirmation (`👁️ **CONFIRM**` on its own line)

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

- **Receipt so far** (final code):
  - `node --test tools/update-adopters.test.mjs` (inside `just check`) → exit 0, 126/126 on all three runs.
  - `git diff -U0 tools/update-adopters.test.mjs | grep -E '^[-+][^-+]' | grep -c assert` → `0`; the diff is the comment plus the one `repack` line.
  - `node --check tools/update-adopters.test.mjs && bash tools/drift-checks.sh` → exit 0 (drift checks ran inside each `just check`; the one NEAR CAP line is the existing `ft-open-epic/SKILL.md` advisory CORE-950.2 owns).
  - `time just check` → exit 0 each run, **122 / 101 / 129 s** (median 122 s) at load 9–21 on 8 cores. **Not met yet.** The prototype (same code, no comment) ran 74 s at load 10–13. The updater suite took 41–59 s against the 133 s baseline. The overrun is contention: `tools/drift-checks.test.mjs` swung 13.5–33.8 s across runs with no change to it.
- **Parked** at the operator's choice (CORE-716.3 precedent): on resume, re-time 3 `just check` runs at load ≤ 8 and tick or annotate the ≤120 s criterion, then close.
- **Resumed 2026-12-11 (load 2.0–6.2 on 8 cores), final receipt:**
  - `time just check` → exit 0, **55 / 55 / 57 s**. Met (≤ 120 s).
  - `node --test tools/update-adopters.test.mjs` (inside each run) → 126/126, `duration_ms` 28.5 / 28.1 / 28.6 s (baseline 133 s); `drift-checks.test.mjs` 51/51 at 11.8–12.4 s.
  - `git diff -U0 75a51478~1 75a51478 -- tools/update-adopters.test.mjs | grep -E '^[-+][^-+]' | grep -c assert` → `0` (the change is committed in the park commit, so the check diffs that commit, not the working tree).
  - `bash tools/drift-checks.sh` (inside each run) → exit 0, every pair `ok`.
- **Structural quality:** no duplication or dead code; no public-surface growth (test file only); no doc cites the suite runtime (`grep` of `docs/ SPEC/ README.md CONTRIBUTING.md` for `142 s` / wall-time terms → none).
- **External review:** `N/A` — the diff is one `git repack` call plus a comment, too small to grade. Its one risk, a repack reaching `FLAITRON_REPO`, is ruled out by the call's explicit `join(mirrorDir, 'core')` path and guarded by the existing `after()` source-refs assertion.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — anything the always-loaded layer (AGENTS.md / README §AI-referenced docs) should carry? `N/A` or the line

**Final Summary:**

- **Doc-drift sweep:** no change. `grep` of `docs/ SPEC/ README.md CONTRIBUTING.md AGENTS.md justfile` for runtime claims (`142 s`, `133 s`, `2 min`, `two minutes`, `wall time`) → no hits.
- **Recap:** one file changed, `tools/update-adopters.test.mjs`: a `git repack -a -d -q` of the temp mirror in the root `before()`, plus a 3-line comment (landed in park commit `75a51478`). Updater suite 133 → ~28 s, `just check` 55–57 s on a quiet host (122 s median under load 9–21). 126/126, no assertion changed. No refactors. `touches:` reconciliation: declared `tools/update-adopters.test.mjs` = changed `tools/update-adopters.test.mjs`. Maintainability: neutral. One line, guarded by the existing `after()` source-refs assertion.
- **Learnings:** N/A. The why (a `--no-hardlinks` clone copies the source's loose objects file by file) lives in the code comment where the next editor meets it, and nothing in the always-loaded layer needs it.

**Archived:** 2026-12-11
