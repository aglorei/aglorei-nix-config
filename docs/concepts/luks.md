<!-- markdownlint-disable MD013 -->
# LUKS

## What it is

**LUKS** (Linux Unified Key Setup) is the standard Linux format for full-disk encryption. It sits *below* the filesystem: a LUKS partition looks like random bytes until it is unlocked, at which point the kernel's `dm-crypt` exposes a decrypted virtual block device (here `/dev/mapper/cryptroot`) that the filesystem lives on. Everything written to that device is encrypted on its way to the disk.

The data is encrypted with a random **master key**. That key is stored in the LUKS header, wrapped by one or more **keyslots**; each keyslot unlocks it with a different secret (a passphrase, a key file, a TPM, a FIDO2 key). Adding or removing a keyslot never re-encrypts the disk. **LUKS2** is the current header version, which adds features such as TPM2 and FIDO2 tokens managed by `systemd-cryptenroll`.

Think of it as FileVault for Linux: it protects data when the laptop is off or locked at the boot prompt, not from software running after you have unlocked it.

## How this repo uses it

- [`hosts/armin/disko.nix`](../../hosts/armin/disko.nix): everything except the EFI partition is one LUKS2 container named `cryptroot`, holding the btrfs filesystem (and the hibernation swapfile, so the RAM image written at hibernate is encrypted too).
- `allowDiscards = true` lets SSD TRIM pass through to the drive, which keeps write performance up. It reveals which blocks are unused, which is an accepted trade-off for a personal laptop.
- One passphrase keyslot is set during install. A TPM2 keyslot is planned ([ADR 0008](../adr/0008-defer-secure-boot-and-tpm-unlock.md)).
- The systemd initrd prompts for the passphrase early in boot, before the root filesystem is mounted.

Useful commands:

```sh
sudo cryptsetup luksDump /dev/disk/by-partlabel/disk-main-luks     # show header, keyslots, and tokens
sudo cryptsetup luksAddKey /dev/disk/by-partlabel/disk-main-luks   # add another passphrase
```

Back up the header (`cryptsetup luksHeaderBackup`) somewhere off the laptop: if the header is damaged, the data cannot be recovered even with the right passphrase.

## Further reading

- [Arch wiki: dm-crypt/Encrypting an entire system](https://wiki.archlinux.org/title/Dm-crypt/Encrypting_an_entire_system).
- [cryptsetup FAQ](https://gitlab.com/cryptsetup/cryptsetup/-/wikis/FrequentlyAskedQuestions).
- [`systemd-cryptenroll(1)`](https://www.freedesktop.org/software/systemd/man/latest/systemd-cryptenroll.html).
