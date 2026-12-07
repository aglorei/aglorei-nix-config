<!-- markdownlint-disable MD013 -->
# keyd

## What it is

**keyd** is a key remapping daemon that works at the Linux input layer (evdev), below Wayland, X, and the console. It grabs each keyboard, applies its mappings, and presents a single virtual keyboard to the rest of the system. Because every compositor and the TTY read from that virtual keyboard, one mapping applies everywhere without each desktop needing its own setting.

macOS has a rough equivalent in the modifier key remapping under System Settings, which also applies system-wide.

## How this repo uses it

[`modules/nixos/base.nix`](../../modules/nixos/base.nix) enables `services.keyd` with one rule: Caps Lock sends Escape, on every keyboard. NixOS writes the config to `/etc/keyd/default.conf` and runs keyd as a system service. Rationale: [ADR 0010](../adr/0010-remap-caps-lock-with-keyd.md).

To see what keyd receives and sends while pressing keys:

```sh
sudo keyd monitor
systemctl status keyd.service
```

## Further reading

- [keyd README](https://github.com/rvaiya/keyd): config syntax, layers, and `overload` (tap/hold) actions.
- [`keyd(1)` man page](https://github.com/rvaiya/keyd/blob/master/docs/keyd.scdoc).
