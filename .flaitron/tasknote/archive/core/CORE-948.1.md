---
title: cursor-support-status discovery
status: completed
tags: []
created: 2026-12-08
due:
related-tasks: [CORE-EPIC-948, CORE-947]
# Optional planning keys — omit when absent (SPEC.md §Tasknote frontmatter).
# Omitted means undeclared, not "touches nothing" / "safe with everyone".
# touches:
#   - path/or/glob
# blocked-by:
#   - TASK-ID
# parallel-safe-with:
#   - TASK-ID
# supersedes:
#   - TASK-ID
---

# CORE-948.1 | cursor-support-status discovery

[← PLAN.md](../../../PLAN.md) · 🟢 In progress · 🔗 [[CORE-EPIC-948]] · [[CORE-947]]

## 🎯 Goal

File the work to remove Cursor support from flaitron and support only Grok Build, Codex CLI, and Claude Code under [[CORE-EPIC-948]].

## ✅ Acceptance

- [x] Discovery Notes inventory the Cursor bundle, adopter wiring, compatibility and release contracts, and affected templates or checks.
- [x] A resolved-scoping table records the operator's decisions.
- [x] PLAN.md contains concrete scopes for [[CORE-948.2]] and [[CORE-948.3]], each targeting 50 words with a 70-word cap.
- [x] The scope of [[CORE-948.N]] covers verification of the selected support outcome.
- [x] The closure log records a doc-drift verdict for each AI-referenced document.

## 🧩 Subtasks

- [x] Inventory the shared design surface and adopter entry points.
- [x] Skim archive/core for release and wiring precedents.
- [x] Check the filed premise and cited paths against current evidence.
- [x] Resolve open scoping questions with the operator.
- [x] Draft and count the words in each implementation scope.
- [x] File child rows beneath the parent and record their dependencies.
- [x] Verify PLAN grammar, indentation and references.
- [x] Sweep for doc drift, close the Discovery row and archive this note.

## 🔗 Related

- [[CORE-EPIC-948]] tracks implementation of the three-agent support decision.
- [[CORE-947]] records the v8.7.0 Cursor dogfood skip and the operator's question about continued support.

## 🌳 Fan-out

- **Sequential:** [[CORE-948.2]] after [[CORE-948.1]], then [[CORE-948.3]] after [[CORE-948.2]].
- **Synthesis:** [[CORE-948.N]] audits both implementation children.

## 🧭 Deep Pre-pass

### Constitution

