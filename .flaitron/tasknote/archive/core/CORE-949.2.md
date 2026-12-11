---
title: shellcheck-drift-checks
status: completed
tags: []
created: 2026-12-11
due:
related-tasks: [CORE-EPIC-949, CORE-851, CORE-904, CORE-910, CORE-924]
touches:
  - .github/workflows/ci.yml
  - tools/drift-checks.sh
  - docs/CONVENTIONS.md
---

# CORE-949.2 | shellcheck-drift-checks

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[CORE-EPIC-949]]

## 🎯 Goal

Lint the drift gate itself: CI runs a pinned, bash-dialect shellcheck of `tools/drift-checks.sh`, and the file passes it clean.

## ✅ Acceptance

- [x] `tools/drift-checks.sh` is shellcheck-clean at the pinned version — `shellcheck -s bash tools/drift-checks.sh` → 0 (local 0.11.0, same as the pin)
- [x] The CI `drift` job carries a `- name:` + `run:` shellcheck step that fetches 0.11.0 under the same `SHELLCHECK_VERSION` / `SHELLCHECK_SHA256` + `sha256sum -c` shape as `install-test.yml` — `grep -A12 'name: shellcheck (bash' .github/workflows/ci.yml | grep -q 'sha256sum -c'` and `bash tools/drift-checks.sh supply_chain`
- [x] Pair H stays green: the step adds no `      - run: ` line — `bash tools/drift-checks.sh pair_h`
- [x] No check changes behavior — `just check` → 0 (every drift check passes, self-test included)
- [x] `docs/CONVENTIONS.md` §"GitHub Actions CI" describes the `drift` job's new step — `grep -q 'shellcheck' <(awk '/^The .drift. job runs/' docs/CONVENTIONS.md)`

## 🧩 Subtasks

- [x] `tools/drift-checks.sh`: per-line `# shellcheck disable=` + reason for the deliberate literals (SC2016 ×7 backtick regexes, SC1003 + SC2088 at the `'\'` / `'~/'` case patterns)
- [x] `tools/drift-checks.sh`: rewrite the three SC2013 `for x in $(grep …)` loops as `while IFS= read -r x; do … done < <(…)` (process substitution keeps `bad`/`n` in the current shell)
- [x] `tools/drift-checks.sh` header: one shape-rule bullet saying CI shellchecks the file
- [x] `.github/workflows/ci.yml` `drift` job: pinned shellcheck step ahead of the drift checks, comment naming the install-test.yml twin pin
- [x] `docs/CONVENTIONS.md`: drift-job paragraph names the step
- [x] Verify: shellcheck, `just check`

## 🔗 Related

- [[CORE-EPIC-949]] — parent epic (gate-loop-hygiene)
- [[CORE-851]] — `install-test.yml`'s pinned shellcheck job, the shape copied here
- [[CORE-904]] / [[CORE-910]] — `supply_chain` check that binds the new fetch's SHA pin
- [[CORE-924]] — last edit to log "CI does not shellcheck it"

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** `shellcheck -s bash tools/drift-checks.sh` (0.11.0) still exits 1 at HEAD `28f40742` with 13 findings on 11 lines, as the PLAN line describes. CI shellchecks only `install.sh` and its test (`install-test.yml`), so nothing lints the gate itself.

- [x] Read relevant source files — `.github/workflows/ci.yml`, `.github/workflows/install-test.yml`, `tools/drift-checks.sh` (header, `supply_chain`, each flagged line), `docs/CONVENTIONS.md` §"GitHub Actions CI", `justfile`

- [x] **Best Practices Review** — N/A for module boundaries: one CI step plus lint directives. Dependency direction is unchanged: the step reads the script and doesn't run it.

