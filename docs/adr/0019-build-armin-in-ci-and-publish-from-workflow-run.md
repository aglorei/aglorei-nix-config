<!-- markdownlint-disable MD013 -->
# 0019. Build armin in CI and publish release assets from a `workflow_run` handoff

- **Status:** Accepted
- **Date:** 2026-12-16

## Context

CI ran `nix flake check`, which evaluates armin but never builds it, so broken packages or failed derivations only surfaced during a rebuild on the laptop (#9). Dependabot merges a stream of `flake.lock` bumps that CI couldn't vouch for.

Releases should also carry build outputs: the installer ISO and a record of which packages were in that release, so the next release can be compared against it (#45). armin's closure is 21.8 GiB across about 2,450 store paths, so the closure itself can't be a release asset (the cap is 2 GiB per file). A sorted list of `name-version` lines is about 50 KB.

[ADR 0017](0017-release-please-and-dependabot-flake-updates.md) ran release-please in a stock workflow on every push to `main`. Releases created with `GITHUB_TOKEN` don't trigger `release` events in other workflows, so anything that attaches files has to run in the same workflow as release-please, or be chained to the build some other way.

## Decision

**[`build.yml`](../../.github/workflows/build.yml) builds `.#nixosConfigurations.armin.config.system.build.toplevel`** in a `nix-build-armin` job on pull requests, pushes to `main`, and the weekly schedule, once `nix-flake-check` has passed. A newer push to a pull request cancels that pull request's older run; pushes to `main` are never cancelled. The job writes the closure manifest (`nix path-info --recursive`, store hashes stripped, sorted) and uploads it as the `armin-closure` artifact for seven days. `build.yml` is read-only on every trigger.

**[`release.yml`](../../.github/workflows/release.yml) runs on `workflow_run`** when `build` completes, instead of on `push`. GitHub always runs the default branch's copy of a `workflow_run` workflow, so a pull request can't change what runs with write permissions. Every job is gated on a successful run of a `push` event, from `main`, in this repository. The `branches` filter alone matches by name, so a fork's own `main` would otherwise pass. The workflow runs release-please as before, then a `publish` job.

**`publish` is keyed on the commit, not on release-please's `release_created` output.** It looks for a release whose tag points at the commit the triggering build ran on. If that release lacks `armin-closure-<version>.txt`, it downloads the artifact from that build run and uploads it. Asset names follow the common `<name>-<version>[-<platform>].<ext>` pattern, with the version taken from the tag minus its `v` (`armin-closure-1.1.0.txt`). Running it twice is harmless, and back-to-back pushes can't attach one commit's files to another commit's release.

## Alternatives considered

- **release-please, build, and publish all in one `build.yml`:** fewer files, and fork pull requests already get a read-only token and no secrets, so it would have been secure. But write-capable jobs would sit in a file that pull requests run from their own copy. Getting one `if:` wrong would expose them, and `workflow_run` rules that out by construction.
- **Building again in `release.yml` on `push`, with a reusable workflow shared with `build.yml`:** the same files in one run without a handoff, but a third workflow file, and `release.yml` would keep its write permissions in a workflow triggered by `push`.
- **Publishing on `release_created`:** that output is true in only one run. If that run's build artifacts were from a different commit, or the run failed partway, nothing would retry.
- **Freeing runner disk up front:** not needed. GitHub documents 14 GB of disk, but the first build (December 2026) started with 87 GB free on a 145 GB root filesystem, used about 28 GB, and took about 10 minutes.

## Consequences

- Every Dependabot pull request gets a real build, and `nix-build-armin` can become a required status check. Renaming the job then means updating the ruleset.
- release-please only runs after a green build of `main`. A broken `main` holds back release pull request updates and releases until it's fixed. That's intended, but it's a change from ADR 0017.
- Changes to `release.yml` only take effect once merged, so they can't be tried on a pull request. Test with a throwaway release only when necessary.
- Each release gets an `armin-closure-<version>.txt` asset, which is the baseline for comparing packages between releases. v1.0.0, released before this, has none.
- A build of `main` takes much longer than the evaluation it replaces, so the release pull request updates minutes after a merge rather than seconds.
