<!-- markdownlint-disable MD013 -->
# 0005. Wipe the root filesystem on every boot

- **Status:** Accepted
- **Date:** 2026-12-04

## Context

NixOS builds the system from code, but it still lets state build up outside that code: hand-edited files in `/etc`, leftovers in `/var/lib` from services I tried once, caches. Over time the running system and the repo drift apart in ways no one recorded. [Impermanence](../concepts/impermanence.md) removes that drift by starting from an empty root on every boot, so anything not declared or explicitly persisted disappears.

The cost is that every piece of state worth keeping (Wi-Fi passwords, Bluetooth pairings, fingerprints) has to be listed.

## Decision

Adopt root impermanence from the first install, scoped to the system:

- [`modules/nixos/impermanence.nix`](../../modules/nixos/impermanence.nix) runs a service in the initrd (after the disk is unlocked, before `/` is mounted) that moves the old `@root` subvolume to `old_roots/<timestamp>` and creates an empty `@root`. Old roots are deleted after 30 days. This follows the upstream [impermanence btrfs example](https://github.com/nix-community/impermanence#btrfs-subvolumes).
- [`hosts/armin/persistence.nix`](../../hosts/armin/persistence.nix) lists system state to keep, using the [impermanence](https://github.com/nix-community/impermanence) module's `environment.persistence."/persist"`. It bind-mounts each listed path from `/persist`.
- `/home`, `/nix`, and `/var/log` are separate subvolumes and are **not** wiped.
- `users.mutableUsers = false`, with the password hash read from `/persist/secrets/aglorei.passwd` (outside the repo). Without this, the password set with `passwd` would be wiped with `/etc/shadow` on reboot.

## Alternatives considered

- **No impermanence (plain persistent root):** zero friction, but drift accumulates silently.
- **Wipe `/home` too:** the purest form, but every app's dotfiles and caches must be listed up front. Too much at once for a first Linux daily driver; it can be added later without repartitioning, because `@home` is already its own subvolume.
- **tmpfs root:** root lives in RAM, so it is wiped for free, but large writes to `/` eat memory and there is no `old_roots` to recover from.
- **Snapshot a blank `@root-blank` and restore it:** equivalent result; creating a fresh subvolume is simpler and has no extra snapshot to protect.

## Consequences

- Something "forgetting itself" after a reboot means its state wasn't persisted. Fix it with the [persisting new state](../guides/persisting-new-state.md) guide.
- Anything lost by mistake can be recovered from `old_roots/` for 30 days.
- A missing or wrong password file means no one can log in. The install guide checks it before the first reboot.
- Reaching state outside `/persist` and `/home` is by definition temporary; this makes experiments safe.