- [x] **Archive skim** — `archive/core/` (confirmed against the README table). Hits: CORE-851 (pin shape and the floating-runner reason), CORE-855 (pre-0.11 runner shellcheck renamed SC2329 → SC2317; moot here because the pin is fetched), CORE-904/910 (`supply_chain` requires `*_SHA256` env + `sha256sum -c` on any `releases/download` step), CORE-924 (logged the file's pre-existing findings and "CI does not shellcheck it").

- [x] **Drift check** — the PLAN line counts 11 notes. shellcheck prints 13 findings on 11 lines: SC2016 ×8 on 7 lines (two on line 1055), SC2013 ×3, and SC1003 + SC2088 sharing line 1045. The Pair H claim holds: `ci.yml`'s `drift` job writes its steps as `- name:` + `run:`. No other drift.

- [x] Asked clarifying questions OR logged "No clarifications needed" with explicit assumptions

  No clarifications needed. Assumptions:
  1. The step goes in the existing `drift` job (checkout-only), ahead of the drift checks, so a lint failure is named on its own.
  2. CI fails on any finding at default severity, so all 13 are cleared, not only SC2088. The literal-text findings (SC2016, SC1003, SC2088) are false positives by design and get per-line `disable` directives with a reason, matching the file's existing directives. SC2013 is a real robustness hint, so those three loops get the textbook `while read` rewrite, which behaves the same on whitespace-free tokens.
  3. There is no local `just check` mirror and no AGENTS.md §"Validation" line, because the PLAN line scopes this to CI. A header bullet in the script tells editors about the lint.
  4. The version pin is 0.11.0, the same version and digest as `install-test.yml`. A drift check binding the two pins is out of scope.

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

- Flagged lines at HEAD: 115, 116, 164, 165, 801, 883, 1055 (SC2016), 853, 880, 913 (SC2013), and 1045 (SC1003 + SC2088).
- A directive that precedes a compound command (`while … done < <(…)`) covers the whole command, redirect included. That is why the SC2016 hits at 164/165 and 1055 take a directive on their `while` line.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended an existing pattern or justified a new shape. The fetch step is `install-test.yml`'s shellcheck step copied with the target and dialect swapped; `- name:` + `run:` matches the `drift`/`secret-scan`/`coverage` steps; the directives follow the file's existing `# shellcheck disable=SCxxxx  # reason` form.

- [x] **Minimal refactor gate** — refactored only for Acceptance or touched-path coherence; deferred unrelated cleanup. The three SC2013 loop rewrites are the only non-directive edits, and Acceptance needs them (a clean lint).

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior. N/A: no new check, and the existing seeded-drift cases for `pair_m` / `pair_n` / `pair_o` in `tools/drift-checks.test.mjs` cover the three rewritten loops (green in `just check`).

**Implementation Notes:**

- `tools/drift-checks.sh`: 7 `SC2016` directives (`context_budget` ×2, `pair_b`'s `own=`, `pair_n`'s mirror grep, `pair_q`'s inner `while`) and one `SC1003,SC2088` directive on `pair_q`'s skip `case`. `pair_m` / `pair_n` / `pair_o` move from `for x in $(…)` to `while IFS= read -r x; do … done < <(…)`. Process substitution keeps `n` / `bad` in the check's own shell, and empty input still iterates nothing, so each `VACUOUS` floor still fires on an empty read. There is also one header shape-rule bullet.
- `.github/workflows/ci.yml`: the `drift` job gains `shellcheck (bash, tools/drift-checks.sh)` ahead of the drift step, with the same `SHELLCHECK_VERSION` 0.11.0 / `SHELLCHECK_SHA256` as `install-test.yml`. A comment names the twin pin and says to bump both together.
- `docs/CONVENTIONS.md` §"GitHub Actions CI": the drift-job paragraph now names the lint step (+170 chars).

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code

- [x] Ran lint/type-check on changed code

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) Asked the user for visual confirmation (`👁️ **CONFIRM**` on its own line). N/A: no frontend surface.

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

- `shellcheck -s bash tools/drift-checks.sh` (0.11.0) → 0 (HEAD: 1, 13 findings on 11 lines)
- `grep -A12 'name: shellcheck (bash' .github/workflows/ci.yml | grep -q 'sha256sum -c'` → 0
- `bash tools/drift-checks.sh supply_chain pair_h context_budget pair_m pair_n pair_o pair_q` → 0 (the one `NEAR CAP` line, `ft-open-epic/SKILL.md` 95%, predates this task; CORE-950.2 tracks it)
- `grep -q 'shellcheck' <(awk '/^The .drift. job runs/' docs/CONVENTIONS.md)` → 0
- `ruby -ryaml` load of `ci.yml` → 0; `drift` steps are checkout, shellcheck, drift checks, in that order
- External review, first pass: `/code-review medium` reviewed the unpushed upstream range (the CORE-EPIC-948 commits) instead of this diff. That range is out of bounds per the `/ft-task` Phase 3 rule, so its three findings (`.cursor/skills` compat prune and shadow probes in `wiring.mjs`, `install.sh`, `ft-update`) were not graded here and were surfaced to the operator.
- External review, second pass: a scoped non-author agent reviewed `git diff` of the three touched files. No blockers; all five Acceptance items confirmed, including the loop rewrites tested under `/bin/bash` 3.2.57 `-e` with empty input (VACUOUS still fires) and the self-test at 51/51. Notes: (1) the directives at the two `while … done < <(…)` loops scope to the whole loop, which contradicted the new header's "per-line" wording. Fixed: the header now says "on the narrowest command shellcheck scopes it to". (2) The existing `SC2254` directive in the dispatcher had no reason, against the new header rule. Fixed: it now gives one. The two dispatcher-adjacent `SC2016` directives at `supply_chain` that it reports as now-unneeded predate this diff and are harmless, so no action.
- After the fixes: `shellcheck -s bash tools/drift-checks.sh` → 0; `bash tools/drift-checks.sh pair_m pair_n pair_o pair_q context_budget final_newline` → 0; `node --test tools/drift-checks.test.mjs` → 51/51.
- `just check` → 0 (viz test/typecheck/lint/build, updater suite + `node --check` roster, drift self-test, all 29 drift checks ok)
- Duplication: the shellcheck fetch block now appears in two workflows. That's accepted and commented ("bump both together"), the same posture as the gitleaks and `coverage_pin` pins. No dead code, and no stale docs after the CONVENTIONS edit.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update. `docs/CONVENTIONS.md`: updated (the drift-job paragraph names the lint step). `AGENTS.md`: no change; its drift paragraph ("runs every check in `bash tools/drift-checks.sh`") is still accurate, and a local-lint line was weighed and left out (195 chars of headroom under the 10,091 budget; the script header carries it). `SECURITY.md`: no change (the `supply_chain` line is still accurate). `README.md`, `SPEC.md`, `docs/MIGRATION.md`, the three snippets, `CONTRIBUTING.md`, `docs/AGENT-NEUTRALITY.md`, `docs/PLATFORMS.md`, `claude/CAPABILITIES.md`, `docs/AGENT-COMPAT.md`, `docs/EXTERNAL-AGENTS.md`, `docs/WORKTREES.md`, `docs/VISION.md`: no change (none describes the drift job's steps or the script's lint state).

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — anything the always-loaded layer (AGENTS.md / README §AI-referenced docs) should carry? N/A. The lint rule lives in the script's own header, where an editor of it reads it. Separately, the path-access hook rejects Bash commands whose literal text contains `'~/'` or `/word` regex fragments, so that text has to come from a file.

**Final Summary:**

The drift gate now gets linted itself. CI's `drift` job runs a pinned bash-dialect shellcheck 0.11.0 (same version and SHA-256 as `install-test.yml`, `- name:` + `run:` so Pair H never sees it) before `bash tools/drift-checks.sh`. The script went from 13 findings on 11 lines to clean: the deliberate literal backticks (SC2016), backslash (SC1003) and `~/` prefix (SC2088) take reasoned directives, and the three SC2013 `for x in $(grep …)` loops in `pair_m` / `pair_n` / `pair_o` became `while read … done < <(…)`, which behaves the same and no longer word-splits.

- Changed: `.github/workflows/ci.yml` (+19), `tools/drift-checks.sh` (+18/−7, including a header shape-rule bullet and a reason on the dispatcher's `SC2254`), `docs/CONVENTIONS.md` (one clause).
- `touches:` reconciliation: declared 3, changed the same 3 (plus PLAN.md and this note).
- Verification: shellcheck → 0, `just check` → 0, drift self-test 51/51, `supply_chain` / `pair_h` ok.
- Maintainability: a new shellcheck finding in the gate now fails CI on the commit that adds it. The fetch block is duplicated across two workflows, with a "bump both together" comment and no binding check.

**Archived:** 2026-12-11
