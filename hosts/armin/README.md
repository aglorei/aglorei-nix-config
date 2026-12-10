<!-- markdownlint-disable MD013 -->
# armin

Framework Laptop 13 Pro: Intel Core Ultra X9 388H (Panther Lake, Xe3 graphics), 64GB LPCAMM2 LPDDR5X, 1TB SanDisk 850X NVMe.

## Files

| File | What it does |
| --- | --- |
| [`default.nix`](default.nix) | Host entry point: imports shared modules, sets the hostname, wires home-manager in as a NixOS module |
| [`disko.nix`](disko.nix) | Declarative partitioning and formatting; also generates `fileSystems` and `swapDevices` |
| [`hardware-configuration.nix`](hardware-configuration.nix) | Kernel modules detected by `nixos-generate-config` (no filesystems; disko owns those) |
| [`persistence.nix`](persistence.nix) | System state that survives the root wipe on every boot |

## Disk layout

```text
/dev/nvme0n1
├── ESP (1G, vfat)          → /boot
└── LUKS2 "cryptroot"       → /dev/mapper/cryptroot
    └── btrfs (zstd, noatime)
        ├── @root           → /           wiped every boot
        ├── @nix            → /nix        the Nix store; rebuildable
        ├── @persist        → /persist    opt-in system state + secrets
        ├── @log            → /var/log    kept for debugging boot issues
        ├── @home           → /home       kept in full (for now)
        ├── @swap           → /.swapvol   72G swapfile, sized for hibernation
        └── old_roots/      (not mounted) previous roots, pruned after 30 days
```

Background: [LUKS](../../docs/concepts/luks.md), [btrfs subvolumes](../../docs/concepts/btrfs-subvolumes.md), [impermanence](../../docs/concepts/impermanence.md). Decisions: [ADR 0004](../../docs/adr/0004-encrypted-btrfs-disk-layout-with-disko.md), [ADR 0005](../../docs/adr/0005-root-impermanence.md).

## Things that live outside the repo

| Path on the laptop | Why it is not in git |
| --- | --- |
| `/persist/secrets/aglorei.passwd` | Login password hash; the repo is public |

## Hardware notes

- [`nixos-hardware.nixosModules.framework-intel-core-ultra-series3`](https://github.com/NixOS/nixos-hardware/tree/master/framework/13-inch/intel-core-ultra-series3) is the module [Framework documents](https://github.com/FrameworkComputer/linux-docs/blob/main/framework13/FW-13-Pro-NixOS-all-Intel-Core-Ultra-Series-3.md) for this board. It enables fwupd, fprintd, and Framework's EC tool.
- [`modules/nixos/laptop.nix`](../../modules/nixos/laptop.nix) adds what that module does not: the newest kernel and the `xe` graphics driver. See [ADR 0007](../../docs/adr/0007-kernel-and-hardware-support.md).
- Hibernation is configured after install, once the swapfile's offset is known. See [the install guide](../../docs/guides/install.md#enable-hibernation).
