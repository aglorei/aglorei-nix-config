<!-- markdownlint-disable MD013 -->
# armin-installer

A minimal NixOS live image for installing or repairing [armin](../armin/README.md). CI builds it, and each release attaches it as `armin-installer-<version>-x86_64-linux.iso` ([ADR 0020](../../docs/adr/0020-installer-iso-per-release.md)).

## Files

| File | What it does |
| --- | --- |
| [`default.nix`](default.nix) | Builds on the stock minimal installer and adds flakes, disko, and the `install-armin` command |

## What's on it

- Everything on the stock minimal installer, including `git`, `cryptsetup`, `btrfs-progs`, `nixos-install`, `nixos-enter`, and `nmtui` for Wi-Fi.
- `disko`, at the version this flake's `flake.lock` pins.
- `install-armin` (run with `sudo`), which clones this repository at the commit the image was built from, then:
  1. erases `/dev/nvme0n1` and creates the encrypted layout (disko asks for confirmation, then the LUKS passphrase);
  2. regenerates `hardware-configuration.nix`;
  3. writes the login password hash to `/persist/secrets`;
  4. runs `nixos-install`;
  5. copies the checkout to `~/github.com/aglorei/aglorei-nix-config` on the new system.

Guides: [install from the release ISO](../../docs/guides/install.md#2-partition-and-install), [rescue with the installer ISO](../../docs/guides/rescue-with-installer-iso.md).

## Build locally

```sh
nix build .#nixosConfigurations.armin-installer.config.system.build.isoImage
ls result/iso/
```
