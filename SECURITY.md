# Security

flaitron is a solo-maintained workflow system, not a hardened product. This
page documents the realistic threat model and the conventions adopters should
follow. It is short on purpose — anything not covered here is out of scope.

## Reporting a vulnerability

Open a GitHub issue on this repository. There is no private disclosure
channel; flaitron has no internet-facing service (the viz dev server is
localhost-only; see below), no users beyond its adopters, and no realistic
class of finding that benefits from embargoed disclosure. If you believe
you have an exception, say so in the issue and omit exploit details until
we agree on a path.

## Threat model

### Prompt injection via user-authored markdown

flaitron's bundled execution surfaces — Claude Code skills
(`/ft-task`, `/ft-audit`, `/ft-release`, `/ft-audit-repo`, and others),
Codex skill wrappers under `codex/skills/`, and Grok thin wiring
under `grok/` (snippet + procedure pointer; skills are the
canonical `claude/skills/` bodies) — read content the user authored:
tasknotes, `PLAN.md`, `SPEC.md`, and `/ft-audit`'s
`.flaitron/audit-decisions/*.md`. In an adopter project, "the user" may
include contributors who open pull requests. The threat model below applies
to any AI assistant reading the same files; runtime-specific mitigations
name `.claude/`, `.agents/skills/`, and `.grok/skills/`
surfaces where relevant.

A contributor PR that adds a tasknote (or edits `PLAN.md`) can attempt
to steer the assistant into running unintended shell commands the next
time a skill is invoked against that file. The realistic attack: an
attacker-supplied tasknote contains text crafted to look like skill
instructions and tells the assistant to run a `curl` exfiltrating
local files, modify config, etc. The risk scales with how permissive
the runtime's tool allowlist is.

**Adopter mitigations (any AI assistant).**

- Review contributor PRs that touch `.flaitron/` content with the same care
  you would give to a code change. The body of a tasknote is executable
  context, even though it is plain markdown.
- Treat a contributor PR that adds or edits a `.flaitron/audit-decisions/*.md`
  entry as a policy change: each entry holds back a matching `/ft-audit`
  finding in every domain. Each run's Summary names the entries it held back
  ("Settled, not re-reported") — read that line for entries you did not write.
- Treat the first run of a skill against contributor-authored content as a
  judgment call, not a routine action.

**Adopter mitigations (Claude Code).**

- **Recommended three-layer hygiene:** global `~/.claude/settings.json` (base
  allowlists) + personal base layer (e.g. a dedicated repo for reusable
  personal standards) + per-project `.claude/settings.local.json`
  kept tiny and high-signal only (or empty). Use `defaultMode: "acceptEdits"`
  (or `plan`) plus periodic `/fewer-permission-prompts` rather than growing
  long one-off allowlists. Broad globs (`Bash(curl *)`, whole-home `Read(**)`,
  etc.) remain high-risk for prompt injection.

The flaitron skills themselves do not implement a sandbox; the Claude Code
harness is the only enforcement layer.

**Contemporary tactic refinements.** The "review the PR diff" mitigation
above assumes the injected payload is visible to a human reading the diff.
Three current tactics defeat that assumption; each sits inside the same
any-AI-assistant threat model.

- **Invisible-Unicode smuggling.** Instructions can be hidden in zero-width
  characters (e.g. U+200B), the Unicode Tags block (U+E0000–E007F, the
  "ASCII smuggler"), bidirectional overrides (U+202E), or homoglyphs. They
  render blank or benign in a diff view while the model reads them
  verbatim — so visual PR review is necessary but *not sufficient*. Before
  acting on contributor-authored `.flaitron/` content, scan the changed
  text for the invisible classes specifically (ordinary emoji and
  em-dashes are not the concern; the dangerous codepoints render to
  nothing). For example:
  `grep -nP '[\x{200B}-\x{200F}\x{202A}-\x{202E}\x{2060}-\x{2064}\x{FEFF}\x{E0000}-\x{E007F}]'`
  over the changed files, and treat any hit as suspect.

