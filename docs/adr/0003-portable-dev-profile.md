<!-- markdownlint-disable MD013 -->
# 0003. Share a portable dev profile between NixOS and macOS

- **Status:** Accepted
- **Date:** 2026-12-04

## Context

Work will keep me on a MacBook; personal use moves to `armin`. What has to feel identical on both is the terminal: shell, prompt, Neovim (LazyVim), tmux, git/gpg, and CLI/TUI tools. The desktop (compositor, bar, GUI apps) only exists on Linux. The toolchain itself is expected to change over time.

There are two ways to run home-manager on NixOS: as a NixOS module (applied by `nixos-rebuild`) or standalone (applied by `home-manager switch`). macOS only has the standalone option without adopting nix-darwin.

## Decision

Split user configuration into two home-manager modules in [`modules/home/`](../../modules/home/README.md):

- **`dev/`**: portable; must evaluate on Linux and macOS. Platform differences (for example the `ls` color flag, the pinentry program) are handled with `pkgs.stdenv.hostPlatform` checks inside the module.
- **`desktop/`**: Linux only.

On `armin`, home-manager runs **as a NixOS module**. On macOS it stays **standalone**. Both import the same `dev/`.

CI evaluates the macOS home configuration on every change so Linux-only settings can't leak into `dev/` unnoticed.

## Alternatives considered

- **Standalone home-manager on `armin` too:** same workflow as the Mac, but two independent generations to roll back, and a system change and the home change it depends on can't land atomically.
- **One combined module with platform checks everywhere:** fewer files, but the boundary becomes invisible and easy to break.
- **nix-darwin on the Mac:** manages macOS system settings too, but the work machine's system is not mine to manage.

## Consequences

- On `armin`, `sudo nixos-rebuild switch --flake .#armin` updates system and home together, and one rollback covers both.
- Changes to `dev/` must be checked on both platforms; CI covers evaluation, not runtime behavior.
- macOS hosts keep using `home-manager switch`, so the two hosts have different apply commands.
