<!-- markdownlint-disable MD013 -->
# release-please

## What it is

**release-please** is a Google tool, run here as a GitHub Action, that turns [Conventional Commits](https://www.conventionalcommits.org/) on the default branch into a changelog and version numbers. Instead of releasing on every merge, it keeps one **release pull request** open and rewrites it after each push: the proposed `CHANGELOG.md` entry and the next version. Merging that pull request tags the commit and publishes a GitHub release.

The version comes from commit types: a breaking change bumps the major version, `feat` the minor, and any other visible type the patch. Each release takes only the largest of these bumps, however many commits it contains. The current version lives in a **manifest** (`.release-please-manifest.json`).

## How this repo uses it

[`.github/workflows/release.yml`](../../.github/workflows/release.yml) runs it after every successful build of a push to `main` ([ADR 0019](../adr/0019-build-armin-in-ci-and-publish-from-workflow-run.md)), using [`release-please-config.json`](../../release-please-config.json). The `simple` release type only maintains [`CHANGELOG.md`](../../CHANGELOG.md) and the version in [`.release-please-manifest.json`](../../.release-please-manifest.json); there's no package to publish.

| Commit type | In the changelog |
| --- | --- |
| `feat` | Features |
| `fix` | Bug Fixes |
| `perf` | Performance Improvements |
| `deps` | Dependencies (Dependabot's flake input and action bumps) |
| `revert` | Reverts |
| `chore`, `docs`, `style`, `refactor`, `test`, `build`, `ci` | Hidden |

A squash commit can carry several entries: release-please splits the body on blank lines followed by a type prefix. Merge with the default squash body (no `--body`) to keep them. Rationale and deviations from the defaults: [ADR 0017](../adr/0017-release-please-and-dependabot-flake-updates.md).

## Further reading

- [release-please README](https://github.com/googleapis/release-please): strategies, versioning, and how commits are parsed.
- [Manifest releaser](https://github.com/googleapis/release-please/blob/main/docs/manifest-releaser.md): every `release-please-config.json` option.
- [release-please-action](https://github.com/googleapis/release-please-action): action inputs and outputs.
