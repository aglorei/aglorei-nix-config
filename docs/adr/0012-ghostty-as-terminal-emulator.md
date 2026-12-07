<!-- markdownlint-disable MD013 -->
# 0012. Use Ghostty as the terminal emulator

- **Status:** Accepted
- **Date:** 2026-12-07

## Context

WezTerm was the terminal on both `armin` and macOS. Its config only set colors, a font, opacity, and blur; tabs and splits come from tmux, so WezTerm's built-in multiplexer and Lua scripting went unused. WezTerm has had no stable release since early 2024, only nightly builds. Adopting the Noir theme ([ADR 0013](0013-noir-theme.md)) meant rewriting the terminal colors anyway.

## Decision

Replace WezTerm with [Ghostty](https://ghostty.org), configured through home-manager's `programs.ghostty` in [`modules/home/dev/terminal.nix`](../../modules/home/dev/terminal.nix) so the config is shared with macOS. Hyprland's `$terminal` launches it. tmux stays the multiplexer. COSMIC Terminal is excluded from the COSMIC session (`environment.cosmic.excludePackages`) so there is one terminal to theme and maintain.

- On Linux the package comes from nixpkgs. nixpkgs' `ghostty` builds only on Linux, so on macOS `package = null` and the app is installed outside Nix, as WezTerm was.
- The Noir theme is a vendored file linked to `~/.config/ghostty/themes/Noir`.

## Alternatives considered

- **Staying on WezTerm:** works, but stalled releases and nothing in the config that depends on it.
- **Alacritty:** minimal and stable, and also leans on tmux, but has no ligatures or inline image protocol.
- **Kitty:** capable, but its tabs, layouts, and remote control overlap with tmux, and its config conventions are idiosyncratic.
- **Foot:** fast and Wayland-native, but Linux-only, which would mean two terminals and two configs.

## Consequences

- Terminal config is Nix rather than a copied Lua file; Ghostty validates it when home-manager writes it.
- macOS needs Ghostty installed by hand (`brew install --cask ghostty`); see the [macOS guide](../guides/macos-setup.md).
- COSMIC's built-in terminal shortcut targets `cosmic-term`, so `Super+T` is rebound to Ghostty by hand in COSMIC Settings ([guide](../guides/cosmic-noir-theme.md)).
- tmux sets `terminal-features` for `xterm-ghostty` so 24-bit colors pass through.
