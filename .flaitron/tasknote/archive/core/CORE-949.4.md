---
title: shellcheck-pin-binding
status: completed
tags: []
created: 2026-12-11
due:
related-tasks: [CORE-EPIC-949, CORE-949.2, CORE-949.N, CORE-924]
# Optional planning keys — omit when absent (SPEC.md §Tasknote frontmatter).
# Omitted means undeclared, not "touches nothing" / "safe with everyone".
touches:
  - tools/drift-checks.sh
  - tools/drift-checks.test.mjs
  - docs/CONVENTIONS.md
  - .github/workflows/install-test.yml
# blocked-by:
#   - TASK-ID
# parallel-safe-with:
#   - TASK-ID
# supersedes:
#   - TASK-ID
---

# CORE-949.4 | shellcheck-pin-binding

[← PLAN.md](../PLAN.md) · ✅ Completed · 🔗 [[CORE-EPIC-949]]

## 🎯 Goal

A `shellcheck_pin` drift check fails CI when `SHELLCHECK_VERSION` or `SHELLCHECK_SHA256` differ between `ci.yml` and `install-test.yml`, so the two shellcheck pins are bound by a check instead of a comment.

## ✅ Acceptance

- [x] `shellcheck_pin` passes on the current tree and exits 1 `PIN DRIFT` when either variable differs — `bash tools/drift-checks.sh shellcheck_pin`
- [x] The self-test seeds a drift for it and asserts the finding — `node --test tools/drift-checks.test.mjs`
- [x] The script stays shellcheck-clean — `shellcheck -s bash tools/drift-checks.sh`
- [x] `docs/CONVENTIONS.md` names the check among the "automate a rule stated elsewhere" checks — `grep -q 'shellcheck_pin' docs/CONVENTIONS.md`
- [x] Every drift check and budget still passes — `bash tools/drift-checks.sh`

## 🧩 Subtasks

- [x] Add `shellcheck_pin()` after `coverage_pin` in `tools/drift-checks.sh`, plus its name in the header's "automate a rule stated elsewhere" paragraph
- [x] Add a `shellcheck_pin` seed to `tools/drift-checks.test.mjs`
- [x] Name the check in `docs/CONVENTIONS.md` (the "Three more" sentence) and point `install-test.yml`'s "bump both together" comment at it
- [x] Verify: the new check, the self-test, shellcheck, the full drift run

## 🔗 Related

- [[CORE-EPIC-949]] — parent epic
- [[CORE-949.N]] — the audit that filed this follow-up
- [[CORE-949.2]] — added the second shellcheck pin
- [[CORE-924]] — `coverage_pin`, the precedent

---

## 📝 Phase 1: Discovery

- [x] Reviewed the task entry in PLAN.md

- [x] **Relevance Assessment**

  **Verdict:** Proceed
  **Rationale:** the gap is live — `ci.yml:107-108` and `install-test.yml:47-48` carry identical shellcheck pins and only the `install-test.yml` comment says "bump both together"; the PLAN line matches HEAD.

- [x] Read relevant source files — broad or unknown read set: consider a **probe** (`templates/subagent-probe-template.md`)

- [x] **Best Practices Review** — code or module-boundary work: responsibilities, dependency direction, abstractions, duplication (otherwise `N/A` with reason)

- [x] **Archive skim** — grep `.flaitron/tasknote/archive/<area>/` for the paths in scope and follow Related / `supersedes` / ⚠️ pointers; more than ~3 hits → hand the reading to a **probe**; re-check `<area>` against the README table before logging "no prior tasknotes"

