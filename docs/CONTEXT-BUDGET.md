# Context budget

Per-file byte budgets for the surfaces an agent loads to run one flaitron task,
and the measured ledger of what each surface costs today.

This is a **mechanism** under [SPEC.md](../SPEC.md) Core Principle #3 ("One task
per context window"), not a new principle. [[CORE-382]] deliberately demoted
context economy from flaitron's pitch to a mechanism; this doc keeps it there.
Nothing below is a promise about how any particular agent allocates its window —
it is a promise flaitron makes about the size of the files it ships.

> **This doc is read at release time, not at task time.** It is not part of the
> always-loaded set it measures, and adding it there would defeat its own point —
> [[CORE-194.1]] declined a `CONTEXT.md` mega-doc for exactly that reason
> ("always-loaded competes with SPEC + SPEC modules + currently-loaded SKILL for
> context budget"). Read it when cutting a release, when a budget is questioned,
> or when planning a split.

## Why byte budgets

[[CORE-EPIC-223]] split `SPEC.md` at ~40,000 chars into `SPEC/gates.md` and
`SPEC/tasknote-selection.md`, projecting `SPEC.md` down to ~24,700. Its Phase 3
verified the result with `wc -c` and recorded the margin. Three months later
`SPEC.md` was 77,322 and `gates.md` 51,812 (measured at [[CORE-535.1]]).

Nothing went wrong except that no number was ever written down. The split had no
ratchet, so every task after it added a paragraph and none subtracted one, and
the ~40,000 figure survived only as an oral working number — [[CORE-508]] went
looking for it and found no cap in `SPEC.md`, `SPEC/`, `docs/`, `AGENTS.md`, or
`CONTRIBUTING.md`. The budgets below are that missing ratchet.

**Bytes, not tokens.** `wc -c` is exact, reproducible, and needs no tooling
(Core Principle #2, Zero scripts). Tokens are roughly chars/4 for English
markdown — good enough to reason with, too tokenizer-dependent to gate on.

## Budgets

Checked on every push by the CI `drift` job and at every release cut by
`/ft-release` §7.1 (see "How this is enforced").

| Surface | Budget (chars) | Why this number |
|---|---|---|
| `SPEC.md` | 48,000 | The always-loaded contract, read in full by every lifecycle skill. Sized to hold ~2 substantial contract-edit working units (a substantial edit runs +1,127 to +2,957 chars — see `gates.md`'s row for how the unit is measured). Extract-don't-raise is the standing remedy when headroom erodes; cap history below. |
| `SPEC/gates.md` | 19,500 | Lazy in principle, per-task in practice: the first conditional gate loads it, and almost every task hits one. Sized to hold ~2 substantial gate-contract edits (~2,500 chars each) since the flag-posture split moved a chunk of the old cap's headroom out; cap history below. |
| `SPEC/gate-postures.md` | 22,000 | The `--fast` / `--unattended` postures and the flag×surface matrix, split out of `gates.md`. Budgeted although lazy — a split that un-budgets what it moves has gamed the number rather than met it (§Ledger, lazy fragments). Sized to file size plus ~1.5 working units (~1,400 chars per substantial posture edit); on a three-edit sample the next substantial posture edit should trim or extract before this cap raises. |
| `SPEC/post-closure.md` | 10,000 | The three post-archive steps — commit decision, 🏁 marker (rotation count included) plus next-move suggestion, copy-paste line — split out of `SPEC.md`. Budgeted although lazy — it arrives only at a closing runner's final step, once the tasknote is archived — for the same un-budgets-what-it-moves reason as `gate-postures.md`. Sized like its siblings: the file plus ~1.5 working units. |
| `SPEC/task-line-segments.md` | 10,000 | The per-segment table, the worked examples, and the `[unattended]`-candidacy proposal contract, split out of `SPEC.md` §"Task-line format". Budgeted for the same reason as its siblings. Sized like its siblings: the file plus ~1.5 working units. The split point is read-vs-write, not frequency — a runner *capturing* a row at Step 1 needs only the grammar block and the ordering rule, both of which stay in `SPEC.md`; the per-token write semantics travel here. |
| `SPEC/tasknote-selection.md` | 12,500 | The use/skip routing, the filing-discipline word budget, and the downstream-impact scan. Lazy by declaration, near-universal in practice: every filing and runner skill cites it, so it is budgeted like its loaded siblings. Sized like them: the file plus ~1.5 working units. |
| `claude/skills/*/SKILL.md` | 33,000 | One skill body is loaded per task, on top of `SPEC.md`. Sized to give the largest ordinary body, per §"Skill bodies" (the numbers live there, not here: [[CORE-793]] retired this cell's restatement after it drifted from the ledger) — under one working unit of headroom, so its next substantial edit extracts a lazy fragment (a substantial skill edit runs +1,187 to +3,390 chars). `ft-task` has its own row below ([[CORE-857.4]]). Extracting a lazy fragment ([[CORE-556.2]]) is the preferred remedy over raising this cap when a body is genuinely overgrown rather than merely near its line. |
| `claude/skills/ft-task/preamble.md` | 9,000 | The one `ft-task` fragment read on **every** run — the Step 1 / 1.5 preamble, single-sourced rather than branch-gated ([[CORE-724.4]]). Budgeted because a fragment that loads every run is body by another name, and leaving it uncapped would let the `SKILL.md` row be met by moving bytes. Sized like `post-closure.md`: the file plus ~1.5 working units at [[CORE-724.4]]; [[CORE-857.5]]'s tier advisory left 476, about a third of a sibling unit (~1,400), so the next edit here trims or extracts before this cap raises. |
| `claude/skills/ft-task/SKILL.md` | 27,000 | More specific row wins. The runner body every `/ft-task` reads before any Phase 1 write, on top of `SPEC.md` and `preamble.md`. Given its own row once its restatements of the modules it loads were cut to pointers ([[CORE-857.4]]), so the cut ratchets instead of regrowing under the glob's 33,000. Sized to file size plus one upper-bound substantial skill edit (+3,390; the range runs from +1,187); a new mode at that scale extracts a lazy fragment, as each flag mode already has. |
| `claude/skills/ft-release/SKILL.md` | 33,000 | More specific row wins. A release cut is a whole-repo motion whose skill is loaded alone, never alongside a tasknote, and this body is already post-trim ([[CORE-507]] cut it from ~77,000 to 37,274; [[CORE-920.4]] to 31,264). Budgeted rather than exempted so it still ratchets. Sized at [[CORE-920.4]] to the body plus ~1.5 working units (a substantial edit ran +328 to +1,001 over the last twenty-five touching commits). That headroom sits under 5%, so NEAR CAP at 97%: about one upper-bound unit (990 chars) is left when it fires, as for the snippet row ([[CORE-891]]). |
| `claude/skills/ft-release/**` | 104,000 | Directory total — every file under the skill, summed, not a per-file cap. The row above caps only the body, and the ledger's own §"Skill bodies" note says why that is not enough: fragments defer load, they do not remove it, and a release cut walks every fragment in this directory on every cut. Sized to the directory's measured total plus ~1.5 working units — a working unit here is a new mirror pair or CI binding, which across the last twenty touching commits ran +4,000 to +5,300. Re-sized on that rule at [[CORE-920.4]] after its trim (95,996 + 1.5 × 5,300, rounded). |
| `SPEC/procedures/ft-task.md` | 25,000 | The always-loaded runner body for Codex/Cursor/Grok tasks — this project's non-Claude equivalent of `claude/skills/ft-task/SKILL.md`, read in full on every such task's cold start. Sized like its lazy-but-near-universal siblings: file size plus ~1.5 working units (a substantial edit runs +524 to +892 chars, a routine one +1 to +420, measured at [[CORE-857.2]]), re-sized at [[CORE-920.N]] after [[CORE-920.3]]'s trim to 23,667. That headroom is about 5%, so the flat 95% line would fire almost at once. NEAR CAP at 97% instead: about 750 chars, most of one upper-bound unit, is left when it fires, as for the snippet row ([[CORE-891]]). An edit past that offsets its growth with a pointer-not-narrate trim before this cap raises. A new mode at [[CORE-473.4]]'s scale is the case §"Known over budget" exists for. |
| `claude/AGENTS-snippet.md` | 12,100 | Adopter-side always-loaded: its fenced paste-block sits in every adopter's `AGENTS.md`, re-synced by `/ft-update` on each bump. The row caps the whole file, since `context_budget` measures files, so setup prose outside the fence counts too, conservatively. Sized like its siblings: the file plus ~1.5 working units (a substantial edit runs +154 to +363 chars, a routine one 0 to +73, over the last twenty touching commits at [[CORE-881]]), re-sized at [[CORE-920.N]] after [[CORE-920.3]]'s trim to 11,574. The unit is small, so that headroom sits under 5%, and the flat 95% line would fire from the start. NEAR CAP at 97% instead: about one upper-bound unit (363 chars) is left when it fires ([[CORE-891]]). |
| `templates/subagent-probe-template.md` | 5,200 | The probe brief and return shape. Budgeted although a template, unlike the seeds exempted below: a seed is written out as a file the project owns, but this one is never written out. Its text is briefed into a probe, from the task's own context, every time a probe is run. On the Codex/Cursor/Grok path that is each graded Phase 3 review (§"Variant — review probe", `SPEC.md` §"Who reviews"). On any path it also covers an optional Phase 1 probe and `/ft-refactor`'s survey. Sized at [[CORE-890]] like its siblings, the file plus ~1.5 working units (5,105), rounded up to the next 100. That leaves 212 chars, ~2.7 units at the routine upper bound of +78 over its eight touching commits (one −71 is offset by a +71). The one outlier, +2,043 when the review variant landed, is the scale at which a new variant extracts or re-justifies this cap. Like the snippet row, it moves its line: NEAR CAP at 98%, about 1.3 routine units (104 chars) left when it fires ([[CORE-891]]). |

**Precedence:** the most specific matching row wins. `ft-release`'s and
`ft-task`'s own rows govern them; every other `SKILL.md` falls under the glob
row. A `/**` row is
outside that precedence: it is a directory total, checked in addition to
whatever per-file rows its files match, never instead of them.

**Headroom is judged per row, in working units.** Each row's "Why this number"
says how many units it is sized to hold — its own measured unit, or a sibling's
where it is "sized like its siblings"; that, not a flat percentage, decides
whether a surface is short. A 10% figure is a fair shorthand where the unit is
small, but it misreads a row like
`claude/skills/ft-release/**`, whose unit is +4,000–5,300: 8.8% there is ~2
units ([[CORE-671]], settling the heuristic [[CORE-670.N]] measured against).

**Not budgeted, deliberately:** `docs/`, archived tasknotes, `tools/`, `viz/`,
and the lazy `SPEC/` modules other than `gates.md`, `gate-postures.md`,
`post-closure.md`, `task-line-segments.md`, `tasknote-selection.md`, and
`SPEC/procedures/ft-task.md`. None of them is loaded to
run an ordinary *Claude* task, so capping them would ration bytes that cost
nothing there — but that framing is scoped to Claude's own load path:
`SPEC/procedures/ft-task.md` is the always-loaded runner body on the
Codex/Cursor/Grok path, which is why it earns its own row above rather than
falling under this exemption. A lazy module that starts arriving on most
tasks (on any supported runner) earns a row here; until then it does not.
`docs/MIGRATION.md` and `docs/PLATFORMS.md` are exempt by name, not only by
the `docs/` glob: they are the two largest files that clause covers, and every
reader addresses them by section, never whole ([[CORE-670.4]]; figures and
re-budget trigger in §"Ledger" → "Large reference docs").
`templates/tasknote-README.md`, `templates/PLAN.md` and
`templates/tasknote-template.md` are exempt by name as well ([[CORE-881]]),
though unlike the list above they do load: each is a seed, read once and
written out as a file the project then owns. The first two seed an adopter's
tasknote README and PLAN at adoption, and those copies grow with the project's
own rows, so a cap on the shipped copy would not bound what a runner reads
there. The third is read once per scaffold, ahead of the filled note the task
works from. §"Ledger" keeps all three in view at each release; a template a
runner starts re-reading mid-task earns a row here.
The other seeds are exempt on the same ground ([[CORE-890]]):
`templates/tasknote-micro-template.md` is read once per `--micro` scaffold, like
the third; `templates/tasknote-starter-template.md` and
`templates/sidequest-template.md` once per note filed, each read written out
as its own note; and `templates/spec-template.md`,
`templates/audit-overlay-template.md` and
`templates/loop-heartbeat-template.md` are copied by hand or at bootstrap, and
runners read the owned copy (a heartbeat cycle reads `.claude/loop.md`, not
the template). None of the six is in §"Ledger".
`templates/subagent-probe-template.md` is a template that is never written
out, so its row above caps it, and `context_budget` measures it on every push.

## Cap history

Raise/lower deltas for the `## Budgets` rows above, collapsed out of their
"Why this number" cells by [[CORE-662]] so those cells stay one line each.
One row per surface, oldest → newest; a bare number with no `→` is the cap a
row was budgeted at on first appearing in this table, not a change.

| Surface | History |
|---|---|
| `SPEC.md` | 50,000 split target [[CORE-535.1]] → 55,000 [[CORE-555]] → 57,000 [[CORE-558.5]] → 53,000 [[CORE-607]] (extracted `post-closure.md`) → held 53,000 [[CORE-664]] (extracted `task-line-segments.md`) → 49,000 [[CORE-724.2]] (restatement + archaeology trim, 47,056 → 42,901) → 48,000 [[CORE-857.6]] (rationale trim, 44,818 → 43,772; the −1,046 cut rounded to the nearest 100) |
| `SPEC/gates.md` | set [[CORE-535.1]]; split (cue vocabulary, discipline prose) [[CORE-535.5]] → 35,000 → 40,000 [[CORE-555]] → 25,000 [[CORE-604.2]] (extracted `gate-postures.md`) → 19,500 [[CORE-724.2]] ("Moved to" stubs retired, restatements cut, 20,454 → 14,314) |
| `SPEC/gate-postures.md` | split from `gates.md`, budgeted 23,000 [[CORE-604.2]]; re-measured, no change [[CORE-631.3]] → held 23,000 [[CORE-671]] (trimmed 21,592 → 20,409) → 22,000 [[CORE-724.2]] (20,409 → 19,840) → held 22,000 [[CORE-738]] (open-siblings stop; 21,482) → held 22,000 [[CORE-850.5]] (§"Scope guardrails" added; §"Pre-scaffold stops" compressed to a summary of `unattended-mode.md`'s; 21,319 → 21,991) → held 22,000 [[CORE-867]] (scoped doc-drift sweep; baseline-sentence trim; 21,991 → 21,999) → held 22,000 [[CORE-872]] (rename-aware Size bullet + Phase 1 estimate; full-suite motivating case compressed; 21,999 → 21,998) → held 22,000 [[CORE-869.5]] (intro, validation-rationale and close-epic restatements trimmed; 21,998 → 20,879) |
| `SPEC/post-closure.md` | split from `SPEC.md`, budgeted 12,000 [[CORE-607]] → 10,000 [[CORE-724.2]] (8,389 → 7,787) → held 10,000 [[CORE-869.5]] (duplicate ordering and audit-fork sentences trimmed; 9,877 → 9,396) → held 10,000 [[CORE-920.2]] (duplicate gates.md pointer, reply-set restatement, rationale tails trimmed; 9,579 → 8,911) |
| `SPEC/task-line-segments.md` | split from `SPEC.md` §"Task-line format", budgeted 10,000 [[CORE-664]] |
| `SPEC/tasknote-selection.md` | budgeted 12,500 [[CORE-724.3]] (routing prose compressed, 15,217 → 10,706) → held 12,500 [[CORE-857.5]] (skip-wins-over-ID paragraph; 10,723 → 11,180) → held 12,500 [[CORE-915]] (direct-edit eligibility and pre-commit checks; 11,199 → 12,190) → held 12,500 [[CORE-920.2]] (reconciliation motivation and rationale tails, skill-mechanism restatements trimmed; 12,190 → 11,161) |
| `claude/skills/*/SKILL.md` | 30,000 [[CORE-535.2]] → 33,000 [[CORE-558.5]] → held 33,000 [[CORE-724.4]] (re-justified against `ft-epic-discovery`; `ft-task` 29,387 → 23,437, partly moved into `preamble.md`) → held 33,000 [[CORE-729]] (skill/pin guard, ~770 bytes in each of seven bodies; `ft-epic-discovery` 30,765) → held 33,000 [[CORE-726]] (`ft-epic-discovery` 32,081; next edit extracts a fragment) → held 33,000 [[CORE-730]] (+114 bytes in each of the seven guard copies; `ft-epic-discovery` 32,195, a one-clause fix, not a substantial edit) → held 33,000 [[CORE-736]] (`.N` sibling + cascade clauses; `ft-epic-discovery` 32,296) → held 33,000 [[CORE-738]] (cascade folded into the Capture list; `ft-epic-discovery` 32,302) → held 33,000 [[CORE-741.4]] (`[frontier]` routing clauses; `ft-epic-discovery` 32,663) → held 33,000 [[CORE-869.5]] (post-closure re-narration and redundant Notes trimmed; `ft-open-epic` 32,967 → 30,711) |
| `claude/skills/ft-task/preamble.md` | budgeted 9,000 [[CORE-724.4]] (preamble shared by the two runners, 7,276) → held 9,000 [[CORE-738]] (open-siblings hook; 8,164) → held 9,000 [[CORE-778.3]] (second runner retired; 7,512) → held 9,000 [[CORE-857.5]] (Step 1 tier advisory; 7,513 → 8,524) |
| `claude/skills/ft-task/SKILL.md` | budgeted 27,000 [[CORE-857.4]] (restatements of the modules it loads cut to pointers, skill-only deltas kept; 27,101 → 23,494) |
| `claude/skills/ft-release/SKILL.md` | budgeted 40,000, post-trim from ~77,000 [[CORE-507]] → 33,000 [[CORE-920.4]] (Step 1.1 / 2.5 / 6.1 / 7.1 restatements and archaeology, four advisory-verdict tails folded into one bullet, duplicate Notes bullets; 38,425 → 31,264; re-sized to measured + ~1.5 units, NEAR CAP at 97%) |
| `claude/skills/ft-release/**` | measured but unbudgeted through [[CORE-613]] (117,337, exceeding the body row unseen) → budgeted 125,000 [[CORE-622.2]] → 113,000 [[CORE-750]] (re-sized to measured + ~1.5 units after [[CORE-EPIC-734]]'s pair retirements cut the directory to 106,247, leaving ~4 units of slack) → held 113,000 [[CORE-869.5]] (per-pair incident archaeology trimmed from the two §7.1 fragments; 109,984 → 106,845) → 104,000 [[CORE-920.4]] (the body trim above plus the remaining incident archaeology in the §5 and §7.1 fragments; 108,536 → 95,996; re-sized to measured + ~1.5 units) |
| `SPEC/procedures/ft-task.md` | budgeted 38,000 [[CORE-608]]; re-measured, no change [[CORE-631.3]] → held 38,000 [[CORE-670.3]] (debug-mode restatement routed to `step-4-debug-mode.md`) → held 38,000 [[CORE-678.2]] (post-closure and cross-repo restatement routed back to their modules; 37,538 → 34,302) → 34,200 [[CORE-724.4]] (Phase 4 and drift-carve-out restatement routed to SPEC; 34,320 → 32,740) → held 34,200 [[CORE-738]] (open-siblings entry stop; 33,800) → held 34,200 [[CORE-741.4]] (`[frontier]` routing clause; 33,842) → held 34,200 [[CORE-850.5]] (scope-guardrail pointers, offset by a 👁️ restatement trim; 34,199) → 26,000 [[CORE-857.2]] (SPEC re-narration cut to pointers at the owning sections, deltas kept; 34,197 → 25,042) → held 26,000 [[CORE-857.5]] (Step 1 tier advisory mirror; 25,042 → 25,765) → held 26,000 [[CORE-872]] (Phase 1 size-estimate pointer, offset by Phase 1 restatement trims; 25,805 → 25,797) → held 26,000 [[CORE-869.5]] (routing preface, rationale tails and restated shapes trimmed; 25,797 → 24,673) → held 26,000 [[CORE-876]] (starter readiness-basis pointer, restamp; 24,673 → 24,896, crossing the 95% NEAR CAP line) → held 26,000 [[CORE-920.3]] (mode-row, composition, parking and full-validation restatements routed to their fragments; re-measured 24,763 → 23,667) → 25,000 [[CORE-920.N]] (re-sized to measured + ~1.5 units, NEAR CAP at 97%; 23,667) |
| `claude/AGENTS-snippet.md` | budgeted 13,800 [[CORE-881]] (ledger-only since [[CORE-535.1]]; 13,232) → held 13,800 [[CORE-920.3]] (sync comment → AGENTS.md mirror pointer; load-check, verify, sparse and bump prose → MIGRATION / `/ft-update` pointers; paste-block `Utilities:` decline list → unattended-candidacy pointer; 13,544 → 11,574) → 12,100 [[CORE-920.N]] (re-sized to measured + ~1.5 units; 11,574) |
| `templates/subagent-probe-template.md` | budgeted 5,200 [[CORE-890]] (4,988) |

Full narrative provenance for any of the above — exact per-commit deltas,
which task found which headroom figure — lives in `git log -p --
docs/CONTEXT-BUDGET.md` and in the cited tasknotes' archives, not here.

## Known over budget

Self-liquidating. A surface listed here **with an open owner** is informational
at the release gate; a surface over budget **without** one blocks the cut. Each
owning task deletes its own row at closure, so the exemption expires on its own
and needs no later flip.

*Empty.* [[CORE-535.5]] deleted the last row (`SPEC/gates.md`, 51,809 → 32,299)
at its own closure, as the rule above intends. Every budgeted surface is under
its cap.

## Ledger

Measured 2026-12-08 at v8.7.0, refreshed by [[CORE-947]] — the release cut,
which re-measured the four command-covered subsections. The large-reference
figures are hand-refreshed and carry their own date in that subsection. Refreshed by
`/ft-release` §7.1 in the same cut that reads it — if these numbers are stale,
the cut that made them stale skipped its own standing check.

**Default-path cold start.** A ledger row, not a budget — nothing here is
CI-enforced; it sums the surfaces a flagless `/ft-task <ID>.<sub>` reads before
any Phase 1 write: `claude/skills/ft-task/SKILL.md`
(23,824) + `claude/skills/ft-task/preamble.md` (8,477) + `SPEC.md` (44,205) +
`.flaitron/tasknote/README.md` (6,573) + `templates/tasknote-template.md`
(4,119) + `SPEC/gates.md` (13,710) + `SPEC/epic.md` (6,640) = **107,548 chars**
(≈27k tokens; `.flaitron/PLAN.md`'s own band, below, is excluded since it isn't
a flaitron-shipped surface). Re-measured at [[CORE-674]] — the −231 since [[CORE-664]]'s 121,840 is `gates.md` losing
464 (unrelated trims) against `ft-task/SKILL.md` +218 (CORE-656's review-probe
box) and `SPEC.md` +15, net of the rest holding flat. Tracks
the trend [[CORE-EPIC-604]] set out to cut: [[CORE-604.1]] measured ≈172k chars
at v5.28.0 before the epic's tiering (gate-postures split, runner/stub/`model.md`
trim, rotation-bound lower, and [[CORE-605]] dropping `SPEC/plan-filing.md`
off this sum by softening its three Closed-line/Step-3 citations to
consult-when-unclear pointers), and [[CORE-607]] then took `SPEC.md` from
53,999 to 47,265 by moving the post-closure protocol — consulted only after
the tasknote is archived — off this path into `SPEC/post-closure.md`. The
+1,008 on `ft-task/SKILL.md` since [[CORE-607]]'s 117,719 reading is
[[CORE-EPIC-610]]'s executable pre-archive gate; the +1,719 since
[[CORE-613]]'s 118,727 is mostly the tasknote README's guard-history
paragraph ([[CORE-622.3]], +1,065) plus `SPEC.md`'s `/ft-seed` and
fixtures pointers (+566); unchanged at v5.31.0 ([[CORE-642]]). The +502 since
is mostly the tasknote README's sweep-set-exclusion paragraph naming
`docs/PHILOSOPHY.md` / `docs/DOGFOOD.md` / `docs/CONTEXT-BUDGET.md` /
`docs/VERSION-HISTORY.md` (+498, [[CORE-650]]); the rest is single-digit drift
across `SPEC.md` and `ft-task/SKILL.md`. Re-measured at [[CORE-684]]: `SPEC.md`
47,007 (+84, [[CORE-660]]), `gates.md` 20,444 (+112, [[CORE-660]]), `epic.md`
5,959 (−168); the other four rows held. Sum **121,637** (+28).
Re-measured at [[CORE-690]]: the seven cold-start inputs held (`SPEC.md`'s
version token stayed the same length). Sum **121,637**.
Re-measured at [[CORE-712]]: `gates.md` 20,454 (+10, [[CORE-691]]), `SPEC.md`
47,006 (−1, the `v6.0.0` token); the other five rows held. Sum **121,646** (+9).
Re-measured at [[CORE-767]], with `ft-task/preamble.md` (8,215, every-run since
[[CORE-724.4]]) added to the sum: [[CORE-EPIC-724]]'s context diet took
`SPEC.md` 47,006 → 43,217, `ft-task/SKILL.md` 29,338 → 25,352, `gates.md`
20,454 → 13,812, the template 5,635 → 3,993, and `epic.md` 5,959 → 5,738; the
tasknote README moved −3 and the command stub held. Sum **113,578** (−8,068,
net of the preamble's first count). [[CORE-769.2]] retired the
`claude/commands/ft-task.md` stub, taking its 2,520 off the path; the
`argument-hint:` line it carried moved into `ft-task/SKILL.md` (+78); the
other rows keep their [[CORE-767]] readings. Sum **111,136**.
Re-measured at [[CORE-779]]: `ft-task/SKILL.md` 25,430 → 26,235 (the `--micro`
flag, [[CORE-778.2]]), `preamble.md` 8,215 → 7,512 (the rotation advisory
retired, [[CORE-768.3]]; the second runner's carve-outs, [[CORE-778.4]]), `epic.md` 5,738 → 6,097, `gates.md`
13,812 → 13,710, `SPEC.md` 43,217 → 43,196; the tasknote README and the
template held. Sum **111,474** (+338).
Re-measured at [[CORE-796]]: `ft-task/SKILL.md` 26,235 → 26,380 and `SPEC.md`
43,196 → 43,245 (the rotation receipt, [[CORE-782]]), the tasknote README
10,731 → 11,019 (the VISION mirror list, [[CORE-794]]); the other four rows
held. Sum **111,956** (+482).
Re-measured at [[CORE-809]]: `SPEC.md` 43,245 → 43,301 (§"Who reviews" widened
to the task's own diff, [[CORE-805]]), `epic.md` 6,097 → 6,103 ([[CORE-808]]);
the other five rows held. Sum **112,018** (+62).
Re-measured at [[CORE-813]]: all seven rows held. Sum **112,018**.
Re-measured at [[CORE-817]]: `SPEC.md` 43,301 → 43,433 (the `[frontier]`
trigger gate, [[CORE-814]]; the `[moderate]` rename and its legacy alias,
[[CORE-815.2]]), `preamble.md` 7,512 → 7,534 (the alias in the `[model]`
bullet, [[CORE-815.4]]); the other five rows held. Sum **112,172** (+154).
Re-measured at [[CORE-824]]: all seven rows held. Sum **112,172**.
Re-measured at [[CORE-841]]: `SPEC.md` 43,433 → 43,528, `ft-task/SKILL.md`
26,380 → 26,394, `preamble.md` 7,534 → 7,513, `epic.md` 6,103 → 6,191. The
other three rows held. Sum **112,348** (+176).
Re-measured at [[CORE-848]]: `SPEC.md` 43,528 → 43,748 and `ft-task/SKILL.md`
26,394 → 26,750 (the lone-park commit, [[CORE-843]]). The other five rows
held. Sum **112,924** (+576).
Re-measured at [[CORE-854]]: `SPEC.md` 43,748 → 44,428 (the operator-less
scope check in §"Scope reconciliation", [[CORE-850.N]]; the `/ft-update`
carve-out, [[CORE-852.6]]), `ft-task/SKILL.md` 26,750 → 27,158 (the runner
scope guardrails, [[CORE-850.5]]), the tasknote README 11,019 → 11,052. The
other four rows held. Sum **114,045** (+1,121).
Re-measured at [[CORE-855]]: [[CORE-EPIC-857]]'s pointer cuts took `ft-task/SKILL.md`
27,158 → 23,487 ([[CORE-857.4]]) and the tasknote README 11,052 → 6,573
([[CORE-857.3]]); `SPEC.md` 44,428 → 43,772 ([[CORE-857.6]]'s −1,046 net of
[[CORE-851]]'s installer carve-out), `preamble.md` 7,513 → 8,524 (the tier
advisory, [[CORE-857.5]]). The other three rows held. Sum **106,250** (−7,795).
Re-measured at [[CORE-867]]: `ft-task/SKILL.md` 23,487 → 23,610 and `SPEC.md`
43,772 → 43,842 (the unattended sweep files out-of-scope drift instead of
editing it); `AGENTS.md` 10,313 → 10,324, outside the sum and not this task's
doing. The other five summed rows held. Sum **106,443** (+193).
Re-measured at [[CORE-865]]: `AGENTS.md` 10,324 → 8,628 (§"Repo Layout" cut from a
file-by-file map to a pointer plus the must-know entries), outside the sum;
`ft-task/SKILL.md` 23,610 → 23,824 ([[CORE-872]]), sum **106,657** (+214).
Re-measured at [[CORE-892]]: all seven summed rows held, sum **106,657**;
`AGENTS.md` 8,628 → 8,671, outside the sum.
Re-measured at [[CORE-901]]: `AGENTS.md` 8,671 → 9,071 (the natabula
arch-health pointer block, +431 on a HEAD of 8,640), outside the sum.
Re-measured at [[CORE-896]]: `AGENTS.md` 9,071 → 9,611 (natabula's public Grok
Task Notes block, +540), outside the sum.
Re-measured at [[CORE-912]]: all seven summed rows held, sum **106,657**;
`AGENTS.md` 9,611 → 9,663 (the `/ft-import-task` roster entry, [[CORE-895]]),
outside the sum.
Re-measured at [[CORE-917]]: `AGENTS.md` 9,663 → 9,835 (the arch-health
pointer becomes its own `## Repo map` section, natabula NAT-646), outside the sum.
Re-measured at [[CORE-944]]: `SPEC.md` 43,842 → 43,991 and the template 3,993 →
4,119 (the `(none)` restore on the Closed line, [[CORE-918.2]]), `epic.md`
6,191 → 6,458 (the windowed `.N` doc-drift line, [[CORE-927]]; [[CORE-934]]),
`preamble.md` 8,524 → 8,477 (the direct-edit path, [[CORE-915]]); the other three
summed rows held. Sum **107,152** (+495). `AGENTS.md` 9,835 → 10,091 (the
updater module `node --check` lines, [[CORE-932]]), outside the sum.
Re-measured at [[CORE-947]]: `SPEC.md` 43,991 → 44,205 (the epic-promotion
lifecycle write, [[CORE-947]]), `epic.md` 6,458 → 6,640 ([[CORE-945]]); the
other five summed rows held. Sum **107,548** (+396).

[[CORE-664]] re-measured every row rather than differencing one against the
v5.32.0 snapshot, and found the snapshot had gone stale on three of them —
`ft-task/SKILL.md` 28,105 → 29,117, the tasknote README 10,379 → 10,734, the
template 5,188 → 5,635, none of them this task's doing. The path had therefore
drifted to **125,953** before this task, not the 120,948 recorded above. CORE-664
took **−4,113** off it — `SPEC.md` 51,024 → 46,908 by moving the §"Task-line
format" segment table into `SPEC/task-line-segments.md`, plus +3 on
`ft-task/SKILL.md` for a repointed citation — landing 121,840.

**Read that as a caution about this ledger, not just a number.** A per-file
figure here is a snapshot, and the sum is only true when every row is measured
at the same moment. Refreshing one row against six stale ones produces a
plausible total that describes no state the repo was ever in — CORE-664 did
exactly that on its first pass (writing a −965 that its own external review
caught), which is why the rows above are now all re-measured together and
stamped to this task rather than to v5.32.0.

### Always loaded to run one task

| Surface | Chars |
|---|---|
| `SPEC.md` | 44,205 |
| `claude/skills/ft-task/SKILL.md` | 23,824 |
| `claude/skills/ft-task/preamble.md` | 8,477 |
| `AGENTS.md` (`CLAUDE.md` is a symlink to it) | 10,091 |
| `.flaitron/tasknote/README.md` | 6,573 |
| `templates/tasknote-template.md` | 4,119 |
| `.flaitron/PLAN.md` | ~2–3k (band — see below) |

**Why `.flaitron/PLAN.md` carries a band and not a number.** Every other surface
in this ledger changes only when a task deliberately edits it, so a drifted
figure there is *signal* — it says an always-loaded surface grew, which is what
the ratchet exists to catch. PLAN.md changes on **every** closure regardless of
what the task was about, because closure itself rewrites a task line. Its exact
size therefore reports how many tasks happen to be open today, not the size of
anything flaitron ships: an adopter receives `templates/PLAN.md` (measured under
§"Adopter-side always-loaded") and then grows their own. A precise figure here
would be falsifiable on every commit and informative on none.

Do not "correct" the band back to a `wc -c` reading. [[CORE-537]] chose it over
*dropping* the row — `/ft-task` really does read PLAN.md in full, so the section
would understate its own total without it — and over *marking it
release-refreshed*, which the §"Ledger" stamp above already says of every row
and which would still leave this one stale between closures. The row stays
unbudgeted for the same reason it is banded: flaitron cannot cap a file it does
not ship.

### Lazy `SPEC/` modules

`unattended-candidacy.md` 37,114 · `plan-filing.md` 27,542 ·
`procedures/ft-task.md` 23,667 · `model.md` 21,385 · `gate-postures.md` 20,879 ·
`cue-vocabulary.md` 18,098 · `blocked.md` 15,916 · `gates.md` 13,710 ·
`tasknote-selection.md` 11,161 · `plan-parser.md` 10,021 ·
`post-closure.md` 8,911 · `loop.md` 8,688 · `layout.md` 7,746 ·
`starter.md` 6,932 · `scope-boundaries.md` 6,919 · `epic.md` 6,640 ·
`task-line-segments.md` 6,517 · `procedures/README.md` 5,119 · `tasknote-inserts.md` 4,026 ·
`superseded-claims.md` 2,947 · `versioning.md` 1,356.
Re-measured 2026-10-02 at v5.34.0 ([[CORE-684]]). Deltas since the v5.33.0
stamp: `gates.md` 20,332 → 20,444 and `SPEC.md` 46,923 → 47,007 ([[CORE-660]],
both still under cap), `plan-filing.md` 17,176 → 18,622, `epic.md` 6,127 →
5,959. `procedures/ft-task.md` and `gate-discipline.md` already matched the
[[CORE-678.2]] and [[CORE-660]] re-measurements and did not move again.
Re-measured 2026-10-02 at v5.35.0 ([[CORE-690]]). Deltas since that stamp:
`model.md` 14,636 → 14,765 ([[CORE-688]]), `post-closure.md` 7,823 → 8,389
([[CORE-685]]). The other lazy rows held.
Re-measured 2026-10-04 at v6.0.0 ([[CORE-712]]). Deltas since that stamp, all
from the rename sweep ([[CORE-711.4]]) and the cite sweep ([[CORE-691]]):
`procedures/ft-task.md` 34,302 → 34,295, `gates.md` 20,444 → 20,454,
`plan-filing.md` 18,622 → 18,660, `cue-vocabulary.md` 15,135 → 15,213,
`blocked.md` 14,627 → 14,655, `plan-parser.md` 9,331 → 9,364, `loop.md`
8,476 → 8,428, `scope-boundaries.md` 5,371 → 5,472, `starter.md` 2,494 →
2,520, `versioning.md` 1,219 → 1,349. The other lazy rows held.
Re-measured 2026-10-09 at v6.1.0 ([[CORE-767]]). [[CORE-724.3]] retired
`gate-discipline.md` (into `docs/GATE-DISCIPLINE.md`) and `purpose-blurb.md`
(into `SPEC/cue-vocabulary.md` §"🎯 Purpose blurb"), so both rows are gone. Largest
deltas since that stamp: `gates.md` 20,454 → 13,812 and `tasknote-selection.md`
15,217 → 10,604 ([[CORE-724.2]] / [[CORE-724.3]]), `model.md` 14,765 → 17,816
(the `[frontier]` rung and §"Effort recommendations", [[CORE-EPIC-741]]),
`cue-vocabulary.md` 15,213 → 16,838 (the folded purpose blurb),
`gate-postures.md` 20,409 → 21,482. The rest moved under ±900.
Re-measured 2026-10-11 at v7.0.0 ([[CORE-779]]). Largest deltas since that
stamp: `plan-filing.md` 18,525 → 24,875 (automatic rotation and the epic
parent flip, [[CORE-EPIC-768]]; §"ID allocation", [[CORE-776.6]]),
`gate-postures.md` 21,482 → 20,099, `post-closure.md` 8,307 → 8,904, `epic.md`
5,738 → 6,097. The rest moved under ±300.
Re-measured 2026-10-15 at v7.1.0 ([[CORE-796]]). Largest deltas since that
stamp: `unattended-candidacy.md` 13,116 → 15,444 (§"Preparing declined rows"
and the clause-3 boundary, [[CORE-783.2]] / [[CORE-783.3]]), `post-closure.md`
8,904 → 9,603 and `plan-filing.md` 24,875 → 25,470 (the rotation receipt,
[[CORE-782]]; `/ft-prep-unattended`'s filing commit, [[CORE-783.3]]),
`task-line-segments.md` 5,982 → 6,199. The rest moved under ±200.
Re-measured 2026-10-18 at v7.2.0 ([[CORE-809]]). Largest deltas since that
stamp: `unattended-candidacy.md` 15,444 → 16,493 (prep guard wording and split
collisions, [[CORE-798]] / [[CORE-799]]), `plan-filing.md` 25,470 → 25,866
(the audit-decisions commit, [[CORE-802]]), `plan-parser.md` 9,368 → 9,668
(fenced-code exclusion, [[CORE-805]]), `layout.md` 6,180 → 6,290. The rest
moved under ±30.
Re-measured 2026-10-18 at v7.3.0 ([[CORE-813]]). Deltas since that stamp:
`unattended-candidacy.md` 16,493 → 18,840 (the split guard, [[CORE-810]] /
[[CORE-811]]; prep merged into §"Seeding an existing plan", [[CORE-812.2]]),
`plan-filing.md` 25,866 → 25,844, `layout.md` 6,290 → 6,267, and
`task-line-segments.md` 6,199 → 6,209 ([[CORE-EPIC-812]]). The rest held.
Re-measured 2026-10-20 at v7.4.0 ([[CORE-817]]). Deltas since that stamp:
`model.md` 17,614 → 20,728 (narrower `[frontier]` triggers and their worked
cases, [[CORE-814]]; the `[moderate]` alias and open-row sed, [[CORE-815.2]];
the quality-first floor, [[CORE-816]]), `plan-parser.md` 9,668 → 10,021 (the
legacy-alias tolerance, [[CORE-815.2]]), `post-closure.md` 9,603 → 9,651,
`unattended-candidacy.md` 18,840 → 18,878, `task-line-segments.md` 6,209 →
6,203, `cue-vocabulary.md` 16,832 → 16,833 ([[CORE-EPIC-815]]). The rest held.
Re-measured 2026-10-25 at v7.5.0 ([[CORE-824]]). Deltas since that stamp:
`cue-vocabulary.md` 16,833 → 17,376 (the 📭 `EMPTY` cue, [[CORE-820]]),
`post-closure.md` 9,651 → 9,877 ([[CORE-818]] / [[CORE-819]] / [[CORE-820]]),
`tasknote-selection.md` 10,580 → 10,723 and `procedures/ft-task.md` 33,909 →
34,041 (the `--micro` routing default, [[CORE-818]]). The rest held.
Re-measured 2026-10-27 at v8.0.0 ([[CORE-841]]). Deltas since that stamp:
`cue-vocabulary.md` 17,376 → 18,098 (the 🚧 `DIRTY` cue, [[CORE-833]]),
`gate-postures.md` 20,099 → 20,736 ([[CORE-831]] / [[CORE-832]] / [[CORE-833]]),
`unattended-candidacy.md` 18,878 → 19,332 (rendered-surface candidacy,
[[CORE-835]]), `procedures/ft-task.md` 34,041 → 34,176, `epic.md` 6,103 →
6,191 ([[CORE-837]]). The rest held.
Re-measured 2026-10-30 at v8.1.0 ([[CORE-848]]). Deltas since that stamp, all
from the lone-park commit ([[CORE-843]]): `gate-postures.md` 20,736 → 21,319,
`plan-filing.md` 25,844 → 26,038, `procedures/ft-task.md` 34,176 → 34,198. The
rest held.
Re-measured 2026-11-01 at v8.2.0 ([[CORE-854]]). Deltas since that stamp, all
from [[CORE-EPIC-850]] and [[CORE-852.6]]: `unattended-candidacy.md` 19,332 →
30,781 (§"Readiness basis", the predicate clauses and §"Never autonomous", the
seeder's scope and question dispositions), `blocked.md` 15,031 → 15,870,
`gate-postures.md` 21,319 → 21,991 (§"Scope guardrails"), `model.md` 20,728 →
21,366, `starter.md` 2,516 → 3,091, `scope-boundaries.md` 5,583 → 5,915 (the
updater carve-out), `task-line-segments.md` 6,203 → 6,517, `loop.md` 8,428 →
8,688, `plan-filing.md` 26,038 → 26,087, `procedures/ft-task.md` 34,198 →
34,197. The rest held.
Re-measured 2026-11-01 at v8.3.0 ([[CORE-855]]). Deltas since that stamp:
`procedures/ft-task.md` 34,197 → 25,765 (pointers, not narration,
[[CORE-857.2]]; +723 for size-first routing, [[CORE-857.5]]), `plan-filing.md`
26,087 → 26,725 and `tasknote-selection.md` 10,723 → 11,180 ([[CORE-857.5]],
[[CORE-858]]), `scope-boundaries.md` 5,915 → 6,811 and `layout.md` 6,267 →
6,516 (the installer carve-out, [[CORE-851]]). The rest held.
Re-measured 2026-11-08 at v8.4.0 ([[CORE-892]]). Deltas since that stamp:
`procedures/ft-task.md` 25,765 → 24,896, `gate-postures.md` 21,991 → 20,879 and
`post-closure.md` 9,877 → 9,396 (the near-cap trims, [[CORE-869.5]], net of the
restores its external review applied), `blocked.md` 15,870 → 15,916 and
`scope-boundaries.md` 6,811 → 6,867. The rest held.
Re-measured 2026-11-14 at v8.5.0 ([[CORE-912]]). Deltas since that stamp:
`unattended-candidacy.md` 30,781 → 37,114 (the seeder's fleet-gap fixes,
[[CORE-897]]; the importer as a filing surface, [[CORE-895]]), `starter.md`
3,091 → 5,933 (§"Importing a starter", [[CORE-895]]), `plan-filing.md` 26,725 →
27,293 ([[CORE-895]] / [[CORE-897]]), `layout.md` 6,516 → 6,535 ([[CORE-895]]).
`model.md` 21,366 → 21,385 and `tasknote-selection.md` 11,180 → 11,199 correct
stale v8.4.0 readings (neither file changed since that tag). The rest held.
Re-measured 2026-11-25 at v8.6.0 ([[CORE-944]]). Deltas since that stamp:
`layout.md` 6,535 → 7,746 (the fixture sets and updater modules, [[CORE-921]] /
[[CORE-922]] / [[CORE-926]] / [[CORE-931.8]]), `procedures/ft-task.md` 24,896 →
23,667 (the headroom trims, [[CORE-920.3]], net of [[CORE-915]] /
[[CORE-918.4]]), `post-closure.md` 9,396 → 8,911 ([[CORE-920.2]]), `epic.md`
6,191 → 6,458 ([[CORE-927]] / [[CORE-934]]), `scope-boundaries.md` 6,867 →
6,919 ([[CORE-931.8]]), `plan-filing.md` 27,293 → 27,324 and
`tasknote-selection.md` 11,199 → 11,161 ([[CORE-915]], [[CORE-920.2]]). The
rest held.
Re-measured 2026-12-08 at v8.7.0 ([[CORE-947]]). Deltas since that stamp:
`starter.md` 5,933 → 6,932, `plan-filing.md` 27,324 → 27,542 and `epic.md`
6,458 → 6,640 (starter promotion, [[CORE-945]]). The rest held.

`gates.md` and `tasknote-selection.md` are lazy by declaration and
near-universal in practice; `plan-filing.md` was too until [[CORE-605]]
softened its three Closed-line/Step-3 citers (`SPEC.md`,
`templates/tasknote-template.md`, and the since-retired micro runner's `SKILL.md`) from
inline "per ..." loads to consult-when-unclear pointers, so it now loads only
when a closure genuinely needs the exception/rotation/filing-commit detail;
the rest genuinely load only on their task shape. [[CORE-535.3]]
added six of the modules above by moving narrow-use sections out of `SPEC.md`
— which is why the `SPEC/` total grew while the always-loaded set shrank.
[[CORE-535.5]] added two more the same way, out of `gates.md`: neither
`cue-vocabulary.md` (reference — loaded when composing or interpreting a cue)
nor `gate-discipline.md` (folded into `docs/GATE-DISCIPLINE.md` by [[CORE-724.3]]) is consulted by an
ordinary run, which is why neither earned a budget row. [[CORE-595]] split
`tasknote-selection.md` (28,952 → 15,236) the same way, moving its three
PLAN.md-row contracts — filing commits, the `## Completed` stub form, and
rotation — into `plan-filing.md`; both halves are near-universal (every
closure loads the stub form) but each is now half the size; [[CORE-724.3]]
later budgeted `tasknote-selection.md` anyway, as near-universal. [[CORE-604.2]] split `gates.md` (35,910 →
20,804) the same way, moving the `--fast` / `--unattended` postures and the
flag×surface matrix into `gate-postures.md` (19,029) — genuinely lazy, loaded
only when a flag or the `[unattended]` row marker is set, and budgeted anyway
because it was budgeted before it moved. [[CORE-607]] moved §"Post-closure
protocol" (7,273) out of `SPEC.md` into `post-closure.md` the same way —
consulted only at a closing runner's final step, after the tasknote is
archived, so it leaves the cold-start path entirely — and budgeted it on the
same grounds, lowering `SPEC.md`'s cap 57,000 → 53,000 rather than letting the
moved bytes widen the core's headroom.

### Skill bodies (`SKILL.md` only)

ft-open-epic 31,590 · ft-release 31,264 · ft-update 31,116 ·
ft-seed-unattended 28,230 · ft-file-task 25,407 · ft-close-epic 25,359 ·
ft-task 23,824 · ft-audit 23,205 · ft-import-task 17,354 · ft-refactor 17,099 ·
ft-adopt 16,381 · ft-audit-repo 11,776.
Re-measured 2026-12-08 at v8.7.0 ([[CORE-947]]): ft-open-epic 30,737 → 31,590
(the starter-source step, [[CORE-945]]); the rest held.
Re-measured 2026-11-25 at v8.6.0 ([[CORE-944]]): ft-release 38,018 → 31,264 (the
headroom trims, [[CORE-920.4]], net of the overlay-pin bump, [[CORE-919.3]]),
ft-update 30,715 → 31,116 ([[CORE-916]], [[CORE-921]], [[CORE-930]] /
[[CORE-937]] / [[CORE-938]] / [[CORE-939]]), ft-close-epic 25,801 → 25,359
([[CORE-927]], [[CORE-934]]), ft-seed-unattended 27,942 → 28,230
([[CORE-913]]), ft-audit 23,411 → 23,205 ([[CORE-915]]), ft-open-epic 30,748 →
30,737 ([[CORE-927]]); the rest held.
Re-measured 2026-11-14 at v8.5.0 ([[CORE-912]]): ft-import-task 17,354 (new,
[[CORE-895]]), ft-seed-unattended 24,663 → 27,942 ([[CORE-897]]), ft-release
38,100 → 38,018 (the mid-cut defect ask, [[CORE-894]]); the rest held.
Re-measured 2026-11-08 at v8.4.0 ([[CORE-892]]): ft-open-epic 32,967 → 30,748 (the
near-cap trims, [[CORE-869.5]]), ft-release 37,336 → 38,100, ft-close-epic 25,129 →
25,801 (the audit files each open hand-off, [[CORE-866]]), ft-refactor 16,345 → 17,099
([[CORE-877]]), ft-task 23,487 → 23,824 ([[CORE-867]], [[CORE-872]]), ft-file-task
25,330 → 25,407, ft-adopt 16,297 → 16,381; the rest held.
Re-measured 2026-11-01 at v8.3.0 ([[CORE-855]]): ft-task 27,158 → 23,487
(pointers, [[CORE-857.4]]), ft-adopt 15,199 → 16,297 (the Step 0 installer
exception, [[CORE-851]]), ft-release 36,857 → 37,336 (the README installer
edit, [[CORE-851]]), ft-file-task 25,215 → 25,330 ([[CORE-859]]),
ft-seed-unattended 24,580 → 24,663 ([[CORE-858]]); the rest held.
Re-measured 2026-11-01 at v8.2.0 ([[CORE-854]]): ft-update 22,965 → 30,715
(the follow-through writes and their preconditions, [[CORE-852.6]]), ft-seed-unattended
22,349 → 24,580 (scope and question dispositions, [[CORE-850.4]]), ft-task
26,750 → 27,158 ([[CORE-850.5]]), ft-release 36,957 → 36,857 (Step 1.1 files
without asking); the rest held. Re-measured 2026-10-30 at v8.1.0 ([[CORE-848]]):
ft-task 26,394 → 26,750 (the lone-park commit, [[CORE-843]]); the rest held.
Re-measured 2026-10-27 at v8.0.0 ([[CORE-841]]):
ft-update 23,084 → 22,965 (retired migrations, [[CORE-827]]), ft-open-epic
32,927 → 32,967 ([[CORE-837]]), ft-file-task 25,167 → 25,215, ft-task
26,380 → 26,394, ft-close-epic 25,150 → 25,129, ft-release 36,954 → 36,957.
The rest held. Re-measured 2026-10-25 at v7.5.0 ([[CORE-824]]):
ft-open-epic +43 (`chore:` for a `.1` scope closure, [[CORE-819]]); the
ft-audit-repo row corrects a stale v7.4.0 reading of 11,813 (the file is
unchanged since [[CORE-815.4]]); the rest held. At v7.4.0 ([[CORE-817]]) every
body moved under +70 since [[CORE-813]]'s v7.3.0 reading, all from the
`[medium]` → `[moderate]` sweep ([[CORE-815.4]]) plus its ft-release
wikilink fix in that cut. ft-seed-unattended's +9,858 at v7.3.0 came from
absorbing ft-prep-unattended's pin / split drafting ([[CORE-EPIC-812]]), and
[[CORE-812.4]] retired that body (12,334 at v7.2.0), so its row is gone.

`ft-goal-task`, `ft-spec`, `ft-starter-task`, `ft-worktree-start`, and
`ft-worktree-end` were retired at v5.27.0 (CORE-570/571/572/573), folded into
`ft-task`, `ft-file-followup --starter` (renamed `ft-file-task` at v7.0.0), and demoted content; `ft-flowtron`,
`ft-stats`, and `ft-audit-context` followed at v5.29.0 (CORE-603.2/603.3), the
last folded into `ft-audit` as its `context` domain — eight fewer rows here
across the two cuts, not eight fewer surfaces flaitron covers. `ft-micro-task`
followed at v7.0.0 ([[CORE-778.3]]), folded into `ft-task --micro`.

Lazy fragments are not counted against a skill's row — they arrive later, and
only on the branch that needs them. Whole-directory totals for the two largest:
`ft-release` 95,996, `ft-task` 104,199. Splitting a body into fragments defers
load; it does not remove it ([[CORE-507]] §2.5), so a skill that fragments its
way under the cap without shedding content has gamed the number rather than met
it. For `ft-release` that is no longer only a ledger observation: its
`claude/skills/ft-release/**` row in §"Budgets" caps the directory total, so
the gaming case fails the same check the per-file rows do. `ft-task`'s
directory stays a ledger figure — its fragments are genuinely branch-gated
(`--debug`, `--loop`, `--micro`, `--unattended`), where `ft-release`'s all load on every
cut. The one exception is `preamble.md`, read on every `/ft-task` run,
which is why it carries its own §"Budgets" row.

### Adopter-side always-loaded

`claude/AGENTS-snippet.md` 11,584 (pasted into the adopter's `AGENTS.md`) ·
`templates/tasknote-README.md` 4,920 · `templates/PLAN.md` 3,071.

### Large reference docs

`docs/PLATFORMS.md` 60,198 · `docs/MIGRATION.md` 68,908 (measured
2026-10-17 at [[CORE-807]]; 59,973 and 67,201 on 2026-10-15 at [[CORE-793]];
67,894 and 62,249 on 2026-09-22 at [[CORE-670.4]]). Up from 21,497 and 33,194 on 2026-06-01, so neither has ever
had a ratchet.

[[CORE-670.4]] **exempted** both rather than budgeting them. A budget here
caps what a runner loads, and no runner loads either file whole. Each reader
goes to one section: `ft-adopt` follows MIGRATION §1.1–§1.7, §2, §3, and
§"Pinning and bumping"; `ft-release` greps the `describe --tags` pin, `awk`s
§1.6, and checks PLATFORMS §"Installed-surface policy"; `SPEC/model.md` points
at PLATFORMS §"Platform×model×effort calibration table"; `SPEC/procedures/ft-task.md`
names PLATFORMS §"Non-Claude capability triggers" for one branch. Both files are on the
§"AI-referenced docs" sweep list. The sweep checks them against the contract
each task touched and does not read them in full. Capping the file total would
limit bytes no task pays for. It would also miss the real risk: one section
growing large enough that a runner reads the whole file to find it.

A doc earns a §"Budgets" row when a runner starts reading it in full, meaning
a skill or procedure step that names `docs/X.md` without a section. Until then,
watch the sections instead. The largest ones readers cite today are PLATFORMS
§"Non-Claude capability triggers" at 19,781 and MIGRATION §1.2.1 at 15,605
(measured 2026-10-17 at [[CORE-807]]; 34,235 and 11,992 at [[CORE-670.4]];
ft-adopt cites §1 by subsection). When a cited section outgrows its
reader, split the section rather than cap the file. These figures are
hand-refreshed, outside the `/ft-release` §7.1 ledger block (whose `wc -c`
commands do not reach them), and a jump between readings means checking which
section grew.

## How this is enforced

Two layers, both reading this table rather than restating it, and one
shell: the `context_budget` function in `tools/drift-checks.sh`, a
`wc -c`-and-compare against the Budgets table above. The `drift` CI job runs
it on every push to `main` and every pull request, catching a regression on
the commit that lands it. A surface at or above 95% of its row, and not over
it, also prints a non-failing `NEAR CAP` line, so headroom erodes in view
before it fails ([[CORE-869.3]]). A row whose sized headroom is itself
under 5% of its cap (its unit is small) names its own line in its "Why this
number" cell as `NEAR CAP at N%` (N from 1 to 99; any other N fails the
check), set about one working unit below the cap, so the line marks erosion
rather than firing from the day the row is sized ([[CORE-891]]). The standing check in
[`claude/skills/ft-release/step-7.1-standing-checks.md`](../claude/skills/ft-release/step-7.1-standing-checks.md)
runs the same function at every release cut, then additionally
applies the §"Known over budget" judgment above (which needs
`.flaitron/PLAN.md` ownership context CI does not have) and refreshes the
§"Ledger" above — both stay release-only.

**Every number lives here and is restated nowhere.** The check measures; this doc
decides. That is deliberate: [[CORE-465]] retired a §7.1 check whose failure mode
was a hand-maintained roster kept in two places, and its lesson — "stop counting,
start deriving" — applies to a budget as much as to a skill list. A budget
duplicated into the check would drift from the budget written here, and the gate
would be guarding its own stale copy.

## Not on the doc-drift sweep list

`docs/CONTEXT-BUDGET.md` is deliberately **not** in `.flaitron/tasknote/README.md`
§"AI-referenced docs", and should not be added.

[[CORE-491]] settled that membership means *swept for drift*, which this doc's
numbers plainly do — on nearly every commit. But [[CORE-492]] records the
countervailing rule: every entry on that list is walked at *every* Phase 4
closure, and that per-task cost is why `SPEC/*.md` and the skill bodies are
excluded from it. These numbers already have a better owner than a per-task sweep
— the release check reads and refreshes them in the same motion. Adding the doc
would buy a permanent "no change (numbers owned by `/ft-release`)" line at every
closure and catch nothing the release gate misses.

The prose above still drifts like any doc. It is swept when a budget changes,
which is the only time it can go wrong.