- Support exactly three agents: Grok Build, Codex CLI, and Claude Code. Remove Cursor as a platform across both its terminal and IDE integrations. The operator is the sole user and chose direct removal.
- Remove the shipped `cursor/` bundle and Cursor-specific behavior from installation, platform detection, updater reconciliation, tests, and drift checks. Remove `.cursor/skills/` as a flaitron wiring path, including logic where an existing `.cursor` directory suppresses Grok setup.
- Align current platform documentation, examples, release procedures, and dogfood requirements with the three-agent roster. Preserve archived release receipts and tasknotes as historical records.
- Cover the supported paths with the installer, updater, and drift-check suites. Existing user directories stay user-owned. The epic needs no migration tooling, compatibility alias, or deprecation window.
- The vendor identifies Grok Build as the unified successor to the Cursor and Grok CLIs. The operator used Cursor through its terminal agent. [Vendor announcement](https://grok.com/news/cursor-is-now-grok-build) · [CLI migration guide](https://docs.grok.com/build/whats-new)

### Specification

The operator approved the Constitution. The two children below implement one support decision.

| Child | Deliverable | Acceptance |
|---|---|---|
| [[CORE-948.2]] | Limit installer and fleet-updater behavior to Claude Code, Codex CLI, and Grok Build. Update the tests and any checks coupled to these entry points in the same change. | All three supported agents work through their existing entry points. Explicit Cursor selection gets the standard unknown-agent result. A leftover `.cursor/` directory cannot suppress Grok detection or cause writes to that directory. Verify with the installer and updater suites. |
| [[CORE-948.3]] | After .2, remove the shipped `cursor/` bundle and align platform guides, agent instructions, examples, release dogfood, and remaining drift checks with the supported roster. | Active guidance and checks refer users to the three supported platforms. The release workflow requires receipts for those three. Drift checks and their self-tests pass. A repository search accounts for residual Cursor platform references, including historical records. |

[[CORE-948.N]] audits the combined result against both new-project installation and release verification. The audit checks that every supported platform still has documented wiring and that current tooling neither provisions nor requires Cursor.

### Clarifications

The operator approved the two-child specification. The scoping discussion resolved the following questions.

| Question | Resolution |
|---|---|
| Which agent targets remain? | Grok Build, Codex CLI, and Claude Code. Remove Cursor support from both the terminal and IDE paths. |
| Who needs a migration? | The operator is the sole user. Remove support directly. Existing user-owned directories are outside the cleanup. |
| What happens to release history? | Keep archived tasknotes and release receipts. Update current release instructions and compatibility claims to reflect the three supported agents. |
| How is the work sequenced? | [[CORE-948.2]] changes installer and updater behavior first. [[CORE-948.3]] removes the bundle and aligns guides and release checks. [[CORE-948.N]] verifies the combined result. |

---

## 📝 Phase 1: Discovery

- [x] Reviewed the three open epic rows in the Medium section of PLAN.md.
- [x] **Relevance Assessment** — Proceed. The operator settled the support decision during the deep pre-pass. The two implementation children can now be scoped against it.
- [x] Read the installer, updater wiring registry, suites, snippet and release contracts, and platform documentation.
- [x] **Best Practices Review** — keep platform selection in the installer, reconciliation in the updater registry, and parity checks derived from actual shipped snippets. Preserve cross-platform skill frontmatter validation.
- [x] **Archive skim** — checked the declared CORE archive and followed the Cursor and Grok wiring decisions through the v8.7.0 release.
- [x] **Drift check** — the parent still describes an open decision. Refine it at filing. The installer anchor coupling affects the child boundary as detailed below.
- [x] Clarifications resolved during the deep pre-pass. The operator approved its exit. See the resolved scoping table below.
- [x] Drafted two ordered child scopes. Discovery files PLAN rows and has no separate product-file deliverable.

**Discovery Notes:**

| Resolved scoping | Decision |
|---|---|
| Supported agents | Grok Build, Codex CLI, Claude Code. Remove Cursor CLI and IDE support. |
| Adoption and history | Sole user. No migration tooling. Preserve user-owned directories and historical receipts. |
| Child ordering | First stop selecting, provisioning, and reconciling Cursor. Then remove the bundle and all remaining references that advertise or require support. |

**Source inventory and implementation boundary**

- `install.sh` selects agents from explicit input, project directories, and installed CLIs or home directories. Its global skill scan can also suppress installation on a supported platform. `tools/update-adopters/wiring.mjs` drives both additions and pruning from the surface registry. Exercise these paths with the installer and updater suites. Update the executable adopt/update skill instructions wherever they could still create, inspect, or prune Cursor wiring.
- `installer_anchors` compares every on-disk snippet with the installer's mapping and runs its wiring function. Keep the internal snippet and destination mappings until the commit removing the bundle. External selection and detection stop in .2. In .3 remove both mappings, the snippet, its procedure pointer, and the matching parity and test entries together. This preserves the guard for each supported agent across both commits.
- Review Grok's snippet, release skill and dogfood SOP, compatibility matrix and stamp footers, SPEC layout/procedure map, repo and adopter guides, audit overlay, budget references, and both the self-host and template tasknote READMEs. Keep research and release history distinguishable from current support claims. The architecture artifact covers the visualizer. Its CSS pointer and search-position variables are unrelated to the agent.
- [[CORE-438.4]], [[CORE-438.5]] and [[CORE-438.N]] trace the old Cursor integration. [[CORE-456.2]], [[CORE-456.3]], [[CORE-878]] and [[CORE-889]] establish Grok's native path and the existing Claude and Codex reuse paths. [[CORE-851]] and [[CORE-868.2]] explain the installer anchors. [[CORE-947]] records the actual release receipts.

**Draft child descriptions**

- [[CORE-948.2]] | remove-cursor-selection — Remove Cursor from installer selection, detection, global lookup, updater reconciliation, and adopt/update instructions. Verify Claude, Codex, and Grok wiring, unknown-agent handling, and Grok detection beside an untouched `.cursor/` directory. Retain the internal path mappings until bundle removal.
- [[CORE-948.3]] | remove-cursor-bundle — Remove the Cursor bundle and its remaining installer mappings together. Align shipped snippets, guides, templates, release dogfood, and drift checks with the three supported agents. Preserve historical receipts. Verify snippet parity and installer anchors and account for residual platform references.

## 🛠️ Phase 2: Execution

- [x] Used the existing nested Discovery and audit rows as the filing pattern.
- [x] Kept the change within PLAN and this tasknote.
- [x] Filed the child scopes, dependency order, and approved model and unattended markers.
- [x] New tests — N/A for a PLAN filing.

**Implementation Notes:**

Filed two implementation rows as estimated. [[CORE-948.2]] is 37 words and [[CORE-948.3]] is 40 words. The parent and audit descriptions now carry the approved three-agent scope. [[CORE-933]] concerns audit-window evidence and [[FE-157]] concerns the visualizer compiler. Neither requires reconciliation.

Proposed [[CORE-948.2]] at moderate (epic seed heavy) because the removal paths and regression checks are settled. [[CORE-948.3]] retains heavy for the coordinated platform, release and parity edits. The operator approved the moderate assignment and unattended eligibility for .2 after Discovery closes. No other row was proposed or affected by that approval.

## 🧪 Phase 3: Testing & Linting

- [x] Targeted code tests — N/A for a planning-only change.
- [x] Code lint/typecheck — N/A for Markdown.
- [x] Verification — checked the nested row order, model tags, unattended placement, shortnames, and description lengths against the filing contract.
- [x] External diff review — N/A for a Discovery filing.
- [x] Visual confirmation — N/A for PLAN rows.

**Testing Notes:**

The two implementation descriptions meet the 50-word target (37 and 40 words). Only [[CORE-948.2]] carries the unattended marker. The sequential and synthesis links match the filed IDs.

## 🚀 Phase 4: Closure

- [x] Reviewed the AI-referenced documentation roster below. Current platform behavior still matches the shipped code. The implementation children own the changes to current support claims.
- [x] Closed the nested Discovery row, set completed status, and archived the tasknote under the declared CORE path.
- [x] Reconciled scope — N/A for a Discovery filing with no separate file deliverable.
- [x] Learnings — the internal installer mappings and bundle removal must land together. Recorded in [[CORE-948.3]].

| AI-referenced document | Discovery verdict |
|---|---|
| `README.md` | No change |
| `AGENTS.md` | No change |
| `SPEC.md` | No change |
| `docs/MIGRATION.md` | No change |
| `claude/AGENTS-snippet.md` | No change |
| `codex/AGENTS-snippet.md` | No change |
| `cursor/AGENTS-snippet.md` | No change |
| `grok/AGENTS-snippet.md` | No change |
| `docs/CONVENTIONS.md` | No change |
| `CONTRIBUTING.md` | No change |
| `SECURITY.md` | No change |
| `docs/AGENT-NEUTRALITY.md` | No change |
| `docs/PLATFORMS.md` | No change |
| `claude/CAPABILITIES.md` | No change |
| `docs/AGENT-COMPAT.md` | No change |
| `docs/EXTERNAL-AGENTS.md` | No change |
| `docs/WORKTREES.md` | No change |
| `docs/VISION.md` | No change |

**Final Summary:**

Filed [[CORE-948.2]] for installer and updater behavior and [[CORE-948.3]] for removing the bundle and aligning support documentation and release checks. [[CORE-948.N]] verifies the resulting three-agent roster. Implementation remains open.

**Archived:** 2026-12-08