- [x] **Drift check** — cited paths, lines, and hypotheses match current code, **and** the plan matches its `PLAN.md` line and the SPEC (read both, don't recall them); flag any drift before re-interpreting the task

- [x] Asked clarifying questions OR logged "No clarifications needed" with explicit assumptions

- [x] Subtasks above populated with ordered steps; YAML `touches:` declared (omit only with no file deliverable)

**Discovery Notes:**

- Read set: `coverage_pin` (`tools/drift-checks.sh:1315-1337`) and its seed (`tools/drift-checks.test.mjs:336-346`); both workflows' shellcheck steps; the dispatcher (`fns=` reads any column-0 `name() {`, so no registration list); the header's "automate a rule stated elsewhere" paragraph (`:24-27`); `docs/CONVENTIONS.md:60`. `docs/CONVENTIONS.md` is not a `docs/CONTEXT-BUDGET.md` row, so a one-clause edit has no budget to trip.
- Best Practices: `N/A` — a drift check, no module boundary. Extends the `coverage_pin` shape: read both sides with plain sed, `VACUOUS` when a side reads empty, `PIN DRIFT  <what>  <a> vs <b>`, `n` counter floor.
- Archive skim: `grep -l` of the touched paths over `archive/core/` → `CORE-949.2` (added the second pin; its note calls the pair "the same posture as … `coverage_pin`"), `CORE-949.N` (filed this row; names the gap). Both read, nothing contradicts.
- Drift check: `PLAN.md` line matches the note; both `ci.yml:107-108` and `install-test.yml:47-48` hold `0.11.0` / `8c3be12b…7198` today. No drift.
- Design: each var appears once per file today, but the read is the whole file, not scoped to a job. A second `SHELLCHECK_*` env in either file would then read as several lines; the check compares the sorted-unique set, so a split pin inside one file fails as drift rather than comparing the first match. Mirrors `coverage_pin`'s scoping goal without needing a job boundary the files don't have.
- Clarifying questions: No clarifications needed. Assumptions: finding text mirrors `coverage_pin` (`PIN DRIFT  shellcheck-version  ci.yml X vs install-test.yml Y`); the check compares the two values, it does not validate the digest's 64-hex shape (`supply_chain` already holds `*_SHA256` to a literal 64-hex).
- Exit gate: Discovery surfaced no significant deviation → skip 🛠️.

## 🛠️ Phase 2: Execution

- [x] **Pattern survey** — extended an existing pattern or justified a new shape

- [x] **Minimal refactor gate** — refactored only for Acceptance or touched-path coherence; deferred unrelated cleanup

- [x] Implemented the minimal solution

- [x] Updated/added tests for non-trivial behavior

**Implementation Notes:**

- `shellcheck_pin()` sits after `coverage_pin` in `tools/drift-checks.sh`, same shape: a `for var in SHELLCHECK_VERSION SHELLCHECK_SHA256` loop, `VACUOUS` on an unread side, `PIN DRIFT  <var>  ci.yml <a> vs install-test.yml <b>`, `n` floor. Each side is the sorted-unique set of that file's values (`sort -u | paste -sd, -`), so no job scoping is needed.
- Header paragraph, `docs/CONVENTIONS.md` ("Four more … `CORE-949.4`"), and `install-test.yml`'s "bump both together" comment now name the check. `ci.yml` has no such comment and was left alone.
- Seed in `tools/drift-checks.test.mjs`: install-test.yml's version → `0.0.0-zz`, digest → `zz`; asserts both findings.

## 🧪 Phase 3: Testing & Linting

- [x] Ran targeted test suite for changed code

- [x] Ran lint/type-check on changed code

- [x] **Verification receipt** — each Acceptance verify command in Testing Notes as `command → exit code` (+ first failure line); changed code free of duplication, dead code, and stale docs (otherwise `N/A` with reason)

- [x] **External review** — a non-author context graded the diff against `## ✅ Acceptance`; findings recorded below (**blocker** → back to Phase 2; **note** → fixed or filed), or `N/A` with reason

- [x] (frontend) `N/A` — no UI Asked the user for visual confirmation (`👁️ **CONFIRM**` on its own line)

**Choosing a test strategy:** see SPEC.md §"🧪 Phase 3: Testing & Linting".

**Testing Notes:**

Verification receipt (final tree):

```text
bash tools/drift-checks.sh shellcheck_pin     → 0 (shellcheck_pin ok)
node --test tools/drift-checks.test.mjs       → 0 (52 pass, 0 fail; "shellcheck_pin fails on its seeded drift" included)
shellcheck -s bash tools/drift-checks.sh      → 0
grep -q shellcheck_pin docs/CONVENTIONS.md    → 0
bash tools/drift-checks.sh                    → 0 (every check ok)
```

Duplication / dead code / stale docs: none — the check copies `coverage_pin`'s shape, not its text; no `ci.yml` comment names the pair, so none is stale. The "seventeen functions" count in `docs/CONVENTIONS.md` is the release-walk set, which excludes `coverage_pin` and `shellcheck_pin` alike, so it stays.

External review — `/code-review medium` (forked, non-author context), 5 findings:

1. `tools/drift-checks.sh` — the read matches single-quoted values only, so a double-quoted or bare bump reads VACUOUS. **Fixed**: the VACUOUS message now says "not read as a single-quoted value". The check keeps `coverage_pin`'s single-quote contract; re-run: shellcheck 0, self-test 52/52.
2. `docs/CONVENTIONS.md` — "seventeen functions" is stale. **Declined (reviewer misread)**: that sentence counts the release walk's `pair_*`-and-named set, and `shellcheck_pin` is not in it, as `coverage_pin` is not.
3. `install.sh` (cursor dir dropped from the ft-adopt scan), `tools/update-adopters/wiring.mjs` (cursor surface removed), `tools/install.test.sh` (weak `.cursor` assertion) — **not graded**. None is in this task's diff (`git diff HEAD --stat` over the three → empty); they come from the CORE-948 cursor removal already committed. They are surfaced to the operator in the recap, not filed from this note.

## 🚀 Phase 4: Closure

- [x] **Doc-drift sweep** — per `.flaitron/tasknote/README.md` §"AI-referenced docs" entry: "no change" or the update

- [x] Closed — Acceptance ticked or annotated (`N/A` / not met + reason), YAML `status: completed`, PLAN.md line → `Completed YYYY-MM-DD.` stub (standalone → top of `## Completed`; epic child → stays nested under its parent); a section this move leaves empty gets its `(none)` back (see `SPEC/plan-filing.md` §"Empty-section placeholder" if unclear), then tasknote moved to `.flaitron/tasknote/archive/<area>/`

- [x] **Evidence-based recap** drafted — changed files, verification results, refactors, doc verdict, `touches:` reconciliation (`git diff --name-only` vs declared), maintainability effect

- [x] **Learnings** — anything the always-loaded layer (AGENTS.md / README §AI-referenced docs) should carry? `N/A` or the line

**Final Summary:**

The two shellcheck pins are now bound by a check instead of a comment. `shellcheck_pin` in `tools/drift-checks.sh` reads `SHELLCHECK_VERSION` and `SHELLCHECK_SHA256` from `ci.yml` and `install-test.yml` and fails `PIN DRIFT` when either differs, or `VACUOUS` when one side reads empty. It copies `coverage_pin`'s shape, and the self-test seeds a drift for it.

- Changed: `tools/drift-checks.sh` (+28/−4: the check and its header sentence), `tools/drift-checks.test.mjs` (+10), `docs/CONVENTIONS.md` (one sentence), `.github/workflows/install-test.yml` (comment only: names the check), `.flaitron/PLAN.md`, this note.
- `touches:` reconciliation: declared 4, changed the same 4 (plus PLAN.md and this note).
- Verification: the receipt above, all exit 0; drift self-test 52/52.
- Doc-drift sweep: `docs/CONVENTIONS.md` **updated**; every other AI-referenced doc **no change** (no behavior, skill, or roster surface moved).
- Review: one nit fixed (VACUOUS wording), one declined, three findings outside this diff (CORE-948 cursor removal) left for the operator.
- Maintainability: a bump to one shellcheck pin without the other now fails the `drift` job on that commit. This is the last child, so the closure flips `CORE-EPIC-949`.
- Learnings: `N/A`.

**Archived:** 2026-12-11
