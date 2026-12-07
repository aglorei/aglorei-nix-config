<!-- markdownlint-disable MD013 -->
# 0013. Theme the desktop and tools with Noir, vendored, with a red for errors

- **Status:** Accepted
- **Date:** 2026-12-07

## Context

The goal is one color theme across COSMIC, Noctalia, and the tools used in both sessions (Ghostty, Neovim, tmux, starship, btop, bat, Zen), replacing a mix of Kanagawa and defaults, while keeping Mononoki as the font. [atraxsrc/cosmic-noir-theme](https://github.com/atraxsrc/cosmic-noir-theme) (MIT) provides a charcoal, sage, and orange palette with ready-made files for most of these. It is one person's repository, around 100 MB because of wallpapers, changes almost daily, and installs by copying files into `~/.config` with shell scripts. Its palette has no red: errors share the orange accent and are told apart only by weight.

## Decision

- **Vendor, don't depend.** The four files used (Ghostty, Neovim, btop, and bat themes) are copied into [`modules/home/dev/assets/`](../../modules/home/dev/assets) next to each tool's other config, each with a header naming the upstream commit and license. Updates are deliberate copies.
- **One palette in Nix.** [`modules/home/dev/theme/palette.nix`](../../modules/home/dev/theme/palette.nix) holds the colors for configs written in Nix (starship's palette, Noctalia's custom palette). Static files such as `tmux.conf` repeat the hex values with a pointer to it.
- **Add a muted red.** `#CC6B63` (5:1 on the background) takes the error and ANSI red slots in Ghostty, Neovim, starship, and Noctalia, so errors and deletions differ from the accent by hue. The vendored Ghostty and Neovim files carry this as a marked local change.
- **Icons** come from the Cosmic-Noir-Dark release of [atraxsrc/cosmic-icon-themes](https://github.com/atraxsrc/cosmic-icon-themes) (GPL-3.0), fetched with a pinned hash in [`modules/home/desktop/theme.nix`](../../modules/home/desktop/theme.nix) and set as the GTK icon theme.
- **Zen** force-installs the Noir add-on from addons.mozilla.org through its policies.
- **COSMIC** is themed by a one-time import in its Settings ([guide](../guides/cosmic-noir-theme.md)), not from Nix.

## Alternatives considered

- **The theme repository as a flake input:** updates through `nix flake update`, but each bump downloads about 100 MB and can change the look without review.
- **cosmic-manager for COSMIC:** declares COSMIC's theme in Nix, but adds another community input, and changes made in COSMIC Settings would be overwritten on the next switch.
- **Pure Noir without red:** faithful to upstream, but diagnostics, failed commands, and diff deletions would blend with the accent.

## Consequences

- Upstream fixes don't arrive automatically; re-copy the files and reapply the red when wanted.
- COSMIC's appearance lives in `~/.config/cosmic`, outside this repo. It survives reboots because `/home` is not wiped, but a reinstall needs the guide again.
- Noctalia's font follows fontconfig's sans-serif default (Mononoki), so changing that default changes the bar too.
