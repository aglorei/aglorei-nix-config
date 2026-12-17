<!-- markdownlint-disable MD013 -->
# 0021. Summarize each release's package changes with Copilot

- **Status:** Accepted
- **Date:** 2026-12-17

## Context

Dependabot's pull requests and the changelog record which flake inputs moved, not which packages changed or whether any change needs attention ([ADR 0017](0017-release-please-and-dependabot-flake-updates.md), #45). One nixpkgs bump can change dozens to hundreds of packages, almost all of them libraries that need no action.

[ADR 0019](0019-build-armin-in-ci-and-publish-from-workflow-run.md) attaches `armin-closure-<version>.txt` (every package in armin's closure) to each release, and every build of `main` uploads the same manifest. Diffing the two gives the exact package changes since the last release. Deciding which of them matter means reading upstream release notes, which is the part worth automating.

## Decision

[`release.yml`](../../.github/workflows/release.yml) keeps a summary comment on the open release pull request, then copies it into the release notes:

1. **`package-diff`** finds the open release pull request by its `autorelease: pending` label. It diffs this build's manifest against the latest release's with an inline `awk` script: one row per package whose versions changed, added, or removed. It skips everything else when the diff's hash already appears in the bot's comment.
2. **`summarize`** runs [Copilot CLI](../concepts/copilot-cli-in-actions.md) with an inline prompt against the diff and a checkout of the commit. Copilot may only read files and fetch URLs (`--allow-tool=read --allow-tool=url`). It writes a short "what matters" summary and links upstream notes.
3. **`comment`** creates or edits a single comment by `github-actions[bot]` on the release pull request, holding the summary plus the full table in a collapsed section. A hidden `<!-- release-summary diff=<sha256> -->` line identifies the comment and records the diff it covers.
4. **`publish`**, once the release exists, appends that comment to the release notes. The marker line stays in the notes, so it happens once.

Copilot authenticates with `GITHUB_TOKEN` and the `copilot-requests: write` permission. GitHub documents that path for organization-owned repositories, where the organization pays. If it doesn't work for this personal repository, a fine-grained PAT with only the "Copilot Requests" permission goes in the `COPILOT_GITHUB_TOKEN` secret, and the workflow prefers it. Requests are then billed to that account's Copilot plan.

## Alternatives considered

- **Diff on every Dependabot pull request instead:** it would run once per input bump, and the summaries would be scattered across pull requests that are merged one at a time. The release pull request already collects everything since the last release, which is the unit worth reading. A deterministic diff on Dependabot pull requests (no Copilot) could still be useful; it is tracked in #59.
- **`nvd diff` or `nix store diff-closures`:** both need the old closure in the store. The manifest from the release is about 15 KB and is already published.
- **A wiki page per release:** another place to look, and the wiki is disabled. The pull request is what gets reviewed before release, and the release notes are where the result is kept.
- **A script or prompt file in the repository:** the logic is used only here; it stays inline until something else needs it.
- **Let Copilot run shell commands or write files:** not needed for reading release notes, and it would widen what injected text in a fetched page could do.

## Consequences

- Each release from the first one with a manifest baseline (after v1.1.0) gets a "What matters in this release" section and a package table. Until then, `package-diff` logs a notice and stops.
- Copilot reads arbitrary web pages, so its output is untrusted. The job that runs it has only `contents: read` and `copilot-requests: write`, the comment job escapes `@` handles, and the summary is a draft to read before merging the release pull request. Its claims can be wrong; the linked upstream notes are the source of truth.
- Comments and release notes are looked up only when written by `github-actions[bot]`, so anyone else's comment carrying the marker is ignored.
- Copilot runs at most once per distinct diff, plus once per release. Merges that don't change packages cost nothing.
- The package table can't exceed GitHub's comment size limit. Past about 60,000 characters the comment links to the run's job summary instead.
