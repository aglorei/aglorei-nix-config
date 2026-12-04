<!-- markdownlint-disable MD013 -->
# Impermanence

## What it is

**Impermanence** (also called "erase your darlings") is a NixOS pattern where the root filesystem starts empty on every boot. NixOS can do this because a booting system only *needs* two things: `/nix` (the store, holding every package and generated config) and `/boot`. Activation recreates `/etc`, `/run`, users, and service directories from the configuration each time.

Everything else that should survive a reboot (saved Wi-Fi networks, Bluetooth pairings, `machine-id`) must be **opted in**: it lives on a persistent volume and is bind-mounted or symlinked back into place at boot. Anything not opted in, such as a hand edit to `/etc` or a service you tried and removed, simply vanishes.

The result is a system whose state is fully described by the repo plus a short, explicit list of what persists.

## How this repo uses it

```text
initrd: unlock LUKS → wipe-root service → mount / (empty) → mount /nix, /persist, ...
        ↓
stage 2: NixOS activation rebuilds /etc → impermanence bind-mounts persisted paths
```

- [`modules/nixos/impermanence.nix`](../../modules/nixos/impermanence.nix): the `wipe-root` initrd service moves the previous `@root` to `old_roots/<timestamp>`, deletes roots older than 30 days, and creates a new empty `@root`. It runs after hibernation resume so it never wipes a root that is about to be resumed.
- [`hosts/armin/persistence.nix`](../../hosts/armin/persistence.nix): the opt-in list, using the [impermanence module](https://github.com/nix-community/impermanence). For example, `/var/lib/bluetooth` is really `/persist/var/lib/bluetooth`, bind-mounted into place. `hideMounts` keeps these bind mounts out of file managers.
- Scope: only `/` is wiped. `/home` is its own persistent subvolume ([ADR 0005](../adr/0005-root-impermanence.md)).
- Passwords: `/etc/shadow` is wiped too, so users are declared with `users.mutableUsers = false` and a password hash in `/persist/secrets/`.

Symptoms that something isn't persisted: a setting resets after reboot, a device must be re-paired, or a service acts like it's running for the first time. See [persisting new state](../guides/persisting-new-state.md).

## Further reading

- [Erase your darlings](https://grahamc.com/blog/erase-your-darlings/): the original post introducing the idea.
- [nix-community/impermanence](https://github.com/nix-community/impermanence): the module and its options.
- [NixOS wiki: Impermanence](https://wiki.nixos.org/wiki/Impermanence).
