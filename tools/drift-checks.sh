#!/usr/bin/env bash
# Cross-file drift checks — the shell of the CI `drift` job and of the
# `/ft-release` §7.1 release walk (CORE-734.2). Both invoke this file, so
# neither parses the other's shape:
#
#   bash tools/drift-checks.sh            # every check (CI)
#   bash tools/drift-checks.sh 'pair_*' skill_name_invariant
#                                         # names or globs pick checks (§7.1)
#
# Self-host repo maintenance, not a workflow tool: adopters never run it, and
# it is not a second CLI carve-out (SPEC/scope-boundaries.md).
#
# Every function IS the shell for its check (CORE-734.4); nothing else
# carries a copy. SPEC/layout.md and step-7.1-standing-checks.md state the
# rule for skill_name_invariant, shipped_skill_parity and context_budget
# and point here; docs/MIGRATION.md §1.2.1 does the same for
# skill_frontmatter_yaml (CORE-744). Each `pair_*` function has a §7.1 catalogue entry in
# step-7.1-mirror-pairs.md that names it and says what a finding means.
# Design notes sit as `#` comments inside the body, next to the line they
# explain. skill_pin_guard_parity (CORE-729), final_newline (CORE-621),
# sidequest_orphan (CORE-742.2), plan_placeholder (CORE-918.3), handoff_rows
# (CORE-866), installer_anchors (CORE-868.2), supply_chain (CORE-904) and
# updater_roster (CORE-936) have neither a source rule nor a catalogue entry.
# snippet_roster_parity and coverage_pin (CORE-924), reconciled_pin
# (CORE-919.3) and shellcheck_pin (CORE-949.4) automate a rule stated
# elsewhere — the snippet roster's §7.1 installed-surface check, the "bump
# both together" comments in justfile, ci.yml and install-test.yml, and
# /ft-release Step 5's overlay-pin bump.
#
# Shape rules — the dispatcher below reads them:
# - One check per top-level function, `name() {` and its closing `}` each at
#   column 0, preceded by a `#` line carrying the check's title. Checks run in
#   file order. A function here that is not a check would run as one, unless
#   its name is `_`-prefixed: helpers shared by checks (`_description_flags`)
#   take a leading `_`, which the dispatcher's `fns=` pattern and the
#   self-test's coverage regex both skip.
# - Each check runs as its own `bash -e` process, no `pipefail` — the shell
#   GitHub ran each `run:` step in before the move. A subshell would not do:
#   `set -e` is ignored inside `( … ) || …`. Pair B/J/M fail on an empty
#   `grep -o` under pipefail (CORE-729).
# - Each loop carries a `bad=` accumulator so a finding fails the check. Do not
#   "simplify" that to `out=$(for … done)`: bash's `$( )` parser reads a `case`
#   pattern's closing `)` as the end of the substitution, and the flag checks
#   below die with `syntax error near unexpected token ';;'`.
# - Each check counts what it actually compared in `n` and fails
#   `VACUOUS <check>` on zero (CORE-739.2): a renamed heading, a moved
#   directory or a copy without `.git` empties the loop, and an empty loop
#   finds nothing. The floor is per check, not per row, so one skill with no
#   flags or one glob row with no file stays legal. Count with n=$((n+1)),
#   never ((n++)), which returns 1 from zero and ends a `bash -e` check.
#   skill_pin_guard_parity and pair_h need no counter: an empty read already
#   fails their own guards. shipped_skill_parity, sidequest_orphan,
#   handoff_rows and reconciled_pin floor on their read set instead of a
#   counter; pair_p and
#   plan_placeholder count inside their awk.
# - bash 3.2 compatible: the §7.1 walk runs on the operator's machine.
# - shellcheck -s bash clean: the CI `drift` job lints this file at a pinned
#   version before running it (CORE-949.2). A deliberate literal takes a
#   `# shellcheck disable=` naming why, on the narrowest command shellcheck
#   scopes it to (a finding in a `done < <(…)` redirect means the whole
#   loop); a real finding gets fixed.
# - Each check needs one seeded-drift case in tools/drift-checks.test.mjs
#   (CORE-739.3); its coverage test fails on a check without one.

# Skill-name invariant (SPEC/layout.md §"Skill namespace")
skill_name_invariant() {
# A runtime may take a skill's slug from its `name:` or from its directory,
# so a rename that moves one and not the other ships a skill answering to
# two slugs. Took over from wrapper_name_invariant, which read the
# claude/commands/ stubs retired at CORE-769.2. The audit overlay is out of
# scope: it lives outside both directories and is named for its fork.
bad=
n=0
for f in claude/skills/*/SKILL.md codex/skills/*/SKILL.md; do
  [ -f "$f" ] || continue
  n=$((n+1))
  nm=$(awk 'NR==1 { if ($0 != "---") exit; next } /^---$/ { exit } /^name: / { sub(/^name: /, ""); print; exit }' "$f")
  [ "$nm" = "$(basename "$(dirname "$f")")" ] || { echo "NAME MISMATCH  $f :: name: $nm"; bad=1; }
done
[ "$n" -gt 0 ] || { echo "VACUOUS skill_name_invariant  no SKILL.md examined"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Shipped-skill parity (claude/skills ↔ codex/skills)
shipped_skill_parity() {
# Two empty inventories diff clean, so both empty is the vacuous case; one
# empty side is already a diff.
cl=$(find claude/skills -mindepth 1 -maxdepth 1 -type d -exec test -f "{}/SKILL.md" \; -print | sed 's#^claude/skills/##' | sort)
cx=$(find codex/skills  -mindepth 1 -maxdepth 1 -type d -exec test -f "{}/SKILL.md" \; -print | sed 's#^codex/skills/##' | sort)
[ -n "$cl$cx" ] || { echo "VACUOUS shipped_skill_parity  no skill inventory read"; exit 1; }
diff -u <([ -z "$cl" ] || printf '%s\n' "$cl") <([ -z "$cx" ] || printf '%s\n' "$cx")
}

# Skill/pin guard parity (docs/PLATFORMS.md §"One canonical install path per project")
skill_pin_guard_parity() {
# CORE-729: one byte-identical guard paragraph in each of the seven
# adopter-subset bodies that resolve <root>; edit all seven together.
got=$(grep -h '^\*\*Skill/pin guard\.\*\*' claude/skills/*/SKILL.md | sort | uniq -c | awk '{print $1}' | tr '\n' ' ')
[ "$got" = "7 " ] || { echo "GUARD DRIFT  copies-per-variant: $got (want one variant x7)"; exit 1; }
diff -u <(printf 'claude/skills/%s/SKILL.md\n' ft-close-epic ft-file-task ft-import-task ft-open-epic ft-refactor ft-seed-unattended ft-task) \
        <(grep -l '^\*\*Skill/pin guard\.\*\*' claude/skills/*/SKILL.md)
}

# Context budget (docs/CONTEXT-BUDGET.md §"Budgets")
context_budget() {
# Reads the Budgets table and restates no cap. The release-time reading
# of a finding (§"Known over budget") is in step-7.1-standing-checks.md.
# A surface at or above its row's near-cap percentage (and not over the cap)
# prints a `NEAR CAP` line: informational, never sets `bad`, so the check
# still exits 0 (CORE-869.3). The percentage is 95 unless the row's "Why"
# cell says `NEAR CAP at N%`, N from 1 to 99; any other N fails (CORE-891).
bad=
# $exact is the set of non-glob rows, excluded from a glob row's expansion
# so the most specific row wins. Collapse newlines: $(...) keeps them, and
# the case pattern below matches a space-delimited path. Without tr, a
# specific row never exempts its file from the glob row (CORE-690:
# ft-release at 34641 failed the 33000 glob while staying under its own
# 40000 row).
n=0
# shellcheck disable=SC2016  # backticks are literal regex text
exact=$(awk '/^## Budgets$/,/^## Known over budget/' docs/CONTEXT-BUDGET.md \
        | grep -E '^\| `[^`]+` \| [0-9,]+ \|' \
        | sed -E 's/^\| `([^`]+)` \|.*/\1/' \
        | grep -v '\*' \
        | tr '\n' ' ')
# shellcheck disable=SC2016  # backticks are literal regex text
while IFS='|' read -r surface budget why; do
  budget=${budget//,/}
  near=95
  if [[ $why =~ NEAR\ CAP\ at\ ([0-9]+)% ]]; then
    near=${BASH_REMATCH[1]}
    [[ $near =~ ^[1-9][0-9]?$ ]] || { echo "BAD NEAR CAP  $surface  $near%"; bad=1; continue; }
  fi
  case "$surface" in
    # A row ending in /** is a directory total: sum every file under it and
    # compare the sum. It is not a glob to expand, and it neither exempts
    # nor is exempted by the per-file rows, so a fragment counts once toward
    # its parent's directory row and again toward any per-file row it
    # matches. `find` on a literal directory, no glob to go unmatched; the
    # same find … -exec cat | wc -c idiom as the §7.1 ledger refresh, so
    # the two agree. This arm sits first because *'*'* would otherwise catch it.
    *'**')
      [ -d "${surface%/\*\*}" ] || { echo "MISSING DIR  $surface"; bad=1; continue; }
      sz=$(find "${surface%/\*\*}" -type f -exec cat {} + | wc -c)
      n=$((n+1))
      if [ "$sz" -gt "$budget" ]; then echo "OVER BUDGET  $surface  $sz > $budget"; bad=1
      elif [ $((sz * 100)) -ge $((budget * near)) ]; then echo "NEAR CAP  $surface  $((sz)) of $budget ($((sz * 100 / budget))%)"; fi
      ;;
    # Globs stay globs, an allowed exception to step-7.1-standing-checks.md
    # §"Glob-free by design": a newly shipped skill or SPEC/ module is
    # measured with no edit here. Do not turn them into find loops. Unquoted
    # $surface expands under bash; an unmatched pattern stays literal and
    # the -f test skips it.
    *'*'*)
      for f in $surface; do
        [ -f "$f" ] || continue
        case " $exact " in *" $f "*) continue ;; esac
        sz=$(wc -c < "$f")
        n=$((n+1))
        if [ "$sz" -gt "$budget" ]; then echo "OVER BUDGET  $f  $sz > $budget"; bad=1
        elif [ $((sz * 100)) -ge $((budget * near)) ]; then echo "NEAR CAP  $f  $((sz)) of $budget ($((sz * 100 / budget))%)"; fi
      done
      ;;
    *)
      sz=$(wc -c < "$surface")
      n=$((n+1))
      if [ "$sz" -gt "$budget" ]; then echo "OVER BUDGET  $surface  $sz > $budget"; bad=1
      elif [ $((sz * 100)) -ge $((budget * near)) ]; then echo "NEAR CAP  $surface  $((sz)) of $budget ($((sz * 100 / budget))%)"; fi
      ;;
  esac
