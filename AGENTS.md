# Agent instructions

Read [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) before planning, editing, testing
or reviewing. It covers workflow, privacy, validation, PRs and release boundaries
for people and agents.

Read the relevant sections of [Architecture and file formats](docs/architecture.md)
before changing code. Preserve its existing ownership, compatibility and state
contracts; keep technical details there rather than duplicating them here.

Use one implementation agent when requested. Independent review uses a separate
read-only reviewer; pass them the goal, acceptance criteria, final revision and
actual validation evidence, together with the contributor instructions.

Keep README small: a short product introduction, setup links and required credits.
Do not add clutter. New features and routine fixes do not need README entries;
change it only when essential setup or usage changes. Put user guides in `docs/`,
release notes in CHANGELOG and technical contracts in `docs/architecture.md`.
Write plainly. Leave out marketing copy, roadmaps, status reports, exhaustive
control lists and repeated descriptions of the UI.

Keep this entry point short. Do not create alternate instruction files or planning
documents. Final handoffs state what changed, what was tested and independently
reviewed, remaining limitations, the PR link, and what was committed, merged,
released or deployed.
