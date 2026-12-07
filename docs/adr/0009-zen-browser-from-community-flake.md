<!-- markdownlint-disable MD013 -->
# 0009. Use Zen as the default browser, packaged by a community flake

- **Status:** Accepted
- **Date:** 2026-12-06

## Context

Zen is a Firefox-based browser. It is not packaged in nixpkgs (neither 26.11 nor unstable), so installing it means relying on packaging from outside nixpkgs. Every input before this one comes from NixOS, nix-community, or a vendor; this would be the first maintained by an individual.

## Decision

Add [`0xc000022070/zen-browser-flake`](https://github.com/0xc000022070/zen-browser-flake) as a flake input and use its home-manager module (`programs.zen-browser`) with the **beta** variant in [`modules/home/desktop/default.nix`](../../modules/home/desktop/default.nix), set as the default browser. Firefox is removed.

- The beta package downloads Zen's official GitHub release builds, checked against hashes the flake pins; `flake.lock` pins the flake itself, so updates arrive only with `nix flake update`.
- The input follows our `nixpkgs-unstable` (upstream's recommendation, since Zen tracks the latest Firefox) and our `home-manager`.
- The module is built on home-manager's Firefox module, so policies, extensions, and settings can be declared later with the same options.

## Alternatives considered

- **Flatpak from Flathub:** published by the Zen team and sandboxed, but installed and updated outside Nix, so it is not declared, pinned, or rolled back with a generation, and it needs Flatpak enabled system-wide.
- **The flake's twilight variant:** nightly builds re-hosted in the flake maintainer's repository instead of Zen's, which adds trust in that maintainer's builds rather than only their packaging.
- **Staying on Firefox:** fully in nixpkgs, but not the browser wanted.

## Consequences

- The packaging (wrapper, module, pinned hashes) is reviewed by one maintainer rather than nixpkgs. Review the input's changes when updating it.
- If the flake is abandoned or Zen lands in nixpkgs, switch to the nixpkgs package and supersede this ADR.
- `setAsDefaultBrowser` makes home-manager own `~/.config/mimeapps.list`; per-app default changes made in a desktop's settings will conflict with it and should be declared in Nix instead.
- Zen is Linux-only here; the macOS profile does not install a browser.
