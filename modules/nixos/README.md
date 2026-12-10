<!-- markdownlint-disable MD013 -->
# NixOS modules

System-level configuration, exported from the flake as `outputs.nixosModules.<name>` and imported by hosts.

| Module | What it configures |
| --- | --- |
| [`base.nix`](base.nix) | Settings every NixOS host wants: Nix and flakes, bootloader, networking, locale and 24-hour time, the Caps Lock remap (keyd), the declarative `aglorei` user, and the `nix-ld` escape hatch |
| [`desktop/`](desktop/default.nix) | Both graphical sessions: [`cosmic.nix`](desktop/cosmic.nix) (also provides the login screen) and [`hyprland.nix`](desktop/hyprland.nix) |
| [`gaming.nix`](gaming.nix) | Steam, which needs system-level 32-bit graphics and controller support |
| [`impermanence.nix`](impermanence.nix) | The initrd service that swaps in an empty root subvolume on every boot |
| [`laptop.nix`](laptop.nix) | Framework/Panther Lake hardware: kernel, graphics driver, power, Bluetooth, audio |

Host-specific values (hostname, disk layout, persisted paths) stay in [`hosts/<host>/`](../../hosts), so these modules can be reused if another NixOS machine appears.