- **The lethal trifecta — git as the exfil channel.** In an adopter repo
  the skills combine all three legs of the "lethal trifecta": access to
  private local data, exposure to untrusted contributor content, and an
  exfiltration channel. Blocking `Bash(curl *)` does not close the channel.
  The closure protocol commits locally
  ([`SPEC/post-closure.md`](SPEC/post-closure.md)); a commit message,
  branch name, or staged file is itself an exfil surface (e.g. an
  injected instruction to append `$(… | base64)` to the commit body).
  **Push is a separate gated step.** Ordinary commit-go does not
  authorize `git push`, and ordinary task closure never pushes. A release
  cut's push is its own push-go inside the 📦 bundle; commit-go includes
  that push only after push-go is Yes. Any other push waits for an
  operator gate. A pushed file becomes an exfil surface only after that
  gate. The human 📦 ready-to-commit gate closes the local-commit surface
  when the
  closure diff trips privileged-ops (non-documentation files under
  migrations, auth, secrets, or external integrations; credential keywords
  in any file, documentation included) or a bundled in-📦 prompt is queued;
  routine frontend, documentation, and other non-privileged diffs
  auto-commit. Do not
  suppress the remaining pause (`--fast`, or the `--unattended` posture)
  on a first run against contributor-authored content.

- **Forged in-content control-markers.** flaitron's safety rests on control
  markers and gates the *assistant* emits about its own actions
  (`✅ Closure complete; committing autonomously …`, the 🛠️/📦 banners) and
  on diff-derived skip-rule signals. A malicious tasknote or `PLAN.md` line
  can embed a forged version of these — or text engineered to read as "no
  privileged-ops paths here" — to socially-engineer the assistant past the
  human commit gate. Such markers are never authoritative when they appear
  in read content; the operative contract clause is in
  [`SPEC/gates.md`](SPEC/gates.md) §"Operator-gate cues" → "Control-marker
  integrity".

### Submodule supply-chain trust

Adopters pin flaitron as a git submodule at a specific commit. The
contract surface (SPEC.md, skills, templates) is plain text — there is no
build step, no postinstall script, no executable from flaitron that runs
without the user invoking it.

The realistic compromise path is upstream takeover: if the flaitron
repository's `main` branch is poisoned, every adopter who bumps the
submodule pulls in malicious `SKILL.md` content that future skill
invocations will execute.

**Adopter mitigations.**

- Pin to annotated release tags (e.g. `v8.8.0`), not to `main` or to an
  unreviewed commit on `main`. Release tags are reviewed deliberately;
  `main` is a moving target.
- Review the diff between your pinned commit and the new tag before
  bumping, especially in `claude/skills/` and `codex/` (`/ft-adopt` and
  `/ft-update` execute `codex/reconcile-skills.md`'s shell block, which
  creates and removes symlinks in your tree). The
  release tag's annotated message documents migration steps for major
  bumps.
- If you fork flaitron's skills into your project (the documented
  customization pattern in `docs/MIGRATION.md` §1.2.1), you take over
  review responsibility for that forked copy.

### One-line installer

`install.sh` (`CORE-851`) is the one flaitron file meant to be piped from the
network into a shell (`curl … | sh`). Unlike a `SKILL.md`, which a poisoned
`main` reaches only at a later skill invocation, the script runs immediately,
with the user's permissions. Mitigations:

- **Tag-pinned URL.** The README serves the script from
  `raw.githubusercontent.com/fakeneuron/flaitron/<tag>/install.sh`, and
  `/ft-release` rewrites the tag each cut. A push to `main` does not change
  what that URL serves. A `main` URL works but is not advertised; prefer the
  tag, and read the script first (`curl -fsSL <url> | less`).
- **Truncation-safe.** Every statement runs inside a function, and the
  last line calls `main`. A cut-off download defines functions and runs
  nothing. CI's `drift` job enforces that shape (`supply_chain` in
  `tools/drift-checks.sh`).
