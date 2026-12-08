<!-- markdownlint-disable MD013 -->
# home-manager modules

User-level configuration, exported from the flake as `outputs.homeModules.<name>`.

## The portability boundary

| Module | Runs on | Contents |
|---|---|---|
| [`dev/`](dev/default.nix) | Linux **and** macOS | Shell (zsh, oh-my-zsh, starship, zoxide), git/gpg/ssh, Neovim (LazyVim), tmux, CLI/TUI tools (including Claude Code) and their configs |
| [`desktop/`](desktop/default.nix) | Linux only | Hyprland user settings, Noctalia shell, Noir GTK icons, GUI apps (Ghostty, Zen, chat clients, LibreOffice, mpv) and default apps |

`dev/` is the long-lived asset: it is what makes the work MacBook and `armin` feel the same in a terminal. Anything that only makes sense on Linux goes in `desktop/` or behind `pkgs.stdenv.hostPlatform.isLinux`. CI evaluates the macOS profile to catch leaks. Rationale: [ADR 0003](../../docs/adr/0003-portable-dev-profile.md).

## Layout of `dev/`

| File | Contents |
|---|---|
| [`packages.nix`](dev/packages.nix) | CLI tools that are installed without configuration |
| [`shell.nix`](dev/shell.nix) | zsh (with Noir highlighting and `LS_COLORS`), aliases, oh-my-zsh, starship prompt, fzf, zoxide |
| [`git.nix`](dev/git.nix) | git identity and signing, gpg-agent, ssh, gh CLI (also git's credential helper for GitHub) |
| [`editor.nix`](dev/editor.nix) | Neovim and the LazyVim config in [`assets/nvim/`](dev/assets/nvim) |
| [`terminal.nix`](dev/terminal.nix) | tmux, Ghostty, and the Mononoki Nerd Font |
| [`monitor.nix`](dev/monitor.nix) | btop and fastfetch with their Noir configs |
| [`theme/palette.nix`](dev/theme/palette.nix) | Noir colors for configs written in Nix |
| [`assets/`](dev/assets) | Plain config files deployed as-is (Lua, TOML, themes) |

## How it is applied

- **On `armin`**: home-manager runs as a NixOS module, so `nixos-rebuild switch` updates system and home together, and a rollback covers both.
- **On macOS**: standalone home-manager (`home-manager switch --flake`). See [the macOS guide](../../docs/guides/macos-setup.md).
