<!-- markdownlint-disable MD013 -->
# Wayland compositors and desktop shells

## What they are

On macOS, the window server, Dock, menu bar, and Spotlight are one product. On Linux they are separate, replaceable layers:

| Layer | Job | Examples |
|---|---|---|
| **Wayland** | The *protocol* apps use to talk to the display server | (a spec, not a program) |
| **Compositor** | The display server: draws windows, handles input, manages monitors, decides window layout | Hyprland, niri, Mutter (GNOME), KWin (KDE), cosmic-comp |
| **Desktop shell** | The surrounding UI: panel/bar, launcher, notifications, lock screen, quick settings | Noctalia, waybar + fuzzel + mako, GNOME Shell |
| **Desktop environment** | Compositor + shell + settings app + core apps, built to work together | COSMIC, GNOME, KDE Plasma |
| **Display manager / greeter** | The login screen that starts a session | cosmic-greeter, GDM, SDDM |

A **tiling** compositor arranges windows automatically into non-overlapping tiles and is driven mostly from the keyboard. A **floating** compositor lets windows overlap, like macOS.

**Wayland** replaced the older **X11** system. Most apps now run natively on Wayland; older X11-only apps run through a compatibility layer called XWayland.

## How this repo uses them

Two complete sessions are installed side by side and picked at the cosmic-greeter login screen ([ADR 0006](../adr/0006-cosmic-and-hyprland-noctalia-sessions.md)):

- **COSMIC**: a full desktop environment from System76, written in Rust, with toggleable tiling. Configured mostly through its own Settings app. [`modules/nixos/desktop/cosmic.nix`](../../modules/nixos/desktop/cosmic.nix).
- **Hyprland + Noctalia**: Hyprland is a tiling compositor configured entirely in [`modules/home/desktop/hyprland.nix`](../../modules/home/desktop/hyprland.nix). Noctalia is the desktop shell drawn on top of it ([`noctalia.nix`](../../modules/home/desktop/noctalia.nix)). Hyprland is launched through **UWSM**, which wraps the session in systemd so user services start and stop with it.

Starter Hyprland keys: `Super+Return` terminal, `Super+Q` close, `Super+1..9` switch workspace, `Super+Shift+1..9` move window, `Super+H/J/K/L` focus, `Super+Shift+E` log out.

## Further reading

- [Hyprland wiki](https://wiki.hypr.land/).
- [Noctalia docs](https://docs.noctalia.dev/).
- [COSMIC on the NixOS wiki](https://wiki.nixos.org/wiki/COSMIC).
- [Arch wiki: Wayland](https://wiki.archlinux.org/title/Wayland).
