<!-- markdownlint-disable MD013 -->
# NixOS ISO images

## What it is

A NixOS ISO is an ordinary NixOS configuration built into a bootable image rather than installed on a disk. The nixpkgs modules under `nixos/modules/installer/cd-dvd/` turn a configuration into `config.system.build.isoImage`. The image packs the system's closure into a compressed squashfs, adds a bootloader for BIOS and UEFI, and boots into RAM, so anything changed in the live session is gone after a reboot.

The official installers are built the same way. `installation-cd-minimal.nix` gives a console-only live system with the install tools (`nixos-install`, `nixos-enter`, `nixos-generate-config`), disk tools (`cryptsetup`, `btrfs-progs`, `parted`), `git`, and NetworkManager. The graphical variants add a desktop and Calamares. Importing one of these modules and adding your own packages produces a custom installer that is reproducible like any other output of the flake.

An ISO holds whatever closure it was built with. A minimal installer is about 1.5 GB. An image that bundled a whole desktop system for offline installs would be as large as that system's closure.

## How this repo uses it

[`hosts/armin-installer/`](../../hosts/armin-installer/README.md) imports `installation-cd-minimal.nix` and adds flakes, the pinned `disko`, and an `install-armin` command. CI builds it on every pull request, and releases attach it ([ADR 0020](../adr/0020-installer-iso-per-release.md)). It's used to [install](../guides/install.md) and to [rescue](../guides/rescue-with-installer-iso.md) armin.

```sh
nix build .#nixosConfigurations.armin-installer.config.system.build.isoImage
nix run nixpkgs#qemu -- -enable-kvm -m 4096 -cdrom result/iso/*.iso   # boot it in a VM
```

## Further reading

- [NixOS manual: building a NixOS (live) ISO](https://nixos.org/manual/nixos/stable/#sec-building-image): the official walkthrough.
- [`installer/cd-dvd/` in nixpkgs](https://github.com/NixOS/nixpkgs/tree/master/nixos/modules/installer/cd-dvd): the modules themselves, including `iso-image.nix` options such as `isoImage.squashfsCompression`.
