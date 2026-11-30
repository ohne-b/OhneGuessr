# Architecture and file formats

OhneGuessr is a Go/Wails desktop app with a Svelte frontend. `main.go` embeds
`frontend/dist/` and calls `internal/desktop.Run` to create services and windows.
Build and review instructions are in [Contributing](CONTRIBUTING.md).

## Code layout

| Path | Contents |
| --- | --- |
| `frontend/src/app/` | Bootstrap, routes, launcher and game composition, global CSS import order |
| `frontend/src/features/` | Game sessions, maps, settings, updates, built-in modes and sync |
| `frontend/src/extensions/` | Downloadable-plugin UI, API host and runtime |
| `frontend/src/rendering/` | MapLibre maps, OpenSV panoramas, capture, metadata and car mask |
| `frontend/src/platform/` | Desktop calls, HTTP and asset URLs |
| `frontend/src/components/`, `styles/`, `shared/` | Reusable controls, themes, geographic types and small helpers |
| `frontend/bindings/` | Generated, committed Wails bindings |
| `frontend/public/` | Static assets with stable public paths |
| `internal/desktop/` | Wails setup, windows and native services |
| `internal/discordpresence/` | Public activity text and local Discord IPC connection |
| `internal/backend/` | Map storage, index, folders, sampling, export, HTTP and sync coordination |
| `internal/challenges/`, `local-party/`, `map-making-app/`, `learnable-meta/` | Built-in services and integrations, each under `internal/` |
| `internal/pluginmanager/`, `pluginhost/` | Downloadable plugins and map-integration contracts |
| `internal/httpjson/`, `mapfile/`, `plugintest/` | HTTP limits, atomic files and shared integration-test helpers |
| `internal/updates/` | Platform updater |
| `plugins/` | Published plugin source, manifests, compiled modules and registry |
| `build/` | Wails tasks, platform packaging and release scripts |

## Frontend

`app/` connects features. The launcher owns navigation, plugin pages, sync layout,
map actions and file dispatch. The map library receives actions and file handlers;
it does not choose which modes or integrations exist. Launcher navigation requests
use `app/launcher/events.ts`.

Within `features/game/`:

| File | Responsibility |
| --- | --- |
| `session.ts` | Progression, guesses, scoring and session effects |
| `runtime.ts` | Renderer instances, maps, compass and live view settings |
| `input.ts` | Shortcuts, compass input and held-key cleanup |
| `deck.ts`, `round-preparation.ts` | Sampling, replacement locations, preparation and cancellation |
| `state.svelte.ts`, `ui.svelte.ts` | Game and UI state |
| `game-mode.svelte.ts` | Built-in mode contract and active mode |

`app/game/setup.ts` connects modes and plugins. Keep startup order: load data and
integrations, create the panorama, activate extensions, create maps, then attach
settings/input listeners and start the game. Learnable Meta startup failure must
not prevent a game.

Reuse existing contracts such as `GameMode` and map sources; register named
integrations in `app/`. Rendering depends on its own definitions, `platform/`
and shared types, not application shells or feature state. Import implementations
directly, without forwarding barrels. Keep feature-specific code out of shared
folders. Use type-only imports where appropriate; importing map configuration
must not load MapLibre or create a renderer.

Settings and defaults live with their features; themes and accents live in
`styles/theme.ts`. Reusable controls own their CSS, feature styles stay with
features and launcher layouts stay in `app/launcher/`. Preserve the global CSS
order in `app/app.css`. Plugin select, range, icon-button and spinner styles are
loaded by `app/bootstrap.ts` for every window. Keep their classes and asset paths
stable.

Importing `features/settings/store.svelte.ts` loads preferences and applies the
theme. Its setup function synchronizes desktop/storage events. Preserve that timing.
Keep additional-plugin state mounted across Core/Additional tab changes so drafts,
catalog state and pending actions survive navigation. Preserve other page drafts too.

## Backend and compatibility

Keep map storage in `internal/backend`: construction in `backend.go`, data paths
in `config.go`, routes in `routes.go`, sync in `sync.go`, index validation in
`manifest.go` and file operations in `storage.go`, `folders.go`, `paths.go`,
`sampling.go` and `export.go`.

Map integrations use `pluginhost.Host`. `WithLibrary` access is valid only inside
its callback. Preserve locking, atomic writes, rollback and cancellation.
Sync publishes against the latest library state so concurrent edits survive.
Map Making App downloads use at most ten concurrent requests. Failed downloads
retain the last good file; launcher names and folders can override synced ones.

`internal/pluginmanager` owns catalog fetching, installs/removal, enabled state,
settings, validation and checksums. Keep service names, public methods, JSON fields,
limits and validation stable. Moving a Go service package changes its Wails binding
IDs: regenerate bindings and rebuild both sides together. Built-in frontend
features belong in `features/`; their Go services belong directly under `internal/`.

Released clients fetch the plugin catalog directly from GitHub `main`.
Paths, IDs, API version and checksum format are compatibility requirements;
see the [plugin guide](../plugins/README.md).

Country Streak classifies coordinates in the renderer using bundled Natural Earth
1:50m boundaries, with no reverse-geocoding request. Points outside all polygons
resolve to the nearest country edge. Flags use `/flags/<ISO_A2>.svg`.