done < <(awk '/^## Budgets$/,/^## Known over budget/' docs/CONTEXT-BUDGET.md \
         | grep -E '^\| `[^`]+` \| [0-9,]+ \|' \
         | sed -E 's/^\| `([^`]+)` \| ([0-9,]+) \|(.*)/\1|\2|\3/')
# A renamed `## Budgets` heading or reshaped row leaves the read empty.
[ "$n" -gt 0 ] || { echo "VACUOUS context_budget  no Budgets-table surface measured"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Final newline (.editorconfig insert_final_newline)
final_newline() {
# `.flaitron/tasknote/archive/` is excluded like pair_p/pair_q below: it's
# write-once history predating this check, not a live surface to ratchet.
bad=
n=0
while IFS= read -r f; do
  case "$f" in .flaitron/tasknote/archive/*) continue ;; esac
  [ -s "$f" ] || continue
  n=$((n+1))
  [ -z "$(tail -c1 "$f")" ] || { echo "NO FINAL NEWLINE  $f"; bad=1; }
done < <(git grep -Il '' -- .)
# Outside a git checkout `git grep` lists nothing.
[ "$n" -gt 0 ] || { echo "VACUOUS final_newline  no tracked text file examined"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Brand near misses (CORE-860)
brand_nearmiss() {
# Spelling only; casing is brand_casing below. POSIX ERE boundaries
# avoid matching valid identifiers such as flaitronSpec. The two sources
# below carry the intentional examples; no other tracked text is exempt.
# Two processes, not one grep per file (CORE-869.2); one grep over every
# file measured 2.7 s, this 0.6 s. `git grep -l` (threaded) names the
# candidates; one grep -H then prints the path:line:text the per-file loop
# assembled, in ls-files order. The prefilter reads binaries as text (-a),
# so git's binary rules never drop a file; grep -I still skips them. grep,
# not `git grep`, prints: it follows a tracked symlink (CLAUDE.md) as the
# loop did, where `git grep` reads the link text, so a symlink is always a
# candidate, and so is a path with a newline, which the newline-joined list
# cannot hold. A failed prefilter makes every file a candidate. The path
# loops are builtins only. A read error is reported once, not per file.
bad=
n=0
re='(^|[^[:alnum:]_])(flatiron|flatron|flaitrn|flaitorn|flaiton|flaytron|fliatron|falitron|flaitron[ens])([^[:alnum:]_]|$)'
nl='
'
files=()
while IFS= read -r -d '' f; do
  case "$f" in tools/drift-checks.sh|tools/drift-checks.test.mjs) continue ;; esac
  [ -f "$f" ] || continue
  n=$((n+1))
  files+=("$f")
done < <(git ls-files -z)
[ "$n" -gt 0 ] || { echo "VACUOUS brand_nearmiss  no tracked file examined"; exit 1; }
rc=0
cands=$(LC_ALL=C git grep -laiz -E "$re" | tr '\0' '\n'; exit "${PIPESTATUS[0]}") || rc=$?
[ "$rc" -le 1 ] || { printf 'BRAND SCAN ERROR  git grep exit %s\n' "$rc"; bad=1; }
sel=()
for f in "${files[@]}"; do
  if [ -n "$bad" ] || [ -L "$f" ]; then sel+=("$f"); continue; fi
  case "$f" in *"$nl"*) sel+=("$f"); continue ;; esac
  case "$nl$cands$nl" in *"$nl$f$nl"*) sel+=("$f") ;; esac
done
[ "${#sel[@]}" -gt 0 ] || exit 0
rc=0
hits=$(LC_ALL=C grep -HnEiI "$re" -- "${sel[@]}") || rc=$?
[ -z "$hits" ] || { printf '%s\n' "$hits" | sed 's/^/BRAND NEAR MISS  /'; bad=1; }
[ "$rc" -le 1 ] || { printf 'BRAND SCAN ERROR  grep exit %s\n' "$rc"; bad=1; }
[ -z "$bad" ] || exit 1
}

# Brand casing (brand/BRAND.md §"Name casing")
brand_casing() {
# A standalone name is `flaitron` or, for the business, `FLAITRON`; any other
# casing fails. Same word boundary as brand_nearmiss, so joined identifiers
# (FLAITRON_HOME, cachedFlaitronFile) pass. Exempt: write-once history (the
# tasknote archive, PLAN-ARCHIVE.md), the two sources carrying examples, and
# a line marked `brand-casing: fixture` (a test that needs another casing).
# A backticked mention of the marker is prose naming it, not a mark, so the
# lines that document it stay checked.
# awk walks every occurrence: a line can hold a good and a bad one. LC_ALL=C
# keeps tolower ASCII-only, so byte offsets match the original line.
bad=
n=0
while IFS= read -r -d '' f; do
  case "$f" in
    tools/drift-checks.sh|tools/drift-checks.test.mjs|.flaitron/tasknote/archive/*|.flaitron/PLAN-ARCHIVE.md) continue ;;
  esac
  [ -f "$f" ] || continue
  n=$((n+1))
  rc=0
  hits=$(LC_ALL=C awk '
    /(^|[^`])brand-casing: fixture/ { next }
    {
      low = tolower($0); off = 0
      while ((i = index(substr(low, off + 1), "flaitron")) > 0) {
        p = off + i
        w = substr($0, p, 8)
        # BSD awk reads substr(s, 0, 1) as the first character, not "".
        pre = p > 1 ? substr($0, p - 1, 1) : ""
        if (pre !~ /[[:alnum:]_]/ && substr($0, p + 8, 1) !~ /[[:alnum:]_]/ && w != "flaitron" && w != "FLAITRON") {
          print FNR ":" $0; hit = 1; break
        }
        off = p + 7
      }
    }
    END { exit hit ? 0 : 1 }' "$f") || rc=$?
  if [ "$rc" -eq 0 ]; then
    printf '%s\n' "$hits" | while IFS= read -r line; do printf 'BRAND CASING  %s:%s\n' "$f" "$line"; done
    bad=1
  elif [ "$rc" -ne 1 ]; then
    printf 'BRAND SCAN ERROR  %s\n' "$f"
    bad=1
  fi
done < <(git grep -lIiz -e flaitron)
[ "$n" -gt 0 ] || { echo "VACUOUS brand_casing  no tracked file naming flaitron examined"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Sidequest orphans (claude/skills/ft-file-task/park-mode.md §Notes "Promotion")
sidequest_orphan() {
# A promoted stub is deleted by the runner that promotes it (CORE-606), but
# three closures skipped that step anyway (CORE-348, CORE-587/588, CORE-714),
# so a stub whose ID has a checked row is the leftover. The ID is the file
# name, per park-mode.md's `.flaitron/sidequest/<ID>.md`. PLAN-ARCHIVE.md is
# read too: a rotated row is still closed.
# - The floor is the closed-ID read, not the stubs, so there is no `n`
#   counter. No stub is a legal state (every parked idea promoted), while an
#   empty read — a reshaped row — would pass every stub. A missing PLAN file
#   is a finding of its own: with only one file read the floor still passes,
#   and the other file's closed rows would go unchecked.
# - A stub whose ID already has a tasknote, active or archived, is the same
#   leftover caught at promotion time (CORE-742.3) instead of when the row
#   flips. The archive folder is the README's per-prefix `<area>`, so the
#   glob takes any folder. A closed row reports as ORPHANED, not both.
bad=
for p in .flaitron/PLAN.md .flaitron/PLAN-ARCHIVE.md; do
  [ -f "$p" ] || { echo "MISSING FILE  $p"; exit 1; }
done
closed=$(sed -nE 's/^[[:space:]]*- \[[xX]\] \*\*([^*]+)\*\*.*/\1/p' .flaitron/PLAN.md .flaitron/PLAN-ARCHIVE.md | sort -u)
[ -n "$closed" ] || { echo "VACUOUS sidequest_orphan  no checked PLAN row read"; exit 1; }
for f in .flaitron/sidequest/*.md; do
  [ -f "$f" ] || continue
  id=$(basename "$f" .md)
  if printf '%s\n' "$closed" | grep -qxF -- "$id"; then
    echo "ORPHANED STUB  $f"; bad=1
    continue
  fi
  for t in ".flaitron/tasknote/$id.md" .flaitron/tasknote/archive/*/"$id".md; do
    [ -f "$t" ] || continue
    echo "PROMOTED STUB  $f  (tasknote $t)"; bad=1
    break
  done
done
[ -z "$bad" ] || exit 1
}

# Empty-section placeholder (SPEC/plan-filing.md §"Empty-section placeholder")
plan_placeholder() {
# CORE-918.3: closures emptied a section and left it blank (CORE-916,
# CORE-917), so each of the five priority sections in the live plan must hold
# a task row (the §"Filing commits" pattern, `[ x]` only) or a `(none)` line,
# never both: filing into a section replaces its `(none)`. A body runs to the
# next `## ` heading. A missing heading is a finding of its own, since a
# renamed one would otherwise drop its section unread.
# PLAN-ARCHIVE.md is not read: its month headings are not priority sections.
# Fenced and HTML-comment lines are read as plan text; the plan holds none.
# `[ \t]`, not a POSIX class, and no {n} interval: older mawk.
[ -f .flaitron/PLAN.md ] || { echo "MISSING FILE  .flaitron/PLAN.md"; exit 1; }
awk '
  function close_section() {
    if (s != "" && !row && !none) { print "EMPTY SECTION  .flaitron/PLAN.md :: ## " s; bad = 1 }
    if (s != "" && row && none) { print "STALE PLACEHOLDER  .flaitron/PLAN.md :: ## " s; bad = 1 }
    s = ""
  }
  /^## / {
    close_section()
    if ($0 ~ /^## (High|Medium|Low|Future Opportunities|Completed)[ \t]*$/) { s = substr($0, 4); sub(/[ \t]+$/, "", s); seen[s] = 1; row = 0; none = 0; n++ }
    next
  }
  s != "" && /^[ \t]*- \[[ x]\] \*\*[A-Z]+-(EPIC-)?[0-9]+(\.[0-9N]+)?\*\*/ { row = 1 }
  s != "" && /^[ \t]*\(none\)[ \t]*$/ { none = 1 }
  END {
    close_section()
    if (!n) { print "VACUOUS plan_placeholder  no priority section read"; exit 1 }
    k = split("High|Medium|Low|Future Opportunities|Completed", want, "|")
    for (i = 1; i <= k; i++) if (!(want[i] in seen)) { print "MISSING SECTION  .flaitron/PLAN.md :: ## " want[i]; bad = 1 }
    exit bad
  }' .flaitron/PLAN.md
}

# Hand-off rows (SPEC.md §"Deferred hand-off filing")
handoff_rows() {
# CORE-866, ported from natabula's scripts/check-handoff-rows.sh (NAT-535).
# The rule has been prose since CORE-529, and NAT-495.9/.11/.12/.15 each
# still closed with a prose-only hand-off that nobody ran. Every hand-off
# block in an archived note must cite a row — [[ID]], [[ID|alias]] or **ID**,
# not the note's own ID or its parent epic — or say on its marker line
# "none / no / nothing deferred", or "(resolved)" / "(completed)". The bare
# words are not enough: "to be completed by the operator" is still open.
# - A block opens on a level-2+ heading naming hand-off as a word ("pre-
#   handoff" and `handoff_rows` do not), or a bold `**Operator hand-off` /
#   `**For the operator` label, optionally as a list item. It ends at a
#   heading of its level or higher; a label block also at `---` or a new
#   bold paragraph (not one opening with a bold row ID: that is a cite); an
#   item block at the next item no deeper than it. Fenced lines and code
#   spans never open a block — flaitron names its `[handoff]` row token.
# - Any row, open or closed, discharges a block: a filed hand-off row closes
#   when the step is done, and its archived note must still pass.
# - Notes archived before CUTOFF are grandfathered (started green, like
#   natabula); a note with no **Archived:** date predates the pre-move gate.
# - One awk over the PLAN files and every note (a fork per note cost ~3.6 s).
#   Its output is captured so an awk failure fails the check instead of
#   reading as zero blocks. The floor is the row-ID read, as in
#   sidequest_orphan: zero notes past the cutoff is legal, zero rows is not.
# - No {n} interval in the awk: older mawk lacks it.
CUTOFF=2026-11-08
for p in .flaitron/PLAN.md .flaitron/PLAN-ARCHIVE.md; do
  [ -f "$p" ] || { echo "MISSING FILE  $p"; exit 1; }
done
[ -d .flaitron/tasknote/archive ] || { echo "MISSING DIR  .flaitron/tasknote/archive"; exit 1; }
out=$(awk -v cutoff="$CUTOFF" '
  function finish() {
    flush()
    if (note != "" && archived != "" && archived >= cutoff) printf "%s", pending
    pending = ""; archived = ""; fence = ""
  }
  function flush(    n, i, a, id, filed) {
    if (!open) return
    open = 0
    if (mnone) return
    n = split(ids, a, " ")
    for (i = 1; i <= n; i++) {
      id = a[i]
      if (id != self && id != parent && (id in rows)) { filed = 1; break }
    }
    if (!filed) pending = pending "UNFILED HANDOFF  " note ":" mline " :: " mtext "\n"
  }
  function add_ids(s,    m) {
    while (match(s, /(\[\[|\*\*)[A-Z][A-Z0-9]*-[A-Z0-9.-]*[A-Z0-9](\]\]|\*\*|\|)/)) {
      m = substr(s, RSTART + 2, RLENGTH - 2)
      sub(/(\]\]|\*\*|\|)$/, "", m)
      ids = ids " " m
      s = substr(s, RSTART + RLENGTH)
    }
  }
  FILENAME ~ /PLAN(-ARCHIVE)?\.md$/ {
    if (match($0, /^[ \t]*- \[[ xX]\] \*\*[A-Z][A-Z0-9]*-[A-Z0-9.-]*\*\*/)) {
      id = substr($0, RSTART, RLENGTH); sub(/^[^*]*\*\*/, "", id); sub(/\*\*$/, "", id)
      rows[id] = 1; nrows++
    }
    next
  }
  FNR == 1 {
    finish()
    note = FILENAME
    self = FILENAME; sub(/.*\//, "", self); sub(/\.md$/, "", self)
    parent = ""
    if (match(self, /^[A-Z][A-Z0-9]*-[0-9]+\./)) {
      parent = substr(self, 1, RLENGTH - 1); sub(/-/, "-EPIC-", parent)
    }
  }
  # `fence` holds the open run. The rules of viz/src/fence.ts, pinned by
  # SPEC/fixtures/fence/cases.json (CORE-922): up to 3 spaces of indent, no
  # backtick in a backtick info string, closed by a run of the same character
  # at least as long with only whitespace after it.
  {
    run = ""
    if (match($0, /^ ? ? ?(```+|~~~+)/)) {
      run = substr($0, RSTART, RLENGTH); sub(/^ +/, "", run)
      info = substr($0, RSTART + RLENGTH)
    }
  }
  fence == "" && run != "" && !(run ~ /^`/ && index(info, "`")) { fence = run; next }
  fence != "" && run != "" && substr(run, 1, 1) == substr(fence, 1, 1) && length(run) >= length(fence) && info ~ /^[ \t\r]*$/ { fence = ""; next }
  fence != "" { next }
  {
    if (match($0, /^\*\*Archived:\*\*[ \t]*[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/))
      archived = substr($0, RLENGTH - 9, 10)
    lower = tolower($0)
    gsub(/`[^`]*`/, "", lower)
    is_heading = match($0, /^#+ /)
    level = is_heading ? RLENGTH - 1 : 0
    is_item = ($0 ~ /^[ \t]*([-*+] |[0-9]+\. )/)
    match($0, /^[ \t]*/); indent = RLENGTH
    marker = 0
    if (is_heading && level >= 2 && lower ~ /(^|[^a-z_-])hand-?offs?([^a-z_-]|$)/) marker = 1
    else if (lower ~ /^[ \t]*([-*+] |[0-9]+\. )?\*\*(operator hand-?offs?|for the operator)/) marker = 1
    if (open) {
      ends = 0
      if (is_heading && (mlevel == 0 || level <= mlevel)) ends = 1
      else if (mlevel == 0 && $0 ~ /^---[ \t]*$/) ends = 1
      else if (mlevel == 0 && $0 ~ /^\*\*/ && $0 !~ /^\*\*[A-Z][A-Z0-9]*-[A-Z0-9.-]*[A-Z0-9]\*\*/) ends = 1
      else if (mitem && is_item && indent <= mindent) ends = 1
      if (ends) flush()
    }
    # A label inside an open heading block belongs to that block.
    if (marker && open && mlevel > 0 && !is_heading) marker = 0
    if (marker) {
      flush()
      open = 1; ids = ""; mline = FNR; mtext = $0; mlevel = level
      mitem = is_item; mindent = indent
      mnone = (lower ~ /(^|[^a-z])(none|no|nothing) deferred/ || lower ~ /\((resolved|completed)\)/) ? 1 : 0
    }
    if (open) add_ids($0)
  }
  END {
    finish()
    if (!nrows) { print "VACUOUS handoff_rows  no PLAN row ID read"; exit 1 }
  }
' .flaitron/PLAN.md .flaitron/PLAN-ARCHIVE.md .flaitron/tasknote/archive/*/*.md) || {
  printf '%s\n' "$out"; echo "AWK FAILED  handoff_rows"; exit 1; }
[ -n "$out" ] || exit 0
printf '%s\n' "$out"
echo "File each step as its own PLAN.md row and cite it, or mark the marker line \"none deferred\"."
exit 1
}

# Installer anchors (CORE-868.2)
installer_anchors() {
# install.sh parses three texts it does not own, and install-test.yml's path
# filter does not watch them, so an edit to one passes CI and breaks the
# next real install. This check runs install.sh's own code on HEAD rather
# than restating it: each function is cut out of install.sh by name and
# eval'd, and the marker literal is read off its grep line. A reshaped
# installer fails here as ANCHOR UNREAD, never as a silent pass.
# - wire_project reads `.flaitron/core/<snippet>` from the cwd, so it runs
#   in a temp dir whose `.flaitron/core` links to this checkout, with its
#   side effects stubbed: link_one prints `LINK` and the roster pair it was
#   handed, and die prints `DIE` and its message, so an empty roster reports
#   install.sh's own words.
bad=
n=0
# A one-line function (`say() { …; }`) ends on its own header line; any
# other ends at the first column-0 `}`, install.sh's shape. A cut that
# leaves the function undefined or unparsable is ANCHOR UNREAD.
for fn in say is_flaitron_tree agent_snippet agent_dir wire_project; do
  body=$(awk -v h="$fn() {" 'index($0, h) == 1 { on = 1; print; if ($0 ~ /}$/) exit; next } on { print } on && /^}$/ { exit }' install.sh)
  { [ -n "$body" ] && eval "$body" 2>/dev/null && declare -F "$fn" >/dev/null; } || { echo "ANCHOR UNREAD  install.sh has no $fn()"; exit 1; }
  [ "$fn" != agent_snippet ] || snip=$body
done
is_flaitron_tree . || { echo "INSTALLER ANCHOR  SPEC.md line 1 fails is_flaitron_tree :: $(head -n 1 SPEC.md)"; bad=1; }
# The agents are those agent_snippet maps (a deleted snippet then fails in
# wire_project's words) plus those with a snippet on disk (an unmapped one
# is a finding of its own).
mapped=$(printf '%s\n' "$snip" | sed -n 's/^ *\([a-z][a-z]*\)) say .*/\1/p')
[ -n "$mapped" ] || { echo "ANCHOR UNREAD  install.sh agent_snippet maps no agent"; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/.flaitron"
ln -s "$PWD" "$tmp/.flaitron/core"
for a in $( { printf '%s\n' "$mapped"; for s in */AGENTS-snippet.md; do [ -f "$s" ] && echo "${s%%/*}"; done; } | sort -u); do
  n=$((n+1))
  s="$a/AGENTS-snippet.md"
  [ "$(agent_snippet "$a")" = "$s" ] || { echo "INSTALLER ANCHOR  $s :: agent_snippet $a names '$(agent_snippet "$a")'"; bad=1; continue; }
  # shellcheck disable=SC2034,SC2329  # the eval'd wire_project reads these
  out=$(
    cd "$tmp" || exit 1
    die() { echo "DIE $*"; exit 1; }
    mkdir() { :; }
    link_one() { echo "LINK $1 $2"; }
    report_dangling() { :; }
    AGENTS=" $a"
    wire_project
  ) || { echo "INSTALLER ANCHOR  $s :: $(printf '%s\n' "$out" | sed -n 's/^DIE //p')"; bad=1; continue; }
  case "$out" in *'LINK '*) ;; *) echo "INSTALLER ANCHOR  $s :: wire_project linked nothing"; bad=1 ;; esac
done
[ "$n" -gt 0 ] || { echo "VACUOUS installer_anchors  no agent snippet examined"; exit 1; }
# Exactly one grep line: two would make `grep -q` pass on either literal.
marker=$(sed -n "s#^ *if ! grep -q '\([^']*\)' \"\$fh/claude/skills/ft-adopt/SKILL.md\".*#\1#p" install.sh)
{ [ -n "$marker" ] && [ "$(printf '%s\n' "$marker" | wc -l)" -eq 1 ]; } || { echo "ANCHOR UNREAD  install.sh has no single ft-adopt marker grep"; exit 1; }
grep -q -- "$marker" claude/skills/ft-adopt/SKILL.md || { echo "INSTALLER ANCHOR  claude/skills/ft-adopt/SKILL.md lacks '$marker'"; bad=1; }
[ -z "$bad" ] || exit 1
}

# Supply-chain posture (CORE-904)
supply_chain() {
# The audit overlay's sacred invariant (5), made structural. install.sh is
# piped into a shell, so a truncated download must define functions and run
# nothing: its top-level commands are plain assignments, then `main "$@"`
# once, as the final command and the file's last line. bash itself lists
# them, so no brace or quoting shape can hide one: install.sh is sourced
# under an extdebug DEBUG trap (-T reaches subshells) that prints each
# command with its line and returns false, which skips it. Nothing in the
# file runs, and a function definition is not a command. A plain
# assignment's value is one bare word or one single-quoted string: `X=1 cmd`,
# `X=$(cmd)` and `X=a; cmd` fail. Each workflow keeps a column-0
# `permissions:` block; any `permissions:` key carrying a value other than
# `{}` or a mapping (`write-all`, `read-all`, a flow map, null) fails, and
# every action is pinned to a 40-hex commit SHA. Text in a block scalar or a
# one-line `run:` value is not read as keys (CORE-907). `.yaml` files and flow-style `{ uses: … }`
# count too. A step that fetches a `releases/download` URL also needs a
# pinned `*_SHA256` and a `sha256sum -c` of its own (CORE-910), and a
# `releases/latest/download` URL or a `gh release download` fails outright:
# a digest cannot pin a moving asset (CORE-911). Grant breadth
# inside a block (the sanctioned report-failure `issues: write`) stays the
# audit's call. The workflow reads are line greps, not a YAML parser or a
# fetch detector (CORE-907): a fetch spelled otherwise passes unseen (gh
# flags ahead of `release`, a `\` continuation, a URL hoisted into a
# variable, `gh release view` then a curl of `browser_download_url`), and the
# fetch patterns also match trailing comments and `name:` text.
bad=
n=0
[ -f install.sh ] || { echo "VACUOUS supply_chain  no install.sh"; exit 1; }
# shellcheck disable=SC2016  # the trap body expands in the inner bash
cmds=$(bash -c 'shopt -s extdebug; set -T; go=; nl="
"; trap '\''if [ -z "$go" ]; then go=1; else printf "%s %s\n" "$LINENO" "${BASH_COMMAND//$nl/ }" >&3; false; fi'\'' DEBUG; . ./install.sh' 3>&1 >/dev/null 2>&1 || true)
out=$(printf '%s\n' "$cmds" | awk '
  $0 == "" { next }
  { k++; ln = $1; c = $0; sub(/^[0-9]+ /, "", c) }
  c == "main \"$@\"" { mains++; at = k; next }
  c ~ /^[A-Za-z_][A-Za-z0-9_]*=([^ \t;&|<>(){}$`"\047\\]+|\047[^\047]*\047)$/ { next }
  { print "INSTALL TOPLEVEL  install.sh:" ln " :: " c }
  END { if (mains != 1 || at != k) print "INSTALL MAIN NOT LAST  install.sh :: want one main \"$@\" as the final command" }
')
[ -z "$out" ] || { printf '%s\n' "$out"; bad=1; }
# A function defined after main is no command, so read the last line too.
# shellcheck disable=SC2016  # a literal $@
[ "$(grep -vE '^[[:space:]]*(#|$)' install.sh | tail -n 1)" = 'main "$@"' ] || { echo "INSTALL LAST LINE  install.sh :: not main \"\$@\""; bad=1; }
for f in .github/workflows/*.yml .github/workflows/*.yaml; do
  [ -f "$f" ] || continue
  n=$((n+1))
  grep -qE '^["'\'']?permissions["'\'']?[[:space:]]*:' "$f" || { echo "NO PERMISSIONS  $f"; bad=1; }
  # Keys may be quoted or spaced (`"uses":`, `uses :`). A block scalar's body
  # (lines indented past a `key: |` or `key: >` line's key, the indicator
  # right after the key's colon, so a comment ending `: |` opens nothing) is
  # text, not keys, and so is a plain one-line `run:` value; neither is read
  # for `uses:` or `permissions:`. An empty `permissions:` is null (BROAD)
  # unless a more-indented `key:` line follows; any other more-indented line
  # is a scalar there (BROAD). Only the first `uses:` value on a line
  # counts, so a pinned-looking one in a trailing comment cannot cover a
  # mutable ref ahead of it. BROAD findings print ahead of UNPINNED ones.
  hits=$(awk -v f="$f" '
    BEGIN { blk = -1 }
    { sub(/\r$/, "") }
    /^[ \t]*$/ { next }
    { match($0, /^ */); ind = RLENGTH; l = $0; sub(/^[ \t]*/, "", l) }
    blk >= 0 && ind > blk { next }
    { blk = -1 }
    /^[ \t]*#/ { next }
    pend { pend = 0; if (ind <= pind) br = br pnull; else if (l !~ /^["\047]?[A-Za-z0-9_-]+["\047]?[ \t]*:([ \t]|$)/) br = br "BROAD PERMISSIONS  " f ":" NR " :: " l "\n" }
    /^[ \t]*(-[ \t]+)?["\047]?[A-Za-z0-9_.\/-]+["\047]?[ \t]*:[ \t]+([!&][^ \t]*[ \t]+)*[|>][-+0-9]*[ \t]*(#.*)?$/ { blk = match($0, /^ *- +/) ? RLENGTH : ind }
    match($0, /^[ \t]*(-[ \t]+)?["\047]?permissions["\047]?[ \t]*:/) {
      v = substr($0, RLENGTH + 1); sub(/^[ \t]*/, "", v); sub(/^#.*$/, "", v); sub(/[ \t]+#.*$/, "", v); sub(/[ \t]+$/, "", v)
      if (v == "") { pend = 1; pind = match($0, /^ *- +/) ? RLENGTH : ind; pnull = "BROAD PERMISSIONS  " f ":" NR " :: " l " (null)\n" } else if (v != "{}") br = br "BROAD PERMISSIONS  " f ":" NR " :: " l "\n"
    }
    /^[ \t]*(-[ \t]+)?["\047]?run["\047]?[ \t]*:[ \t]*[^{[ \t]/ { next }
    match($0, /(^|[^A-Za-z0-9_-])["\047]?uses["\047]?[ \t]*:/) {
      v = substr($0, RSTART + RLENGTH); sub(/^[ \t]*/, "", v); sub(/[ \t,}].*$/, "", v); if (v ~ /^["\047].*["\047]$/) v = substr(v, 2, length(v) - 2)
      if (v !~ /^[^@]+@[0-9a-f]+$/ || length(v) - index(v, "@") != 40) un = un "UNPINNED ACTION  " f ":" NR " :: " l "\n"
    }
    END { if (pend) br = br pnull; printf "%s%s", br, un }' "$f")
  [ -z "$hits" ] || { printf '%s\n' "$hits"; bad=1; }
  # A hand-fetched release binary (CORE-910) is held to its own step: the
  # step needs a literal 64-hex `*_SHA256:` key and a non-comment
  # `sha256sum -c`. A step is a `- ` item at the first item's indent under
  # `steps:`, numbered across the whole file so one job's pin never covers
  # another's; a fetch outside any step is step 0 and fails closed. No `{64}`
  # interval, which mawk may lack. Comment lines count for nothing. A
  # `latest/download` URL and a `gh release download` (which with no tag
  # fetches the latest release) need no step bookkeeping: each fails on its
  # own line, pinned or not.
  fetches=$(awk -v f="$f" '
    /^[ \t]*#/ || /^[ \t]*$/ { next }
    { match($0, /^ */); ind = RLENGTH; if (steps && (ind < sind || (ind == sind && $0 !~ /^ *- /))) { steps = 0; step = 0 } }
    /^[ \t]*steps:[ \t]*(#.*)?$/ { steps = 1; sind = ind; ci = -1; step = 0; next }
    steps && /^ *- / { if (ci < 0) ci = ind; if (ind == ci) step = ++sid }
    /releases\/download/ { nf++; fl[nf] = NR; fs[nf] = step; ft[nf] = $0 }
    /releases\/latest\/download/ { l = $0; sub(/^[ \t]*/, "", l); print "LATEST RELEASE FETCH  " f ":" NR " :: " l }
    /gh[ \t]+release[ \t]+download/ { l = $0; sub(/^[ \t]*/, "", l); print "GH RELEASE FETCH  " f ":" NR " :: " l }
    /^[ \t]*[A-Z][A-Z0-9_]*_SHA256:/ {
      v = $0; sub(/^[^:]*:[ \t]*/, "", v); sub(/[ \t]+#.*$/, "", v); sub(/[ \t]+$/, "", v)
      if (v ~ /^["\047].*["\047]$/) v = substr(v, 2, length(v) - 2)
      if (length(v) == 64 && v ~ /^[0-9a-f]+$/) pin[step] = 1
    }
    /sha256sum[ \t]+(-c|--check)/ { ver[step] = 1 }
    END {
      for (i = 1; i <= nf; i++) {
        l = ft[i]; sub(/^[ \t]*/, "", l)
        if (!fs[i] || !pin[fs[i]]) print "NO SHA256 PIN  " f ":" fl[i] " :: " l
        if (!fs[i] || !ver[fs[i]]) print "NO SHA256 VERIFY  " f ":" fl[i] " :: " l
      }
    }' "$f")
  [ -z "$fetches" ] || { printf '%s\n' "$fetches"; bad=1; }
done
[ "$n" -gt 0 ] || { echo "VACUOUS supply_chain  no workflow examined"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Skill frontmatter YAML (docs/MIGRATION.md §1.2.1 "Forked skill frontmatter must be valid YAML")
skill_frontmatter_yaml() {
# A strict YAML parser (Cursor's, when CORE-744 found it) drops a skill's
# description when its frontmatter fails to parse, and Claude Code does not,
# so nothing local shows it; five blocks shipped
# broken while the snippet called the defect repaired, and ft-epic-discovery's (now ft-open-epic)
# `argument-hint: [--deep]` parsed but loaded as a list (CORE-744). A line
# check, not a parser — this file is zero-dependency — and sound only
# because every line of a checked block must be one `key: value`; any other
# shape (block scalar, continuation, flow collection) is a finding.
# - A plain value may not hold `: ` (opens a nested mapping), ` #` (starts a
#   comment, silently truncating) — either with a tab for the space — or a
#   trailing `:`, or open on an indicator (`- ` and `? ` included).
#   `[` is the one that shipped: `argument-hint: [TASK-ID] [--park …]` reads
#   as a flow sequence and dies at the text after its `]`.
# - Quote with single quotes, not double: Pairs B, J and M strip `"…"`
#   before extracting flags, so a double-quoted description reads as none.
#   Inside single quotes an apostrophe is written twice (`domain''s`). A
#   double-quoted value is held to no inner `"` and no `\` at all, stricter
#   than YAML's escapes, so the line check stays sound.
bad=
n=0
re='^([a-z][a-z0-9_-]*): (.+)$'
for f in claude/skills/*/SKILL.md codex/skills/*/SKILL.md .flaitron/audit-overlay/SKILL.md; do
  [ -f "$f" ] || continue
  while IFS= read -r line; do
    n=$((n+1))
    if ! [[ "$line" =~ $re ]]; then echo "BAD FRONTMATTER  $f :: $line"; bad=1; continue; fi
    v=${BASH_REMATCH[2]}
    case "$v" in
      \'*)
        t=${v#\'}; t=${t%\'}; t=${t//\'\'/}
        case "$v" in ?*\') ;; *) t=\' ;; esac
        case "$t" in *\'*) echo "BAD FRONTMATTER  $f :: $line"; bad=1 ;; esac ;;
      \"*)
        t=${v#\"}; t=${t%\"}
        case "$v" in ?*\") ;; *) t=\" ;; esac
        case "$t" in *\"*|*\\*) echo "BAD FRONTMATTER  $f :: $line"; bad=1 ;; esac ;;
      [][{}\&*!\|\>%@\`#]*|'- '*|'? '*|-|\?|*': '*|*$':\t'*|*' #'*|*$'\t#'*|*:)
        echo "BAD FRONTMATTER  $f :: $line"; bad=1 ;;
    esac
  done < <(awk 'NR==1 { if ($0 != "---") exit; next } /^---$/ { exit } { print }' "$f")
done
[ "$n" -gt 0 ] || { echo "VACUOUS skill_frontmatter_yaml  no frontmatter line examined"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Helper — the flags a SKILL.md's description: line documents (Pairs B, J, M)
_description_flags() {
# Prints them sorted and unique, one per line. The sed that strips
# double-quoted segments is load-bearing, not incidental: descriptions
# carry args="CORE-004 --debug --fast"-style illustrations, and counting
# those inflates the Claude set with flags the description never
# *documents* — dropping the strip takes Pair B from three real findings
# to six, half of them noise (CORE-420.5 measured both). This is the one
# copy of what counts as a documented flag; B, J and M all call it.
grep -m1 '^description:' "$1" | sed -E 's/"[^"]*"//g' | grep -oE '\-\-[a-z][a-z-]+' | sort -u
}

# Pair B — Claude skill flags ↔ Codex wrapper descriptions
pair_b() {
# Both sides go through _description_flags, quote-strip included.
# Two empty flag sets compare equal, so only a pair with a flag on either
# side counts toward the floor.
bad=
n=0
for d in claude/skills/ft-*/SKILL.md; do
  s=$(basename "$(dirname "$d")"); c="codex/skills/$s/SKILL.md"; [ -f "$c" ] || continue
  cf=$(_description_flags "$d" | tr '\n' ' ')
  xf=$(_description_flags "$c" | tr '\n' ' ')
  [ -z "$cf$xf" ] || n=$((n+1))
  [ "$cf" = "$xf" ] || { echo "MISMATCH $s | claude:[$cf] codex:[$xf]"; bad=1; }
done
[ "$n" -gt 0 ] || { echo "VACUOUS pair_b  no Codex-paired flag set compared"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Pair C — template back-link depth
pair_c() {
# grep on a missing templates/ exits 2, which `if` reads as clean.
n=$(find templates -type f | wc -l)
[ "$n" -gt 0 ] || { echo "VACUOUS pair_c  no template file examined"; exit 1; }
if grep -rn '](\.\./\.\./PLAN\.md)' templates/; then
  echo "template back-link is one level too deep; skills write templates one level under .flaitron/"
  exit 1
fi
}

# Pair H — validation roster ↔ ci.yml (AGENTS.md §"Validation")
pair_h() {
# AGENTS §Validation fences vs the validate job's `- run:` steps, minus
# the install step, byte-for-byte and in order. The presence half that
# grepped the prose sites (CONVENTIONS, the tasknote README, /ft-release
# Step 6) went when CORE-734.7 made them point at AGENTS.md instead of
# restating the roster; ci.yml is the one copy a reader cannot replace
# with a pointer, because a runner executes it.
ssot=$(awk '/^## Validation$/,/^## Dev Server$/' AGENTS.md | grep -E '^(npm --prefix viz |node --)' || true)
ci=$(grep -E '^      - run: ' .github/workflows/ci.yml | sed 's/^      - run: //' | grep -vx 'npm --prefix viz ci' || true)
# Two empty extractions diff clean, so a renamed heading or reshaped
# fence would pass with nothing bound; an empty side is a finding. The
# `|| true`s keep `bash -e` from exiting on the empty grep before the
# finding can say which side it is.
[ -n "$ssot" ] || { echo "NO VALIDATION ROSTER  AGENTS.md"; exit 1; }
[ -n "$ci" ] || { echo "NO VALIDATE RUN STEPS  .github/workflows/ci.yml"; exit 1; }
diff -u <(printf '%s\n' "$ssot") <(printf '%s\n' "$ci") || exit 1
}

# Pair J — skill argument-hint ↔ documented flags
pair_j() {
# Both halves derive from the SKILL.md itself — one file per skill, no
# cross-file join and no listed roster, so a skill added or a flag landed
# later is covered the day it lands. It read the claude/commands/ stubs
# until CORE-769.2 retired them and moved each argument-hint: here. Four
# properties are deliberate:
# - The flag source is file-local and structural, which is what makes
#   cross-references invisible. A flag counts only from the skill's own
#   description: line, or from a backticked span that invokes the skill's
#   *own* slug. See-also sentences never reach description:, and every
#   cross-reference in a body carries either a foreign slug inside the
#   span (/ft-file-task in ft-open-epic's `/ft-file-task [ID] --starter`)
#   or no slug at all (`--fast` in ft-close-epic's "No `--fast`" clause). The span
#   rule excludes both shapes, so no phrase blocklist is needed or
#   wanted; that version breaks the first time someone rewords a
#   sentence.
# - ${s} braces and the trailing [^a-z-] are both load-bearing. zsh
#   parses a bare $s[ as an array subscript and dies with `bad math
#   expression`; grep then receives an empty pattern, matches every span,
#   and the check quietly reports cross-references as drift instead of
#   failing loudly. The character class stops /ft-audit from swallowing
#   /ft-audit-repo — every span ends in a backtick, so a slug at the end
#   of one still has a character to match.
# - The description: half is _description_flags, Pair B's helper — same
#   quote-strip, same load-bearing reason CORE-420.5 measured. The span
#   half is not quote-stripped and stays local.
# - It is one-directional (prose → hint), on purpose. A hint may
#   legitimately name more than the prose documents: short aliases
#   (-f / -d / -p), which the --[a-z] extraction never sees, and
#   ft-file-task's --low/--med/--fut/--high, which are --park's
#   arguments (park-mode.md §"Step P2" owns them). Checking the reverse
#   would report every one of those as drift. The same asymmetry costs a
#   little coverage — ft-close-epic names --unattended only inside a
#   negation clause, derives an empty set and passes vacuously — which is
#   the `continue` idiom: a skill documenting no flag is skipped, not
#   failed. The floor counts flags checked across every skill, so the
#   skip stays legal while all skills skipping does not.
bad=
n=0
for f in claude/skills/ft-*/SKILL.md; do
  s=$(basename "$(dirname "$f")")
  # shellcheck disable=SC2016  # backticks are literal regex text
  own=$( { _description_flags "$f"
           grep -o '`[^`]*`' "$f" | grep -E -- "/${s}[^a-z-]" \
             | grep -oE -e '--[a-z][a-z-]+' ; } \
         | sort -u | tr '\n' ' ')
  [ -z "$own" ] && continue
  hint=$(grep -m1 '^argument-hint:' "$f") \
    || { echo "MISSING HINT $s :: $own"; bad=1; n=$((n+1)); continue; }
  for fl in $(printf '%s' "$own"); do
    n=$((n+1))
    case "$hint" in *"$fl"*) ;; *) echo "MISSING HINT FLAG $s $fl"; bad=1 ;; esac
  done
done
[ "$n" -gt 0 ] || { echo "VACUOUS pair_j  no documented flag checked"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Pair M — skill description ↔ its argument-hint
pair_m() {
# The SKILL.md argument-hint: is the ground truth, and Pair J is what makes
# it trustworthy — J holds each hint to the flags its own skill documents,
# so the hint cannot quietly fall behind. Both halves sit in the one
# SKILL.md (the hint moved there from the claude/commands/ stub at
# CORE-769.2), with no cross-file join. Five properties are deliberate:
# - The flag extraction is _description_flags, shared with B and J — same
#   quote-strip, same load-bearing reason CORE-420.5 measured. What counts
#   as a *documented* flag changes there, for all three at once.
# - It runs opposite to Pair J, and the two compose into a chain. J is
#   prose → hint; M is hint → description:. Together they carry a flag
#   from the skill's own invocation spans all the way to the dispatch surface, and
#   Pair B then carries it across to Codex — which is why M covers only
#   the Claude half and needs no Codex twin.
# - The park-priority exemption names --park's four arguments, and is not
#   a blocklist. ft-file-task's hint carries --low/--med/--fut/--high;
#   its description: documents the --park mode they modify and would bloat
#   past readability listing all four. They are arguments, not skill
#   modes: park-mode.md §"Step P2" owns the mapping and
#   SPEC/tasknote-selection.md states it (CORE-734.5 retired Pair F, which
#   mirrored them elsewhere). The case names exactly that set; do not grow
#   it into a general skip list for whatever fires next.
# - Short aliases are invisible by construction. The --[a-z] extraction
#   never sees -f / -d / -p, so a hint's [--fast | -f] contributes only
#   --fast, exactly as in B and J. No description is ever asked to spell
#   an alias.
# - It is silent on a flag named in a description: but in no hint. That is
#   J's MISSING HINT FLAG one layer down when the skill's prose documents
#   it, and otherwise a mismatch no pair claims. Anyone closing that gap
#   should mint a new pair rather than make M bidirectional, which would
#   report every deliberate asymmetry above as drift.
bad=
n=0
for d in claude/skills/ft-*/SKILL.md; do
  s=$(basename "$(dirname "$d")")
  df=" $(_description_flags "$d" | tr '\n' ' ')"
  while IFS= read -r fl; do
    case "$fl" in --low|--med|--fut|--high) continue ;; esac
    n=$((n+1))
    case "$df" in *" $fl "*) ;; *) echo "UNDOCUMENTED FLAG $s $fl"; bad=1 ;; esac
  done < <(grep -m1 '^argument-hint:' "$d" | grep -oE '\-\-[a-z][a-z-]+' | sort -u)
done
[ "$n" -gt 0 ] || { echo "VACUOUS pair_m  no argument-hint flag checked"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Pair N — "[unattended]" candidacy mirrors ↔ SPEC/unattended-candidacy.md
pair_n() {
# Trigger is naming the module, not an allowlist of filers — a skill that
# starts Reading SPEC/unattended-candidacy.md is bound the day it does.
# claude/skills/ft-release/ is excluded because this pair's catalogue
# entry lives there; it is not a filer.
# Vacuous at birth, on purpose: at the module's own landing (CORE-577.2)
# no filer named it yet, so the loop iterated nothing and the step passed
# empty. Filers have named it since, and the CORE-739.2 floor now fails
# that state: no filer left means the trigger grep went dry.
# Whether the label still resolves is Pair Q's half: N checked its own
# labels against a heading in the module until CORE-622.3 generalised
# that resolution to every path-bearing citation. N keeps the two
# presence halves Q cannot know about — that a filer emits the literal,
# and that its citation is *labeled* as a mirror.
bad=
n=0
while IFS= read -r f; do
  n=$((n+1))
  grep -q 'unattended-candidates:' "$f" || { echo "NO CANDIDATES LITERAL  $f"; bad=1; }
  # shellcheck disable=SC2016  # backticks are literal regex text
  grep -qE 'mirror of `SPEC/unattended-candidacy\.md` §"[^"]+"' "$f" || { echo "NO LABELED MIRROR  $f"; bad=1; }
done < <(grep -rl 'SPEC/unattended-candidacy\.md' claude/skills --include='*.md' | grep -v '^claude/skills/ft-release/')
[ "$n" -gt 0 ] || { echo "VACUOUS pair_n  no filer naming SPEC/unattended-candidacy.md"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Pair O — filing runners ↔ SPEC §"Filing commits"
pair_o() {
# Trigger is the `auto-commit = ` literal, not an allowlist of runners — a
# skill that starts setting the flag is bound the day it does.
# claude/skills/ft-release/ is excluded because this pair's catalogue
# entry lives there; it is not a filer.
# - The --quiet exclusion is what separates the two reads. The pre-check
#   runs `git diff --cached --quiet` to learn whether the index is empty;
#   the post-stage verification runs `git diff --cached` to *read* it.
#   Both share a prefix, so a presence grep would pass on the pre-check
#   alone — precisely the state /ft-refactor was in between CORE-591 and
#   CORE-593. grep -qv on the second stage asks for at least one line
#   that is not the probe.
# - Three citation shapes count, on purpose. Runners write the citation
#   as `SPEC/x.md` §"…" (backticked), SPEC/x.md §"…" (bare), or
#   ](../../../SPEC/x.md) §"…" (a markdown link). The [`)]? class absorbs
#   the closing backtick or paren; the same three shapes are what Pair Q
#   extracts, so a citation that passes here is one Q resolves. A fourth
#   shape needs a class edit in both, not a new pair.
# - STALE CITATION retired into Pair Q at CORE-622.3: this block used to
#   open each named module and anchor `^## Filing commits`; Q resolves the
#   same citation against a heading-or-bold-lead prefix instead.
bad=
n=0
while IFS= read -r f; do
  n=$((n+1))
  grep -e 'git diff --cached' "$f" | grep -qv -e '--quiet' || { echo "NO POST-STAGE DIFF  $f"; bad=1; }
  grep -qE 'SPEC/[A-Za-z0-9_.-]+\.md[`)]? §"Filing commits"' "$f" || { echo "NO RESOLVING CITATION  $f"; bad=1; }
done < <(grep -rl 'auto-commit = ' claude/skills --include='*.md' | grep -v '^claude/skills/ft-release/')
[ "$n" -gt 0 ] || { echo "VACUOUS pair_o  no runner setting auto-commit"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Pair P — archived-tasknote integrity (docs/CONVENTIONS.md §"Archived-tasknote integrity floor")
pair_p() {
# Archived tasknotes are historical records (SPEC.md §"Write-once
# policy"), so the check applies from a date floor forward and never asks
# for a backfill: a note whose **Archived:** stamp is before the floor —
# or has no parseable YYYY-MM-DD stamp at all — is exempt.
# - The floor is a constant. It marks the day the check started existing;
#   moving it either way is a backfill or an amnesty. docs/CONVENTIONS.md
#   §"Archived-tasknote integrity floor" is the documented source.
# - Token match, not em-dash match. The archive writes the annotation nine
#   ways (`N/A —`, `N/A,`, `not-met`, `not met**:`, `not met).`); the
#   check accepts N/A or not met / not-met, case-insensitive, anywhere on
#   the box's line. A punctuation variant is a style miss, not a closure
#   miss, and reddening CI over it would teach operators to edit archived
#   notes.
# - Unparseable stamp → exempt, and that is a known gap. Two legacy notes
#   (CORE-410.3, CORE-577.6) hold the template's YYYY-MM-DD placeholder.
#   A closure that leaves the placeholder unfilled is therefore invisible
#   here — a stamp miss, owned by CORE-610.4's stamp-fill gate on the
#   closure surfaces. Do not "fix" it by treating an unstamped note as
#   post-floor: that retroactively binds the two legacy files.
# - Only ## ✅ Acceptance is read. ## 🧩 Subtasks is exempt by contract
#   (SPEC.md §"Acceptance tick-through"); the window closes at the next
#   ## heading, so Subtasks boxes never enter it.
# - One awk pass over the whole archive (CORE-869.2), not up to five
#   processes per note. The **Archived:** stamp sits at a note's foot, so
#   each note's findings are buffered and printed when the next note starts
#   (and at END), keeping the loop's order: status first, then boxes. ISO
#   dates compare as strings. The stamp regex spells out its repeats
#   because mawk (CI's awk) may lack {n}. LC_ALL=C keeps tolower and the ✅
#   match bytewise, as the grep pipeline it replaced was.
# - The counter lives in awk; the shell floor below only covers an empty
#   glob. awk dies on a file it cannot open, so an unreadable note is
#   skipped here, as the loop's grep … || true skipped it.
files=()
for f in .flaitron/tasknote/archive/*/*.md; do [ -f "$f" ] && [ -r "$f" ] && files+=("$f"); done
[ "${#files[@]}" -gt 0 ] || { echo "VACUOUS pair_p  no post-floor archived note examined"; exit 1; }
LC_ALL=C awk -v floor=2026-09-20 '
  function flush() {
    if (f == "" || d == "" || d < floor) return
    n++
    if (!done) { print "STATUS NOT COMPLETED  " f; bad = 1 }
    if (boxes != "") { printf "%s", boxes; bad = 1 }
  }
  FILENAME != f { flush(); f = FILENAME; d = ""; done = 0; a = 0; boxes = "" }
  d == "" && match($0, /^\*\*Archived:\*\* +[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/) { d = substr($0, RSTART + RLENGTH - 10, 10) }
  $0 == "status: completed" { done = 1 }
  /^## ✅ Acceptance/ { a = 1; next }
  a && /^## / { a = 0 }
  a && /^ *- \[ \]/ && tolower($0) !~ /n\/a|not[ -]met/ { boxes = boxes "UNANNOTATED BOX  " f "  " $0 "\n" }
  END {
    flush()
    if (!n) { print "VACUOUS pair_p  no post-floor archived note examined"; exit 1 }
    exit bad
  }' "${files[@]}"
}

# Pair Q — section citations resolve (heading or bold-lead)
pair_q() {
# Scope is every tracked .md except the two write-once archives, which
# quote their own drift history by design. A citation is skipped when its
# path or section carries a placeholder (<…>, …) or a regex escape (\),
# or when its path is absolute or ~-rooted — an out-of-repo pointer (the
# brand/ kit cites the operator's private layer) that no checkout can
# resolve, so it is neither a miss nor a match; the '~/' pattern is
# quoted because bash tilde-expands an unquoted case pattern. A
# .flaitron/core/ prefix is the adopter view of this repo and is
# stripped; a pre-rename .flowtron/ path (v5-era history kept as
# written — closed PLAN rows, UPGRADING's v4 recipe) resolves at its
# v6 location, so it gets the same treatment; the four skill-local path variables (<SPEC_DIR>, <SKILL_DIR>,
# <FT>, <tasknote dir>) resolve to what every Step 0 sets them to, so a
# skill→module citation is read, not skipped. A path is tried
# repo-root-relative, then relative to the citing file.
# - Prefix match, heading-level-blind, and substring-of-line. `# <Title>`
#   is a substring of `## <Title>` and `### <Title>` alike, and
#   `**<Title>` matches a bold-lead wherever it opens; both are prefixes,
#   so §"Three postures" still resolves after the heading grows a suffix,
#   while §"Phase 4: Closure" does *not* resolve against
#   `## 🚀 Phase 4: Closure` — cite the emoji. A `# <Title>` inside a
#   fence satisfies the match; that fails open, not closed, and is
#   accepted for the same reason Pair N accepted it.
# - || true on each extraction pipeline is load-bearing. Under
#   `bash -eo pipefail` a grep -oE with no match ends the brace group, and
#   the shapes after it are silently dropped for that file — a fail-open
#   this shell (bash -e, no pipefail) would not show. Same family as
#   Pair P's || true note.
# - | is the field separator because no title carries one. The live set
#   has none; a title that ever does needs a different separator here,
#   not a quoting fix.
# - Wrapped titles are joined first (CORE-749). Extraction is line-local, so
#   a `§"Title` whose closing quote sits on the next line matched no shape
#   and was never checked. The awk pass takes a line ending in an unclosed
#   `§"` and appends the next line, or the one after it, up to its first
#   `"` — leading whitespace and `>` blockquote markers stripped, one space
#   between. What follows that quote stays a line of its own, so a citation
#   after it is still read, once. No quote within two lines → the line
#   stands as written. The first `"` closes the fold whatever it belongs to,
#   so a stray `§"` at line end can pair with an unrelated quote and report
#   a false STALE SECTION — loud, and cured by the placeholder shape. Only
#   the title wraps: a path split from its `§` across lines is unchecked.
bad=
n=0
while IFS= read -r f; do
  joined=$(awk '{ L[NR] = $0 }
    END {
      for (i = 1; i <= NR; i++) {
        s = L[i]
        if (s ~ /§"[^"]*$/) {
          t = s
          for (m = 1; m <= 2 && i + m <= NR; m++) {
            nx = L[i + m]; sub(/^[ \t>]+/, "", nx)
            q = index(nx, "\"")
            if (q) {
              s = t " " substr(nx, 1, q); L[i + m] = substr(nx, q + 1)
              i += m - 1; break
            }
            t = t " " nx
          }
        }
        print s
      }
    }' "$f")
  # shellcheck disable=SC2016  # backticks are literal regex text
  while IFS='|' read -r path sec; do
    # shellcheck disable=SC1003,SC2088  # a literal backslash; a literal ~/ prefix, skipped unresolved
    case "$path$sec" in ''|*'<'*|*'…'*|*'\'*|/*|'~/'*) continue ;; esac
    n=$((n+1))
    path=${path#.flowtron/core/}; path=${path#.flaitron/core/}
    case "$path" in .flowtron/*) path=.flaitron/${path#.flowtron/} ;; esac
    case "$path" in
      ./*|../*) t="$(dirname "$f")/$path" ;;
      *) t="$path"; [ -f "$t" ] || t="$(dirname "$f")/$path" ;;
    esac
    [ -f "$t" ] || { printf 'MISSING FILE  %s — %s §"%s"\n' "$f" "$path" "$sec"; bad=1; continue; }
    grep -qF -e "# $sec" -e "**$sec" "$t" || { printf 'STALE SECTION  %s — %s §"%s"\n' "$f" "$path" "$sec"; bad=1; }
  done < <({ printf '%s\n' "$joined" | grep -oE '`[^`]+\.md` §"[^"]+"' | sed -E 's/^`([^`]+)` §"(.*)"$/\1|\2/' || true
             printf '%s\n' "$joined" | grep -oE '\]\([^)]+\.md\) §"[^"]+"' | sed -E 's/^\]\(([^)]+)\) §"(.*)"$/\1|\2/' || true
             printf '%s\n' "$joined" | grep -oE '(^|[^`(/A-Za-z0-9_.<>-])[A-Za-z0-9_./-]+\.md §"[^"]+"' | sed -E 's/^[^A-Za-z0-9_.]*([^ ]+) §"(.*)"$/\1|\2/' || true
           } | sed -E 's#^<SPEC_DIR>/#SPEC/#; s#^<SKILL_DIR>/#./#; s#^<FT>/##; s#^<tasknote dir>/#.flaitron/tasknote/#')
done < <(git ls-files '*.md' | grep -v -e '^\.flaitron/tasknote/archive/' -e '^\.flaitron/PLAN-ARCHIVE\.md$')
# Outside a git checkout `git ls-files` lists nothing.
[ "$n" -gt 0 ] || { echo "VACUOUS pair_q  no section citation examined"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Pair R — PLAN stub rows are checked and carry a shortname pipe
pair_r() {
# SPEC/plan-filing.md §"`## Completed` archive convention": the
# Phase 4 stub rewrite requires `| shortname` — "so visualizers have
# a row title" — and copies the trailing bracket-token run verbatim
# from the original row, never reconstructing it from `[model]`
# alone. CORE-632.2's unattended close did neither: it wrote
# `- [x] **CORE-632.2** Completed 2026-09-20.`, dropping both
# `[light]🔧 [unattended]` and `| readme-logo-webp`, and nothing
# caught it (CORE-635). This is presence, not the full task-line
# grammar (SPEC/plan-parser.md's fixtures own that — see FX-462 in
# SPEC/fixtures/plan/exclusions.md): a checked, bold-ID row whose
# line ends in the stub's `Completed YYYY-MM-DD.` tail must carry a
# `| ` pipe somewhere before it. The inline-audit-fix exception
# (§"Exception — inline audit fixes") ends in "fixed inline."
# instead, so it never matches the tail and needs no carve-out.
# CORE-873: the same tail on a row still `- [ ]` is the opposite
# half-write. CORE-869.3's closure left `- [ ] **CORE-869.3** … Completed
# 2026-11-06.`, every gate passed, and only a hand read caught it. A
# stub tail is only ever written by closure, so an open box beside it is
# drift. Examined rows are the checked ones (the floor below); the
# unchecked pass only reports.
bad=
n=0
for f in .flaitron/PLAN.md .flaitron/PLAN-ARCHIVE.md; do
  [ -f "$f" ] || continue
  while IFS= read -r line; do
    n=$((n+1))
    case "$line" in *' | '*) continue ;; esac
    echo "NO SHORTNAME  $f :: $line"
    bad=1
  done < <(grep -E '^[[:space:]]*- \[[xX]\] \*\*[^*]+\*\*.*Completed [0-9]{4}-[0-9]{2}-[0-9]{2}\.$' "$f")
  while IFS= read -r line; do
    echo "UNCHECKED STUB  $f :: $line"
    bad=1
  done < <(grep -E '^[[:space:]]*- \[ \] \*\*[^*]+\*\*.*Completed [0-9]{4}-[0-9]{2}-[0-9]{2}\.$' "$f")
done
[ "$n" -gt 0 ] || { echo "VACUOUS pair_r  no checked stub row examined"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Pair S — AGENTS.md ↔ claude/AGENTS-snippet.md KEEP IN SYNC trio
pair_s() {
# CORE-826. Three comparisons, and only these three. The self-host
# guide hard-wraps; the adopter paste block is one line per bullet and
# prefixes contract paths with `.flaitron/core/`. Collapse whitespace,
# strip that prefix, then the `/ft-task` flags bullet and the sentence
# that begins "Do not skip phases once" must be byte-equal. Peer slugs
# — the self-host bullet containing `peer skills:`, and on the adopter
# side the `Start a task with` bullet plus the `Peer skills:` bullet —
# must be the same set once the checkout-specific version-bump skill is
# dropped (`ft-release` vs `ft-update`). Both slug reads keep wrapped
# continuation lines, so a hard-wrap cannot drop a slug. The `[model]`
# bullet stays a comment guard only: CORE-516 kept it the same concept,
# not the same bytes. The flags bullet's HTML comment follows inside the
# list item, so the read stops at `<!--` and never compares the guard text.
bad=
[ -f AGENTS.md ] && [ -f claude/AGENTS-snippet.md ] || { echo "VACUOUS pair_s  source file missing"; exit 1; }

  # Indented so the column-0 dispatcher does not treat these as checks.
  flags_of() {
    awk '
      BEGIN {on=0}
      {
        if (on) {
          if ($0 ~ /^[[:space:]]*<!--/) exit
          if ($0 ~ /^- /) exit
          print
        } else if ($0 ~ /^- `\/ft-task` flags:/) {
          on=1
          print
        }
      }
    ' "$1" | tr '\n' ' ' | sed -E 's/[[:space:]]+/ /g; s/^ //; s/ $//; s#\.flaitron/core/##g'
  }

  skip_of() {
    { tr '\n' ' ' < "$1"; printf '\n'; } | sed -nE 's/[[:space:]]+/ /g; s#\.flaitron/core/##g; s/.*(Do not skip phases once.*not to\)"\.).*/\1/p'
  }

  slugs_of() {
    # $2 is the version-bump slug this side is allowed to name alone.
    # A new bullet or an HTML comment ends the span; a start line opens
    # another, so wrapped continuations stay and later bullets still match.
    if [ "$2" = ft-release ]; then
      awk '
        BEGIN {on=0}
        {
          if (on) {
            if ($0 ~ /^[[:space:]]*<!--/) { on=0; next }
            if ($0 ~ /^- /) on=0
          }
          if (!on && $0 ~ /peer skills:/) on=1
          if (on) print
        }
      ' "$1"
    else
      awk '
        BEGIN {on=0}
        {
          if (on) {
            if ($0 ~ /^[[:space:]]*<!--/) { on=0; next }
            if ($0 ~ /^- /) on=0
          }
          if (!on && ($0 ~ /^- Start a task with / || $0 ~ /^- Peer skills:/)) on=1
          if (on) print
        }
      ' "$1"
    fi | grep -oE '/ft-[a-z0-9-]+' || true
  }

flags_a=$(flags_of AGENTS.md)
flags_s=$(flags_of claude/AGENTS-snippet.md)
if [ -z "$flags_a" ] || [ -z "$flags_s" ]; then
  [ -n "$flags_a" ] || echo "NO FLAGS LINE  AGENTS.md"
  [ -n "$flags_s" ] || echo "NO FLAGS LINE  claude/AGENTS-snippet.md"
  bad=1
elif [ "$flags_a" != "$flags_s" ]; then
  echo "FLAGS DRIFT"
  diff -u <(printf '%s\n' "$flags_a") <(printf '%s\n' "$flags_s") || true
  bad=1
fi

skip_a=$(skip_of AGENTS.md)
skip_s=$(skip_of claude/AGENTS-snippet.md)
if [ -z "$skip_a" ] || [ -z "$skip_s" ]; then
  [ -n "$skip_a" ] || echo "NO SKIP SENTENCE  AGENTS.md"
  [ -n "$skip_s" ] || echo "NO SKIP SENTENCE  claude/AGENTS-snippet.md"
  bad=1
elif [ "$skip_a" != "$skip_s" ]; then
  echo "SKIP DRIFT"
  diff -u <(printf '%s\n' "$skip_a") <(printf '%s\n' "$skip_s") || true
  bad=1
fi

slugs_a=$(slugs_of AGENTS.md ft-release | sed 's#^/##' | grep -vx 'ft-release' || true)
slugs_s=$(slugs_of claude/AGENTS-snippet.md ft-update | sed 's#^/##' | grep -vx 'ft-update' || true)
slugs_a=$(printf '%s\n' "$slugs_a" | sed '/^$/d' | sort -u)
slugs_s=$(printf '%s\n' "$slugs_s" | sed '/^$/d' | sort -u)
if [ -z "$slugs_a" ] || [ -z "$slugs_s" ]; then
  [ -n "$slugs_a" ] || echo "NO PEER SLUGS  AGENTS.md"
  [ -n "$slugs_s" ] || echo "NO PEER SLUGS  claude/AGENTS-snippet.md"
  bad=1
elif ! diff -q <(printf '%s\n' "$slugs_a") <(printf '%s\n' "$slugs_s") >/dev/null; then
  echo "SLUG DRIFT"
  diff -u <(printf '%s\n' "$slugs_a") <(printf '%s\n' "$slugs_s") || true
  bad=1
fi

[ -z "$bad" ] || exit 1
}

# Pair T — justfile `check` recipe ↔ AGENTS.md §"Validation"
pair_t() {
# CORE-830. CORE-828's `check` recipe restates the Validation
# commands plus `bash tools/drift-checks.sh`, and pair_h binds AGENTS.md
# only to ci.yml, so the recipe was a second copy nothing compared. The
# roster read is a copy of pair_h's (widen one, widen the other); the
# `bash tools/drift-checks.sh` command is a literal because AGENTS.md carries it as prose. `check` lists its four viz commands as dependency recipes
# (`test typecheck lint build`), so the awk expands each dependency to its
# body lines, in the order listed, before `check`'s own lines. Plain awk,
# not `just --dump`: the CI `drift` job's runner is checkout-only. Recipe
# parameters and `@`/`-` line prefixes are not parsed — none exist, and a
# reshaped recipe shows up as CHECK DRIFT, not as a silent pass.
ssot=$(awk '/^## Validation$/,/^## Dev Server$/' AGENTS.md | grep -E '^(npm --prefix viz |node --)' || true)
[ -n "$ssot" ] || { echo "VACUOUS pair_t  no Validation roster read from AGENTS.md"; exit 1; }
recipe=$(awk '
  /^[A-Za-z_][A-Za-z0-9_-]*:/ {
    cur = $0; sub(/:.*/, "", cur)
    deps[cur] = $0; sub(/^[^:]*:[ \t]*/, "", deps[cur])
    next
  }
  /^[^ \t#]/ { cur = ""; next }
  /^[ \t]+[^ \t]/ && cur != "" {
    l = $0; sub(/^[ \t]+/, "", l)
    if (l ~ /^#/) next
    body[cur] = body[cur] l "\n"
  }
  END {
    n = split(deps["check"], d, " ")
    for (i = 1; i <= n; i++) printf "%s", body[d[i]]
    printf "%s", body["check"]
  }' justfile)
[ -n "$recipe" ] || { echo "VACUOUS pair_t  no check recipe read from justfile"; exit 1; }
want=$(printf '%s\nbash tools/drift-checks.sh\n' "$ssot")
if [ "$recipe" != "$want" ]; then
  echo "CHECK DRIFT  justfile check recipe vs AGENTS.md Validation + drift-checks"
  diff -u <(printf '%s\n' "$want") <(printf '%s\n' "$recipe") || true
  exit 1
fi
}

# Snippet roster parity — three */AGENTS-snippet.md wiring blocks
snippet_roster_parity() {
# CORE-924. claude/AGENTS-snippet.md §"One-time symlink wiring" is the
# roster; the codex and grok blocks are its derived surfaces. This
# is their set comparison at every push; the release skill's §7.1
# installed-surface check runs this function too and adds the expected-set diff. A wiring line is a column-0
# `ln -s ../../.flaitron/core/` line, so inline prose, codex's
# `(cd … && ln -s …)` dev line and any other column-0 `ln -s` never count.
# Each must read `<platform source>/skills/<slug> <platform dest>/<slug>`
# (the claude block pads with spaces; awk splits on runs), so a block copied
# from another platform fails BAD WIRING even when its slugs agree.
bad=
ssot=
n=0
  roster_of() {
    awk -v s="../../.flaitron/core/$2/skills/" -v d="$3/" '
      index($0, "ln -s ../../.flaitron/core/") == 1 {
        slug = substr($3, length(s) + 1)
        if (NF != 4 || index($3, s) != 1 || slug == "" || slug ~ /\// || $4 != d slug) print "!" $0
        else print slug
      }' "$1" | sort -u
  }
while read -r f src dest; do
  [ -f "$f" ] || { echo "MISSING FILE  $f"; bad=1; continue; }
  all=$(roster_of "$f" "$src" "$dest")
  [ -n "$all" ] || { echo "VACUOUS snippet_roster_parity  no wiring line in $f"; exit 1; }
  n=$((n+1))
  printf '%s\n' "$all" | sed -n "s#^!#BAD WIRING  $f :: #p"
  ! printf '%s\n' "$all" | grep -q '^!' || bad=1
  got=$(printf '%s\n' "$all" | grep -v '^!' || true)
  if [ "$n" -eq 1 ]; then
    ssot=$got
  elif [ "$got" != "$ssot" ]; then
    echo "ROSTER DRIFT  $f"
    diff -u <(printf '%s\n' "$ssot") <(printf '%s\n' "$got") || true
    bad=1
  fi
done <<'ROSTERS'
claude/AGENTS-snippet.md claude .claude/skills
codex/AGENTS-snippet.md codex .agents/skills
grok/AGENTS-snippet.md claude .grok/skills
ROSTERS
[ "$n" -gt 0 ] || { echo "VACUOUS snippet_roster_parity  no snippet examined"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Coverage pin — justfile `coverage` recipe ↔ ci.yml `coverage` job
coverage_pin() {
# CORE-924. Both files say "bump both together" and nothing compared
# them. Each read is scoped to the `coverage` recipe / job, so a MIN= or
# COVERAGE_MIN elsewhere is never compared; plain awk + sed, as pair_t
# reads the justfile without `just`.
bad=
n=0
rec=$(awk '/^coverage[ :]/ {on=1; next} on && /^[^ \t#]/ {on=0} on' justfile)
job=$(awk '/^  coverage:$/ {on=1; next} on && /^  [^ #]/ {on=0} on' .github/workflows/ci.yml)
jv=$(printf '%s\n' "$rec" | sed -nE 's/^[[:space:]]*DC="diff-cover@([^"]+)".*/\1/p')
jm=$(printf '%s\n' "$rec" | sed -nE 's/.*[[:space:];]MIN=([0-9]+).*/\1/p')
cv=$(printf '%s\n' "$job" | sed -nE "s/^[[:space:]]*DIFF_COVER_VERSION: '([^']+)'.*/\1/p")
cm=$(printf '%s\n' "$job" | sed -nE "s/^[[:space:]]*COVERAGE_MIN: '([0-9]+)'.*/\1/p")
for pair in "diff-cover|$jv|$cv" "coverage-min|$jm|$cm"; do
  what=${pair%%|*}; rest=${pair#*|}; a=${rest%%|*}; b=${rest#*|}
  if [ -z "$a" ] || [ -z "$b" ]; then
    echo "VACUOUS coverage_pin  $what not read (justfile '$a', ci.yml '$b')"; exit 1
  fi
  n=$((n+1))
  [ "$a" = "$b" ] || { echo "PIN DRIFT  $what  justfile $a vs ci.yml $b"; bad=1; }
done
[ "$n" -gt 0 ] || { echo "VACUOUS coverage_pin  no pin compared"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Shellcheck pin — ci.yml `drift` job ↔ install-test.yml `shellcheck` job
shellcheck_pin() {
# CORE-949.4. Both workflows fetch shellcheck under the same version and
# tarball digest, and install-test.yml's comment says "bump both together"
# with nothing comparing them (CORE-949.2 added the second). Each read takes
# the sorted-unique set of that file's values, so a pin split inside one
# file differs from the other file's single value instead of the first match
# winning; plain sed, as coverage_pin reads without a YAML parser.
bad=
n=0
for var in SHELLCHECK_VERSION SHELLCHECK_SHA256; do
  a=$(sed -nE "s/^[[:space:]]*$var: '([^']+)'.*/\1/p" .github/workflows/ci.yml | sort -u | paste -sd, -)
  b=$(sed -nE "s/^[[:space:]]*$var: '([^']+)'.*/\1/p" .github/workflows/install-test.yml | sort -u | paste -sd, -)
  if [ -z "$a" ] || [ -z "$b" ]; then
    echo "VACUOUS shellcheck_pin  $var not read as a single-quoted value (ci.yml '$a', install-test.yml '$b')"; exit 1
  fi
  n=$((n+1))
  [ "$a" = "$b" ] || { echo "PIN DRIFT  $var  ci.yml $a vs install-test.yml $b"; bad=1; }
done
[ "$n" -gt 0 ] || { echo "VACUOUS shellcheck_pin  no pin compared"; exit 1; }
[ -z "$bad" ] || exit 1
}

# Updater roster — tools/update-adopters/*.mjs ↔ AGENTS.md §"Validation"
updater_roster() {
# CORE-936. pair_h and pair_t bind AGENTS.md to ci.yml and the justfile,
# but all three list modules by hand, so a module added under
# tools/update-adopters/ and left off AGENTS.md is missing from every
# surface and nothing notices. `node --check` reads one file per call, so a
# glob cannot stand in for the lines. Binding AGENTS.md alone covers the
# other two, through pair_h and pair_t. Direct children only: the roster
# names no subdirectory, and the entrypoint and test file sit beside the
# directory, not in it. Both directions fail, so a deleted module's line
# does not outlive it.
bad=
n=0
roster=$(awk '/^## Validation$/,/^## Dev Server$/' AGENTS.md | sed -nE 's#^[[:space:]]*node --check (tools/update-adopters/[^[:space:]]+)[[:space:]]*$#\1#p' || true)
[ -n "$roster" ] || { echo "VACUOUS updater_roster  no node --check tools/update-adopters/ line read from AGENTS.md"; exit 1; }
for f in tools/update-adopters/*.mjs; do
  [ -f "$f" ] || continue
  n=$((n+1))
  printf '%s\n' "$roster" | grep -qxF "$f" || { echo "UNLISTED MODULE  $f"; bad=1; }
done
[ "$n" -gt 0 ] || { echo "VACUOUS updater_roster  no module under tools/update-adopters/"; exit 1; }
while IFS= read -r f; do
  [ -f "$f" ] || { echo "STALE ROSTER LINE  $f"; bad=1; }
done <<EOF
$roster
EOF
[ -z "$bad" ] || exit 1
}

# Reconciled pin — audit overlay `flaitron-reconciled:` ↔ SPEC.md `**Version:**`
reconciled_pin() {
# CORE-919.3. Four hand bumps (CORE-839, -874, -900, -919.2) were each
# caught by an audit after the release. /ft-release §5 bumps SPEC.md in the
# cut, before §7.1 runs this check, so a cut that leaves the pin behind fails
# before its tag exists. Between cuts both read the last release. Two
# in-tree reads, not `git describe`: CI's checkout is shallow and has no
# tags. One file: the template's `<version>` and MIGRATION.md's example are
# not pins. Both reads take a bare vX.Y.Z only, so a quoted or pre-release
# value fails VACUOUS on purpose; the triage diff (no HEAD) reads the working
# tree, so a scaffold edit made earlier in the same cut still counts.
f=.flaitron/audit-overlay/SKILL.md
pin=$(awk 'NR==1 && /^---$/ {fm=1; next} fm && /^---$/ {exit} fm' "$f" | sed -nE 's/^flaitron-reconciled:[[:space:]]*(v[0-9]+\.[0-9]+\.[0-9]+)[[:space:]]*$/\1/p')
ver=$(sed -nE 's/^\*\*Version:\*\* (v[0-9]+\.[0-9]+\.[0-9]+)$/\1/p' SPEC.md | head -1)
if [ -z "$pin" ] || [ -z "$ver" ]; then
  echo "VACUOUS reconciled_pin  not read ($f '$pin', SPEC.md '$ver')"; exit 1
fi
[ "$pin" = "$ver" ] || {
  echo "STALE PIN  $f  $pin vs SPEC.md $ver"
  echo "  git diff --stat $pin -- claude/skills/ft-audit/ — empty: bump the pin; otherwise re-reconcile the overlay, then bump"
  exit 1
}
}

self=$(CDPATH='' cd -- "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")
cd "$(dirname "$self")/.." || exit 2

if [ "${1-}" = --run ]; then "$2"; exit; fi

[ $# -gt 0 ] || set -- '*'
fns=$(sed -n 's/^\([a-z][a-z0-9_]*\)() {$/\1/p' "$self")
# Every pattern must match a check: a typo beside a valid name would otherwise
# skip its check and still exit 0.
for pat in "$@"; do
  hit=''
  # shellcheck disable=SC2254  # an unquoted glob is the point
  for fn in $fns; do case "$fn" in $pat) hit=1; break ;; esac; done
  [ -n "$hit" ] || { echo "no check matches: $pat" >&2; exit 2; }
done
fail=''
for fn in $fns; do
  for pat in "$@"; do
    # shellcheck disable=SC2254  # an unquoted glob is the point
    case "$fn" in $pat)
      if bash -e "$self" --run "$fn"; then echo "$fn ok"; else echo "$fn FAILED"; fail=1; fi
      break ;;
    esac
  done
done
[ -z "$fail" ] || exit 1
