<!-- markdownlint-disable MD013 -->
# Install NixOS on armin

Installs NixOS 26.11 from this flake onto an **empty** drive. The quickest path is the installer ISO attached to each release, which runs the partition and install steps with one command ([ADR 0020](../adr/0020-installer-iso-per-release.md)). The manual path uses the stock graphical installer USB only as a live environment (for Wi-Fi and a browser); its Calamares installer is not used ([ADR 0004](../adr/0004-encrypted-btrfs-disk-layout-with-disko.md)).

> **Warning:** `install-armin`, and step 3 of the manual path, erase `/dev/nvme0n1` completely.

## 1. Firmware settings

1. Power on and press **F2** before the Framework logo to enter BIOS setup.
2. Confirm the 64GB memory and the SanDisk 850X are detected.
3. **Administer Secure Boot → Enforce Secure Boot → Disabled.** The NixOS ISO is unsigned and won't boot otherwise ([ADR 0008](../adr/0008-defer-secure-boot-and-tpm-unlock.md)).
4. Press **F10** to save and exit.

If Framework has published a newer BIOS for this board, consider updating first (see [firmware updates](firmware-updates.md)).

## 2. Partition and install

### From the release ISO

1. Download `armin-installer-<version>-x86_64-linux.iso` and its `.sha256` from the [latest release](https://github.com/aglorei/aglorei-nix-config/releases/latest). Verify the download with `sha256sum --check armin-installer-<version>-x86_64-linux.iso.sha256`, then write it to a USB drive.
2. Insert the USB, power on, tap **F12**, and choose the USB. It boots to a console.
3. Connect to Wi-Fi with `nmtui`, then run:

   ```sh
   sudo install-armin
   ```

   It shows the disks, then asks disko's confirmation before erasing `/dev/nvme0n1`, the **LUKS passphrase** (typed at every boot), and the login password. Then it installs the system from the release's commit, which takes a while. The script does steps 3 to 7 of the manual path below for you.

4. `reboot` and remove the USB, then continue with [First boot](#3-first-boot).

### From the stock NixOS USB

1. Insert the NixOS 26.11 graphical USB, power on, tap **F12**, and choose the USB. Close the installer window when it opens.

2. Connect to Wi-Fi from the desktop's network menu, then open a terminal and fetch the repo:

   ```sh
   nix-shell --packages git
   git clone https://github.com/aglorei/aglorei-nix-config.git
   cd aglorei-nix-config
   lsblk   # confirm the SSD is nvme0n1 and the USB is something else
   ```

3. Partition, encrypt, format, and mount with disko. It prompts for the **LUKS passphrase** (this is what you'll type at every boot):

   ```sh
   sudo nix --experimental-features "nix-command flakes" \
     run github:nix-community/disko/latest -- \
     --mode destroy,format,mount hosts/armin/disko.nix
   ```

   Afterwards `findmnt --submounts /mnt` should show `/mnt`, `/mnt/boot`, `/mnt/nix`, `/mnt/persist`, `/mnt/home`, `/mnt/var/log`, and `/mnt/.swapvol`.

4. Replace the placeholder hardware config with the real one:

   ```sh
   sudo nixos-generate-config --no-filesystems --root /mnt --show-hardware-config \
     > hosts/armin/hardware-configuration.nix
   ```

   `--no-filesystems` is important: disko already declares the filesystems, and duplicates would conflict.

5. Create the login password hash. Root is wiped on every boot, so the password can't live in `/etc/shadow` ([ADR 0005](../adr/0005-root-impermanence.md)):

   ```sh
   sudo mkdir --parents /mnt/persist/secrets
   nix-shell --packages mkpasswd --run 'mkpasswd --method=yescrypt' \
     | sudo tee /mnt/persist/secrets/aglorei.passwd > /dev/null
   sudo chmod 600 /mnt/persist/secrets/aglorei.passwd
   sudo cat /mnt/persist/secrets/aglorei.passwd   # must be one line starting with $y$
   ```

   If this file is missing or empty, nobody can log in after reboot.

6. Install. This builds the whole system, so it takes a while:

   ```sh
   sudo nixos-install --flake .#armin --no-root-passwd
   ```

   `--no-root-passwd` skips setting a root password; `aglorei` uses `sudo`.

7. Keep the repo (including the new `hardware-configuration.nix`) for after reboot. UID 1000 and GID 100 (`users`) are what `aglorei` will get:

   ```sh
   sudo mkdir --parents /mnt/home/aglorei/github.com/aglorei
   sudo cp --recursive . /mnt/home/aglorei/github.com/aglorei/aglorei-nix-config
   sudo chown --recursive 1000:100 /mnt/home/aglorei
   ```

8. `reboot` and remove the USB.

## 3. First boot

1. Enter the LUKS passphrase, then log in at the greeter. Choose **COSMIC** for the first session.
2. Set up credentials: copy your GPG key and SSH keys from the Mac (for example, `gpg --export-secret-keys --armor` piped over a secure channel), and create `~/.ssh/config.local` for SSH host entries. These are in `/home`, which persists.
3. Commit the generated hardware config:

   ```sh
   cd ~/github.com/aglorei/aglorei-nix-config
   git switch --create chore/armin-hardware-config
   git add hosts/armin/hardware-configuration.nix
   git commit --message "chore: Add armin hardware configuration"
   ```

## Enable hibernation

The kernel needs to know where the swapfile physically starts on disk.

1. Find the offset:

   ```sh
   sudo btrfs inspect-internal map-swapfile --resume-offset /.swapvol/swapfile
   ```

2. In [`hosts/armin/default.nix`](../../hosts/armin/default.nix), uncomment `boot.resumeDevice` and `boot.kernelParams`, replacing `<offset>` with the number.
3. Rebuild with `sudo nixos-rebuild switch --flake .#armin`, reboot once, then test with `systemctl hibernate`.

The offset changes only if the swapfile is recreated.

## 4. Verify

- **Impermanence:** `sudo touch /etc/canary`, reboot, and confirm `/etc/canary` is gone, while Wi-Fi, your password, and Bluetooth pairings remain.
- **Graphics:** `nix shell nixpkgs#libva-utils --command vainfo` reports the iHD driver.
- **Firmware and fingerprint:** `fwupdmgr get-devices`; `fprintd-enroll`.
- **Power:** `powerprofilesctl list`; `busctl get-property org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager HandleLidSwitch` reports `suspend-then-hibernate`; closing the lid suspends, and after two hours the laptop hibernates ([ADR 0018](../adr/0018-power-and-idle-policy.md)).
- **Sessions:** log out and try Hyprland from the greeter; `Super+T` opens Ghostty. To theme COSMIC, follow [the COSMIC Noir theme guide](cosmic-noir-theme.md).
- **Rollback:** reboot and confirm older generations appear in the boot menu.

Anything that forgets itself across reboots: see [persisting new state](persisting-new-state.md).
