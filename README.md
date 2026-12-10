<!-- markdownlint-disable MD013 -->
# aglorei-nix-config

Declarative configuration for my machines, built with [Nix flakes](https://nixos.wiki/wiki/Flakes), [NixOS](https://nixos.org/), and [home-manager](https://github.com/nix-community/home-manager).

| Host | Platform | What it gets |
| --- | --- | --- |
| `armin` | Framework Laptop 13 Pro, NixOS 26.11 | Full system: encrypted btrfs, root impermanence, COSMIC and Hyprland + Noctalia sessions, dev profile |
| `aglorei@macbookpro` | macOS, standalone home-manager | Dev profile only (shell, editor, terminal tools) |
| `portable` | Any macOS or Linux machine and user, standalone home-manager with `--impure` | Dev profile only; git identity comes from the machine's `~/.config/git/config.local` ([guide](docs/guides/portable-setup.md)) |

## Quick reference

```sh
# Validate (also runs in CI)
nix flake check

# Apply on armin (system + home in one generation)
sudo nixos-rebuild switch --flake .#armin

# Apply on a Mac
nix run home-manager/release-26.11 -- switch --flake .#aglorei@macbookpro

# Apply on any other machine
nix run home-manager/release-26.11 -- switch --impure --flake .#portable

# Update all inputs (nixpkgs, home-manager, ...)
nix flake update
```

## Repository map

| Path | Purpose |
| --- | --- |
| [`flake.nix`](flake.nix) | Entry point: inputs (pinned in `flake.lock`) and the host outputs |
| [`home/aglorei/`](home/aglorei) | Home entry points for my own machines (one file per host) and their shared settings (`global.nix`) |
| [`home/portable.nix`](home/portable.nix) | Home entry point for any other machine; the user comes from the environment |
| [`hosts/armin/`](hosts/armin/README.md) | Everything specific to the Framework: disk layout, persisted state, hardware |
| [`modules/home/`](modules/home/README.md) | Reusable home-manager (user-level) modules, split into portable `dev/` and Linux-only `desktop/` |
| [`modules/nixos/`](modules/nixos/README.md) | Reusable NixOS (system-level) modules |
| [`overlays/`](overlays/default.nix) | Exposes `pkgs.unstable.<name>` for packages newer than the stable channel |

## Documentation

Each kind of question has one home:

| Question | Where |
| --- | --- |
| **Why** was it done this way? | [`docs/adr/`](docs/adr/README.md): architecture decision records |
| **What** is this technology? | [`docs/concepts/`](docs/concepts/README.md): short primers with links for depth |
| **How** do I do a task? | [`docs/guides/`](docs/guides/README.md): step-by-step runbooks |
| **Where** does this live / what does this code do? | `README.md` files in each directory, plus comments in the Nix files |

Conventions for code, commits, and docs are in [`docs/style.md`](docs/style.md).
