<!-- markdownlint-disable MD013 -->
# 0007. Use the newest kernel, nixos-hardware's Framework module, and the `xe` driver

- **Status:** Accepted
- **Date:** 2026-12-04

## Context

The Framework Laptop 13 Pro uses Intel Core Ultra Series 3 (Panther Lake) with Xe3 graphics. Hardware this new depends on recent kernel drivers and firmware.

- Framework's NixOS docs point to the [`framework-intel-core-ultra-series3`](https://github.com/NixOS/nixos-hardware/tree/master/framework/13-inch/intel-core-ultra-series3) module in nixos-hardware and say to choose a **non-LTS** kernel.
- NixOS 26.11 defaults to the 6.18 LTS kernel. The nixos-hardware module only switches to the newest kernel when the default is older than 6.17, so it leaves 6.18 in place.
- nixos-hardware's shared Intel GPU module selects the `i915` driver by default. Xe3 graphics is supported only by the newer `xe` driver; `i915` does not drive it.

## Decision

In [`hosts/armin/default.nix`](../../hosts/armin/default.nix) and [`modules/nixos/laptop.nix`](../../modules/nixos/laptop.nix):

- Import `nixos-hardware.nixosModules.framework-intel-core-ultra-series3` (from nixos-hardware `master`, which has no release branches). It provides fwupd, fprintd, Framework's EC tool, and power fixes.
- Set `boot.kernelPackages = pkgs.linuxPackages_latest` explicitly.
- Set `hardware.intelgpu.driver = "xe"` and `vaapiDriver = "intel-media-driver"` (hardware video decoding).
- Use power-profiles-daemon for power management, which is what Framework and nixos-hardware use elsewhere.

## Alternatives considered

- **Default LTS kernel:** better tested, but older than this hardware.
- **Trusting nixos-hardware defaults alone:** would have left `i915` selected, which doesn't drive Xe3 graphics.
- **TLP instead of power-profiles-daemon:** more knobs, but conflicts with desktops that expect power-profiles-daemon, and isn't Framework's recommendation.

## Consequences

- The kernel moves faster than the rest of the stable channel; a bad kernel is a boot-menu rollback away.
- When nixos-hardware adds Panther Lake-specific GPU settings, the overrides in `laptop.nix` should be revisited and possibly removed.
- Firmware updates go through `fwupdmgr` (see the [firmware guide](../guides/firmware-updates.md)).
