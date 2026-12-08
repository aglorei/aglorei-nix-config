<!-- markdownlint-disable MD013 -->
# Set up a portable machine

Use the `portable` configuration on any machine that isn't one of mine by name (a work laptop, a shared box): any user, macOS or Linux. It applies only the dev profile, and keeps the machine's identity out of this repo. Rationale: [ADR 0015](../adr/0015-portable-home-configuration.md).

Every command below needs `--impure`: the configuration reads the username, home directory, and platform from the environment of whoever runs it. It must also be named explicitly (`--flake .#portable`); home-manager can't pick it from the hostname.

## Prerequisites

- Nix with flakes enabled.
- On macOS, the terminal app: `brew install --cask ghostty`. Don't launch it before the first switch, or it writes a config file that home-manager then has to move aside.

## First setup

1. Clone this repo and change into it.

2. Create `~/.config/git/config.local` with the identity for this machine. git reads it through an include; it never enters this repo.

   ```ini
   [user]
       name = Your Name
       email = you@example.com
   ```

   To sign commits, add `signingKey = <key id>` under `[user]` and a `[commit]` section with `gpgSign = true`.

3. Put SSH host entries in `~/.ssh/config.local`; the managed `~/.ssh/config` includes it.

4. Build and preview without activating:

   ```sh
   nix run home-manager/release-26.11 -- build --impure --flake .#portable
   nix store diff-closures ~/.local/state/nix/profiles/home-manager ./result
   ```

   On a machine without an earlier home-manager generation, skip `diff-closures`.

5. Activate. `-b backup` renames files that home-manager now manages (for example an existing `~/.config/gh/config.yml`) to `*.backup` instead of failing; home-manager has no long form of this option.

   ```sh
   nix run home-manager/release-26.11 -- switch --impure -b backup --flake .#portable
   ```

   Compare any `*.backup` files with their replacements, then delete them.

6. Open a new shell and check: the starship prompt, `nvim` (LazyVim installs its plugins on first start), `tmux`, `git config user.email` (the address from `config.local`), and `gh auth status` (gh is git's credential helper for GitHub).

## Update

```sh
git pull
nix run home-manager/release-26.11 -- switch --impure --flake .#portable
```

## Roll back

List generations, then run the `activate` script of the one to return to:

```sh
nix run home-manager/release-26.11 -- generations
/nix/store/<hash>-home-manager-generation/activate
```

## Limits

- `home.stateVersion` is `25.05` on every portable machine. Don't change it; it only selects older defaults.
- Only the dev profile applies; the Linux desktop profile is for my own machines.
- Machine-specific settings go in `~/.config/git/config.local` or `~/.ssh/config.local`. A setting that every portable machine needs belongs in `modules/home/dev/`.