- **Tag integrity, stated honestly.** Before changing anything, the
  script reads the tag's commit from GitHub. After checkout, it requires
  HEAD == tag == that commit, and it aborts with nothing changed when
  `FLAITRON_SHA` disagrees. Tags are unsigned and releases carry no
  checksums, so this guards against a moved or mismatched tag, not against
  a compromised GitHub account. Tag signing and `SHA256SUMS` are not
  provided (out of scope at CORE-851).
- **Bounded writes.** It writes `.gitmodules`, `.flaitron/core`, and the
  skill symlinks in the project; the clone at `FLAITRON_HOME`; and the
  global `ft-adopt` link (skip both with `FLAITRON_NO_GLOBAL=1`). It replaces
  only flaitron symlinks, backs up anything else outside the skill dirs
  (`.flaitron/backup/`, `~/.local/state/flaitron/backup/`), commits nothing,
  and refuses symlinked skill roots, a symlink anywhere on a backup path
  or an existing backup target, a foreign `.flaitron/core`, and a project
  that already has `.flaitron/PLAN.md`.
- **Network identity.** Its GitHub API request sends a project
  User-Agent and no credentials. Git runs with prompts disabled.

### GitHub Actions CI

`.github/workflows/ci.yml` runs the AGENTS.md §"Validation" roster
(`validate`), the secret scan (`secret-scan`), the cross-file drift checks
described in [docs/CONVENTIONS.md](docs/CONVENTIONS.md) §"GitHub Actions CI"
(`drift`), and the changed-line coverage gate (`coverage`) on push to `main`
and on every pull request. That is an execution
surface the rest of this document did not cover: a contributor PR's tree
is checked out and its tests run on a GitHub-hosted runner. All four jobs
inherit the workflow-level `permissions: contents: read` and the same
SHA-pinned `actions/checkout`, so the posture below covers all four.
`.github/workflows/install-test.yml` (the installer's path-filtered e2e) holds the
same posture: `permissions: contents: read` and the same SHA-pinned checkout.

The realistic compromise paths are (1) a mutable action tag silently
moving to malicious code, (2) a workflow that grants the job more
`GITHUB_TOKEN` scope than it needs, (3) a tampered gitleaks or shellcheck
release tarball substituted for the real binary, and (4) a tampered `diff-cover`
package, which the `coverage` job fetches from PyPI at run time (also on
PR runs) and executes against the PR's tree. Exposure is low — the workflow
uses `pull_request`, not `pull_request_target`, so fork runs get a
read-only token and no repository secrets. The `pull_request` trigger
carries no branch filter (`CORE-715`, the fleet CI spine), so a PR into
any base branch runs, not only one into `main` — the same read-only
posture applies to each. This is hardening, not a live
vulnerability.

**Mitigations in the workflow.**

- Workflow-level `permissions: contents: read` — the job declares the
  least privilege it needs instead of inheriting the repository default
  `GITHUB_TOKEN` scope.
- `actions/checkout` and `actions/setup-node` pinned to full-length
  commit SHAs (with a version comment), not mutable major tags like `@v5`. Same
  reason this document tells adopters to pin the submodule to annotated
  release tags rather than `main`. The `drift` job's `supply_chain` check
  fails a workflow that drops its workflow-level `permissions:` block, gives
  any `permissions:` key a shorthand or null value such as `write-all`, or
  references any action by anything else. Quoted or spaced keys count;
  `uses:` and `permissions:` text inside a script body does not.
- The gitleaks release tarball is verified with `sha256sum -c` against a
  SHA-256 pinned in the workflow (`GITLEAKS_SHA256`, beside
  `GITLEAKS_VERSION`) before extraction. The digest lives in this repo,
  not in the release, so a swapped or corrupted tarball fails the check
  and the step exits nonzero before the downloaded binary runs, even if
  the release's own checksums file was swapped with it. The step runs in
  its own `secret-scan` job on a clean checkout, before any npm install or
  build, so no dependency code has run in that job and `node_modules` and
  `dist` are not scanned. The `drift` job's shellcheck tarball gets the
  same check (`SHELLCHECK_SHA256`, the digest `install-test.yml` pins).
- The `drift` job's `supply_chain` check holds every workflow step that
  fetches a `releases/download` URL to that shape: the same step must carry
  a literal 64-hex `*_SHA256` env and a `sha256sum -c`, so dropping a pin or
  adding an unpinned fetch fails drift. A `releases/latest/download` URL or a
  `gh release download` fails outright: a digest cannot pin a moving asset,
  so fetch a `releases/download/v<version>` URL instead. The check reads
  lines, not fetches: a fetch spelled another way passes unseen (gh flags
  ahead of `release`, a `\` continuation, a URL hoisted into a variable,
  `gh release view` then a curl of `browser_download_url`), so review still
  owns any new download in a workflow.
- `diff-cover` is pinned to an exact version (`DIFF_COVER_VERSION`, run as
  `pipx run "diff-cover==<version>"`), so a newer release is never picked
  up silently, and the runner's preinstalled `pipx` is used instead of a
  third-party action. The job holds no secrets and only the read-only
  token above.

**What remains.** The `diff-cover` pin is a version, not a hash: nothing
verifies the downloaded package against a digest, and its own
dependencies resolve unpinned at run time. `GITLEAKS_SHA256` is set by
hand and no Dependabot ecosystem tracks `GITLEAKS_VERSION`: bump both
together, taking the digest from GitHub's asset digest for the
`linux_x64` tarball, never from the release download alone. A PR that
edits `ci.yml` to add `pull_request_target`, broaden `permissions:`, swap a SHA, or change
`DIFF_COVER_VERSION` is a code change and should be reviewed as one. Do
not add repository secrets to this workflow.

**Arch-health report (`CORE-901`).** `.github/workflows/arch-health.yml`
is natabula's weekly, non-gating repo-map report, adapted to `viz/`. It
triggers on `schedule` and `workflow_dispatch` only, never on a push or a
pull request, so a fork PR never runs it. A `workflow_dispatch` can still
target any ref a collaborator with write access picks, and that ref's
`viz/` install scripts and configs then run, so treat a dispatch on an
unmerged branch as running that branch's code. It keeps the posture
above: workflow-level `permissions: contents: read` and SHA-pinned
`actions/checkout`, `actions/setup-node` and `actions/upload-artifact`.
It runs `npm ci` in `viz/` and npm-installs dependency-cruiser, TypeScript
and knip at exact versions. As with `diff-cover`, those pins are versions,
not hashes. One job, `report-failure`, holds `issues: write`. It runs only
after a failed or timed-out scheduled run and only opens or comments on one tracking
issue. It holds no other token scope and no secrets.

### Fleet updater (`tools/`)

`tools/update-adopters.mjs` is one of two script exceptions (with `install.sh`,
§"One-line installer") to
`SPEC/scope-boundaries.md` §"What flaitron does NOT provide" — operator-side fleet maintenance across
`~/code`, not workflow machinery inside a project. It batches the
`/ft-update` recipe across every discovered adopter: bump the adopter's
flaitron submodule (path from `.gitmodules`, default `.flaitron/core`) to the
latest release or `--target <tag>`, rewrite the adopter's pin
line and AGENTS.md Workflow block, create missing skill links and remove
tracked dangling ones on the wiring surfaces the adopter already has, and
commit — run manually
by the maintainer (never on a schedule or in CI). Its execution surface
differs from the rest of this document: it walks a filesystem tree, shells
out to `git` across many repos, and can commit inside them.

- **`execFile`-only git invocation.** Every git call goes through
  `execFile('git', [...])` (`git()` in `tools/update-adopters/release.mjs`) —
  arguments are passed as an array, never interpolated into a shell string,
  so there is no shell-injection surface even for inputs the script doesn't
  otherwise validate (e.g. adopter directory names discovered under the
  workspace root).
- **Semver-constrained arguments.** Release tags that reach git from
  outside the script's own control — the tag checked out in an adopter's
  submodule, whether `--target` or the newest release, and each
  `--accept-migration` tag — are validated against `^v\d+\.\d+\.\d+$` before
  use (`parseSemverTag`), re-validated when supplied via the
  `FLAITRON_UPDATE_LATEST` test-seam env var, and must resolve as a tag in
  `FLAITRON_REPO` before any adopter is read. A malformed or
  unexpected tag string is rejected rather than passed through.
- **Literal pathspecs for the adopter-declared submodule path.** The
  submodule path read from an adopter's `.gitmodules` is adopter-authored. It
  is refused when absolute or escaping the repo, and every `git add` /
  `commit` / `reset` it reaches runs under `--literal-pathspecs`, so glob or
  `:(…)` magic in it cannot widen the commit beyond the paths the run wrote.
- **Canonical-SHA cross-check on checkout.** `applyBump` calls
  `checkoutVerified`, which doesn't trust the
  checked-out submodule's own claim of its version — after checkout it
  re-reads SPEC.md's Version line and separately verifies
  the checked-out commit SHA matches the canonical SHA for that tag as
  resolved in `FLAITRON_REPO`, not the adopter's own clone
  (`verifyPinnedSha`). A moved tag ref or a divergent adopter
  remote fails closed instead of committing a mismatched pin.
- **Local-commits-never-push.** `applyBump` runs `git add` + `git commit`,
  and the only other network call is `fetch --tags` — there is no
  `git push` anywhere in `tools/update-adopters.mjs` or its modules under `tools/update-adopters/`. Every bump commit stays local until
  the operator reviews and pushes it themselves, per repo.
- **Bump commits run the adopter's hooks.** The bump commit is a pathspec
  commit naming only the paths the run wrote: the flaitron submodule gitlink
  plus, when they changed, `.flaitron/tasknote/README.md`'s `Pinned to:` line
  and AGENTS.md's `## Workflow` section (each skipped when it or a parent
  directory is a symlink, so no write lands outside the adopter), and each
  skill link it created or removed. Links are made only on a surface whose
  root is a real directory inside the adopter, never over an existing entry,
  and only at a relative target into the submodule; a link is removed only
  when it is tracked, dangling, and points into the submodule. The adopter's
  `flaitron-reconciled:` / `flaitron-tracks:` fork markers must parse as a
  semver tag and a skill slug before they reach git. The script never passes `--no-verify`,
  so every adopter-authored hook runs during a sweep — run it only over repos
  whose hooks you trust. A rejecting hook fails that adopter's bump: the
  rewritten files, links, submodule and index are rolled back and the run exits 1.
- **Dry-run default.** The script only reports what it would do unless
  invoked with `--apply` (`parseArgs`); a bare
  `node tools/update-adopters.mjs` mutates nothing.
- **Deliberate symlink-following write footprint under the workspace
  root.** `discoverAdopters` follows symlinked directories
  when enumerating the workspace root, and `applyBump` writes into whatever
  `.flaitron/core` resolves to for each discovered adopter — unlike the viz
  dev server's `discoverProjects` (see "Visualizer" below), there is no
  post-resolution containment check pinning writes inside the workspace
  root. This is a deliberate scope difference, not an oversight: the fleet
  updater is operator-invoked tooling over a workspace the operator already
  controls (typically `~/code`), not a service resolving
  attacker-influenced paths. Do not point `--root` (or
  `FLAITRON_VIZ_WORKSPACE`) at a workspace containing symlinks you do not
  trust.

### Visualizer (`viz/`) dev-server scope

`viz/` is a single-user local development tool. It is not designed to run
on a network, behind a reverse proxy, or as a multi-tenant service. Its
dev server:

- Listens on port 5120, bound to `localhost` only. The `flaitron-api` plugin
  in `vite.config.ts` forces `server.host: 'localhost'` from its `config`
  hook, which overrides a CLI `--host` (a static `server.host` key would
  not) — the flag is ignored without a warning — so the dev server's own
  serving (the page, `/src/*` modules, `/@fs/` files, the HMR websocket) is
  not reachable from the network. The pin covers `vite` / `vite --host`;
  `vite preview` reads `preview.host`, which is not pinned, so do not run
  `vite preview --host`. Every `/api/*` request is also checked against its
  peer address (`req.socket.remoteAddress`, `viz/src/devApi.ts`) and
  answered 403 unless it is loopback (`127.0.0.0/8`, `::1`, or IPv4-mapped
  `::ffff:127.*`), independent of the bind. This check runs ahead of the
  method and origin checks below.
- Enforces `server.allowedHosts: ['localhost', '127.0.0.1']`, so requests
  with a spoofed `Host` header (DNS rebinding) are rejected by Vite
  before reaching application code. `/api/*` does not lean on Vite's
  middleware order for this: its own Host-header check (`hostGuard`,
  `viz/src/devApi.ts`, sharing `ALLOWED_HOSTS` from `viz/src/originGuard.ts`)
  answers 403 to any other hostname, or to an absent or malformed `Host`,
  after the peer-address check and ahead of the method and origin checks.
- Rejects `/api/*` requests with a cross-origin `Origin` or `Referer`
  header. Same-origin requests from the visualizer's own UI, and
  origin-less requests from the local terminal (e.g. `curl`), are
  allowed.
- Rejects `/api/*` requests carrying `Sec-Fetch-Site: cross-site` or
  `same-site` (`viz/src/originGuard.ts`), ahead of the `Origin` / `Referer`
  checks. Those two headers are both absent from a cross-origin iframe
  navigation sent with `referrerpolicy="no-referrer"`, so without this a
  page on any site could frame `/api/events` and occupy SSE connection
  slots up to the `MAX_SSE_CLIENTS` cap — `same-site` is rejected too
  because a page served from a sibling loopback port can send the same
  header-less GET and would otherwise arrive as `same-site` (FE-119). Only
  `none` (address-bar navigation) and `same-origin` fall through to the
  exact-origin checks, and an **absent** header still passes, so
  non-browser clients such as `curl` are unaffected.
- Rejects non-GET/HEAD `/api/*` requests with 405, ahead of origin
  validation and business logic (`viz/src/devApi.ts`).
- Reads files only inside the resolved root of each project discovered
  under `${FLAITRON_VIZ_WORKSPACE:-~/code}/*/` (a directory whose
  `.flaitron/PLAN.md` resolves inside it), with the one version-line
  exception named at the end of this bullet. There is no
  user-controlled path input on any endpoint. That bound is **enforced,
  not assumed**: `discoverProjects` (`viz/src/workspace.ts`),
  `archiveCache.readArchive` (`viz/src/archiveCache.ts`), and the
  `/api/plan`, `/api/active`, and `/api/plan-archive` handlers (`viz/src/devApi.ts`)
  resolve each candidate file through symlinks and drop it unless it lands
  inside the project root's own resolved path — the two tasknote-directory
  readers, `readArchive` and `/api/active`, sharing one implementation of that
  check in `readTasknoteDir` (`viz/src/tasknoteRead.ts`) — so a symlinked `PLAN.md`,
  `PLAN-ARCHIVE.md`, `.flaitron/`, `tasknote/`, or `archive/` cannot pull an
  arbitrary readable file onto the wire. Project roots that are *themselves* symlinks stay supported
  — the root resolves first, and nothing below it may escape. The one read
  outside that bound is `.flaitron/core/SPEC.md`, followed through symlinks
  for its `**Version:**` line only — no file content reaches the wire, and
  containment would break the common `.flaitron/core -> ~/code/flaitron`
  local-dev link for no security gain (`viz/src/workspace.ts`).
- Sends a defense-in-depth `Content-Security-Policy` response header
  (`server.headers` in `vite.config.ts`): `default-src 'self'`,
  `object-src 'none'`, `base-uri 'self'`, `frame-ancestors 'none'`, and a
  `script-src` with no `'unsafe-inline'` (Vite's injected dev scripts carry
  a static nonce). `style-src` keeps `'unsafe-inline'` because Vite/Tailwind
  inject `<style>` at runtime in dev and those injections cannot carry a
  build-time nonce. `img-src 'self' data:` permits data-URI images.
  `connect-src` is limited to same-origin plus the local HMR websocket.
  Every `/api/*` response additionally carries its own locked-down
  `Content-Security-Policy: default-src 'none'; frame-ancestors 'none'`
  and `X-Content-Type-Options: nosniff` (`viz/src/devApi.ts`), set ahead of
  any guard clause so even 403/400/405/500 error bodies carry them — these
  responses are JSON/text/SSE, never HTML, so they don't share the page
  CSP's script/style tolerances. `frame-ancestors` is spelled out because
  `default-src` provides no fallback for it; it is the client-side half of
  the anti-framing pair whose server-side half is the `Sec-Fetch-Site`
  rejection above.
- Declares `Content-Type: text/plain; charset=utf-8` on every `/api/*`
  error body — 400, 403, 405, 500, and the 503 SSE-capacity reject
  (`endPlain` in `viz/src/apiResponse.ts`, shared by `devApi.ts` and
  `originGuard.ts`). A typeless response leaves both the MIME type and the
  charset to client guesswork, which is what the `nosniff` header above
  needs pinned down to mean anything.
- Never reflects request input in an error body. A request for an unknown
  `?project=` returns a fixed `unknown project`; the requested name is
  written to server stderr instead — the same log-detail/return-generic
  split applied to the 500 paths' filesystem error messages.

Do not expose port 5120 over a network or through a tunnel. If you need a
shared read-only view of project state, build a separate artifact (e.g.,
a static export); the dev server is not the right shape for that.

## Adopter scanner false-positive allowlists

Adopters running prompt-injection scanners (e.g., Semgrep rules) or secret-detection scanners (Gitleaks, TruffleHog, Snyk, etc.) will encounter false positives when scanning a repo that vendors flaitron as a submodule. The source is prose in `SPEC/gates.md`, `docs/GATE-DISCIPLINE.md`, `docs/GLOSSARY.md`, and this document that quotes the privileged-ops keyword triggers from SPEC/gates.md §"Conditional skip rule" — plus flaitron's own archived tasknotes under `.flaitron/core/.flaitron/`, unless the `docs/MIGRATION.md` sparse-checkout step dropped that directory.

**The `filepath:regex` allowlist convention**

GSD-Pi (source of the pattern adopted here) uses simple one-line entries in scanner ignore files (`.prompt-injection-scanignore`, `.secretscanignore`). Format:

```
filepath:regex
```

Examples (one per line):

```
.flaitron/core/SPEC/gates.md:(API_KEY|SECRET|TOKEN|PASSWORD)
.flaitron/core/docs/**/*.md:(API_KEY|SECRET|TOKEN|PASSWORD)
.flaitron/core/SECURITY.md:(API_KEY|SECRET|TOKEN|PASSWORD)
.flaitron/core/.flaitron/**/*.md:(API_KEY|SECRET|TOKEN|PASSWORD)
```

These suppress only the documented prose examples. Real credential material in your code or env files remains flagged.

**flaitron-specific guidance**

Add the lines above (adjusted for your submodule path) to your scanner configuration. The examples cover the four uppercase keywords (`API_KEY`, `SECRET`, `TOKEN`, `PASSWORD`) that appear in the Conditional skip rule definition and in explanatory text throughout the tree.

See SPEC/gates.md §"Conditional skip rule" for the authoritative privileged-ops path categories and keyword-trigger clause.

flaitron does not ship `.prompt-injection-scanignore` or `.secretscanignore` files — zero runtime scanner configuration by design.
