<!-- markdownlint-disable MD013 -->
# Rescue armin with the installer ISO

Use this guide when armin won't boot and rolling back a generation from the boot menu ([Rebuild and rollback](rebuild-and-rollback.md)) doesn't help. Examples: a broken bootloader, an initrd that can't unlock the disk, or a lost password hash. Nothing here erases data.

## 1. Boot the ISO

1. Download `armin-installer-<version>-x86_64-linux.iso` and its `.sha256` from the [latest release](https://github.com/aglorei/aglorei-nix-config/releases/latest). Verify the download with `sha256sum --check armin-installer-<version>-x86_64-linux.iso.sha256`, then write it to a USB drive.
2. Secure Boot must be off ([install guide, step 1](install.md#1-firmware-settings)). Power on, tap **F12**, and choose the USB.
3. Connect to Wi-Fi with `nmtui` if you need the network (to fetch the repository or rebuild).

## 2. Unlock and mount

disko can mount an existing layout without formatting it. It prompts for the LUKS passphrase and mounts every subvolume under `/mnt`:

```sh
git clone https://github.com/aglorei/aglorei-nix-config.git
cd aglorei-nix-config
sudo disko --mode mount hosts/armin/disko.nix
findmnt --submounts /mnt
```

Only `--mode mount` is safe here; `destroy` and `format` erase the disk. `/mnt` (the `@root` subvolume) is whatever the last boot left behind, because root is wiped on every boot ([impermanence](../concepts/impermanence.md)). Everything that matters is under `/mnt/persist`, `/mnt/home`, and `/mnt/nix`.

## 3. Repair

| Problem | Fix |
| --- | --- |
| Need a shell inside the installed system | `sudo nixos-enter --root /mnt` |
| Bootloader or boot entries broken | `sudo nixos-enter --root /mnt --command 'NIXOS_INSTALL_BOOTLOADER=1 /nix/var/nix/profiles/system/bin/switch-to-configuration boot'` |
| Last generation is bad and the boot menu doesn't help | Reinstall the current repository state: `sudo nixos-install --flake .#armin --no-root-passwd` (keeps `/persist` and `/home`) |
| Can't log in (password hash missing or wrong) | `nix-shell --packages mkpasswd --run 'mkpasswd --method=yescrypt' \| sudo tee /mnt/persist/secrets/aglorei.passwd > /dev/null`, then `sudo chmod 600` it |
| Need logs from the failed boot | `sudo journalctl --directory /mnt/var/log/journal --boot -1` |

## 4. Finish

```sh
sudo umount --recursive /mnt
sudo cryptsetup close cryptroot
reboot
```

Remove the USB when the laptop restarts.
