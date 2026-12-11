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
| `SPEC.md` | 48,000 | The always-loaded contract, read in full by every lifecycle skill. Sized to hold ~2 substantial contract edits (+1,127 to +2,957 chars each). When headroom erodes, extract a module rather than raise the cap. |
| `SPEC/gates.md` | 19,500 | Lazy in principle, per-task in practice: the first conditional gate loads it, and almost every task hits one. Sized to hold ~2 substantial gate-contract edits (~2,500 chars each). |
| `SPEC/gate-postures.md` | 22,000 | The `--fast` / `--unattended` postures and the flag×surface matrix, split out of `gates.md`. Budgeted although lazy: a split that un-budgets what it moves has gamed the number rather than met it. Sized at its last re-size to the file then plus ~1.5 working units (~1,400 chars per substantial posture edit); under one unit is left now, so the next substantial posture edit trims or extracts before this cap raises. |
| `SPEC/post-closure.md` | 10,000 | The three post-archive steps, split out of `SPEC.md`; loaded only at a closing runner's final step. Budgeted although lazy, for the same reason as `gate-postures.md`. Sized like its siblings: at its last re-size, the file then plus ~1.5 working units. |
| `SPEC/task-line-segments.md` | 10,000 | The per-segment write semantics, split out of `SPEC.md` §"Task-line format" on read-vs-write: a runner *capturing* a row needs only the grammar block and the ordering rule, which stay in `SPEC.md`. Budgeted and sized like its siblings. |
| `SPEC/tasknote-selection.md` | 12,500 | The use/skip routing, the filing-discipline word budget, and the downstream-impact scan. Lazy by declaration, near-universal in practice: every filing and runner skill cites it. Sized like its siblings. |
| `claude/skills/*/SKILL.md` | 33,000 | One skill body is loaded per task, on top of `SPEC.md`. Sized to the largest ordinary body (§"Skill bodies") with under one working unit of headroom (a substantial skill edit runs +1,187 to +3,390 chars), so a near-cap body's next substantial edit extracts a lazy fragment ([[CORE-556.2]]) rather than raising this cap. |
| `claude/skills/ft-task/preamble.md` | 9,000 | The one `ft-task` fragment read on **every** run — the Step 1 / 1.5 preamble. Budgeted because a fragment that loads every run is body by another name; uncapped, it would let the `SKILL.md` row be met by moving bytes. Sized like `post-closure.md`; under half a unit is left, so the next substantial edit here trims or extracts before this cap raises. |
| `claude/skills/ft-task/SKILL.md` | 27,000 | More specific row wins. The runner body every `/ft-task` reads before any Phase 1 write, on top of `SPEC.md` and `preamble.md`. Its own row ratchets the pointer cut ([[CORE-857.4]]) instead of letting it regrow under the glob's 33,000. Sized at [[CORE-857.4]] to the file then plus one upper-bound substantial skill edit (+3,390); a new mode at that scale extracts a lazy fragment, as each flag mode already has. |
| `claude/skills/ft-release/SKILL.md` | 33,000 | More specific row wins. A release cut is a whole-repo motion whose skill is loaded alone, never alongside a tasknote. Budgeted rather than exempted so it still ratchets. Sized at its last re-size to the body then plus ~1.5 working units (a substantial edit runs +328 to +1,001); that headroom is under 5%, so NEAR CAP at 97%: about one upper-bound unit is left when it fires. |
| `claude/skills/ft-release/**` | 104,000 | Directory total — every file under the skill, summed, not a per-file cap. A release cut walks every fragment here, so capping only the body would let fragments defer load without removing it (§"Skill bodies"). Sized at its last re-size to the measured total then plus ~1.5 working units; a unit here is a new mirror pair or CI binding (+4,000 to +5,300). |
| `SPEC/procedures/ft-task.md` | 25,000 | The always-loaded runner body for Codex/Grok tasks — the non-Claude equivalent of `claude/skills/ft-task/SKILL.md`, read in full on every such cold start. Sized at its last re-size to the file then plus ~1.5 working units (a substantial edit runs +524 to +892 chars); that headroom is about 5%, so NEAR CAP at 97%: most of one upper-bound unit is left when it fires. An edit past that offsets its growth with a pointer-not-narrate trim before this cap raises; a new mode at [[CORE-473.4]]'s scale is the case §"Known over budget" exists for. |
| `claude/AGENTS-snippet.md` | 12,100 | Adopter-side always-loaded: its fenced paste-block sits in every adopter's `AGENTS.md`, re-synced by `/ft-update` on each bump. The row caps the whole file, setup prose outside the fence included, since `context_budget` measures files. Sized at its last re-size to the file then plus ~1.5 working units (a substantial edit runs +154 to +363 chars); that headroom is under 5%, so NEAR CAP at 97%: about one upper-bound unit is left when it fires. |
| `templates/subagent-probe-template.md` | 5,200 | The probe brief and return shape. Budgeted although a template, unlike the seeds exempted below: it is never written out, and its text is briefed into a probe each time one runs — each graded Phase 3 review on the Codex/Grok path (`SPEC.md` §"Who reviews"), an optional Phase 1 probe, `/ft-refactor`'s survey. Sized at its last re-size to the file then plus ~1.5 working units, rounded up to the next 100 (a routine edit runs up to +78). NEAR CAP at 98%: about 1.3 routine units are left when it fires. A new variant at the review variant's scale (+2,043) extracts or re-justifies this cap. |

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
Codex/Grok path, which is why it earns its own row above rather than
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

