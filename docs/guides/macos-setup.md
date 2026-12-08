<!-- markdownlint-disable MD013 -->
# Set up macOS

macOS hosts get only the portable dev profile ([ADR 0003](../adr/0003-portable-dev-profile.md)), applied with standalone home-manager. Nix must already be installed.

## Switch a Mac from aglorei-dotfiles

1. Clone this repo and preview the result without activating it:

   ```sh
   nix run home-manager/release-26.11 -- build --flake .#aglorei@macbookpro
   nix store diff-closures ~/.local/state/nix/profiles/home-manager ./result
   ```

2. Activate it. `-b backup` renames files that home-manager now manages (such as `~/.config/gh/config.yml` and `~/.config/ghostty/config`) to `*.backup` instead of failing; home-manager has no long form of this option.

   ```sh
   nix run home-manager/release-26.11 -- switch -b backup --flake .#aglorei@macbookpro
   ```

   Compare any `*.backup` files with their replacements, then delete them.

3. Check the essentials: a new shell shows the starship prompt, `nvim` starts LazyVim, `git log --show-signature` shows a valid signature on a new commit, and `tmux` loads its config.

To go back, run the same `switch` command from the `aglorei-dotfiles` checkout; home-manager generations are interchangeable.

## Differences from armin

- Ghostty is installed outside Nix on macOS (`brew install --cask ghostty`); only its config comes from this repo.
- `pinentry-curses` is used for GPG; it needs an interactive terminal, so pre-cache the passphrase (`echo "test" | gpg --clearsign`) before signing commits from tools without a TTY.
- `home.stateVersion` stays `25.05`, matching the original deployment.

## Adding another Mac

Add an entry to `homeConfigurations` in [`flake.nix`](../../flake.nix) pointing at a new `home/<user>/<host>.nix` that imports `outputs.homeModules.dev` and sets `home.username`, `home.homeDirectory`, and `home.stateVersion`.

For a Mac that isn't mine (a different username, or an employer's machine), don't add an entry; use the [portable setup](portable-setup.md) instead.