## File formats

### Maps

Imports accept an array or an object containing `customCoordinates`:

```json
[
  { "lat": 48.8584, "lng": 2.2945, "heading": 0, "pitch": 0, "zoom": 1 }
]
```

Coordinates must be finite numbers. `panoid` (or `panoId`), heading, pitch and
zoom are optional. Map Making App entries may put coordinates under `location`;
their flags control whether to skip an entry and whether its panorama ID is used.
Keep frontend import and backend sampling interpretation consistent.

`maps/maps.json` is the authoritative library index. Files added or renamed
outside the app are not reconciled. Export includes map JSON and folder structure,
excluding sync credentials and internal metadata.

The first launch with no `maps/` directory creates a library containing
**A Generated World**. Later launches open the existing library, even if it is
empty. The bundled gzip contains the original [global map JSON from
ohne-b/geoguessr-maps](https://github.com/ohne-b/geoguessr-maps/blob/a5a4df95806ecc943c19a67ccfc3bf054c3199a8/maps/global/global.json).
The installed file wraps that array in `customCoordinates` so its attribution
travels with exports. The map was generated with [Vali](https://github.com/slashP/Vali)
and includes road metadata from [OpenStreetMap contributors](https://www.openstreetmap.org/copyright).

### Challenges

`.ohne` v1 is UTF-8 JSON, limited to 5 MiB and 10,000 rounds:

```json
{
  "format": "ohneguessr.challenge",
  "version": 1,
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "mapName": "A Community World",
  "rules": { "movement": "moving", "timerSeconds": null, "scoreScaleKm": 14916.862 },
  "rounds": [{
    "lat": 48.8584,
    "lng": 2.2945,
    "panoId": "...",
    "heading": 120,
    "pitch": 0,
    "zoom": 1,
    "challengerGuess": { "lat": 48.86, "lng": 2.31 }
  }]
}
```

Rounds are ordered and rules are locked during play. Scores and distances are
recalculated from guesses; `challengerGuess: null` means a timeout. Version 1 uses
Google Street View, preferring panorama IDs with coordinates as fallback.

## Tests

Frontend tests live in `frontend/test/*.test.ts`, with flat `app-`, `game-`,
`maps-`, `feature-` or `plugin-` names. They import source through `@/`, such as
`@/features/game/deck.js`. Vitest also runs `plugins/<id>/*.test.js`.

Go tests live beside their packages. Reuse `internal/plugintest` where it fits;
do not export internals just to test from a central folder. Sampling benchmarks:
`go test ./internal/backend -run '^$' -bench BenchmarkSampleMapLocations -benchmem`.

## Release scripts

The Windows NSIS installer uses a per-user writable folder and records
`InstallLocation` in its existing HKCU uninstall key. Upgrades also recognise the
`DisplayIcon` path written by older installers and keep that location. The Wails
updater replaces the running executable in place; keep its signed binary payload
and manifest compatible with released clients. Uninstall removes only managed
app files, never the selected directory's other contents or the AppData folder.
Setup refuses elevated launches so its write check matches normal app permissions.
Run `build/windows/nsis/test-installer.ps1` from an unelevated PowerShell session
to check setup and upgrades with temporary payloads and unique test registry keys.
On an elevated runner it checks rejection before any installation instead and
reports the path tests as skipped. Artwork is generated from `build/appicon.png`
during packaging.

[release.yml](../.github/workflows/release.yml) owns job order, runners, versions,
artifact names, secrets and uploads. It checks out the requested tag. Scripts
run from the repository root with these workflow inputs:

| Script | Inputs | Output |
| --- | --- | --- |
| `build/linux/package-release.sh` | `bin/OhneGuessr`, `RELEASE_VERSION`, `APPIMAGE_NAME`, `DEB_NAME`, `LINUXDEPLOY_SHA256`, `GITHUB_WORKSPACE` | Staged Debian/AppDir trees and verified DEB/AppImage in `release/` |
| `build/linux/smoke-release.sh` | Downloaded packages, `RELEASE_VERSION`, `APPIMAGE_NAME`, `DEB_NAME`, `GITHUB_WORKSPACE`, fresh Linux runner | DEB upgrade checks and AppImage launch check |
| `build/darwin/package-release.sh` | Signed universal app, `DMG_NAME`, `UPDATE_NAME`, `RUNNER_TEMP` | Verified DMG and updater archive in `release/` |
| `build/release/sign.ps1` | Artifacts, `RELEASE_TAG`, `RELEASE_VERSION`, `SETUP_NAME`, `PORTABLE_NAME`, `MAC_UPDATE_NAME`, `DEB_NAME`, `RUNNER_TEMP`, updater key pair; PowerShell 7 and OpenSSL | Signed digests in `latest.json` and `SHA256SUMS.txt` |
| `build/release/validate.sh` | Completed `release/`, `RELEASE_VERSION`, Bash and jq | Exact artifact-set and Linux updater metadata checks |

The workflow gets `UPDATE_PRIVATE_KEY` from its secret and checks it against
`UPDATE_PUBLIC_KEY`. Keep legacy setup/portable manifest fields. Shell scripts
use LF through `.gitattributes` and run explicitly with Bash.
