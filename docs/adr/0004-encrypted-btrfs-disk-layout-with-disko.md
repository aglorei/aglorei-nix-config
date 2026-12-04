<!-- markdownlint-disable MD013 -->
# 0004. Use LUKS2 and btrfs subvolumes, declared with disko

- **Status:** Accepted
- **Date:** 2026-12-04

## Context

The laptop has one 1TB NVMe drive, no dual boot, and 64GB of RAM. It travels, so data at rest must be encrypted. I want to wipe the root filesystem on boot ([ADR 0005](0005-root-impermanence.md)) and hibernate. The NixOS graphical installer (Calamares) can encrypt a disk, but its layout is chosen by clicking through a wizard and isn't recorded as code.

## Decision

Declare the disk in [`hosts/armin/disko.nix`](../../hosts/armin/disko.nix) with [disko](https://github.com/nix-community/disko), and install from the flake with `nixos-install --flake` rather than Calamares:

- 1G EFI system partition (room for several kernels now and signed boot images later).
- The rest is one [LUKS2](../concepts/luks.md) container (`cryptroot`), unlocked with a passphrase at boot.
- Inside it, a single btrfs filesystem split into [subvolumes](../concepts/btrfs-subvolumes.md): `@root`, `@nix`, `@persist`, `@log`, `@home`, `@swap`. All use `compress=zstd,noatime`.
- A 72G swapfile in `@swap`, larger than RAM, so a full hibernation image always fits.

The same file generates the NixOS `fileSystems` and `swapDevices` settings, so the layout and its mounts can't drift apart.

## Alternatives considered

- **Calamares graphical installer:** quickest path to a booting system, but no subvolume layout suitable for impermanence, and nothing reproducible on reinstall.
- **ext4 on LUKS:** simpler, but no cheap subvolumes or snapshots; impermanence would require tmpfs root instead.
- **LVM with separate partitions:** fixed sizes that must be guessed up front; btrfs subvolumes share free space.
- **Swap partition instead of swapfile:** works, but is a second thing to encrypt and size; btrfs swapfiles are supported and live inside LUKS already.

## Consequences

- Reinstalling is the same few commands; the disk layout is reviewable in a pull request.
- Every boot needs the LUKS passphrase until TPM unlock is added ([ADR 0008](0008-defer-secure-boot-and-tpm-unlock.md)).
- Hibernation needs a one-time `resume_offset` after install (the swapfile's physical location), documented in the [install guide](../guides/install.md#enable-hibernation).
- 72G of the disk is reserved for swap.