The §"Budgets" rows carry current rationale only. Raise/lower history —
which task moved which cap, from what to what, and the trims that held one —
lives in `git log -p -- docs/CONTEXT-BUDGET.md` and the cited tasknotes'
archives, not here. When headroom erodes, the standing remedy is to trim or
extract a lazy module or fragment; raising a cap is an explicit decision,
recorded with its reason in the commit that makes it.

## Known over budget

Self-liquidating. A surface listed here **with an open owner** is informational
at the release gate; a surface over budget **without** one blocks the cut. Each
owning task deletes its own row at closure, so the exemption expires on its own
and needs no later flip.

*Empty.* Every budgeted surface is under its cap.

## Ledger

Measured 2026-12-11 at v8.8.0, refreshed by [[CORE-964]] — the release cut,
which re-measured the four command-covered subsections. The large-reference
figures are hand-refreshed and carry their own date in that subsection. Refreshed by
`/ft-release` §7.1 in the same cut that reads it — if these numbers are stale,
the cut that made them stale skipped its own standing check.

**Replace, don't append.** A refresh overwrites the figures and the stamp in
place. Per-cut deltas — which file moved, by how much, and which task moved
it — live in `git log -p -- docs/CONTEXT-BUDGET.md`, not here; narrating
them here is how this section once outgrew the rest of the doc.

**Default-path cold start.** A ledger row, not a budget — nothing here is
CI-enforced; it sums the surfaces a flagless `/ft-task <ID>.<sub>` reads before
any Phase 1 write: `claude/skills/ft-task/SKILL.md`
(23,805) + `claude/skills/ft-task/preamble.md` (8,470) + `SPEC.md` (44,205) +
`.flaitron/tasknote/README.md` (6,429) + `templates/tasknote-template.md`
(4,119) + `SPEC/gates.md` (13,724) + `SPEC/epic.md` (6,740) = **107,492 chars**
(≈27k tokens; `.flaitron/PLAN.md`'s own band, below, is excluded since it isn't
a flaitron-shipped surface). The context-diet epics ([[CORE-EPIC-604]],
[[CORE-EPIC-724]], [[CORE-EPIC-857]]) brought it down from ≈172k chars at
v5.28.0.

**Measure every row together.** A per-file figure here is a snapshot, and the
sum is only true when every row is measured at the same moment. Refreshing one
row against stale ones produces a plausible total that describes no state the
repo was ever in — [[CORE-664]] wrote one, and its own external review caught
it.

### Always loaded to run one task

| Surface | Chars |
|---|---|
| `SPEC.md` | 44,205 |
| `claude/skills/ft-task/SKILL.md` | 23,805 |
| `claude/skills/ft-task/preamble.md` | 8,470 |
| `AGENTS.md` (`CLAUDE.md` is a symlink to it) | 10,082 |
| `.flaitron/tasknote/README.md` | 6,429 |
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
`procedures/ft-task.md` 23,667 · `model.md` 21,824 · `gate-postures.md` 20,879 ·
`cue-vocabulary.md` 18,402 · `blocked.md` 15,916 · `gates.md` 13,724 ·
`tasknote-selection.md` 11,161 · `plan-parser.md` 10,021 ·
`post-closure.md` 9,338 · `loop.md` 8,770 · `layout.md` 7,583 ·
`starter.md` 6,932 · `scope-boundaries.md` 6,919 · `epic.md` 6,740 ·
`task-line-segments.md` 6,398 · `procedures/README.md` 5,087 · `tasknote-inserts.md` 4,026 ·
`superseded-claims.md` 2,947 · `versioning.md` 1,504.

`gates.md` and `tasknote-selection.md` are lazy by declaration and
near-universal in practice, which is why they carry §"Budgets" rows; the rest
load only on their task shape. `plan-filing.md` loads only when a closure needs
its exception, rotation or filing-commit detail, since its citers point at it
consult-when-unclear ([[CORE-605]]). When a module splits out of a budgeted
file, lower the source's cap by what moved, so the moved bytes never widen its
headroom ([[CORE-607]]). Three split-out modules kept a row of their own
(`gate-postures.md`, `post-closure.md`, `task-line-segments.md`); the
narrow-use splits ([[CORE-535.3]]) and the reference split `cue-vocabulary.md`,
consulted when composing or interpreting a cue, earned none. That is why the
`SPEC/` total grows while the always-loaded set shrinks.

### Skill bodies (`SKILL.md` only)

ft-release 31,268 · ft-open-epic 30,808 · ft-update 30,361 ·
ft-seed-unattended 28,230 · ft-file-task 25,407 · ft-close-epic 25,357 ·
ft-task 23,805 · ft-audit 23,479 · ft-import-task 17,354 · ft-refactor 17,099 ·
ft-adopt 15,770 · ft-audit-repo 12,266.

Lazy fragments are not counted against a skill's row — they arrive later, and
only on the branch that needs them. Whole-directory totals for the two largest:
`ft-release` 95,992, `ft-task` 104,173. Splitting a body into fragments defers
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

`claude/AGENTS-snippet.md` 11,439 (pasted into the adopter's `AGENTS.md`) ·
`templates/tasknote-README.md` 4,912 · `templates/PLAN.md` 3,071.

### Large reference docs

`docs/PLATFORMS.md` 60,198 · `docs/MIGRATION.md` 68,908 (measured
2026-10-17 at [[CORE-807]]). Neither has ever had a ratchet.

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
(measured 2026-10-17 at [[CORE-807]]; ft-adopt cites §1 by subsection). When a
cited section outgrows its reader, split the section rather than cap the file.
These figures are hand-refreshed, outside the `/ft-release` §7.1 ledger block
(whose `wc -c` commands do not reach them), and a jump between readings means
checking which section grew.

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
