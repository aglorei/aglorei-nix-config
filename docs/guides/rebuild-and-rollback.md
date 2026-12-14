<!-- markdownlint-disable MD013 -->
# Rebuild and rollback

Background: [Nix flakes and generations](../concepts/nix-flakes-and-generations.md).

## Apply changes

```sh
git add --all                                   # flakes only see files git knows about
nix flake check                                 # evaluate everything, as CI does
sudo nixos-rebuild switch --flake .#armin       # build, activate now, and make it the boot default
```

Other modes:

| Command | Effect |
| --- | --- |
| `nixos-rebuild build --flake .#armin` | Build only; leaves a `./result` link. Good for checking a change compiles. |
| `sudo nixos-rebuild test --flake .#armin` | Activate now, but don't add a boot entry. A reboot undoes it. |
| `sudo nixos-rebuild boot --flake .#armin` | Make it the default for next boot without activating now (useful for kernel or initrd changes). |

To see what changed between the running system and a build:

```sh
nixos-rebuild build --flake .#armin
nix store diff-closures /run/current-system ./result
```

## Update inputs

Dependabot opens a pull request per outdated input each week; see [Reviewing flake updates](reviewing-flake-updates.md). To update by hand instead:

```sh
nix flake update                     # all inputs
nix flake update nixos-hardware      # just one
sudo nixos-rebuild switch --flake .#armin
```

Commit `flake.lock` in its own pull request, as `deps: Update flake inputs`, so an update is easy to revert and shows up under "Dependencies" in [`CHANGELOG.md`](../../CHANGELOG.md).

When moving to a new NixOS release (for example 26.11 → 27.05), change the `nixos-26.11` and `release-26.11` URLs in [`flake.nix`](../../flake.nix) together, plus the home-manager command in the root README. Never change `system.stateVersion` or `home.stateVersion`.

## Roll back

| Situation | Action |
| --- | --- |
| The new generation boots but something is wrong | `sudo nixos-rebuild switch --rollback` |
| It doesn't boot, or the desktop is broken | Reboot, pick an older generation in the systemd-boot menu (press **Space** during boot if the menu is hidden) |
| You want to inspect history | `nixos-rebuild list-generations` |

A rollback changes what is running, not the repo. Fix or revert the commit afterwards, or the next rebuild reapplies the broken change.

## Free disk space

[`modules/nixos/base.nix`](../../modules/nixos/base.nix) already collects garbage weekly, deleting generations older than 30 days. To reclaim space now, delete old generations and the store paths only they used:

```sh
sudo nix-collect-garbage --delete-older-than 7d   # system generations (includes home-manager on armin)
nix-collect-garbage --delete-older-than 7d        # your own profiles, which can also keep store paths alive
sudo /run/current-system/bin/switch-to-configuration boot   # drop deleted generations from the boot menu
```

To keep only the current generation, use `--delete-old` instead of `--delete-older-than 7d`. That removes every rollback target, including the boot menu entries, so do it only once the current generation has proven itself.

Check the result:

```sh
nixos-rebuild list-generations
df --human-readable /nix
```

Garbage collection doesn't touch `old_roots/` (see below); those are pruned by the root wipe after 30 days.

## Recover a file from a previous root

The [root wipe](../concepts/impermanence.md) keeps each previous root for 30 days:

```sh
sudo mkdir --parents /mnt   # / starts empty each boot, so /mnt does not exist
sudo mount --options subvol=/ /dev/mapper/cryptroot /mnt
ls /mnt/old_roots/
sudo cp --archive /mnt/old_roots/<timestamp>/path/to/file /somewhere/
sudo umount /mnt
```
