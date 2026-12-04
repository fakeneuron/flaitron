---
title: retire-promoted-starters
status: starter
tags: [starter, epic, lifecycle, spec]
created: 2026-12-03
touches:
  - SPEC/starter.md
  - SPEC/epic.md
  - claude/skills/ft-open-epic/SKILL.md
  - claude/skills/ft-close-epic/SKILL.md
---

# CORE-945 | retire-promoted-starters

[← PLAN.md](../PLAN.md) · 🌱 Starter (filed 2026-12-03)

## 🌱 Starter context

_Captured 2026-12-03 from a natabula session that found six stale starters. Promote with `/ft-task`; if the design grows past one task, open it as an epic._

### Why this exists

A starter promoted through `/ft-open-epic` is never retired. Natabula had six leftovers: NAT-634, 635, 641, 656, 668 and 677. Each one's epic was closed (634 was cancelled), yet each file still sat at `status: starter` in the active `.flaitron/tasknote/` directory. Visualizers and counts that read `status: starter` treat them as pending work, and next-move suggestions can't tell them from live starters. Natabula cleaned them by hand (natabula `1f62a27`): moved to `archive/natabula/`, `status: completed`, `**Archived:**` stamp, nav line "promoted to NAT-EPIC-<N> and retired".

The cause, as far as the spec reads:

- `SPEC/starter.md` §"Lifecycle" step 3 covers only `/ft-task <ID>` promoting a starter in place: the same ID, flipped to `in-progress`.
- An epic-sized starter says "open with `/ft-open-epic`". That skill mints a fresh `<AREA>-EPIC-<N>` plus children, so the starter's own ID is never touched again.
- I found no step in `/ft-open-epic` or `/ft-close-epic` that names or retires the source starter.

### Solution shape

- Record which starter an epic came from, so closing the epic can retire it. Candidate carrier: `related-tasks:` on `.1`, a `Source starter:` line on the parent row, or an explicit argument to `/ft-open-epic`.
- Retire at one defined point, using the same archive mechanics as a closed tasknote: move to `archive/<area>/`, stamp `**Archived:**`, give it a status that cannot read as pending, keep the body as the historical record.
- A cancelled epic retires its starter too, with a note saying so (NAT-634 is the example).

### Files to touch (preliminary survey — drift-check at promotion)

- `SPEC/starter.md` — add the epic-promotion path to the lifecycle, and the retirement rule.
- `SPEC/epic.md` — where the epic's closure or opening does the retirement.
- `claude/skills/ft-open-epic/SKILL.md` — accept or detect the source starter, record it.
- `claude/skills/ft-close-epic/SKILL.md` — retire the recorded starter at closure, if closure owns it.
- Possibly a drift check in `tools/drift-checks.sh` for a `status: starter` file whose epic is closed. The visualizer's starter count (`viz/`) is the other consumer.

### Explicitly out of scope

- Cleaning adopters' existing leftovers. Each adopter can do it by hand, as natabula did; a fleet wave is a separate decision.
- Changing the `/ft-task` in-place promotion path, which already works.

### Open at promotion (Phase 1 should resolve)

- Does `/ft-open-epic` take a source starter ID, or detect it? Lean: an explicit optional argument, since detection by name or `related-tasks:` guesses.
- Does epic opening or epic closure retire the starter? Lean: closure, so an abandoned open epic keeps its starter.
- Which `status:` marks a retired starter? Natabula's archive holds 925 `completed`, 102 `in-progress` and 1 `sidequest` notes, so archive status is not tightly checked today. Is that its own drift item?
- Should the drift check be in this task or a follow-up?

### Related

- natabula `1f62a27` — the manual cleanup this task would make unnecessary.
- natabula NAT-EPIC-634, NAT-EPIC-635, NAT-EPIC-641, NAT-EPIC-656, NAT-EPIC-668, NAT-EPIC-677 — the closed epics whose starters leaked.
