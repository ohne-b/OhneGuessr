# Contributing

Send changes to [ohne-b/OhneGuessr](https://github.com/ohne-b/OhneGuessr), against
`main`. Keep changes focused, reuse existing code and discuss substantial features
or refactoring first unless already authorized. Preserve the
[license](../LICENSE.md) and third-party notices.

This guide covers people and coding agents. [AGENTS.md](../AGENTS.md) is the
entry point; [architecture.md](architecture.md) records technical contracts.
Keep README short, user guides in `docs/` and release notes in CHANGELOG.
A new feature does not automatically need a README entry. Extend existing docs
instead of adding duplicate instructions or planning files.

## Workspace and privacy

Inspect `git status` and the diff before editing. Preserve unrelated work,
settings, credentials, user data, logs and backups. Use a separate worktree if an
unfinished operation prevents safe edits. Do not reset, stash or resolve someone
else's work without authorization. Stage only intended files.

Before committing, check the author and committer identity locally. For maintainer
work, verify the public `ohne-b` identity and noreply email against GitHub account
information or existing public commits; never guess the address. Keep private
names, emails, paths, credentials and configuration out of commits, artifacts,
screenshots and PR evidence. Never copy a CLI credential into an automation secret.

Use temporary storage, synthetic maps and mocked transports in tests. Never test
against real profiles, API keys, map/sync services or running installations.
Implementation, merge, release and deployment each need their own authorization.
Never rewrite published history or tags without explicit authorization.

## Development

Use Go 1.26 and Node.js 24, matching CI. Other Node versions must satisfy
`frontend/package.json`. Wails is pinned in `go.mod`; no global CLI is needed.
Run commands from the repository root:

```powershell
npm --prefix frontend ci
go tool wails3 dev
```

For a build:

```powershell
go tool wails3 build
# Windows installer; requires NSIS and makensis on PATH.
go tool wails3 task windows:package VERSION=0.0.0
```

Output goes to `bin/`. Wails tasks generate bindings and build the frontend.
They use `npm install`, so check for lockfile changes. Frontend-only commands are
`npm --prefix frontend run dev` and `npm --prefix frontend run build`. The browser
dev server has no native Wails services. Build `frontend/dist/` before running
Go commands that include the root package: `main.go` embeds that directory.

Windows needs WebView2. Linux builds need a C compiler, `pkg-config`, GTK 4 and
WebKitGTK 6 development packages; CI installs `build-essential libgtk-4-dev
libwebkitgtk-6.0-dev pkg-config`. macOS needs Xcode command-line tools.
`go tool wails3 task darwin:package:universal VERSION=0.0.0` builds both Mac architectures.

Development uses the normal app data folder. For manual Windows checks, run a
built EXE with `--data-dir` pointing to a disposable directory; this also isolates
WebView storage. On macOS/Linux, use a disposable OS profile: `--data-dir` alone
does not isolate WebView preferences. Network access and the single-instance
lock still apply.

Install the public website dependencies with `npm --prefix website ci`. Start the
Svelte dev server with `npm --prefix website run dev`, or build the static site
with `node website/build.mjs` and serve `bin/website/`. After building, run
`node --test website/downloads.test.mjs` to check release selection and bundled links.
To publish it, dispatch [Deploy website](../.github/workflows/deploy-website.yml)
on `main` after deployment is authorized.

## Branches and pull requests

Start a `feat/` or `fix/` branch from current canonical `main`:

```powershell
git fetch origin
git switch -c fix/short-description origin/main
# Before final checks/review, and before merge if main has advanced:
git fetch origin
git merge origin/main
```

For forks, integrate canonical `upstream/main` and push to the fork. Resolve
conflicts deliberately and rerun affected checks. Use focused conventional
commits and PR titles, such as `fix(settings): preserve unsaved changes`.
Split substantial independent work into meaningful commits; do not split trivial
edits. Keep assistant branding and conversation text out of contributions.

Submit through a PR, never directly to `main`. Keep it in draft while applicable
checks or independent review are pending or blocked. Record the incorporated main
SHA, tested head SHA, commands/results, CI links, reviewer, findings and limitations
in the [PR template](../.github/pull_request_template.md). Update it to describe the
final change.

Every PR, including documentation, needs an independent adversarial review from a
human or a separate read-only reviewer. Give them the goal, acceptance criteria,
final revision, these instructions and actual validation results. Ask them to check
correctness, regressions, privacy/security, failure cases, unnecessary scope and
missing coverage. Record the reviewed commit and findings; resolve them or explain
rejections with evidence. Recheck substantive fixes and later relevant changes.
An author's reread is not independent review and does not replace required GitHub
approvals.

Before an authorized merge, recheck current main and all requirements. Use a merge
commit with a conventional subject and PR number:
`fix(settings): preserve unsaved changes (#123)`. Do not use GitHub's default
merge subject, squash or rebase.

## Validation

Run focused checks for the change, with regression coverage for bugs and changed
behaviour, including failure cases. Go tests live beside their packages;
Vitest includes `frontend/test/*.test.ts` and `plugins/<id>/*.test.js`.
For example, `go test ./internal/backend -run TestHTTPMapsAndInternalRouting` or
`npm --prefix frontend test -- test/game-deck.test.ts`.

| Change | Checks |
| --- | --- |
| Go | Focused tests, `go vet ./...`, `go test ./...`. Concurrency changes also need `go test -race ./...`, with CGO and a C compiler. |
| Frontend or built-in features | `npm --prefix frontend test` and `npm --prefix frontend run build`. Check affected native UI at narrow widths, with keyboard access and focus. |
| Downloadable plugins | `npm --prefix plugins run build`; commit generated entry points and registry. Run `npm --prefix plugins run check` and frontend tests. |
| Wails APIs | `go tool wails3 generate bindings -ts -i -noevents ./...`; commit generated bindings without hand edits. Rebuild frontend and backend together. |
| Build, packaging or updater | Relevant native platform build/package checks and isolated failure cases. Frontend tests cannot validate installers. |
| Documentation | `git diff --check`, branch diff against main, relative links, readable Markdown, commands and factual claims. No local application build needed. |

Run `git diff --check` for every change. After fixes or main integration, rerun
affected checks and update the evidence. Report skipped, pending and failed checks
honestly. Successful CI on the final revision covers the full baseline; do not
repeat it locally without a reason.

[Check](../.github/workflows/check.yml) runs on every push and PR, including docs.
It runs frontend/plugin tests, frontend build, plugin checks, binding regeneration
with a clean-tree check, Go formatting, `go vet ./...` and `go test -race ./...`.
These must pass on the final PR revision. The separate Windows packaging job runs
only on manual dispatch: it builds the portable EXE and NSIS installer, runs Go
tests and retains artifacts for seven days. It does not publish a release.

## Releases

Release work needs explicit authorization. Use the existing
[Release workflow](../.github/workflows/release.yml):

1. Prepare and review the change through a PR, including concise CHANGELOG notes
   with PR numbers. Stable notes cover changes since the previous stable release.
2. After an authorized merge and passing checks, tag the approved commit
   `vMAJOR.MINOR.PATCH`, create a draft GitHub release and dispatch **Release**
   with that tag. The tag supplies build versions; leave placeholder versions alone.
3. The workflow builds and checks Windows x64 EXE/setup, Linux x64 AppImage/DEB
   and universal macOS DMG/updater archive. It signs updater digests and uploads
   those six files, `latest.json` and `SHA256SUMS.txt` to the existing draft.
4. Verify the uploaded artifacts and checksums before publishing the draft,
   within the release authorization. The workflow never creates or publishes it.

Ordinary merges do not release the app. The plugin catalog is served from GitHub
`main` to released clients, so changes there affect them immediately.
Keep `OHNEGUESSR_UPDATE_PRIVATE_KEY` in the release upload job only. It must match
the public key in the workflow and `internal/updates/service.go`; never silently
rotate it or expose it to PR checks. Preserve legacy setup/portable metadata.
Updater signatures are separate from OS signing: Windows builds are unsigned;
macOS uses ad-hoc signing without Developer ID or notarization. Script inputs and
outputs belong in [architecture.md](architecture.md#release-scripts).
