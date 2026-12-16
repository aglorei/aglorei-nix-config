<!-- markdownlint-disable MD013 -->
# GitHub Actions `workflow_run`

## What it is

`workflow_run` is a GitHub Actions trigger that starts one workflow when another is requested or completes. The triggered workflow always runs from the **default branch's** copy of its file, with the token permissions that file declares. That's true even when the run that triggered it came from a pull request.

This makes it a common way to split privileges. An unprivileged workflow does the untrusted work (building pull request code), and a privileged one acts on the results. It's also a well-known way to get hacked (a "pwn request"): if the privileged workflow checks out, runs, or trusts artifacts from a pull request's run, it hands write access to whoever opened that pull request.

The event payload (`github.event.workflow_run`) describes the triggering run: its `event` (`push`, `pull_request`, `schedule`), `head_branch`, `head_sha`, `head_repository`, `conclusion`, and `id`. The `branches` filter matches `head_branch` by **name** only, so a fork's branch called `main` matches too.

## How this repo uses it

[`build.yml`](../../.github/workflows/build.yml) lints, evaluates, and builds on pull requests, pushes, and a schedule, with a read-only token. [`release.yml`](../../.github/workflows/release.yml) runs when `build` completes, and does real work only when the triggering run:

| Field | Required value | Why |
| --- | --- | --- |
| `conclusion` | `success` | No release from a broken build |
| `event` | `push` | Pull request and scheduled runs are never published |
| `head_branch` | `main` | Only main's builds are release candidates |
| `head_repository.full_name` | This repository | A fork's `main` matches the `branches` filter |

It then runs release-please and attaches artifacts from that run (`gh run download <id>`) to the release whose tag points at `head_sha`. Rationale: [ADR 0019](../adr/0019-build-armin-in-ci-and-publish-from-workflow-run.md).

## Further reading

- [`workflow_run` event](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#workflow_run): trigger reference and payload.
- [Keeping your GitHub Actions and workflows secure: preventing pwn requests](https://securitylab.github.com/resources/github-actions-preventing-pwn-requests/): GitHub Security Lab on the privileged-workflow pattern and its pitfalls.
