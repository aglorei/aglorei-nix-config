<!-- markdownlint-disable MD013 -->
# 0017. Generate a changelog with release-please and update flake inputs with Dependabot

- **Status:** Accepted
- **Date:** 2026-12-14

## Context

Flake inputs were updated by hand (`nix flake update`, rebuild, commit `chore: Update flake lock file`, as in #15 and #36). The commit didn't record which inputs moved, and nothing produced a changelog, so "what changed on my machine this week?" meant reading `flake.lock` diffs. Dependabot gained a `nix` ecosystem in April 2026: it opens a pull request per outdated `flake.lock` input and keeps each input on the branch it already tracks.

This repository is also meant to be the model that other aglorei repositories copy, so the setup should stay close to upstream defaults, and every deviation should be explained.

## Decision

**Dependabot** ([`.github/dependabot.yml`](../../.github/dependabot.yml)) checks `flake.lock` weekly with the `nix` ecosystem, one pull request per input (no `groups`). Both ecosystems (`nix`, `github-actions`) use `commit-message.prefix: deps`, so each squash-merged bump is a `deps: Bump <input> from <old> to <new>` commit.

**release-please** ([`.github/workflows/release.yml`](../../.github/workflows/release.yml)) runs on every push to `main` and keeps one release pull request open that collects the changelog for the next version. The `simple` release type tracks the version in [`.release-please-manifest.json`](../../.release-please-manifest.json) and writes [`CHANGELOG.md`](../../CHANGELOG.md). Each release takes one bump, set by its most significant commit (breaking change: major; `feat`: minor; any other visible type: patch), so pending `deps` commits alone make the next release a patch, however many there are. A release happens only when that pull request is merged by hand.

Deviations from release-please's out-of-the-box behavior:

| Setting | Default | Here | Why |
| --- | --- | --- | --- |
| `changelog-sections` | Visible: `feat`, `fix`, `perf`, `revert`. Hidden: `chore`, `docs`, `style`, `refactor`, `test`, `build`, `ci`. `deps` is in neither list, so `deps` commits are dropped entirely. | Defaults plus a visible `deps` section titled "Dependencies" | Without it, Dependabot bumps never reach the changelog or trigger a release. The setting replaces the default list rather than extending it, so [`release-please-config.json`](../../release-please-config.json) restates the defaults. |
| Config file and manifest | The action's `release-type` input alone, which allows no further customization | `release-please-config.json` and `.release-please-manifest.json` | Needed only to set `changelog-sections`. |
| `bootstrap-sha` | No prior release means the first release pull request covers all of history | Default | History was short (29 commits) and every title followed Conventional Commits. A repository with long or inconsistent history should set `bootstrap-sha` to start the changelog at a chosen commit. |
| `initial-version` | `1.0.0` | Default | Semantic versions carry no API meaning for a configuration repository. |

The workflow itself is stock. Pull requests that release-please opens with `GITHUB_TOKEN` trigger [`build`](../../.github/workflows/build.yml) like any other, but GitHub holds those runs until someone with write access approves them ([GitHub docs](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/trigger-a-workflow)). Release pull requests are merged by hand anyway, so approving the latest run is part of merging. Dependabot's pull requests run `build` without approval.

## Alternatives considered

- **A scheduled workflow that runs `nix flake update` and opens one pull request** (the original plan in #35): it could list per-package version changes in the commit, but it needed custom scripting. Package-level summaries are tracked as their own issue.
- **`DeterminateSystems/update-flake-lock`:** a single grouped pull request with no per-input changelog entries.
- **Grouping Dependabot's `nix` updates:** fewer pull requests, but one changelog entry for all inputs, and the grouped format for `nix` is undocumented.
- **A GitHub App or personal access token for release-please:** its pull requests would run CI without approval, at the cost of a secret to create and rotate.
- **Hiding `deps` or using `fix(deps)`:** hiding loses the record of what changed; `fix` puts dependency bumps under "Bug Fixes".

## Consequences

- Several Dependabot pull requests a week, each worth a local `nixos-rebuild build` before merging. See the [flake update guide](../guides/reviewing-flake-updates.md).
- The changelog records input revisions, not package versions; which packages changed still needs `nvd diff`.
- Lock updates alone produce patch releases, but they don't stack: ten Dependabot merges between releases still yield one patch bump. Releases are only cut when the release pull request is merged, so the cadence is a manual choice.
- Squash merges must keep the default commit body (no explicit `--body`), or multi-commit pull requests lose changelog entries.
- release-please needs "Allow GitHub Actions to create and approve pull requests". That setting, the Actions allow-list, and the code-owner approval gate ([`.github/CODEOWNERS`](../../.github/CODEOWNERS)) are repository settings managed outside this repository. Bot-authored pull requests (Dependabot, release-please) can be approved by the owner and merged normally; only the owner's own pull requests need `gh pr merge --squash --admin`.
- A manual `nix flake update` should be committed as `deps: Update flake inputs` (or one `deps: Bump` line per input) to stay in the changelog.
