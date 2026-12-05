<!-- markdownlint-disable MD013 -->
# Nix flakes and generations

## What they are

- **Nix store** (`/nix/store`): every package, config file, and service unit is built into its own read-only directory named by a hash of everything that went into it. Different versions coexist; nothing is overwritten in place.
- **Flake**: a directory with a `flake.nix` that declares **inputs** (other flakes, such as nixpkgs and home-manager) and **outputs** (here: `nixosConfigurations.armin` and `homeConfigurations."aglorei@macbookpro"`). `flake.lock` pins every input to an exact commit, so the same repo state always builds the same system.
- **NixOS module**: a function returning settings (`services.fwupd.enable = true;`). NixOS merges every imported module into one configuration, then builds it.
- **Generation**: each successful `nixos-rebuild switch` produces a new complete system in the store and a numbered profile link pointing at it. The previous generations still exist until garbage-collected, and systemd-boot lists them at boot.

Rolling back is just pointing at an older generation; nothing has to be undone.

## How this repo uses them

- [`flake.nix`](../../flake.nix) declares inputs and wires `hosts/armin` into `nixosConfigurations.armin`.
- `nixos-rebuild switch --flake .#armin` evaluates that output, builds it, and activates it (including home-manager, which runs as a NixOS module here).
- The bootloader keeps the last 10 generations ([`base.nix`](../../modules/nixos/base.nix)); weekly garbage collection deletes generations older than 30 days.
- Packages come from `nixos-26.11`; `pkgs.unstable.<name>` reaches into `nixos-unstable` via [`overlays/default.nix`](../../overlays/default.nix).
- Files must be tracked by git (`git add`) before a flake can see them. A new, untracked `.nix` file produces a "path does not exist" error.

Day-to-day commands are in [rebuild and rollback](../guides/rebuild-and-rollback.md).

## Further reading

- [Zero to Nix](https://zero-to-nix.com/): gentle conceptual introduction.
- [NixOS & Flakes Book](https://nixos-and-flakes.thiscute.world/): practical flakes-first NixOS guide.
- [NixOS manual: modules](https://nixos.org/manual/nixos/stable/#sec-writing-modules).
- [home-manager manual](https://nix-community.github.io/home-manager/).
