<!-- markdownlint-disable MD013 -->
# 0002. Use NixOS as the Linux distribution

- **Status:** Accepted
- **Date:** 2026-12-04

## Context

A Framework Laptop 13 Pro replaces a MacBook as the personal daily driver. The candidates were Arch Linux (familiar from a long-lived VM: rolling releases, pacman, AUR) and NixOS. I already manage terminal tooling with home-manager and flakes across machines and value reproducible, reviewable configuration.

The hardware is very new (Panther Lake, released 2026), so recent kernels and firmware matter.

## Decision

Use NixOS 26.11, configured entirely from this flake. Track the stable `nixos-26.11` channel and reach into `nixos-unstable` per package (`pkgs.unstable.<name>`) when something newer is needed.

A clarification that shaped this choice: NixOS is **declarative and reproducible**, not strictly immutable. The system is rebuilt from code, and every rebuild is a bootable generation you can roll back to, but `/etc`, `/var`, and `/home` can still be changed by hand. Actual immutability is opted into separately ([ADR 0005](0005-root-impermanence.md)).

## Alternatives considered

- **Arch Linux:** fastest access to new kernels, huge wiki, familiar. But system state is imperative; there is no whole-system rollback, and the config would drift from what's written down.
- **Arch + standalone home-manager:** declarative dotfiles, imperative system. Gives up the main benefit: rolling back kernel, drivers, and services together from the boot menu.
- **Fedora Silverblue / other image-based distros:** immutable, but configuration is not code I can review and share with my macOS setup.

## Consequences

- New kernels are one line (`pkgs.linuxPackages_latest`) and roll back from the boot menu if they misbehave.
- **Friction with prebuilt binaries.** NixOS has no `/lib64/ld-linux-x86-64.so.2` or global `/usr/lib`, so binaries downloaded outside Nix often fail with "No such file or directory". Escape hatches, in order of preference:
  1. Package it in Nix (or use `nix shell nixpkgs#<pkg>`).
  2. `programs.nix-ld` (enabled in [`base.nix`](../../modules/nixos/base.nix)): provides a dynamic linker for arbitrary binaries, which covers LazyVim's Mason-installed language servers and most vendor CLIs.
  3. Per-project `nix develop` shells for language toolchains.
  4. `buildFHSEnv`, Flatpak, or distrobox for stubborn proprietary software.
- The first weeks involve learning the Nix language and module system; [Nix flakes and generations](../concepts/nix-flakes-and-generations.md) covers the core ideas.
