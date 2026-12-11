# Fan-out — M>1 scaffold placeholder and fill (executable steps)

> Lazy-loaded SKILL fragment. Loaded by `ft-open-epic` SKILL.md Step 5 when the epic has M>1 implementation children, and by Step 7 (unless already loaded) when M>1 at the fill or Step 5 injected the placeholder. Carries the `## 🌳 Fan-out` placeholder injection (Step 5), the M-shift rule, and its fill (Step 7). A run with M=1 at both steps never reads it. See `claude/skills/ft-open-epic/SKILL.md` for the always-loaded default flow.

## Scaffold injection (Step 5)

Inject an empty `## 🌳 Fan-out` placeholder in the same top-block slot (after Related, before Handoff / Deep Pre-pass / the `---` rule):

```markdown
## 🌳 Fan-out

- **Parallel:**
- **Sequential:**
- **Synthesis:**
```

Leave the rows blank at scaffold — Step 7 fills them when the child lines are filed. Contract: [`SPEC/tasknote-inserts.md`](../../../SPEC/tasknote-inserts.md) and [`SPEC/epic.md`](../../../SPEC/epic.md) §"Fan-out". The heading is an optional insert, not a template change.

## M shift between Step 5 and Step 7

Discovery can move M across 1 after the scaffold. Check before the fill:

- **M grew past 1** (M=1 at Step 5, so no placeholder) — inject the empty placeholder now, per §"Scaffold injection (Step 5)", then fill it below.
- **M fell to 1** (placeholder injected at Step 5) — delete the whole empty `## 🌳 Fan-out` block and skip the fill; Step 8 checks that an M=1 note has no Fan-out heading.

## Fan-out fill (Step 7)

**Fan-out fill (when M>1).** The placeholder (from Step 5, or the M-shift rule) is still empty. Populate `## 🌳 Fan-out` from the Discovery scoping: Parallel (independent children that may share worktrees), Sequential (`[[ID]] after [[pred]]`), Synthesis (the `.N` audit; no extra parent synthesis task). Omit a row that does not apply. When Discovery did not classify, default every implementation child to Sequential and `.N` to Synthesis. Do not write `blocked-by` / `parallel-safe-with` onto the child PLAN lines — those keys live on each child's tasknote at `/ft-task` scaffold (YAML echo). Contract: [`SPEC/epic.md`](../../../SPEC/epic.md) §"Fan-out".
