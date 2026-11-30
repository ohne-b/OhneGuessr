# Writing plugins

For installing plugins, see the [user guide](../docs/usage.md#additional-plugins).
For contribution and review requirements, see [Contributing](../docs/CONTRIBUTING.md).

Each downloadable plugin lives in `plugins/<id>/`. It has a `manifest.json`,
TypeScript source in `src/index.ts` and a generated `index.js`. The module
default-exports `activate(api)`; the API is defined in
[types/ohneguessr.d.ts](types/ohneguessr.d.ts).

Use the API's shared game-window and HUD controls. Plugins run as trusted code
with browser API, DOM and game access; they are not sandboxed. Keep credentials
out of source and manifests.

After editing source or a manifest, run from the repository root:

```powershell
npm --prefix plugins run build
npm --prefix plugins run check
npm --prefix frontend test
```

Commit the generated entry points and `registry.json` with the source. Build
updates the registry checksums; check verifies types and generated files.
Tests belong beside their plugin as `*.test.js` and run with the frontend suite.

Released clients download `registry.json`, `<id>/manifest.json` and
`<id>/index.js` directly from this directory on GitHub `main`. Preserve those
paths, plugin IDs, API version and checksum format. Merging catalog changes
affects released clients without an application release.

Built-in modes and sync integrations live in `frontend/src/features/` with Go
services under `internal/`. The downloadable-plugin host lives in
`frontend/src/extensions/`; shared UI lives in `frontend/src/components/`.
