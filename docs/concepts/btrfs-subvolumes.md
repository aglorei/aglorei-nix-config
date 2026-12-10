<!-- markdownlint-disable MD013 -->
# btrfs subvolumes

## What they are

**btrfs** is a copy-on-write Linux filesystem: changed data is written to new blocks instead of overwriting old ones. That makes snapshots nearly free and enables built-in compression and checksumming.

A **subvolume** is an independent directory tree inside one btrfs filesystem. Each can be mounted on its own, snapshotted on its own, and deleted in one operation, but all subvolumes draw from the **same pool of free space**. Unlike partitions, you never decide sizes up front.

Naming subvolumes with an `@` prefix (`@root`, `@home`) is a widely used convention to tell them apart from ordinary directories; btrfs itself doesn't care.

## How this repo uses them

[`hosts/armin/disko.nix`](../../hosts/armin/disko.nix) creates six subvolumes inside the encrypted volume, each with a different lifecycle:

| Subvolume | Mounted at | Lifecycle |
| --- | --- | --- |
| `@root` | `/` | Recreated empty every boot ([impermanence](impermanence.md)) |
| `@nix` | `/nix` | Persistent; rebuildable from the repo |
| `@persist` | `/persist` | Persistent; explicitly chosen system state and secrets |
| `@log` | `/var/log` | Persistent, so logs from a failed boot survive |
| `@home` | `/home` | Persistent |
| `@swap` | `/.swapvol` | Holds the swapfile; separate because swapfiles can't be snapshotted or compressed |

All mounts use `compress=zstd` (transparent compression, which usually saves space and I/O on text-heavy data such as the Nix store) and `noatime` (don't write a timestamp on every file read).

The top level of the filesystem (subvolume ID 5) is not mounted normally. The impermanence service mounts it briefly in the initrd to swap `@root`, and it also holds `old_roots/`. To look at it yourself:

```sh
sudo mkdir --parents /mnt   # / starts empty each boot, so /mnt does not exist
sudo mount --options subvol=/ /dev/mapper/cryptroot /mnt
sudo btrfs subvolume list /mnt
sudo umount /mnt
```

## Further reading

- [btrfs documentation: subvolumes](https://btrfs.readthedocs.io/en/latest/Subvolumes.html).
- [Arch wiki: btrfs](https://wiki.archlinux.org/title/Btrfs).
