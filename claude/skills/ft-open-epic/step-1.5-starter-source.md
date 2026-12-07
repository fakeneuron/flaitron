# Step 1.5 — Open an epic from a filed starter (executable steps)

> Lazy-loaded SKILL fragment. Loaded by `ft-open-epic` SKILL.md Step 1.5 when `$ARGUMENTS` leads with a plain `<AREA>-<N>` (no `.<sub>`, no `EPIC-`). See `claude/skills/ft-open-epic/SKILL.md` for the always-loaded default flow, and `SPEC/starter.md` §"Lifecycle" step 4 for the contract this executes.

An epic-sized starter is opened as an epic under its own number: `<AREA>-<N>` becomes `<AREA>-EPIC-<N>`. The epic's rows replace the starter's row, and the starter note retires in the same filing, so it never outlives its row. The number is the link, so no carrier field records it.

## Entry (Step 1.5)

Set `starter-mode = true`. A trailing `--deep` also takes its own Step 1.5 bullet. Then check, stopping on the first failure with a plain line naming it (nothing written yet):

1. **The note.** `.flaitron/tasknote/<AREA>-<N>.md` exists with `status: starter`. Missing → say the ID has no starter (a plain row is opened by filing the epic in the default flow and removing the row by hand). Another status → this skill does not take it: an in-flight or parked note stays with `/ft-task <AREA>-<N>`, whose Phase 1 Re-scope can turn it into an epic.
2. **The row.** PLAN.md has an open `- [ ] **<AREA>-<N>**` row outside `## Completed`. None → stop and ask; do not invent one.
3. **The number is free for the epic.** No `**<AREA>-EPIC-<N>**` or `**<AREA>-<N>.<sub>**` row in PLAN.md or PLAN-ARCHIVE.md, and no `<AREA>-<N>.<sub>.md` note, active or archived. A hit → stop: something already claimed the epic form of this number.

Read the whole starter now. It stands in for the Step 1 conversation context in every later step. Step 1's single-task-scope check is skipped, because the operator named the starter as epic work.

## Step 2 — Inputs

Pre-populate from the row: **Area** from the ID prefix, **Shortname** from its `| shortname`, **Model** from its `[model]`. **M** comes from the starter's `### Solution shape` / `### Files to touch` when they imply a split; otherwise propose one. Priority is the section the row sits under, shown at Step 3 as usual.

## Step 3 — Number

`<next-N>` is `<N>`, locked. Skip the `SPEC/plan-filing.md` §"ID allocation" number scan, whose carve-out covers this reuse, but still resolve `<area>` by looking up the prefix in `.flaitron/tasknote/README.md` §"Archive layout" (never derived; no row → stop and ask). The Step 3 surface still shows the block and still takes a priority override, but not a numeric one: a different number would cut the link. Add one line to the surface: `Retires:   <AREA>-<N> starter → archive/<area>/<AREA>-<N>.md`.

## Step 4 — Replace the row, retire the starter

Run the filing-commit pre-check as written, then:

1. **Replace the row.** Write the three-line block (two without an audit) **in place of** the starter's row, at its position in its section. With a priority override, delete the row and append the block under the new section as written; a section the deletion leaves empty gets its `(none)` back (`SPEC/plan-filing.md` §"Empty-section placeholder"). Draw the parent's long description from the starter row, dropping its filing tail (`Epic-sized — …`, `Filed with starter at …`), and keep it under the 70w cap.
2. **Retire the note.** `mkdir -p .flaitron/tasknote/archive/<area>`, then `git mv .flaitron/tasknote/<AREA>-<N>.md .flaitron/tasknote/archive/<area>/<AREA>-<N>.md`. The note is tracked: the foreign-dirt gate already refused an uncommitted one. Then edit the moved file:
   - `status: starter` → `status: completed`.
   - Nav line: `🌱 Starter (filed <date>)` → `🌱 Starter, promoted to [[<AREA>-EPIC-<N>]] and retired <today> (filed <date>)`. Keep any `· 🔗 …` segment after it.
   - Append `**Archived:** <today>` as the last line, after a blank line.
   - Change nothing else. The body is the record.
3. **Verify, then stage.** `grep -q '^status: completed$'` and `grep -qE '^\*\*Archived:\*\* [0-9]{4}-[0-9]{2}-[0-9]{2}$'` on the archived path both succeed. Then `git add .flaitron/PLAN.md .flaitron/tasknote/archive/<area>/<AREA>-<N>.md`.

Post-stage verification also recognizes the removed starter row, any restored `(none)`, and the rename. The commit body gains a line: `Replaces the <AREA>-<N> starter row; retires its note to archive/<area>/.` When Step 4 leaves the filing uncommitted, the rename and the edits ride the Step 10 closure commit with the rows, and Step 10 stages the retired path beside the `.1` archive.

## Step 5 — Link the `.1`

Add `<AREA>-<N>` to the `.1`'s `related-tasks:` and to its `## 🔗 Related` as `- [[<AREA>-<N>]] — retired source starter`. In Step 6, the starter's `### Open at promotion` feeds the clarifying questions and its `### Files to touch` feeds the inventory. Its `### Acceptance that decides it` criteria land on the child rows or in the Resolved scoping table, and none is dropped silently.
