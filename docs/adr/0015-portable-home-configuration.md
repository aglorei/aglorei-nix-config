<!-- markdownlint-disable MD013 -->
# 0015. Add a portable home configuration for machines that aren't mine

- **Status:** Accepted
- **Date:** 2026-12-08

## Context

The dev profile ([ADR 0003](0003-portable-dev-profile.md)) was applied through per-host configurations that hardcode the username, home directory, and my git identity. The work MacBook has a different username and an employer-assigned hostname, and its git identity is the employer's, not mine. home-manager refuses to activate when `$USER` differs from `home.username`. This repository is public, and that username and hostname should not be committed. More machines like this (other employers, shared or borrowed machines) are likely.

## Decision

Two tiers of home configuration:

- **My machines** (`armin`, `aglorei@macbookpro`): a file per host under [`home/aglorei/`](../../home/aglorei), with username and hostname in the repo. My git identity and signing live in [`home/aglorei/global.nix`](../../home/aglorei/global.nix), not in `modules/home/dev/`.
- **Any other machine:** one configuration, `homeConfigurations.portable` ([`home/portable.nix`](../../home/portable.nix)). Applied with `--impure`, it takes `home.username` and `home.homeDirectory` from `$USER` and `$HOME`, and the system from `builtins.currentSystem`, so one entry covers macOS and Linux on either architecture. Git identity and signing come from the machine's untracked `~/.config/git/config.local`. `home.stateVersion` is `25.05` for every machine using it, matching the work MacBook's existing deployment.

Under pure evaluation (CI, `nix flake check`) the environment is empty, so the configuration falls back to a placeholder user on `aarch64-darwin`.

## Alternatives considered

- **A committed configuration per machine:** pure and self-describing, but publishes the username and hostname of machines that aren't mine.
- **A private flake that imports `homeModules.dev`:** keeps everything pure and private, but adds a second repository and lock file to keep in sync.
- **An untracked local file read by the flake:** flakes only see tracked files, so this would need `path:` flake references and loses the git-tracked source.

## Consequences

- Every `build` or `switch` of `portable` needs `--impure`, and the attribute must be named (`--flake .#portable`), since it never matches `user@hostname`.
- The configuration builds for whoever runs it; nothing in the repo records which machines use it.
- CI only evaluates the placeholder, so problems that depend on the real user or platform show up at `switch` time.
- A machine first set up with a newer release still gets `stateVersion` `25.05`; that only keeps older defaults for the few options that depend on it.
- Per-machine settings (identity, SSH hosts) belong in `~/.config/git/config.local` and `~/.ssh/config.local`, never in this repository. See the [portable setup guide](../guides/portable-setup.md).
